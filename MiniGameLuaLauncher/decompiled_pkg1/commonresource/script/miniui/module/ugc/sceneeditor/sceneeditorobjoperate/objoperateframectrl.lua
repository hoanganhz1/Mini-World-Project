local ObjOperateFrameCtrl = Class("ObjOperateFrameCtrl", ClassList.UIBaseCtrl)

function ObjOperateFrameCtrl:Create(param)
  return ClassList.ObjOperateFrameCtrl.new(param)
end

function ObjOperateFrameCtrl:Init(param)
  self.super:Init(param)
end

function ObjOperateFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
  local param = {
    root = self.view.widgets.xyz
  }
  local ctrl = ClassList.SceneEditorXyzCtrl.new(param)
  local view = ClassList.SceneEditorXyzView.new(param)
  local model = ClassList.SceneEditorXyzModel.new(param)
  ctrl.model = model
  ctrl.view = view
  view.ctrl = ctrl
  self.XyzCtrl = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
  self._copyTimer = nil
  self._isTouchBlock = false
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  self._callVCFuncTab = self:VisDodeEventTab()
  GetInst("VisualCodeMsgHandler"):regByEventTab(self._callVCFuncTab)
end

function ObjOperateFrameCtrl:Refresh()
  self.super:Refresh()
  local curToolType = UGCModeMgr:GetToolType()
  if GetInst("UGCCommon") and GetInst("UGCCommon").StandReportEventUGCMain and curToolType == UGCTOOLTYPE_SELECTSINGLE or curToolType == UGCTOOLTYPE_SELECTMULTIPLE then
    GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_CHOOSE_SHORTCUTBAR", "-", "view")
  end
  self:RegEventMsg()
  self:ResetPos()
  self:RefreshBtnStatus()
  local incomeParam = self.model:GetIncomingParam()
  if incomeParam and self.XyzCtrl then
    self.XyzCtrl.ctrl:Refresh(incomeParam)
  end
end

function ObjOperateFrameCtrl:Reset()
  self.super:Reset()
  self:UnRegEventMsg()
  self:StopCopyScheduler()
  self:UnRegUpdate()
  self.view.widgets.editOperateBtn:setSelected(false)
end

function ObjOperateFrameCtrl:OnRemove()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callVCFuncTab)
  self.XyzCtrl.ctrl:OnRemove()
  self:UnRegUpdate()
end

function ObjOperateFrameCtrl:FGUIHandleEvent(eventName)
end

function ObjOperateFrameCtrl:RegEventMsg()
  local keyCodes = {
    InputKeyCode.SDLK_c,
    InputKeyCode.SDLK_e,
    InputKeyCode.SDLK_q,
    InputKeyCode.SDLK_DELETE,
    InputKeyCode.SDLK_1,
    InputKeyCode.SDLK_2,
    InputKeyCode.SDLK_3,
    InputKeyCode.SDLK_4,
    InputKeyCode.SDLK_5,
    InputKeyCode.SDLK_RCTRL,
    InputKeyCode.SDLK_LCTRL
  }
  self.keyCodeEvent = GetInst("SceneEditorUIDataCenter"):RegKeyboardEvents(keyCodes, function(keyCode, isDown, param)
    local lCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
    local rCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
    local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
    if isDown then
      if InputKeyCode.SDLK_DELETE == keyCode then
        local incomeParam = self.model:GetIncomingParam()
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_delete, incomeParam)
        return true
      elseif InputKeyCode.SDLK_e == keyCode then
        if GetInst("SingleEditorFrameManager"):IsShown() then
          return true
        end
        local incomeParam = self.model:GetIncomingParam()
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_edit, incomeParam)
        return true
      elseif InputKeyCode.SDLK_q == keyCode then
        return true
      end
      if ctrlIsDown then
        if InputKeyCode.SDLK_c == keyCode then
          local incomeParam = self.model:GetIncomingParam()
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_copy, incomeParam)
          self:StartCopyScheduler()
          return true
        elseif InputKeyCode.SDLK_1 == keyCode then
          ClientGameMgr:getCurGame():setEditorAxisType(CT_POS)
          return true
        elseif InputKeyCode.SDLK_2 == keyCode then
          if self._isTouchBlock then
            return
          end
          ClientGameMgr:getCurGame():setEditorAxisType(CT_ROTATE)
          return true
        elseif InputKeyCode.SDLK_3 == keyCode then
          if self._isTouchBlock then
            return
          end
          ClientGameMgr:getCurGame():setEditorAxisType(CT_SCALE)
          return true
        elseif InputKeyCode.SDLK_4 == keyCode then
          return true
        elseif InputKeyCode.SDLK_5 == keyCode then
          return true
        end
      end
    elseif InputKeyCode.SDLK_RCTRL == keyCode or InputKeyCode.SDLK_LCTRL == keyCode or InputKeyCode.SDLK_c == keyCode then
      self:StopCopyScheduler()
    end
  end)
end

function ObjOperateFrameCtrl:StartCopyScheduler()
  self:StopCopyScheduler()
  self._copyTimer = SceneEditorUIInterface:RegTouchLongCallBack(function()
    local incomeParam = self.model:GetIncomingParam()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_copy, incomeParam)
  end)
end

function ObjOperateFrameCtrl:StopCopyScheduler()
  if self._copyTimer then
    GetInst("MiniUIScheduler"):unreg(self._copyTimer)
    self._copyTimer = nil
  end
end

function ObjOperateFrameCtrl:UnRegEventMsg()
  if self.keyCodeEvent then
    GetInst("SceneEditorUIDataCenter"):unRegKeyboradEvent(self.keyCodeEvent)
    self.keyCodeEvent = nil
  end
end

function ObjOperateFrameCtrl:VisDodeEventTab()
  local switch = {
    [VisualCodeDef.msg.SCREEN_SIZE_CHANGE] = function()
      self:ResetPos()
    end
  }
  return switch
end

function ObjOperateFrameCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.objectOperate.obj_operate_click_scene_object] = function(eventName, param)
      if param.blockId > 0 then
        self._isTouchBlock = true
      else
        self._isTouchBlock = false
      end
      self:StopCopyScheduler()
    end,
    [SceneEditorUIDef.common.open_displayboard_view] = function()
      self.view:SetHighFrameLevel()
    end,
    [SceneEditorUIDef.common.close_displayboard_view] = function()
      self.view:ResetFrameLevel()
    end,
    [SceneEditorUIDef.common.sidebar_obj_changed_pos] = function()
      self:ResetPos()
    end
  }
  return switch
end

function ObjOperateFrameCtrl:BtnClickReportEvent(btnType)
  local curToolType = UGCModeMgr:GetToolType()
  local sOid
  if btnType == 1 then
    if curToolType == UGCTOOLTYPE_SELECTSINGLE then
      sOid = "Singleedit"
    elseif curToolType == UGCTOOLTYPE_SELECTMULTIPLE then
      sOid = "Multipleselectionedit"
    end
  elseif btnType == 2 then
    if curToolType == UGCTOOLTYPE_SELECTSINGLE then
      sOid = "Singlecopy"
    elseif curToolType == UGCTOOLTYPE_SELECTMULTIPLE then
      sOid = "Multipleselectioncopy"
    end
  elseif btnType == 3 then
    if curToolType == UGCTOOLTYPE_SELECTSINGLE then
      sOid = "Singledel"
    elseif curToolType == UGCTOOLTYPE_SELECTMULTIPLE then
      sOid = "Multipleselectiondel"
    end
  end
  if GetInst("UGCCommon") and GetInst("UGCCommon").StandReportEventUGCMain then
    GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_CHOOSE_SHORTCUTBAR", sOid, "click")
  end
end

function ObjOperateFrameCtrl:ResetPos()
  self:UnRegUpdate()
  self.updateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    self.view:ResetPos()
  end, 0.05, 100, 0.05, false)
end

function ObjOperateFrameCtrl:UnRegUpdate()
  if self.updateHandle then
    GetInst("MiniUIScheduler"):unreg(self.updateHandle)
  end
  self.updateHandle = nil
end

function ObjOperateFrameCtrl:RefreshBtnStatus()
  local params = self.model:GetIncomingParam()
  self.view:RefreshBtnStatus(params)
end
