local MessageBoxView = Class("MessageBoxView", ClassList.UIBaseView)

function MessageBoxView:Create(param)
  return ClassList.MessageBoxView.new(param)
end

function MessageBoxView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
