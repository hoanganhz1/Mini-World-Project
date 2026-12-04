local GuideStepView_MoreGame = Class("GuideStepView_MoreGame", ClassList.MiniUICommonNodeClass)

local function _DebugGuideLog(...)
  DebugGuideLog("GuideStepView_MoreGame", ...)
end

function GuideStepView_MoreGame:OnEnterGuideView(_guideStep, _stepData, _viewCfg)
  self.isRemove = false
  self.componentList = {}
  self.owner = _guideStep
  self.stepData = _stepData
  self.viewCfg = _viewCfg
  self.stepData.Content = self.viewCfg.content
  _DebugGuideLog("[GuideStepView_MoreGame:OnEnterGuideView]", self.stepData)
  self:OnScreenAdapt()
  self.rootNode:setClickPass(false)
end

function GuideStepView_MoreGame:OnScreenAdapt()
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

function GuideStepView_MoreGame:GetRoot()
  return self.rootNode
end

function GuideStepView_MoreGame:SetComponentList(componentList)
  self.componentList = componentList
end

function GuideStepView_MoreGame:GetComponentList()
  return self.componentList
end

function GuideStepView_MoreGame:OnSkip()
  self.isRemove = true
end

function GuideStepView_MoreGame:OnFinish()
  self.isRemove = true
end

function GuideStepView_MoreGame:CheckUIResName(SceneId, ResType)
  if SceneId == EGuideScene.MoreGame then
    return "GuideMain_Common"
  end
end

function GuideStepView_MoreGame:onRemove()
  if not self.isRemove then
    self.owner:Skip()
  end
end
