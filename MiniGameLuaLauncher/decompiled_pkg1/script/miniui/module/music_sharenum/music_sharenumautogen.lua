local music_sharenumAutoGen = Class("music_sharenumAutoGen", ClassList.MiniUICommonNodeClass)
local music_sharenumCtrl, music_sharenumModel, music_sharenumView = GetInst("MiniUIManager"):GetMVC("music_sharenumAutoGen")

function music_sharenumAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("music_sharenumAutoGen", {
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

function music_sharenumAutoGen:onShow()
  self.ctrl:Refresh()
end

function music_sharenumAutoGen:onHide()
  self.ctrl:Reset()
end

function music_sharenumAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function music_sharenumCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.carnival_lookDetail, UIEventType_Click, function(obj, context)
    if self.carnival_lookDetailClick then
      self:carnival_lookDetailClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.carnival_closeBtn, UIEventType_Click, function(obj, context)
    if self.carnival_closeBtnClick then
      self:carnival_closeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.share_closeBtn, UIEventType_Click, function(obj, context)
    if self.share_closeBtnClick then
      self:share_closeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.share_weixinBtn, UIEventType_Click, function(obj, context)
    if self.share_weixinBtnClick then
      self:share_weixinBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.share_qqBtn, UIEventType_Click, function(obj, context)
    if self.share_qqBtnClick then
      self:share_qqBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.share_copyCodeBtn, UIEventType_Click, function(obj, context)
    if self.share_copyCodeBtnClick then
      self:share_copyCodeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.password_closeBtn, UIEventType_Click, function(obj, context)
    if self.password_closeBtnClick then
      self:password_closeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.password_comfirmBtn, UIEventType_Click, function(obj, context)
    if self.password_comfirmBtnClick then
      self:password_comfirmBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.lavalidation_closeBtn, UIEventType_Click, function(obj, context)
    if self.lavalidation_closeBtnClick then
      self:lavalidation_closeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.lavalidation_confirmBtn, UIEventType_Click, function(obj, context)
    if self.lavalidation_confirmBtnClick then
      self:lavalidation_confirmBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.lavalidation_shareBtn, UIEventType_Click, function(obj, context)
    if self.lavalidation_shareBtnClick then
      self:lavalidation_shareBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.success_closeBtn, UIEventType_Click, function(obj, context)
    if self.success_closeBtnClick then
      self:success_closeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.success_shareBtn, UIEventType_Click, function(obj, context)
    if self.success_shareBtnClick then
      self:success_shareBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.success_comfirmBtn, UIEventType_Click, function(obj, context)
    if self.success_comfirmBtnClick then
      self:success_comfirmBtnClick(obj, context)
    end
  end)
end

function music_sharenumView:GetHandleNodes()
  self.widgets = {}
  self.widgets.carnival_lookDetail = self.root:getChildByPath("music_carnival.lookDetail")
  self.widgets.carnival_closeBtn = self.root:getChildByPath("music_carnival.closeBtn")
  self.widgets.carnival_msgText = self.root:getChildByPath("music_carnival.msgText")
  self.widgets.share_closeBtn = self.root:getChildByPath("share.closeBtn")
  self.widgets.share_weixinBtn = self.root:getChildByPath("share.weixinBtn")
  self.widgets.share_qqBtn = self.root:getChildByPath("share.qqBtn")
  self.widgets.share_copyCodeBtn = self.root:getChildByPath("share.copyCodeBtn")
  self.widgets.share_msgText = self.root:getChildByPath("share.msgText")
  self.widgets.password_closeBtn = self.root:getChildByPath("password.closeBtn")
  self.widgets.password_comfirmBtn = self.root:getChildByPath("password.comfirmBtn")
  self.widgets.password_msgText = self.root:getChildByPath("password.msgText")
  self.widgets.password_msgTextInput = self.root:getChildByPath("password.msgTextInput")
  self.widgets.lavalidation_closeBtn = self.root:getChildByPath("lavalidation.closeBtn")
  self.widgets.lavalidation_confirmBtn = self.root:getChildByPath("lavalidation.confirmBtn")
  self.widgets.lavalidation_shareBtn = self.root:getChildByPath("lavalidation.shareBtn")
  self.widgets.success_closeBtn = self.root:getChildByPath("success.closeBtn")
  self.widgets.success_countTxt = self.root:getChildByPath("success.countTxt")
  self.widgets.success_icon = self.root:getChildByPath("success.icon")
  self.widgets.success_shareBtn = self.root:getChildByPath("success.shareBtn")
  self.widgets.success_comfirmBtn = self.root:getChildByPath("success.comfirmBtn")
end
