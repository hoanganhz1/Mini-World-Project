local main_letterView = Class("main_letterView", ClassList.UIBaseView)

function main_letterView:Create(param)
  return ClassList.main_letterView.new(param)
end

function main_letterView:Init(param)
  self.super:Init(param)
end

function main_letterView:InitView()
  self.widgets.img_paper_bg:setURL("ui/mobile/texture0/bigtex/board_paper_yqh.png")
  self.widgets.img_ribbon_yqh:setURL("ui/mobile/texture0/bigtex/img_ribbon_yqh.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end
