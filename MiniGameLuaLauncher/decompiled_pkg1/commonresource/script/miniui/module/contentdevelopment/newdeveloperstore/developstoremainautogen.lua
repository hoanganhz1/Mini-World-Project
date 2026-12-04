local DevelopStoreMainAutoGen = Class("DevelopStoreMainAutoGen", ClassList.MiniUICommonNodeClass)
local DevelopStoreMainCtrl, DevelopStoreMainModel, DevelopStoreMainView = GetInst("MiniUIManager"):GetMVC("DevelopStoreMainAutoGen")

function DevelopStoreMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DevelopStoreMainAutoGen", {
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

function DevelopStoreMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function DevelopStoreMainAutoGen:onHide()
  self.ctrl:Reset()
end

function DevelopStoreMainAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DevelopStoreMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1BeanN3, UIEventType_Click, function(obj, context)
    if self.N1BeanN3Click then
      self:N1BeanN3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1CoinN3, UIEventType_Click, function(obj, context)
    if self.N1CoinN3Click then
      self:N1CoinN3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1Leftbuttons, UIEventType_ClickItem, function(obj, context)
    if self.N1LeftbuttonsClickItem then
      self:N1LeftbuttonsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n1Leftbuttons, "GList.itemRenderer", function(comp, idx, obj)
    if self.N1LeftbuttonsItemRenderer then
      self:N1LeftbuttonsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1Storehouse, UIEventType_Click, function(obj, context)
    if self.N1StorehouseClick then
      self:N1StorehouseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1N13, UIEventType_Click, function(obj, context)
    if self.N1N13Click then
      self:N1N13Click(obj, context)
    end
  end)
end

function DevelopStoreMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.close = self.root:getChildByPath("n1.n0.m2_close")
  self.widgets.title = self.root:getChildByPath("n1.m2_title")
  self.widgets.n1BeanN3 = self.root:getChildByPath("n1.m2_bean.n3")
  self.widgets.bean = self.root:getChildByPath("n1.m2_bean")
  self.widgets.n1CoinN3 = self.root:getChildByPath("n1.m2_coin.n3")
  self.widgets.coin = self.root:getChildByPath("n1.m2_coin")
  self.widgets.n1Leftbuttons = self.root:getChildByPath("n1.leftbuttons")
  self.widgets.n1Storehouse = self.root:getChildByPath("n1.storehouse")
  self.widgets.n1N13 = self.root:getChildByPath("n1.n13")
  self.widgets.backcomponent = self.root:getChildByPath("n1.m2_backcomponent")
end
