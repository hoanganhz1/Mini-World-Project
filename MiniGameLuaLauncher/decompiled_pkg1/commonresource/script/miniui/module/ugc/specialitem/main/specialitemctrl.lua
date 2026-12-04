local SpecialItemCtrl = Class("SpecialItemCtrl", ClassList.UIBaseCtrl)

function SpecialItemCtrl:Create(param)
  return ClassList.SpecialItemCtrl.new(param)
end

function SpecialItemCtrl:Init(param)
  self.super:Init(param)
end

function SpecialItemCtrl:Start()
  self.super:Start()
  self:RegisterEvents()
  local param = self.model:GetIncomingParam()
  if param then
    self.view:InitView(param)
  end
end

function SpecialItemCtrl:Refresh()
  self.super:Refresh()
end

function SpecialItemCtrl:Reset()
  self.super:Reset()
end

function SpecialItemCtrl:Remove()
  self.super:Reset()
  self:UnRegisterEvents()
  local bSet = true
  local bagMainCtrl = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if bagMainCtrl and bagMainCtrl:IsBagShown() then
    bSet = false
  end
  if bSet then
    ClientCurGame:setOperateUI(false)
  end
end

function SpecialItemCtrl:FGUIHandleEvent(eventName)
end

function SpecialItemCtrl:RegisterEvents()
  self.eventData = self:GetEvents()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self.eventData)
end

function SpecialItemCtrl:UnRegisterEvents()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self.eventData)
end

function SpecialItemCtrl:GetEvents()
  local events = {
    [SceneEditorUIDef.common.show_specialitem_select_view] = function(...)
      self:ShowSpecilaItemSelectView()
    end
  }
  return events
end

function SpecialItemCtrl:ShowSpecilaItemSelectView()
  if self.view then
    self.view:ShowSpecilaItemSelectView()
  end
end

function SpecialItemCtrl:IsSpecilaItemSelectViewVisible()
  if self.view then
    return self.view:IsSpecilaItemSelectViewVisible()
  end
end
