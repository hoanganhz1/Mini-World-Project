local DebugFrameCtrl = Class("DebugFrameCtrl", ClassList.UIBaseCtrl)

function DebugFrameCtrl:Create(param)
  return ClassList.DebugFrameCtrl.new(param)
end

function DebugFrameCtrl:Init(param)
end

function DebugFrameCtrl:Start()
  self.view:InitView()
  self.widgets = self.view.widgets
  self.ownerPanel = nil
  self:RegisterEvents()
end

function DebugFrameCtrl:Refresh()
end

function DebugFrameCtrl:RegisterEvents()
  self.evKey = {}
  self.evKey.debugInfoBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.debugInfoBtn, UIEventType_Click, function(obj, context)
    if self.DebugInfoBtnClick then
      self:DebugInfoBtnClick()
    end
  end)
  self.evKey.debugBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.debugSwitchBtn, UIEventType_Click, function(obj, context)
    if self.DebugBtnClick then
      self:DebugBtnClick()
    end
  end)
end

function DebugFrameCtrl:UnRegisterEvents()
  if not self.evKey then
    return
  end
  if self.evKey.debugInfoBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.debugInfoBtn, self.evKey.debugInfoBtnClick)
    self.evKey.debugInfoBtnClick = nil
  end
  if self.evKey.debugBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.debugSwitchBtn, self.evKey.debugBtnClick)
    self.evKey.debugBtnClick = nil
  end
end

function DebugFrameCtrl:Reset()
end

function DebugFrameCtrl:Remove()
  self:UnRegisterEvents()
end

function DebugFrameCtrl:DebugBtnClick(isOpen)
  if isOpen == nil then
    local flag = self.widgets.debugSwitchBtn:isSelected()
    ScriptSupportDebug:setDebugOnOff(flag)
    self.widgets.debugSwitchBtn:setSelected(flag)
  else
    self.widgets.debugSwitchBtn:setSelected(isOpen)
  end
  if self.ownerPanel then
    self.ownerPanel:DebugBtnClick()
  end
end

function DebugFrameCtrl:DebugInfoBtnClick()
  if CurWorld and CurWorld.getOWID then
    if self.ownerPanel then
      self.ownerPanel:DebugInfoBtnClick()
    end
    local param = {}
    param.owid = CurWorld:getOWID()
    GetInst("NewDeveloperRuntimeInfoInterface"):OpenView(param)
  end
end

function DebugFrameCtrl:SetSwitchTitle(openText, closeText)
  if not openText then
    return
  end
  self.widgets.debugSwitchOpenText:setText(openText)
  if closeText then
    self.widgets.debugSwitchCloseText:setText(closeText)
  else
    self.widgets.debugSwitchCloseText:setText(openText)
  end
end

function DebugFrameCtrl:setOwner(owner)
  self.ownerPanel = owner
end
