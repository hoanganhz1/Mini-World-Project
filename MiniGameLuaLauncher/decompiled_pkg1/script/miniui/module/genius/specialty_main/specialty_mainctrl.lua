local Specialty_mainCtrl = Class("Specialty_mainCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function Specialty_mainCtrl:Create(param)
  return ClassList.Specialty_mainCtrl.new(param)
end

function Specialty_mainCtrl:Init(param)
  self.super:Init(param)
  self.define.FrameStrata = FS_MEDIUM
  self.define.FrameLevel = 2600
  self.define.SceneID = "701"
  self.define.curOperateIdx = 1
  self.define.opTypeEnum = {
    Upgrade = 1,
    Equip = 2,
    Demount = 3
  }
  self._events = {
    {
      name = "RespUpgradeGenius",
      callback = handler(self, self.GeniusUpgradeCallback)
    },
    {
      name = "RespEquipGenius",
      callback = handler(self, self.GeniusEquipCallback)
    },
    {
      name = "RespDemountGenius",
      callback = handler(self, self.GeniusDemoutCallback)
    }
  }
  self.miniBeanChangeCallBack = nil
end

function Specialty_mainCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Specialty_mainCtrl:Refresh()
  self.super:Refresh()
  self:SubscibeEvents()
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.view.root:SetFrameStrata(self.define.FrameStrata)
  self.view.root:SetFrameLevel(self.define.FrameLevel)
  local param = self.model:GetIncomingParam()
  self.define.curOperateIdx = self.model:GetInitOperateIdx()
  if param and param.curOperateIdx then
    self.define.curOperateIdx = param.curOperateIdx
  end
  local listData = self.model:GetGeniusDefShow()
  local num = #listData
  self.view.widgets.list_Specialty:setNumItems(num)
  if param then
    if param.showGuide then
      self.view:ShowGuide(true, 1)
    end
    if param.from then
      local stb1 = GetInst("GeniusMgr"):GetMyGeniusInfoStr()
      local chipNum = GetInst("GeniusMgr"):GetGeniusChipsNum()
      local beanNum = AccountManager:getAccountData():getMiniBean()
      local stb2 = chipNum .. "_" .. beanNum
      standReportEvent(self.define.SceneID, "SKILL_POPOVERS", "-", "view", {
        standby1 = stb1,
        standby2 = stb2,
        standby3 = param.from
      })
    end
  end
end

function Specialty_mainCtrl:Reset()
  self.super:Reset()
  self:UnsubscribeEvents()
end

function Specialty_mainCtrl:FGUIHandleEvent(eventName)
  local node = GetInst("MiniUIManager"):GetUI("Specialty_mainAutoGen")
  if not node or not node.ctrl then
    return
  end
  local self = node.ctrl
  if arg1 == "GIE_MINIBEAN_CHANGE" then
    self:UpdateItemAndCostShow()
  end
end

function Specialty_mainCtrl:FrameTitleBtnClick(obj, context)
  standReportEvent(self.define.SceneID, "SKILL_POPOVERS", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("Specialty_mainAutoGen", true)
end

function Specialty_mainCtrl:List_SpecialtyItemRenderer(comp, idx, obj)
  local data = self.model:GetGeniusDefShow() or {}
  local itemData = data[idx + 1]
  self.view:ItemRenderer(obj, idx + 1, itemData)
end

function Specialty_mainCtrl:List_SpecialtyClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local idx = tablist:getChildIndex(item)
  local itemIndex = tablist:childIndexToItemIndex(idx) + 1
  if itemIndex == 0 then
    return
  end
  local data = self.model:GetGeniusDefShow() or {}
  local itemData = data[itemIndex]
  self.define.curOperateIdx = itemIndex
  self.view:UpdateSelectGeniusShow(item, idx + 1, itemData)
end

function Specialty_mainCtrl:btn_upgrade_OnClicked(obj, context)
  local gType = self.model:GetCurOperateGeniusType()
  local canUpgrade, lackID, lackNum = GetInst("GeniusMgr"):CheckGeniusCanUpgrade(gType)
  if canUpgrade then
    GetInst("GeniusMgr"):ReqUpgradeGenius(gType)
  else
    if lackID == 10000 then
      NotEnoughMiniBeanToConvert(lackNum)
    else
      ShowGameTipsWithoutFilter(GetS(111350))
    end
    local result = 2
    local gLv = GetInst("GeniusMgr"):GetGeniusLvByType(gType)
    local stb1 = gType .. "_" .. gLv
    standReportEvent(self.define.SceneID, "SKILL_POPOVERS", "UpgradeButton", "click", {standby1 = stb1, standby2 = result})
  end
end

function Specialty_mainCtrl:btn_Operate_OnClicked(obj, context)
  local curGenius = GetInst("GeniusMgr"):GetCurGeniusType()
  local gType = self.model:GetCurOperateGeniusType()
  local gLv = GetInst("GeniusMgr"):GetGeniusLvByType(gType)
  local stb1 = gType .. "_" .. gLv
  if curGenius and 0 <= curGenius and gType and curGenius == gType then
    GetInst("GeniusMgr"):ReqDemountGenius(gType)
    standReportEvent(self.define.SceneID, "SKILL_POPOVERS", "EquipButton", "click", {standby1 = stb1, standby2 = 1})
  else
    GetInst("GeniusMgr"):ReqEquipGenius(gType, curGenius)
    standReportEvent(self.define.SceneID, "SKILL_POPOVERS", "EquipButton", "click", {standby1 = stb1, standby2 = 2})
  end
end

function Specialty_mainCtrl:btn_exchange_OnClicked(obj, context)
  self.view.widgets.geniusGuideController:setSelectedIndex(0)
  local tab = GetInst("GeniusMgr"):GetOwnGeniusChips()
  GetInst("GeniusMgr"):OpenGeniusChipsConvert({materialList = tab, from = 2})
  standReportEvent(self.define.SceneID, "SKILL_POPOVERS", "ChangeButton", "click")
  local handGuideIdx = self.view.widgets.handguideController:getSelectedIndex()
  if handGuideIdx ~= 0 then
    self.view.widgets.handguideController:setSelectedIndex(0)
    GetInst("GeniusMgr"):ReqFinishedGeniusGuide(1)
  end
end

function Specialty_mainCtrl:GetCurOperateGeniusType()
  local data = self.model:GetGeniusDefShow()
  local itemData = data[self.define.curOperateIdx] or {}
  return itemData.GeniusType
end

function Specialty_mainCtrl:GetCurOperateIdx()
  return self.define.curOperateIdx
end

function Specialty_mainCtrl:GuideMask_OnClicked(obj, context)
  local param = self.model:GetIncomingParam()
  if not param or not param.showGuide then
    return
  end
  local guideIdx = self.view.widgets.geniusGuideController:getSelectedIndex()
  if guideIdx == 1 then
    self.view:ShowGuide(true, 2)
  elseif guideIdx == 2 then
    local costIdx = self.view.widgets.geniusCostController:getSelectedIndex()
    if costIdx == 0 then
      self.view:ShowGuide(true, 0)
      GetInst("GeniusMgr"):ReqFinishedGeniusGuide(1)
    elseif costIdx == 1 then
      self.view:ShowGuide(true, 0)
      self.view.widgets.handguideController:setSelectedIndex(1)
    elseif costIdx == 2 then
      self.view:ShowGuide(true, 3)
      self.view.widgets.handguideController:setSelectedIndex(2)
    end
  end
end

function Specialty_mainCtrl:GeniusEquipCallback(param)
  local code = param.code
  if code == ErrorCode.OK then
    local curGeniusType = param.curGeniusType
    local lastGeniusType = param.lastGeniusType
    local curOpGeniusData = GetInst("GeniusMgr"):GetGeniusDefDataByType(curGeniusType)
    local lastOpGeniusData = GetInst("GeniusMgr"):GetGeniusDefDataByType(lastGeniusType)
    self.view:RefreshListShowAfterOp(self.define.opTypeEnum.Equip, curOpGeniusData, lastOpGeniusData)
  elseif t_ErrorCodeToString then
    ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
  end
end

function Specialty_mainCtrl:GeniusDemoutCallback(param)
  local code = param.code
  if code == ErrorCode.OK then
    local lastGeniusType = param.lastGeniusType
    local curOpGeniusData = GetInst("GeniusMgr"):GetGeniusDefDataByType(lastGeniusType)
    self.view:RefreshListShowAfterOp(self.define.opTypeEnum.Demount, curOpGeniusData)
  elseif t_ErrorCodeToString then
    ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
  end
end

function Specialty_mainCtrl:GeniusUpgradeCallback(param)
  local code = param.code
  local result = 1
  if code == ErrorCode.OK then
    local gType = param.GeniusType
    local gLv = param.GeniusLv
    local curOpGeniusData = GetInst("GeniusMgr"):GetGeniusDefDataByType(gType)
    self.view:RefreshListShowAfterOp(self.define.opTypeEnum.Upgrade, curOpGeniusData)
    GetInst("UIManager"):Open("ShopGain", {
      gainType = 11,
      gType = gType,
      gLv = gLv
    })
  else
    result = 2
    if t_ErrorCodeToString then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    end
  end
  local srcType = param.GeniusSrcType
  local srcLv = param.GeniusSrcLv
  local stb1 = srcType .. "_" .. srcLv
  standReportEvent(self.define.SceneID, "SKILL_POPOVERS", "UpgradeButton", "click", {standby1 = stb1, standby2 = result})
end

function Specialty_mainCtrl:SubscibeEvents()
  if not self.miniBeanChangeCallBack then
    self.miniBeanChangeCallBack = SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
      NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
      arg1 = GameEventType.MiniBeanChange
      self:FGUIHandleEvent(GameEventType.MiniBeanChange)
    end)
  end
  self._events = self._events or {}
  for _, eventInfo in pairs(self._events) do
    local eventName = eventInfo.name
    local callback = eventInfo.callback
    if not eventName or not callback then
      return
    end
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData()
      if not param then
        return
      end
      return callback(param)
    end)
    eventInfo.handler = handler
  end
end

function Specialty_mainCtrl:UnsubscribeEvents()
  if self.miniBeanChangeCallBack then
    UnsubscribeGameEvent(nil, GameEventType.MiniBeanChange, self.miniBeanChangeCallBack)
    self.miniBeanChangeCallBack = nil
  end
  self._events = self._events or {}
  for _, eventInfo in pairs(self._events) do
    local eventName = eventInfo.name
    local handler = eventInfo.handler
    if not eventName or not handler then
      return
    end
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
end

function Specialty_mainCtrl:UpdateItemAndCostShow()
  if not self.view then
    return
  end
  local gType = self.model:GetCurOperateGeniusType()
  local gLv = GetInst("GeniusMgr"):GetGeniusLvByType(gType)
  local costData = {}
  local nextLvData = GetInst("GeniusMgr"):GetOriginGeniusDefByTypeAndLv(gType, gLv + 1)
  if nextLvData then
    if nextLvData.ULConsume1ID > 0 and 0 < nextLvData.ULConsume1Num then
      local t = {}
      t.ID = nextLvData.ULConsume1ID
      t.Num = nextLvData.ULConsume1Num
      t.HasNum = GetInst("GeniusMgr"):GetCostItemHasNum(nextLvData.ULConsume1ID)
      table.insert(costData, t)
    end
    if 0 < nextLvData.ULConsume2ID and 0 < nextLvData.ULConsume2Num then
      local t = {}
      t.ID = nextLvData.ULConsume2ID
      t.Num = nextLvData.ULConsume2Num
      t.HasNum = GetInst("GeniusMgr"):GetCostItemHasNum(nextLvData.ULConsume2ID)
      table.insert(costData, t)
    end
  end
  self.view:UpdateShowAfterGainItem(costData, gType, gLv)
end
