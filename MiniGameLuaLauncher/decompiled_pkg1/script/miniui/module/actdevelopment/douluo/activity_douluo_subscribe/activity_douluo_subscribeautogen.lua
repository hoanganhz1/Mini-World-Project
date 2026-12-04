local activity_douluo_subscribeAutoGen = Class("activity_douluo_subscribeAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_subscribeCtrl, activity_douluo_subscribeModel, activity_douluo_subscribeView = GetInst("MiniUIManager"):GetMVC("activity_douluo_subscribeAutoGen")

function activity_douluo_subscribeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_subscribeAutoGen", {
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

function activity_douluo_subscribeAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_subscribeAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_subscribeAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_subscribeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.ConfirmBtnClick then
      self:ConfirmBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.getAward, UIEventType_Click, function(obj, context)
    if self.GetAwardClick then
      self:GetAwardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n101, UIEventType_Click, function(obj, context)
    if self.N101Click then
      self:N101Click(obj, context)
    end
  end)
end

function activity_douluo_subscribeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.loader_video = self.root:getChild("m1_loader_video")
  self.widgets.title = self.root:getChild("m1_title")
  self.widgets.tips = self.root:getChild("m1_tips")
  self.widgets.confirmBtn = self.root:getChild("confirmBtn")
  self.widgets.getAward = self.root:getChild("getAward")
  self.widgets.n101 = self.root:getChild("n101")
  self.widgets.activitytime = self.root:getChild("m1_activitytime")
  self.widgets.image_title = self.root:getChild("image_title")
end
