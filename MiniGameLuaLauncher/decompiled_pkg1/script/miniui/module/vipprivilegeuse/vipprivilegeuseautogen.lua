local VipPrivilegeUseAutoGen = Class("VipPrivilegeUseAutoGen", ClassList.MiniUICommonNodeClass)
local VipPrivilegeUseCtrl, VipPrivilegeUseModel, VipPrivilegeUseView = GetInst("MiniUIManager"):GetMVC("VipPrivilegeUseAutoGen")

function VipPrivilegeUseAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VipPrivilegeUseAutoGen", {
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

function VipPrivilegeUseAutoGen:onShow()
  self.ctrl:Refresh()
end

function VipPrivilegeUseAutoGen:onHide()
  self.ctrl:Reset()
end

function VipPrivilegeUseAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VipPrivilegeUseCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_close, UIEventType_Click, function(obj, context)
    if self.Button_closeClick then
      self:Button_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_cancel, UIEventType_Click, function(obj, context)
    if self.Button_cancelClick then
      self:Button_cancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_sure, UIEventType_Click, function(obj, context)
    if self.Button_sureClick then
      self:Button_sureClick(obj, context)
    end
  end)
end

function VipPrivilegeUseView:GetHandleNodes()
  self.widgets = {}
  self.widgets.button_close = self.root:getChild("button_close")
  self.widgets.button_cancel = self.root:getChild("button_cancel")
  self.widgets.button_sure = self.root:getChild("button_sure")
end
