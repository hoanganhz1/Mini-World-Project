local main_hallView = Class("main_hallView", ClassList.UIBaseView)

function main_hallView:Create(param)
  return ClassList.main_hallView.new(param)
end

function main_hallView:Init(param)
  self.super:Init(param)
end

function main_hallView:InitView(param)
  self.widgets.bg_normal_sky:setURL("ui/mobile/texture0/bigtex/bg_normal_sky.png")
  self.widgets.bg_void_invasion_behind:setURL("ui/mobile/texture0/bigtex/bg_void_invasion_behind.png")
  self.widgets.bg_void_invasion_prospect:setURL("ui/mobile/texture0/bigtex/bg_void_invasion_prospect.png")
  self.widgets.bg_great_wall_damage:setURL("ui/mobile/texture0/bigtex/bg_great_wall_damage.png")
  self.widgets.bg_great_wall:setURL("ui/mobile/texture0/bigtex/bg_great_wall.png")
  self.widgets.bg_lawn:setURL("ui/mobile/texture0/bigtex/bg_lawn.png")
  self.widgets.bg_architecture:setURL("ui/mobile/texture0/bigtex/bg_architecture.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end
