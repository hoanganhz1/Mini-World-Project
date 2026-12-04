local boat_festival_shareAutoGen = Class("boat_festival_shareAutoGen", ClassList.MiniUICommonNodeClass)
local boat_festival_shareCtrl, boat_festival_shareModel, boat_festival_shareView = GetInst("MiniUIManager"):GetMVC("boat_festival_shareAutoGen")

function boat_festival_shareAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("boat_festival_shareAutoGen", {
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

function boat_festival_shareAutoGen:onShow()
  self.ctrl:Refresh()
end

function boat_festival_shareAutoGen:onHide()
  self.ctrl:Reset()
end

function boat_festival_shareAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function boat_festival_shareCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.useBtn_close, UIEventType_Click, function(obj, context)
    if self.UseBtn_closeClick then
      self:UseBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.useBtn_define, UIEventType_Click, function(obj, context)
    if self.UseBtn_defineClick then
      self:UseBtn_defineClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.useBtn_check, UIEventType_Click, function(obj, context)
    if self.UseBtn_checkClick then
      self:UseBtn_checkClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBtn_close, UIEventType_Click, function(obj, context)
    if self.DetailBtn_closeClick then
      self:DetailBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBtn_detail, UIEventType_Click, function(obj, context)
    if self.DetailBtn_detailClick then
      self:DetailBtn_detailClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shareBtn_close, UIEventType_Click, function(obj, context)
    if self.ShareBtn_closeClick then
      self:ShareBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shareBtn_input, UIEventType_Click, function(obj, context)
    if self.ShareBtn_inputClick then
      self:ShareBtn_inputClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shareBtn_share_qq, UIEventType_Click, function(obj, context)
    if self.ShareBtn_share_qqClick then
      self:ShareBtn_share_qqClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shareBtn_share_weixin, UIEventType_Click, function(obj, context)
    if self.ShareBtn_share_weixinClick then
      self:ShareBtn_share_weixinClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.failBtn_close, UIEventType_Click, function(obj, context)
    if self.FailBtn_closeClick then
      self:FailBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.failBtn_comeback, UIEventType_Click, function(obj, context)
    if self.FailBtn_comebackClick then
      self:FailBtn_comebackClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.failBtn_share, UIEventType_Click, function(obj, context)
    if self.FailBtn_shareClick then
      self:FailBtn_shareClick(obj, context)
    end
  end)
end

function boat_festival_shareView:GetHandleNodes()
  self.widgets = {}
  self.widgets.useBtn_close = self.root:getChildByPath("use.btn_close")
  self.widgets.useBtn_define = self.root:getChildByPath("use.btn_define")
  self.widgets.useMsgInput = self.root:getChildByPath("use.m1_msgInput")
  self.widgets.useBtn_check = self.root:getChildByPath("use.btn_check")
  self.widgets.detailBtn_close = self.root:getChildByPath("detail.btn_close")
  self.widgets.detailBtn_detail = self.root:getChildByPath("detail.btn_detail")
  self.widgets.detailMsgText = self.root:getChildByPath("detail.m1_msgText")
  self.widgets.shareBtn_close = self.root:getChildByPath("share.btn_close")
  self.widgets.shareBtn_input = self.root:getChildByPath("share.btn_input")
  self.widgets.shareMsgText = self.root:getChildByPath("share.m1_msgText")
  self.widgets.shareBtn_share_qq = self.root:getChildByPath("share.btn_share_qq")
  self.widgets.shareBtn_share_weixin = self.root:getChildByPath("share.btn_share_weixin")
  self.widgets.failBtn_close = self.root:getChildByPath("fail.btn_close")
  self.widgets.failBtn_comeback = self.root:getChildByPath("fail.btn_comeback")
  self.widgets.failBtn_share = self.root:getChildByPath("fail.btn_share")
end
