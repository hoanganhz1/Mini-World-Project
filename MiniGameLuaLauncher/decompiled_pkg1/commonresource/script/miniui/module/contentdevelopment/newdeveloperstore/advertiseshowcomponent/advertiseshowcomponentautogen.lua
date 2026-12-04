local AdvertiseShowComponentAutoGen = Class("AdvertiseShowComponentAutoGen", ClassList.MiniUICommonNodeClass)
local AdvertiseShowComponentCtrl, AdvertiseShowComponentModel, AdvertiseShowComponentView = GetInst("MiniUIManager"):GetMVC("AdvertiseShowComponentAutoGen")

function AdvertiseShowComponentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("AdvertiseShowComponentAutoGen", {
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

function AdvertiseShowComponentAutoGen:onShow()
  self.ctrl:Refresh()
end

function AdvertiseShowComponentAutoGen:onHide()
  self.ctrl:Reset()
end

function AdvertiseShowComponentAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function AdvertiseShowComponentCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_advertisement, UIEventType_Click, function(obj, context)
    if self.Btn_advertisementClick then
      self:Btn_advertisementClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.awardList, UIEventType_ClickItem, function(obj, context)
    if self.AwardListClickItem then
      self:AwardListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.awardList, "GList.itemRenderer", function(comp, idx, obj)
    if self.AwardListItemRenderer then
      self:AwardListItemRenderer(comp, idx, obj)
    end
  end)
end

function AdvertiseShowComponentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_advertisement = self.root:getChild("advertisement")
  self.widgets.exchangeList = self.root:getChild("exchangeList")
  self.widgets.awardList = self.root:getChild("awardList")
  self.widgets.progressbar = self.root:getChild("progressbar")
  self.widgets.freshTime = self.root:getChild("freshTime")
  self.widgets.btn_help = self.root:getChild("btn_help")
end
