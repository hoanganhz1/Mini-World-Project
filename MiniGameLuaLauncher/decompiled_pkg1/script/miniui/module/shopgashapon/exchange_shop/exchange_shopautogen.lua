local Exchange_ShopAutoGen = Class("Exchange_ShopAutoGen", ClassList.MiniUICommonNodeClass)
local Exchange_ShopCtrl, Exchange_ShopModel, Exchange_ShopView = GetInst("MiniUIManager"):GetMVC("Exchange_ShopAutoGen")

function Exchange_ShopAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Exchange_ShopAutoGen", {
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

function Exchange_ShopAutoGen:onShow()
  self.ctrl:Refresh()
end

function Exchange_ShopAutoGen:onHide()
  self.ctrl:Reset()
end

function Exchange_ShopAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Exchange_ShopCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lottery1, UIEventType_Click, function(obj, context)
    if self.Btn_lottery1Click then
      self:Btn_lottery1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_commodity, UIEventType_ClickItem, function(obj, context)
    if self.List_commodityClickItem then
      self:List_commodityClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_commodity, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_commodityItemRenderer then
      self:List_commodityItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_details, UIEventType_Click, function(obj, context)
    if self.Btn_detailsClick then
      self:Btn_detailsClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_back, UIEventType_Click, function(obj, context)
    if self.Btn_backClick then
      self:Btn_backClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchBegin, function(obj, context)
    self:avatarLoaderTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchMove, function(obj, context)
    self:avatarLoaderTouchMove(obj, context)
  end)
end

function Exchange_ShopView:GetHandleNodes()
  self.root:SetFrameLevel(1012)
  self.widgets = {}
  self.widgets.btn_lottery1 = self.root:getChild("btn_lottery1")
  self.widgets.list_commodity = self.root:getChild("list_commodity")
  self.widgets.btn_details = self.root:getChild("btn_details")
  self.widgets.btn_back = self.root:getChild("btn_back")
  self.widgets.loader_cheap_bg = self.root:getChild("loader_cheap_bg")
  self.widgets.loader_title = self.root:getChild("loader_title")
  self.widgets.avatarLoader = self.root:getChild("loader_3D")
  self.widgets.costIcon = self.root:getChild("loader_money")
  self.widgets.cosetNum = self.root:getChild("title_info04")
  self.widgets.OwnIcon = self.root:getChild("loader_money01")
  self.widgets.OwnNum = self.root:getChild("title_info03")
end
