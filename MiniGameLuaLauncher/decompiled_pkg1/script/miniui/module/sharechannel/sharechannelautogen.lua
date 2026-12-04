local ShareChannelAutoGen = Class("ShareChannelAutoGen", ClassList.MiniUICommonNodeClass)
local ShareChannelCtrl, ShareChannelModel, ShareChannelView = GetInst("MiniUIManager"):GetMVC("ShareChannelAutoGen")

function ShareChannelAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ShareChannelAutoGen", {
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

function ShareChannelAutoGen:onShow()
  self.ctrl:Refresh()
end

function ShareChannelAutoGen:onHide()
  self.ctrl:Reset()
end

function ShareChannelAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ShareChannelCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_wechat, UIEventType_Click, function(obj, context)
    if self.Btn_wechatClick then
      self:Btn_wechatClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_qq, UIEventType_Click, function(obj, context)
    if self.Btn_qqClick then
      self:Btn_qqClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function ShareChannelView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_wechat = self.root:getChild("btn_wechat")
  self.widgets.btn_qq = self.root:getChild("btn_qq")
  self.widgets.btn_close = self.root:getChild("btn_close")
end
