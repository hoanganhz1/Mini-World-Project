local BlockRefsView = Class("BlockRefsView", ClassList.UIBaseView)

function BlockRefsView:Create(param)
  return ClassList.BlockRefsView.new(param)
end

function BlockRefsView:Init(param)
  self.super:Init(param)
end

function BlockRefsView:InitView()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Bottom_Bottom_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Middle_Middle_RelationType)
end
