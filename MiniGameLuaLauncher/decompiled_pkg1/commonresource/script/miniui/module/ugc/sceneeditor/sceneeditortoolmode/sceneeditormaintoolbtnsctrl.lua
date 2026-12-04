local SceneEditorMainToolBtnsCtrl = Class("SceneEditorMainToolBtnsCtrl", ClassList.UIBaseCtrl)

function SceneEditorMainToolBtnsCtrl:Create(param)
  return ClassList.SceneEditorMainToolBtnsCtrl.new(param)
end

function SceneEditorMainToolBtnsCtrl:Init(param)
  self.super:Init(param)
  self.msgHandler = GetInst("SceneEditorMsgHandler")
end

function SceneEditorMainToolBtnsCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function SceneEditorMainToolBtnsCtrl:Refresh()
  self.super:Refresh()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_MODE_SELECTION", "-", "view")
end

function SceneEditorMainToolBtnsCtrl:Reset()
  self.super:Reset()
  self:CloseToolModeUI()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorMainToolBtnsCtrl:FGUIHandleEvent(eventName)
end

function SceneEditorMainToolBtnsCtrl:RefreshUI()
  local status = self.model:GetOpenStatus()
  self.view:RefreshOpenStatus(status)
end

function SceneEditorMainToolBtnsCtrl:FullmaskClick()
  local status = self.model:GetOpenStatus()
  if status then
    self.model:SetOpenStatus(false)
    self:RefreshUI()
  end
end

function SceneEditorMainToolBtnsCtrl:ChangeOpenStatus()
  self.model:SetOpenStatus(not self.model:GetOpenStatus())
  self:RefreshUI()
  if getglobal("ToolObjLib"):IsShown() then
    GetInst("UIManager"):Close("ToolObjLib")
  end
end

function SceneEditorMainToolBtnsCtrl:GetOpenStatus()
  return self.model:GetOpenStatus()
end

function SceneEditorMainToolBtnsCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.mapeditor_button_tool_down] = function()
      self:ChangeOpenStatus()
    end,
    [SceneEditorUIDef.common.mainframe_bgmask_click] = function()
      self:FullmaskClick()
    end,
    [SceneEditorUIDef.common.mainframe_shrink_toolbtns] = function()
      self:FullmaskClick()
    end,
    [SceneEditorUIDef.common.sidebar_select_tabid] = function(eventName, param)
      if param and param.tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES and param.typeId == SceneEditorUIDef.FUNCTION_BTN.BRUSH then
        self:OpenToolModeUI()
      else
        self:CloseToolModeUI()
      end
    end,
    [SceneEditorUIDef.common.sidebar_select_typeid] = function(eventName, param)
      if param and param.isNew then
        return
      end
      if param.type == SceneEditorUIDef.FUNCTION_BTN.BRUSH then
        self:OpenToolModeUI()
      else
        self:CloseToolModeUI()
      end
      self:OnToolButtonDown(param.type)
    end
  }
  return switch
end

function SceneEditorMainToolBtnsCtrl:OnToolButtonDown(mode)
  local last = self.model:GetLastMode()
  self:ExitLastMode(last, mode)
  self.model:SetToolMode(mode)
  self.model:SetLastMode(mode)
  self.model:SetOpenStatus(true)
  self:ChangeOpenStatus()
end

function SceneEditorMainToolBtnsCtrl:ExitLastMode(last, mode)
end

function SceneEditorMainToolBtnsCtrl:OpenToolModeUI()
  local type = 1
  local param = {mode = type}
  local code = GetInst("MiniUIManager"):GetUI("SceneEditorToolModeAutoGen")
  if code and code.ctrl then
    GetInst("MiniUIManager"):ShowUI("SceneEditorToolModeAutoGen")
    code.ctrl:InitComponents(type)
    code.ctrl:OpenUI(type)
    local ui = code.ctrl:GetUI(type)
    if ui and ui.UnLock then
      ui:UnLock()
    end
  else
    GetInst("MiniUIManager"):OpenUI("SceneEditorToolMode", "miniui/miniworld/ugc_sceneeditor", "SceneEditorToolModeAutoGen", param)
  end
end

function SceneEditorMainToolBtnsCtrl:CloseToolModeUI()
  if GetInst("MiniUIManager"):IsShown("SceneEditorToolModeAutoGen") then
    GetInst("MiniUIManager"):CloseUI("SceneEditorToolModeAutoGen")
  end
end

function SceneEditorMainToolBtnsCtrl:IsOpenToolMode()
  return true
end

function SceneEditorMainToolBtnsCtrl:GetToolMode()
  return self.model:GetToolMode()
end

function SceneEditorMainToolBtnsCtrl:OnButtonFunction(type)
  self.view:OnButtonFunction(type)
end

function SceneEditorMainToolBtnsCtrl:SetPlayEffect(bEffect)
  self.view:SetPlayEffect(bEffect)
end
