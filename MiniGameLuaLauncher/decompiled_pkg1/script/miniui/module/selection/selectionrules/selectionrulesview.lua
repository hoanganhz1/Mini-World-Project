local selectionRulesView = Class("selectionRulesView", ClassList.UIBaseView)

function selectionRulesView:Create(param)
  return ClassList.selectionRulesView.new(param)
end

function selectionRulesView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
