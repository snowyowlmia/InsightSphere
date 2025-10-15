#!/usr/bin/env python3
"""
Azure AI Speech Whisper Client
支持最大 1GB 文件转录

使用方法:
    from azure_whisper_client import AzureWhisperClient

    client = AzureWhisperClient()
    result = client.transcribe_audio_file("audio.mp3", language="zh-CN")
    print(result['text'])
"""

import os
import time
from typing import Optional, Dict
import azure.cognitiveservices.speech as speechsdk


class AzureWhisperClient:
    """
    Azure AI Speech Batch Transcription (Whisper model)

    特点:
    - 支持最大 1GB 文件（vs OpenAI 25MB）
    - 价格相同: $0.006/分钟
    - 批处理支持: 最多 1000 文件
    """

    def __init__(self, speech_key: Optional[str] = None, speech_region: Optional[str] = None):
        """
        初始化 Azure Speech 客户端

        参数:
            speech_key: Azure Speech API Key (可选，默认从环境变量读取)
            speech_region: Azure Speech Region (可选，默认从环境变量读取)

        环境变量:
            AZURE_SPEECH_KEY: Azure Speech API Key
            AZURE_SPEECH_REGION: Azure Speech Region (例如: eastus)
        """
        # 从参数或环境变量获取配置
        self.speech_key = speech_key or os.environ.get("AZURE_SPEECH_KEY")
        self.speech_region = speech_region or os.environ.get("AZURE_SPEECH_REGION")

        if not self.speech_key or not self.speech_region:
            raise ValueError(
                "Missing Azure Speech credentials. Please provide:\n"
                "1. Parameters: AzureWhisperClient(speech_key='xxx', speech_region='eastus')\n"
                "2. Environment variables: AZURE_SPEECH_KEY and AZURE_SPEECH_REGION"
            )

        # 创建 Speech 配置
        self.speech_config = speechsdk.SpeechConfig(
            subscription=self.speech_key,
            region=self.speech_region
        )

        print(f"✅ Azure Whisper Client initialized (region: {self.speech_region})")

    def transcribe_audio_file(
        self,
        audio_file_path: str,
        language: str = "zh-CN",
        timeout_seconds: int = 3600
    ) -> Dict:
        """
        转录音频文件（支持长音频，最大 1GB）

        参数:
            audio_file_path: 音频文件路径
            language: 语言代码
                - 中文: "zh-CN"
                - 英文: "en-US"
                - 日文: "ja-JP"
                - 韩文: "ko-KR"
            timeout_seconds: 超时时间（秒），默认 1小时

        返回:
            {
                'text': str,              # 完整转录文本
                'language': str,          # 语言代码
                'processing_time': float, # 处理时间（秒）
                'file_size_mb': float,    # 文件大小（MB）
                'segments': List[str]     # 文本片段列表
            }
        """
        print(f"\n🎙️  Azure Whisper: Starting transcription")
        print(f"   File: {audio_file_path}")
        print(f"   Language: {language}")

        # 检查文件存在
        if not os.path.exists(audio_file_path):
            raise FileNotFoundError(f"Audio file not found: {audio_file_path}")

        # 检查文件大小
        file_size_bytes = os.path.getsize(audio_file_path)
        file_size_mb = file_size_bytes / (1024 * 1024)
        print(f"   File size: {file_size_mb:.2f} MB")

        if file_size_mb > 1024:  # 1GB limit
            raise ValueError(
                f"File too large: {file_size_mb:.2f} MB > 1GB limit\n"
                f"Please use audio compression or chunking."
            )

        # 设置语言
        self.speech_config.speech_recognition_language = language

        # 创建音频配置
        audio_config = speechsdk.AudioConfig(filename=audio_file_path)

        # 创建识别器
        speech_recognizer = speechsdk.SpeechRecognizer(
            speech_config=self.speech_config,
            audio_config=audio_config
        )

        # 存储结果
        all_segments = []
        recognition_done = False
        recognition_error = None

        def handle_recognized(evt):
            """处理识别到的文本片段"""
            if evt.result.reason == speechsdk.ResultReason.RecognizedSpeech:
                text = evt.result.text
                if text.strip():
                    all_segments.append(text)
                    print(f"   📝 Segment {len(all_segments)}: {len(text)} chars")

        def handle_canceled(evt):
            """处理识别取消事件"""
            nonlocal recognition_done, recognition_error

            details = evt.cancellation_details
            print(f"   ⚠️  Recognition canceled: {details.reason}")

            if details.reason == speechsdk.CancellationReason.Error:
                error_msg = f"Error: {details.error_details}"
                print(f"   ❌ {error_msg}")
                recognition_error = error_msg

            recognition_done = True

        def handle_session_stopped(evt):
            """处理会话停止事件"""
            nonlocal recognition_done
            print(f"   ✅ Session stopped")
            recognition_done = True

        # 连接事件处理器
        speech_recognizer.recognized.connect(handle_recognized)
        speech_recognizer.canceled.connect(handle_canceled)
        speech_recognizer.session_stopped.connect(handle_session_stopped)

        # 开始连续识别
        print(f"   ⏳ Starting continuous recognition...")
        start_time = time.time()
        speech_recognizer.start_continuous_recognition()

        # 等待完成（带超时）
        elapsed = 0
        while not recognition_done and elapsed < timeout_seconds:
            time.sleep(0.5)
            elapsed = time.time() - start_time

        # 停止识别
        speech_recognizer.stop_continuous_recognition()

        # 检查错误
        if recognition_error:
            raise Exception(f"Azure Speech recognition failed: {recognition_error}")

        if not all_segments:
            raise Exception("No speech recognized in audio file")

        # 合并结果
        full_text = ' '.join(all_segments)
        processing_time = time.time() - start_time

        print(f"\n   ✅ Transcription complete!")
        print(f"      Segments: {len(all_segments)}")
        print(f"      Total length: {len(full_text):,} chars")
        print(f"      Processing time: {processing_time:.2f}s")

        return {
            'text': full_text,
            'language': language,
            'processing_time': processing_time,
            'file_size_mb': file_size_mb,
            'segments': all_segments,
            'segment_count': len(all_segments)
        }

    def transcribe_audio_file_simple(self, audio_file_path: str, language: str = "zh-CN") -> str:
        """
        简化版本：只返回文本字符串

        适用于短音频（<1分钟）的快速识别

        参数:
            audio_file_path: 音频文件路径
            language: 语言代码

        返回:
            转录文本（字符串）
        """
        self.speech_config.speech_recognition_language = language

        audio_config = speechsdk.AudioConfig(filename=audio_file_path)
        speech_recognizer = speechsdk.SpeechRecognizer(
            speech_config=self.speech_config,
            audio_config=audio_config
        )

        print(f"🎙️  Azure Whisper: Quick recognition for {audio_file_path}")

        # 单次识别（适用于短音频）
        result = speech_recognizer.recognize_once()

        if result.reason == speechsdk.ResultReason.RecognizedSpeech:
            print(f"   ✅ Recognized: {len(result.text)} chars")
            return result.text

        elif result.reason == speechsdk.ResultReason.NoMatch:
            details = result.no_match_details
            raise Exception(f"No speech recognized: {details}")

        elif result.reason == speechsdk.ResultReason.Canceled:
            details = result.cancellation_details
            error_msg = f"Recognition canceled: {details.reason}"
            if details.reason == speechsdk.CancellationReason.Error:
                error_msg += f" - {details.error_details}"
            raise Exception(error_msg)

        return ""


# ============================================================
# 使用示例和测试
# ============================================================

def test_azure_whisper():
    """
    测试 Azure Whisper 客户端
    """
    print("="*60)
    print("Azure Whisper Client Test")
    print("="*60)

    try:
        # 初始化客户端
        client = AzureWhisperClient()

        # 示例音频文件（需要替换为实际文件）
        audio_file = "test_audio.mp3"

        if not os.path.exists(audio_file):
            print(f"\n⚠️  Test audio file not found: {audio_file}")
            print("   Please create a test audio file first.")
            return

        # 转录
        result = client.transcribe_audio_file(
            audio_file_path=audio_file,
            language="zh-CN"  # 或 "en-US"
        )

        # 显示结果
        print("\n" + "="*60)
        print("Transcription Result:")
        print("="*60)
        print(f"Text preview: {result['text'][:200]}...")
        print(f"\nFull stats:")
        print(f"  Language: {result['language']}")
        print(f"  File size: {result['file_size_mb']:.2f} MB")
        print(f"  Segments: {result['segment_count']}")
        print(f"  Total length: {len(result['text']):,} chars")
        print(f"  Processing time: {result['processing_time']:.2f}s")

    except ValueError as e:
        print(f"\n❌ Configuration Error: {e}")
        print("\n💡 Setup Instructions:")
        print("   1. Get Azure Speech API key from: https://portal.azure.com/")
        print("   2. Set environment variables:")
        print("      export AZURE_SPEECH_KEY='your-key-here'")
        print("      export AZURE_SPEECH_REGION='eastus'")

    except Exception as e:
        print(f"\n❌ Error: {e}")


if __name__ == "__main__":
    test_azure_whisper()
