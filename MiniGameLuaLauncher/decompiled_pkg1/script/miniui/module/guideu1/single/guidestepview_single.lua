local GuideStepView_Single = Class("GuideStepView_Single", ClassList.MiniUICommonNodeClass)

local function _DebugGuideLog(...)
  DebugGuideLog("GuideStepView_Single", ...)
end

function GuideStepView_Single:OnEnterGuideView(_guideStep, _stepData, _vieCfg)
  self.isRemove = false
  self.componentList = {}
  self.owner = _guideStep
  self.stepData = _stepData
  self.viewCfg = _vieCfg
  self.stepData.Content = self.viewCfg.content
  _DebugGuideLog("[GuideStepView_Single:OnEnterGuideView]", self.stepData)
  self:OnScreenAdapt()
end

function GuideStepView_Single:OnScreenAdapt()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(root, Width_RelationType)
  self.rootNode:addRelation(root, Height_RelationType)
  local frameLevel = 6100
  if self.stepData.frameLevel then
    frameLevel = self.stepData.frameLevel
  end
  if getglobal("lobbyMapArchiveList") and frameLevel <= getglobal("lobbyMapArchiveList"):GetFrameLevel() then
    frameLevel = getglobal("lobbyMapArchiveList"):GetFrameLevel() + 1
  end
  self.rootNode:SetFrameLevel(frameLevel)
end

function GuideStepView_Single:setRoot(root)
  self.rootNode = root
  self.rootNode:SetFrameStrata(4)
  self.rootNode:SetFrameLevel(6100)
end

function GuideStepView_Single:GetRoot(root)
  return self.rootNode
end

function GuideStepView_Single:SetComponentList(componentList)
  self.componentList = componentList
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.Survival) then
    if not GetInst("MiniUIManager"):IsShown("MapArchiveList") then
      _DebugGuideLog("\232\183\179\232\191\135\229\188\149\229\175\188 \230\150\176\233\166\150\233\161\181-\229\189\147\229\137\141\229\156\186\230\153\175\228\184\141\230\152\175\230\150\176\229\141\149\228\186\186\229\173\152\230\161\163")
      self.owner:Skip()
    end
  elseif IsUIFrameShown("ConcelHUDFrame") or not IsUIFrameShown("lobbyMapArchiveList") then
    _DebugGuideLog("\232\183\179\232\191\135\229\188\149\229\175\188 \229\189\147\229\137\141\229\156\186\230\153\175\228\184\141\230\152\175\229\141\149\228\186\186\229\173\152\230\161\163")
    self.owner:Skip()
  elseif GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetOpenOtherUI() then
    _DebugGuideLog("\232\183\179\232\191\135\229\188\149\229\175\188 \229\189\147\229\137\141\229\156\186\230\153\175\230\137\147\229\188\128\228\186\134\229\133\182\228\187\150UI")
    self.owner:Skip()
  end
  local guideId = self.stepData.GuideId
  if guideId == EGuideId.Archive_Bubble_MyMap then
    standReportEventWithLog(3910, "NEW_GUIDE_START_GAME_PAGE", "Bubble", "view", {standby1 = 1})
  elseif guideId == EGuideId.Archive_Bubble_CreateMap then
    standReportEventWithLog(3910, "NEW_GUIDE_START_GAME_PAGE", "Bubble", "view", {standby1 = 2})
  elseif guideId == EGuideId.Archive_Bubble_Close then
    standReportEventWithLog(3910, "NEW_GUIDE_START_GAME_PAGE", "Bubble", "view", {standby1 = 3})
  end
end

function GuideStepView_Single:GetComponentList()
  return self.componentList
end

function GuideStepView_Single:OnSkip()
  self.isRemove = true
end

function GuideStepView_Single:OnFinish()
  self.isRemove = true
  local guideId = self.stepData.GuideId
  if guideId == EGuideId.Archive_Focus_CreateMap then
    standReportEventWithLog(3910, "NEW_GUIDE_QUICK_GAME", "create_new_world", "click")
  end
end

function GuideStepView_Single:CheckUIResName(SceneID, ResType)
  if SceneID == EGuideScene.Single or SceneID == EGuideScene.SingleCreateWorld then
    local uiResName = "GuideMain_Single"
    if ResType == GuideSingleTemplateStyle.CREATE_WORLD_BTN then
      uiResName = "GuideMain_Single1"
    elseif ResType == GuideSingleTemplateStyle.CREATE_WORLD_POPUP then
      uiResName = "GuideMain_Single2"
    end
    return uiResName
  end
end

function GuideStepView_Single:onRemove()
  if not self.isRemove then
    self.owner:Skip()
  end
end

function GuideStepView_Single:DoFinish()
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.Survival) then
    self.owner:Finish()
    return
  end
  if getglobal("lobbyMapArchiveList"):IsShown() and GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetOpenOtherUI() then
    self.owner:Skip()
  else
    self.owner:Finish()
  end
end
