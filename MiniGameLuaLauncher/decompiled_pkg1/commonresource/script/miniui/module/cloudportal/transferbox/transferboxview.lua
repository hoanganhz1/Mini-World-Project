local TransferBoxView = Class("TransferBoxView", ClassList.UIBaseView)

function TransferBoxView:Create(param)
  return ClassList.TransferBoxView.new(param)
end

function TransferBoxView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  local currRootNode = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.root:addRelation(currRootNode, Size_RelationType)
end

function TransferBoxView:InitView()
end
