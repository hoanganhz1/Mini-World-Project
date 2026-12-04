local main_hallAutoGen = Class("main_hallAutoGen", ClassList.MiniUICommonNodeClass)
local main_hallCtrl, main_hallModel, main_hallView = GetInst("MiniUIManager"):GetMVC("main_hallAutoGen")

function main_hallAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_hallAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function main_hallAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_hallAutoGen:onHide()
  self.ctrl:Reset()
end

function main_hallAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_hallCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnBirthday, UIEventType_Click, function(obj, context)
    if self.BtnBirthdayClick then
      self:BtnBirthdayClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGreateWall, UIEventType_Click, function(obj, context)
    if self.BtnGreateWallClick then
      self:BtnGreateWallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnSavage, UIEventType_Click, function(obj, context)
    if self.BtnSavageClick then
      self:BtnSavageClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listTeam, UIEventType_ClickItem, function(obj, context)
    if self.ListTeamClickItem then
      self:ListTeamClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listTeam, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListTeamItemRenderer then
      self:ListTeamItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeButton, UIEventType_Click, function(obj, context)
    if self.CloseButtonClick then
      self:CloseButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnShop, UIEventType_Click, function(obj, context)
    if self.BtnShopClick then
      self:BtnShopClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnWish, UIEventType_Click, function(obj, context)
    if self.BtnWishClick then
      self:BtnWishClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnSkin, UIEventType_Click, function(obj, context)
    if self.BtnSkinClick then
      self:BtnSkinClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnCreateMatch, UIEventType_Click, function(obj, context)
    if self.BtnCreateMatchClick then
      self:BtnCreateMatchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnparty, UIEventType_Click, function(obj, context)
    if self.BtnPartyClick then
      self:BtnPartyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRight, UIEventType_Click, function(obj, context)
    if self.BtnRightClick then
      self:BtnRightClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabFriends, UIEventType_ClickItem, function(obj, context)
    if self.TabFriendsClickItem then
      self:TabFriendsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabFriends, "GList.itemRenderer", function(comp, idx, obj)
    if self.TabFriendsItemRenderer then
      self:TabFriendsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listFriends, UIEventType_ClickItem, function(obj, context)
    if self.ListFriendsClickItem then
      self:ListFriendsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listFriends, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListFriendsItemRenderer then
      self:ListFriendsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg_normal_sky, UIEventType_Click, function(obj, context)
    if self.BtnBgHallClick then
      self:BtnBgHallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg_void_invasion_behind, UIEventType_Click, function(obj, context)
    if self.BtnBgHallClick then
      self:BtnBgHallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg_void_invasion_prospect, UIEventType_Click, function(obj, context)
    if self.BtnBgHallClick then
      self:BtnBgHallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg_great_wall_damage, UIEventType_Click, function(obj, context)
    if self.BtnBgHallClick then
      self:BtnBgHallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg_great_wall, UIEventType_Click, function(obj, context)
    if self.BtnBgHallClick then
      self:BtnBgHallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg_lawn, UIEventType_Click, function(obj, context)
    if self.BtnBgHallClick then
      self:BtnBgHallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.iconMoneyController, UIEventType_Click, function(obj, context)
    if self.IconMoneyClick then
      self:IconMoneyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mask, UIEventType_Click, function(obj, context)
    if self.Masklick then
      self:Masklick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg_architecture, UIEventType_Click, function(obj, context)
    if self.BgArchitecturelick then
      self:BgArchitecturelick(obj, context)
    end
  end)
end

function main_hallView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnBirthday = self.root:getChild("btnBirthday")
  self.widgets.btnGreateWall = self.root:getChild("btnGreateWall")
  self.widgets.btnSavage = self.root:getChild("btnSavage")
  self.widgets.listTeam = self.root:getChild("listTeam")
  self.widgets.closeButton = self.root:getChild("closeButton")
  self.widgets.btnShop = self.root:getChild("btnShop")
  self.widgets.btnShopController = self.widgets.btnShop:getController("icon")
  self.widgets.btnShopController:setSelectedIndex(3)
  self.widgets.btnWish = self.root:getChild("btnWish")
  self.widgets.btnWishController = self.widgets.btnWish:getController("icon")
  self.widgets.btnWishController:setSelectedIndex(1)
  self.widgets.btnWishBg = self.root:getChild("n28")
  self.widgets.btnSkin = self.root:getChild("btnSkin")
  self.widgets.btnSkinBg = self.root:getChild("n31")
  self.widgets.btnCreateMatch = self.root:getChild("btnCreateMatch")
  self.widgets.btnCreateMatchController = self.widgets.btnCreateMatch:getController("icon")
  self.widgets.btnCreateMatchController:setSelectedIndex(2)
  self.widgets.btnCreateMatchBg = self.root:getChild("n25")
  self.widgets.btnRight = self.root:getChild("btnRight")
  self.widgets.tabFriends = self.root:getChild("tabFriends")
  self.widgets.listFriends = self.root:getChild("listFriends")
  self.widgets.bg_normal_sky = self.root:getChild("bg_normal_sky")
  self.widgets.bg_void_invasion_behind = self.root:getChild("bg_void_invasion_behind")
  self.widgets.bg_void_invasion_prospect = self.root:getChild("bg_void_invasion_prospect")
  self.widgets.bg_great_wall_damage = self.root:getChild("bg_great_wall_damage")
  self.widgets.bg_great_wall = self.root:getChild("bg_great_wall")
  self.widgets.bg_lawn = self.root:getChild("bg_lawn")
  self.widgets.rightFriends = self.root:getChild("rightFriends")
  self.widgets.btnRightController = self.widgets.btnRight:getController("button")
  self.widgets.tfActivityTime = self.root:getChild("tfActivityTime_r1")
  self.widgets.tfActivityTime2 = self.root:getChild("tfActivityTime_w1")
  self.widgets.tfActivityTimeDesc = self.root:getChild("tfActivityTime_r2")
  self.widgets.tfActivityTimeDesc2 = self.root:getChild("tfActivityTime_w2")
  self.widgets.tfSavage = self.root:getChild("tfSavage")
  self.widgets.tfCountTime = self.root:getChild("tfCountTime")
  self.widgets.tabMain = self.root:getController("tips")
  self.widgets.btnparty = self.root:getChild("btnparty")
  self.widgets.btnpartyController = self.widgets.btnparty:getController("icon")
  self.widgets.btnpartyController:setSelectedIndex(4)
  self.widgets.tfTotalMoney = self.root:getChild("tfTotalMoney")
  self.widgets.iconMoneyController = self.root:getChild("iconMoney")
  self.widgets.guardTaskController = self.widgets.iconMoneyController:getController("tpPress")
  self.widgets.iconMoney = self.widgets.iconMoneyController:getChild("iconMoney")
  self.widgets.iconMoneyGrey = self.widgets.iconMoneyController:getChild("iconMoney_grey")
  self.widgets.tfMoney = self.widgets.iconMoneyController:getChild("tfMoney")
  self.widgets.tfTeamNums = self.widgets.iconMoneyController:getChild("tfTeamNums")
  self.widgets.tfreceived = self.widgets.iconMoneyController:getChild("tfreceived")
  self.widgets.iconTotalMoney = self.root:getChild("iconTotalMoney")
  self.widgets.downGroup = self.root:getChild("down")
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.mask:setVisible(false)
  self.widgets.guide1 = self.root:getChild("guide1")
  self.widgets.guide1:setVisible(false)
  self.widgets.guide2 = self.root:getChild("guide2")
  self.widgets.guide2:setVisible(false)
  self.widgets.bg_architecture = self.root:getChild("bg_architecture")
  self.widgets.animBlackSmoke = self.root:getChild("n117")
  self.widgets.animBlackSmoke:setVisible(false)
  self.widgets.animCloudDismiss = self.root:getChild("n118")
  self.widgets.animCloudDismiss:setVisible(false)
  self.widgets.btnTfBirthday = self.widgets.btnBirthday:getChild("title")
  self.widgets.btnTfGreateWall = self.widgets.btnGreateWall:getChild("title")
  self.widgets.btnTfSavage = self.widgets.btnSavage:getChild("title")
  self.widgets.tfCreateMatch = self.root:getChild("tfCreateMatch")
  self.widgets.tfSkin = self.root:getChild("tfSkin")
  self.widgets.tfWish = self.root:getChild("tfWish")
  self.widgets.tfShop = self.root:getChild("tfShop")
  self.widgets.tfpatry = self.root:getChild("tfpatry")
  self.widgets.tfTeamDesc = self.root:getChild("tfTeamDesc")
  self.widgets.tfintroductory_text1 = self.root:getChild("tfintroductory_text1")
  self.widgets.tfintroductory_text2 = self.root:getChild("tfintroductory_text2")
end
