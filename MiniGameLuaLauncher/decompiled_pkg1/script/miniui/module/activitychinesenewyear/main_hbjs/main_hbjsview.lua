local main_hbjsView = Class("main_hbjsView", ClassList.UIBaseView)

function main_hbjsView:Create(param)
  return ClassList.main_hbjsView.new(param)
end

function main_hbjsView:Init(param)
  self.super:Init(param)
  local bg_loader = self.root:getChild("loader_bg")
  bg_loader:setURL("ui/mobile/texture0/bigtex/img_bg_lpkjs.png")
  local frame_loader = self.root:getChild("loader_frame")
  frame_loader:setURL("ui/mobile/texture0/bigtex/img_lpkjs.png")
  local loader_price_dress = self.root:getChildByPath("btn_buy_dress.icon")
  loader_price_dress:setURL("ui://dwff8ht8nxx31f")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function main_hbjsView:InitView()
end
