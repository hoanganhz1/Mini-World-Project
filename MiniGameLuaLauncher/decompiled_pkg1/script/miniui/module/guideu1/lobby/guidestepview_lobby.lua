local GuideStepView_Lobby = Class("GuideStepView_Lobby", ClassList.MiniUICommonNodeClass)

local function _DebugGuideLog(...)
  DebugGuideLog("GuideStepView_Lobby", ...)
end

function GuideStepView_Lobby:OnEnterGuideView(_guideStep, _stepData, _viewCfg)
  self.isRemove = false
  self.componentList = {}
  self.owner = _guideStep
  self.stepData = _stepData
  self.viewCfg = _viewCfg
  self.stepData.Content = self.viewCfg.content
  _DebugGuideLog("[GuideStepView_Lobby:OnEnterGuideView]GuideId=", self.stepData.GuideId)
  self:OnScreenAdapt()
  self.rootNode:setClickPass(false)
end

function GuideStepView_Lobby:OnScreenAdapt()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(root, Size_RelationType)
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(2000)
end

function GuideStepView_Lobby:GetRoot()
  return self.rootNode
end

function GuideStepView_Lobby:SetComponentList(componentList)
  self.componentList = componentList
  if getglobal("ConcelHUDFrame") and getglobal("ConcelHUDFrame"):IsShown() or false == getglobal("MiniLobbyFrame"):IsShown() and false == GetInst("MiniUIManager"):IsShown("MainV2LobbyCtrl") then
    _DebugGuideLog("\232\183\179\232\191\135\229\188\149\229\175\188 \229\189\147\229\137\141\229\156\186\230\153\175\228\184\141\230\152\175\229\164\167\229\142\133")
    self.owner:Skip()
  end
  local guideId = self.stepData.GuideId
  if guideId == EGuideId.Lobby_Bubble_Archive then
    standReportEventWithLog(3910, "NEW_GUIDE_START_MAIN_PAGE", "Bubble", "view", {standby1 = 2})
  elseif guideId == EGuideId.Lobby_Bubble_Multi then
    standReportEventWithLog(3910, "NEW_GUIDE_START_MAIN_PAGE", "Bubble", "view", {standby1 = 1})
  elseif guideId == EGuideId.Lobby_Focus_Archive then
    standReportEventWithLog(3910, "NEW_GUIDE_MAIN_PAGE", "page", "view", {standby1 = 2})
  elseif guideId == EGuideId.Lobby_Focus_Multi then
    standReportEventWithLog(3910, "NEW_GUIDE_MAIN_PAGE", "page", "view", {standby1 = 1})
  end
end

function GuideStepView_Lobby:GetComponentList()
  return self.componentList
end

function GuideStepView_Lobby:OnSkip()
  self.isRemove = true
end

function GuideStepView_Lobby:OnFinish()
  self.isRemove = true
  local guideId = self.stepData.GuideId
  if guideId == EGuideId.Lobby_Focus_Archive then
    standReportEventWithLog(3910, "NEW_GUIDE_MAIN_PAGE", "guide_button", "click", {standby1 = 2})
  elseif guideId == EGuideId.Lobby_Focus_Multi then
    standReportEventWithLog(3910, "NEW_GUIDE_MAIN_PAGE", "guide_button", "click", {standby1 = 1})
  end
end

function GuideStepView_Lobby:CheckUIResName(SceneId, ResType)
  if SceneId == EGuideScene.Lobby then
    return "GuideMain_Lobby"
  end
end

function GuideStepView_Lobby:onRemove()
  if not self.isRemove then
    self.owner:Skip()
  end
end
