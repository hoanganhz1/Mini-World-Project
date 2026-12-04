local MapDescShareAutoGen = Class("MapDescShareAutoGen", ClassList.MiniUICommonNodeClass)
local MapDescShareCtrl, MapDescShareModel, MapDescShareView = GetInst("MiniUIManager"):GetMVC("MapDescShareAutoGen")

function MapDescShareAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapDescShareAutoGen", {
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

function MapDescShareAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapDescShareAutoGen:onHide()
  self.ctrl:Reset()
end

function MapDescShareAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapDescShareCtrl:RegisterUIEvents()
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxGame, UIEventType_Click, function(obj, context)
    if self.ButtonfxGameClick then
      self:ButtonfxGameClick(obj, context)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxWhatsApp, UIEventType_Click, function(obj, context)
    if self.ButtonfxWhatsAppClick then
      self:ButtonfxWhatsAppClick(obj, context)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.saveShareLinkBtn, UIEventType_Click, function(obj, context)
    if self.SaveShortLink then
      self:SaveShortLink(obj, context)
    end
  end)
end

function MapDescShareView:GetHandleNodes()
  self.widgets = {}
  self.widgets.backComponent = self.root:getChild("backComponent")
  self.widgets.style = self.root:getChild("n51"):getController("m2_style")
  self.widgets.buttondown = self.root:getChildByPath("n51.m2_buttondown")
  self.widgets.buttonfxGame = self.root:getChildByPath("n51.m2_buttonfxGame")
  self.widgets.buttonfxWx = self.root:getChildByPath("n51.m2_buttonfxWx")
  self.widgets.buttonfxQQ = self.root:getChildByPath("n51.m2_buttonfxQQ")
  self.widgets.buttonfxFb = self.root:getChildByPath("n51.m2_buttonfxFb")
  self.widgets.buttonfxTw = self.root:getChildByPath("n51.m2_buttonfxTw")
  self.widgets.buttonfxWhatsApp = self.root:getChildByPath("n51.m2_buttonfxWhatsApp")
  self.widgets.buttonfxZalo = self.root:getChildByPath("n51.m2_buttonfxZalo")
  self.widgets.buttonfxMessenger = self.root:getChildByPath("n51.m2_buttonfxMessenger")
  self.widgets.buttonfxDt = self.root:getChildByPath("n51.m2_buttonfxDt")
  self.widgets.buttonclose = self.root:getChildByPath("n51.m2_buttonclose")
  self.widgets.mapIco = self.root:getChildByPath("n51.m2_MapIco")
  self.widgets.map = self.root:getChildByPath("n51.m2_Map")
  self.widgets.wxLabel = self.root:getChildByPath("n51.m2_wxLabel")
  self.widgets.qQLabel = self.root:getChildByPath("n51.m2_QQLabel")
  self.widgets.fbLabel = self.root:getChildByPath("n51.m2_FbLabel")
  self.widgets.twLabel = self.root:getChildByPath("n51.m2_TwLabel")
  self.widgets.whatsAppLabel = self.root:getChildByPath("n51.m2_WhatsAppLabel")
  self.widgets.zaloLabel = self.root:getChildByPath("n51.m2_ZaloLabel")
  self.widgets.messengerLabel = self.root:getChildByPath("n51.m2_MessengerLabel")
  self.widgets.authorId = self.root:getChildByPath("n51.m2_AuthorId")
  self.widgets.author = self.root:getChildByPath("n51.m2_Author")
  self.widgets.ico = self.root:getChildByPath("n51.n67.m2_Ico")
  self.widgets.icoFrame = self.root:getChildByPath("n51.n67.m2_IcoFrame")
  self.widgets.qrc = self.root:getChildByPath("n51.m2_Qrc")
  self.widgets.qrcLabel = self.root:getChildByPath("n51.m2_QrcLabel")
  self.widgets.like = self.root:getChildByPath("n51.m2_like")
  self.widgets.likeLeft = self.root:getChildByPath("n51.m2_title1")
  self.widgets.likeRight = self.root:getChildByPath("n51.m2_title2")
  self.widgets.down = self.root:getChildByPath("n51.m2_down")
  self.widgets.shareLeft = self.root:getChildByPath("n51.n89")
  self.widgets.shareRight = self.root:getChildByPath("n51.n91")
  self.widgets.mapBg = self.root:getChildByPath("n51.n78")
  self.widgets.shareFriendLabel = self.root:getChildByPath("n51.n36")
  self.widgets.saveShareLinkBtn = self.root:getChildByPath("n51.save_share_link_btn")
  self.widgets.saveShareLinkTxt = self.root:getChildByPath("n51.save_share_link_txt")
  self.widgets.shareDTtxt = self.root:getChildByPath("n51.n38")
end
