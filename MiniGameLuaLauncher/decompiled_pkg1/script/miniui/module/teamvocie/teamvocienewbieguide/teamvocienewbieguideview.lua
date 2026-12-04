local TeamVocieNewbieGuideView = Class("TeamVocieNewbieGuideView", ClassList.UIBaseView)

function TeamVocieNewbieGuideView:Create(param)
  return ClassList.TeamVocieNewbieGuideView.new(param)
end

function TeamVocieNewbieGuideView:Init(param)
  self.super:Init(param)
end

function TeamVocieNewbieGuideView:InitView()
  self.widgets.comm = self.root:getChild("n9")
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(9999)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
