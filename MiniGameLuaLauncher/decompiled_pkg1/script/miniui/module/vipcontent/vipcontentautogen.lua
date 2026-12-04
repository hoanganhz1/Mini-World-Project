local VipContentAutoGen = Class("VipContentAutoGen", ClassList.MiniUICommonNodeClass)
local VipContentCtrl, VipContentModel, VipContentView = GetInst("MiniUIManager"):GetMVC("VipContentAutoGen")

function VipContentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VipContentAutoGen", {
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

function VipContentAutoGen:onShow()
  self.ctrl:Refresh()
end

function VipContentAutoGen:onHide()
  self.ctrl:Reset()
end

function VipContentAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VipContentCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buyBtn, UIEventType_Click, function(obj, context)
    if self.BuyBtnClick then
      self:BuyBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBtn, UIEventType_Click, function(obj, context)
    if self.DetailClick then
      self:DetailClick(obj, context)
    end
  end)
end

function VipContentView:GetHandleNodes()
  self.root:SetFrameLevel(1012)
  self.widgets = {}
  self.widgets.backloader = self.root:getChild("backloader")
  self.widgets.roleloader = self.root:getChild("roleloader")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.buyBtn = self.root:getChild("buyBtn")
  self.widgets.detailBtn = self.root:getChild("detailBtn")
  self.widgets.title1 = self.root:getChild("reTitle1")
  self.widgets.title2 = self.root:getChild("reTitle2")
  self.widgets.getItems1 = {}
  self.widgets.getItems1[#self.widgets.getItems1 + 1] = self.root:getChild("re1_1")
  self.widgets.getItems1[#self.widgets.getItems1 + 1] = self.root:getChild("re1_2")
  self.widgets.getItems1[#self.widgets.getItems1 + 1] = self.root:getChild("re1_3")
  self.widgets.getItems2 = {}
  self.widgets.getItems2[#self.widgets.getItems2 + 1] = self.root:getChild("re2_1")
  self.widgets.getItems2[#self.widgets.getItems2 + 1] = self.root:getChild("re2_2")
  self.widgets.getItems2[#self.widgets.getItems2 + 1] = self.root:getChild("re2_3")
  self.widgets.getItems2[#self.widgets.getItems2 + 1] = self.root:getChild("re2_4")
  self.widgets.getItems2[#self.widgets.getItems2 + 1] = self.root:getChild("re2_5")
  self.widgets.getItems2[#self.widgets.getItems2 + 1] = self.root:getChild("re2_6")
  self.widgets.hasBuyTitle = self.root:getChild("hasBuyTitle")
  self.widgets.title = self.widgets.hasBuyTitle:getChild("title")
  self.widgets.timeText = self.widgets.hasBuyTitle:getChild("timeText")
  self.widgets.BuyBtn = self.root:getChild("buyBtn")
  self.widgets.BuyBtnPrice = self.widgets.BuyBtn:getChild("priceText")
  self.widgets.BuyBtnContent = self.widgets.BuyBtn:getChild("content")
end
