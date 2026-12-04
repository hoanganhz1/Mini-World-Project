local TeamupMsgBoxView = Class("TeamupMsgBoxView", ClassList.UIBaseView)

function TeamupMsgBoxView:Create(param)
  return ClassList.TeamupMsgBoxView.new(param)
end

function TeamupMsgBoxView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(1506)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TeamupMsgBoxView:InitView()
end
