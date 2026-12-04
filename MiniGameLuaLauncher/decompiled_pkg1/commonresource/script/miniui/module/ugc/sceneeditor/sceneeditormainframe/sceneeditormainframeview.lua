local SceneEditorMainframeView = Class("SceneEditorMainframeView", ClassList.UIBaseView)

function SceneEditorMainframeView:Create(param)
  return ClassList.SceneEditorMainframeView.new(param)
end

function SceneEditorMainframeView:Init(param)
  self.super:Init(param)
end

function SceneEditorMainframeView:InitView(ctrl)
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(2)
  self.ctrl = ctrl
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.modeController = self.root:getController("mode")
  self.widgets.buttonSwitch = self.root:getChild("buttonSwitch")
  self.widgets.btnPlaceObjBack = self.root:getChild("btnPlaceObjBack")
  self.widgets.btnPlaceObjBack:setVisible(false)
  self.widgets.questionBtn = self.root:getChild("questionBtn")
  if not self.gestureComponents then
    self.gestureComponents = ClassList.SceneEditorMainframeGestureNode.new()
    self.gestureComponents:Refresh()
  end
  self.widgets.editorToolFrame = self.root:getChild("editorToolFrame")
  if self.widgets.editorToolFrame then
    self.widgets.editorToolFrame:setVisible(true)
    if not self.editorToolComponents then
      self.editorToolComponents = ClassList.SceneEditorMainFrameToolNode.new({
        root = self.widgets.editorToolFrame
      })
      self.editorToolComponents:Refresh()
    end
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRevoke, UIEventType_TouchBegin, function(obj, context)
    if not GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_touchbegin)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRevoke, UIEventType_TouchEnd, function(obj, context)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_touchend)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRecovery, UIEventType_TouchBegin, function(obj, context)
    if not GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_recovery_touchbegin)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRecovery, UIEventType_TouchEnd, function(obj, context)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_recovery_touchend)
  end)
  self:SetRevokeBtnEnabled({back = 0, forward = 0})
  local curMode = GetInst("SceneEditorUIDataCenter"):GetMode()
  self:RefreshMode(curMode)
  GetInst("UGCCommon"):RefreshEditUI()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.questionBtn, UIEventType_Click, function(obj, context)
    self:OpenTeachingList()
  end, false)
  GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_SCENE", "-", "view")
end

function SceneEditorMainframeView:Reset()
  if self.widgets.buttonSwitch and self.buttonSwitchKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.buttonSwitch, self.buttonSwitchKey)
  end
  if self.gestureComponents then
    self.gestureComponents:Reset()
  end
end

function SceneEditorMainframeView:Refresh()
  local visible = false
  if AccountManager and AccountManager:getMultiPlayer() > 0 then
    visible = true
  end
  self.widgets.runModel:setVisible(not visible)
  self.widgets.questionBtn:setVisible(false)
  self.widgets.chatBtn:setVisible(false)
  self.widgets.buttonSwitch:setVisible(false)
  if self.widgets.editorToolFrame then
    self.widgets.editorToolFrame:setVisible(not visible)
  end
  local curMode = GetInst("SceneEditorUIDataCenter"):GetMode()
  self:RefreshMode(curMode)
  UIEditorDef:ResumeUI()
end

function SceneEditorMainframeView:RefreshMode(curMode)
  if curMode == UGCGAMETYPE_BUILD then
    self.modeController:setSelectedIndex(0)
    if GetInst("MiniUIManager"):IsShown("ResourceSidebarAutoGen") then
      GetInst("MiniUIManager"):HideUI("ResourceSidebarAutoGen")
    end
    getglobal("PlayShortcut"):Hide()
    getglobal("PlayMainFrameBackpack"):Hide()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_resource_shortcut)
    self.widgets.button_setting:setVisible(false)
    self:SetRevokeBtnVisible(false)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.rockerbtn_changed_type, SceneEditorUIDef.ROCKER_POS_TYPE.DEFAULT)
    SceneEditorHideCenterTip()
    getglobal("PcGuideKeySightMode"):Hide()
    GetInst("SceneEditorUIDataCenter"):IntoUGCScene(1)
    if self.widgets.questionBtn and self.widgets.buttonSwitch then
      local bsPos = self.widgets.buttonSwitch:getPosition()
      local bsSize = self.widgets.buttonSwitch:getSize()
      self.widgets.questionBtn:setPosition(bsPos.x + bsSize.width + 24, bsPos.y)
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame)
    end
  elseif curMode == UGCGAMETYPE_HIGH then
    if CurMainPlayer then
      CurMainPlayer:dismountActor()
      if CurMainPlayer:getPCControl() and CurMainPlayer:getPCControl().showUseBtn then
        CurMainPlayer:getPCControl():showUseBtn(false)
      end
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.rockerbtn_changed_type, SceneEditorUIDef.ROCKER_POS_TYPE.MODE_HIGH)
    self.modeController:setSelectedIndex(1)
    if not GetInst("MiniUIManager"):IsShown("ResourceSidebarAutoGen") then
      GetInst("MiniUIManager"):OpenUI("ResourceSidebar", "miniui/miniworld/ugc_resourcesidebar", "ResourceSidebarAutoGen", {disableOperateUI = true})
    else
      GetInst("MiniUIManager"):ShowUI("ResourceSidebarAutoGen")
    end
    getglobal("PlayShortcut"):Hide()
    getglobal("PlayMainFrameBackpack"):Hide()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_shortcut)
    self.widgets.button_playmode:setVisible(false)
    self.widgets.button_preinstall:setVisible(false)
    if self.widgets.questionBtn and self.widgets.buttonSwitch then
      local bsPos = self.widgets.buttonSwitch:getPosition()
      local bsSize = self.widgets.buttonSwitch:getSize()
      self.widgets.questionBtn:setPosition(bsPos.x + bsSize.width + 24, bsPos.y)
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame)
      GetInst("UGCCommon"):SendTeachingCourseMsg(20001)
    end
    self.gestureComponents:Refresh()
    GetInst("SceneEditorUIDataCenter"):IntoUGCScene(2)
    if GetInst("SceneEditorUIDataCenter"):IsVisualEnterHigh() then
      UGCToolConfimityVisible(false)
    else
      UGCToolConfimityVisible(true)
    end
  end
  getglobal("ChatContentFrame"):Hide()
  if GetClientInfo():isMobile() then
    CurMainPlayer:setUIHide(false)
  end
end

function SceneEditorMainframeView:UpdateCmdLeftNum(param)
  local back = param.back or 0
  local forward = param.forward or 0
  if AccountManager and 0 < AccountManager:getMultiPlayer() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_changed, {back = 0, forward = 0})
  elseif back == 0 and forward == 0 then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_changed, param)
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_changed, param)
  end
end

function SceneEditorMainframeView:UgcSetGunMagazine(param)
  local currentCount = param.currentCount or 0
  local maxCount = param.maxCount or 0
  local selectColor = CurMainPlayer:getSelectedColor() or -1
  if currentCount == -1 then
    self:UgcUpdatePaintChangeBtn()
  else
    local tips = self.widgets.button_gunmagazine:getChild("text_tip")
    local background = self.widgets.button_gunmagazine:getChild("img_backgroud")
    local selection = self.widgets.button_gunmagazine:getChild("img_color")
    if CurMainPlayer:getCurToolID() == ITEM_COLORED_GUN or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG_SMALL then
      if selectColor == -1 then
        tips:setColor({
          r = 255,
          g = 255,
          b = 255
        })
        selection:setURL("ui://ugc_sceneeditor/icon_colour_c")
        selection:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      else
        local r, g, b
        b = selectColor % 256
        g = selectColor / 256 % 256
        r = selectColor / 65536 % 256
        tips:setColor({
          r = r,
          g = g,
          b = b
        })
        selection:setURL("ui://ugc_sceneeditor/icon_colour")
        selection:setColor({
          r = r,
          g = g,
          b = b
        })
      end
      selection:setVisible(true)
      background:setURL("ui://ugc_sceneeditor/icon_colour")
      tips:setText(GetS(6034))
    else
      selection:setVisible(false)
      background:setURL("ui://ugc_sceneeditor/icon_bullet")
      tips:setColor({
        r = 255,
        g = 255,
        b = 255
      })
      tips:setText(currentCount .. "/" .. maxCount)
    end
    self.widgets.button_gunmagazine:setVisible(true)
  end
end

function SceneEditorMainframeView:UgcUpdatePaintChangeBtn()
  if CurMainPlayer:getCurToolID() == ITEM_PAINTTANK then
    local tips = self.widgets.button_gunmagazine:getChild("text_tip")
    local background = self.widgets.button_gunmagazine:getChild("img_backgroud")
    local icon = self.widgets.button_gunmagazine:getChild("img_color")
    tips:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    tips:setText(GetS(30612))
    background:setURL("ui://ugc_sceneeditor/icon_colour")
    local spray_id = getglobal("PaintChangeFrame"):GetClientUserData(0)
    if spray_id and 0 < spray_id then
      local curPaintItem
      local data = GetInst("ShopPaintDataManager"):GetOwnedShopSprayPaintTbl()
      for k, v in pairs(data) do
        if v.spray_id == spray_id then
          curPaintItem = v
          break
        end
      end
      if SprayPaintMgr and CurMainPlayer and curPaintItem then
        SprayPaintMgr:setSprayPaintId(CurMainPlayer:getUin(), curPaintItem.spray_id)
        MiniuiSetItemIcon(curPaintItem.item_id, icon)
        icon:setVisible(true)
      else
        icon:setVisible(false)
      end
    else
      icon:setVisible(false)
    end
    self.widgets.button_gunmagazine:setVisible(true)
  else
    self.widgets.button_gunmagazine:setVisible(false)
  end
end

function SceneEditorMainframeView:UgcMusicItemSelected()
  local button_playmode = self.widgets.button_playmode
  local button_preinstall = self.widgets.button_preinstall
  button_playmode:setVisible(false)
  button_preinstall:setVisible(false)
  local itemId = CurMainPlayer:getCurToolID()
  local main_player_free = GetInst("MiniUIManager"):GetUI("main_player_freeAutoGen")
  if main_player_free then
    GetInst("MiniUIManager"):CloseUI("main_player_freeAutoGen")
  end
  if 0 < itemId then
    local itemDef = ItemDefCsv:get(itemId)
    if itemDef.Type == ITEM_TYPE_MUSIC and GetInst("songBookDataManager") then
      if ClientCurGame:isInGame() and 0 < AccountManager:getMultiPlayer() then
        if GetInst("songBookDataManager"):checkSystemIsOpen() then
          button_playmode:setVisible(true)
        end
      else
        button_playmode:setVisible(true)
      end
      button_preinstall:setVisible(true)
      local data = GetInst("songBookDataManager"):getCurData()
      if data then
        local nameStr = DefMgr:filterString(data.name)
        local text_tip = button_preinstall:getChild("text_tip")
        if text_tip then
          text_tip:setText(nameStr)
        end
      end
    end
  end
end

function SceneEditorMainframeView:OnToolModeChanged(mode)
end

function SceneEditorMainframeView:RefreshTabDisable(disable)
  if self.widgets.buttonSwitch then
    self.widgets.buttonSwitch:setTouchable(not disable)
    self.widgets.buttonSwitch:setAlpha(disable and 0.5 or 1)
  end
end

function SceneEditorMainframeView:OnSelectTab(selectedIndex)
end

function SceneEditorMainframeView:SetRevokeBtnEnabled(param)
  if self.widgets.buttonRevoke then
    self.widgets.buttonRevoke:setAlpha(param.back == 0 and 0.5 or 1)
  end
  if self.widgets.buttonRecovery then
    self.widgets.buttonRecovery:setAlpha(param.forward == 0 and 0.5 or 1)
  end
end

function SceneEditorMainframeView:SetRevokeBtnVisible(v)
  if self.widgets.buttonRevoke then
    self.widgets.buttonRevoke:setVisible(v)
  end
  if self.widgets.buttonRecovery then
    self.widgets.buttonRecovery:setVisible(v)
  end
end

function SceneEditorMainframeView:ChangeArrowScale(bShrink)
end

function SceneEditorMainframeView:ShowGesture(type)
  if self.gestureComponents then
    if type == SceneEditorUIDef.GESTURE.BUILD then
      self.gestureComponents:ShowBuildGesture()
    elseif type == SceneEditorUIDef.GESTURE.DELETE then
      self.gestureComponents:ShowDeleteGesture()
    elseif type == SceneEditorUIDef.GESTURE.TUBES then
      self.gestureComponents:ShowTubesGesture()
    elseif type == SceneEditorUIDef.GESTURE.TOOLPOINT then
      self.gestureComponents:ShowToolPointGesture()
    elseif type == SceneEditorUIDef.GESTURE.TOOLLINE then
      self.gestureComponents:ShowToolLineGesture()
    elseif type == SceneEditorUIDef.GESTURE.TOOLPLANE then
      self.gestureComponents:ShowToolPlaneGesture()
    elseif type == SceneEditorUIDef.GESTURE.TOOLCUBE then
      self.gestureComponents:ShowToolCubeGesture()
    elseif type == SceneEditorUIDef.GESTURE.TOOLSHERE then
      self.gestureComponents:ShowToolSphereGesture()
    elseif type == SceneEditorUIDef.GESTURE.TOOLCYLINDER then
      self.gestureComponents:ShowToolCylinderGesture()
    elseif type == SceneEditorUIDef.GESTURE.TOOLSLOPE then
      self.gestureComponents:ShowToolSlopeGesture()
    elseif type == SceneEditorUIDef.GESTURE.AREA then
      self.gestureComponents:ShowAreaGesture()
    elseif type == SceneEditorUIDef.GESTURE.OBJAREA then
      self.gestureComponents:ShowObjAreaGesture()
    elseif type == SceneEditorUIDef.GESTURE.OBJPOSITION then
      self.gestureComponents:ShowObjPositionGesture()
    elseif type == SceneEditorUIDef.GESTURE.OBJCREATURE then
      self.gestureComponents:ShowObjCreatureGesture()
    end
  end
end

function SceneEditorMainframeView:HideGesture()
  if self.gestureComponents then
    self.gestureComponents:HideGesture()
  end
end

function SceneEditorMainframeView:GetQuestionBtnAndParent()
  if self.widgets.editorToolFrame:isVisible() then
    if self.editorToolComponents then
      return self.editorToolComponents:GetHelpBtnAndParent()
    end
  else
    return self.root, self.widgets.questionBtn
  end
end

function SceneEditorMainframeView:OpenTeachingList()
  if not GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
    self:ShowTeachingMessage(false)
  else
    local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
    if teachingCtrl then
      if teachingCtrl:GetOnShowMessageType() ~= TeachingDef.message_type.page then
        teachingCtrl:CloseTeachingUI()
        self:ShowTeachingMessage(true)
      else
        teachingCtrl:HideMessageFrame()
      end
    end
  end
end

function SceneEditorMainframeView:ShowTeachingMessage(isShowTips)
  local frameParam = {}
  frameParam.strata = FS_MEDIUM
  frameParam.level = 13
  frameParam.disableOperateUI = true
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_teaching"
  })
  GetInst("MiniUIManager"):OpenUI("teachingmessage", "miniui/miniworld/ugc_teaching", "TeachingMessageAutoGen", frameParam)
  local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
  if teachingCtrl and self.widgets.questionBtn then
    local pos = self.widgets.questionBtn:getPosition()
    local worldPos = self.root:localToGlobal(pos)
    local size = self.widgets.questionBtn:getSize()
    teachingCtrl:SetMessageFramePos(worldPos.x + size.width + 4, worldPos.y - 8)
    teachingCtrl:ShowMessagePage(isShowTips)
  end
end

function SceneEditorMainframeView:EnterObjPlaceMode(params)
  if UGCModeMgr:GetToolType() ~= UGCTOOLTYPE_SELECTSINGLE then
    ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_SELECTSINGLE)
  end
  GetInst("SceneEditorUIDataCenter"):SetSpecialMode(params)
  self.widgets.runModel:setVisible(false)
  self:ShowBackBtn()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_enter_objplace_mode, params)
  SceneEditorShowCenterTip(GetS(300358), false, nil, true)
end

function SceneEditorMainframeView:QuitObjPlaceMode(params)
  GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.NONE)
  local param = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
  if param then
    if param.from == SceneEditorUIDef.PLAY_OBJMODE_FROM.OBJLIST_NORMAL then
      self.widgets.runModel:setVisible(true)
      self.editorToolComponents:ShowToolFrame()
      GetInst("SceneEditorUIDataCenter"):SetSpecialMode(nil)
      GetInst("SceneEditorUIDataCenter"):SetTabId(SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type_ok)
      if params and params.type and params.uuid then
        ClientGameMgr:getCurGame():SetCurSelectTriggerObj(params.type, params.uuid)
      end
    elseif param.from == SceneEditorUIDef.PLAY_OBJMODE_FROM.OBJLIST_SELECT then
      if param.callback then
        param.callback()
      end
      self:EnterObjSelectMode(GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams(), true)
    elseif param.from == SceneEditorUIDef.PLAY_OBJMODE_FROM.OBJLIST_SCENETREE then
      GetInst("SceneEditorUIDataCenter"):SetSpecialMode(nil)
      GetInst("SceneEditorUIDataCenter"):SetTabId(SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type_ok)
      local specialParam = {
        mode = SceneEditorUIDef.EDIT_MODE.SCENE_TREE
      }
      self:EnterSceneTreeMode(specialParam)
      if param.callback then
        param.callback(params and params.uuid)
      end
      if params and params.type and params.uuid then
        ClientGameMgr:getCurGame():SetCurSelectTriggerObj(params.type, params.uuid)
      end
    end
  else
    GetInst("SceneEditorUIDataCenter"):SetSpecialMode(nil)
    GetInst("SceneEditorUIDataCenter"):SetTabId(SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type_ok)
  end
end

function SceneEditorMainframeView:EnterSceneTreeMode(params)
  GetInst("SceneEditorUIDataCenter"):SetSpecialMode(params)
  self.widgets.runModel:setVisible(false)
  self:ShowBackBtn()
end

function SceneEditorMainframeView:QuitSceneTreeMode()
  threadpool:work(function()
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Close_ColorInput_View)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Close_Selector_View)
    if GetInst("SceneTreeInterface"):GetWaitAddNode() then
      msgHandler:dispatcher(SceneTreeDefine.common.back_from_create_frame)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.return_scenetree_mode)
      GetInst("SceneTreeInterface"):SetWaitAddNode(nil)
      return
    end
    local SceneProjectMgr = GetInst("SceneProjectMgr")
    local proj = SceneProjectMgr:GetCurProject()
    if GetInst("SceneTreeInterface"):IsScenePrefab(proj) then
      local prefabRoot = proj:GetRoot()
      if not prefabRoot then
        SceneProjectMgr:DeleteCurProject()
      elseif proj.SnapShot then
        proj:SnapShot()
        threadpool:wait(0.1)
      end
      if prefabRoot and prefabRoot.GetInstanceObj then
        local instanceObj = prefabRoot:GetInstanceObj()
        if instanceObj then
          instanceObj:Destroy()
        end
      end
      GetInst("SceneEditorCmdManager"):OnLeavePrefabEditScene()
      SceneEditorShowCenterTip(GetS(300574), false, nil, true)
    end
    if CurWorld and type(CurWorld.getOWID) == "function" and SceneProjectMgr and type(SceneProjectMgr.OpenMapDefaultProject) == "function" then
      SceneProjectMgr:OpenMapDefaultProject(CurWorld:getOWID())
    end
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(0, 0)
    local isPrefabScene = UGCModeMgr:IsPrefabEditScene()
    if isPrefabScene and GetInst("SceneTreeInterface"):IsClickAddEnterPrefabScene() then
      GetInst("ResourceLibDataManager"):SetReloadResourceDataState(true)
      GetInst("ResourceLibDataManager"):ReloadSidebarData()
    end
    local sceneEditorInterface = GetInst("SceneTreeInterface")
    if sceneEditorInterface and type(sceneEditorInterface.DestoryPrefabEditScene) == "function" then
      sceneEditorInterface:DestoryPrefabEditScene()
    end
    local flag
    local gameType = GetInst("SceneEditorUIDataCenter"):GetToolTypeBeforeEditorPrefab()
    if gameType then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, {gameType = gameType, isKeyDown = true})
      GetInst("SceneEditorUIDataCenter"):SetToolTypeBeforeEditorPrefab(nil)
      flag = GetInst("SceneEditorUIDataCenter"):GetShowResourceBagAfterEditorPrefab()
      GetInst("SceneEditorUIDataCenter"):SetShowResourceBagAfterEditorPrefab(nil)
      if flag then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool)
        SceneEditorUIInterface:HideBagByModel()
      end
    end
    self.widgets.runModel:setVisible(true)
    self.editorToolComponents:ShowToolFrame()
    self.editorToolComponents.widgets.helpBtn2:setVisible(true)
    GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.NONE)
    GetInst("SceneEditorUIDataCenter"):SetSpecialMode(nil)
    GetInst("SceneEditorUIDataCenter"):SetTabId(SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT)
    msgHandler:dispatcher(SceneTreeDefine.common.hide_scenetree)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.leave_scenetree_mode)
    if not flag and gameType and gameType == SceneEditorUIDef.GAME_TYPE.OBJECT then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Enter_AddObj_Mode)
      SceneEditorUIInterface:HideBagByModel()
    end
    local actorParam = GetInst("SceneTreeInterface"):GetBeforeEnterPrefabChooseActorID()
    if type(actorParam) == "table" and type(actorParam.uuid) == "string" and type(actorParam.intanceid) == "number" then
      GetInst("SceneTreeInterface"):SetBeforeEnterPrefabChooseActorID(nil)
      local data = {
        uuid = actorParam.uuid
      }
      msgHandler:dispatcher(SceneTreeDefine.common.show_scenetree, data)
      local params = {
        mode = SceneEditorUIDef.EDIT_MODE.SCENE_TREE
      }
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.enter_scenetree_mode, params)
    end
    if isPrefabScene and not GetInst("SceneTreeInterface"):IsClickAddEnterPrefabScene() and GetInst("SceneTreeInterface"):IsScenePrefab(proj) and proj:HasPropertyChanged() then
      local param = {
        rihtBtnName = GetS(26053),
        rihtIconUrl = "ui://ugc_common/image/btnOk",
        rihtCallback = function(data)
          proj:SyncToAllReferNode()
        end,
        leftBtnName = GetS(26052),
        leftIconUrl = "ui://ugc_common/image/btnCancel",
        leftCallback = function(data)
        end,
        showText = GetS(305130)
      }
      GetInst("ComDiaLogMgr"):ShowDialog(param)
    end
    GetInst("SceneTreeInterface"):SetClickAddEnterPrefabScene(false)
  end)
end

function SceneEditorMainframeView:EnterObjSelectMode(params, isFromObjPlayMode)
  if not isFromObjPlayMode then
    self.tmpParams = {}
    GetInst("SceneEditorUIDataCenter"):SetSpecialMode(params)
  end
  ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_SELECTOR)
  GetInst("WorldObjDataManager"):AddSelectFilterType(params.objSelectType, true)
  GetInst("MiniUIManager"):HideUI("ObjOperateFrameAutoGen")
  self.widgets.runModel:setVisible(false)
  self:ShowBackBtn()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_enter_objselect_mode, {isFromObjPlayMode = isFromObjPlayMode})
end

function SceneEditorMainframeView:QuiteObjSelectMode()
  ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_NULL)
  if GetInst("SceneEditorUIDataCenter"):GetInPlayView() then
    self.editorToolComponents:ShowBackFrame()
  else
    self.editorToolComponents:ShowToolFrame()
  end
  self.widgets.runModel:setVisible(true)
  local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
  GetInst("SceneEditorUIDataCenter"):SetSpecialMode(nil)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_quit_objselect_mode)
  self.tmpParams = nil
  GetInst("MiniUIManager"):HideUI("ResourceSidebarAutoGen")
  GetInst("MiniUIManager"):HideUI("SceneEditorMainframeAutoGen")
  if params and params.callback then
    params.callback(self.selectdata)
  end
end

function SceneEditorMainframeView:ChangeGameType()
  self.editorToolComponents:ChangeGameType()
end

function SceneEditorMainframeView:ShowBackBtn()
  self.editorToolComponents:ShowBackFrame()
end
