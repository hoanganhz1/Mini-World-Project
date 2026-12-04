local UGCCommon = Class("UGCCommon")
local instance

function UGCCommon:GetInst()
  if instance == nil then
    instance = ClassList.UGCCommon.instance()
  end
  return instance
end

function UGCCommon:Init()
  self._gameHasExit = false
  self._lastTurnModelTime = {0, 0}
  self.keyUpListener = nil
  self.keyDownListener = nil
  self._keyCodeDown = {}
  self._keycodeCallBack = {}
  self._keyboardEventKeyIdx = 1
  self._gongneng_show_onlyUI = false
  self._createWorldTempleteID = nil
  self._createWorldParam = -1
  self._oldFrameRecord = {}
  self._gLoaderEventTab = {}
  self._backpackChangeEventKey = nil
end

function UGCCommon:SetCreateWorldTempleteID(id)
  self._createWorldTempleteID = id
end

function UGCCommon:GetCreateWorldTempleteID()
  return self._createWorldTempleteID
end

function UGCCommon:SetCreateWorldParam(value)
  self._createWorldParam = value
end

function UGCCommon:UgcInit()
  self:Log("[UGCCommon:UgcInit]")
  self:AddGootKeyCodeEvent()
  GetInst("CsvConfig"):LoadAllCsv()
  if GetClientInfo():GetAppId() == 58 and CustomPicMgr and CustomPicMgr.SetLowQualityTexture then
    CustomPicMgr:SetLowQualityTexture(true)
  end
end

function UGCCommon:Log(...)
  MiniLog(...)
end

function UGCCommon:SetOldUIFrameVisible(frameName, visible)
  local frame = self._oldFrameRecord[frameName]
  if not frame then
    self._oldFrameRecord[frameName] = getglobal(frameName)
  end
  frame = self._oldFrameRecord[frameName]
  if frame then
    local showFlg = frame:IsShown()
    if visible == showFlg then
      return
    elseif visible then
      frame:Show()
    else
      frame:Hide()
    end
  end
end

function UGCCommon:ShowGongnengFrame()
  self:SetGongnengShowOnlyUI(true)
  self:SetOldUIFrameVisible("GongNengFrame", true)
end

function UGCCommon:SceneEditorProjectOpen()
  return false
end

function UGCCommon:RefreshEditUI()
  self:Log("[UGCCommon:RefreshEditUI] enter")
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    if UGCModeMgr:GetGameType() == UGCGAMETYPE_HIGH then
      getglobal("GongNengFrame"):Hide()
      getglobal("PlayMainFrame"):Hide()
      getglobal("ChatContentFrame"):Hide()
      if GetInst("MiniUIManager"):IsShown("chat_viewAutoGen") then
        GetInst("MiniUIManager"):HideUI("chat_viewAutoGen")
      end
      if isAbroadEvn() then
        local chatframe = getglobal("ChatContentFrame")
        if chatframe then
          chatframe:Hide()
        end
      end
      CloseSpecailItemView()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_bag_just_ui)
      local curgame = ClientGameMgr:getCurGame()
      if curgame and curgame.setPixelMapEnable then
        curgame:setPixelMapEnable(false)
      end
    elseif UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
      local curgame = ClientGameMgr:getCurGame()
      if curgame and curgame.setPixelMapEnable then
        curgame:setPixelMapEnable(true)
      end
      self:SetGongnengShowOnlyUI(true)
      if not getglobal("PlayMainFrame"):IsShown() then
        getglobal("PlayMainFrame"):Show()
      end
      self:SetOldUIFrameVisible("MultiChatBtn", true)
      self:SetOldUIFrameVisible("PlayShortcut", false)
      self:SetOldUIFrameVisible("PlayMainFrameBackpack", false)
      self:SetOldUIFrameVisible("EditorBackBtn", false)
      if isEducationalVersion then
        self:SetOldUIFrameVisible("AccRideCallBtn", false)
      else
        self:SetOldUIFrameVisible("AccRideCallBtn", true)
      end
      if GetClientInfo():isMobile() and CurMainPlayer and CurMainPlayer:isFlying() then
        self:SetOldUIFrameVisible("AccRideCallBtn", false)
      end
      self:SetOldUIFrameVisible("AccSummonBtn", false)
      if UGCGetInst("UGCRemoteConfig"):GetHideOldSetButtonSwitch() and AccountManager:getMultiPlayer() <= 0 then
        self:SetOldUIFrameVisible("GongNengFrameSettingBtn", false)
      else
        self:SetOldUIFrameVisible("GongNengFrameSettingBtn", true)
      end
      if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
        self:SetOldUIFrameVisible("GongNengFrame", false)
      elseif not getglobal("GongNengFrame"):IsShown() then
        self:SetGongnengShowOnlyUI(true)
        getglobal("GongNengFrame"):Show()
      end
      self:SetOldUIFrameVisible("GongNengFrameRuleSetGNBtn", false)
      self:SetOldUIFrameVisible("GongNengFrameDeveloperStoreBtn", false)
      CurMainPlayer:setCurShortcut(CurMainPlayer:getCurShortcut())
    end
  end
  self:Log("[UGCCommon:RefreshEditUI] end")
end

function UGCCommon:EnterUGCWorld()
  self:Log("[UGCCommon:EnterUGCWorld] enter")
  self:ReWriteGetGlobal()
  self:ReWriteShowFunction()
  GetInst("UgcBluePrintDataManager"):EnterWorld()
  GetInst("TeachingMessagesData"):EnterUGCWorld()
  GetInst("VisualCodeInterface"):EnterUGCWorld()
  GetInst("UGCCamInterface"):EnterUGCWorld()
  GetInst("UGCEnvInterface"):OnEnterWorld()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    self:RefreshEditUI()
    if self:SceneEditorProjectOpen() then
      local curProject = SceneEditorOpenWorldProject()
      SceneEditorUIInterface:SetCurProject(curProject)
    end
    SceneEditorUIInterface:ReloadNode()
    local history = GetInst("SceneEditorResourceUIHelp") and GetInst("SceneEditorResourceUIHelp"):GetListHistory()
    if history then
      if UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_bag)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_shortcut)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool, {hideResourceBag = true})
      else
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool)
      end
      GetInst("SceneEditorResourceUIHelp"):RecodeListHistory(nil)
    end
    if UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
      GetInst("UGCCommon"):SendTeachingCourseMsg(10001)
    end
    if UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.send_create_world_templete_message)
    end
    GetInst("UgcMsgHandler"):GetGameSetting()
  else
    self.isEnterWorldNotEditing = true
  end
  if not GRoot:getInstance():isVisible() then
    GRoot:getInstance():setVisible(true)
  end
  self:InitRockerPos()
  threadpool:work(function()
    if self._createWorldParam ~= -1 then
      self:SetWorldDescExKeyValue("theMapFromWorldParam", self._createWorldParam)
    end
  end)
  self:Log("[UGCCommon:EnterUGCWorld] end")
end

function UGCCommon:EnterCloudServerWorld()
  Log("[UGCCommon::EnterCloudServerWorld]")
  if self.hasEnterCloudServer then
    return
  end
  self.hasEnterCloudServer = true
  local desc = AccountManager:getCurWorldDesc()
  if desc then
    local owid = desc.fromowid
    if owid and owid ~= 0 then
    else
      owid = desc.worldid
    end
    local uin = desc.realowneruin
    if uin and uin ~= 0 then
    else
      uin = desc.owneruin
    end
    GetInst("AILibDBManager"):OpenLib(uin, "data/w" .. owid .. "/CustomAI")
    GetInst("AIProjectManager"):LoadOfficialProjectLib()
    UGCGetInst("UGCMapResourceMgr"):EnterWorld(true)
  end
  if RefreshStrengthConsumptionCfg then
    RefreshStrengthConsumptionCfg()
  end
end

function UGCCommon:EnterWorld()
  self:Log("[UGCCommon:EnterWorld] enter")
  self:AddGootKeyCodeEvent()
  self:AddComonPackage()
  self:RegisterBackPackChangeEvent()
  self:RegisterPhysicsInoutEvent()
  local GameMakerMgr = WorldMgr:getGameMakerManager()
  if GameMakerMgr then
    GameMakerMgr:InitGlobalSet()
  end
  GetInst("AIEditorInterface"):EnterWorld()
  if UGCRuntime:GetInst().IsUGCGame and UGCRuntime:GetInst():IsUGCGame() then
    GetInst("UGCEnvInterface"):OnEnterWorld()
  end
  UGCGetInst("UGCMapResourceMgr"):EnterWorld()
  GetInst("SceneTreeInterface"):EnterWorld()
  GetInst("ResourceDataManager"):EnterWorld()
  if not CheckPlayerActionState(ENABLE_CALLRINDER) then
    CancelSummonPet()
  end
  threadpool:work(function()
    threadpool:wait(0)
    GetInst("UIEditorModelManager"):LoadResUIProject()
  end)
end

function UGCCommon:UIEnterWorldShow()
  self:RefreshCommonBtns()
end

function UGCCommon:UIEnterWorldShowEx()
  self:Log("[UGCCommon:UIEnterWorldShow] enter")
  if UIEditorDef then
    UIEditorDef:add_ui_editor_root_node()
  end
  self:RefreshCommonBtns()
  if CurWorld and CurWorld:isGameMakerRunMode() and not GetInst("MiniUIManager"):IsShown("RankAutoGen") then
    GetInst("MiniUIManager"):OpenUI("rankMain", "miniui/miniworld/ugc_rank", "RankAutoGen", {disableOperateUI = false})
  end
  if WorldMgr then
    local preGameMode = WorldMgr:getGameMode()
    if preGameMode == 4 or preGameMode == 5 then
      local roomDesc = AccountManager:getCurWorldDesc()
      if roomDesc and roomDesc.editorSceneSwitch and roomDesc.editorSceneSwitch == 1 then
      elseif CurMainPlayer and CurMainPlayer:getGunLogical() then
        local magazine = CurMainPlayer:getGunLogical():getMagazine() or 0
        local bulletNum = CurMainPlayer:getGunLogical():getBulletNum() or 0
        SetGunMagazine(magazine, bulletNum)
      end
      if not GetInst("MiniUIManager"):IsShown("ToolsBarAutoGen") then
        GetInst("MiniUIManager"):OpenUI("toolsBarMain", "miniui/miniworld/ugc_toolsbar", "ToolsBarAutoGen", {disableOperateUI = false})
      end
    end
  end
  self:Log("[UGCCommon:UIEnterWorldShow] end")
end

function UGCCommon:QuitWorld()
  self:Log("[UGCCommon:QuitWorld] enter")
  if WorldMgr:isNewSandboxNodeGame() then
    return
  end
  UIPackage:removePackage("miniui/miniworld/ugc_common")
  UIPackage:removePackage("miniui/miniworld/ugc_visualcode")
  UIEditorDef:closeRootNode()
  self:ResumeGetGlobal()
  self:ResumeShowFunction()
  SceneEditorUIInterface:RemoveNode()
  GetInst("VisualCodeInterface"):QuitWorld()
  GetInst("UgcBluePrintDataManager"):QuitWorld()
  GetInst("UGCCamInterface"):QuitWorld()
  GetInst("AIEditorInterface"):QuitWorld()
  GetInst("SceneTreeInterface"):QuitWorld()
  UGCGetInst("UGCMapResourceMgr"):QuitWorld()
  GetInst("ResourceDataManager"):QuitWorld()
  if GetInst("ResourceSidebarUIHelper") then
    GetInst("ResourceSidebarUIHelper"):QuitWorld()
  end
  GetInst("UgcMsgHandler"):ClearUpGameSetting()
  self._createWorldParam = -1
  self.isEnterWorldNotEditing = nil
  self._createWorldTempleteID = nil
  GetInst("MINIUIMessageBox"):ReleaseMessageBox()
  GetInst("MINIUIMessageBox"):ReleaseRenameBox()
  GetInst("MiniUIManager"):CloseUI("RankAutoGen")
  SetColoredGunOrEggSelectedColor(-1)
  self._oldFrameRecord = {}
  self:UnRegisterBackPackChangeEvent()
  self:UnregisterPhysicsInoutEvent()
  self:WindowLostFocus()
  UGCGetInst("GameObjectMgr"):OnQuitWorld()
  local resourceTips1 = getglobal("LoadingFramePicResourceTips")
  local resourceTips2 = getglobal("LoadingFrameModPkgResourceTips")
  local resourceTips3 = getglobal("LoadingFrameResourceTips")
  if resourceTips1 then
    resourceTips1:SetText("")
  end
  if resourceTips2 then
    resourceTips2:SetText("")
  end
  if resourceTips3 then
    resourceTips3:SetText("")
  end
  if GetInst("MiniUIManager"):IsShown("NewDeveloperRuntimeInfoAutoGen") then
    GetInst("NewDeveloperRuntimeInfoInterface"):CloseView()
  end
  if not getglobal("DeveloperEditTrigger"):IsShown() then
    GetInst("UIManager"):Close("DeveloperEditTrigger")
  end
  self:Log("[UGCCommon:QuitWorld] end")
end

function UGCCommon:ToggleGameMode()
  self:Log("[UGCCommon:ToggleGameMode] enter")
  GetInst("AIEditorInterface"):ToggleGameMode()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    GetInst("VisualCodeInterface"):EnterEditor()
    GetInst("AIEditorInterface"):CloseDebugView()
    self:RefreshEditUI()
    if self:SceneEditorProjectOpen() then
      local curProject = SceneEditorOpenWorldProject()
      SceneEditorUIInterface:SetCurProject(curProject)
    end
    SceneEditorUIInterface:ReloadNode()
    SceneEditorRemovePlaymodeDescription()
    if self.isEnterWorldNotEditing then
      GetInst("UGCCommon"):SendTeachingCourseMsg(10001)
      self.isEnterWorldNotEditing = nil
    end
    GetInst("TeachingEventHandler"):dispatcher(TeachingDef.data_event.recover_teaching_data)
    GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
    local resBagMain = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
    if resBagMain then
      resBagMain:ToggleGameMode(true)
    end
    GetInst("MiniUIManager"):CloseUI("RankAutoGen")
    GetInst("UGCEnvInterface"):Refresh()
    GetInst("UGCCamInterface"):ToggleGameMode(false)
    if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
      if GetInst("VisualCodeInterface"):GetResumeFlag() then
        threadpool:work(function()
          threadpool:wait(0.2)
          ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
          GetInst("VisualCodeInterface"):OpenVisualCode()
        end)
      elseif GetInst("AIEditorInterface"):GetResumeFlag() then
        threadpool:work(function()
          threadpool:wait(0.2)
          GetInst("AIEditorInterface"):ResumeUI()
        end)
      end
    end
    if CurMainPlayer ~= nil and CurMainPlayer.stopAct then
      CurMainPlayer:stopAct()
    end
    GetInst("SceneTreeInterface"):ToEditMode()
  elseif UGCModeMgr and UGCModeMgr:IsRunning() then
    GetInst("VisualCodeInterface"):LeaveEditor()
    if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
      local curCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
      if curCtrl then
        curCtrl:CloseBtnClicked()
      end
    end
    UGCGetInst("RankingMgr"):ToggleGameMode(true)
    SceneEditorUIInterface:HideNode()
    getglobal("GongNengFrame"):Show()
    ClientGameMgr:getCurGame():setPixelMapEnable(true)
    getglobal("PlayMainFrame"):Show()
    self:SetOldUIFrameVisible("GongNengFrameSettingBtn", true)
    local resBagMain = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
    if resBagMain then
      resBagMain:ToggleGameMode(false)
    end
    if not CheckPlayerActionState(ENABLE_CALLRINDER) then
      CancelSummonPet()
    end
    SceneEditorShowPreviewTip()
    if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
      GetInst("VisualCodeInterface"):SwitchOpenStatus(true)
    end
    GetInst("UGCEnvInterface"):Save()
    GetInst("UGCEnvInterface"):Refresh()
    GetInst("UGCCamInterface"):ToggleGameMode(true)
    if CurMainPlayer ~= nil and CurMainPlayer.stopAct then
      CurMainPlayer:stopAct()
    end
    GetInst("AIEditorInterface"):OpenDebugView()
    UGCGetInst("GameObjectMgr"):ToRunMode()
    GetInst("SceneTreeInterface"):ToRunMode()
    local GameMakerMgr = WorldMgr:getGameMakerManager()
    if GameMakerMgr then
      GameMakerMgr:InitGlobalSet()
    end
  end
  self:Log("[UGCCommon:ToggleGameMode] end")
end

function UGCCommon:OnHideAllUI()
  self._isHideingAllUI = true
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_all_failygui)
  if not UGCModeMgr or not UGCModeMgr:IsRunning() then
    return
  end
  GetInst("AIEditorInterface"):ShrinkDebugView()
end

function UGCCommon:AfterHideAllUI()
  self._isHideingAllUI = false
  if ClientCurGame and ClientCurGame:isInGame() then
    GetInst("MiniUIManager"):ShowUI("DeveloperUIRoot")
    if CurWorld and CurWorld:isGameMakerMode() then
      SceneEditorUIInterface:ShowNode()
    end
  end
  if CurWorld and CurWorld:isGameMakerRunMode() and GetInst("MiniUIManager"):GetUI("RankAutoGen") then
    GetInst("MiniUIManager"):ShowUI("RankAutoGen")
  end
end

function UGCCommon:GameExit()
  self:Log("[UGCCommon:GameExit] enter")
  self._gameHasExit = true
  if UIEditorDef then
    UIEditorDef:GameExit()
  end
  if SceneEditorUIInterface then
    SceneEditorUIInterface:GameExit()
  end
  if GetInst("VisualCodeInterface") then
    GetInst("VisualCodeInterface"):GameExit()
  end
  if GetInst("UGCEnvInterface") then
    GetInst("UGCEnvInterface"):GameExit()
  end
  if GetInst("UGCCamInterface") then
    GetInst("UGCCamInterface"):GameExit()
  end
  self:RemoveGootKeyCodeEvent()
end

function UGCCommon:WindowLostFocus()
  self:KeyCodeEvent(InputKeyCode.SDLK_RCTRL, false)
  self:KeyCodeEvent(InputKeyCode.SDLK_LCTRL, false)
  GetInst("SceneEditorUIDataCenter"):KeyCodeEvent(InputKeyCode.SDLK_RCTRL, false)
  GetInst("SceneEditorUIDataCenter"):KeyCodeEvent(InputKeyCode.SDLK_LCTRL, false)
  self:KeyCodeEvent(InputKeyCode.SDLK_RSHIFT, false)
  self:KeyCodeEvent(InputKeyCode.SDLK_LSHIFT, false)
  GetInst("SceneEditorUIDataCenter"):KeyCodeEvent(InputKeyCode.SDLK_RSHIFT, false)
  GetInst("SceneEditorUIDataCenter"):KeyCodeEvent(InputKeyCode.SDLK_LSHIFT, false)
  GetInst("SceneTreeInterface"):WindowLostFocus()
end

function UGCCommon:GameIsExit()
  return self._gameHasExit
end

function UGCCommon:ReWriteGetGlobal()
  self.uiFrameCountRecordTab = {}
  self.uiFrameRecord = {}
  local oldGetGlobal = _G.getglobal
  
  local function newGetGlobal(name)
    if not name then
      return
    end
    self.uiFrameCountRecordTab[name] = self.uiFrameCountRecordTab[name] or 0
    self.uiFrameCountRecordTab[name] = self.uiFrameCountRecordTab[name] + 1
    if self.uiFrameRecord[name] then
      return self.uiFrameRecord[name]
    end
    local frame, replaceEmptyFrame = oldGetGlobal(name)
    if not replaceEmptyFrame and frame then
      self.uiFrameRecord[name] = frame
    end
    return frame
  end
  
  if not self._oldGetGlobal then
    self._oldGetGlobal = oldGetGlobal
    _G.getglobal = newGetGlobal
  end
end

function UGCCommon:ResumeGetGlobal()
  if self._oldGetGlobal then
    _G.getglobal = self._oldGetGlobal
    self._oldGetGlobal = nil
  end
  self.uiFrameRecord = {}
  self.uiFrameCountRecordTab = {}
end

function UGCCommon:ReWriteShowFunction()
  local playerFrame = getglobal("PlayMainFrame")
  local oldShowFunc = playerFrame.Show
  
  local function newShow1(...)
    if UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_HIGH then
      return
    end
    oldShowFunc(...)
  end
  
  playerFrame.Show = newShow1
  local EditorBackBtn = getglobal("EditorBackBtn")
  local AccRideCallBtn = getglobal("AccRideCallBtn")
  local GongNengFrameRuleSetGNBtn = getglobal("GongNengFrameRuleSetGNBtn")
  local GongNengFrameDeveloperStoreBtn = getglobal("GongNengFrameDeveloperStoreBtn")
  EditorBackBtn.Show = newShow1
  AccRideCallBtn.Show = newShow1
  GongNengFrameRuleSetGNBtn.Show = newShow1
  GongNengFrameDeveloperStoreBtn.Show = newShow1
  
  local function newShow2(...)
    if UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_HIGH then
      return
    end
    if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
      return
    end
    oldShowFunc(...)
  end
  
  local GongNengFrame = getglobal("GongNengFrame")
  GongNengFrame.Show = newShow2
  MiniLog("ReWriteShowFunction", playerFrame, EditorBackBtn, AccRideCallBtn, GongNengFrameRuleSetGNBtn, GongNengFrame, oldShowFunc)
  self._oldShow = oldShowFunc
end

function UGCCommon:ResumeShowFunction()
  if self._oldShow then
    local playerFrame = getglobal("PlayMainFrame")
    local EditorBackBtn = getglobal("EditorBackBtn")
    local GongNengFrame = getglobal("GongNengFrame")
    local AccRideCallBtn = getglobal("AccRideCallBtn")
    local GongNengFrameRuleSetGNBtn = getglobal("GongNengFrameRuleSetGNBtn")
    local GongNengFrameDeveloperStoreBtn = getglobal("GongNengFrameDeveloperStoreBtn")
    playerFrame.Show = self._oldShow
    EditorBackBtn.Show = self._oldShow
    GongNengFrame.Show = self._oldShow
    AccRideCallBtn.Show = self._oldShow
    GongNengFrameRuleSetGNBtn.Show = self._oldShow
    GongNengFrameDeveloperStoreBtn.Show = self._oldShow
    MiniLog("ResumeShowFunction", playerFrame, EditorBackBtn, AccRideCallBtn, GongNengFrameRuleSetGNBtn, GongNengFrame, self._oldShow)
    self._oldShow = nil
  end
end

function UGCCommon:ResetScreenSize(screenWidth, screenHeight)
  local uiEditorMsgHandler = GetInst("UgcMsgHandler"):GetUIEditor()
  if uiEditorMsgHandler then
    uiEditorMsgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.change_pc_screensize, screenWidth, screenHeight)
  end
  if GetInst("VisualCodeMsgHandler") then
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SCREEN_SIZE_CHANGE, screenWidth, screenHeight)
  end
  if GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.SCREEN_SIZE_CHANGE, screenWidth, screenHeight)
  end
  if GetInst("UgcMsgHandler"):GetAIEditor() and AIDefine then
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SCREEN_SIZE_CHANGE, screenWidth, screenHeight)
  end
  if GetInst("UGCSelectorMsgHandler") then
    GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.SCREEN_SIZE_CHANGE, screenWidth, screenHeight)
  end
end

function UGCCommon:RefreshCommonBtns()
  self:Log("RefreshCommonBtns enter")
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    self:Log("RefreshCommonBtns enter IsEditing")
    self:SetOldUIFrameVisible("GongNengFrameOpenCameraModeBtn", false)
    self:SetOldUIFrameVisible("GongNengFrameUILibBtn", false)
    self:SetOldUIFrameVisible("GongNengFramePluginLibBtn", false)
    self:SetOldUIFrameVisible("GongNengFrameDeveloperStoreBtn", false)
    self:SetOldUIFrameVisible("GongNengFrameModelLibBtn", false)
    self:SetOldUIFrameVisible("GongNengFrameRuleSetGNBtn", false)
    self:SetOldUIFrameVisible("GongNengFrameDeveloperStoreBtn", false)
  end
end

function UGCCommon:SetGongnengShowOnlyUI(flg)
  self._gongneng_show_onlyUI = flg
end

function UGCCommon:GetGongnengShowOnlyUIFlg()
  return self._gongneng_show_onlyUI
end

function UGCCommon:IsHost()
  if AccountManager:getMultiPlayer() == 0 then
    return true
  elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    if IsCloudServerRoomOwner() then
      return true
    end
  elseif IsRoomOwner() then
    return true
  end
  return false
end

function UGCCommon:IsSingleGame()
  if AccountManager:getMultiPlayer() == 0 then
    return true
  end
  return false
end

function UGCCommon:IsToolMode()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.IsToolMode then
    return ctrl:IsToolMode()
  end
  return false
end

function UGCCommon:IsShowObj()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.IsShowObj then
    return ctrl:IsShowObj()
  end
  return false
end

function UGCCommon:HideExitGame()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.HideExitGame then
    return GetInst("MiniUIManager"):IsShown("SceneEditorToolModeAutoGen") and ctrl:HideExitGame()
  end
  return false
end

function UGCCommon:SetShowObj()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.SetShowObj then
    ctrl:SetShowObj()
  end
end

function UGCCommon:GetSelectBlock()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.GetSelectBlock then
    return ctrl:GetSelectBlock()
  end
  return nil
end

function UGCCommon:OpenObjectSelector(type, buttonType, objLibParam)
end

function UGCCommon:StandReportEventUGCMain(cID, oID, event, eventTb)
  local sceneID = "5003"
  local owid = G_GetFromMapid()
  if eventTb then
    if not eventTb.cid and owid then
      eventTb.cid = tostring(owid)
    end
  else
    eventTb = {cid = "0"}
    if owid then
      eventTb.cid = tostring(owid)
    end
  end
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function UGCCommon:StandReportEventUGCResourcePool(cID, oID, event, eventTb)
  local sceneID = "5004"
  local owid = G_GetFromMapid()
  if eventTb then
    if not eventTb.cid and owid then
      eventTb.cid = tostring(owid)
    end
  else
    eventTb = {cid = "0"}
    if owid then
      eventTb.cid = tostring(owid)
    end
  end
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function UGCCommon:GetToolMode()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainToolBtns")
  if ctrl and ctrl.GetToolMode then
    return ctrl:GetToolMode()
  end
  return nil
end

function UGCCommon:GetOutToolMode()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.IsToolMode then
    return ctrl:GetOutToolMode()
  end
  return false
end

function UGCCommon:IsSearching()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorResourceMainFrame")
  if ctrl and ctrl.IsSearching then
    return ctrl:IsSearching()
  end
end

function UGCCommon:SelectObjectModeMainButton(index)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.SelectObjectModeMainButton then
    return ctrl:SelectObjectModeMainButton(index)
  end
end

function UGCCommon:turnModel(index)
  if index and self._lastTurnModelTime[index] and os.time() - self._lastTurnModelTime[index] > 0.5 then
    self._lastTurnModelTime[index] = os.time()
    return true
  end
  return false
end

function UGCCommon:CanTurnModel(index)
  if index and self._lastTurnModelTime[index] then
    return os.time() - self._lastTurnModelTime[index] > 0.5
  end
  return false
end

function UGCCommon:IsSidebarFrameShow(tabId)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
  if ctrl and ctrl.IsFrameVisible then
    return ctrl:IsFrameVisible(tabId)
  end
end

function UGCCommon:AddGootKeyCodeEvent()
  local count = 0
  if GetClientInfo():isPC() then
    threadpool:work(function()
      threadpool:wait(5)
      while true do
        if GRoot:getInstance() then
          if self.keyDownListener then
            return
          end
          GRoot:getInstance():addEventListener(UIEventType_Exit, function()
            self.keyUpListener = nil
            self.keyDownListener = nil
          end)
          self.keyDownListener = GetInst("MiniUIEventDispatcher"):addEventListener(GRoot:getInstance(), UIEventType_KeyDown, function(obj, context)
            if self:KeyCodeEvent(context:getDataValue(), true) then
              context:preventDefault()
              context:stopPropagation()
            end
          end)
          self.keyUpListener = GetInst("MiniUIEventDispatcher"):addEventListener(GRoot:getInstance(), UIEventType_KeyUp, function(obj, context)
            if self:KeyCodeEvent(context:getDataValue(), false) then
              context:preventDefault()
              context:stopPropagation()
            end
          end)
          break
        else
          threadpool:wait(1)
          count = count + 1
        end
        if 10 < count then
          return
        end
      end
    end)
  end
end

function UGCCommon:RemoveGootKeyCodeEvent()
  if self.keyUpListener then
    GetInst("MiniUIEventDispatcher"):removeEventListener(GRoot:getInstance(), self.keyDownListener)
    GetInst("MiniUIEventDispatcher"):removeEventListener(GRoot:getInstance(), self.keyUpListener)
    self.keyUpListener = nil
    self.keyDownListener = nil
  end
end

function UGCCommon:KeyCodeEvent(keyCode, isDown)
  self._keyCodeDown[keyCode] = isDown
  if self:__CallKeyboardEvent(keyCode, isDown) then
    return true
  end
  return self:__CallKeyboardEvent(keyCode, isDown, 10000)
end

function UGCCommon:GetKeyCodeDown(keyCode)
  return self._keyCodeDown[keyCode]
end

function UGCCommon:GenKeyboardEventKey()
  self._keyboardEventKeyIdx = self._keyboardEventKeyIdx + 1
  return self._keyboardEventKeyIdx
end

function UGCCommon:__RegKeyboard(keyCode, callBack, priority, param, key)
  if not keyCode then
    print("keyCode is nil")
    return
  end
  self._keycodeCallBack[keyCode] = self._keycodeCallBack[keyCode] or {}
  local num = #self._keycodeCallBack[keyCode]
  local newPriority = priority ~= nil and priority or (num + 1) * 10000
  table.insert(self._keycodeCallBack[keyCode], {
    priority = newPriority,
    callBack = callBack,
    param = param,
    key = key
  })
  table.sort(self._keycodeCallBack[keyCode], function(a, b)
    return a.priority > b.priority
  end)
end

function UGCCommon:__CallKeyboardEvent(keyCode, isDown, tmpKeyCode)
  local eventList = self._keycodeCallBack[tmpKeyCode or keyCode] or {}
  for _, val in ipairs(eventList) do
    if val.callBack and val.callBack(keyCode, isDown, val.param) then
      return true
    end
  end
  return false
end

function UGCCommon:RegKeyboardEvents(keyCodes, callBack, priority, param)
  local key = self:GenKeyboardEventKey()
  if keyCodes == nil then
    self:__RegKeyboard(10000, callBack, priority, param, key)
  elseif type(keyCodes) == "table" then
    for _, keycode in ipairs(keyCodes) do
      self:__RegKeyboard(keycode, callBack, priority, param, key)
    end
  end
  return key
end

function UGCCommon:unRegKeyboradEvent(key)
  for keyCode, list in pairs(self._keycodeCallBack) do
    for index = #list, 1, -1 do
      if list[index] and list[index].key == key then
        print("unRegKeyboradEvent ", key, keyCode, list[index])
        table.remove(list, index)
      end
    end
  end
end

function UGCCommon:AutoRegKeyboardEvents(obj, keyCodes, callBack, priority, param)
  local key = self:RegKeyboardEvents(keyCodes, callBack, priority, param)
  if obj then
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Exit, function()
      self:unRegKeyboradEvent(key)
    end)
  else
    print("ERROR!!! the obj is nil")
  end
  return key
end

function UGCCommon:HotFixMvcClass(pClassName, pOnlyFunction)
  if not GetClientInfo():isPC() or GetClientInfo():GetAppId() ~= 999 or not LuaInterface:isdebug() then
    return
  end
  if pOnlyFunction == nil then
    pOnlyFunction = true
  end
  local list = ClassList
  local instFn = GetInst
  if UGCClassList[pClassName] then
    list = UGCClassList
    instFn = UGCGetInst
  end
  if list[pClassName] then
    local _classFilePath = list[pClassName].___classPath___
    local _oriClass = list[pClassName]
    if _oriClass.GetInst then
      _oriClass = instFn(pClassName)
    end
    _classFilePath = string.gsub(_classFilePath, "res/", "")
    list[pClassName] = nil
    LuaInterface:dofile(_classFilePath)
    for k, v in pairs(list[pClassName]) do
      if pOnlyFunction then
        if k == "new" or k == "Create" or k == "instance" or k == "GetInst" then
        else
          if type(v) == "function" then
            _oriClass[k] = v
          else
          end
        end
      else
        _oriClass[k] = v
      end
    end
    MiniLog("HotFixMvcClass :", pClassName)
    list[pClassName] = _oriClass
  end
end

function UGCCommon:OpenUI(...)
  local args = {
    ...
  }
  local name = args[1]
  local autoGenName = args[3]
  if string.find(autoGenName, "AutoGen") then
    name = autoGenName.gsub(autoGenName, "AutoGen", "")
  end
  pcall(self.HotFixMvcClass, self, name .. "Ctrl", true)
  pcall(self.HotFixMvcClass, self, name .. "Model", true)
  pcall(self.HotFixMvcClass, self, name .. "View", true)
  pcall(self.HotFixMvcClass, self, name .. "AutoGen", true)
  GetInst("MiniUIManager"):OpenUI(unpack(args))
end

function UGCCommon:RefItemIcon(gloaderComponent, restype, id)
  if not gloaderComponent or tolua.type(gloaderComponent) ~= "miniui.GLoader" then
    return false
  end
  if restype == VisualCodeDef.selectorResource.block or restype == VisualCodeDef.selectorResource.equip or restype == VisualCodeDef.selectorResource.Projectile or restype == VisualCodeDef.selectorResource.item then
    id = tonumber(id)
    if not id then
      return false
    end
    MiniuiSetItemIcon(id, gloaderComponent, true)
    return true
  elseif restype == VisualCodeDef.selectorResource.creature then
    id = tonumber(id)
    if not id then
      return false
    end
    MiniuiSetActorIcon(gloaderComponent, id)
    return true
  elseif restype == VisualCodeDef.selectorResource.effect then
    id = tonumber(id)
    if not id then
      return false
    end
    local def = DefMgr:getParticleDef(id)
    if def then
      local path = "ui/particlesicons/" .. def.IconName .. ".png"
      gloaderComponent:setIcon(path)
      return true
    end
  elseif restype == VisualCodeDef.selectorResource.motion then
    id = tonumber(id)
    if not id then
      return false
    end
    local def = DefMgr:getTriggerActDef(id)
    if def then
      local path = "ui/animact/" .. def.Icon .. ".png"
      gloaderComponent:setIcon(path)
      return true
    end
  elseif restype == VisualCodeDef.selectorResource.buff then
    id = tonumber(id)
    if not id then
      return false
    end
    if 50000000 <= id then
      local tmid = math.floor(id / 1000)
      if 50000000 <= tmid then
        id = tmid
      end
    end
    local def = DefMgr:getStatusDef(id)
    if def then
      local iconLibDef = DefMgr:getIconLibDef(def.Status.IconID)
      if iconLibDef then
        local statusIconFilePath = {
          "bufficons",
          "itemskillicons",
          "aiicons",
          "animact"
        }
        local buffFilePath = statusIconFilePath[iconLibDef.Type]
        local path = "ui/" .. buffFilePath .. "/" .. iconLibDef.IconName .. ".png"
        if gFunc_isFileExist(path) then
          gloaderComponent:setIcon(path)
          return true
        else
          return false
        end
      end
    end
  elseif restype == VisualCodeDef.selectorResource.music then
    id = tonumber(id)
    if not id then
      return false
    end
    if 1000000000 < id then
      local path = ""
      local midiAudioInfo = GetInst("ResourceDataManager"):GetMidiItemById(id)
      if midiAudioInfo then
        path = "ui://ugc_sceneeditor/image/img_resourcelibrary_music_bak_midi"
      else
        path = "ui://ugc_sceneeditor/image/img_resourcelibrary_music_bak"
      end
      gloaderComponent:setIcon(path)
      return true
    else
      local def = DefMgr:getSoundDef(id)
      if def then
        local path = "ui://ugc_visualcode/" .. def.IconName
        gloaderComponent:setIcon(path)
        return true
      end
    end
  elseif restype == VisualCodeDef.selectorResource.model or restype == VisualCodeDef.selectorResource.devskin then
    local ops = SplitModelIdString(id)
    if ops[1] == "item" or ops[1] == "block" then
      MiniuiSetItemIcon(tonumber(ops[2]), gloaderComponent, true)
      return true
    elseif ops[1] == "mob" then
      MiniuiSetActorIcon(gloaderComponent, tonumber(ops[2]))
      return true
    elseif ops[1] == "importmodel" then
      local modelfilename = ops[2]
      local stype = string.sub(modelfilename, 1, 2)
      if stype == "s_" then
        local modelTexture = UgcAssetMgr:GetModelIcon(modelfilename)
        if modelTexture then
          gloaderComponent:setTexture(modelTexture)
          return true
        end
        gloaderComponent:setURL("items/unknown.png")
        return false
      end
      local tmpdata = {MAP_MODEL_CLASS, RES_MODEL_CLASS}
      for i = 1, 2 do
        local model_class = tmpdata[i]
        local importCustomModel = ImportCustomModelMgr:findImportCustomModel(model_class, modelfilename)
        if importCustomModel then
          local modeltype = importCustomModel:getModelType()
          local modelTexture = MiniuiGetModelIconTexture(modelfilename, modeltype)
          gloaderComponent:setTexture(modelTexture)
          break
        end
      end
      gloaderComponent:setURL("items/unknown.png")
      return false
    elseif ops[1] == "fullycustom" then
      local tmpdata = {MAP_MODEL_CLASS, RES_MODEL_CLASS}
      local modelfilename = ops[2]
      for i = 1, 2 do
        local model_class = tmpdata[i]
        local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(model_class, modelfilename, true)
        if fullyCustomModel then
          local modeltype = fullyCustomModel:getModelType()
          local modelTexture = MiniuiGetModelIconTexture(modelfilename, modeltype)
          gloaderComponent:setTexture(modelTexture)
          return true
        end
      end
      gloaderComponent:setURL("items/unknown.png")
      return false
    elseif ops[1] == "custom" then
      local tmpdata = {MAP_MODEL_CLASS, RES_MODEL_CLASS}
      local modelfilename = ops[2]
      local modeltype
      for i = 1, 2 do
        local model_class = tmpdata[i]
        local csmodel = CustomModelMgr:getCustomModel(model_class, modelfilename)
        if csmodel then
          modeltype = csmodel:getModelType()
          break
        else
          local actormodel = CustomModelMgr:findCustomActorModelData(model_class, modelfilename)
          if actormodel then
            modeltype = ACTOR_MODEL
            break
          end
        end
      end
      if modeltype then
        local modelTexture = MiniuiGetModelIconTexture(modelfilename, modeltype)
        gloaderComponent:setTexture(modelTexture)
        return true
      end
      gloaderComponent:setURL("items/unknown.png")
      return false
    elseif ops[1] == "role" then
      MiniuiSetRoleIcon(gloaderComponent, tonumber(ops[2]), "role")
      return true
    elseif ops[1] == "skin" then
      MiniuiSetRoleIcon(gloaderComponent, tonumber(ops[2]), "skin")
      return true
    elseif ops[1] == "avator" then
      MiniuiSetRoleIcon(gloaderComponent, ops[2], "avator")
      return true
    elseif ops[1] == "UGCOmod" or ops[1] == "UGCObj" then
      local modelfilename = ops[2]
      local restype
      if ops[1] == "UGCOmod" then
        restype = UgcAssetType.OMOD
      elseif ops[1] == "UGCObj" then
        restype = UgcAssetType.OBJ
      end
      local modelTexture = UgcAssetMgr:GetModelIcon(modelfilename, restype)
      gloaderComponent:setTexture(modelTexture)
      return true
    elseif ops[1] == "newModel" then
      local id = ops[2]
      if not id then
        return false
      end
      local itemData = GetInst("CsvConfig"):GetOneLineById("ResModel", tonumber(id))
      if itemData.Icon then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/ugc_icon"
        })
        local prefabIconPath = "ui://ugc_icon/" .. itemData.Icon
        gloaderComponent:setIcon(prefabIconPath)
        return true
      end
    end
    return false
  elseif restype == VisualCodeDef.selectorResource.priture then
    GetInst("UIEditorPicSelectorMgr"):setCellIconById(id, gloaderComponent)
    return true
  elseif restype == SceneEditorUIDef.selectorResource.material then
    id = tostring(id)
    local ops = utils.split(id, "_")
    if ops[1] == "mat" then
      local csvConfig = GetInst("CsvConfig")
      local row = csvConfig:GetOneLineById("ResMaterial", tonumber(ops[2]))
      if row and row.Icon then
        gloaderComponent:setIcon(row.Icon .. ".png")
      end
    end
  elseif restype == VisualCodeDef.selectorResource.trigger or restype == VisualCodeDef.selectorResource.triggergroup then
    return false
  elseif restype == VisualCodeDef.selectorResource.customui then
    local owid
    if CurWorld and CurWorld:getOWID() then
      owid = CurWorld:getOWID()
    else
      return false
    end
    local path = "data/w" .. owid .. "/customui/userdefault/" .. id .. "/showPic.png_"
    if gFunc_isStdioFileExist(path) then
      gloaderComponent:setIcon(path)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLUGIN_DEFAULT_PIC)
    end
  elseif restype == VisualCodeDef.selectorResource.uishoweffect or restype == VisualCodeDef.selectorResource.uihideeffect or restype == VisualCodeDef.selectorResource.uianimeffect or restype == VisualCodeDef.selectorResource.uitexteffect then
    local path = "ui://ugc_visualcode/icon_uianim"
    gloaderComponent:setIcon(path)
    return true
  elseif restype == VisualCodeDef.selectorResource.lineanim then
    local str = VisualCodeApiProxy.VCFactorToEnum[id]
    local l = utils.split(str, ".")
    if l then
      local ix = _G[l[1]][l[2]]
      local path = "ui://ugc_visualcode/icon_line_" .. ix
      gloaderComponent:setIcon(path)
    end
  end
  return false
end

function UGCCommon:InputTextView(param)
  GetInst("VisualCodeInterface"):OpenUI("commonInput", "miniui/miniworld/ugc_visualcode", "commonInputAutoGen", param)
end

function UGCCommon:ClampString(str, maxCharNum, chineseCount)
  chineseCount = chineseCount or 3
  maxCharNum = maxCharNum or 24
  local resStr = str
  local lenInByte = #str
  local count = 0
  local i = 1
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    if byteCount == 3 then
      count = count + chineseCount
    else
      count = count + 1
    end
    if maxCharNum <= count then
      resStr = string.sub(resStr, 1, i - 1)
      break
    end
  end
  return resStr
end

function UGCCommon:SendTeachingCourseMsg(clickId, isItem)
  if not clickId or not type(clickId) == "number" then
    return
  end
  local switch = UGCGetInst("UGCRemoteConfig"):GetTeachingCourseSwitch()
  if not switch or switch == 0 then
    return
  end
  if UGCModeMgr and UGCModeMgr:IsEditing() and AccountManager:getMultiPlayer() == 0 then
    local modelType = 0
    if UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
      modelType = 1
    elseif UGCModeMgr:GetGameType() == UGCGAMETYPE_HIGH then
      modelType = 2
    end
    local typeId = 0
    if isItem then
      typeId = 25
    else
      local str = "" .. clickId
      local typeStr = string.sub(str, 1, 2)
      typeId = tonumber(typeStr)
    end
    if typeId == 32 then
      modelType = 3
    end
    local config = UGCGetInst("UGCRemoteConfig"):GetConfigByKey("TeachingCourseConfig")
    if config and config[modelType] and config[modelType][typeId] and config[modelType][typeId][clickId] then
      local data = config[modelType][typeId][clickId]
      local idStr = "" .. modelType .. typeId .. clickId
      data.id = tonumber(idStr)
      local count = #data.course
      if data.course and 0 < count then
        for i = 1, count do
          local type = 0
          if data.course[i].url ~= "" then
            local url = data.course[i].url
            local formatStr = string.sub(url, #url - 3, -1)
            if formatStr == ".png" or formatStr == ".jpg" then
              type = 1
            elseif formatStr == ".gif" then
              type = 2
            elseif formatStr == ".mp4" then
              type = 3
            end
          end
          data.course[i].type = type
        end
      end
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.send_teaching_message, data)
    end
  end
end

function UGCCommon:GetIsNewUGCMap()
  local roomDesc = AccountManager:getCurWorldDesc()
  if roomDesc and roomDesc.editorSceneSwitch and roomDesc.editorSceneSwitch == 1 then
    return true
  end
  return false
end

function UGCCommon:UGCStandReportEvent(sID, cID, oID, event, eventTb)
  local owid = G_GetFromMapid()
  eventTb = eventTb or {}
  eventTb.cid = "0"
  if owid then
    eventTb.cid = tostring(owid)
  end
  if sID and type(sID) == "number" then
    sID = tostring(sID)
  end
  standReportEvent(sID, cID, oID, event, eventTb)
end

function UGCCommon:AddComonPackage(nodelay)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_common"
  })
  threadpool:work(function()
    if not nodelay then
      threadpool:wait(1)
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_visualcode"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_icon"
    })
  end)
end

function UGCCommon:SetScrollPaneAndroidParam(glist, pcAppendValue)
  if not glist then
    return
  end
  local ruleId1 = GameBaseSettingUtils.RuleId.GameForDev1
  local ruleId2 = GameBaseSettingUtils.RuleId.GameForDev2
  local val1 = 300
  local val2 = 50
  print("SetScrollPaneAndroidParam", val1, val2)
  local scrollPane = glist:getScrollPane()
  if scrollPane.setMobileRatioLength then
    scrollPane:setMobileRatioLength(val1)
  end
  if scrollPane.setMobileSensitivity then
    scrollPane:setMobileSensitivity(val2)
  end
  if scrollPane.setVelocityAppendValue then
    if GetClientInfo():isPC() then
      scrollPane:setVelocityAppendValue(pcAppendValue or 1.5)
    else
      scrollPane:setVelocityAppendValue(3)
    end
  end
end

function UGCCommon:SetSliderOperateOffset(gSlider)
  if gSlider then
    gSlider = tolua.cast(gSlider, "miniui.GSlider")
    if gSlider and gSlider.setOperateOffset then
      gSlider:setOperateOffset(20, 15)
    end
    if gSlider and gSlider.setMouseWheelEnabled then
      gSlider:setMouseWheelEnabled(false)
    end
  end
end

function UGCCommon:InitRockerPos()
  local scaleX = UIFrameMgr:GetScreenScaleX()
  if scaleX == 0 then
    scaleX = 1
  end
  local scaleY = UIFrameMgr:GetScreenScaleY()
  local edge = UIFrameMgr:GetScreenEdge()
  edge = 0
  local posX = 250 - edge / scaleX
  local posY = 190
  if ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().SetRockerPos then
    ClientGameMgr:getCurGame():SetRockerPos(posX, posY)
  end
end

function UGCCommon:SetRenderItemDrawLevel(item)
  if not item then
    return
  end
end

function UGCCommon:GetWorldDescExKeyValue(key, owid)
  owid = owid or CurWorld:getOWID()
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    return CSOWorldMgr:GetWDescExtValue(owid, key)
  end
  return nil
end

function UGCCommon:SetWorldDescExKeyValue(key, value, owid)
  owid = owid or CurWorld:getOWID()
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    CSOWorldMgr:UpdateWDescExt(owid, key, value)
  end
end

function RegisterBackPackChangeForGLoader(internalID, iconObj)
  GetInst("UGCCommon"):GloaderAddBackPackChangeEvent(internalID, iconObj)
end

function UGCCommon:GloaderAddBackPackChangeEvent(internalID, iconObj)
  if tolua.isnull(iconObj) then
    return
  end
  local customData = iconObj:getCustomData()
  self._gLoaderEventTab[iconObj] = {internalID, customData}
end

function UGCCommon:RegisterBackPackChangeEvent()
  if self._backpackChangeEventKey == nil then
    self._backpackChangeEventKey = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
      NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
      local eventData = GameEventQue:getCurEvent()
      local grid_index = eventData.body.backpack.grid_index
      if grid_index < 0 then
        for iconObj, tab in pairs(self._gLoaderEventTab) do
          local internalID = tab[1]
          local customData = tab[2]
          if tolua.isnull(iconObj) or string.sub(internalID, 1, 2) == "8_" then
            self._gLoaderEventTab[iconObj] = nil
          else
            local id = tonumber(internalID)
            if id and math.floor(id / 1000000) == 0 then
              self._gLoaderEventTab[iconObj] = nil
            elseif customData == iconObj:getCustomData() then
              DEVUISetIconByResId(tolua.cast(iconObj, "fairygui::GLoader"), internalID)
            end
          end
        end
      end
    end)
  end
end

function UGCCommon:UnRegisterBackPackChangeEvent()
  if self._backpackChangeEventKey then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self._backpackChangeEventKey)
    self._backpackChangeEventKey = nil
  end
  self._gLoaderEventTab = {}
end

function UGCCommon:RegisterPhysicsInoutEvent()
  if not self._PhysicsInoutNotifyEventKey then
    self._PhysicsInoutNotifyEventKey = SubscribeGameEvent(nil, GameEventType.PhysicsInoutNotify, function(context)
      NewEventBridgeOldEvent(GameEventType.PhysicsInoutNotify, context)
      self:OnPhysicsInoutEvent()
    end)
  end
end

function UGCCommon:UnregisterPhysicsInoutEvent()
  if self._PhysicsInoutNotifyEventKey then
    UnsubscribeGameEvent(nil, GameEventType.PhysicsInoutNotify, self._PhysicsInoutNotifyEventKey)
    self._PhysicsInoutNotifyEventKey = nil
  end
end

function UGCCommon:OnPhysicsInoutEvent()
  local ge = GameEventQue:getCurEvent()
  if ge.body.gameevent.result == 1 then
    if not GetInst("MiniUIManager"):IsShown("VehicleAssemblyTipsAutoGen") then
      local ctrl = GetInst("MiniUIManager"):GetCtrl("VehicleAssemblyTips")
      if not ctrl then
        GetInst("MiniUIManager"):OpenUI("vehicleTipsFrame", "miniui/miniworld/ugc_vehicleAssembly", "VehicleAssemblyTipsAutoGen", {disableOperateUI = true})
      else
        GetInst("MiniUIManager"):ShowUI("VehicleAssemblyTipsAutoGen")
      end
    end
  elseif ge.body.gameevent.result == 0 and GetInst("MiniUIManager"):IsShown("VehicleAssemblyTipsAutoGen") then
    GetInst("MiniUIManager"):HideUI("VehicleAssemblyTipsAutoGen")
  end
end

function UGCCommon:PlaySound(soundPath, id, lefttype, callback)
  if lefttype == 10 and soundPath == id and string.sub(soundPath, 1, 2) == "s_" then
    GetMusicManager():SetMusicPause(true)
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
      FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(soundPath)
    end
  end
  if soundPath and gFunc_isFileExist(soundPath) then
    GetMusicManager():SetMusicPause(true)
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
    end
    if lefttype == 10 then
      if FmodSoundSystemEX then
        FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(soundPath)
      end
    else
      GetMusicManager():PlayTriggerSound2D(soundPath)
    end
  elseif lefttype == 10 then
    GetInst("ResourceDataManager"):AddDownloadCustomAudioQueue(id, tostring(id), function(...)
      if callback then
        callback(...)
      end
    end)
    return true
  end
  return false
end

function UGCCommon:StopSound(soundPath, lefttype)
  if lefttype == 10 and soundPath and string.sub(soundPath, 1, 2) == "s_" then
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
    end
    return
  end
  if soundPath and gFunc_isFileExist(soundPath) then
    if lefttype == 10 then
      if FmodSoundSystemEX then
        FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
      end
    else
      GetMusicManager():PlayTriggerSound2D(nil)
    end
  end
end

function UGCCommon:GetSoundPath(data)
  if type(data.id) == "string" then
    return data.id
  end
  local def = DefMgr:getSoundDef(data.id)
  if def then
    local soundpath = def.SoundPath
    soundpath = string.gsub(soundpath, "%.", "/")
    local fullpath = "sounds/" .. soundpath .. ".ogg"
    return fullpath
  else
    return GetInst("ResourceDataManager"):GetCustomAudioPathById(data.id)
  end
end

function UGCCommon:DispatchStoreMsgBoxUI(param)
  if isAbroadEvn and isAbroadEvn() then
    getglobal("StoreMsgboxFrame"):SetClientString(param)
  else
    GetInst("StoreMsgBoxFrame"):SetClientString(param)
  end
end

function UGCCommon:DispatchStoreMsgBoxData(code, type)
  if isAbroadEvn and isAbroadEvn() then
    getglobal("StoreMsgboxFrame"):SetClientUserData(code, type)
  else
    GetInst("StoreMsgBoxFrame"):SetClientUserData(code, type)
  end
end
