local main_birthday_shopView = Class("main_birthday_shopView", ClassList.UIBaseView)

function main_birthday_shopView:Create(param)
  return ClassList.main_birthday_shopView.new(param)
end

function main_birthday_shopView:Init(param)
  self.super:Init(param)
end

function main_birthday_shopView:InitView()
  local bg_loader = self.root:getChild("loader_bg")
  bg_loader:setURL("ui/mobile/texture0/bigtex/bg_anniversary_shop.jpg")
  local n105 = self.root:getChild("n105")
  n105:setURL("ui/mobile/texture0/bigtex/img_anniversary_board.png")
  local frame_loader = self.root:getChild("loader_frame")
  frame_loader:setURL("ui/mobile/texture0/bigtex/img_anniversary_fg.png")
  local itemDef = DefMgr:getItemDef(GetInst("ActivityAnniversaryManager"):GetSpecialItemId())
  local url = "items/" .. itemDef.Icon .. ".png"
  self.widgets.iconTotalMoney:setURL(url)
  self.widgets.label_price_dress_icon:setURL(url)
  self.widgets.btn_dress:getController("tpTab"):setSelectedIndex(0)
  self.widgets.btn_fragment:getController("tpTab"):setSelectedIndex(1)
  self.widgets.btn_item:getController("tpTab"):setSelectedIndex(2)
  local _trans = self.root:getTransition("effect_balloon")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play", nil, -1, 0)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end
