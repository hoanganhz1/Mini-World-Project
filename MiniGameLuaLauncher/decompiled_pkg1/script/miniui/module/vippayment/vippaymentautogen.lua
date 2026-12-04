local VipPaymentAutoGen = Class("VipPaymentAutoGen", ClassList.MiniUICommonNodeClass)
local VipPaymentCtrl, VipPaymentModel, VipPaymentView = GetInst("MiniUIManager"):GetMVC("VipPaymentAutoGen")

function VipPaymentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VipPaymentAutoGen", {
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

function VipPaymentAutoGen:onShow()
  self.ctrl:Refresh()
end

function VipPaymentAutoGen:onHide()
  self.ctrl:Reset()
end

function VipPaymentAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VipPaymentCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_months_1, UIEventType_Click, function(obj, context)
    if self.Btn_months_1Click then
      self:Btn_months_1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_months_3, UIEventType_Click, function(obj, context)
    if self.Btn_months_3Click then
      self:Btn_months_3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_months_6, UIEventType_Click, function(obj, context)
    if self.Btn_months_6Click then
      self:Btn_months_6Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_months_12, UIEventType_Click, function(obj, context)
    if self.Btn_months_12Click then
      self:Btn_months_12Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_pay, UIEventType_Click, function(obj, context)
    if self.Btn_payClick then
      self:Btn_payClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cny, UIEventType_Click, function(obj, context)
    if self.Btn_cnyClick then
      self:Btn_cnyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_coin, UIEventType_Click, function(obj, context)
    if self.Btn_coinClick then
      self:Btn_coinClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_demand, UIEventType_Click, function(obj, context)
    if self.Btn_demandClick then
      self:Btn_demandClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_present, UIEventType_Click, function(obj, context)
    if self.Btn_presentClick then
      self:Btn_presentClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function VipPaymentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg = self.root:getChild("m1_bg")
  self.widgets.btn_months_1 = self.root:getChild("btn_months_1")
  self.widgets.btn_months_3 = self.root:getChild("btn_months_3")
  self.widgets.btn_months_6 = self.root:getChild("btn_months_6")
  self.widgets.btn_months_12 = self.root:getChild("btn_months_12")
  self.widgets.btn_months_selected_1 = self.root:getChild("btn_months_selected_1")
  self.widgets.btn_months_selected_3 = self.root:getChild("btn_months_selected_3")
  self.widgets.btn_months_selected_6 = self.root:getChild("btn_months_selected_6")
  self.widgets.btn_months_selected_12 = self.root:getChild("btn_months_selected_12")
  self.widgets.btn_pay = self.root:getChild("btn_pay")
  self.widgets.btn_cny = self.root:getChild("btn_cny")
  self.widgets.btn_coin = self.root:getChild("btn_coin")
  self.widgets.btn_demand = self.root:getChild("btn_demand")
  self.widgets.btn_present = self.root:getChild("btn_present")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.tips_time = self.root:getChild("txt_tips")
  self.widgets.controller_c1 = self.root:getController("c1")
  self.widgets.controller_c2 = self.root:getController("c2")
  self.widgets.controller_btn_coin = self.widgets.btn_coin:getController("select")
  self.widgets.controller_btn_cny = self.widgets.btn_cny:getController("select")
  self.widgets.controller_buychannel = self.root:getController("Buychannel")
  self.widgets.coin_price = self.widgets.btn_coin:getChild("price")
  self.widgets.btn_coin_title = self.widgets.btn_coin:getChild("title")
  self.widgets.CNY_price_discount = self.widgets.btn_cny:getChild("price_discount")
  self.widgets.CNY_price_original = self.widgets.btn_cny:getChild("price_original")
  self.widgets.CNY_discount = self.widgets.btn_cny:getChild("discount")
  self.widgets.CNY_coin_title = self.widgets.btn_cny:getChild("title")
  self.widgets.tips_gift = self.widgets.btn_cny:getChild("tips_gift")
end
