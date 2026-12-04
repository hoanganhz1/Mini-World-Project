local exchangeStoreAutoGen = Class("exchangeStoreAutoGen", ClassList.MiniUICommonNodeClass)
local exchangeStoreCtrl, exchangeStoreModel, exchangeStoreView = GetInst("MiniUIManager"):GetMVC("exchangeStoreAutoGen")

function exchangeStoreAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("exchangeStoreAutoGen", {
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

function exchangeStoreAutoGen:onShow()
  self.ctrl:Refresh()
end

function exchangeStoreAutoGen:onHide()
  self.ctrl:Reset()
end

function exchangeStoreAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function exchangeStoreCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.exchangeList, UIEventType_ClickItem, function(obj, context)
    if self.ExchangeListClickItem then
      self:ExchangeListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.exchangeList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ExchangeListItemRenderer then
      self:ExchangeListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
end

function exchangeStoreView:GetHandleNodes()
  self.widgets = {}
  self.widgets.exchangeList = self.root:getChild("exchangeList")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.txtGrouponNum = self.root:getChild("txtGrouponNum")
  self.widgets.txtGrouponDesc = self.root:getChild("txtGrouponDesc")
end
