local IceFieldDoubleConfirmAutoGen = Class("IceFieldDoubleConfirmAutoGen", ClassList.MiniUICommonNodeClass)
local IceFieldDoubleConfirmCtrl, IceFieldDoubleConfirmModel, IceFieldGetPageView = GetInst("MiniUIManager"):GetMVC("IceFieldDoubleConfirmAutoGen")

function IceFieldDoubleConfirmAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("IceFieldDoubleConfirmAutoGen", {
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

function IceFieldDoubleConfirmAutoGen:onShow()
  self.ctrl:Refresh()
end

function IceFieldDoubleConfirmAutoGen:onHide()
  self.ctrl:Reset()
end

function IceFieldDoubleConfirmAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function IceFieldDoubleConfirmCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnCanel, UIEventType_Click, cc.handler(self, self.OnClickCancel))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnEnter, UIEventType_Click, cc.handler(self, self.OnClickEnter))
end

function IceFieldGetPageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bgMask = self.root:getChild("bgMask")
  self.widgets.lblTips = self.root:getChild("lblTips")
  self.widgets.btnCanel = self.root:getChild("btnCanel")
  self.widgets.btnEnter = self.root:getChild("btnEnter")
end
