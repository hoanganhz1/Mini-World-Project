local ActorModelEditCtrl = Class("ActorModelEditCtrl", ClassList.UIBaseCtrl)

function ActorModelEditCtrl:Create(param)
  return ClassList.ActorModelEditCtrl.new(param)
end

function ActorModelEditCtrl:Init(param)
  self.super:Init(param)
end

function ActorModelEditCtrl:Start()
  self.view:InitView()
  self.widgets = self.view.widgets
  self.child = {}
  self.child.selectNode = {
    ctrl = ClassList.ActorModelEditSelectNode.new({
      root = self.widgets.selectFrame,
      parent = self
    })
  }
  self.child.selectNode.ctrl:Start()
  self.child.loadModelNode = {
    ctrl = ClassList.ActorModelEditLoadModelNode.new({
      root = self.widgets.loadModelFrame,
      parent = self
    })
  }
  self.child.loadModelNode.ctrl:Start()
  self.child.editNode = {
    ctrl = ClassList.ActorModelEditEditNode.new({
      root = self.widgets.editFrame,
      parent = self
    })
  }
  self.child.editNode.ctrl:Start()
  self.child.selectModelNode = {
    ctrl = ClassList.ActorModelEditSelectModelNode.new({
      root = self.widgets.selectModelFrame,
      parent = self
    })
  }
  self.child.selectModelNode.ctrl:Start()
  self:RegisterEvents()
end

function ActorModelEditCtrl:Refresh()
  self.super:Refresh()
  self.view:Refresh()
  if self.child.selectNode and self.child.selectNode.ctrl then
    self.child.selectNode.ctrl:OnShow()
  end
end

function ActorModelEditCtrl:Reset()
  self.super:Reset()
  if self.child.selectNode and self.child.selectNode.ctrl then
    self.child.selectNode.ctrl:Reset()
  end
  if self.child.loadModelNode and self.child.loadModelNode.ctrl then
    self.child.loadModelNode.ctrl:Reset()
  end
  if self.child.editNode and self.child.editNode.ctrl then
    self.child.editNode.ctrl:Reset()
  end
  if self.child.selectModelNode and self.child.selectModelNode.ctrl then
    self.child.selectModelNode.ctrl:Reset()
  end
  self.view:Reset()
end

function ActorModelEditCtrl:onRemove()
  if self.child.selectNode and self.child.selectNode.ctrl then
    self.child.selectNode.ctrl:onRemove()
  end
  if self.child.loadModelNode and self.child.loadModelNode.ctrl then
    self.child.loadModelNode.ctrl:onRemove()
  end
  if self.child.editNode and self.child.editNode.ctrl then
    self.child.editNode.ctrl:onRemove()
  end
  self:UnRegisterEvents()
end

function ActorModelEditCtrl:GetEvents()
  local events = {}
  return events
end

function ActorModelEditCtrl:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
end

function ActorModelEditCtrl:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
end

function ActorModelEditCtrl:OnCloseBtnClicked(justSelf)
  if not justSelf and self.child.selectNode and self.child.selectNode.ctrl and self.widgets.selectFrame:isVisible() then
    self.child.selectNode.ctrl:OnCloseBtnClicked()
  end
  self:Reset()
end

function ActorModelEditCtrl:RefreshView()
end

function ActorModelEditCtrl:ShowLoadModelPanel()
  self.model:LoadEditableActorModel()
  if self.child.loadModelNode and self.child.loadModelNode.ctrl then
    self.child.loadModelNode.ctrl:OnShow()
  end
end

function ActorModelEditCtrl:ShowEditPanel()
  self.model:InitDataForEditFrame()
  if self.child.editNode and self.child.editNode.ctrl then
    self.child.editNode.ctrl:OnShow()
  end
end

function ActorModelEditCtrl:ShowSelectModelPanel()
  if self.child.selectModelNode and self.child.selectModelNode.ctrl then
    self.child.selectModelNode.ctrl:OnShow()
  end
end

function ActorModelEditCtrl:OnLoadModelReturn()
  if self.child.selectNode and self.child.selectNode.ctrl then
    self.child.selectNode.ctrl:OnLoadModelReturn()
  end
end

function ActorModelEditCtrl:OnSelectModelReturn(fileName)
  if self.child.editNode and self.child.editNode.ctrl then
    self.child.editNode.ctrl:OnSelectModelReturn(fileName)
  end
end
