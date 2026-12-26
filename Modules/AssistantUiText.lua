-- PoE2 assistant (P10): Simplified Chinese for PoB-only interface words that P04/P08 left in
-- English (sidebar stats, calcs page rows and breakdown notes, skills/items/import tabs).
-- Display only; the English keys are what PoB draws. Game terms inside a label follow PoE2DB
-- (编年史) wording, e.g. 精魂, 怒火, 偷取, 回收, 符文结界, 召唤生物, 恍惚, 偏转.
local M = { }

-- Sidebar stats and calcs page row/section labels (merged into AssistantCalcLabels).
M.calc = {
    -- sidebar (BuildDisplayStats)
    ["%Inc Armour from Tree"] = "天赋树护甲提高",
    ["%Inc ES from Tree"] = "天赋树能量护盾提高",
    ["%Inc Evasion from Tree"] = "天赋树闪避提高",
    ["%Inc Mana from Tree"] = "天赋树魔力提高",
    ["Activations per Brand"] = "每个烙印的触发次数",
    ["Attachment Range"] = "附着范围",
    ["Attack Dodge Chance"] = "攻击躲避率",
    ["Aura Duration"] = "光环持续时间",
    ["Aura Effect Mod"] = "光环效果倍率",
    ["Average Burst Damage"] = "平均爆发伤害",
    ["Avg. Mines per Throw"] = "每次投掷平均地雷数",
    ["Avg. Traps per Throw"] = "每次投掷平均陷阱数",
    ["Bounces Count"] = "弹跳次数",
    ["Burning Ground DPS"] = "燃烧地面 DPS",
    ["Caustic Ground DPS"] = "腐蚀地面 DPS",
    ["Channel Time"] = "持续吟唱时间",
    ["Chaos Res. Over Max"] = "混沌抗性溢出",
    ["Cold Max Hit"] = "冰霜最大承伤",
    ["Cold Res. Over Max"] = "冰霜抗性溢出",
    ["Combined DPS"] = "合计 DPS",
    ["Combined Total Damage"] = "合计总伤害",
    ["Corrupting Blood DPS"] = "腐化之血 DPS",
    ["Crit Bifurcate Chance"] = "暴击分叉几率",
    ["Culling DPS"] = "终结 DPS",
    ["Curse Effect Mod"] = "诅咒效果倍率",
    ["Damage inc. Impale"] = "伤害（含穿刺）",
    ["Decay DPS"] = "腐朽 DPS",
    ["Devotion"] = "奉献",
    ["ES Cost per second"] = "每秒能量护盾消耗",
    ["ES Leech/Gain per Hit"] = "每次击中能量护盾偷取／获得",
    ["ES Leech/On Hit Rate"] = "能量护盾偷取／击中回复速率",
    ["ES Recovery"] = "能量护盾回复",
    ["ES Regen"] = "能量护盾再生",
    ["Effective Trigger Rate"] = "有效触发速率",
    ["Enemy Life Equivalent"] = "等效敌人生命",
    ["Energy Shield Cost"] = "能量护盾消耗",
    ["Fire Max Hit"] = "火焰最大承伤",
    ["Fire Res. Over Max"] = "火焰抗性溢出",
    ["Firing Rate"] = "射击速率",
    ["Fork Count"] = "分叉次数",
    ["Full DPS"] = "全部技能 DPS",
    ["Full Dot DPS"] = "全部持续伤害 DPS",
    ["Impale DPS"] = "穿刺 DPS",
    ["Impale Damage"] = "穿刺伤害",
    ["Item Quantity"] = "物品数量",
    ["Item Rarity"] = "物品稀有度",
    ["Life Cost"] = "生命消耗",
    ["Life Cost per second"] = "每秒生命消耗",
    ["Life Leech/Gain per Hit"] = "每次击中生命偷取／获得",
    ["Life Leech/On Hit Rate"] = "生命偷取／击中回复速率",
    ["Life Recoverable"] = "可回复生命",
    ["Life Recovery"] = "生命回复",
    ["Life Regen"] = "生命再生",
    ["Lightning Max Hit"] = "闪电最大承伤",
    ["Lightning Res. Over Max"] = "闪电抗性溢出",
    ["Mana Leech/Gain per Hit"] = "每次击中魔力偷取／获得",
    ["Mana Leech/On Hit Rate"] = "魔力偷取／击中回复速率",
    ["Mana Recovery"] = "魔力回复",
    ["Max Number of Seals"] = "最大封印数",
    ["Melee Evade Chance"] = "近战闪避率",
    ["Mine Throwing Time"] = "地雷投掷时间",
    ["Mirage Burning Ground DPS"] = "幻影燃烧地面 DPS",
    ["Mirage Caustic Ground DPS"] = "幻影腐蚀地面 DPS",
    ["Net Runic Ward Recovery"] = "净符文结界回复",
    ["Pierce Count"] = "穿透次数",
    ["Proj, Split Count"] = "投射物分裂数",
    ["Projectile Evade Chance"] = "投射物闪避率",
    ["PvP Average Damage"] = "PvP 平均伤害",
    ["PvP Hit DPS"] = "PvP 击中 DPS",
    ["PvP Hit Taken"] = "PvP 承受击中",
    ["Quantity Multiplier"] = "数量倍率",
    ["Rage Cost"] = "怒火消耗",
    ["Rage Cost per second"] = "每秒怒火消耗",
    ["Rage Regen"] = "怒火再生",
    ["Recoverable ES"] = "可回复能量护盾",
    ["Reload Time"] = "装填时间",
    ["Reservation DPS"] = "保留 DPS",
    ["Reserve Duration"] = "保留持续时间",
    ["Reserved Darkness"] = "已保留黑暗",
    ["Runic Ward Cost"] = "符文结界消耗",
    ["Runic Ward Cost / s"] = "每秒符文结界消耗",
    ["Runic Ward Recovery"] = "符文结界回复",
    ["Runic Ward Regen"] = "符文结界再生",
    ["Seal Gain Frequency"] = "封印获得频率",
    ["Secondary Duration"] = "次要持续时间",
    ["Skill Cooldown"] = "技能冷却",
    ["Skill Duration"] = "技能持续时间",
    ["Soul Cost"] = "灵魂消耗",
    ["Soul Gain Prevent."] = "灵魂获取阻止时间",
    ["Spell Block Chance"] = "法术格挡率",
    ["Spell Dodge Chance"] = "法术躲避率",
    ["Spell Evade Chance"] = "法术闪避率",
    ["Spell Proj. Evade Chance"] = "法术投射物闪避率",
    ["Spell Suppression Chance"] = "法术压制率",
    ["Stored Uses"] = "储存使用次数",
    ["Sustainable Trauma"] = "可维持创伤",
    ["Time to Gain Max Seals"] = "获得最大封印所需时间",
    ["Total DPS inc. Impale"] = "总 DPS（含穿刺）",
    ["Total Damage per Bleed"] = "每次流血总伤害",
    ["Total Damage per Ignite"] = "每次点燃总伤害",
    ["Total Damage per Poison"] = "每次中毒总伤害",
    ["Total Darkness"] = "黑暗总量",
    ["Total Degen"] = "总流失",
    ["Total DoT DPS"] = "总持续伤害 DPS",
    ["Total Explode Chance"] = "总爆炸几率",
    ["Total Mirage DPS"] = "幻影总 DPS",
    ["Total Net Recovery"] = "总净回复",
    ["Total Wisp DPS"] = "鬼灵总 DPS",
    ["Totem Placement Time"] = "图腾放置时间",
    ["Trap Cooldown"] = "陷阱冷却",
    ["Trap Throwing Time"] = "陷阱投掷时间",
    ["Tribute"] = "贡品",
    ["Uncap. Hit Chance"] = "未封顶命中率",
    ["Unreserved Life"] = "未保留生命",
    ["Unreserved Mana"] = "未保留魔力",
    ["Unreserved Spirit"] = "未保留精魂",
    ["Skill disabled"] = "技能已禁用",
    ["Stages"] = "阶段",

    -- calcs page (CalcSections, CalcsTab)
    ["2 Add. Proj. Chance"] = "额外 2 个投射物几率",
    ["Active Brand Limit"] = "烙印数量上限",
    ["Active Mine Limit"] = "地雷数量上限",
    ["Active Totem Limit"] = "图腾数量上限",
    ["Active Trap Limit"] = "陷阱数量上限",
    ["Aegis"] = "庇护",
    ["Ailment modifiers"] = "异常状态修正",
    ["Anc. Empowerment"] = "先祖强化",
    ["Ancestral Call"] = "先祖呼唤",
    ["Ancestral Cry"] = "先祖战吼",
    ["AncestralEmpower+"] = "先祖强化+",
    ["Area of Effect modifiers"] = "效果范围修正",
    ["Armour Break / hit"] = "每次击中护甲破损",
    ["Aura Uptime"] = "光环覆盖率",
    ["Average Bleed Roll"] = "平均流血掷值",
    ["Average Poison Roll"] = "平均中毒掷值",
    ["Avg. Active Traps"] = "平均生效陷阱数",
    ["Avoid All Dmg Ch."] = "避免全部伤害几率",
    ["Avoid Chaos Chance"] = "避免混沌伤害几率",
    ["Avoid Cold Chance"] = "避免冰霜伤害几率",
    ["Avoid Fire Chance"] = "避免火焰伤害几率",
    ["Avoid Lightning Ch."] = "避免闪电伤害几率",
    ["Avoid Physical Ch."] = "避免物理伤害几率",
    ["Avoid Proj Ch."] = "避免投射物几率",
    ["Battlemage's Cry"] = "战斗法师战吼",
    ["Block Chance Reduction"] = "格挡率降低",
    ["Bolt Count"] = "弩箭数量",
    ["Boosted Attacks"] = "强化攻击",
    ["Brittle Effect Mod"] = "易碎效果倍率",
    ["Burning Ground"] = "燃烧地面",
    ["Burst Damage"] = "爆发伤害",
    ["CWDT Threshold"] = "受伤施放阈值",
    ["Caustic Ground"] = "腐蚀地面",
    ["Chance to Bleed"] = "流血几率",
    ["Chance to Brittle"] = "易碎几率",
    ["Chance to Explode"] = "爆炸几率",
    ["Chance to Freeze"] = "冻结几率",
    ["Chance to Poison"] = "中毒几率",
    ["Chance to Rearm"] = "重新布置几率",
    ["Chance to Sap"] = "精疲力尽几率",
    ["Chance to Scorch"] = "焦灼几率",
    ["Channel time"] = "持续吟唱时间",
    ["Chaos Gain/Flame"] = "每层火焰获得混沌伤害",
    ["Chaos Recoup"] = "混沌回收",
    ["Chaos Taken as"] = "混沌伤害承受为",
    ["Charm Limit"] = "咒符上限",
    ["Chill Effect Mod"] = "冰缓效果倍率",
    ["Cold Recoup"] = "冰霜回收",
    ["Cold Taken as"] = "冰霜伤害承受为",
    ["Configured Brittle"] = "设定的易碎",
    ["Configured Chill"] = "设定的冰缓",
    ["Configured Sap"] = "设定的精疲力尽",
    ["Configured Scorch"] = "设定的焦灼",
    ["Configured Shock"] = "设定的感电",
    ["Corpse Level"] = "灵柩等级",
    ["Corpse Life"] = "灵柩生命",
    ["Crit Impale Chance"] = "暴击穿刺几率",
    ["Culling Strike"] = "终结",
    ["Current"] = "当前",
    ["Current Brittle"] = "当前易碎",
    ["Current Chill"] = "当前冰缓",
    ["Current Sap"] = "当前精疲力尽",
    ["Current Scorch"] = "当前焦灼",
    ["Current Shock"] = "当前感电",
    ["Curse Delay"] = "诅咒延迟",
    ["DPS Multiplier"] = "DPS 倍率",
    ["Debuff Dur. Mult."] = "减益持续时间倍率",
    ["Debuff Effect"] = "减益效果",
    ["Decay"] = "腐朽",
    ["Decay Duration"] = "腐朽持续时间",
    ["Degens"] = "流失",
    ["Detonation Time"] = "引爆时间",
    ["Dmg. Mit. Regen"] = "减伤后再生",
    ["Dmg. of all Bleeds"] = "全部流血伤害",
    ["Dmg. of all Poisons"] = "全部中毒伤害",
    ["Duration"] = "持续时间",
    ["ES % per second"] = "每秒能量护盾比例",
    ["ES Bypass %"] = "穿透能量护盾比例",
    ["ES Cost"] = "能量护盾消耗",
    ["ES Gain Rate"] = "能量护盾获得速率",
    ["ES Gain on Kill"] = "击败获得能量护盾",
    ["ES Gain per Hit"] = "每次击中获得能量护盾",
    ["ES Leech Cap"] = "能量护盾偷取上限",
    ["ES Leech Rate"] = "能量护盾偷取速率",
    ["ES Leech per Hit"] = "每次击中能量护盾偷取",
    ["ES on Block"] = "格挡时能量护盾",
    ["ES on Spell Block"] = "法术格挡时能量护盾",
    ["ES on Suppression"] = "压制时能量护盾",
    ["ES per second"] = "每秒能量护盾",
    ["Eff. Bolt Count"] = "有效弩箭数量",
    ["Eff. Reload Time"] = "有效装填时间",
    ["Eff. Source Rate"] = "有效来源速率",
    ["Effect of Blind"] = "致盲效果",
    ["Effect of Chill"] = "冰缓效果",
    ["Effect of Elusive"] = "灵巧效果",
    ["Ele Recoup"] = "元素回收",
    ["Electrocute Buildup"] = "触电积蓄",
    ["Empowered Attacks"] = "强化攻击",
    ["Empowered Stats"] = "强化属性",
    ["Endurance"] = "耐力球",
    ["Enemy Block"] = "敌人格挡",
    ["Enemy Conversion modifiers"] = "敌人伤害转化修正",
    ["Enemy ES Recovery"] = "敌人能量护盾回复",
    ["Enemy Evasion modifiers"] = "敌人闪避修正",
    ["Enemy Life Recovery"] = "敌人生命回复",
    ["Enemy Mana Recovery"] = "敌人魔力回复",
    ["Enemy PvP Multiplier"] = "敌人 PvP 倍率",
    ["Explosions /s"] = "每秒爆炸次数",
    ["Fire Recoup"] = "火焰回收",
    ["Fire Taken as"] = "火焰伤害承受为",
    ["Fist of War"] = "战争之拳",
    ["Freeze Buildup"] = "冻结积蓄",
    ["Frenzy"] = "狂怒球",
    ["Frost Shield"] = "冰霜护盾",
    ["Gem Quality"] = "宝石品质",
    ["Generic Flask Charges/s"] = "药剂每秒充能",
    ["Generic Flask Effect"] = "药剂效果",
    ["Generic Flask Recovery Rate"] = "药剂回复速度",
    ["Guaranteed Brittles"] = "必定易碎",
    ["Guaranteed Chills"] = "必定冰缓",
    ["Guaranteed Saps"] = "必定精疲力尽",
    ["Guaranteed Scorches"] = "必定焦灼",
    ["Guaranteed Shocks"] = "必定感电",
    ["Guard"] = "防卫",
    ["Hit Over Time Avg."] = "延后承受击中平均值",
    ["Hit Over Time Max."] = "延后承受击中最大值",
    ["IIQ for Normal Mobs"] = "普通怪物物品数量",
    ["IIR for Magic Mobs"] = "魔法怪物物品稀有度",
    ["Ice Crystal Life"] = "冰晶生命",
    ["Impale"] = "穿刺",
    ["Inc. Magic Effect"] = "魔法效果提高",
    ["Inc. Recovery"] = "回复提高",
    ["Inc. Recovery Rate"] = "回复速度提高",
    ["Inc. Reload Speed"] = "装填速度提高",
    ["Increased Energy Shield Recovery"] = "能量护盾回复提高",
    ["Increased Energy Shield Regeneration Rate"] = "能量护盾再生率提高",
    ["Increased Life Recovery"] = "生命回复提高",
    ["Increased Life Regeneration Rate"] = "生命再生率提高",
    ["Increased Mana Recovery"] = "魔力回复提高",
    ["Increased Rage Regeneration Rate"] = "怒火再生率提高",
    ["Increased Runic Ward Recovery"] = "符文结界回复提高",
    ["Infernal Cry"] = "炽焰战吼",
    ["Inherent Rage Loss"] = "固有怒火流失",
    ["Interrupt Avoid Ch."] = "避免打断几率",
    ["Intimidating Cry"] = "威吓战吼",
    ["Knockback Chance"] = "击退几率",
    ["Knockback Dist."] = "击退距离",
    ["Leech & Gain on Hit"] = "偷取与击中获得",
    ["Leech Conversion"] = "偷取转化",
    ["Life % Cost"] = "生命百分比消耗",
    ["Life % per second"] = "每秒生命比例",
    ["Life Flask Charges/s"] = "生命药剂每秒充能",
    ["Life Flask Recovery Rate"] = "生命药剂回复速度",
    ["Life Gain Rate"] = "生命获得速率",
    ["Life Gain on Kill"] = "击败获得生命",
    ["Life Gain per Hit"] = "每次击中获得生命",
    ["Life Leech Cap"] = "生命偷取上限",
    ["Life Leech Rate"] = "生命偷取速率",
    ["Life Leech per Hit"] = "每次击中生命偷取",
    ["Life Leech/Flame"] = "每层火焰生命偷取",
    ["Life Reserve Mod"] = "生命保留倍率",
    ["Life on Block"] = "格挡时生命",
    ["Life on Suppression"] = "压制时生命",
    ["Life per Remnant"] = "每个残片生命",
    ["Life per second"] = "每秒生命",
    ["Light Recoup"] = "闪电回收",
    ["Lightning Taken as"] = "闪电伤害承受为",
    ["Link Effect Mod"] = "链接效果倍率",
    ["Magic Utility Flask Effect"] = "魔法功能药剂效果",
    ["Main Hand"] = "主手",
    ["Main hand modifiers"] = "主手修正",
    ["Mana % Cost"] = "魔力百分比消耗",
    ["Mana % per second"] = "每秒魔力比例",
    ["Mana Flask Charges/s"] = "魔力药剂每秒充能",
    ["Mana Flask Recovery Rate"] = "魔力药剂回复速度",
    ["Mana Gain Rate"] = "魔力获得速率",
    ["Mana Gain on Kill"] = "击败获得魔力",
    ["Mana Gain per Hit"] = "每次击中获得魔力",
    ["Mana Leech Cap"] = "魔力偷取上限",
    ["Mana Leech Rate"] = "魔力偷取速率",
    ["Mana Leech per Hit"] = "每次击中魔力偷取",
    ["Mana Leech/Flame"] = "每层火焰魔力偷取",
    ["Mana Reserve Mod"] = "魔力保留倍率",
    ["Mana on Block"] = "格挡时魔力",
    ["Mana per Remnant"] = "每个残片魔力",
    ["Mark Effect Mod"] = "印记效果倍率",
    ["Mark Limit"] = "印记上限",
    ["Max"] = "最大",
    ["Max Bleed Stacks"] = "最大流血层数",
    ["Max Impale Stacks"] = "最大穿刺层数",
    ["Max Poison Stacks"] = "最大中毒层数",
    ["Max Sust. Fuses"] = "最大可维持引信",
    ["Maximum Brittle"] = "最大易碎",
    ["Maximum Chill"] = "最大冰缓",
    ["Maximum Rage"] = "怒火上限",
    ["Maximum Sap"] = "最大精疲力尽",
    ["Maximum Scorch"] = "最大焦灼",
    ["Mind over Matter %"] = "心灵升华比例",
    ["Mine Aura Radius"] = "地雷光环半径",
    ["Mine Deton. Radius"] = "地雷引爆半径",
    ["Mine Throw Rate"] = "地雷投掷速率",
    ["Mine Throw Time"] = "地雷投掷时间",
    ["More Energy Shield Recovery"] = "能量护盾回复总增",
    ["More Energy Shield Regeneration Rate"] = "能量护盾再生率总增",
    ["More Life Recovery"] = "生命回复总增",
    ["More Life Regeneration Rate"] = "生命再生率总增",
    ["More Mana Recovery"] = "魔力回复总增",
    ["More Rage Regeneration Rate"] = "怒火再生率总增",
    ["More Recovery"] = "回复总增",
    ["More Reload Speed"] = "装填速度总增",
    ["More Runic Ward Recovery"] = "符文结界回复总增",
    ["Net Avg."] = "净平均值",
    ["Net Max."] = "净最大值",
    ["No Ammo Consume"] = "不消耗弹药几率",
    ["Normal Hits/Cast"] = "每次施放普通击中数",
    ["Off Hand"] = "副手",
    ["Off hand modifiers"] = "副手修正",
    ["Overlap Chance"] = "重叠几率",
    ["Override"] = "覆盖值",
    ["Parry Duration"] = "招架持续时间",
    ["Parry Effect Mod"] = "招架效果倍率",
    ["Parry Magnitude"] = "招架强度",
    ["Parry Range"] = "招架范围",
    ["Parry Range Proj"] = "招架投射物范围",
    ["Perfect Timing"] = "完美时机",
    ["Phys Recoup"] = "物理回收",
    ["Physical Taken as"] = "物理伤害承受为",
    ["Pin Buildup"] = "定身积蓄",
    ["Power"] = "暴击球",
    ["Presence Mod"] = "在场倍率",
    ["Prevented Life Loss"] = "避免的生命损失",
    ["Pulses Per Trap"] = "每个陷阱脉冲次数",
    ["PvP Average Dmg"] = "PvP 平均伤害",
    ["PvP Hit taken"] = "PvP 承受击中",
    ["PvP Multiplier"] = "PvP 倍率",
    ["Rage Effect"] = "怒火效果",
    ["Rage Loss Delay"] = "怒火流失延迟",
    ["Rage per second"] = "每秒怒火",
    ["Rallying Cry"] = "集结战吼",
    ["Range modifiers"] = "范围修正",
    ["Recoup"] = "回收",
    ["Recoup Avg."] = "回收平均值",
    ["Recoup Max."] = "回收最大值",
    ["Reflect taken"] = "承受反射",
    ["Remnant Effect Mod"] = "残片效果倍率",
    ["Repeat Count"] = "重复次数",
    ["Reserve Uptime"] = "保留覆盖率",
    ["Runic Ward % Cost"] = "符文结界百分比消耗",
    ["Runic Ward / s"] = "每秒符文结界",
    ["Runic Ward on Block"] = "格挡时符文结界",
    ["Sap Effect Mod"] = "精疲力尽效果倍率",
    ["Scorch Effect Mod"] = "焦灼效果倍率",
    ["Seal Gain Rate"] = "封印获得速率",
    ["Secondary Radius"] = "次要半径",
    ["Secondary Uptime"] = "次要覆盖率",
    ["Seismic Cry"] = "震地战吼",
    ["Self hit Damage"] = "自身击中伤害",
    ["Shock Stacks"] = "感电层数",
    ["Skill Damage over Time"] = "技能持续伤害",
    ["Skill DoT DPS"] = "技能持续伤害 DPS",
    ["Skill PvP Average Hit"] = "技能 PvP 平均击中",
    ["Skill PvP DPS"] = "技能 PvP DPS",
    ["Skill Trigger Rate"] = "技能触发速率",
    ["Small Explosions"] = "小型爆炸",
    ["Soul Link"] = "灵魂链接",
    ["Spectre Ally"] = "灵体友军",
    ["Spell Evade Ch."] = "法术闪避率",
    ["Spell Proj. Evade Ch."] = "法术投射物闪避率",
    ["Spell Suppression"] = "法术压制",
    ["Spendable"] = "可消耗",
    ["Spirit % Cost"] = "精魂百分比消耗",
    ["Spirit Cost"] = "精魂消耗",
    ["Split Count"] = "分裂数",
    ["Stacks on Enemy"] = "敌人身上层数",
    ["Strike Targets"] = "打击目标数",
    ["Stun Avoid Chance"] = "避免晕眩几率",
    ["Super Hits/Cast"] = "每次施放强力击中数",
    ["Suppression Ch."] = "压制率",
    ["Suppression Effect"] = "压制效果",
    ["Surrounded Mod"] = "被包围倍率",
    ["Taken as Chaos"] = "承受为混沌伤害",
    ["Taken as Cold"] = "承受为冰霜伤害",
    ["Taken as Fire"] = "承受为火焰伤害",
    ["Taken as Lightning"] = "承受为闪电伤害",
    ["Taken as Physical"] = "承受为物理伤害",
    ["Tertiary Duration"] = "第三持续时间",
    ["Tertiary Radius"] = "第三半径",
    ["Tertiary Uptime"] = "第三覆盖率",
    ["Total Firing Time"] = "总射击时间",
    ["Total Multiplier"] = "总倍率",
    ["Total Recoverable"] = "总可回复",
    ["Total Scorch"] = "总焦灼",
    ["Total Shock"] = "总感电",
    ["Totem Ally"] = "图腾友军",
    ["Totem Armour"] = "图腾护甲",
    ["Totem Block Chance"] = "图腾格挡率",
    ["Totem Chaos Res"] = "图腾混沌抗性",
    ["Totem Cold Res"] = "图腾冰霜抗性",
    ["Totem Dur. Mod"] = "图腾持续时间倍率",
    ["Totem Duration"] = "图腾持续时间",
    ["Totem ES"] = "图腾能量护盾",
    ["Totem Fire Res"] = "图腾火焰抗性",
    ["Totem Life"] = "图腾生命",
    ["Totem Life Mod"] = "图腾生命倍率",
    ["Totem Light. Res"] = "图腾闪电抗性",
    ["Totem Place Time"] = "图腾放置时间",
    ["Totem modifiers"] = "图腾修正",
    ["Trap Throw Rate"] = "陷阱投掷速率",
    ["Trap Throw Time"] = "陷阱投掷时间",
    ["Trap Trigg. Radius"] = "陷阱触发半径",
    ["Trigger Rate Cap"] = "触发速率上限",
    ["Tvalue Override (ms)"] = "T 值覆盖（毫秒）",
    ["Uptime"] = "覆盖率",
    ["Utility Flask Charges/s"] = "功能药剂每秒充能",
    ["Vaal Rejuv. Totem"] = "瓦尔复苏图腾",
    ["Warcry Effect Mod"] = "战吼效果倍率",
    ["Wave Pulse Rate"] = "波动脉冲速率",
    ["Combat Buffs"] = "战斗增益",
}

-- P08 labels whose game term differs from PoE2DB wording; these replace the P08 entries.
M.corrections = {
    ["Stun Buildup"] = "晕眩积蓄",
    ["Chance to Daze"] = "恍惚几率",
    ["Hinder Immune"] = "免疫缓速",
    ["Presence Radius"] = "在场范围",
    ["Recoup and Hit Taken Over Time"] = "回收与延后承受的击中伤害",
    ["FasterRecoup"] = "回收加速",
    ["Faster Recoup"] = "回收加速",
    ["Deflection"] = "偏转",
    ["Deflection Rating"] = "偏转值",
    ["Deflect Chance"] = "偏转率",
    ["Deflect Effect"] = "偏转效果",
    ["Eva. as Deflection"] = "闪避转偏转",
    ["Arm. as Deflection"] = "护甲转偏转",
    ["Charms"] = "咒符",
    ["Show Minion Stats"] = "显示召唤生物属性",
    ["Minion"] = "召唤生物",
    ["Minion Skill"] = "召唤生物技能",
    ["Minion Skill Stat Set"] = "召唤生物技能参数组",
    ["Active Minion Limit"] = "召唤生物数量上限",
    ["Minion Revival Time"] = "召唤生物复活时间",
    ["Show stats for the minion instead of the player."] = "切换为显示召唤生物的统计数据。",
    ["Magnitude Effect"] = "强度倍率",
}

-- Breakdown notes, drawn grey after a formula: "x 0.25 ^8(damage from crits)".
M.notes = {
    ["1 - chance to avoid stun"] = "1 - 避免晕眩几率",
    ["100 - movement speed penalty"] = "100 - 移动速度惩罚",
    ["Base Crystal Life"] = "冰晶基础生命",
    ["Base Revival Time"] = "基础复活时间",
    ["Base Timing"] = "基础时机",
    ["Base chance"] = "基础几率",
    ["Capped ailment DPS"] = "封顶后的异常状态 DPS",
    ["Capped ailment DPS Range"] = "封顶后的异常状态 DPS 范围",
    ["Chance to even be hit"] = "被击中的几率",
    ["DPS multiplier for this skill"] = "该技能的 DPS 倍率",
    ["DPS of all stacks"] = "全部层数的 DPS",
    ["Damage per Instance"] = "每个实例的伤害",
    ["Duration / Attack Time"] = "持续时间 / 攻击时间",
    ["Effective chance to trigger"] = "有效触发几率",
    ["Effective source rate"] = "有效来源速率",
    ["Estimated impact of linked spells"] = "链接法术的估计影响",
    ["Estimated impact of skill rotation, cooldown alignment and trigger chance"] = "技能轮换、冷却对齐与触发几率的估计影响",
    ["Ice Crystal Life"] = "冰晶生命",
    ["If a curse expires instantly curse expiration is equivalent to curse replacement"] = "诅咒立即到期时，到期等同于被替换",
    ["In game source skill usage duration in seconds"] = "游戏内来源技能的使用时长（秒）",
    ["MH average physical hit before mitigation"] = "主手减伤前平均物理击中",
    ["MH chance to hit"] = "主手命中率",
    ["MH impale damage multiplier"] = "主手穿刺伤害倍率",
    ["Mana Cost of triggered"] = "被触发技能的魔力消耗",
    ["Mana cost of trigger source"] = "触发来源的魔力消耗",
    ["Manaforged threshold multiplier"] = "魔力锻造阈值倍率",
    ["Manaforged trigger threshold"] = "魔力锻造触发阈值",
    ["Negative resistance unaffected by penetration"] = "负抗性不受穿透影响",
    ["Number of mitigated hits"] = "减伤后的击中次数",
    ["OH average physical hit before mitigation"] = "副手减伤前平均物理击中",
    ["OH chance to hit"] = "副手命中率",
    ["OH impale damage multiplier"] = "副手穿刺伤害倍率",
    ["Penetration cannot bring resistances below 0"] = "穿透不能把抗性降到 0 以下",
    ["Perfect Timing Window"] = "完美时机窗口",
    ["Power / per = base"] = "威力 / 每 = 基础",
    ["Shattershard duration"] = "碎片持续时间",
    ["Skill usages required"] = "所需技能使用次数",
    ["Total Revival Time"] = "总复活时间",
    ["Trigger bots effectively cause the skill to trigger twice"] = "触发机器人实际上使技能触发两次",
    ["Uncapped ailment DPS Range"] = "未封顶的异常状态 DPS 范围",
    ["Uncapped raw ailment DPS"] = "未封顶的原始异常状态 DPS",
    ["action speed modifier"] = "行动速度倍率",
    ["activation modifier"] = "触发倍率",
    ["added damage"] = "附加伤害",
    ["added damage multiplier"] = "附加伤害倍率",
    ["additional extra damage"] = "额外附加伤害",
    ["additional mine thrown"] = "额外投掷的地雷",
    ["adjusted for server tick rate"] = "按服务器刷新率调整",
    ["aggregated max warcry exerted effect modifier"] = "战吼强化效果最大合计倍率",
    ["aggregated warcry exerted effect modifier"] = "战吼强化效果合计倍率",
    ["ailment DPS Range"] = "异常状态 DPS 范围",
    ["ailment duration"] = "异常状态持续时间",
    ["ailment effect modifier"] = "异常状态效果倍率",
    ["ailment magnitude effect"] = "异常状态强度倍率",
    ["ailment stacks config override"] = "配置覆盖的异常状态层数",
    ["ancestral call effect modifier"] = "先祖呼唤效果倍率",
    ["ancestral empowerment combined effect modifier"] = "先祖强化合计效果倍率",
    ["ancestral empowerment effect modifier"] = "先祖强化效果倍率",
    ["attack rate"] = "攻击速率",
    ["attack speed"] = "攻击速度",
    ["attack time"] = "攻击时间",
    ["attack time per stage"] = "每阶段攻击时间",
    ["attacks per second"] = "每秒攻击次数",
    ["aura effect modifier"] = "光环效果倍率",
    ["average"] = "平均",
    ["average Boosted damage"] = "平均强化伤害",
    ["average damage"] = "平均伤害",
    ["average damage multiplier per ally"] = "每个友军的平均伤害倍率",
    ["average energy shield recoup"] = "平均能量护盾吸纳",
    ["average exerted damage"] = "平均强化伤害",
    ["average from crits"] = "暴击平均值",
    ["average from non-crits"] = "非暴击平均值",
    ["average hit"] = "平均击中",
    ["average instances"] = "平均实例数",
    ["average life lost over time"] = "平均延后损失生命",
    ["average life recoup"] = "平均生命回收",
    ["average mana recoup"] = "平均魔力吸纳",
    ["average physical hit before mitigation"] = "减伤前平均物理击中",
    ["average pvp hit"] = "平均 PvP 击中",
    ["average warcry cooldown"] = "平均战吼冷却",
    ["avg ailment stacks"] = "平均异常状态层数",
    ["base"] = "基础值",
    ["base cast time"] = "基础施法时间",
    ["base chaos gain per flame"] = "每层火焰基础混沌伤害获得",
    ["base cooldown of trigger"] = "触发技能的基础冷却",
    ["base cooldown of triggered skill"] = "被触发技能的基础冷却",
    ["base corpse life"] = "灵柩基础生命",
    ["base damage multiplier"] = "基础伤害倍率",
    ["base damage per second"] = "基础每秒伤害",
    ["base duration"] = "基础持续时间",
    ["base life leech per flame"] = "每层火焰基础生命偷取",
    ["base life per remnant"] = "每个残片基础生命",
    ["base magnitude"] = "基础强度",
    ["base mana leech per flame"] = "每层火焰基础魔力偷取",
    ["base mana per remnant"] = "每个残片基础魔力",
    ["base parry range for non-projectiles"] = "非投射物的基础招架范围",
    ["base parry range for projectiles"] = "投射物的基础招架范围",
    ["base placement speed"] = "基础放置速度",
    ["base radius"] = "基础半径",
    ["base reload rate"] = "基础装填速率",
    ["base reload time"] = "基础装填时间",
    ["base threshold"] = "基础阈值",
    ["base throwing rate"] = "基础投掷速率",
    ["base throwing time"] = "基础投掷时间",
    ["base value"] = "基础值",
    ["biggest of trigger cooldown and triggered skill cooldown"] = "触发冷却与被触发技能冷却中较大者",
    ["block effect"] = "格挡效果",
    ["bolt count"] = "弩箭数量",
    ["buff expiration multiplier"] = "增益到期倍率",
    ["burn rate modifier"] = "燃烧速率倍率",
    ["can be changed in the Configuration tab"] = "可在配置页修改",
    ["can be overridden in the Configuration tab"] = "可在配置页覆盖",
    ["cast rate"] = "施法速率",
    ["cast time"] = "施法时间",
    ["cast time per stage"] = "每阶段施法时间",
    ["casts per second"] = "每秒施法次数",
    ["chance at least one crit roll succeeds"] = "至少一次暴击判定成功的几率",
    ["chance both crit rolls succeed"] = "两次暴击判定均成功的几率",
    ["chance for avoidance to fail"] = "避免失败的几率",
    ["chance for block to fail"] = "格挡失败的几率",
    ["chance for damage avoidance to fail"] = "伤害避免失败的几率",
    ["chance for dodge to fail"] = "躲避失败的几率",
    ["chance for evasion to fail"] = "闪避失败的几率",
    ["chance from crits"] = "暴击带来的几率",
    ["chance from non-crits"] = "非暴击带来的几率",
    ["chance to apply"] = "施加几率",
    ["chance to double stun duration"] = "晕眩时间翻倍几率",
    ["chance to hit"] = "命中率",
    ["chance to not consume"] = "不消耗几率",
    ["chance to reload instantly"] = "立即装填几率",
    ["chance to trigger"] = "触发几率",
    ["channel time multiplier"] = "持续吟唱时间倍率",
    ["combined ancestral boost damage multiplier x uptime ratio"] = "先祖强化合计伤害倍率 x 覆盖率",
    ["converted from"] = "转化自",
    ["converted to"] = "转化为",
    ["corpse maximum life increases"] = "灵柩生命上限提高",
    ["cost multiplier"] = "消耗倍率",
    ["crit Bifurcates effect"] = "暴击分叉效果",
    ["crit chance"] = "暴击率",
    ["critical cull override"] = "暴击终结覆盖",
    ["cull override"] = "终结覆盖",
    ["current config"] = "当前配置",
    ["damage converted from other damage types"] = "由其他伤害类型转化的伤害",
    ["damage from crits"] = "暴击伤害部分",
    ["damage from non-crits"] = "非暴击伤害部分",
    ["damage gained as chaos per flame"] = "每层火焰获得的额外混沌伤害",
    ["damage gained from other damage types"] = "由其他伤害类型获得的伤害",
    ["debuff expires slower/faster"] = "减益到期变慢／变快",
    ["deflect effect"] = "偏转效果",
    ["degen"] = "流失",
    ["delay modifier"] = "延迟倍率",
    ["distance penalty"] = "距离惩罚",
    ["dot multiplier for crits"] = "暴击的持续伤害倍率",
    ["dot multiplier for non-crits"] = "非暴击的持续伤害倍率",
    ["double damage multiplier"] = "双倍伤害倍率",
    ["dps multiplier for this skill"] = "该技能的 DPS 倍率",
    ["due to dual wielding"] = "因双持",
    ["duration"] = "持续时间",
    ["duration modifier"] = "持续时间倍率",
    ["eff. attack rate"] = "有效攻击速率",
    ["eff. attack time"] = "有效攻击时间",
    ["eff. bolt count"] = "有效弩箭数量",
    ["eff. reload time"] = "有效装填时间",
    ["effect modifiers"] = "效果倍率",
    ["effective DPS modifier"] = "有效 DPS 倍率",
    ["effective DPS modifier from enemy debuffs"] = "敌人减益带来的有效 DPS 倍率",
    ["effective bolt count"] = "有效弩箭数量",
    ["effective enemy stun damage"] = "敌人有效晕眩伤害",
    ["effective movement speed modifier"] = "有效移动速度倍率",
    ["effective reload time"] = "有效装填时间",
    ["effective skill cooldown for trigger purposes"] = "用于触发计算的有效技能冷却",
    ["effective trigger cooldown"] = "有效触发冷却",
    ["enemy action speed"] = "敌人行动速度",
    ["extra crit damage"] = "额外暴击伤害",
    ["faster start"] = "更快开始",
    ["final cooldown of trigger"] = "触发技能的最终冷却",
    ["final cooldown of triggered skill"] = "被触发技能的最终冷却",
    ["final portion taken by petrified blood"] = "石化之血最终承担部分",
    ["final radius modifier"] = "最终半径倍率",
    ["firing rate"] = "射击速率",
    ["first hit"] = "首次击中",
    ["fist of war effect modifier"] = "战争之拳效果倍率",
    ["flat added cooldown"] = "固定附加冷却",
    ["focus base cooldown"] = "专注基础冷却",
    ["from config"] = "来自配置",
    ["frost shield limit"] = "冰霜护盾上限",
    ["guard limit"] = "防卫上限",
    ["hit rate"] = "击中速率",
    ["hit time"] = "击中时间",
    ["hit time + cooldown"] = "击中时间 + 冷却",
    ["hit time override"] = "击中时间覆盖",
    ["hits per second"] = "每秒击中次数",
    ["hits per triggered skill cast"] = "每次触发施放的击中数",
    ["hits twice per attack"] = "每次攻击击中两次",
    ["ignite damage per second"] = "点燃每秒伤害",
    ["impale chance"] = "穿刺几率",
    ["impale damage multiplier"] = "穿刺伤害倍率",
    ["impale enemy damage taken"] = "穿刺敌人承受伤害",
    ["impale enemy physical damage reduction"] = "穿刺敌人物理伤害减免",
    ["inc"] = "提高",
    ["increased activation frequency"] = "触发频率提高",
    ["increased cull threshold"] = "终结阈值提高",
    ["increased duration"] = "持续时间延长",
    ["increased effectiveness"] = "效能提高",
    ["increased magnitude"] = "强度提高",
    ["increased threshold"] = "阈值提高",
    ["increased/reduced"] = "提高／降低",
    ["increased/reduced block recovery"] = "格挡回复提高／降低",
    ["increased/reduced cast speed"] = "施法速度提高／降低",
    ["increased/reduced cooldown recovery"] = "冷却回复提高／降低",
    ["increased/reduced damage taken"] = "承受伤害提高／降低",
    ["increased/reduced detonation time"] = "引爆时间提高／降低",
    ["increased/reduced duration"] = "持续时间提高／降低",
    ["increased/reduced effect of chill"] = "冰缓效果提高／降低",
    ["increased/reduced enemy stun recovery"] = "敌人晕眩回复提高／降低",
    ["increased/reduced extra crit damage taken by enemy"] = "敌人承受额外暴击伤害提高／降低",
    ["increased/reduced gain frequency"] = "获得频率提高／降低",
    ["increased/reduced penalty"] = "惩罚提高／降低",
    ["increased/reduced placement speed"] = "放置速度提高／降低",
    ["increased/reduced recovery"] = "回复提高／降低",
    ["increased/reduced stun duration"] = "晕眩时间提高／降低",
    ["increased/reduced throwing speed"] = "投掷速度提高／降低",
    ["inflicting as though dealing more damage"] = "视为造成更多伤害来施加",
    ["initial portion taken by petrified blood"] = "石化之血初始承担部分",
    ["instance duration"] = "实例持续时间",
    ["inverted hit after penetration"] = "穿透后的反向击中",
    ["leech rate modifier"] = "偷取速率倍率",
    ["level from corruption"] = "腐化带来的等级",
    ["level from gem"] = "宝石等级",
    ["level from items"] = "装备带来的等级",
    ["level from support"] = "辅助带来的等级",
    ["life leech per flame"] = "每层火焰生命偷取",
    ["life multiplier for this totem type"] = "该类图腾的生命倍率",
    ["life per remnant"] = "每个残片生命",
    ["lower of cast rates"] = "两者中较低的施法速率",
    ["main hand"] = "主手",
    ["mana cost conversion"] = "魔力消耗转化",
    ["mana leech per flame"] = "每层火焰魔力偷取",
    ["mana per remnant"] = "每个残片魔力",
    ["max number of stacks"] = "最大层数",
    ["maximum energy shield"] = "能量护盾上限",
    ["maximum life"] = "生命上限",
    ["maximum mana"] = "魔力上限",
    ["minimum channel time"] = "最短持续吟唱时间",
    ["minions per cast"] = "每次施放的召唤生物数",
    ["modifier"] = "倍率",
    ["modifiers to damage taken"] = "承受伤害修正",
    ["modifiers to enemy damage"] = "敌人伤害修正",
    ["more"] = "总增",
    ["more activation frequency"] = "触发频率总增",
    ["more magnitude"] = "强度总增",
    ["more threshold"] = "阈值总增",
    ["more/less"] = "总增／总降",
    ["more/less cost"] = "消耗总增／总降",
    ["more/less damage taken"] = "承受伤害总增／总降",
    ["more/less detonation time"] = "引爆时间总增／总降",
    ["more/less duration"] = "持续时间总增／总降",
    ["more/less effect of chill"] = "冰缓效果总增／总降",
    ["more/less penalty"] = "惩罚总增／总降",
    ["more/less placement speed"] = "放置速度总增／总降",
    ["more/less stun duration"] = "晕眩时间总增／总降",
    ["more/less throwing speed"] = "投掷速度总增／总降",
    ["movement speed modifier"] = "移动速度倍率",
    ["movement speed penalty"] = "移动速度惩罚",
    ["movement speed penalty from using skill"] = "使用技能的移动速度惩罚",
    ["movement speed while casting"] = "施法时移动速度",
    ["multiplier"] = "倍率",
    ["multiplier from Unleash"] = "释放带来的倍率",
    ["negative resistance unaffected by penetration"] = "负抗性不受穿透影响",
    ["non-inverted hit after penetration"] = "穿透后的非反向击中",
    ["number of empowered"] = "被强化次数",
    ["number of exerts"] = "强化次数",
    ["number of hits"] = "击中次数",
    ["number of repeats"] = "重复次数",
    ["number of stacks, can be overridden in the Configuration tab"] = "层数，可在配置页覆盖",
    ["of cast time"] = "的施法时间",
    ["off hand"] = "副手",
    ["over 4 seconds"] = "4 秒内",
    ["overflow recovery"] = "溢出回复",
    ["overridden from the Configuration tab"] = "已在配置页覆盖",
    ["override"] = "覆盖值",
    ["penetration"] = "穿透",
    ["percent as Burning ground"] = "燃烧地面比例",
    ["percent as Caustic ground"] = "腐蚀地面比例",
    ["percent of damage recouped"] = "伤害回收比例",
    ["percent of damage taken from Sacrifice of Flesh"] = "血肉献祭承担的伤害比例",
    ["percent of damage taken from petrified blood"] = "石化之血承担的伤害比例",
    ["percentage of energy shield to maximum leech rate"] = "能量护盾转最大偷取速率比例",
    ["percentage of life to maximum leech rate"] = "生命转最大偷取速率比例",
    ["percentage of mana to maximum leech rate"] = "魔力转最大偷取速率比例",
    ["portion not already taken over time"] = "未延后承受的部分",
    ["portion of damage from crits"] = "暴击伤害占比",
    ["portion of damage from non-crits"] = "非暴击伤害占比",
    ["portion of instances created by crits"] = "暴击产生的实例占比",
    ["portion of instances created by main hand"] = "主手产生的实例占比",
    ["portion of instances created by non-crits"] = "非暴击产生的实例占比",
    ["portion of instances created by off hand"] = "副手产生的实例占比",
    ["portion of life on low life"] = "低血时的生命比例",
    ["portion taken from frost shield"] = "冰霜护盾承担部分",
    ["portion taken from guard"] = "防卫承担部分",
    ["portion taken from life"] = "生命承担部分",
    ["portion taken from life and energy shield"] = "生命和能量护盾承担部分",
    ["portion taken from mana"] = "魔力承担部分",
    ["portion taken over 4 seconds instead"] = "改为 4 秒内承受的部分",
    ["pre-bifurcate crit chance"] = "分叉前暴击率",
    ["quality from gem"] = "宝石品质",
    ["quality from global modifiers"] = "全局修正带来的品质",
    ["quality from supports"] = "辅助带来的品质",
    ["quantity multiplier for this skill"] = "该技能的数量倍率",
    ["rate modifier"] = "速率倍率",
    ["recovery"] = "回复",
    ["recovery rate modifier"] = "回复速度倍率",
    ["regeneration rate modifier"] = "再生速率倍率",
    ["reload rate"] = "装填速率",
    ["reload time"] = "装填时间",
    ["remnant effect modifier"] = "残片效果倍率",
    ["repeat count"] = "重复次数",
    ["repeat damage total"] = "重复伤害合计",
    ["repeat penalty"] = "重复惩罚",
    ["repeated attacks/casts do not count as they don't use mana"] = "重复的攻击／施法不消耗魔力，不计入",
    ["repeats"] = "重复",
    ["reservation efficiency"] = "保留效能",
    ["resistance"] = "抗性",
    ["resistance ignored"] = "忽略的抗性",
    ["second per attack"] = "每次攻击秒数",
    ["single poison damage per second"] = "单层中毒每秒伤害",
    ["size of leech destination pool"] = "偷取目标池大小",
    ["skill alternates weapons"] = "技能交替使用武器",
    ["skill cooldown"] = "技能冷却",
    ["skill duration"] = "技能持续时间",
    ["skill hits once with each weapon"] = "技能每把武器各击中一次",
    ["skill hits with both weapons at once"] = "技能同时用两把武器击中",
    ["skills are only triggered on activation thus we add focus duration"] = "技能只在启动时触发，因此加上专注持续时间",
    ["source curse duration"] = "来源诅咒持续时间",
    ["source damage"] = "来源伤害",
    ["source damage from crits"] = "暴击来源伤害",
    ["source damage from non-crits"] = "非暴击来源伤害",
    ["square root of area of effect modifier"] = "效果范围倍率的平方根",
    ["stored damage"] = "储存伤害",
    ["stun multiplier"] = "晕眩倍率",
    ["stun threshold"] = "晕眩阈值",
    ["sum of triggered curse and hexblast cast time"] = "被触发诅咒与魔蛊爆破施法时间之和",
    ["suppression effect"] = "压制效果",
    ["taken from deflected hits, scaled by deflect chance"] = "来自被偏转的击中，按偏转率折算",
    ["taken from hits"] = "来自击中",
    ["the calculated number of exerted attacks happens every cooldown + duration"] = "计算出的强化攻击次数每隔（冷却 + 持续时间）发生一次",
    ["this skill adds cast time to cooldown when triggered"] = "该技能被触发时把施法时间计入冷却",
    ["threshold modifier"] = "阈值倍率",
    ["time per bolt"] = "每发弩箭时间",
    ["total"] = "合计",
    ["total attack time"] = "总攻击时间",
    ["total average number of hits you can take"] = "平均可承受的击中总数",
    ["total burst damage"] = "总爆发伤害",
    ["total damage"] = "总伤害",
    ["total damage mitigated pseudo recoup amount"] = "减免伤害的等效回收量",
    ["total damage prevented by Grasping Wounds / Sacrifice of Flesh"] = "抓握伤口／血肉献祭避免的总伤害",
    ["total damage prevented by petrified blood"] = "石化之血避免的总伤害",
    ["total damage recoup amount"] = "伤害回收总量",
    ["total damage taken during ehp calcs"] = "有效承伤池计算中的总承受伤害",
    ["total damage you can take"] = "可承受的总伤害",
    ["total elemental damage taken during ehp calcs"] = "有效承伤池计算中的元素承受伤害",
    ["total energy shield degen"] = "能量护盾总流失",
    ["total energy shield regen"] = "能量护盾总再生",
    ["total firing time"] = "总射击时间",
    ["total incoming damage"] = "总受到伤害",
    ["total life degen"] = "生命总流失",
    ["total life recouped per second"] = "每秒回收的生命总量",
    ["total life regen"] = "生命总再生",
    ["total life taken over time per second"] = "每秒延后承受的生命总量",
    ["total mana degen"] = "魔力总流失",
    ["total mana regen"] = "魔力总再生",
    ["total modifier"] = "总倍率",
    ["total runic ward regen"] = "符文结界总再生",
    ["total time it would take to die"] = "致死所需总时间",
    ["totem life modifier"] = "图腾生命倍率",
    ["trauma per attack"] = "每次攻击创伤",
    ["trigger rate"] = "触发速率",
    ["trigger rate adjusted for triggering interval"] = "按触发间隔调整的触发速率",
    ["uptime"] = "覆盖率",
    ["used pool"] = "使用的池",
    ["warcry cast time"] = "战吼施放时间",
    ["warcry casttime"] = "战吼施放时间",
    ["warcry cooldown"] = "战吼冷却",
}

-- Other tabs: exact labels, then patterns with numbers kept.
M.ui = {
    ["None"] = "无",
    ["Label"] = "标签",
    ["Not authenticated"] = "未授权",
    ["Export Support"] = "导出队伍增益",
    ["Code"] = "分享码",
    ["Import to this build"] = "导入到当前 BD",
    ["Import to a new build"] = "导入为新 BD",
    ["Import as comparison"] = "导入为对比",
    ["Retrieving paste.."] = "正在获取…",
    ["Build name"] = "BD 名称",
    ["Author name"] = "作者名",
    ["Unnamed Build"] = "未命名 BD",
    ["Author"] = "作者",
    ["Both"] = "两组",
    ["Set 1"] = "组 1",
    ["Set 2"] = "组 2",
    ["Stages:"] = "阶段：",
    -- passive tree tooltip tips
    ["Tip: Right click this socket to go to the items page and choose the jewel for this socket."] = "提示：右键点击此插槽可转到装备页并为其选择珠宝。",
    ["Tip: Hold Shift or Ctrl to hide this tooltip."] = "提示：按住 Shift 或 Ctrl 隐藏此提示。",
    ["Tip: Hold Ctrl to hide this tooltip."] = "提示：按住 Ctrl 隐藏此提示。",
    ["Tip: Hold Alt and hover an underlined keyword to see what it means."] = "提示：按住 Alt，将鼠标移到带下划线的关键词上查看说明。",
    ["Tip: Press Ctrl+D to disable the display of stat differences."] = "提示：按 Ctrl+D 关闭属性变化显示。",
    ["Tip: Press Ctrl+D to enable the display of stat differences."] = "提示：按 Ctrl+D 开启属性变化显示。",
    ["Tip: To reach this node by a different path, hold Shift, then trace the path and click this node"] = "提示：要通过其他路径点到此节点，按住 Shift 沿路径移动后点击此节点",
    ["Tip: Press Ctrl+C to copy this node's text."] = "提示：按 Ctrl+C 复制此节点文字。",
    ["Shift + Right-Click to add a build note (PoE2 .build export)"] = "Shift + 右键添加 BD 备注（用于 PoE2 .build 导出）",
    ["No changes from unallocating this node."] = "取消点亮此节点不会改变属性。",
    ["No changes from allocating this node."] = "点亮此节点不会改变属性。",
    ["No changes from unallocating this node or the nodes leading to it."] = "取消点亮此节点及其前置节点不会改变属性。",
    ["No changes from allocating this node or the nodes leading to it."] = "点亮此节点及其前置节点不会改变属性。",
    -- update check (R02: the package updates itself like an official PoB release)
    ["Initialising..."] = "准备中...",
    ["Checking..."] = "检查中...",
    ["Updating..."] = "正在更新...",
    ["Check for Update"] = "检查更新",
    ["Update Ready"] = "更新已就绪",
    ["Couldn't download version manifest."] = "无法下载版本清单。",
    ["Check your internet connectivity."] = "请检查网络连接。",
    ["If you are using a proxy, specify it in Options."] = "如果使用代理，请在“选项”里设置。",
    ["One or more files couldn't be downloaded."] = "有文件没能下载。",
    ["Check your internet connectivity,"] = "请检查网络连接，",
    ["or try again later."] = "或稍后再试。",
    ["Invalid remote manifest"] = "远端版本清单无效",
    ["Invalid local manifest"] = "本地版本清单无效",
}
-- Words shared by many tabs and popups (buttons, popup titles, Party/Compare/Config tabs).
M.common = {
    ["Done"] = "完成", ["Cancel"] = "取消", ["Close"] = "关闭", ["Save"] = "保存", ["Copy"] = "复制",
    ["Delete"] = "删除", ["Rename"] = "重命名", ["New"] = "新建", ["OK"] = "确定", ["Yes"] = "是", ["No"] = "否",
    ["Import"] = "导入", ["Export"] = "导出", ["Paste"] = "粘贴", ["Clear"] = "清除", ["Remove"] = "移除",
    ["Search"] = "搜索", ["Default"] = "默认", ["Any"] = "任意", ["None"] = "无",
    ["Manage..."] = "管理…", ["Continue"] = "继续", ["Apply"] = "应用", ["Reset"] = "重置",
    ["Options"] = "选项", ["About"] = "关于", ["Manual"] = "手动", ["PoB Community Fork"] = "PoB 社区分支",
    -- Party tab
    ["^7Clears all the party tab imported data"] = "^7清除队伍页导入的全部数据",
    ["Re-import character from the game server:"] = "从游戏服务器重新导入角色：",
    ["Re-import the currently selected character."] = "重新导入当前选中的角色。",
    ["^7Refreshes passive tree, jewels, items, and skills."] = "^7刷新天赋树、珠宝、装备和技能。",
    ["^7No character selected."] = "^7未选择角色。",
    ["^7Go to Import/Export Build tab and select a character first."] = "^7请先在导入／导出 BD 页选择角色。",
    -- Compare tab
    ["Unbuffed"] = "无增益", ["Buffed"] = "有增益", ["In Combat"] = "战斗中", ["Effective DPS"] = "有效 DPS",
    ["Show only differences"] = "只显示差异", ["Overlay comparison"] = "叠加对比", ["Expanded mode"] = "展开模式",
    ["^7Item set:"] = "^7装备方案：", ["^7Tree set:"] = "^7天赋方案：", ["^7Config set:"] = "^7配置方案：",
    ["Select a metric to calculate power report"] = "选择一项指标以计算强度报告",
    ["Tree:"] = "天赋：", ["Items:"] = "装备：", ["Skill gems:"] = "技能宝石：", ["Support gems:"] = "辅助宝石：",
    ["Config:"] = "配置：", ["Your Build"] = "你的 BD",
    ["^7Paste a build code or URL to import as comparison:"] = "^7粘贴 BD 分享码或链接以导入为对比：",
    ["Name (optional)"] = "名称（可选）", ["Import from Folder"] = "从文件夹导入",
    ["Import Comparison Build"] = "导入对比 BD", ["^7No changes."] = "^7无变化。",
    ["Aura/Buff Skills"] = "光环／增益技能", ["Combat Buffs"] = "战斗增益", ["Curses/Debuffs"] = "诅咒／减益",
    ["Instant Buyout"] = "直购", ["Instant Buyout & In Person"] = "直购和面交", ["In Person (Online)"] = "面交（在线）",
    ["Armour"] = "护甲", ["Evasion"] = "闪避", ["Energy Shield"] = "能量护盾", ["Runic Ward"] = "符文结界",
    ["Open URL"] = "打开链接", ["The URL is also copied to the clipboard."] = "链接也已复制到剪贴板。",
    ["Buy Similar"] = "购买相似", ["<No skills added yet>"] = "<尚未添加技能>",
    ["Category"] = "类别", ["Name"] = "名称", ["Points"] = "点数", ["Per Point"] = "每点", ["Type"] = "类型",
    ["Node Name"] = "节点名称", ["Building Tree..."] = "正在生成天赋树…",
    ["Value"] = "数值", ["Stat"] = "属性", ["Source"] = "来源", ["Source Name"] = "来源名称", ["Override: "] = "覆盖：",
    -- Party tab
    ["To import a build it must be exported with \"Export support\" enabled in the import/export tab"] = "要导入的 BD 必须在导入／导出页勾选“导出队伍增益”后导出",
    ["Auras with the highest effect will take priority, your curses will take priority over a support's"] = "效果最高的光环优先；你的诅咒优先于队友的诅咒",
    ["All of these effects can be found in the Calcs tab"] = "这些效果都可以在计算页查看",
    ["Enter a build code/URL below:"] = "在下方输入 BD 分享码或链接：",
    ["All"] = "全部", ["Party Member Stats"] = "队友属性", ["Aura"] = "光环", ["Curse"] = "诅咒",
    ["Warcry Skills"] = "战吼技能", ["Link Skills"] = "链接技能", ["EnemyConditions"] = "敌人状态", ["EnemyMods"] = "敌人词缀",
    ["Enemy Conditions"] = "敌人状态", ["Enemy Modifiers"] = "敌人词缀", ["Auras"] = "光环", ["Curses"] = "诅咒",
    ["Append"] = "追加", ["Show Advanced Info"] = "显示高级信息", ["Disable Party Effects"] = "禁用队伍效果",
    ["Enable Party Effects"] = "启用队伍效果", ["Rebuild All"] = "全部重建",
    -- Compare tab, top bar
    ["Click "] = "点击", [" above to import a build to compare against."] = "导入要对比的 BD。",
    ["Compare with:"] = "对比对象：", ["Import..."] = "导入…", ["Re-import Current"] = "重新导入当前",
    ["No comparison build loaded."] = "尚未载入对比 BD。", ["Level"] = "等级",
    -- Options popup
    ["Application options"] = "程序选项", ["Build-related options"] = "BD 相关选项",
    ["Build save path:"] = "BD 保存路径：", ["Connection Protocol:"] = "连接协议：", ["Proxy server:"] = "代理服务器：",
    ["UI scaling override:"] = "界面缩放覆盖：", ["Use system default"] = "使用系统默认", ["Auto"] = "自动",
    ["Node Power colours:"] = "节点强度颜色：", ["Red & Blue"] = "红和蓝", ["Red & Green"] = "红和绿", ["Green & Blue"] = "绿和蓝",
    ["Hex colour for positive values:"] = "正值颜色（十六进制）：", ["Hex colour for negative values:"] = "负值颜色（十六进制）：",
    ["Hex colour for highlight nodes:"] = "高亮节点颜色（十六进制）：",
    ["Opt-in to weekly beta test builds:"] = "参加每周测试版：", ["Show search circles at viewport edge"] = "在视图边缘显示搜索圆圈",
    ["Styled Tooltips with Flavour Text:"] = "带风味文字的样式提示：", ["Show Animations:"] = "显示动画：",
    ["Show all item affixes sliders:"] = "显示全部词缀滑块：", ["Disable control scroll interaction:"] = "禁用控件滚轮操作：",
    ["Show thousands separators:"] = "显示千位分隔符：", ["Thousands separator:"] = "千位分隔符：", ["Decimal separator:"] = "小数点：",
    ["Show build name in window title:"] = "窗口标题显示 BD 名称：", ["Default gem quality:"] = "默认宝石品质：",
    ["Default item quality:"] = "默认装备品质：", ["Default character level:"] = "默认角色等级：",
    ["Default item affix quality:"] = "默认词缀品质：", ["Show build warnings:"] = "显示 BD 警告：",
    ["Show tooltips only for affected slots:"] = "只为受影响的槽位显示提示：", ["Copy augments onto display item:"] = "把增幅复制到展示装备：",
    ["Show tooltip for unsupported mods :"] = "显示不支持词缀的提示：", ["Invert slider scroll direction:"] = "反转滑块滚动方向：",
    -- Config sets
    ["^7Enter name for new config set:"] = "^7输入新配置方案名称：", ["New Config Set"] = "新配置方案",
    ["Create Config Set"] = "创建配置方案", ["^7Enter name for this config set:"] = "^7输入此配置方案名称：",
    ["Copy Config Set"] = "复制配置方案",
}
for english, text in pairs(M.common) do
    if M.ui[english] == nil then
        M.ui[english] = text
    end
end

M.uiPatterns = {
    { "^Socket #(%d+)$", "珠宝插槽 #%1" },
    { "^(%d+) Warnings?$", "%1 条警告" },
    { "^Version: (.+)$", "版本：%1" },
    { "^Downloading (%d+)/(%d+)$", "下载中 %1/%2" },
    { "^Reason: (.+)$", "原因：%1" },
    { "^Version ([%d%.]+) %((.+)%)$", "版本 %1（%2）" },
    { "^Set (%d):$", "组 %1：" },
    { "^([%d,]+) Gold %^7required to unallocate this node$", "%1 金币^7：取消点亮此节点所需" },
    { "^([%d,]+) Gold %^7required to unallocate these nodes$", "%1 金币^7：取消点亮这些节点所需" },
    { "^Active Skill #(%d+):$", "主动技能 #%1：" },
    { "^Active Skill #(%d+)'s Main Minion Skill:$", "主动技能 #%1 的召唤生物主技能：" },
}

local chinese = os.getenv("POE2_ASSISTANT_LOCALE") == "zh-CN"

-- Label of the skills/items/import tabs; a leading colour code ("^7", "^xRRGGBB") is kept.
function M.label(text)
    if not chinese or type(text) ~= "string" then
        return text
    end
    -- Keys written with their colour code ("^7Tree set:") match the text as drawn.
    if M.ui[text] then
        return M.ui[text]
    end
    local colour = text:match("^%^x%x%x%x%x%x%x") or text:match("^%^%d") or ""
    local plain = text:sub(#colour + 1)
    if M.ui[plain] then
        return colour .. M.ui[plain]
    end
    if M.ui[colour .. plain] == nil and M.ui["^7" .. plain] then
        return colour .. M.ui["^7" .. plain]:gsub("^%^7", "")
    end
    for _, rule in ipairs(M.uiPatterns) do
        local out, count = plain:gsub(rule[1], rule[2])
        if count > 0 then
            return colour .. out
        end
    end
    return text
end

-- P10b: interface text our own tables do not cover, generated by ops/pob_ui_fallback.py from
-- PoeCharm / PoB2-i18n candidates plus reviewed overrides (AssistantUiFallback.lua). `exact` is
-- keyed by the text without colour codes and with collapsed spaces; `formats` are anchored
-- patterns for string.format templates and runtime-joined lines, matched on the drawn text;
-- `plainFormats` the same on the text without colour codes. A line's leading colour is kept.
local fallback, terms
local function plainText(text)
    text = text:gsub("%^x%x%x%x%x%x%x", ""):gsub("%^%d", ""):gsub("%s+", " ")
    return text:match("^ ?(.-) ?$")
end
function M.fallback(text)
    if not chinese or type(text) ~= "string" or text == "" then
        return text
    end
    local before, body, after = text:match("^(\n*)(.-)(\n*)$")
    if before ~= "" or after ~= "" then
        -- Leading/trailing blank lines are layout; keep them around the translated text.
        local out = M.fallback(body)
        return out == body and text or before .. out .. after
    end
    fallback = fallback or LoadModule("Modules/AssistantUiFallback")
    local colour = text:match("^%^x%x%x%x%x%x%x") or text:match("^%^%d") or ""
    local plain = plainText(text)
    terms = terms or LoadModule("Modules/AssistantTerms")
    -- Traditional game terms with the Simplified interface: names and mod lines before the UI tables.
    local game = not text:find("^", #colour + 1, true) and terms.gameText and terms.gameText(plain)
    if game then
        return colour .. game
    end
    local zh = fallback.exact[plain]
    if zh then
        return (zh:match("^%^") and "" or colour) .. zh
    end
    for _, rule in ipairs(fallback.formats) do
        local out, count = text:gsub(rule[1], rule[2])
        if count > 0 then
            return out
        end
    end
    for _, rule in ipairs(fallback.plainFormats) do
        local out, count = plain:gsub(rule[1], rule[2])
        if count > 0 then
            return (out:match("^%^") and "" or colour) .. out
        end
    end
    -- Item base names (Craft Item popup, item lists) from the P03 PoE2DB tables.
    terms = terms or LoadModule("Modules/AssistantTerms")
    local base = terms.baseName(plain)
    if base ~= plain then
        return colour .. base
    end
    return text
end

-- Draw-time lookup for the shared controls (buttons, labels, check boxes, sections, drop-downs,
-- popup titles) and, from P10b, tooltip and breakdown lines: the label table, the Config tab
-- table, then the P10b fallback; multi-line text as a whole first, then line by line. Cached.
local cache, cached = { }, 0
local configText
local function lookup(text)
    local out = M.label(text)
    if out == text then
        configText = configText or LoadModule("Modules/AssistantConfigText")
        out = configText.label(text)
    end
    if out == text then
        local colour = text:match("^%^x%x%x%x%x%x%x") or text:match("^%^%d") or ""
        out = colour .. configText.label(text:sub(#colour + 1))
        if out == colour .. text:sub(#colour + 1) then
            out = text
        end
    end
    if out == text then
        out = M.fallback(text)
    end
    return out
end
local function single(text)
    local out = lookup(text)
    if out == text then
        out = M.joined(text)
    end
    return out
end

-- V10: the sidebar/calcs label table, PoE2DB names and the rules for text PoB joins at run time
-- (Compare tab, power report, Trader query options), after the tables above found nothing.
local calcLabel
local function splitColour(text)
    local colour = text:match("^%^x%x%x%x%x%x%x") or text:match("^%^%d") or ""
    return colour, text:sub(#colour + 1)
end
-- One piece of text without colour codes: label tables, then game names. nil when not found.
local function piece(text)
    if text == "" then
        return nil
    end
    local out = lookup(text)
    if out ~= text then
        return out
    end
    calcLabel = calcLabel or LoadModule("Modules/AssistantCalcLabels")
    out = calcLabel(text)
    if out ~= text then
        return out
    end
    terms = terms or LoadModule("Modules/AssistantTerms")
    out = terms.nameText(text)
    if out ~= text then
        return out
    end
    out = terms.skillNameLoose(text)
    if out ~= text then
        return out
    end
    return nil
end
M.piece = piece
-- Trade site suffixes in the Trader query options (Tencent trade site wording).
local tradeSuffix = { Implicit = "基底", Corrupted = "腐化", Pseudo = "综合", Explicit = "外延", Enchant = "附魔", Rune = "增幅器" }
local function slotName(text)
    local name, number = text:match("^(.-) (%d)$")
    local swap = text:match("^(.-) Swap$")
    if swap then
        local inner = piece(swap) or slotName(swap)
        return inner and inner .. "（副）"
    end
    if name then
        local inner = piece(name)
        return inner and inner .. " " .. number
    end
end
-- Weapon words of the gem "Requires:" line that the item class names do not have (PoeCharm 战斗武器,
-- Tencent trade site 徒手).
local weaponWords = { ["Any Martial Weapon"] = "任意战斗武器", ["Unarmed"] = "徒手" }
M.joinRules = {
    -- Gem tooltip weapon line "   ^x7F7F7FRequires: ^7One Hand Sword, Two Hand Sword": item class names
    function(text)
        local lead, mid, list = text:match("^(%s*%^x%x%x%x%x%x%x)Requires: (%^7)(.+)$")
        if not lead then
            lead, mid, list = "", "", text:match("^Requires: (.+)$")
        end
        if not list or list:find("^Level ") then
            return nil
        end
        local parts = { }
        for part in (list .. ", "):gmatch("(.-), ") do
            local out = weaponWords[part] or piece(part)
            if not out then
                return nil
            end
            parts[#parts + 1] = out
        end
        return lead .. "需求：" .. mid .. table.concat(parts, "、")
    end,
    -- "Ring 1:", "Weapon 1 Swap:" and other "Label:" text
    function(text)
        local body = text:match("^(.-):$")
        local out = body and (piece(body) or slotName(body))
        return out and out:gsub("[:：]$", "") .. "："
    end,
    -- Slot names "Ring 1", "Weapon 1 Swap"
    slotName,
    -- Compare tab gem rows: "+ Barrage 19/5", "- Barrage", "Herald of Thunder 20/20", "Pierce I 0"
    function(text)
        local sign, name, level = text:match("^([%+%-] )(.-)( [%d/]+)$")
        if not sign then
            sign, name = text:match("^([%+%-] )(.+)$")
        end
        if not sign then
            name, level = text:match("^(.-)( [%d/]+)$")
        end
        local out = name and piece(name)
        return out and (sign or "") .. out .. (level or "")
    end,
    -- "Bow Shot (Weapon 1)", "Rite of Restoration (Body Armour)"
    function(text)
        local name, inner = text:match("^(.-) %(([^()]+)%)$")
        local a, b = name and piece(name), inner and (piece(inner) or slotName(inner))
        return a and b and a .. "（" .. b .. "）"
    end,
    -- Compare Config section headers "General  (1 diff)"
    function(text)
        local name, count = text:match("^(.-)%s+%((%d+) diffs?%)$")
        local out = name and piece(name)
        return out and out .. "（" .. count .. " 处差异）"
    end,
    -- Power report config rows "Is the enemy Shocked?  (Yes -> (not set))"
    function(text)
        local name, from, to = text:match("^(.-)  %((.-) %-> (.-)%)$")
        local out = name and piece(name)
        local function value(v)
            return piece(v) or v
        end
        return out and out .. "  (" .. value(from) .. " -> " .. value(to) .. ")"
    end,
    -- "Aura/Buff Skills: Barrage, Herald of Thunder"
    function(text)
        local label, list = text:match("^([^:]+): (.+)$")
        local out = label and piece(label .. ":")
        if not out and label then
            out = piece(label)
            out = out and out .. "："
        end
        terms = terms or LoadModule("Modules/AssistantTerms")
        return out and out .. terms.skillList(list)
    end,
    -- A trade suffix on its own: "(Corrupted)"
    function(text)
        local kind = text:match("^%((%a+)%)$")
        return kind and tradeSuffix[kind] and "(" .. tradeSuffix[kind] .. ")"
    end,
    -- Power report metrics "Minion Life"
    function(text)
        local stat = text:match("^Minion (.+)$")
        if not stat then
            return nil
        end
        calcLabel = calcLabel or LoadModule("Modules/AssistantCalcLabels")
        local out = calcLabel(stat)
        if out == stat then
            out = piece(stat)
        end
        return out and out ~= stat and "召唤生物" .. out
    end,
    -- Item, tree and notable lists: "Sort by " .. power stat label (PoB2-i18n zh_CN wording "按生命排序")
    function(text)
        local stat = text:match("^Sort by (.+)$")
        local out = stat and (piece(stat) or M.joined(stat))
        return out and out ~= stat and "按" .. out .. "排序"
    end,
    -- Trader query options: trade site mod text with '#', maybe "(Local)", and a coloured
    -- " (Implicit)" / " ^7(Pseudo)" suffix
    function(text)
        local body, colour, kind = text:match("^(.-) (%^x%x%x%x%x%x%x)%((%a+)%)$")
        if not body then
            body, colour, kind = text:match("^(.-) (%^%d)%((%a+)%)$")
        end
        if not body then
            body, kind = text:match("^(.-) %((%a+)%)$")
            colour = ""
        end
        if body and tradeSuffix[kind] then
            local out = M.joined(body)
            if out == body then
                out = piece(body)
            end
            return out and out .. " " .. colour .. "(" .. tradeSuffix[kind] .. ")"
        end
        terms = terms or LoadModule("Modules/AssistantTerms")
        local out = terms.tradeModText(text)
        return out ~= text and out
    end,
    -- Item mod lines with values ("12% reduced Cooldown Recovery Rate"): PoE2DB templates (P03);
    -- whole lines without a value ("Thorns Damage is Lucky against ...") from four words up
    function(text)
        if not text:find("%d") and select(2, text:gsub("%a+", "")) < 4 then
            return nil
        end
        terms = terms or LoadModule("Modules/AssistantTerms")
        local out = terms.modLine(text)
        return out ~= text and out
    end,
    -- Tree set titles with their version: "[0_3] Default"
    function(text)
        local version, title = text:match("^(%[[%w_]+%] )(.+)$")
        local out = title and piece(title)
        return out and version .. out
    end,
    -- Item names "Hate Chant, Chiming Staff", in the power report with ", Weapon 1" after them
    -- (user decision 2026-11-21, #23): uniques by their PoE2DB name; rare and magic random names
    -- have no translation and are kept, followed by the PoE2DB base name ("Hate Chant 鸣谐长杖").
    function(text)
        local title, base, slot = text:match("^(.-), (.-), (.-)$")
        if not title then
            title, base = text:match("^(.-), (.+)$")
        end
        if not title or title == "" then
            return nil
        end
        local slotOut = slot and (piece(slot) or slotName(slot))
        if slot and not slotOut then
            return nil
        end
        terms = terms or LoadModule("Modules/AssistantTerms")
        local name = terms.uniqueName(title)
        if name == title then
            local zhBase = terms.baseName(base)
            if zhBase == base then
                return nil
            end
            name = title .. " " .. zhBase
            for word in title:gmatch("%a+") do
                M.keptWords[word] = true
            end
        end
        return name .. (slotOut and ", " .. slotOut or "")
    end,
    -- Comma-joined names: every part that has a name is replaced (all of them, or the line
    -- stays English, see leftover below).
    function(text)
        if not text:find(", ", 1, true) then
            return nil
        end
        local parts, changed = { }, false
        for part in (text .. ", "):gmatch("(.-), ") do
            local out = piece(part) or slotName(part)
            changed = changed or out ~= nil
            parts[#parts + 1] = out or part
        end
        return changed and table.concat(parts, ", ")
    end,
}
local joining = 0
M.keptWords = { }
-- A joined result that still has an English word is not shown: a line is either Chinese or left
-- as PoB wrote it, never half and half ("Average: Modifiers will grant ..." -> "平均：Modifiers ...").
-- Abbreviations and Roman numerals in skill names are not words here.
local keptWords = { DPS = true, EHP = true, PoB = true, PoE = true, BD = true, ES = true, AoE = true }
local function leftover(text)
    for word in text:gsub("%^x%x%x%x%x%x%x", " "):gsub("%^%d", " "):gmatch("%a+") do
        if #word >= 3 and not keptWords[word] and not M.keptWords[word] and not word:match("^[IVX]+$") then
            return true
        end
    end
    return false
end
local function joinPlain(plain)
    local whole = piece(plain)
    if whole then
        return whole
    end
    for _, rule in ipairs(M.joinRules) do
        local result = rule(plain)
        if result then
            return result
        end
    end
end
-- Text with colour codes inside ("+ ^x..Barrage^7 19/5", "^7Accuracy^7:"): each coloured
-- segment is looked up on its own and the codes are kept.
local function joinSegments(plain)
    -- A line is only changed when every English part has a translation (no half-Chinese lines).
    local parts, changed, missing, pos = { }, false, false, 1
    local function segment(text)
        local lead, body, trail = text:match("^(%s*)(.-)(%s*)$")
        local out = body:find("%a%a") and joinPlain(body)
        if out then
            changed = true
            return lead .. out .. trail
        end
        missing = missing or body:find("%a%a%a") ~= nil
        return text
    end
    while true do
        local s, e = plain:find("%^x%x%x%x%x%x%x", pos)
        local s2, e2 = plain:find("%^%d", pos)
        if s2 and (not s or s2 < s) then
            s, e = s2, e2
        end
        if not s then
            parts[#parts + 1] = segment(plain:sub(pos))
            break
        end
        parts[#parts + 1] = segment(plain:sub(pos, s - 1))
        parts[#parts + 1] = plain:sub(s, e)
        pos = e + 1
    end
    return changed and not missing and table.concat(parts) or nil
end
function M.joined(text)
    if not chinese or type(text) ~= "string" or text == "" or joining > 1 then
        return text
    end
    local colour, plain = splitColour(text)
    if joining == 0 then
        M.keptWords = { } -- rare item names a rule kept on purpose, for leftover()
    end
    joining = joining + 1
    local ok, out = pcall(function()
        -- Inner colour codes: segment by segment first, so the codes stay where they were.
        local out = plain:find("^", 1, true) and joinSegments(plain)
        return out or joinPlain(plain)
    end)
    joining = joining - 1
    if ok and out and not leftover(out) then
        return colour .. out
    end
    return text
end

function M.draw(text)
    if not chinese or type(text) ~= "string" or text == "" then
        return text
    end
    local hit = cache[text]
    if hit then
        return hit
    end
    local out = single(text)
    if out == text and text:find("\n") then
        local lines = { }
        for line in (text .. "\n"):gmatch("(.-)\n") do
            local colour = line:match("^%^x%x%x%x%x%x%x") or line:match("^%^%d") or ""
            local indent, body = line:sub(#colour + 1):match("^(%s*)(.*)$")
            lines[#lines + 1] = body == "" and line or colour .. indent .. single(body)
        end
        out = table.concat(lines, "\n")
    end
    -- V10: every drawn string comes through here; keep more of them.
    if cached > 20000 then
        cache, cached = { }, 0
    end
    cache[text] = out
    cached = cached + 1
    return out
end

-- V10: one lookup for every string PoB draws. Installed once from main:Init; wraps the engine's
-- DrawString and DrawStringWidth so text drawn directly (Compare tab, list cells, power report,
-- Trader popups) gets the same tables as the controls, and widths match the drawn text. Text that
-- already has Chinese, has no English word, or is drawn while M.raw is set (EditControl: text
-- the user types) is passed through unchanged.
local state = rawget(_G, "assistantDrawText")
if not state then
    state = { raw = 0 }
    rawset(_G, "assistantDrawText", state)
end
local function hooked(text)
    if state.raw > 0 or type(text) ~= "string" or not text:find("%a%a") or text:find("[\228-\233][\128-\191][\128-\191]") then
        return text
    end
    return M.draw(text)
end
M.hooked = hooked
function M.installDrawHook()
    if not chinese or state.installed or type(DrawString) ~= "function" then
        return
    end
    state.installed = true
    local drawString, drawStringWidth = DrawString, DrawStringWidth
    DrawString = function(left, top, align, height, font, text, ...)
        return drawString(left, top, align, height, font, hooked(text), ...)
    end
    if type(drawStringWidth) == "function" then
        DrawStringWidth = function(height, font, text, ...)
            return drawStringWidth(height, font, hooked(text), ...)
        end
    end
end
-- Call fn(...) with the draw hook off (user text).
function M.raw(fn, ...)
    state.raw = state.raw + 1
    local results = { pcall(fn, ...) }
    state.raw = state.raw - 1
    if not results[1] then
        error(results[2], 0)
    end
    return unpack(results, 2)
end

return M
