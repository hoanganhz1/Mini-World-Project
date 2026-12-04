local main_sharepasswordAutoGen = Class("main_sharepasswordAutoGen", ClassList.MiniUICommonNodeClass)
local main_sharepasswordCtrl, main_sharepasswordModel, main_sharepasswordView = GetInst("MiniUIManager"):GetMVC("main_sharepasswordAutoGen")

function main_sharepasswordAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_sharepasswordAutoGen", {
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

function main_sharepasswordAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_sharepasswordAutoGen:onHide()
  self.ctrl:Reset()
end

function main_sharepasswordAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_sharepasswordCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailFrameClosebtn, UIEventType_Click, function(obj, context)
    if self.DetailFrameClosebtnClick then
      self:DetailFrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailLookDetail, UIEventType_Click, function(obj, context)
    if self.DetailLookDetailClick then
      self:DetailLookDetailClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shareFrameClosebtn, UIEventType_Click, function(obj, context)
    if self.ShareFrameClosebtnClick then
      self:ShareFrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shareOpenWX, UIEventType_Click, function(obj, context)
    if self.ShareOpenWXClick then
      self:ShareOpenWXClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shareOpenqq, UIEventType_Click, function(obj, context)
    if self.ShareOpenqqClick then
      self:ShareOpenqqClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.passwordFrameClosebtn, UIEventType_Click, function(obj, context)
    if self.PasswordFrameClosebtnClick then
      self:PasswordFrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.passwordConfirmBtn, UIEventType_Click, function(obj, context)
    if self.PasswordConfirmBtnClick then
      self:PasswordConfirmBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.lavalidationFrameClosebtn, UIEventType_Click, function(obj, context)
    if self.LavalidationFrameClosebtnClick then
      self:LavalidationFrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.lavalidationConfirmBtn, UIEventType_Click, function(obj, context)
    if self.LavalidationConfirmBtnClick then
      self:LavalidationConfirmBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.lavalidationShareBtn, UIEventType_Click, function(obj, context)
    if self.LavalidationShareBtnClick then
      self:LavalidationShareBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.successFrameClosebtn, UIEventType_Click, function(obj, context)
    if self.SuccessFrameClosebtnClick then
      self:SuccessFrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.successConfirmBtn, UIEventType_Click, function(obj, context)
    if self.SuccessConfirmBtnClick then
      self:SuccessConfirmBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.successShareBtn, UIEventType_Click, function(obj, context)
    if self.SuccessShareBtnClick then
      self:SuccessShareBtnClick(obj, context)
    end
  end)
end

function main_sharepasswordView:GetHandleNodes()
  self.widgets = {}
  self.widgets.pageCtrl = self.root:getController("m1_pageCtrl")
  self.widgets.detailFrameClosebtn = self.root:getChildByPath("detail.frame.closebtn")
  self.widgets.detailMsgText = self.root:getChildByPath("detail.m1_msgText")
  self.widgets.detailLookDetail = self.root:getChildByPath("detail.lookDetail")
  self.widgets.shareCtrl = self.root:getChild("share"):getController("m1_shareCtrl")
  self.widgets.shareFrameClosebtn = self.root:getChildByPath("share.frame.closebtn")
  self.widgets.shareMsgText = self.root:getChildByPath("share.m1_msgText")
  self.widgets.shareOpenWX = self.root:getChildByPath("share.openWX")
  self.widgets.shareOpenqq = self.root:getChildByPath("share.openqq")
  self.widgets.passwordFrameClosebtn = self.root:getChildByPath("password.frame.closebtn")
  self.widgets.passwordMsgInput = self.root:getChildByPath("password.m1_msgInput")
  self.widgets.passwordConfirmBtn = self.root:getChildByPath("password.confirmBtn")
  self.widgets.lavalidationFrameClosebtn = self.root:getChildByPath("lavalidation.frame.closebtn")
  self.widgets.lavalidationConfirmBtn = self.root:getChildByPath("lavalidation.confirmBtn")
  self.widgets.lavalidationShareBtn = self.root:getChildByPath("lavalidation.shareBtn")
  self.widgets.successFrameClosebtn = self.root:getChildByPath("success.frame.closebtn")
  self.widgets.successConfirmBtn = self.root:getChildByPath("success.confirmBtn")
  self.widgets.successShareBtn = self.root:getChildByPath("success.shareBtn")
  self.widgets.successPriceLoader = self.root:getChildByPath("success.m1_priceLoader")
end
