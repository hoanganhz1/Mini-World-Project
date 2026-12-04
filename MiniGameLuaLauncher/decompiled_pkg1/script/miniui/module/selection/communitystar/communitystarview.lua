local CommunitystarView = Class("CommunitystarView", ClassList.UIBaseView)

function CommunitystarView:Create(param)
  return ClassList.CommunitystarView.new(param)
end

function CommunitystarView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
