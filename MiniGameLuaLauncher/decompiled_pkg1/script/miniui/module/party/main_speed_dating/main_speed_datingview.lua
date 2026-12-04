local main_speed_datingView = Class("main_speed_datingView", ClassList.UIBaseView)

function main_speed_datingView:Create(param)
  return ClassList.main_speed_datingView.new(param)
end

function main_speed_datingView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function main_speed_datingView:InitView()
  self.widgets.loader_bg_speed_dating:setURL("ui/mobile/texture0/bigtex/img_bg_speed_dating.png")
  self.widgets.loader_img_bg_card:setURL("ui/mobile/texture0/bigtex/img_bg_card.png")
  self.widgets.loader_amusement_park:setURL("ui/mobile/texture0/bigtex/img_amusement_park.png")
  self.widgets.loader_camping:setURL("ui/mobile/texture0/bigtex/img_camping.png")
  self.widgets.loader_school:setURL("ui/mobile/texture0/bigtex/img_school.png")
  self.widgets.loader_lawn_festival:setURL("ui/mobile/texture0/bigtex/img_lawn_festival.png")
end
