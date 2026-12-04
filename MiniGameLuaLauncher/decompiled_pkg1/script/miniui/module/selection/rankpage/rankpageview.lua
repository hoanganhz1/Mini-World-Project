local rankPageView = Class("rankPageView", ClassList.UIBaseView)

function rankPageView:Create(param)
  return ClassList.rankPageView.new(param)
end

function rankPageView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
