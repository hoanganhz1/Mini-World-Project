local main_mapView = Class("main_mapView", ClassList.UIBaseView)

function main_mapView:Create(param)
  return ClassList.main_mapView.new(param)
end

function main_mapView:Init(param)
  local loader_bg = self.root:getChild("loader_bg")
  loader_bg:setURL("ui/mobile/texture0/bigtex/img_WaterBattle.png")
  local loader_land = self.root:getChild("loader_land")
  loader_land:setURL("ui/mobile/texture0/bigtex/img_WaterCarnival_land.png")
  self.root:getChild("label_tangyear"):setVisible(false)
  self.root:getChild("label_moneyGod"):setVisible(false)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
