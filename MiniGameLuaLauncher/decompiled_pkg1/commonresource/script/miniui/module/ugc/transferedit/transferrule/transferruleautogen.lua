local TransferRuleAutoGen = Class("TransferRuleAutoGen", ClassList.MiniUICommonNodeClass)
local TransferRuleCtrl, TransferRuleModel, TransferRuleView = GetInst("MiniUIManager"):GetMVC("TransferRuleAutoGen")

function TransferRuleAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TransferRuleAutoGen", {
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

function TransferRuleAutoGen:onShow()
  self.ctrl:Refresh()
end

function TransferRuleAutoGen:onHide()
  self.ctrl:Reset()
end

function TransferRuleAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  self.ctrl:UnRegisterUIEvents()
end

function TransferRuleCtrl:RegisterUIEvents()
  self.deleteClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnDelete, UIEventType_Click, function(obj, context)
    if self.DeleteClick then
      self:DeleteClick(obj, context)
    end
  end)
  self.closeClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  self.confirmClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnConfirm, UIEventType_Click, function(obj, context)
    if self.ConfirmClick then
      self:ConfirmClick(obj, context)
    end
  end)
  self.itemRenderedHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.itemProviderHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemProvider", function(comp, idx, obj)
    if self.ListItemProvider then
      return self:ListItemProvider(comp, idx)
    end
  end)
end

function TransferRuleCtrl:UnRegisterUIEvents()
  if self.deleteClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnDelete, self.deleteClickHandle)
    self.deleteClickHandle = nil
  end
  if self.closeClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnSure, self.closeClickHandle)
    self.closeClickHandle = nil
  end
  if self.confirmClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnDelete, self.confirmClickHandle)
    self.confirmClickHandle = nil
  end
  if self.itemRenderedHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list, self.itemRenderedHandle)
    self.itemRenderedHandle = nil
  end
  if self.itemProviderHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list, self.itemProviderHandle)
    self.itemProviderHandle = nil
  end
end

function TransferRuleView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list = self.root:getChildByPath("main.list")
  self.widgets.lblFromName = self.root:getChildByPath("main.lblFrom")
  self.widgets.lblToName = self.root:getChildByPath("main.lblTo")
  self.widgets.btnDelete = self.root:getChildByPath("main.btnDelete")
  self.widgets.btnClose = self.root:getChildByPath("main.title.btn")
  self.widgets.btnConfirm = self.root:getChildByPath("main.btnConfirm")
end
