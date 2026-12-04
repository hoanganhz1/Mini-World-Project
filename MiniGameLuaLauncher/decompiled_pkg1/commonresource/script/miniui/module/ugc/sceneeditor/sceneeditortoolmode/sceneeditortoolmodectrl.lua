local SceneEditorToolModeCtrl = Class("SceneEditorToolModeCtrl", ClassList.UIBaseCtrl)

function SceneEditorToolModeCtrl:Create(param)
  return ClassList.SceneEditorToolModeCtrl.new(param)
end

function SceneEditorToolModeCtrl:Init(param)
end

function SceneEditorToolModeCtrl:Start()
end

function SceneEditorToolModeCtrl:Refresh()
  self.view:InitUI()
  self:RegisterKeyEvent()
  self:InitComponents()
  self:OpenUI()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function SceneEditorToolModeCtrl:Remove()
  self.view:Reset()
  self:RemoveKeyEventListener()
  self:ReleaseComponents()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorToolModeCtrl:Reset()
  self:ResetComponents()
end

function SceneEditorToolModeCtrl:FGUIHandleEvent(eventName)
end

function SceneEditorToolModeCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.mainframe_bgmask_click] = function()
      self:ShrinkLeftList()
    end
  }
  return switch
end

function SceneEditorToolModeCtrl:InitComponents()
  if not self.component then
    self.component = ClassList.ToolModeBrushSelectNode.new({
      parent = self,
      root = self.view:GetRootNode(),
      model = self.model
    })
  end
  self.component:Refresh()
end

function SceneEditorToolModeCtrl:ReleaseComponents()
  if self.component and self.component.Reset then
    self.component:Reset()
  end
  self.component = nil
end

function SceneEditorToolModeCtrl:ResetComponents()
  if self.component and self.component then
    if self.component.SetVisible then
      self.component:SetVisible(false)
    end
    if self.component.UnLock then
      self.component:UnLock()
    end
  end
end

function SceneEditorToolModeCtrl:OpenUI()
  if self.component and self.component.SetVisible then
    self.component:SetVisible(true)
    self.component:Refresh()
    self:AddKeyListener(self.component, uitype)
  end
end

function SceneEditorToolModeCtrl:GetUI()
  if not self.component then
    self:InitComponents()
    self:OpenUI()
  end
  return self.component
end

function SceneEditorToolModeCtrl:RefreshUI()
  local ui = self:GetUI()
  ui:Refresh()
  return ui
end

function SceneEditorToolModeCtrl:RegisterKeyEvent()
  if GetClientInfo():isPC() then
    local keys = {
      InputKeyCode.SDLK_DELETE,
      InputKeyCode.SDLK_ESCAPE,
      InputKeyCode.SDLK_b,
      InputKeyCode.SDLK_1,
      InputKeyCode.SDLK_2,
      InputKeyCode.SDLK_3,
      InputKeyCode.SDLK_RCTRL,
      InputKeyCode.SDLK_LCTRL
    }
    if self.keyCodeEvent then
      GetInst("SceneEditorUIDataCenter"):unRegKeyboradEvent(self.keyCodeEvent)
    end
    self.keyCodeEvent = GetInst("SceneEditorUIDataCenter"):AutoRegKeyboardEvents(self.view.root, keys, function(keyCode, isDown, param)
      local curMode = GetInst("SceneEditorUIDataCenter"):GetMode()
      if curMode == UGCGAMETYPE_BUILD then
        return
      end
      local lCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
      local rCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
      local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
      self:OnKeyDown(keyCode, ctrlIsDown, isDown)
    end)
  end
end

function SceneEditorToolModeCtrl:RemoveKeyEventListener()
  if GetClientInfo():isPC() and self.keyKeysDown then
    GetInst("SceneEditorUIDataCenter"):unRegKeyboradEvent(self.keyKeysDown)
    self.keyKeysDown = nil
  end
end

function SceneEditorToolModeCtrl:AddKeyListener(obj)
  if not self.keyListener then
    self.keyListener = obj
  end
  return true
end

function SceneEditorToolModeCtrl:RemoveKeyListener(uitype)
  if self.keyListener then
    self.keyListener = nil
  end
end

function SceneEditorToolModeCtrl:OnKeyDown(keyCode, ctrlIsDown, isDown)
  if self.component and self.component.OnKeyDown then
    self.component:OnKeyDown(keyCode, ctrlIsDown, isDown)
  end
end

function SceneEditorToolModeCtrl:RegisterEditCallback(obj, callback)
  self.model:RegisterEditCallback(obj, callback)
end

function SceneEditorToolModeCtrl:OnMapEditMessage()
  local callbacks = self.model:GetEditCallbackList()
  for _, value in ipairs(callbacks) do
    value.callback(value.obj)
  end
end

function SceneEditorToolModeCtrl:RegisterParamCallback(obj, callback)
  self.model:RegisterParamCallback(obj, callback)
end

function SceneEditorToolModeCtrl:OnMapEditParam(editParam)
  local callbacks = self.model:GetParamCallbackList()
  for _, value in ipairs(callbacks) do
    value.callback(value.obj, editParam)
  end
end

function SceneEditorToolModeCtrl:IsToolMode()
  return true
end

function SceneEditorToolModeCtrl:IsShowObj()
  if self.component and self.component.IsShowObj then
    return self.component:IsShowObj()
  else
    return false
  end
end

function SceneEditorToolModeCtrl:SetShowObj()
  if self.component and self.component.SetShowObj then
    self.component:SetShowObj()
  end
end

function SceneEditorToolModeCtrl:GetOutToolMode()
  if self.component and self.component.ESC_KeyDown then
    return self.component:ESC_KeyDown()
  end
  return false
end

function SceneEditorToolModeCtrl:SelectObjectModeMainButton(index)
  if self.component and self.component.OnButtonMainDown then
    self.component:OnButtonMainDown(index, true)
  end
end

function SceneEditorToolModeCtrl:OnResetHandleType()
  if self.component and self.component.ResetHandleType then
    return self.component:ResetHandleType()
  end
end

function SceneEditorToolModeCtrl:SelectObjectModeMainButton(index)
  if self.component and self.component.OnButtonMainDown then
    self.component:OnButtonMainDown(index, true)
  end
end

function SceneEditorToolModeCtrl:SetResetBtnVisible(visible)
  if self.component and self.component.SetResetBtnVisible then
    self.component:SetResetBtnVisible(visible)
  end
end

function SceneEditorToolModeCtrl:SetResetBtnEnable(bEnable)
  if self.component and self.component.SetResetBtnEnable then
    self.component:SetResetBtnEnable(bEnable)
  end
end

function SceneEditorToolModeCtrl:ShrinkLeftList()
  if self.component and self.component.ShrinkLeftList then
    self.component:ShrinkLeftList()
  end
end

function SceneEditorToolModeCtrl:HideExitGame()
  if self.component and self.component.CanCallEscape then
    return self.component:CanCallEscape()
  end
  return false
end

function SceneEditorToolModeCtrl:GetSelectBlock()
  if self.component and self.component.GetSelectBlock then
    return self.component:GetSelectBlock()
  end
  return nil
end
