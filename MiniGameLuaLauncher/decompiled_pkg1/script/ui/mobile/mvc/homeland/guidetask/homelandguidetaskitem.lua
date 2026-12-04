local HomeLandGuideTaskItem = {}
local myglobal = _G.mnw_my_global

function HomeLandGuideTaskItem:constructor(data)
  local propList = {
    {"TaskId", 0},
    {"Name", ""},
    {
      "appearLevel",
      0
    },
    {
      "completeType",
      0
    },
    {
      "completeTimes",
      0
    },
    {"pretask", 0},
    {"Condition", 0},
    {
      "ConditionNum",
      0
    },
    {"Desc", ""},
    {"TaskTitle", ""},
    {"TaskDesc", ""},
    {
      "PlotList",
      {}
    },
    {"x", ""},
    {"y", ""},
    {"z", ""},
    {
      "rewardList",
      {}
    },
    {
      "InExecution",
      false
    },
    {
      "ProgressNum",
      0
    },
    {"State", 0},
    {
      "excuteEndCallback",
      function()
      end
    },
    {
      "excutePlotEndCallback",
      function()
      end
    },
    {
      "playInfoEffectDone",
      false
    },
    {
      "rewardEndCallback",
      function()
      end
    },
    {"RewardExp", 0},
    {"Difficult", 0},
    {
      "DifficultRate",
      0
    },
    {
      "AppearProcess",
      0
    },
    {"AppearIcon", 0},
    {"Version", ""}
  }
  for _, v in pairs(propList) do
    myglobal.interface:make_prop(self, v[1], v[2])
  end
  self:initData(data)
end

function HomeLandGuideTaskItem:initData(t)
  t = t or {}
  self:setTaskId(t.ID or 0)
  self:setName(self:MyGet(t.name))
  self:setAppearLevel(t.appearLevel or 0)
  self:setCompleteType(t.completeType or 0)
  self:setCompleteTimes(t.completeTimes or 0)
  self:setInExecution(false)
  self:setCondition(t.cond_id or 0)
  self:setConditionNum(t.cond_num or 0)
  self:setPretask(t.pretask or 0)
  self.func = t.func
  self:setDesc("")
  self:setTaskTitle(self:MyGet(t.TaskTitleTextID))
  self:setTaskDesc(self:MyGet(t.TasDescriptionText))
  self:setDesc(t.desc or "")
  self:setX(t.Location_x or 0)
  self:setY(t.Location_y or 0)
  self:setZ(t.Location_z or 0)
  self:setRewardExp(t.reward_exp or 0)
  self:setDifficult(t.difficult or 0)
  self:setDifficultRate(t.difficult_rate or 0)
  self:setVersion(t.version or "")
  self:setAppearProcess(t.appearprocess or 0)
  self:setAppearIcon(t.appear_icon or 0)
  local plotTitle = ""
  local npcid = t.npcID or 0
  local npctype = t.npcIDtype or 0
  local npcdef = DefMgr:getHomeNpcDef(npctype, npcid)
  if npcdef then
    plotTitle = npcdef.Name or ""
  end
  if t.ID == 1 or t.ID == 18 then
    plotTitle = GetS(100665)
  end
  local strPlot = t.PlotID or ""
  local plotList = {}
  for index, str in ipairs(StringSplit(strPlot, "|") or {}) do
    table.insert(plotList, {
      title = plotTitle,
      id = t.ID,
      content = self:MyGet(tonumber(str)) or ""
    })
  end
  self:setPlotList(plotList)
  local rewardList = {}
  for i = 1, 6 do
    local item = {}
    item.id = t["reward" .. i .. "_id"] or 0
    item.type = t["reward" .. i .. "_type"] or 0
    item.num = t["reward" .. i .. "_num"] or 0
    item.desc = ""
    item.quality = 0
    if 0 < item.type and 0 < item.num then
      local itemDef = ItemDefCsv:get(item.id)
      if itemDef then
        item.desc = itemDef.Name .. " x" .. item.num
        item.quality = itemDef.Quality or 0
      end
      if item.type == 2 and 0 < item.num then
        item.desc = GetS(41016) .. " x" .. item.num
      end
      table.insert(rewardList, item)
    end
  end
  local exp = t.reward_exp or 0
  if 0 < exp and #rewardList < 6 then
    local item = {}
    item.id = 0
    item.type = 777
    item.num = exp
    item.desc = GetS(373) .. " x" .. exp
    table.insert(rewardList, item)
  end
  self:setRewardList(rewardList)
end

function HomeLandGuideTaskItem:MyGet(id)
  id = tonumber(id)
  if id == nil or id == 0 then
    return ""
  end
  return GetS(id) or ""
end

class.define("HomeLandGuideTaskItem", HomeLandGuideTaskItem)

function GetHomeLandGuideTaskItem()
  return HomeLandGuideTaskItem
end
