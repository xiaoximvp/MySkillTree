# -*- coding: utf-8 -*-
"""生成符合《人类技能设计.md》七域分类法的人类树种子 JSON"""
import json
import re
import uuid

def n(name, icon=None, desc=None, advice=None, category=None, children=None):
    d = {"nodeId": str(uuid.uuid4()), "name": name}
    if icon: d["icon"] = icon
    if desc: d["description"] = desc
    if advice: d["studyAdvice"] = advice
    if category:
        d["category"] = category
    elif children:
        # 大类自动提取分类名：去掉 emoji 前缀（如 "🧠 思维与元认知" -> "思维与元认知"）
        m = re.match(r'^[^\u4e00-\u9fff]*([\u4e00-\u9fff].*)$', name)
        if m: d["category"] = m.group(1).strip()
    if children: d["children"] = children
    return d

def leaf(name, icon, desc, advice):
    return n(name, icon=icon, desc=desc, advice=advice)

tree = [
    # ============ 1. 思维与元认知 ============
    n("🧠 思维与元认知", icon="🧠", children=[
        n("硬技能", icon="psychology", children=[
            leaf("逻辑推理", "code", "演绎、归纳与识别谬误", "练习三段论，熟悉常见逻辑谬误"),
            leaf("批判性思维", "fact_check", "区分事实与观点，评估证据等级", "对信息追问来源与证据强度"),
            leaf("结构化思维", "architecture", "金字塔原理与 MECE 分解", "用金字塔结构组织复杂问题"),
            leaf("决策论", "insights", "决策树、期望值与沉没成本", "重大决策列出选项并算期望值"),
            leaf("概率与统计思维", "calculate", "贝叶斯思维，区分相关与因果", "警惕统计陷阱，先问是否因果"),
            leaf("系统思维", "smart_toy", "整体观与反馈回路", "从系统整体看问题，寻找杠杆点"),
            leaf("第一性原理", "emoji_objects", "回归本质，拆解底层假设", "追问根本假设，不被表象束缚"),
        ]),
        n("软素养", icon="self_improvement", children=[
            leaf("元认知", "psychology_alt", "反思自己的思考过程", "定期复盘自己的决策与学习"),
            leaf("专注力控制", "spa", "深度工作与心流状态", "用番茄工作法练习单任务专注"),
            leaf("成长型思维", "trending_up", "相信能力可以通过努力提升", "把失败当作成长的反馈信号"),
            leaf("抗干扰能力", "block", "在信息洪流中保持专注", "关闭非必要通知，营造无干扰环境"),
            leaf("好奇心", "explore", "主动探索未知领域", "保持提问，主动接触陌生知识"),
        ]),
    ]),
    # ============ 2. 科学与技术 ============
    n("💻 科学与技术", icon="💻", children=[
        n("硬技能", icon="science", children=[
            leaf("数学建模", "calculate", "用数学语言描述现实问题", "从生活问题出发建立简单模型"),
            leaf("实验设计", "biotech", "对照实验与变量控制", "理解控制变量与对照组的意义"),
            leaf("编程思维", "code", "抽象、算法、递归与复用", "用伪代码拆解问题，再落地实现"),
            leaf("数据挖掘", "insights", "从数据中发现规律", "学会清洗数据并做探索性分析"),
            leaf("系统设计", "architecture", "架构设计与工程权衡", "理解可扩展与可维护的取舍"),
            leaf("工程化思维", "build", "可维护、可复用的工程习惯", "写代码时考虑可读性与测试"),
            leaf("量化意识", "trending_up", "用数据说话，用指标衡量", "给关键事项定义可量化指标"),
        ]),
        n("软素养", icon="self_improvement", children=[
            leaf("动手实操", "handyman", "快速做出原型验证想法", "用最小可行原型验证猜想"),
            leaf("技术品味", "design_services", "追求优雅与简洁", "阅读优秀代码，学习好的设计"),
            leaf("学习新技术的能力", "rocket_launch", "快速上手陌生工具", "掌握一套高效自学新技术的流程"),
            leaf("跨界迁移", "translate", "把一个领域的方法用到另一个领域", "主动联想不同领域的共性模式"),
        ]),
    ]),
    # ============ 3. 人文与艺术 ============
    n("🎨 人文与艺术", icon="🎨", children=[
        n("硬技能", icon="palette", children=[
            leaf("写作表达", "edit_note", "清晰、准确地传递思想", "坚持输出，用写作倒逼思考"),
            leaf("公开演讲", "record_voice_over", "有感染力的当众表达", "多练多讲，注意结构与非语言表达"),
            leaf("外语沟通", "translate", "跨语言交流与理解", "沉浸式输入，勇于开口实践"),
            leaf("视觉审美", "palette", "构图、色彩与版式感知", "多看优秀作品，建立审美库"),
            leaf("音乐素养", "music_note", "节奏、旋律与情绪感知", "多听多感受，理解音乐语言"),
            leaf("摄影与影像", "camera", "用镜头捕捉与叙事", "掌握构图与光影基础"),
            leaf("经典研读", "menu_book", "历史、哲学与文学经典", "精读经典，与伟大头脑对话"),
            leaf("设计思维", "design_services", "以人为中心解决问题", "从用户需求出发迭代方案"),
        ]),
        n("软素养", icon="self_improvement", children=[
            leaf("审美感知", "favorite", "发现并欣赏美", "留意日常中的美，建立审美敏感"),
            leaf("共情想象力", "psychology_alt", "理解他人的感受与处境", "主动换位思考，感受他人视角"),
            leaf("叙事能力", "theater_comedy", "把经历讲成动人的故事", "练习讲故事的结构与节奏"),
            leaf("幽默感", "emoji_objects", "用轻松化解紧张与连接", "观察生活，培养松弛感"),
        ]),
    ]),
    # ============ 4. 身体与生命科学 ============
    n("🏃 身体与生命科学", icon="🏃", children=[
        n("硬技能", icon="health_and_safety", children=[
            leaf("营养学基础", "restaurant_menu", "吃什么、怎么吃更健康", "了解宏量营养素与均衡饮食"),
            leaf("运动与体能", "fitness_center", "力量、耐力与柔韧训练", "建立规律运动习惯，循序渐进"),
            leaf("基础急救", "monitor_heart", "止血、包扎与心肺复苏", "参加急救培训，掌握关键步骤"),
            leaf("睡眠管理", "bedtime", "规律作息与高质量睡眠", "固定作息，睡前远离屏幕"),
            leaf("常见病应对", "healing", "家庭常见病的识别与处理", "储备家庭医学常识与常备药"),
            leaf("压力管理", "spa", "识别并调节身心压力", "练习呼吸放松与运动减压"),
        ]),
        n("软素养", icon="self_improvement", children=[
            leaf("本体感知", "directions_run", "觉察自己的身体状态", "运动时关注身体反馈信号"),
            leaf("自律与延迟满足", "track_changes", "克制即时诱惑，坚持长期目标", "从小事练习自控，建立正向反馈"),
            leaf("精力管理", "battery_charging_full", "可持续的工作与休息节奏", "劳逸结合，避免透支精力"),
        ]),
    ]),
    # ============ 5. 社会与财富 ============
    n("🏦 社会与财富", icon="🏦", children=[
        n("硬技能", icon="account_balance", children=[
            leaf("财务与会计基础", "account_balance", "看懂报表与现金流", "学习三张报表的核心逻辑"),
            leaf("经济规律认知", "trending_up", "供需、周期与激励", "理解价格与激励如何驱动行为"),
            leaf("法律基础", "balance", "合同、权益与风险意识", "掌握日常合同与权益常识"),
            leaf("市场营销", "campaign", "理解需求与传播", "从用户视角思考价值传递"),
            leaf("投资理财", "savings", "复利、资产配置与风险管理", "先学资产配置，再谈收益"),
            leaf("谈判技巧", "handshake", "寻求双赢的博弈", "准备充分，聚焦利益而非立场"),
            leaf("个人品牌", "star", "长期积累可信赖的价值", "持续输出，建立专业口碑"),
        ]),
        n("软素养", icon="self_improvement", children=[
            leaf("资源整合", "group", "借力协作成事", "盘点可调用的资源，善于连接"),
            leaf("风险控制", "gavel", "底线思维与对冲", "先想最坏情况，再谈收益"),
            leaf("商业嗅觉", "business_center", "发现需求与机会", "保持对市场与需求的敏感"),
            leaf("长期主义", "timeline", "用复利思维做时间的朋友", "坚持做有长期价值的事"),
        ]),
    ]),
    # ============ 6. 人际与领导力 ============
    n("🤝 人际与领导力", icon="🤝", children=[
        n("硬技能", icon="group", children=[
            leaf("精准倾听", "record_voice_over", "听懂话外之意", "先听完再回应，复述确认理解"),
            leaf("非暴力沟通", "forum", "表达感受与需求", "用观察-感受-需求-请求四步表达"),
            leaf("公开汇报", "campaign", "结构化地向上汇报", "结论先行，用数据支撑"),
            leaf("项目管理", "track_changes", "目标、进度与风险管理", "用清单与里程碑管理任务"),
            leaf("冲突调解", "handshake", "化解分歧，寻求共识", "聚焦共同目标，分离人与事"),
            leaf("教练式指导", "school", "用提问启发他人", "少给答案，多提好问题"),
            leaf("团队协作", "group", "分工、信任与协同", "明确分工，建立可靠协作机制"),
        ]),
        n("软素养", icon="self_improvement", children=[
            leaf("真诚与信任", "favorite", "做可靠的人", "言行一致，兑现承诺"),
            leaf("责任感", "work", "担当与交付", "对自己负责的事负责到底"),
            leaf("团队凝聚力", "group", "营造归属感", "认可他人贡献，营造安全感"),
            leaf("同理心", "psychology_alt", "设身处地理解他人", "先理解，再被理解"),
            leaf("政治智慧", "account_balance", "理解权力与利益格局", "看清组织中的利益关系"),
        ]),
    ]),
    # ============ 7. 精神与存在 ============
    n("🧘 精神与存在", icon="🧘", children=[
        n("硬技能", icon="spa", children=[
            leaf("冥想与正念", "spa", "觉察当下，安顿身心", "每天留几分钟静坐观察呼吸"),
            leaf("时间管理", "timeline", "分清优先级", "用四象限区分重要与紧急"),
            leaf("目标拆解", "track_changes", "把大目标拆成可执行步骤", "用 OKR 把愿景落到季度与周"),
            leaf("自我疗愈", "healing", "疏导情绪，自我关怀", "接纳情绪，建立自我关怀习惯"),
            leaf("习惯养成", "repeat", "用微习惯积累改变", "从小到不可能失败的习惯开始"),
            leaf("复盘反思", "insights", "从经验中学习", "定期复盘，提炼可复用的经验"),
        ]),
        n("软素养", icon="self_improvement", children=[
            leaf("价值观排序", "star", "分清什么更重要", "定期澄清自己的核心价值观"),
            leaf("意义感构建", "emoji_objects", "找到做事的为什么", "追问意义，连接更大的目标"),
            leaf("独处能力", "self_improvement", "与自己安然相处", "享受独处，不依赖外界认可"),
            leaf("面对无常", "spa", "接纳变化与不确定性", "练习放下控制，拥抱变化"),
        ]),
    ]),
]

# 大类与二级节点的说明/建议（叶子已在 leaf() 里定义）
CATEGORY_META = {
    "思维与元认知": ("一切技能的底层操作系统", "先训练逻辑与元认知，再谈其他技能"),
    "科学与技术": ("改造世界的工具", "掌握编程思维与量化意识"),
    "人文与艺术": ("灵魂的容器，输出情绪与审美", "用写作与审美滋养精神世界"),
    "身体与生命科学": ("肉身是灵魂的载体", "规律作息与坚持运动是第一优先级"),
    "社会与财富": ("处理人与资源的关系", "看懂财务报表，理解经济规律"),
    "人际与领导力": ("个体与群体的协作艺术", "先倾听再表达，建立信任"),
    "精神与存在": ("回答为什么而活", "正念与复盘，找到意义感"),
}
SECONDARY_META = {
    "硬技能": ("可习得的工具与方法", "刻意练习，掌握底层范式"),
    "软素养": ("内化的品格与心性", "长期修养，融入日常习惯"),
}

def enrich(nodes):
    """给大类与二级节点补齐 description / studyAdvice"""
    for x in nodes:
        if x.get("children"):
            if x["name"] in SECONDARY_META:
                x.setdefault("description", SECONDARY_META[x["name"]][0])
                x.setdefault("studyAdvice", SECONDARY_META[x["name"]][1])
            else:
                # 大类：按 category 匹配
                cat = x.get("category")
                if cat in CATEGORY_META:
                    x.setdefault("description", CATEGORY_META[cat][0])
                    x.setdefault("studyAdvice", CATEGORY_META[cat][1])
            enrich(x["children"])

enrich(tree)

# 展平统计
total = leaves = 0
def walk(nodes):
    global total, leaves
    for x in nodes:
        total += 1
        if x.get("children"):
            walk(x["children"])
        else:
            leaves += 1
walk(tree)
print(f"大类: {len(tree)}, 总节点: {total}, 叶子: {leaves}")

with open("assets/data/human_skill_tree.json", "w", encoding="utf-8") as f:
    json.dump(tree, f, ensure_ascii=False, indent=2)
print("已写入 assets/data/human_skill_tree.json")
