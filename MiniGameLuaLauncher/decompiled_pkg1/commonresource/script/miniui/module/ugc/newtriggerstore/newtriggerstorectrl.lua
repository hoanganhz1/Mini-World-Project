local NewTriggerStoreCtrl = Class("NewTriggerStoreCtrl", ClassList.UIBaseCtrl)

function NewTriggerStoreCtrl:Create(param)
  return ClassList.NewTriggerStoreCtrl.new(param)
end

function NewTriggerStoreCtrl:Init(param)
  self.super:Init(param)
end

function NewTriggerStoreCtrl:Start()
  self:RegisterEvents()
end

function NewTriggerStoreCtrl:Refresh()
  self.super:Refresh()
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.view.widgets.content
  if not self.triggerStoreComponent then
    self.triggerStoreComponent = ClassList.NewTriggerStoreFrameNode.new(param)
  end
end

function NewTriggerStoreCtrl:Reset()
  self.super:Reset()
  self.model:ResetData()
end

function NewTriggerStoreCtrl:onRemove()
  self:UnRegisterEvents()
  if self.triggerStoreComponent then
    self.triggerStoreComponent:OnRemove()
    self.triggerStoreComponent = nil
  end
end

function NewTriggerStoreCtrl:GetEvents()
  local events = {}
  return events
end

function NewTriggerStoreCtrl:RegisterEvents()
end

function NewTriggerStoreCtrl:UnRegisterEvents()
end

function NewTriggerStoreCtrl:CloseUI()
  GetInst("MiniUIManager"):CloseUI("NewTriggerStoreAutoGen")
end
