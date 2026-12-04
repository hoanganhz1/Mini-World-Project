local IceFieldDoubleConfirmView = Class("IceFieldDoubleConfirmView", ClassList.UIBaseView)

function IceFieldDoubleConfirmView:Create(param)
  return ClassList.IceFieldDoubleConfirmView.new(param)
end

function IceFieldDoubleConfirmView:Init(param)
  self.super:Init(param)
end

function IceFieldDoubleConfirmView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end
