local OrderSwitchAutoGen = Class("OrderSwitchAutoGen", ClassList.MiniUICommonNodeClass)
local OrderSwitchCtrl, OrderSwitchModel, OrderSwitchView = GetInst("MiniUIManager"):GetMVC("OrderSwitchAutoGen")

function OrderSwitchAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("OrderSwitchAutoGen", {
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

function OrderSwitchAutoGen:onShow()
  self.ctrl:Refresh()
end

function OrderSwitchAutoGen:onHide()
end

function OrderSwitchAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function OrderSwitchCtrl:RegisterUIEvents()
end

function OrderSwitchView:GetHandleNodes()
  self.root:SetFrameLevel(1011)
  self.widgets = {}
  self.widgets.backloader = self.root:getChild("backloader")
end
