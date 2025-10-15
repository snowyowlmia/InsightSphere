# Transcript Service 监控和成本管理指南

**Date**: 2025-10-15
**Status**: Active Monitoring
**Current Configuration**: Optimized (32kbps, 16kHz mono)

---

## 🎯 当前配置总结

### 已实施的优化

✅ **音频压缩优化** (2025-10-15)
- 比特率: 64kbps → **32kbps** (节省 50%)
- 采样率: 44.1kHz → **16kHz** (Whisper 训练标准)
- 声道: stereo → **mono** (单声道)

**效果**:
| 视频长度 | 优化前 | 优化后 | 节省 |
|---------|-------|--------|------|
| 30分钟 | 15MB | **7.2MB** | 52% |
| 60分钟 | 30MB ⚠️ | **14.4MB** ✅ | 52% |
| 90分钟 | 45MB ❌ | **21.6MB** ✅ | 52% |
| 120分钟 | 60MB ❌ | **28.8MB** ⚠️ | 52% |

**结论**: 现在可以稳定处理 **≤100分钟** 的视频！

---

## 📊 需要监控的指标

### 1. 每日处理量

**记录内容**:
- 每日视频处理总数
- 有字幕视频数量（免费）
- 无字幕视频数量（Whisper API）
- 平均视频时长

**监控方式**:
```bash
# 在日志中添加
echo "$(date '+%Y-%m-%d'),视频数量,Whisper调用次数,总时长" >> /path/to/transcript_daily_log.csv
```

**示例日志格式**:
```csv
日期,总视频数,有字幕,无字幕,平均时长(分钟),Whisper成本
2025-10-15,45,38,7,25,$1.05
2025-10-16,52,42,10,28,$1.68
2025-10-17,61,50,11,30,$1.98
```

### 2. Whisper API 成本

**公式**:
```
每日成本 = 无字幕视频数 × 平均时长(分钟) × $0.006
```

**示例计算**:
```
10 视频/天 × 30分钟 × $0.006 = $1.80/天 = $54/月
```

**预警阈值**:
- 🟢 Green: <$50/月 - 继续使用 OpenAI API
- 🟡 Yellow: $50-150/月 - 开始考虑优化
- 🟠 Orange: $150-300/月 - 建议迁移到 Azure 或 faster-whisper
- 🔴 Red: >$300/月 - **必须** 迁移到 faster-whisper

### 3. 文件大小分布

**监控为什么重要**:
- 了解当前压缩配置是否足够
- 预测何时会遇到 25MB 限制

**记录内容**:
```csv
视频ID,时长(分钟),文件大小(MB),是否超限
abc123,25,7.2,否
def456,65,15.6,否
ghi789,125,30.1,是
```

---

## 🚦 决策触发点

### 触发点 1: 每日处理量 >70 视频

**当前状态**: ~10 DAU, ~10-20 视频/天
**触发条件**: 每日持续 >70 视频 (连续7天)
**行动**: 评估是否部署 faster-whisper

**成本对比**:
| 每日视频数 | OpenAI API月成本 | faster-whisper月成本 | 节省 |
|-----------|-----------------|-------------------|------|
| 70 | $378 | $380 (固定) | 持平 |
| 100 | $540 | $380 | -30% |
| 500 | $2,700 | $380 | -86% |

**Break-even**: ~70 视频/天

### 触发点 2: 月 Whisper 成本 >$150

**当前状态**: ~$50-100/月
**触发条件**: 连续3个月 >$150
**行动**:
- 选项A: 部署 faster-whisper
- 选项B: 申请 Azure（如果需要1GB限制）

### 触发点 3: 文件大小超限率 >5%

**定义**: 超过 25MB 的视频占比
**触发条件**: >5% 的视频需要分段处理
**行动**:
- 选项A: 进一步优化压缩（尝试 24kbps）
- 选项B: 实现自动分段 + GPT-4去重
- 选项C: 迁移到 Azure（1GB限制）

---

## 📈 成本预测模型

### 公式

```python
# 月成本预测
def predict_monthly_cost(videos_per_day, avg_duration_min, subtitle_rate=0.8):
    """
    参数:
        videos_per_day: 每日视频数
        avg_duration_min: 平均时长（分钟）
        subtitle_rate: 有字幕比率（默认80%）
    """
    videos_per_month = videos_per_day * 30
    no_subtitle_videos = videos_per_month * (1 - subtitle_rate)

    monthly_cost = no_subtitle_videos * avg_duration_min * 0.006

    return {
        'total_videos': videos_per_month,
        'whisper_calls': no_subtitle_videos,
        'monthly_cost': monthly_cost
    }

# 示例
result = predict_monthly_cost(100, 30, 0.8)
# 输出: {'total_videos': 3000, 'whisper_calls': 600, 'monthly_cost': 108.0}
```

### 不同场景预测

| 场景 | 每日视频 | 平均时长 | 有字幕率 | 月成本 | 推荐方案 |
|------|---------|---------|---------|--------|---------|
| 早期 | 10-30 | 30分钟 | 80% | $10-54 | OpenAI API |
| 增长期 | 50-100 | 30分钟 | 80% | $54-180 | OpenAI + 监控 |
| 规模化 | 200+ | 30分钟 | 80% | $360+ | faster-whisper |

---

## 🔧 监控工具实现

### 简单版：CSV 日志

```python
import csv
from datetime import datetime

def log_transcript_usage(video_count, whisper_calls, avg_duration, cost):
    """记录每日使用情况"""
    log_file = 'transcript_daily_log.csv'

    # 创建文件头（如果文件不存在）
    try:
        with open(log_file, 'x', newline='') as f:
            writer = csv.writer(f)
            writer.writerow(['日期', '视频数', 'Whisper调用', '平均时长', '成本'])
    except FileExistsError:
        pass

    # 写入数据
    with open(log_file, 'a', newline='') as f:
        writer = csv.writer(f)
        writer.writerow([
            datetime.now().strftime('%Y-%m-%d'),
            video_count,
            whisper_calls,
            avg_duration,
            f'${cost:.2f}'
        ])

# 使用示例
log_transcript_usage(
    video_count=45,
    whisper_calls=9,
    avg_duration=28.5,
    cost=1.54
)
```

### 高级版：数据库监控

```sql
-- 创建监控表
CREATE TABLE transcript_metrics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  date DATE NOT NULL,
  total_videos INT NOT NULL,
  videos_with_subtitles INT,
  videos_without_subtitles INT,
  avg_duration_minutes DECIMAL(6,2),
  whisper_api_cost DECIMAL(10,4),
  created_at TIMESTAMP DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_transcript_metrics_date ON transcript_metrics(date DESC);

-- 每日汇总查询
INSERT INTO transcript_metrics (
  date,
  total_videos,
  videos_with_subtitles,
  videos_without_subtitles,
  avg_duration_minutes,
  whisper_api_cost
)
SELECT
  CURRENT_DATE,
  COUNT(*),
  SUM(CASE WHEN source IN ('youtube_manual', 'youtube_auto') THEN 1 ELSE 0 END),
  SUM(CASE WHEN source = 'whisper' THEN 1 ELSE 0 END),
  AVG(duration_seconds / 60.0),
  SUM(CASE WHEN source = 'whisper' THEN cost ELSE 0 END)
FROM insights
WHERE DATE(created_at) = CURRENT_DATE;

-- 月度成本查询
SELECT
  DATE_TRUNC('month', date) as month,
  SUM(total_videos) as total_videos,
  SUM(videos_without_subtitles) as whisper_calls,
  SUM(whisper_api_cost) as monthly_cost
FROM transcript_metrics
WHERE date >= DATE_TRUNC('month', CURRENT_DATE - INTERVAL '6 months')
GROUP BY DATE_TRUNC('month', date)
ORDER BY month DESC;
```

---

## 📱 告警系统

### 简单告警脚本

```python
import os
import requests

def check_and_alert():
    """检查成本并发送告警"""
    # 读取当月成本
    monthly_cost = get_monthly_cost()  # 从日志或数据库读取

    thresholds = {
        'green': 50,
        'yellow': 150,
        'orange': 300,
        'red': 500
    }

    if monthly_cost > thresholds['red']:
        send_alert(
            level='🔴 CRITICAL',
            message=f'月成本: ${monthly_cost:.2f} 超过阈值 ${thresholds["red"]}!',
            action='必须立即迁移到 faster-whisper'
        )
    elif monthly_cost > thresholds['orange']:
        send_alert(
            level='🟠 WARNING',
            message=f'月成本: ${monthly_cost:.2f} 超过阈值 ${thresholds["orange"]}',
            action='建议开始评估 faster-whisper 或 Azure'
        )
    elif monthly_cost > thresholds['yellow']:
        send_alert(
            level='🟡 INFO',
            message=f'月成本: ${monthly_cost:.2f} 超过阈值 ${thresholds["yellow"]}',
            action='开始监控成本趋势'
        )

def send_alert(level, message, action):
    """发送告警（可以使用 Slack, Email, 等）"""
    print(f"{level}: {message}")
    print(f"建议行动: {action}")

    # 可选: 发送到 Slack
    # webhook_url = os.environ.get('SLACK_WEBHOOK_URL')
    # requests.post(webhook_url, json={'text': f"{level}: {message}\n{action}"})
```

---

## 📋 每周检查清单

### 每周一检查

- [ ] 查看上周视频处理总量
- [ ] 计算上周 Whisper API 成本
- [ ] 检查是否有超过 25MB 的视频
- [ ] 更新月度成本预测

### 每月检查

- [ ] 月度总成本汇总
- [ ] 对比目标成本（<$100/月）
- [ ] 评估是否需要迁移方案
- [ ] 更新下月成本预测

---

## 🎯 当前目标和阈值

### 短期目标（3个月）

- ✅ 维持月成本 <$100
- ✅ 有字幕视频率 >75%
- ✅ 文件超限率 <5%

### 中期目标（6-12个月）

- 🔵 如果成本 >$150/月 → 部署 faster-whisper
- 🔵 如果流量 >100 视频/天 → 迁移到 faster-whisper
- 🔵 实现 URL hash 缓存（节省 50% 成本）

### 长期目标（12个月+）

- 🔵 成本优化至 <$50/月（通过缓存）
- 🔵 支持 1000+ 视频/天处理能力
- 🔵 99.9% 服务可用性

---

## 📊 仪表板建议

### 关键指标

1. **今日处理量**: 45 视频
2. **今日成本**: $1.54
3. **月累计成本**: $42.18 / $100 (42%)
4. **本月预测成本**: $67.00
5. **无字幕视频率**: 18%

### 趋势图

- 每日视频数趋势（过去30天）
- 每日成本趋势（过去30天）
- 月度成本对比（过去6个月）

### 告警状态

- 🟢 当前状态: 正常
- 📈 趋势: 稳定增长
- ⏰ 下次检查: 2025-10-22

---

## 🚀 下一步行动

### 立即执行

1. ✅ 音频压缩已优化 (32kbps, 16kHz mono)
2. 🔵 创建每日日志脚本
3. 🔵 设置成本告警

### 本周执行

1. 🔵 收集一周的使用数据
2. 🔵 创建简单的 CSV 日志
3. 🔵 设置 Slack 告警（可选）

### 本月执行

1. 🔵 分析月度数据
2. 🔵 评估是否需要调整方案
3. 🔵 准备 faster-whisper 部署方案（如果需要）

---

## 📝 总结

**当前配置**:
- ✅ 优化完成: 32kbps, 16kHz mono
- ✅ 可处理: ≤100分钟视频
- ✅ 月成本目标: <$100

**监控重点**:
1. 每日视频处理量
2. Whisper API 成本
3. 文件大小分布

**决策触发点**:
- 70 视频/天 → 考虑 faster-whisper
- $150/月成本 → 评估迁移方案
- >5% 文件超限 → 考虑 Azure 或分段

**End of Guide**
