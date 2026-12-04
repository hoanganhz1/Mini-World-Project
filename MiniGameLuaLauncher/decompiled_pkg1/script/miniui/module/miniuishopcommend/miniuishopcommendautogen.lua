local MiniUIShopCommendAutoGen = Class("MiniUIShopCommendAutoGen", ClassList.MiniUICommonNodeClass)
local MiniUIShopCommendCtrl, MiniUIShopCommendModel, MiniUIShopCommendView = GetInst("MiniUIManager"):GetMVC("MiniUIShopCommendAutoGen")

function MiniUIShopCommendAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MiniUIShopCommendAutoGen", {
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

function MiniUIShopCommendAutoGen:onShow()
  self.ctrl:Refresh()
end

function MiniUIShopCommendAutoGen:onHide()
  self.ctrl:Reset()
end

function MiniUIShopCommendAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MiniUIShopCommendView:GetHandleNodes()
  self.root:SetFrameLevel(1011)
  self.widgets = {}
  self.widgets.Btn_Buy = self.root:getChild("Btn_Buy")
  self.widgets.Btn_OwnAvatar = self.root:getChild("Btn_OwnAvatar")
  self.widgets.Btn_Details = self.root:getChild("Btn_Details")
  self.widgets.Btn_PicLeft = self.root:getChild("Btn_PicLeft")
  self.widgets.Btn_PicRight = self.root:getChild("Btn_PicRight")
  self.widgets.Btn_PicClick = self.root:getChild("n26")
  self.widgets.Btn_AvatarLeft = self.root:getChild("Btn_AvatarLeft")
  self.widgets.Btn_AvatarRight = self.root:getChild("Btn_AvatarRight")
  self.widgets.Loader_SelectAvatar = self.root:getChild("Loader_SelectAvatar")
  self.widgets.Tex = self.widgets.Btn_PicClick:getChild("n3")
  self.widgets.Title = self.root:getChild("Title")
  self.widgets.items = {}
  for i = 1, 4 do
    self.widgets.items[i] = self.root:getChild("Item" .. i)
  end
  self.widgets.itemBuyBtns = {}
  self.widgets.iconItems = {}
  for k, view in pairs(self.widgets.items) do
    self.widgets.itemBuyBtns[k] = view:getChild("Btn_Buy")
    self.widgets.iconItems[k] = view:getChild("Btn_IconItem")
  end
end

function MiniUIShopCommendCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Btn_Buy, UIEventType_Click, function(obj, context)
    if self.OnBtnBuyClick then
      self:OnBtnBuyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Btn_Details, UIEventType_Click, function(obj, context)
    if self.OnBtnDetailClick then
      self:OnBtnDetailClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Btn_PicLeft, UIEventType_Click, function(obj, context)
    if self.OnBtnPicLeftClick then
      self:OnBtnPicLeftClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Btn_PicRight, UIEventType_Click, function(obj, context)
    if self.OnBtnPicRightClick then
      self:OnBtnPicRightClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Btn_PicClick, UIEventType_Click, function(obj, context)
    if self.OnBtnScrollingPicClick then
      self:OnBtnScrollingPicClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Btn_AvatarLeft, UIEventType_Click, function(obj, context)
    if self.OnBtnAvatarLeftClick then
      self:OnBtnAvatarLeftClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Btn_AvatarRight, UIEventType_Click, function(obj, context)
    if self.OnBtnAvatarRightClick then
      self:OnBtnAvatarRightClick(obj, context)
    end
  end)
  for i = 1, 4 do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.itemBuyBtns[i], UIEventType_Click, function(obj, context)
      if self.OnItemBtnBuyClick then
        self:OnItemBtnBuyClick(obj, context, i)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.iconItems[i], UIEventType_Click, function(obj, context)
      if self.OnItemClick then
        self:OnItemClick(obj, context, i)
      end
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Loader_SelectAvatar, UIEventType_TouchBegin, function(obj, context)
    self:avatarLoaderTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Loader_SelectAvatar, UIEventType_TouchMove, function(obj, context)
    self:avatarLoaderTouchMove(obj, context)
  end)
end
