local TriggerAdInMapCtrl = Class("TriggerAdInMapCtrl", ClassList.UIBaseCtrl)

function TriggerAdInMapCtrl:Create(param)
  return ClassList.TriggerAdInMapCtrl.new(param)
end

function TriggerAdInMapCtrl:Init(param)
  self.super:Init(param)
end

function TriggerAdInMapCtrl:Start()
  self:RegisterEvents()
end

function TriggerAdInMapCtrl:Refresh()
  self.super:Refresh()
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.view.widgets.dlg
  if not self.triggerAdInMapComponent then
    self.triggerAdInMapComponent = ClassList.TriggerAdInMapFrameNode.new(param)
  end
  self:ShowDlg()
end

function TriggerAdInMapCtrl:Reset()
  self.super:Reset()
  self.model:ResetData()
end

function TriggerAdInMapCtrl:onRemove()
  self:UnRegisterEvents()
  self:UnRegisterActTimeScheduler()
  if self.triggerAdInMapComponent then
    self.triggerAdInMapComponent:OnRemove()
    self.triggerAdInMapComponent = nil
  end
end

function TriggerAdInMapCtrl:GetEvents()
  local events = {}
  return events
end

function TriggerAdInMapCtrl:RegisterEvents()
end

function TriggerAdInMapCtrl:UnRegisterEvents()
end

function TriggerAdInMapCtrl:CloseUI()
  GetInst("MiniUIManager"):CloseUI("TriggerAdInMapAutoGen")
end

function TriggerAdInMapCtrl:ShowDlg()
  if self.triggerAdInMapComponent then
    self.triggerAdInMapComponent:OnShow()
  end
  local controler = self.view.root:getController("fadeInOut")
  if controler then
    controler:setSelectedIndex(1)
  end
end

function TriggerAdInMapCtrl:HideDlg()
  if self.triggerAdInMapComponent then
    self.triggerAdInMapComponent:OnHide()
  end
  local controler = self.view.root:getController("fadeInOut")
  if controler then
    controler:setSelectedIndex(0)
  end
  self:RegisterActTimeScheduler()
end

function TriggerAdInMapCtrl:RegisterActTimeScheduler()
  self:UnRegisterActTimeScheduler()
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self:UnRegisterActTimeScheduler()
    self:CloseUI()
  end, 0.5, 0, 0, false)
end

function TriggerAdInMapCtrl:UnRegisterActTimeScheduler()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function TriggerAdInMapCtrl:OnSureBtnClick()
  if self.triggerAdInMapComponent then
    self.triggerAdInMapComponent:EnsureBtnOnClick()
  end
end

function TriggerAdInMapCtrl:OnCloseBtnClick()
  if self.triggerAdInMapComponent then
    self.triggerAdInMapComponent:CloseBtnClicked()
  end
end
