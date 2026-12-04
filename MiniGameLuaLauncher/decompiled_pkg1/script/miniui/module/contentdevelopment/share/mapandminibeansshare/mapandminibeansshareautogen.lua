local MapAndMiniBeansShareAutoGen = Class("MapAndMiniBeansShareAutoGen", ClassList.MiniUICommonNodeClass)
local MapAndMiniBeansShareCtrl, MapAndMiniBeansShareModel, MapAndMiniBeansShareView = GetInst("MiniUIManager"):GetMVC("MapAndMiniBeansShareAutoGen")

function MapAndMiniBeansShareAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapAndMiniBeansShareAutoGen", {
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
  self.enableEscapeClose = true
end

function MapAndMiniBeansShareAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapAndMiniBeansShareAutoGen:onHide()
  self.ctrl:Reset()
end

function MapAndMiniBeansShareAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapAndMiniBeansShareCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.backComponent, UIEventType_Click, function(obj, context)
    if self.BackComponentClick then
      self:BackComponentClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttondown, UIEventType_Click, function(obj, context)
    if self.ButtondownClick then
      self:ButtondownClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxWx, UIEventType_Click, function(obj, context)
    if self.ButtonfxWxClick then
      self:ButtonfxWxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxQQ, UIEventType_Click, function(obj, context)
    if self.ButtonfxQQClick then
      self:ButtonfxQQClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxFb, UIEventType_Click, function(obj, context)
    if self.ButtonfxFbClick then
      self:ButtonfxFbClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxTw, UIEventType_Click, function(obj, context)
    if self.ButtonfxTwClick then
      self:ButtonfxTwClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxZalo, UIEventType_Click, function(obj, context)
    if self.ButtonfxZaloClick then
      self:ButtonfxZaloClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxMessenger, UIEventType_Click, function(obj, context)
    if self.ButtonfxMessengerClick then
      self:ButtonfxMessengerClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxDt, UIEventType_Click, function(obj, context)
    if self.ButtonfxDtClick then
      self:ButtonfxDtClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonclose, UIEventType_Click, function(obj, context)
    if self.ButtoncloseClick then
      self:ButtoncloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxWhatsApp, UIEventType_Click, function(obj, context)
    if self.ButtonWhatsAppClick then
      self:ButtonWhatsAppClick(obj, context)
    end
  end)
end

function MapAndMiniBeansShareView:GetHandleNodes()
  self.widgets = {}
  self.widgets.backComponent = self.root:getChild("backComponent")
  self.widgets.typeCtrl = self.root:getChild("n48"):getController("m2_typeCtrl")
  self.widgets.back = self.root:getChildByPath("n48.m2_Back")
  self.widgets.titleLoader = self.root:getChildByPath("n48.loder_title")
  self.widgets.buttondown = self.root:getChildByPath("n48.m2_buttondown")
  self.widgets.buttonfxWx = self.root:getChildByPath("n48.m2_buttonfxWx")
  self.widgets.buttonfxQQ = self.root:getChildByPath("n48.m2_buttonfxQQ")
  self.widgets.buttonfxFb = self.root:getChildByPath("n48.m2_buttonfxFb")
  self.widgets.buttonfxTw = self.root:getChildByPath("n48.m2_buttonfxTw")
  self.widgets.buttonfxZalo = self.root:getChildByPath("n48.m2_buttonfxZalo")
  self.widgets.buttonfxWhatsApp = self.root:getChildByPath("n48.m2_buttonfxWhatsApp")
  self.widgets.buttonfxMessenger = self.root:getChildByPath("n48.m2_buttonfxMessenger")
  self.widgets.buttonfxDt = self.root:getChildByPath("n48.m2_buttonfxDt")
  self.widgets.buttonclose = self.root:getChildByPath("n48.m2_buttonclose")
  self.widgets.authorId = self.root:getChildByPath("n48.m2_AuthorId")
  self.widgets.author = self.root:getChildByPath("n48.m2_Author")
  self.widgets.qrc = self.root:getChildByPath("n48.m2_Qrc")
  self.widgets.wxLabel = self.root:getChildByPath("n48.m2_wxLabel")
  self.widgets.qQLabel = self.root:getChildByPath("n48.m2_QQLabel")
  self.widgets.fbLabel = self.root:getChildByPath("n48.m2_FbLabel")
  self.widgets.twLabel = self.root:getChildByPath("n48.m2_TwLabel")
  self.widgets.zaloLabel = self.root:getChildByPath("n48.m2_ZaloLabel")
  self.widgets.whatsAppLabel = self.root:getChildByPath("n48.m2_whatsAppLabel")
  self.widgets.messengerLabel = self.root:getChildByPath("n48.m2_MessengerLabel")
  self.widgets.shareLeft = self.root:getChildByPath("n48.m2_ShareLeft")
  self.widgets.ico = self.root:getChildByPath("n48.n55.m2_Ico")
  self.widgets.icoFrame = self.root:getChildByPath("n48.n55.m2_IcoFrame")
  self.widgets.qrcLabel = self.root:getChildByPath("n48.m2_QrcLabel")
  self.widgets.shareRight = self.root:getChildByPath("n48.m2_ShareRight")
  self.widgets.shareLabel = self.root:getChildByPath("n48.m2_ShareLabel")
  self.widgets.miniBeansLeft = self.root:getChildByPath("n48.m2_MiniBeansLeft")
  self.widgets.miniBeansRight = self.root:getChildByPath("n48.m2_MiniBeansRight")
  self.widgets.miniBeansLabel = self.root:getChildByPath("n48.m2_MiniBeansLabel")
end

return MapAndMiniBeansShareAutoGen
