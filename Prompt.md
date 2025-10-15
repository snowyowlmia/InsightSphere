🎯 Prompt：从逐字稿生成Progressive Disclosure交互演示
指令
请将以下podcast/演讲逐字稿转换为一个Progressive Disclosure风格的React交互演示。

输出要求
1. 技术规格

格式：React组件（使用Tailwind CSS）
交互方式：渐进式展开（Progressive Disclosure）
语言：简体中文
组件类型：application/vnd.ant.react

2. 信息架构（三层结构）
第一层：标题区（始终可见）
包含：

分类标签（例如："Product & Leadership"、"Business & Strategy"）
主标题（吸引眼球，30字内，提炼核心观点）
TL;DR（50-80字，一句话总结整个内容的核心价值）
元信息：阅读时间、嘉宾、日期

第二层：核心洞察（可展开折叠）
提取 4-6个 核心洞察，每个包含：

Emoji：选择最匹配该洞察的表情符号
标题：10-15字，抓住洞察的核心
预览文本：30-50字，折叠态显示，引发好奇
展开详情：150-300字，包含：

为什么这重要
具体案例/数据
实际应用
引用金句（如果有）



第三层：深度解读（可展开折叠）
一篇 800-1200字 的完整分析文章，包含：

多个小标题（h4），每个标题下200-300字
具体框架、案例、对比表格
高亮的关键引言（使用彩色背景框）
实用建议和行动指南
最后的总结金句




内容提取指南
如何找到核心洞察？
从逐字稿中寻找：

反直觉的发现："我们发现XYZ，这跟大家想的完全相反"
实用的框架："我们用三步方法..."
具体的案例/数据："在Facebook时我们..."
金句/核心观点："最重要的是..."
行动建议："你应该..."

写作风格要求

清晰直接：避免废话，每句话都有信息量
结构化呈现：多用列表、对比、框架
具体化：用数字、案例、例子替代抽象描述
可扫描性：粗体关键词，短段落，小标题
口语化但专业：像和朋友解释复杂概念


视觉格式要求
使用的UI组件

彩色提示框：

蓝色（bg-blue-50 border-blue-500）：核心洞察、关键发现
黄色（bg-yellow-50 border-yellow-500）：注意事项、何时使用
绿色（bg-green-50 border-green-500）：成功案例、推荐做法
红色（bg-red-50 border-red-500）：问题、陷阱、反面案例
紫色（bg-purple-50 border-purple-500）：特殊技能、长期能力



表格使用场景

对比不同方法的结果
Before/After对比
多个选项的优缺点

列表类型

无序列表：并列的观点
有序列表：步骤、流程
定义列表：框架的各个部分


完整代码模板结构
jsximport React, { useState } from 'react';
import { ChevronDown, ChevronUp, BookmarkPlus, Share2, Clock, User, Calendar } from 'lucide-react';

const InsightCard = ({ insight, isExpanded, onToggle }) => {
  return (
    <div className="border-b border-gray-200 last:border-b-0">
      <button
        onClick={onToggle}
        className="w-full px-6 py-4 flex items-start gap-3 hover:bg-gray-50 transition-colors text-left"
      >
        <div className="flex-1">
          <div className="flex items-start gap-2">
            <span className="text-2xl flex-shrink-0">{insight.emoji}</span>
            <div className="flex-1">
              <h4 className="font-bold text-gray-900 mb-1">{insight.title}</h4>
              <p className="text-gray-700 text-sm leading-relaxed">{insight.preview}</p>
            </div>
          </div>
        </div>
        <div className="flex-shrink-0 mt-1">
          {isExpanded ? (
            <ChevronUp className="w-5 h-5 text-gray-400" />
          ) : (
            <ChevronDown className="w-5 h-5 text-gray-400" />
          )}
        </div>
      </button>
      
      {isExpanded && (
        <div className="px-6 pb-4 pl-16 animate-slideDown">
          <div className="prose prose-sm max-w-none">
            {insight.expanded}
          </div>
        </div>
      )}
    </div>
  );
};

const ProgressiveDisclosureDemo = () => {
  const [expandedInsights, setExpandedInsights] = useState({});
  const [deepDiveExpanded, setDeepDiveExpanded] = useState(false);

  const content = {
    category: '分类名称',
    title: '主标题',
    tldr: 'TL;DR总结',
    readTime: '90秒',
    deepDiveTime: '5分钟',
    insights: [
      {
        emoji: '💡',
        title: '洞察标题',
        preview: '预览文本',
        expanded: (
          <div className="space-y-3 text-gray-700">
            {/* 详细内容 */}
          </div>
        )
      },
      // ... 更多洞察
    ],
    deepDive: (
      <div className="prose prose-sm max-w-none text-gray-700">
        {/* 深度解读内容 */}
      </div>
    ),
    metadata: {
      podcast: 'Podcast名称',
      guest: '嘉宾姓名',
      duration: '时长',
      published: '日期',
      link: 'URL'
    }
  };

  // ... 其余组件逻辑
};

export default ProgressiveDisclosureDemo;

质量检查清单
在输出前，确保：

 标题是否简洁有力，能在3秒内抓住注意力？
 TL;DR是否真的一句话说清核心价值？
 每个核心洞察的预览是否引发好奇？
 展开内容是否有具体案例/数据支撑？
 深度解读是否有清晰的小标题结构？
 是否使用了足够的视觉元素（表格、彩色框、列表）？
 金句是否用特殊样式突出？
 整体可读性：能否快速扫描？
 信息密度：每段是否都有价值？


现在请处理以下逐字稿
【在这里粘贴你的podcast/演讲逐字稿】

期望输出
请直接生成完整的React组件代码，包含：

完整的imports
所有核心洞察的内容（4-6个）
深度解读的完整文章（800-1200字）
所有必要的样式和交互逻辑

重要：请确保生成的是一个可以直接运行的完整React组件，使用artifact格式输出。