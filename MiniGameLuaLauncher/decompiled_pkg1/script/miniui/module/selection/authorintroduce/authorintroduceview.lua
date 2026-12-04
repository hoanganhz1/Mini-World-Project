local authorIntroduceView = Class("authorIntroduceView", ClassList.UIBaseView)

function authorIntroduceView:Create(param)
  return ClassList.authorIntroduceView.new(param)
end

function authorIntroduceView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
