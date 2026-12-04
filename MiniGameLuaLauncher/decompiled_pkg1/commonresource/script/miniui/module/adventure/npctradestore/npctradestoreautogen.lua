local NpcTradeStoreAutoGen = Class("NpcTradeStoreAutoGen", ClassList.MiniUICommonNodeClass)
local NpcTradeStoreCtrl, NpcTradeStoreModel, NpcTradeStoreView = GetInst("MiniUIManager"):GetMVC("NpcTradeStoreAutoGen")

function NpcTradeStoreAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NpcTradeStoreAutoGen", {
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

function NpcTradeStoreAutoGen:onShow()
  self.ctrl:Refresh()
end

function NpcTradeStoreAutoGen:onHide()
  self.ctrl:Reset()
end

function NpcTradeStoreAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NpcTradeStoreCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.headBtn_close, UIEventType_Click, function(obj, context)
    if self.HeadBtn_closeClick then
      self:HeadBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buyBtn, UIEventType_Click, function(obj, context)
    if self.BuyBtnClick then
      self:BuyBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shopList, UIEventType_ClickItem, function(obj, context)
    if self.ShopListClickItem then
      self:ShopListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.shopList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ShopListItemRenderer then
      self:ShopListItemRenderer(comp, idx, obj)
    end
  end)
end

function NpcTradeStoreView:GetHandleNodes()
  self.widgets = {}
  self.widgets.headBtn_close = self.root:getChildByPath("m1_head.btn_close")
  self.widgets.head = self.root:getChild("m1_head")
  self.widgets.headIconLoader = self.root:getChildByPath("m1_headIcon.m1_loader")
  self.widgets.headIcon = self.root:getChild("m1_headIcon")
  self.widgets.msgMsgLabel = self.root:getChildByPath("m1_msg.m1_msgLabel")
  self.widgets.msg = self.root:getChild("m1_msg")
  self.widgets.buyBtn = self.root:getChild("m1_buyBtn")
  self.widgets.shopList = self.root:getChild("m1_shopList")
end
