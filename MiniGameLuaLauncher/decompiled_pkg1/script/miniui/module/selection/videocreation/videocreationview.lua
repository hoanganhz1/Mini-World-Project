local VideoCreationView = Class("VideoCreationView", ClassList.UIBaseView)

function VideoCreationView:Create(param)
  return ClassList.VideoCreationView.new(param)
end

function VideoCreationView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
