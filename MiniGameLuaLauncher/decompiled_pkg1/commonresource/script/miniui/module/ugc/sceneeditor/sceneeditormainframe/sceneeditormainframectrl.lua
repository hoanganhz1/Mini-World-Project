local SceneEditorMainframeCtrl = Class("SceneEditorMainframeCtrl", ClassList.UIBaseCtrl)

function SceneEditorMainframeCtrl:Create(param)
  return ClassList.SceneEditorMainframeCtrl.new(param)
end

function SceneEditorMainframeCtrl:Init(param)
  self.super:Init(param)
  self.msgHandler = GetInst("SceneEditorMsgHandler")
end

function SceneEditorMainframeCtrl:Start()
  self.super:Start()
  self.view:InitView(self)
  self.keyDownListener = nil
  self.keyUpListener = nil
  self._backTouchScheduler = nil
  self._forwardSchedyler = nil
  self._KeyCodeZTouchScheduler = nil
  self._keyCodeYTouchScheduler = nil
  self:RegUIEvent()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  GetInst("UGCCommon"):AddGootKeyCodeEvent()
end

function SceneEditorMainframeCtrl:Refresh()
  self.super:Refresh()
  self.view:Refresh()
  GetInst("SceneEditorCmdManager"):LeftNumUpdate()
  GetInst("MiniUIScheduler"):regGloabel(function()
    GetInst("UGCCommon"):RefreshEditUI()
  end, 0.01, 0, nil, false)
  if GetInst("SceneEditorUIDataCenter"):GetIsObjSelectMode() then
    self.view:EnterObjSelectMode(GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams())
  end
end

function SceneEditorMainframeCtrl:Reset()
  self.super:Reset()
  self.view:Reset()
end

function SceneEditorMainframeCtrl:onRemove()
  GetInst("MiniUIEventDispatcher"):removeEventListener(GRoot:getInstance(), self.keyDownListener)
  GetInst("MiniUIEventDispatcher"):removeEventListener(GRoot:getInstance(), self.keyUpListener)
  if self.anyKeyCodeEvent then
    GetInst("SceneEditorUIDataCenter"):unRegAnyKeyboradEvent(self.anyKeyCodeEvent)
    self.anyKeyCodeEvent = nil
  end
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorMainframeCtrl:FGUIHandleEvent(eventName)
end

function SceneEditorMainframeCtrl:RevokeClick()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.cmd.back)
  local leftNum = GetInst("SceneEditorCmdManager"):GetBackLeftNum()
  if leftNum <= 0 then
    self:CloseScheduler("_KeyCodeZTouchScheduler")
    self:CloseScheduler("_keyCodeYTouchScheduler")
    self:CloseScheduler("_backTouchScheduler")
    self:CloseScheduler("_forwardSchedyler")
  end
end

function SceneEditorMainframeCtrl:RecoveryClick()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.cmd.forward)
  local leftNum = GetInst("SceneEditorCmdManager"):GetForwardLeftNum()
  if leftNum <= 0 then
    self:CloseScheduler("_KeyCodeZTouchScheduler")
    self:CloseScheduler("_keyCodeYTouchScheduler")
    self:CloseScheduler("_backTouchScheduler")
    self:CloseScheduler("_forwardSchedyler")
  end
end

function SceneEditorMainframeCtrl:HasCmdScheduler()
  return self._backTouchScheduler or self._forwardSchedyler or self._KeyCodeZTouchScheduler or self._keyCodeYTouchScheduler
end

function SceneEditorMainframeCtrl:CloseScheduler(key)
  if self[key] then
    GetInst("MiniUIScheduler"):unreg(self[key])
    self[key] = nil
  end
end

function SceneEditorMainframeCtrl:RegUIEvent()
  local function checkCondition()
    if GetInst("MiniUIManager"):IsShown("MiniUIQQMusicPlayPianoMain") then
      return false
    end
    local okCondition = GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen")
    local notOkCondition = not UIFrameMgr:getCurEditBox()
    if okCondition and notOkCondition then
      return true
    end
  end
  
  self.keyDownListener = GetInst("MiniUIEventDispatcher"):addEventListener(GRoot:getInstance(), UIEventType_KeyDown, function(obj, context)
    if checkCondition() then
      GetInst("SceneEditorUIDataCenter"):KeyCodeEvent(context:getDataValue(), true)
      GetInst("SceneEditorUIDataCenter"):AnyKeyCodeEvent(context:getDataValue(), true)
    end
  end)
  self.keyUpListener = GetInst("MiniUIEventDispatcher"):addEventListener(GRoot:getInstance(), UIEventType_KeyUp, function(obj, context)
    if checkCondition() then
      GetInst("SceneEditorUIDataCenter"):KeyCodeEvent(context:getDataValue(), false)
      GetInst("SceneEditorUIDataCenter"):AnyKeyCodeEvent(context:getDataValue(), false)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_setting, UIEventType_TouchEnd, function()
    GongNengFrameSetGNBtn_OnClick()
  end, 1)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_gunmagazine, UIEventType_Click, function()
    self:gunMagazineClick()
  end, 1)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_playmode, UIEventType_Click, function()
    self:MusicPlayModeClick()
  end, 1)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_preinstall, UIEventType_Click, function()
    self:MusicPreinstallClick()
  end, 1)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnPlaceObjBack, UIEventType_Click, function(obj, context)
    self:BackActionCall()
  end, false)
  if GetClientInfo():isPC() then
    local keys = {
      InputKeyCode.SDLK_t,
      InputKeyCode.SDLK_z,
      InputKeyCode.SDLK_y,
      InputKeyCode.SDLK_j,
      InputKeyCode.SDLK_u,
      InputKeyCode.SDLK_l,
      InputKeyCode.SDLK_1,
      InputKeyCode.SDLK_2,
      InputKeyCode.SDLK_3,
      InputKeyCode.SDLK_4,
      InputKeyCode.SDLK_F10,
      InputKeyCode.SDLK_RCTRL,
      InputKeyCode.SDLK_LCTRL,
      InputKeyCode.SDLK_TAB
    }
    if self.anyKeyCodeEvent then
      GetInst("SceneEditorUIDataCenter"):unRegAnyKeyboradEvent(self.anyKeyCodeEvent)
    end
    self.anyKeyCodeEvent = GetInst("SceneEditorUIDataCenter"):AutoRegAnyKeyboardEvents(self.view.root, function(keyCode, isDown, param)
      local lCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
      local rCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
      local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
      if AccountManager:getMultiPlayer() > 0 then
        return
      end
      if GetInst("MiniUIManager"):IsShown("MiniUIQQMusicPlayPianoMain") then
        return
      end
      local switchGameCode = GetGameInfo():GetGameHotkey("HighLevelCreatorKey")
      if switchGameCode < 0 then
        switchGameCode = InputKeyCode.SDLK_TAB
      end
      if switchGameCode == keyCode and isDown then
        if not self:CanChangeGameType() then
          return
        end
        if not GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() and not GetInst("SceneEditorUIDataCenter"):GetIsSceneTreeMode() and not GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
          local param = {isKeyDown = true}
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
        end
        return
      end
      local visualCode = GetGameInfo():GetGameHotkey("VisualCodeKey")
      if visualCode < 0 then
        visualCode = InputKeyCode.SDLK_t
      end
      if visualCode == keyCode and isDown then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_visual_code)
        GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "TriggerBtn", "click")
        return
      end
      local resCenterCode = GetGameInfo():GetGameHotkey("UIViewKey")
      if resCenterCode < 0 then
        resCenterCode = InputKeyCode.SDLK_u
      end
      if resCenterCode == keyCode and isDown then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_ui_view)
        GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "InterfaceBtn", "click")
        return
      end
      local scriptCode = GetGameInfo():GetGameHotkey("ScriptKey")
      if scriptCode < 0 then
        scriptCode = InputKeyCode.SDLK_l
      end
      if scriptCode == keyCode and isDown then
        local devTools = GetInst("MiniUIManager"):GetCtrl("DevTools")
        if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
          if devTools then
            devTools:CloseBtnClicked()
          end
        else
          if IsUIFrameShown("Shop") then
            GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
            return
          end
          if GetInst("MiniUIManager"):IsShown("Store") then
            GetInst("StoreViewSwitcher"):CloseStoreSystem()
            return
          end
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/commonTexture"
          })
          GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
        end
        return
      end
      local curMode = GetInst("SceneEditorUIDataCenter"):GetMode()
      if InputKeyCode.SDLK_z == keyCode then
        if ctrlIsDown and isDown then
          self:RevokeClick()
          if not self:HasCmdScheduler() then
            self._KeyCodeZTouchScheduler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(self, self.RevokeClick))
          end
          GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_FUNCTIONBUTTON", "Undo", "click")
        else
          self:CloseScheduler("_KeyCodeZTouchScheduler")
        end
      elseif InputKeyCode.SDLK_y == keyCode then
        if isDown then
          if ctrlIsDown then
            self:RecoveryClick()
            if not self:HasCmdScheduler() then
              self._keyCodeYTouchScheduler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(self, self.RecoveryClick))
            end
            GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_FUNCTIONBUTTON", "Redo", "click")
          else
            GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_resource_pool)
            GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "ResourceBtn", "click")
          end
        else
          self:CloseScheduler("_keyCodeYTouchScheduler")
        end
      elseif InputKeyCode.SDLK_1 == keyCode and ctrlIsDown and isDown then
        if not self:CanChangeGameType() then
          return
        end
        local param = {
          gameType = SceneEditorUIDef.GAME_TYPE.CREATE,
          isKeyDown = true
        }
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
      elseif InputKeyCode.SDLK_2 == keyCode and ctrlIsDown and isDown then
        if not self:CanChangeGameType() then
          return
        end
        self:CloseCharacterAction()
        local param = {
          gameType = SceneEditorUIDef.GAME_TYPE.BUILD,
          isKeyDown = true
        }
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
      elseif InputKeyCode.SDLK_3 == keyCode and ctrlIsDown and isDown then
        if not self:CanChangeGameType() then
          return
        end
        self:CloseCharacterAction()
        local param = {
          gameType = SceneEditorUIDef.GAME_TYPE.OBJECT,
          isKeyDown = true
        }
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
      elseif InputKeyCode.SDLK_j == keyCode and isDown then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_game_setting)
      elseif InputKeyCode.SDLK_F10 == keyCode and isDown then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_teach_msg)
      elseif InputKeyCode.SDLK_RCTRL == keyCode or InputKeyCode.SDLK_LCTRL == keyCode then
        if not ctrlIsDown then
          self:CloseScheduler("_KeyCodeZTouchScheduler")
          self:CloseScheduler("_keyCodeYTouchScheduler")
        end
      elseif InputKeyCode.SDLK_1 == keyCode then
        self:ShortKeyForConformity(keyCode)
      elseif InputKeyCode.SDLK_2 == keyCode then
        self:ShortKeyForConformity(keyCode)
      elseif InputKeyCode.SDLK_3 == keyCode then
        self:ShortKeyForConformity(keyCode)
      elseif InputKeyCode.SDLK_4 == keyCode then
        self:ShortKeyForConformity(keyCode)
      end
    end)
  end
end

function SceneEditorMainframeCtrl:CanChangeGameType()
  if GetInst("MiniUIManager"):IsShown("FguiHelper") then
    return false
  end
  local resMainFrame = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if resMainFrame and resMainFrame:IsBagShown() then
    return false
  end
  local showExit = GetInst("MiniUIManager"):IsShown("ExitGameMenuAutoGen")
  if showExit then
    return false
  end
  local showResourceMain = GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen")
  if showResourceMain then
    return false
  end
  local inPlayView = GetInst("SceneEditorUIDataCenter"):GetInPlayView()
  if inPlayView then
    return false
  end
  return true
end

function SceneEditorMainframeCtrl:developCenterClick(obj, context)
  self.msgHandler:dispatcher(SceneEditorUIDef.common.open_developer_center)
end

function SceneEditorMainframeCtrl:gunMagazineClick(obj, context)
  local itemid = CurMainPlayer:getCurToolID()
  if itemid == ITEM_PAINTTANK then
    PaintChangeBtn_OnClick()
  else
    AccChangeMagazineCallBtn_OnClick()
  end
end

function SceneEditorMainframeCtrl:MusicPlayModeClick()
  if CurMainPlayer:isDead() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") then
    return
  end
  if g_MusicItemLogical:getIsMusicState() then
    return
  end
  local isShow = GetInst("MiniUIManager"):IsShown("StarStationInfoFrameAutoGen")
  if CurMainPlayer and CurMainPlayer:isShapeShift() then
    ShowGameTips(GetS(130026))
    return
  end
  local ride = CurMainPlayer:getRidingHorse()
  if ride or isShow then
    ShowGameTips(GetS(130025))
    return
  end
  local curShortcutIndex = ShortCut_SelectedIndex
  if CurMainPlayer then
    curShortcutIndex = CurMainPlayer:getCurShortcut()
  end
  local itemId = ClientBackpack:getGridItem(ClientBackpack:getShortcutStartIndex() + curShortcutIndex)
  if GetInst("MiniUIManager"):IsShown("main_player_free") then
    GetInst("MiniUIManager"):CloseUI("main_player_freeAutoGen")
  end
  if 0 < itemId then
    local itemDef = ItemDefCsv:get(itemId)
    if itemDef.Type == ITEM_TYPE_MUSIC then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):OpenUI("main_player_free", "miniui/miniworld/music_roleplay", "main_player_freeAutoGen", {id = itemId})
      CurMainPlayer:setViewMode(2)
      if CurWorld then
        if CurWorld:isRemoteMode() then
          standReportEvent("1001", "MINI_TOOL_BAR", "EnterFreePlay", "click")
        else
          standReportEvent("1003", "MINI_TOOL_BAR", "EnterFreePlay", "click")
        end
      end
    end
  end
end

function SceneEditorMainframeCtrl:MusicPreinstallClick()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/music_roleplay",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("main_songbook", "miniui/miniworld/music_roleplay", "main_songbookAutoGen", {
    callback = function()
      self.view:UgcMusicItemSelected()
    end
  })
  if CurWorld then
    if CurWorld:isRemoteMode() then
      standReportEvent("1001", "MINI_TOOL_BAR", "EnterMusicLibrary", "click")
    else
      standReportEvent("1003", "MINI_TOOL_BAR", "EnterMusicLibrary", "click")
    end
  end
end

function SceneEditorMainframeCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.cmd.updata_num] = function(eventName, param)
      self.view:UpdateCmdLeftNum(param)
      local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
      msgHandler:dispatcher(SceneTreeDefine.common.updata_num, param)
    end,
    [SceneEditorUIDef.common.set_gun_magazine] = function(eventName, param)
      self.view:UgcSetGunMagazine(param)
    end,
    [SceneEditorUIDef.common.music_item_selected] = function(eventName, param)
      self.view:UgcMusicItemSelected()
    end,
    [SceneEditorUIDef.common.mainframe_revoke_touchbegin] = function(eventName, param)
      self:RevokeClick()
      if not self:HasCmdScheduler() then
        self._backTouchScheduler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(self, self.RevokeClick))
      end
      GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_FUNCTIONBUTTON", "Undo", "click")
    end,
    [SceneEditorUIDef.common.mainframe_revoke_touchend] = function(eventName, param)
      self:CloseScheduler("_backTouchScheduler")
    end,
    [SceneEditorUIDef.common.mainframe_recovery_touchbegin] = function(eventName, param)
      self:RecoveryClick()
      if not self:HasCmdScheduler() then
        self._forwardSchedyler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(self, self.RecoveryClick))
      end
      GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_FUNCTIONBUTTON", "Redo", "click")
    end,
    [SceneEditorUIDef.common.mainframe_recovery_touchend] = function(eventName, param)
      self:CloseScheduler("_forwardSchedyler")
    end,
    [SceneEditorUIDef.common.switch_scene_ugc_mode] = function(eventName, param)
      self.view:RefreshMode(param)
      self:CloseScheduler("_KeyCodeZTouchScheduler")
      self:CloseScheduler("_keyCodeYTouchScheduler")
      self:CloseScheduler("_backTouchScheduler")
      self:CloseScheduler("_forwardSchedyler")
    end,
    [SceneEditorUIDef.common.sidebar_select_typeid] = function(eventName, param)
      local bShow = false
      if param.type == SceneEditorUIDef.FUNCTION_BTN.REGION or param.type == SceneEditorUIDef.FUNCTION_BTN.DELETE then
        bShow = true
      end
      self.view:SetRevokeBtnVisible(bShow)
    end,
    [SceneEditorUIDef.common.sidebar_set_tabid_disable] = function(eventName, param)
      GetInst("SceneEditorUIDataCenter"):SetTabDisable(param)
      self.view:RefreshTabDisable(param)
    end,
    [SceneEditorUIDef.common.mainframe_revoke_changed] = function(eventName, param)
      self.view:SetRevokeBtnEnabled(param)
    end,
    [SceneEditorUIDef.common.maintoolbtns_refresh_open_status] = function(eventName, param)
      self.view:ChangeArrowScale(param)
    end,
    [SceneEditorUIDef.common.mainframe_show_gesture] = function(eventName, param)
      self.view:ShowGesture(param)
    end,
    [SceneEditorUIDef.common.mainframe_hide_gesture] = function(eventName, param)
      self.view:HideGesture()
    end,
    [SceneEditorUIDef.common.open_model_introduction] = function(eventName, param)
    end,
    [SceneEditorUIDef.common.enter_objplace_mode] = function(eventName, param)
      self.view:EnterObjPlaceMode(param)
    end,
    [SceneEditorUIDef.common.quit_objplace_mode] = function(eventName, param)
      self.view:QuitObjPlaceMode(param)
    end,
    [SceneEditorUIDef.common.quit_objSelect_mode] = function(eventName, param)
      self.view:QuiteObjSelectMode()
    end,
    [SceneEditorUIDef.common.back_action_call] = function(eventName, param)
      self:BackActionCall()
    end,
    [SceneEditorUIDef.common.switch_game_type] = function(eventName, param)
      param = param or {}
      self:ChangeGameType(param.gameType, param.isKeyDown)
    end,
    [SceneEditorUIDef.common.open_game_setting] = function(eventName, param)
      self.view.editorToolComponents:OnPlaywayBtnClick()
    end,
    [SceneEditorUIDef.common.open_teach_msg] = function(eventName, param)
      self.view.editorToolComponents:OpenTeachingList()
    end,
    [SceneEditorUIDef.common.enter_scenetree_mode] = function(eventName, param)
      self.view:EnterSceneTreeMode(param)
    end,
    [SceneEditorUIDef.common.Notify_Property_Change] = function(eventName, param)
      if not self:IsDevelopMode() then
        return
      end
      if UGCModeMgr:GetToolType() ~= UGCTOOLTYPE_SELECTSINGLE then
        return
      end
      if type(param) ~= "table" then
        return
      end
      if param.componentId == "ActionGroup" and param.propertyId == "center" then
        local pos = Rainbow.Vector3f(param.value.x, param.value.y, param.value.z)
        GetInst("SceneTreeInterface"):ShowMoveOperateCoord(param.objId, pos)
      elseif param.componentId == "ActionGroup" and param.propertyId == "actionArray" then
        if type(param.arrayIdx) ~= "number" then
          return
        end
        local arrayIdx = param.arrayIdx
        local actionType = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "actionType")
        if type(actionType) ~= "number" then
          return
        end
        if param.itemKey == "actionType" then
          GetInst("SceneTreeInterface"):ExitEntityOperatePreview()
        end
        if Mini.Action.ActionType.Line == actionType then
          if param.itemKey ~= "relativeType" and param.itemKey ~= "runTime" and param.itemKey ~= "speedX" and param.itemKey ~= "speedY" and param.itemKey ~= "speedZ" and param.itemKey ~= "actionType" then
            return
          end
          local key = "runTime"
          local runTimeValue = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, key)
          key = "relativeType"
          local relativeTypeValue = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, key)
          key = "speedX"
          local speedXValue = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, key)
          key = "speedY"
          local speedYValue = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, key)
          key = "speedZ"
          local speedZValue = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, key)
          if not (runTimeValue and speedXValue and speedYValue) or not speedZValue then
            return
          end
          local offsetX = speedXValue * runTimeValue
          local offsetY = speedYValue * runTimeValue
          local offsetZ = speedZValue * runTimeValue
          local offset = Rainbow.Vector3f(offsetX, offsetY, offsetZ)
          local extraData = string.format("%d,%d", Mini.Action.ActionType.Line, arrayIdx)
          local isUseWorldPos = relativeTypeValue == Mini.Action.RelativeType.World
          if param.itemKey == "actionType" then
            GetInst("SceneTreeInterface"):CreateTransparentActor(param.objId, offset, extraData, "", isUseWorldPos)
          else
            GetInst("SceneTreeInterface"):UpdateTransparentActor(param.objId, offset, extraData, "", isUseWorldPos)
          end
        elseif Mini.Action.ActionType.Circle == actionType or Mini.Action.ActionType.Pendulum == actionType then
          if param.itemKey ~= "relativeType" and param.itemKey ~= "angleX" and param.itemKey ~= "angleY" and param.itemKey ~= "angleZ" and param.itemKey ~= "actionType" then
            return
          end
          local angleXValue = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "angleX")
          local angleYValue = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "angleY")
          local angleZValue = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "angleZ")
          local runTime = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "runTime")
          local centerValue = GetInst("SceneTreeInterface"):GetSceneNodeValue("ActionGroup", "center")
          local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "relativeType")
          local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
          if type(centerValue) ~= "table" or type(angleXValue) ~= "number" or type(angleYValue) ~= "number" or type(angleZValue) ~= "number" then
            return
          end
          local indicatorType = 1
          if math.abs(angleXValue) < 0.01 and math.abs(angleYValue) < 0.01 and math.abs(angleZValue) < 0.01 then
            GetInst("SceneTreeInterface"):HideActionIndicator(indicatorType)
            return
          end
          local rotation = Rainbow.Vector3f(angleXValue, angleYValue, angleZValue)
          local offset = Rainbow.Vector3f(centerValue.x, centerValue.y, centerValue.z)
          if Mini.Action.ActionType.Circle == actionType then
            GetInst("SceneTreeInterface"):ShowActionIndicator(param.objId, indicatorType, offset, rotation, runTime, isUseWorldPos)
          elseif Mini.Action.ActionType.Pendulum == actionType then
            GetInst("SceneTreeInterface"):ShowActionIndicator(param.objId, indicatorType, offset, rotation, runTime, isUseWorldPos)
          end
        elseif Mini.Action.ActionType.Path == actionType then
          local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "relativeType")
          local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
          local paths = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "paths")
          if #paths == 0 then
            GetInst("SceneTreeInterface"):HideMoveOperateCoord()
            return
          end
          local lastPathsOffset = Rainbow.Vector3f(0, 0, 0)
          for index, path in ipairs(paths or {}) do
            local pathValue = path:GetValue()
            if pathValue and type(pathValue.pos) == "table" then
              local time = pathValue.time
              local pos = pathValue.pos
              local displayName = pathValue.displayName
              local offset = Rainbow.Vector3f(lastPathsOffset.x, lastPathsOffset.y, lastPathsOffset.z)
              if type(pos.x) == "number" then
                offset.x = offset.x + pos.x
              end
              if type(pos.y) == "number" then
                offset.y = offset.y + pos.y
              end
              if type(pos.z) == "number" then
                offset.z = offset.z + pos.z
              end
              local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, index)
              if param.itemKey == "actionType" then
                GetInst("SceneTreeInterface"):CreateTransparentActor(param.objId, offset, extraData, displayName, isUseWorldPos)
              else
                GetInst("SceneTreeInterface"):UpdateTransparentActor(param.objId, offset, extraData, displayName, isUseWorldPos)
              end
              lastPathsOffset = offset
            end
          end
        end
      elseif param.componentId == "Physics" then
        GetInst("SceneTreeInterface"):UpdateCollisionWireframe(param.objId, param.componentId, param.propertyId, param.value)
      end
    end
  }
  return switch
end

function SceneEditorMainframeCtrl:GetTabId()
  return GetInst("SceneEditorUIDataCenter"):GetTabId()
end

function SceneEditorMainframeCtrl:IsDevelopMode()
  local mode = GetInst("SceneEditorUIDataCenter"):GetMode()
  return UGCGAMETYPE_HIGH == mode
end

function SceneEditorMainframeCtrl:QuiteMode()
  if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
    self.view:QuitObjPlaceMode()
  elseif GetInst("SceneEditorUIDataCenter"):GetIsObjSelectMode() then
    self.view:QuiteObjSelectMode()
  end
end

function SceneEditorMainframeCtrl:OnSwitchBtnDown(forceMode)
  local isCameraTestMode = CurWorld:getCameraEditState() == CAMERA_EDIT_STATE_TEST
  if not forceMode and isCameraTestMode then
    return false
  end
  local sceneShotFrameCtrl = GetInst("MiniUIManager"):GetCtrl("SceneShotFrameCtrl")
  if not forceMode and sceneShotFrameCtrl and sceneShotFrameCtrl:IsVisible() then
    return false
  end
  if forceMode and GetInst("SceneEditorUIDataCenter"):GetMode() == forceMode then
    return false
  end
  GetInst("SceneEditorUIDataCenter"):SwitchMode()
  if UGCModeMgr and UGCModeMgr.GetGameType then
    local curGameType = UGCModeMgr:GetGameType()
    if IsUGCEditMode() then
      if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
        CurMainPlayer:changeMoveFlag(0, true)
      else
        CurMainPlayer:setFlying(true)
      end
    end
  end
  GetInst("UGCCommon"):RefreshEditUI()
  local mode = GetInst("SceneEditorUIDataCenter"):GetMode()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_scene_ugc_mode, mode)
  return true
end

function SceneEditorMainframeCtrl:ChangeGameType(forceType, isKeyDown)
  local curGameType = GetInst("SceneEditorUIDataCenter"):GetGameType()
  local newType = forceType or curGameType + 1
  print("[UGCCommon:EnterUGCWorld] ChangeGameType to", newType)
  if newType > SceneEditorUIDef.GAME_TYPE.OBJECT then
    newType = SceneEditorUIDef.GAME_TYPE.CREATE
  end
  if newType == curGameType then
    return
  end
  local modeCfg = {
    [SceneEditorUIDef.GAME_TYPE.CREATE] = UGCGAMETYPE_BUILD,
    [SceneEditorUIDef.GAME_TYPE.BUILD] = UGCGAMETYPE_HIGH,
    [SceneEditorUIDef.GAME_TYPE.OBJECT] = UGCGAMETYPE_HIGH
  }
  local oldMode = GetInst("SceneEditorUIDataCenter"):GetMode() or modeCfg[curGameType]
  local newMode = modeCfg[newType]
  GetInst("SceneEditorUIDataCenter"):SetGameType(newType)
  if newMode ~= oldMode then
    if newMode == UGCGAMETYPE_HIGH and GetInst("UgcMsgHandler") then
      GetInst("UgcMsgHandler"):GetToolsBar():dispatcher(SceneEditorUIDef.common.hide_autoaiming)
    end
    if not self:OnSwitchBtnDown(newMode) then
      GetInst("SceneEditorUIDataCenter"):SetGameType(curGameType)
      return
    end
  end
  if isKeyDown then
    self.view.editorToolComponents:ShowToolFrame(true)
    self.view.editorToolComponents:ReportClickEvent(newType)
    GetInst("SceneEditorUIDataCenter"):SetInPlayView(false)
  end
  self.view:ChangeGameType()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type_ok, newType)
  print("[UGCCommon:EnterUGCWorld] ChangeGameType end ", newType)
  return true
end

function SceneEditorMainframeCtrl:BackActionCall()
  local dataCenter = GetInst("SceneEditorUIDataCenter")
  local objPlace = dataCenter:GetIsInObjPlaceMode()
  local objSelect = dataCenter:GetIsObjSelectMode()
  local inPlayView = dataCenter:GetInPlayView()
  local sceneTree = dataCenter:GetIsSceneTreeMode()
  if objPlace then
    self.view:QuitObjPlaceMode()
    return true
  elseif objSelect then
    self.view:QuiteObjSelectMode()
    return true
  elseif inPlayView then
    self.view.editorToolComponents:BackActionCall()
    return true
  elseif sceneTree then
    self.view:QuitSceneTreeMode()
    return true
  else
    return self.view.editorToolComponents:BackActionCall()
  end
  return false
end

function SceneEditorMainframeCtrl:ShortKeyForConformity(keyCode)
  local uiDataCenter = GetInst("SceneEditorUIDataCenter")
  if not uiDataCenter then
    return
  end
  local gametype = uiDataCenter:GetGameType()
  if not IsUGCEditing() or UGCModeMgr:GetGameType() ~= UGCGAMETYPE_HIGH or gametype ~= SceneEditorUIDef.GAME_TYPE.BUILD then
    return
  end
  local miniuiManager = GetInst("MiniUIManager")
  if not miniuiManager then
    return
  end
  if not miniuiManager:IsShown("SceneEditorToolConformityAutoGen") then
    return
  end
  local conformityCtrl = miniuiManager:GetCtrl("SceneEditorToolConformity")
  if not conformityCtrl then
    return
  end
  local curSelectIndex = conformityCtrl:GetRadioControlSeletedIndex()
  if keyCode == InputKeyCode.SDLK_1 then
    if curSelectIndex == 0 then
      return
    end
    conformityCtrl:SetRadioControlSeletedIndex(0)
    conformityCtrl:FillClick()
  elseif keyCode == InputKeyCode.SDLK_2 then
    if curSelectIndex == 1 then
      return
    end
    conformityCtrl:SetRadioControlSeletedIndex(1)
    conformityCtrl:DeleteClick()
  elseif keyCode == InputKeyCode.SDLK_3 then
    if curSelectIndex == 2 then
      return
    end
    conformityCtrl:SetRadioControlSeletedIndex(2)
    conformityCtrl:ReplaceClick()
  elseif keyCode == InputKeyCode.SDLK_4 then
    if curSelectIndex == 3 then
      return
    end
    conformityCtrl:SetRadioControlSeletedIndex(3)
    conformityCtrl:AreaClick()
  end
end

function SceneEditorMainframeCtrl:CloseCharacterAction()
  if GetInst("actionExpressionManager"):IsOpenNew() then
    if GetInst("MiniUIManager"):IsShown("actionExpression") then
      GetInst("actionExpressionManager"):CloseActionExpression()
    end
  elseif getglobal("CharacterActionFrame"):IsShown() then
    if getglobal("ActionLibraryFrame"):IsShown() then
      getglobal("ActionLibraryFrame"):Hide()
    end
    getglobal("CharacterActionFrame"):Hide()
  end
end
