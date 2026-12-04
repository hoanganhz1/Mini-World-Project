local GuideStepView_MultiLobby = Class("GuideStepView_MultiLobby", ClassList.MiniUICommonNodeClass)

local function _DebugGuideLog(...)
  DebugGuideLog("GuideStepView_MultiLobby", ...)
end

function GuideStepView_MultiLobby:OnEnterGuideView(_guideStep, _stepData, _vieCfg)
  self.isRemove = false
  self.componentList = {}
  self.owner = _guideStep
  self.stepData = _stepData
  self.viewCfg = _vieCfg
  self.stepData.Content = self.viewCfg.content
  _DebugGuideLog("[GuideStepView_MultiLobby:OnEnterGuideView]", self.stepData)
  self:OnScreenAdapt()
end

function GuideStepView_MultiLobby:OnScreenAdapt()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  if self.viewCfg.hide_node then
    for i, v in ipairs(self.viewCfg.hide_node) do
      self.rootNode:getChildByPath(v):setVisible(false)
    end
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(root, Size_RelationType)
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(2000)
end

function GuideStepView_MultiLobby:GetRoot(root)
  return self.rootNode
end

function GuideStepView_MultiLobby:SetComponentList(componentList)
  self.componentList = componentList
  if getglobal("ConcelHUDFrame") and getglobal("ConcelHUDFrame"):IsShown() or false == IsRoomFrameShown() then
    _DebugGuideLog("\232\183\179\232\191\135\229\188\149\229\175\188 \229\189\147\229\137\141\229\156\186\230\153\175\228\184\141\230\152\175\232\129\148\230\156\186\229\164\167\229\142\133")
    self.owner:Skip()
  end
end

function GuideStepView_MultiLobby:GetComponentList()
  return self.componentList or {}
end

function GuideStepView_MultiLobby:OnSkip()
  self.isRemove = true
end

function GuideStepView_MultiLobby:OnFinish()
  self.isRemove = true
  local guideId = self.stepData.GuideId
  if guideId == EGuideId.Multi_Focus_QuickJoin then
    standReportEventWithLog(3910, "NEW_GUIDE_QUICK_GAME", "guide_quick_join", "click", {standby1 = 1})
  elseif guideId == EGuideId.Multi_ForceFocus_QuickJoin then
    standReportEventWithLog(3910, "NEW_GUIDE_QUICK_GAME", "guide_quick_join", "click", {standby1 = 2})
  elseif guideId == EGuideId.Multi_Focus_MapCard then
    standReportEventWithLog(3910, "NEW_GUIDE_QUICK_GAME", "guide_quick_join", "click", {standby1 = 3})
  end
end

function GuideStepView_MultiLobby:CheckUIResName(SceneId, ResType)
  if SceneId == EGuideScene.MultiLobby then
    local uiResName = "GuideMain_MultiLobby"
    if ResType == GuideMultiLobbyTemplateStyle.CREATE_WORLD_POPUP then
      uiResName = "GuideMain_MultiLobby"
    elseif ResType == GuideMultiLobbyTemplateStyle.QUICK_JOIN or ResType == GuideMultiLobbyTemplateStyle.QUICK_JOIN_FORCE then
      uiResName = "GuideMain_MultiLobby2"
    elseif ResType == GuideMultiLobbyTemplateStyle.MAP_CARD then
      uiResName = "GuideMain_MultiLobby3"
    elseif ResType == GuideMultiLobbyTemplateStyle.JOIN_WORLD_POPUP then
      uiResName = "GuideMain_MultiLobby4"
    else
      uiResName = "GuideMain_MultiLobby"
    end
    return uiResName
  end
end

function GuideStepView_MultiLobby:onRemove()
  if not self.isRemove then
    self.owner:Skip()
  end
end
