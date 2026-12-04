local FullGuideTmmTipView = Class("FullGuideTmmTipView", ClassList.UIBaseView)

function FullGuideTmmTipView:Create(param)
  return ClassList.FullGuideTmmTipView.new(param)
end

function FullGuideTmmTipView:Init(param)
  self.super:Init(param)
end

function FullGuideTmmTipView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
