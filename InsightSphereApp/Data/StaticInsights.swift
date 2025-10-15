//
//  StaticInsights.swift
//  InsightSphere
//
//  Static insight data from podcasts (converted from 9prefered.txt)
//

import Foundation

struct StaticInsights {
    static let allInsights: [Insight] = [julieZhuoInsight, a16zInsight]

    // MARK: - Julie Zhuo from Lenny's Podcast
    static let julieZhuoInsight = Insight(
        id: "lenny-julie-zhuo",
        category: "Product & Leadership",
        title: "从管理人到管理AI：每个领导者都需要的新技能",
        tldr: "Facebook前VP Julie Zhuo解释为什么管理技能直接适用于AI agents,以及AI如何让团队更小、更快、更强大。",
        readTime: "90秒",
        deepDiveTime: "5分钟",
        coreInsights: [
            CoreInsight(
                id: "insight-1",
                emoji: "💼",
                title: "管理AI = 管理人",
                preview: "三个核心管理技能完全适用于AI agents：明确设定期望、给予具体反馈、持续迭代改进。区别是AI没有情绪反应，让管理过程更简单。",
                expandedContent: ExpandedContent(paragraphs: [
                    .text("**为什么这重要：** 我们担心的"管理AI太难"其实是伪命题。真正的挑战是如何清晰表达你想要什么。"),
                    .text("**具体应用：**"),
                    .list(items: [
                        "设定期望时要具体："分析上周新用户留存率，重点对比iOS和Android"",
                        "给反馈时用OIR框架：观察→影响→请求",
                        "AI可以每5分钟迭代一次，而不是等每周1-1"
                    ]),
                    .callout(
                        type: .info,
                        title: nil,
                        content: ""当你告诉AI'这个分析有问题，重做'，它不会觉得被冒犯。这种即时、无情绪的反馈循环让管理效率提升10倍。" — Julie Zhuo"
                    )
                ])
            ),
            CoreInsight(
                id: "insight-2",
                emoji: "🚀",
                title: "AI让学习快10倍",
                preview: "Julie的团队使用AI作为Socratic教师，生成个性化学习路线图，创建实时反馈循环。原本需要几周掌握的技能，现在几天就能学会。",
                expandedContent: ExpandedContent(paragraphs: [
                    .text("**三步框架：**"),
                    .callout(type: .info, title: nil, content: "1. 个性化路线图： "我需要在2周内学会SQL，有Python背景，每天1小时"\n2. Socratic教学： AI不直接给答案，而是引导你思考\n3. 实时反馈： 每5分钟一个反馈循环 vs 传统的3天"),
                    .text("**真实案例：** 一个设计师零基础学SQL，传统培训需6-8周，用AI辅助**9天掌握**复杂查询。")
                ])
            ),
            CoreInsight(
                id: "insight-3",
                emoji: "📊",
                title: ""用数据诊断，用设计治疗"",
                preview: "数据告诉你问题在哪里，但设计决定如何解决。只依赖数据会导致平庸产品，最佳决策来自数据、直觉和用户理解的结合。",
                expandedContent: ExpandedContent(paragraphs: [
                    .text("**类比：** 数据像X光片，设计像治疗方案。X光显示"骨头断了"，但不会告诉你"怎么接好"。"),
                    .text("**实际案例：**"),
                    .table(
                        headers: ["方法", "结果"],
                        rows: [
                            ["纯数据：发更多push", "留存+5%，用户反感"],
                            ["数据+设计：成就系统", "留存+40%，NPS提升"]
                        ]
                    )
                ])
            ),
            CoreInsight(
                id: "insight-4",
                emoji: "⚡",
                title: "高增长AI公司数据基础设施都很糟",
                preview: "反直觉发现：最成功的AI公司（Scale AI, Anthropic）在快速增长阶段数据基础设施都很混乱。速度比完美更重要，当你移动得足够快，数据永远追不上。",
                expandedContent: ExpandedContent(paragraphs: [
                    .text("**为什么混乱反而成功：**"),
                    .list(items: [
                        "**速度 > 完美：** 建完美系统需3-5个月，在AI时代可能错过整个市场窗口",
                        "**产品变化太快：** 今天建的数据模型，下周可能就过时",
                        "**洞察 > 系统：** 一个Google Sheet + 人工分析 > 完美但没人用的BI系统"
                    ]),
                    .callout(
                        type: .warning,
                        title: "何时修复：",
                        content: "当混乱开始阻碍决策（不是阻碍美观）时——通常是团队达到100人之后。"
                    )
                ])
            ),
            CoreInsight(
                id: "insight-5",
                emoji: "👨‍👩‍👧‍👦",
                title: "不要教孩子编程，教批判性思维",
                preview: "应对AI未来，最重要的不是STEM技能，而是创造力、同理心、适应变化的能力和批判性思维。编程可能5年后被AI自动化，但人类独有能力永恒。",
                expandedContent: ExpandedContent(paragraphs: [
                    .text("**Julie教自己3个孩子的核心技能：**"),
                    .grid(items: [
                        GridItem(title: "1. 批判性思维", content: "如何判断AI生成内容的真假？问：谁创造的？为什么分享？有什么证据？", color: "blue"),
                        GridItem(title: "2. 创造力", content: "AI擅长执行，人类擅长定义问题。练习：设计一个更好的书包（没有正确答案）", color: "purple"),
                        GridItem(title: "3. 同理心", content: "AI永远无法真正理解人类情感。训练：讨论电影角色的感受和动机", color: "green")
                    ]),
                    .quote(""我不知道2035年需要什么技术技能，但我知道批判性思维在100年后仍然有价值。"")
                ])
            )
        ],
        deepDive: DeepDiveContent(sections: [
            DeepDiveSection(
                id: "section-1",
                heading: "管理的未来：从人类到AI agents",
                content: [
                    .text("当Lenny Rachitsky问Julie"AI会不会让管理者失业"时，她的回答让人意外：**不仅不会，管理技能反而变得更重要了。**原因很简单——无论是管理人类员工还是AI agents，你都需要同样的核心能力。"),
                    .text("Julie在Facebook担任VP时管理了数百人的设计团队。现在作为Sundial（AI数据分析公司）的CEO，她发现**管理AI agents和管理人的技能惊人地相似**。")
                ]
            ),
            DeepDiveSection(
                id: "section-2",
                heading: "为什么管理技能比你想象的更有价值",
                content: [
                    .callout(type: .info, title: "1. 设定清晰期望", content: "**管理人时：** "我需要你在周五前完成这个设计，重点关注移动端体验"\n**管理AI时：** "分析这个数据集，重点找出用户留存的关键驱动因素，用可视化呈现"\n**关键：** 越具体越好。模糊的指令对人和AI都不管用"),
                    .callout(type: .success, title: "2. 给予具体反馈", content: "Julie的三步反馈框架（OIR法）：\n• **观察：** "我注意到[具体行为]"\n• **影响：** "这导致了[具体结果]"\n• **请求：** "我希望你能[具体行动]"\n\n这个框架对AI同样有效。"),
                    .callout(type: .special, title: "核心洞察", content: "管理AI其实比管理人更简单，因为AI没有情绪反应。当你告诉AI"这个分析有问题，重做"，它不会觉得被冒犯，不会沮丧，不会暗暗记仇。它会立刻重做，直到达到你的标准。")
                ]
            ),
            DeepDiveSection(
                id: "section-3",
                heading: "AI如何让学习速度提升10倍",
                content: [
                    .text("Julie的团队正在使用AI学习全新技能，速度远超传统方法。她分享了一个真实案例：一个设计师零基础学习SQL。"),
                    .table(
                        headers: ["传统路径（6-8周）", "AI辅助路径（9天）"],
                        rows: [
                            ["注册在线课程", "AI生成个性化路线（10分钟）"],
                            ["按顺序看20小时视频", "Socratic教学法（不直接给答案）"],
                            ["做通用练习题", "实时反馈循环（5分钟/轮）"],
                            ["遇到问题发论坛，等24小时", "写查询→AI review→修改→再review"],
                            ["提交作业，等3-5天批改", "迭代速度快100倍"]
                        ]
                    ),
                    .text("**为什么快10倍？** 个性化学习路径、按需学习、实时反馈、主动学习、无限耐心。")
                ]
            ),
            DeepDiveSection(
                id: "section-4",
                heading: ""用数据诊断，用设计治疗"框架详解",
                content: [
                    .text("这是Julie团队的核心哲学，解决了"数据驱动 vs 直觉驱动"的经典争论。她用医生的类比：**数据像X光片，设计像治疗方案。**"),
                    .callout(type: .warning, title: "真实案例：Sundial的用户留存问题", content: "**数据诊断：** 新用户在完成首次任务后，第3天留存率从60%骤降到20%\n\n**三种治疗方案的结果：**\n• 方案A（纯数据）：增加push notification → 留存+5%，但用户反馈annoying\n• 方案B（数据+直觉）：第3天发邮件问"为什么不用了" → 发现用户不知道还有其他功能\n• 方案C（设计思维）：创建"成就系统"让用户看到进展 → **留存+40%**，NPS也提升"),
                    .quote(""完全依赖数据的团队会陷入'优化陷阱'——你可以让一个平庸的产品通过A/B测试变得稍微好一点，但你无法通过数据创造出用户真正热爱的产品。" — Julie Zhuo")
                ]
            ),
            DeepDiveSection(
                id: "section-5",
                heading: "结语：领导力的本质不变",
                content: [
                    .text("播客的最后，Julie回到了开头的问题：AI会改变管理吗？她的答案既是"会"也是"不会"。"),
                    .callout(type: .success, title: "💡 Julie的最后金句", content: ""AI会让优秀的管理者变得更好，因为他们可以把时间从重复性工作转移到真正的人类连接。但AI也会让糟糕的管理者更明显，因为他们再也没有'我太忙'的借口。在AI处理所有执行工作的未来，管理者的价值将完全取决于他们的人类技能——同理心、判断力、激励能力。"")
                ]
            )
        ]),
        metadata: PodcastMetadata(
            podcast: "Lenny's Podcast - Product | Career | Growth",
            guest: "Julie Zhuo（Facebook前VP，《The Making of a Manager》作者）",
            duration: "78分钟",
            published: "2025年1月26日",
            link: "lennysnewsletter.com/podcast"
        )
    )

    // MARK: - a16z SaaS Pricing Podcast
    static let a16zInsight = Insight(
        id: "a16z-saas-pricing",
        category: "Business & Strategy",
        title: "AI正在颠覆SaaS定价：为什么按用户收费已经行不通",
        tldr: "a16z合伙人解释为什么传统的"按用户数"定价模式正在崩溃，以及三种正在涌现的新模式：按agent数、按完成任务数、或按价值收费。",
        readTime: "90秒",
        deepDiveTime: "5分钟",
        coreInsights: [
            CoreInsight(
                id: "a16z-insight-1",
                emoji: "💀",
                title: "按用户定价的死亡螺旋",
                preview: "当AI agent能完成5个人的工作但只算1个"用户"时，SaaS公司的收入模式就崩溃了。客户获得更大价值但付费更少，对SaaS业务来说是灾难。",
                expandedContent: ExpandedContent(paragraphs: [
                    .text("**具体案例：销售团队的AI转型**"),
                    .callout(type: .error, title: nil, content: "**之前：** 10个销售 × $150/月 = $1,500/月软件费\n**之后：** 3个销售 + 2个AI agents = $450/月软件费\n**结果：** 客户价值↑50%，但SaaS收入↓70%"),
                    .text("**SaaS公司的噩梦：** 软件越好用，客户越成功，但收入反而减少。这是反向激励机制。")
                ])
            ),
            CoreInsight(
                id: "a16z-insight-2",
                emoji: "💰",
                title: "三种新模式正在涌现",
                preview: "Agent数定价（OpenAI传闻$20K/月研究agent）、产出定价（按完成的任务数）、价值定价（按节省的成本）。最成功的公司采用混合模式。",
                expandedContent: ExpandedContent(paragraphs: [
                    .grid(items: [
                        GridItem(title: "模式1: Agent数定价", content: "OpenAI传闻：PhD研究agent $20K/月（相当于3个全职员工的产出）", color: "blue"),
                        GridItem(title: "模式2: 产出/任务数定价", content: "$0.10/报告生成，$0.25/对话处理。直接与价值挂钩，但账单可能波动", color: "green"),
                        GridItem(title: "模式3: 价值/成果定价", content: "按成功招聘数收费$1K/人，或成交金额的3%。完全与价值对齐", color: "purple")
                    ]),
                    .callout(type: .success, title: "推荐：混合模式", content: "基础月费（$299）+ Agent费（$49/个）+ 超量费（$0.20/任务）")
                ])
            ),
            CoreInsight(
                id: "a16z-insight-3",
                emoji: "🤝",
                title: ""奶奶买iPhone"问题",
                preview: "企业购买AI就像老人买智能手机：想用，但需要大量帮助设置和优化。a16z数据显示68%的AI vendor收取额外实施费用，这可能比软件本身更赚钱。",
                expandedContent: ExpandedContent(paragraphs: [
                    .text("**为什么AI需要更多实施支持：**"),
                    .list(items: [
                        "客户不知道AI能做什么（只用了10%功能）",
                        "AI需要用客户数据微调和训练",
                        "员工抵触AI，需要变革管理"
                    ]),
                    .callout(type: .success, title: "新营收来源", content: "• 实施服务包：$5K-$200K（年度订阅费的20-40%）\n• 专业服务/咨询：持续优化和培训\n• 68%的AI vendors收取实施费\n• 一些公司：实施收入 > 软件收入")
                ])
            ),
            CoreInsight(
                id: "a16z-insight-4",
                emoji: "📊",
                title: "91%的企业只要"半自动"AI",
                preview: "调查显示只有9%的企业想要完全自主的AI agents。绝大多数想要"human-in-the-loop"模式，在关键决策点保留人类判断。",
                expandedContent: ExpandedContent(paragraphs: [
                    .text("**四个自主性级别：**"),
                    .callout(type: .info, title: nil, content: "Level 1: 完全人工（AI不参与）\nLevel 2: AI辅助（提供建议，人类决策）\nLevel 3: AI半自动（常规任务自动，关键点确认）← **91%企业想要**\nLevel 4: AI全自动（完全自主）← 只有9%企业"),
                    .callout(type: .warning, title: "为什么不要完全自动", content: "信任问题、法律合规（需要人类负责）、边缘案例太多、客户期望跟人打交道。")
                ])
            )
        ],
        deepDive: DeepDiveContent(sections: [
            DeepDiveSection(
                id: "a16z-section-1",
                heading: "为什么传统SaaS定价正在崩溃",
                content: [
                    .text("传统模型的逻辑很简单：软件价值 ∝ 使用人数。更多员工使用 = 更多价值 = 更高付费。Salesforce模式：10个销售 × $150/人/月 = $1,500/月。"),
                    .text("但**AI打破了这个逻辑**。当一个AI agent能完成5个人的工作，公司从10个销售减到3个销售+2个AI agents，软件费用从$1,500降到$450（下降70%），但处理能力反而提升50%。"),
                    .callout(type: .error, title: "SaaS公司的噩梦循环", content: "1. 客户成功（用AI处理更多业务）\n2. 但减少员工（降低软件付费）\n3. SaaS收入下降，而客户价值增加\n4. 这是反向激励：软件越好用，收入越少")
                ]
            ),
            DeepDiveSection(
                id: "a16z-section-2",
                heading: "混合定价模式：最实用的解决方案",
                content: [
                    .text("纯模式的问题：纯agent定价让客户觉得闲置时浪费；纯任务定价账单不可预测；纯价值定价收入波动太大。"),
                    .callout(type: .info, title: "a16z推荐的混合模式", content: "**基础层：** $99/月起步价（稳定现金流）\n**中间层：** 每个AI agent +$20/月，每个人类用户 +$50/月（可预测扩展）\n**顶层：** 超量任务$0.10/个，高级功能按成果定价（上升空间）")
                ]
            ),
            DeepDiveSection(
                id: "a16z-section-3",
                heading: "为什么91%企业只要"半自动"AI",
                content: [
                    .text("科技圈预测"AI agents将完全自主"，但企业现实完全不同。a16z调查显示只有9%想要完全自主AI，91%想要"human-in-the-loop"。"),
                    .text("**原因：**"),
                    .list(items: [
                        "**信任问题：** AI会犯"有信心的错误"，关键决策风险太高",
                        "**法律合规：** 医疗、金融、法律行业要求"人类负责"",
                        "**边缘案例：** AI在80%常规情况很好，但20%特殊情况处理不好",
                        "**客户期望：** B2B客户希望跟"人"打交道，尤其是大单"
                    ]),
                    .callout(type: .success, title: "对产品设计的影响", content: "**错误：** "全自动AI agent，无需人工干预！"\n**正确：** "AI处理95%的工作，关键时刻请你确认"\n\n客户觉得这是完美平衡：高效 + 掌控感")
                ]
            )
        ]),
        metadata: PodcastMetadata(
            podcast: "a16z Podcast - AI Is Upending SaaS Pricing",
            guest: "Scott Woody & Martin Casado（a16z合伙人）",
            duration: "45分钟",
            published: "2025年2月",
            link: "a16z.com/podcasts"
        )
    )
}
