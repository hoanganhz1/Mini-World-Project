local ResourceCenterImportModelAutoGen = Class("ResourceCenterImportModelAutoGen", ClassList.MiniUICommonNodeClass)
local ResourceCenterImportModelCtrl, ResourceCenterImportModelModel, ResourceCenterImportModelView = GetInst("MiniUIManager"):GetMVC("ResourceCenterImportModelAutoGen")

function ResourceCenterImportModelAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResourceCenterImportModelAutoGen", {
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

function ResourceCenterImportModelAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResourceCenterImportModelAutoGen:onHide()
  self.ctrl:Reset()
end

function ResourceCenterImportModelAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResourceCenterImportModelCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resourceCenterImportModelTypeBtn1, UIEventType_Click, function(obj, context)
    if self.ResourceCenterImportModelTypeBtn1Click then
      self:ResourceCenterImportModelTypeBtn1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resourceCenterImportModelTypeBtn2, UIEventType_Click, function(obj, context)
    if self.ResourceCenterImportModelTypeBtn2Click then
      self:ResourceCenterImportModelTypeBtn2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resourceCenterImportModelTypeBtn3, UIEventType_Click, function(obj, context)
    if self.ResourceCenterImportModelTypeBtn3Click then
      self:ResourceCenterImportModelTypeBtn3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resourceCenterImportModelCloseBtn, UIEventType_Click, function(obj, context)
    if self.ResourceCenterImportModelCloseBtnClick then
      self:ResourceCenterImportModelCloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resourceCenterImportModelConfirmBtn, UIEventType_Click, function(obj, context)
    if self.ResourceCenterImportModelConfirmBtnClick then
      self:ResourceCenterImportModelConfirmBtnClick(obj, context)
    end
  end)
end

function ResourceCenterImportModelView:GetHandleNodes()
  self.widgets = {}
  self.widgets.resourceCenterImportModelTitle = self.root:getChild("m2_ResourceCenterImportModelTitle")
  self.widgets.resourceCenterImportModelEditField = self.root:getChild("m2_ResourceCenterImportModelEditField")
  self.widgets.resourceCenterImportModelView = self.root:getChild("m2_ResourceCenterImportModelView")
  self.widgets.resourceCenterImportModelNameEdit = self.root:getChild("m2_ResourceCenterImportModelNameEdit")
  setNeedFilterText(self.widgets.resourceCenterImportModelNameEdit)
  self.widgets.resourceCenterImportModelDescEdit = self.root:getChild("m2_ResourceCenterImportModelDescEdit")
  setNeedFilterText(self.widgets.resourceCenterImportModelDescEdit)
  self.widgets.resourceCenterImportModelTypeBtn1 = self.root:getChild("m2_ResourceCenterImportModelTypeBtn1")
  self.widgets.resourceCenterImportModelTypeBtn2 = self.root:getChild("m2_ResourceCenterImportModelTypeBtn2")
  self.widgets.resourceCenterImportModelTypeBtn3 = self.root:getChild("m2_ResourceCenterImportModelTypeBtn3")
  self.widgets.resourceCenterImportModelCloseBtn = self.root:getChild("m2_ResourceCenterImportModelCloseBtn")
  self.widgets.resourceCenterImportModelConfirmBtn = self.root:getChild("m2_ResourceCenterImportModelConfirmBtn")
end
