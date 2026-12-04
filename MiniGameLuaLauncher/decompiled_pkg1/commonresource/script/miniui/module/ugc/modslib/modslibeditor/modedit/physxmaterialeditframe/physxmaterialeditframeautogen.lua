local PhysxMaterialEditFrameAutoGen = Class("PhysxMaterialEditFrameAutoGen", ClassList.MiniUICommonNodeClass)
local PhysxMaterialEditFrameCtrl, PhysxMaterialEditFrameModel, PhysxMaterialEditFrameView = GetInst("MiniUIManager"):GetMVC("PhysxMaterialEditFrameAutoGen")

function PhysxMaterialEditFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("PhysxMaterialEditFrameAutoGen", {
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

function PhysxMaterialEditFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function PhysxMaterialEditFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function PhysxMaterialEditFrameAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:UnRegisterUIEvents()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function PhysxMaterialEditFrameCtrl:UnRegisterUIEvents()
  if self.closeHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.closeBtn, self.closeHandle)
    self.closeHandle = nil
  end
  if self.deleteHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnDel, self.deleteHandle)
    self.deleteHandle = nil
  end
  if self.confirmHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnConfirm, self.confirmHandle)
    self.confirmHandle = nil
  end
  if self.templateHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnTemplate, self.templateHandle)
    self.templateHandle = nil
  end
  if self.materialHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.materialName, self.materialHandle)
    self.materialHandle = nil
  end
end

function PhysxMaterialEditFrameCtrl:RegisterUIEvents()
  self.closeHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  self.deleteHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnDel, UIEventType_Click, function(obj, context)
    if self.DeleteClick then
      self:DeleteClick(obj, context)
    end
  end)
  self.confirmHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnConfirm, UIEventType_Click, function(obj, context)
    if self.ConfirmClick then
      self:ConfirmClick(obj, context)
    end
  end)
  self.templateHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnTemplate, UIEventType_Click, function(obj, context)
    if self.TemplateClick then
      self:TemplateClick(obj, context)
    end
  end)
  self.materialHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.materialName, UIEventType_LostFocus, function(obj, context)
    if self.InputTextFinish then
      self:InputTextFinish(obj, context)
    end
  end)
end

function PhysxMaterialEditFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("node.title.btn")
  self.widgets.btnDel = self.root:getChildByPath("node.btnDel")
  self.widgets.btnConfirm = self.root:getChildByPath("node.btnConfirm")
  self.widgets.btnTemplate = self.root:getChildByPath("node.editBox.select.name")
  self.widgets.templateTitle = self.root:getChildByPath("node.editBox.select.title.text")
  self.widgets.templateName = self.root:getChildByPath("node.editBox.select.name.name")
  self.widgets.materialName = self.root:getChildByPath("node.editBox.nameEdit.input")
end
