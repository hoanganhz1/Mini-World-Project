local marketActivityMgr_activityInfo = {
  {
    Name = "LoginReward",
    StringId = 3141,
    FrameName = "ActivityFrameLoginReward"
  },
  {
    Name = "LuckSquare",
    StringId = 70658,
    FrameName = "ActivityFrameLuckSquare"
  },
  {
    Name = "GetMiniBeanReward",
    StringId = 3143,
    FrameName = "ActivityFrameGetMiniBeanReward"
  },
  {
    Name = "ActivationCodeReward",
    StringId = 273,
    FrameName = "ActivityFrameActivationCode"
  },
  {
    Name = "WeekendGift",
    StringId = 75001,
    FrameName = ""
  },
  {
    Name = "Zhishu201803",
    StringId = 944,
    FrameName = "ActivityFrameZhishu201803"
  },
  {
    Name = "SociallyUseful201903",
    StringId = 944,
    FrameName = "ActivityFrameSociallyUseful201903"
  }
}
local marketActivityMgr = Class("marketActivityMgr")

function marketActivityMgr:DealTagOrder()
  local effectCfg = self:GetEffectOrderTagCfg()
  if not effectCfg then
    MiniLog("not effectCfg ")
    return
  end
  MiniLog("OrderTag start", table2json(effectCfg))
  self:OrderTag(effectCfg)
  MiniLog("OrderActivityInfo start", table2json(effectCfg))
  self:OrderActivityInfo(effectCfg)
  self.effectCfg = effectCfg
end

function marketActivityMgr:GetEffectOrderTagCfg()
  local welfare_cfg = ns_ma.welfare_config
  local orderCfg = welfare_cfg.Tag_order
  if not orderCfg then
    return
  end
  local effectCfg
  for i, v in ipairs(orderCfg) do
    if check_apiid_ver_conditions(v) then
      effectCfg = v
      break
    end
  end
  return effectCfg
end

function marketActivityMgr:GetOutOrderIndex(index)
  local changeTable = {
    4,
    5,
    2,
    3
  }
  return changeTable[index]
end

function marketActivityMgr:OrderTag(effectCfg)
  if not ActivityMainFrame.tabInfo then
    MiniLog("not ActivityMainFrame.tabInfo ")
    return
  end
  for index, v in ipairs(effectCfg.outer_tag_order) do
    local idx = self:GetOutOrderIndex(v)
    if ActivityMainFrame.tabInfo[idx] then
      ActivityMainFrame.tabInfo[idx].right = index * 100
    end
  end
  ActivityMainCtrl.view:UpdateTab(ActivityMainCtrl.data.curType)
  ActivityMainFrame:sortTable()
end

function marketActivityMgr:OrderActivityInfo(effectCfg)
  if not t_ActivityTypeBtnList then
    return
  end
  MiniLog("OrderActivityInfo start")
  for index, v in ipairs(effectCfg.event_order) do
    local useActivityName = marketActivityMgr_activityInfo[v].Name
    for tagIndex, tagInfo in ipairs(t_ActivityTypeBtnList) do
      MiniLog("tagInfo.Name is", tagInfo.Name, useActivityName)
      if tagInfo.Name == useActivityName then
        local useTag = deep_copy_table(tagInfo)
        table.remove(t_ActivityTypeBtnList, tagIndex)
        table.insert(t_ActivityTypeBtnList, index, useTag)
        break
      end
    end
  end
  MiniLog("after sort btn list is", table2json(t_ActivityTypeBtnList))
  ActivityTypeButtonAligment()
end

function marketActivityMgr:GetDefaultShowInfo()
  if not self.effectCfg then
    return 4
  end
  local changeIndex = self:GetOutOrderIndex(self.effectCfg.outer_tag_order[1])
  return ActivityMainFrame.tabInfo[changeIndex].taskIdx
end

function marketActivityMgr:GetDefaultShowActivity()
  local useEffectCfg = true
  useEffectCfg = useEffectCfg and self.effectCfg and self.effectCfg.event_order
  if useEffectCfg then
    local defaultName = marketActivityMgr_activityInfo[self.effectCfg.event_order[1]].Name
    if getglobal(defaultName):IsShown() then
      return defaultName
    end
  end
  if getglobal("LoginReward"):IsShown() then
    return "LoginReward"
  end
  if getglobal("LuckSquare"):IsShown() then
    return "LuckSquare"
  end
  if getglobal("GetMiniBeanReward"):IsShown() then
    return "GetMiniBeanReward"
  end
  if getglobal("ActivationCodeReward"):IsShown() then
    return "ActivationCodeReward"
  end
  if getglobal("WeekendGift"):IsShown() then
    return "WeekendGift"
  end
end

function marketActivityMgr:RegisterEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.Notice_GetLuaActivityComplete, self.DealTagOrder, self)
end

if not _G.marketActivityMgr then
  _G.marketActivityMgr = marketActivityMgr.new()
  _G.marketActivityMgr:RegisterEvent()
end
