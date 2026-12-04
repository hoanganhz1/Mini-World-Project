local exchangeStoreView = Class("exchangeStoreView", ClassList.UIBaseView)

function exchangeStoreView:Create(param)
  return ClassList.exchangeStoreView.new(param)
end

function exchangeStoreView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
