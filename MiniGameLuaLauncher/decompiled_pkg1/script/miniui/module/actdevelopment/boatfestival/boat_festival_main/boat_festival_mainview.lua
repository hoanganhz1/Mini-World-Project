local boat_festival_mainView = Class("boat_festival_mainView", ClassList.UIBaseView)

function boat_festival_mainView:Create(param)
  return ClassList.boat_festival_mainView.new(param)
end

function boat_festival_mainView:Init(param)
  self.super:Init(param)
end

function boat_festival_mainView:InitView()
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/bg_festival_bg.png")
  self.widgets.loader_map_1:setURL("ui/mobile/texture0/bigtex/bg_festival_map01.png")
  self.widgets.loader_map_2:setURL("ui/mobile/texture0/bigtex/bg_festival_map02.png")
  self.widgets.loader_photo01:setURL("ui/mobile/texture0/bigtex/bg_festival_photo01.png")
  self.widgets.loader_photo02:setURL("ui/mobile/texture0/bigtex/bg_festival_photo02.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
