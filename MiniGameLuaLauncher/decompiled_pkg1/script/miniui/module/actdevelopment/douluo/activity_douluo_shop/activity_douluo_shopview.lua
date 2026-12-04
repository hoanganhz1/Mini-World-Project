local activity_douluo_shopView = Class("activity_douluo_shopView", ClassList.UIBaseView)

function activity_douluo_shopView:Create(param)
  return ClassList.activity_douluo_shopView.new(param)
end

function activity_douluo_shopView:Init(param)
  self.super:Init(param)
  local img_loader1 = self.root:getChild("loader_bg04")
  img_loader1:setURL("ui/mobile/texture0/bigtex/img_douluo_bg_chip_shop.png")
  local img_loader2 = self.root:getChild("loader_img_douluo_bg_douluo_shop")
  img_loader2:setURL("ui/mobile/texture0/bigtex/img_douluo_bg_douluo_shop.png")
  local img_loader3 = self.root:getChild("loader_dressbg")
  img_loader3:setURL("ui/mobile/texture0/bigtex/img_douluo_board_avatar_shop.png")
  local img_loader4 = self.root:getChild("loader_img_douluo_board_shop")
  img_loader4:setURL("ui/mobile/texture0/bigtex/img_douluo_board_shop.png")
  local img_loader5 = self.root:getChild("loader_img_douluo_board_tab")
  img_loader5:setURL("ui/mobile/texture0/bigtex/img_douluo_board_tab.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function activity_douluo_shopView:InitView()
  self.root:SetFrameLevel(7)
  self.widgets.image_title:setURL("ui://activity_douluo_comtitle/c_lang_title/douluo_shoptitle_" .. get_game_lang())
end
