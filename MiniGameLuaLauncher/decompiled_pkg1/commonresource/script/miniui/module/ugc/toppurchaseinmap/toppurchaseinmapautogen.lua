local TopPurchaseInMapAutoGen = Class("TopPurchaseInMapAutoGen", ClassList.MiniUICommonNodeClass)
local TopPurchaseInMapCtrl, TopPurchaseInMapModel, TopPurchaseInMapView = GetInst("MiniUIManager"):GetMVC("TopPurchaseInMapAutoGen")

function TopPurchaseInMapAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TopPurchaseInMapAutoGen", {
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

function TopPurchaseInMapAutoGen:onShow()
  self.ctrl:Refresh()
end

function TopPurchaseInMapAutoGen:onHide()
  self.ctrl:Reset()
end

function TopPurchaseInMapAutoGen:onRemove()
  self.ctrl:RemoveUIEvents()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TopPurchaseInMapCtrl:RegisterUIEvents()
  self.keyCloseBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.keyADBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_adBtn, UIEventType_Click, function(obj, context)
    if self.ADBtnClicked then
      self:ADBtnClicked()
    end
  end)
  self.keyMiniPointBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_miniPointBtn, UIEventType_Click, function(obj, context)
    if self.MiniPointBtnClicked then
      self:MiniPointBtnClicked()
    end
  end)
  self.keyBuyBtn2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_buyBtn, UIEventType_Click, function(obj, context)
    if self.BuyBtnClicked then
      self:BuyBtnClicked()
    end
  end)
  self.keyBuyBtn2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_buyBtn2, UIEventType_Click, function(obj, context)
    if self.BuyTmpBtnClicked then
      self:BuyTmpBtnClicked()
    end
  end)
end

function TopPurchaseInMapCtrl:RemoveUIEvents()
  if self.keyCloseBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_closeBtn, self.keyCloseBtn)
    self.keyCloseBtn = nil
  end
  if self.keyADBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_adBtn, self.keyADBtn)
    self.keyADBtn = nil
  end
  if self.keyMiniPointBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_miniPointBtn, self.keyMiniPointBtn)
    self.keyMiniPointBtn = nil
  end
  if self.keyBuyBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_buyBtn, self.keyBuyBtn)
    self.keyBuyBtn = nil
  end
  if self.keyBuyBtn2 then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_buyBtn2, self.keyBuyBtn)
    self.keyBuyBtn2 = nil
  end
end

function TopPurchaseInMapView:GetHandleNodes()
  self.m_controller = self.root:getController("c1")
  self.m_main = self.root:getChild("main")
  self.m_name = self.m_main:getChild("name")
  self.m_item = self.m_main:getChild("item")
  self.m_icon = self.m_item:getChild("icon")
  self.m_tag = self.m_item:getChild("tagBg")
  self.m_tagName = self.m_item:getChild("tagName")
  self.m_time = self.m_main:getChild("time")
  self.descPanel = self.m_main:getChild("descPanel")
  self.m_desc = self.descPanel:getChild("desc")
  self.m_actDesc = self.m_main:getChild("actDesc")
  self.m_adBtn = self.m_main:getChild("ADBtn")
  self.m_adBtnIcon = self.m_adBtn:getChild("icon")
  self.m_picN = self.m_adBtn:getChild("nBg")
  self.m_txtN = self.m_adBtn:getChild("n")
  self.m_miniPointBtn = self.m_main:getChild("miniPointBtn")
  self.m_miniPointTxt = self.m_miniPointBtn:getChild("text")
  self.m_picMiniN = self.m_miniPointBtn:getChild("nBg")
  self.m_txtMiniN = self.m_miniPointBtn:getChild("n")
  self.m_buyBtn = self.m_main:getChild("buyBtn")
  self.m_buyBtnIcon = self.m_buyBtn:getChild("icon")
  self.m_costTxt = self.m_buyBtn:getChild("text")
  self.m_disCostTxt = self.m_buyBtn:getChild("discountText")
  self.m_disCostLine = self.m_buyBtn:getChild("splitline")
  self.m_buyBtntitle = self.m_buyBtn:getChild("title")
  self.m_buyBtn2 = self.m_main:getChild("buyBtn_tmp")
  self.m_buyBtnIcon2 = self.m_buyBtn2:getChild("icon")
  self.m_costTxt2 = self.m_buyBtn2:getChild("text")
  self.m_disCostTxt2 = self.m_buyBtn2:getChild("discountText")
  self.m_disCostLine2 = self.m_buyBtn2:getChild("splitline")
  self.m_buyBtntitle2 = self.m_buyBtn2:getChild("title")
  self.m_picY = self.m_buyBtn:getChild("nBg")
  self.m_txtY = self.m_buyBtn:getChild("y")
  self.m_closeBtn = self.m_main:getChild("closeBtn")
end
