local main_createroleView = Class("main_createroleView", ClassList.UIBaseView)

function main_createroleView:Create(param)
  return ClassList.main_createroleView.new(param)
end

function main_createroleView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
