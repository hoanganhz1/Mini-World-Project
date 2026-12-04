local ResourceBagMainCtrl = Class("ResourceBagMainCtrl", ClassList.UIBaseCtrl)

function ResourceBagMainCtrl:Create(param)
  return ClassList.ResourceBagMainCtrl.new(param)
end

function ResourceBagMainCtrl:Init(param)
end

function ResourceBagMainCtrl:Start()
  self.view:InitView()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function ResourceBagMainCtrl:Refresh()
  if not self.inited then
    self.inited = true
    self:InitMVC()
    self:InitUI()
  end
  self.needRecoverBag = nil
  self:RegisteEventListener()
  if self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.Refresh then
    self._shortcutNode.ctrl:Refresh()
  end
end

function ResourceBagMainCtrl:InitMVC()
  local param = {
    root = self.view.widgets.bag
  }
  local ctrl = ClassList.ResourceBagResourceListCtrl.new(param)
  local view = ClassList.ResourceBagResourceListView.new(param)
  local model = ClassList.ResourceBagResourceListModel.new(param)
  ctrl.model = model
  ctrl.view = view
  ctrl.parent = self
  self._bagNode = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
  param = {
    root = self.view.widgets.shortcutPanel
  }
  local ctrl2 = ClassList.SceneEditorShortcutCtrl.new(param)
  local view2 = ClassList.SceneEditorShortcutView.new(param)
  local model2 = ClassList.SceneEditorShortcutModel.new(param)
  ctrl2.model = model2
  ctrl2.view = view2
  self._shortcutNode = {
    ctrl = ctrl2,
    view = view2,
    model = model2
  }
  ctrl2:Start()
  ctrl2:SetFlyItem(self.view.widgets.flyItem)
  param = {
    root = self.view.widgets.search
  }
  local ctrl3 = ClassList.ResourceBagResourceSearchListCtrl.new(param)
  local view3 = ClassList.ResourceBagResourceSearchListView.new(param)
  local model3 = ClassList.ResourceBagResourceSearchListModel.new(param)
  ctrl3.model = model3
  ctrl3.view = view3
  ctrl3.parent = self
  self._searchNode = {
    ctrl = ctrl3,
    view = view3,
    model = model3
  }
  ctrl3:Start()
end

function ResourceBagMainCtrl:InitUI()
  if self.view.widgets.mask then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mask, UIEventType_Click, function()
      self:OnMaskClicked()
    end, 1)
  end
end

function ResourceBagMainCtrl:RegisteEventListener()
  if GetClientInfo():isPC() then
    local keys = {
      InputKeyCode.SDLK_q,
      InputKeyCode.SDLK_e,
      InputKeyCode.SDLK_c,
      InputKeyCode.SDLK_1,
      InputKeyCode.SDLK_2,
      InputKeyCode.SDLK_3,
      InputKeyCode.SDLK_4,
      InputKeyCode.SDLK_5,
      InputKeyCode.SDLK_6,
      InputKeyCode.SDLK_7,
      InputKeyCode.SDLK_8,
      InputKeyCode.SDLK_KP1,
      InputKeyCode.SDLK_KP2,
      InputKeyCode.SDLK_KP3,
      InputKeyCode.SDLK_KP4,
      InputKeyCode.SDLK_KP5,
      InputKeyCode.SDLK_KP6,
      InputKeyCode.SDLK_KP7,
      InputKeyCode.SDLK_KP8,
      InputKeyCode.SDLK_b
    }
    if self.anyKeyCodeEvent then
      GetInst("SceneEditorUIDataCenter"):unRegAnyKeyboradEvent(self.anyKeyCodeEvent)
    end
    self.anyKeyCodeEvent = GetInst("SceneEditorUIDataCenter"):AutoRegAnyKeyboardEvents(self.view.root, function(keyCode, isDown, param)
      local lCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
      local rCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
      local isCtrlDown = lCtrlIsDown or rCtrlIsDown
      if GetInst("MiniUIManager"):IsShown("MiniUIQQMusicPlayPianoMain") then
        return false
      end
      if isDown then
        if keyCode == InputKeyCode.SDLK_b then
          if not self:IsBagShown() then
            if GetInst("MiniUIManager"):IsShown("ExitGameMenuAutoGen") then
              return
            end
            if GetInst("MiniUIManager"):IsShown("MiniUIQQMusicPlayPianoMain") then
              return
            end
            if GetInst("MiniUIManager"):IsShown("main_player_free") then
              return
            end
            if GetInst("MiniUIManager"):IsShown("main_songbook") then
              return
            end
            GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_bag)
          else
            GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_bag)
          end
        elseif self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.OnKeyDown then
          self._shortcutNode.ctrl:OnKeyDown(keyCode, isDown, isCtrlDown)
        end
      end
    end)
  end
end

function ResourceBagMainCtrl:UnregisteEventListener()
  if self.anyKeyCodeEvent then
    GetInst("SceneEditorUIDataCenter"):unRegAnyKeyboradEvent(self.anyKeyCodeEvent)
    self.anyKeyCodeEvent = nil
  end
end

function ResourceBagMainCtrl:Reset()
  if self._bagNode and self._bagNode.ctrl and self._bagNode.ctrl.Reset then
    self._bagNode.ctrl:Reset()
  end
  if self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.Reset then
    self._shortcutNode.ctrl:Reset()
  end
  if self._searchNode and self._searchNode.ctrl and self._searchNode.ctrl.Reset then
    self._searchNode.ctrl:Reset()
  end
  self:UnregisteEventListener()
end

function ResourceBagMainCtrl:OnRemove()
  if not GetInst("MiniUIManager"):IsShown("PaletteFrameAutoGen") and not GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") and ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  if self._bagNode and self._bagNode.ctrl and self._bagNode.ctrl.OnRemove then
    self._bagNode.ctrl:OnRemove()
  end
  if self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.OnRemove then
    self._shortcutNode.ctrl:OnRemove()
  end
  if self._searchNode and self._searchNode.ctrl and self._searchNode.ctrl.OnRemove then
    self._searchNode.ctrl:OnRemove()
  end
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function ResourceBagMainCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.open_resource_bag] = function(eventName, param)
      self:ProcessUIOnOpen()
      self:ShowResourceBag(param)
      self:ShowOldUIMask(false)
    end,
    [SceneEditorUIDef.common.hide_resource_bag] = function(eventName, param)
      self:HideResourceBag(param)
      ShowMainFrame()
    end,
    [SceneEditorUIDef.common.hide_resource_bag_just_ui] = function(eventName, param)
      self:JustHideUI(param)
    end,
    [SceneEditorUIDef.common.open_resource_bag_search] = function(eventName, param)
      if self.view.ShowSearch then
        self.view:ShowSearch()
      end
      if self._searchNode and self._searchNode.ctrl and self._searchNode.ctrl.OnSearch then
        self._searchNode.ctrl:OnSearch(param)
      end
      if self._bagNode and self._bagNode.view and self._bagNode.view.UnSelectAllTypeListItem then
        self._bagNode.view:UnSelectAllTypeListItem()
      end
    end,
    [SceneEditorUIDef.common.hide_resource_bag_search] = function(eventName, param)
      if self.view.HideSearch then
        self.view:HideSearch()
      end
      if self._searchNode and self._searchNode.ctrl and self._searchNode.ctrl.OnSearch then
        self._searchNode.ctrl:OnHideSearch()
      end
      if self._bagNode and self._bagNode.view and self._bagNode.view.ReSelectAllTypeListItem then
        self._bagNode.view:ReSelectAllTypeListItem()
      end
    end,
    [SceneEditorUIDef.common.show_resource_shortcut] = function(eventName, param)
      self.view:ShowRoot()
      self:ShowOldUIMask(false)
      self:RegisteEventListener()
      if param and param.fromResourcePool and not param.notOpenBagFlag then
        self:ShowResourceBag(param)
      end
    end,
    [SceneEditorUIDef.common.recover_resource_shortcut] = function(eventName, param)
      if self.needRecoverBag then
        self.view:ShowRoot()
        self:ShowOldUIMask(false)
        self:RegisteEventListener()
        if param and param.fromResourcePool and not param.notOpenBagFlag then
          self:ShowResourceBag(param)
        end
        self.needRecoverBag = nil
      end
    end,
    [SceneEditorUIDef.common.hide_resource_shortcut] = function(eventName, needRecoverBag)
      self.view:HideRoot()
      self.needRecoverBag = needRecoverBag
      self:UnregisteEventListener()
      local OldUiTipsHackItem = getglobal("OldUITipsHackItem")
      if OldUiTipsHackItem then
        OldUiTipsHackItem:Hide()
      end
    end,
    [SceneEditorUIDef.common.update_shortcut_edit_item] = function(eventName, param)
      if self._shortcutNode.ctrl then
        self._shortcutNode.ctrl:RefreshAll()
      end
    end
  }
  return switch
end

function ResourceBagMainCtrl:GetCurAddEmptyItemIndex()
  if self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.GetCurAddEmptyItemIndex then
    return self._shortcutNode.ctrl:GetCurAddEmptyItemIndex()
  end
  return nil
end

function ResourceBagMainCtrl:SetCurAddEmptyItemIndex(idx)
  if self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.GetCurAddEmptyItemIndex then
    self._shortcutNode.ctrl:SetCurAddEmptyItemIndex(idx)
  end
end

function ResourceBagMainCtrl:GetCurSelectBackpackItemId()
  if self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.GetCurSelectBackpackItemId then
    return self._shortcutNode.ctrl:GetCurSelectBackpackItemId()
  end
  return nil
end

function ResourceBagMainCtrl:IsBagShown()
  if self.view and self.view.widgets and self.view.widgets.bag then
    return self.view.widgets.bag:isVisible()
  end
  return false
end

function ResourceBagMainCtrl:OnMaskClicked()
  if UIIsInDragState() then
    self:DropMousePickItem()
  end
end

function ResourceBagMainCtrl:IsSearching()
  if self.view and self.view.widgets and self.view.widgets.search then
    return self.view.widgets.search:isVisible()
  end
  return false
end

function ResourceBagMainCtrl:OnMouseWheel(delta)
  if self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.OnMouseWheel then
    self._shortcutNode.ctrl:OnMouseWheel(delta)
  end
end

function ResourceBagMainCtrl:DropMousePickItem()
  UIEndDrag("MousePickItem")
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_shortcut_check_item)
end

function ResourceBagMainCtrl:ToggleGameMode(isEditing)
  if self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.ToggleGameMode then
    self._shortcutNode.ctrl:ToggleGameMode(isEditing)
  end
  if isEditing and self:IsBagShown() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_bag)
  end
end

function ResourceBagMainCtrl:ShowOldUIMask(flag)
  self.view.widgets.oldUIMask:setVisible(flag)
end

function ResourceBagMainCtrl:ShowResourceBag(param)
  self.view:ShowBag()
  getglobal("GongNengFrame"):Hide()
  GetInst("MiniUIManager"):HideUI("chat_viewAutoGen")
  if self._bagNode and self._bagNode.ctrl and self._bagNode.ctrl.OnRefresh then
    self._bagNode.ctrl:OnRefresh()
  end
  if self._shortcutNode and self._shortcutNode.ctrl and self._shortcutNode.ctrl.RestoreOpenBagState then
    self._shortcutNode.ctrl:RestoreOpenBagState()
  end
  if not param or not param.fromResourcePool then
    GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_BACKPACK", "BackPackMain", "view")
  end
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame)
  OpenBackpackSandboxEvent()
end

function ResourceBagMainCtrl:HideResourceBag(param)
  self.view:HideBag()
  getglobal("GongNengFrame"):Show()
  local OldUiTipsHackItem = getglobal("OldUITipsHackItem")
  if OldUiTipsHackItem then
    OldUiTipsHackItem:Hide()
  end
end

function ResourceBagMainCtrl:JustHideUI()
  self.view:JustHideUI()
end

function ResourceBagMainCtrl:ProcessUIOnOpen()
  HideAllFrame("CreateBackpackFrame", true, true)
  if GetInst("MiniUIManager"):IsShown("storageBoxFrame") then
    GetInst("MiniUIManager"):CloseUI("storageBoxFrameAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("inductionFrame") then
    GetInst("MiniUIManager"):CloseUI("inductionFrameAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("MiniUIRuneMain") then
    GetInst("MiniUIManager"):CloseUI("MiniUIRuneMain")
  end
end
