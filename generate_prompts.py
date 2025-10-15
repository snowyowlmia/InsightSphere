#!/usr/bin/env python3
"""
生成所有 transcript 的完整提示词文件
"""
import os
from pathlib import Path

# 目录路径
base_dir = Path("/Users/yululiu/Documents/InsightSphere")
transcript_dir = base_dir / "Transcript"
generated_dir = base_dir / "Generated"
prompt_file = base_dir / "Prompt.md"

# 确保 Generated 目录存在
generated_dir.mkdir(exist_ok=True)

# 读取 Prompt.md
with open(prompt_file, 'r', encoding='utf-8') as f:
    prompt_template = f.read()

# 处理所有 transcript 文件
transcript_files = list(transcript_dir.glob("*.txt"))
print(f"找到 {len(transcript_files)} 个 transcript 文件\n")

for transcript_path in transcript_files:
    # 获取文件名（去除 NoteGPT_ 前缀）
    filename = transcript_path.stem.replace("NoteGPT_", "")
    output_filename = f"prompt_{filename}.txt"
    output_path = generated_dir / output_filename

    # 读取 transcript 内容
    with open(transcript_path, 'r', encoding='utf-8') as f:
        transcript_content = f.read()

    # 组合完整提示词
    full_prompt = f"{prompt_template}\n\n---\n\n现在请处理以下逐字稿：\n\n{transcript_content}"

    # 写入输出文件
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(full_prompt)

    print(f"✅ 已创建: {output_filename}")

print(f"\n🎉 完成！共创建 {len(transcript_files)} 个提示词文件")
print(f"📂 保存位置: {generated_dir}")
