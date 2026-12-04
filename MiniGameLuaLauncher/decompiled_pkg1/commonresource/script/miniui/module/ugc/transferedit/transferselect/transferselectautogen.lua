local TransferSelectAutoGen = Class("TransferSelectAutoGen", ClassList.MiniUICommonNodeClass)
local TransferSelectCtrl, TransferSelectModel, TransferSelectView = GetInst("MiniUIManager"):GetMVC("TransferSelectAutoGen")

function TransferSelectAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TransferSelectAutoGen", {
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

function TransferSelectAutoGen:onShow()
  self.ctrl:Refresh()
end

function TransferSelectAutoGen:onHide()
  self.ctrl:Reset()
end

function TransferSelectAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  self.ctrl:UnRegisterUIEvents()
end

function TransferSelectCtrl:RegisterUIEvents()
  self.btnTransferHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnTransfer, UIEventType_Click, function(obj, context)
    if self.TransferClick then
      self:TransferClick()
    end
  end)
  self.btnConfirmHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnConfirm, UIEventType_Click, function(obj, context)
    if self.ConfirmClick then
      self:ConfirmClick()
    end
  end)
  self.btnAllHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnAll, UIEventType_Click, function(obj, context)
    if self.AllClick then
      self:AllClick()
    end
  end)
  self.btnCloseHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick()
    end
  end)
  self.itemRendererHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ItemRenderer then
      self:ItemRenderer(comp, idx, obj)
    end
  end)
  self.itemClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list, UIEventType_ClickItem, function(obj, context)
    if self.ItemClick then
      self:ItemClick(obj, context)
    end
  end)
end

function TransferSelectCtrl:UnRegisterUIEvents()
  if self.btnTransferHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnTransfer, self.btnTransferHandle)
    self.btnTransferHandle = nil
  end
  if self.btnConfirmHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnConfirm, self.btnConfirmHandle)
    self.btnConfirmHandle = nil
  end
  if self.btnAllHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnAll, self.btnAllHandle)
    self.btnAllHandle = nil
  end
  if self.btnCloseHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnClose, self.btnCloseHandle)
    self.btnCloseHandle = nil
  end
  if self.itemRendererHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list, self.itemRendererHandle)
    self.itemRendererHandle = nil
  end
  if self.itemClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list, self.itemClickHandle)
    self.itemClickHandle = nil
  end
end

function TransferSelectView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnTransfer = self.root:getChildByPath("main.btnTransfer")
  self.widgets.btnConfirm = self.root:getChildByPath("main.btnConfirm")
  self.widgets.btnAll = self.root:getChildByPath("main.btnAll")
  self.widgets.btnClose = self.root:getChildByPath("main.title.btn")
  self.widgets.list = self.root:getChildByPath("main.list")
  self.widgets.title = self.root:getChildByPath("main.title.title")
end
