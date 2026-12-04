curSelectGridIndex = -1
curBattleState = 0
curSelectGridSid = ""
local curPierceState = false
local curPerspectiveState = false

function CancelOperateUI(level)
  local chatinput = getglobal("ChatInputFrame")
  if chatinput:IsShown() then
    chatinput:Hide()
    return true
  end
  local craftframe = getglobal("CraftingTableFrame")
  if craftframe:IsShown() then
    craftframe:Hide()
    return true
  end
  local bpframe = getglobal("BackpackFrame")
  if bpframe:IsShown() then
    bpframe:Hide()
    return true
  end
  local StorageBoxFrame = getglobal("StorageBoxFrame")
  if StorageBoxFrame:IsShown() then
    StorageBoxFrame:Hide()
    return true
  end
  return false
end

function AccelKey_Backpack()
  if IsUGCEditing() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("SceneShotFrameAutoGen") then
    return
  end
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    return
  end
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  if IsUIFrameShown("DeveloperModeSet") then
    return
  end
  if ClientGameMgr:getCurGame():isInGame() then
    if UIEditorDef and UIEditorDef:rootNodeIsExist() and not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.OBJECT) then
      return
    end
    if CurMainPlayer:isInSpectatorMode() == true then
      return
    end
    if not ClientCurGame:isOperateUI() or CancelOperateUI(0) then
    end
    if CurWorld and CurWorld:isGameMakerToolMode() then
      press_btn("ToolModeFrameToolFrameObjLib")
      return
    end
    if IsInHomeLandMap and IsInHomeLandMap() then
      if GetInst("UIManager"):GetCtrl("HomelandBackpack", "uiCtrlOpenList") then
        GetInst("UIManager"):Hide("HomelandBackpack")
      else
        if IsUIFrameShown("HomelandStove") then
          GetInst("UIManager"):Close("HomelandStove")
        end
        GetInst("UIManager"):Open("HomelandBackpack")
      end
    elseif CurWorld:isGodMode() then
      local CreateBackpackFrame = getglobal("CreateBackpackFrame")
      if CreateBackpackFrame:IsShown() then
        CreateBackpackFrame:Hide()
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
        end
      else
        CreateBackpackFrame:Show()
      end
    elseif getglobal("RoleAttrFrame"):IsShown() or GetInst("MiniUIManager"):IsShown("RoleAttrFrame") then
      RoleAttrFrameCloseBtn_OnClick()
    else
      if ClientCurGame:getGameStage() == 4 then
        return
      end
      if not checkCanOpenBackpack() then
        return
      end
      AdventureMode_OperCtrlPanel(1, "AccelKey_Backpack_RoleAttrFrameShow")
    end
    OpenBackpackSandboxEvent()
  end
end

function AccelKey_Backpack_RoleAttrFrameShow()
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    GetInst("RoleAttrManager"):OpenRoleAttrFrame()
  else
    getglobal("RoleAttrFrame"):Show()
  end
  if AccountManager:getCurGuideLevel() == 1 and AccountManager:getCurGuideStep() == 19 then
    FinishNoviceGuideStep(19)
  end
end

function AccelKey_SortBackpack()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if getglobal("RoleAttrFrame"):IsShown() then
    RoleFrameBackpackSortBtn_OnClick()
  elseif GetInst("MiniUIManager"):IsShown("RoleFrame") then
    GetInst("MiniUIManager"):GetCtrl("RoleFrame"):Node_backpackBtn_SortBtnClick()
  elseif getglobal("StorageBoxFrame"):IsShown() then
    StorageBoxFrameTidyBtn_OnClick()
  end
end

function AccelKey_Shift()
  if not CheckPlayerActionState(ENABLE_SNEAK) then
    return
  end
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if CurMainPlayer:getOPWay() == 1 or CurMainPlayer:getOPWay() == 3 then
    return
  end
  if CurMainPlayer:getSneaking() then
    if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
      CurMainPlayer:changeMoveFlag(1, false)
    else
      CurMainPlayer:setSneaking(false)
    end
    getglobal("PlayMainFrameSneak"):DisChecked()
    BPReportSneaking(false)
  else
    if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
      CurMainPlayer:changeMoveFlag(1, true)
    else
      CurMainPlayer:setSneaking(true)
    end
    getglobal("PlayMainFrameSneak"):Checked()
    BPReportSneaking(true)
  end
end

function AccelKey_G()
  Log("AccelKey_G")
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if ClientGameMgr:getCurGame():isInGame() then
    local player = ClientCurGame:getMainPlayer()
    CurMainPlayer:setCurShortcut(player:getCurShortcut())
    local itemId = ClientBackpack:getGridItem(player:getCurShortcut() + ClientBackpack:getShortcutStartIndex())
    if itemId == 11806 and CurWorld and CurWorld:isGodMode() then
      CurMainPlayer:writeLetters(CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex(), "")
    end
    CurMainPlayer:discardItem(player:getCurShortcut() + ClientBackpack:getShortcutStartIndex(), ClientBackpack:getGridNum(player:getCurShortcut() + ClientBackpack:getShortcutStartIndex()))
  end
end

function AccelKey_Q()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  Log("AccelKey_Q")
  local checker_uin = AccountManager:getUin()
  if not IsUserOuterChecker(checker_uin) then
    return
  end
  local player = ClientCurGame:getMainPlayer()
  if player then
    if not curPierceState then
      player:callPierceCommand()
      curPierceState = true
    else
      player:callPierceCloseCommand()
      curPierceState = false
    end
  end
end

function AccelKey_K()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  local checker_uin = AccountManager:getUin()
  if not IsUserOuterChecker(checker_uin) then
    return
  end
  local player = ClientCurGame:getMainPlayer()
  if player then
    if not player:isOpenPierceViewBright() then
      player:setOpenPierceViewBright(true)
    else
      player:setOpenPierceViewBright(false)
    end
  end
end

function AccelKey_E()
  if not GamePlaySubsystem then
    return
  end
  if not curPerspectiveState then
    GamePlaySubsystem:callPerspectivePosCommon(true)
    curPerspectiveState = true
  else
    GamePlaySubsystem:callPerspectivePosCommon(false)
    curPerspectiveState = false
  end
end

function AccelKey_Chat()
  if ClientGameMgr:getCurGame():isInGame() then
    if IsShowTakePhotoMode() then
      return
    end
    if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.INMAP_CHAT_MSG) then
    else
      return
    end
    if checkSafetyIMRoomRef and not checkSafetyIMRoomRef() then
      ShowGameTipsWithoutFilter(GetS(100274))
      return
    end
    if ClientCurGame:getCurOpenContanierIndex() ~= SIGNS_START_INDEX and false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.INMAP_CHAR, AccelKey_Chat) then
      return
    end
    if getglobal("RoomUIFrameCenterChatEdit"):IsShown() then
      UIFrameMgr:setCurEditBox(getglobal("RoomUIFrameCenterChatEdit"))
    elseif not ClientCurGame:isOperateUI() or ClientCurGame:getOperateUICount() == 1 and getglobal("SleepNoticeFrame"):IsShown() then
      if not RoomInteractiveData or not RoomInteractiveData:IsSocialHallRoom() then
        local chatframe = getglobal("ChatInputFrame")
        chatframe:Show()
      end
      CancelSoundMute()
    end
  end
end

function AccelKey_Slash()
  AccelKey_Chat()
end

function AccelKey_ScreenShot()
  if IsShowTakePhotoMode() then
    return
  end
  SnapshotPC:requestSaveSnapshot()
end

function OnSnapshotForPCFinished(data)
  if GameEventQue then
    local msg = "OnSnapshotForPCFinished_" .. GetS(3628) .. " " .. data
    GameEventQue:postChatEvent(0, nil, msg)
  end
end

function IsHideMainMenuFrames()
  local t_MainMenuFrames = {
    {
      fgui = true,
      name = "StoreMsgboxFrame"
    },
    {
      isShowFunc = function()
        return GetInst("MessageBoxFrameMgr"):IsShown()
      end,
      hideFunc = function()
        GetInst("MessageBoxFrameMgr"):CloseUI()
      end
    },
    "BeanConvertFrame",
    "AccountLoginFrame",
    "BindingPhoneEmailFrame",
    "ActivateAccountFrame",
    "FeedBackFrame",
    "NickModifyFrame",
    "GameSetFrame",
    "FriendUIFrame",
    "HomeChestFrameFruitInfo",
    "HomeChestFrameFriend",
    "PokedexFrame",
    "ShareArchiveInfoFrame",
    "ArchiveFilterFrame",
    "RoomFrame",
    "OutGameConfirmFrame"
  }
  for i = 1, #t_MainMenuFrames do
    if type(t_MainMenuFrames[i]) == "table" then
      if t_MainMenuFrames[i].isShowFunc and t_MainMenuFrames[i].isShowFunc() then
        if t_MainMenuFrames[i].hideFunc then
          t_MainMenuFrames[i].hideFunc()
        end
        return true
      elseif t_MainMenuFrames[i].fgui and GetInst("MiniUIManager"):IsShown(t_MainMenuFrames[i].name .. "AutoGen") then
        return true
      end
    else
      local frame = getglobal(t_MainMenuFrames[i])
      if frame and frame:IsShown() then
        if t_MainMenuFrames[i] == "RoomFrame" then
          RoomFrameBackBtn_OnClick()
        else
          frame:Hide()
        end
        return true
      end
    end
  end
  return false
end

function OnWindowLostFocus()
  local context = MNSandbox.SandboxContext()
  context:SetData_Number("result", 1)
  SandboxLua.eventDispatcher:Emit(nil, GameEventType.LostFocus, context)
  if ClientGameMgr:getCurGame():isInGame() and not ClientGameMgr:getCurGame():isOperateUI() and CurWorld and CurWorld:getOWID() ~= NewbieWorldId then
    g_IsShowVideMessageBox = true
    if CurMainPlayer and CurMainPlayer.isSightMode and CurMainPlayer:isSightMode() then
      CurMainPlayer:setSightMode(false)
    end
    GetInst("MessageBoxFrameMgr"):SetClientString("\228\184\162\229\164\177\231\170\151\229\143\163\231\132\166\231\130\185")
  end
  GetInst("UGCCommon"):WindowLostFocus()
end

function SwitchSightMode()
  if ShowBallOperateTipsTime > 0 then
    return
  end
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:IsGuiding() and not guideControl.m_IsShowSightMode then
    getglobal("PcGuideKeySightMode"):Hide()
    return
  end
  local sightmode = getglobal("PcGuideKeySightMode")
  if CurMainPlayer and not CurMainPlayer:isSightMode() then
    if getglobal("PcGuideKeyTips"):IsShown() then
      getglobal("PcGuideKeyTips"):Hide()
    end
    if getglobal("CharacterActionFrame"):IsShown() or UIEditorDef:isShowingDeveloperUI() or g_SelectedUgcBluePrint then
      sightmode:Hide()
    else
      sightmode:Show()
    end
  else
    sightmode:Hide()
  end
  if GetInst("MiniUIManager"):IsShown("CameraFrameAutoGen") and CurMainPlayer then
    if CurMainPlayer:isSightMode() then
      if ClientCurGame then
        ClientCurGame:setOperateUI(false)
      end
    elseif ClientCurGame then
      ClientCurGame:setOperateUI(true)
    end
  end
end

function AccelKey_OEM_3()
  SwitchSightMode()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.clear_shortcut_enter_event)
    HideMTipsInfo()
  end
  if GetInst("MiniUIManager"):GetCtrl("MapEdit") then
    if not CurMainPlayer:isSightMode() then
      GetInst("MiniUIManager"):GetCtrl("MapEdit"):ShowBrushModeParamView(true)
    else
      GetInst("MiniUIManager"):GetCtrl("MapEdit"):ShowBrushModeParamView(false)
    end
  end
end

_G.IgnoreEsc = false

function AccelKey_Escape(isDead)
  local resMainFrame = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if resMainFrame and resMainFrame:IsBagShown() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_bag)
    return
  end
  if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("VisualCodeMainView"):BackBtnCallBack()
    return
  end
  if IgnoreEsc then
    return
  end
  if ClientCurGame == nil then
    return
  end
  if isAbroadEvn() and gIsHideExitUI() and ClientCurGame:isInGame() then
    print("OGC\230\142\165\229\143\163\229\133\179\233\151\173\228\186\134\232\174\190\231\189\174\230\140\137\233\146\174\231\154\132\230\152\190\231\164\186")
    return
  end
  VideoRecordEscCloseFrame()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if IsUIFrameShown("LoadingFrame") then
    return
  end
  if GetInst("MiniUIGuideMgr") and GetInst("MiniUIGuideMgr"):IsInterruptESC() then
    return
  end
  if IsUIFrameShown("GameNoticeFrame") then
    return
  end
  if getglobal("GuideTargetFrame"):IsShown() then
    return
  end
  if getglobal("GuideHollowShade"):IsShown() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("BattleEndFriendList") then
    GetInst("BattleEndFriendListGData"):ClearCache()
    GetInst("MiniUIManager"):CloseUI("BattleEndFriendListAutoGen", true)
    return
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):OnAccelKey_Escape() then
    return
  end
  if IsUIFrameShown("ChatEmojiFrameMask") then
    getglobal("ChatEmojiFrameMask"):Hide()
    return
  end
  if IsUIFrameShown("ChatBackFrameMask") then
    getglobal("ChatBackFrameMask"):Hide()
    return
  end
  if IsUIFrameShown("ActivateAccountFrame") then
    ActivateAccountFrameCloseBtn_OnClick()
    return
  end
  if GetInst("MiniUIManager") then
    if GetInst("MiniUIManager"):IsShown("ScrollingPopTextAutoGen") then
      GetInst("MiniUIManager"):CloseUI("ScrollingPopTextAutoGen")
      return
    end
    if GetInst("MiniUIManager"):IsShown("GrabRedPocketAutoGen") then
      GetInst("MiniUIManager"):CloseUI("GrabRedPocketAutoGen")
      return
    end
    if GetInst("MiniUIManager"):IsShown("SelectFriendAutoGen") then
      GetInst("MiniUIManager"):CloseUI("SelectFriendAutoGen")
      return
    end
    if GetInst("MiniUIManager"):IsShown("RedPocketAutoGen") then
      GetInst("MiniUIManager"):CloseUI("RedPocketAutoGen")
      return
    end
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("MakeComment") then
    GetInst("MiniUIManager"):CloseUI("MakeCommentAutoGen")
    return
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("MapDescShare") then
    GetInst("MiniUIManager"):CloseUI("MapDescShareAutoGen")
    if GetInst("MiniUIManager"):IsShown("ExitGameMenu") then
      GetInst("MiniUIManager"):CloseUI("ExitGameMenuAutoGen")
    end
    if IsUIFrameShown("MiniWorksShareMapFrame") then
      getglobal("MiniWorksShareMapFrame"):Hide()
    end
    return
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("main_player_free") then
    GetInst("MiniUIManager"):CloseUI("main_player_freeAutoGen")
    return
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("GameSprayPaint") then
    GetInst("MiniUIManager"):CloseUI("GameSprayPaintAutoGen")
    return
  end
  if IsUIFrameShown("CommonHelp") then
    GetInst("UIManager"):Close("CommonHelp")
    return
  end
  if IsUIFrameShown("GroupChatInviteFriendFrame") then
    getglobal("GroupChatInviteFriendFrame"):Hide()
    return
  end
  if IsUIFrameShown("GroupFriendFrame") then
    getglobal("GroupFriendFrame"):Hide()
    return
  end
  if IsUIFrameShown("ArchiveRewardFrame") then
    GetInst("UIManager"):GetCtrl("MapReward"):RewardFrameCloseBtnClicked()
    return
  end
  if IsUIFrameShown("MapReward") then
    GetInst("UIManager"):GetCtrl("MapReward"):RewardSelectFrameCloseBtnClicked()
    return
  end
  if IsUIFrameShown("scriptprint") then
    GetInst("UIManager"):GetCtrl("scriptprint"):CloseBtnClicked()
    return
  end
  if IsUIFrameShown("DeveloperEditTriggerVarLib") then
    local curCtrl = GetInst("UIManager"):GetCurCtrl("DeveloperEditTriggerVarLib")
    if curCtrl and curCtrl.CloseBtnClicked then
      curCtrl:CloseBtnClicked()
    end
    return
  end
  if GetInst("MiniUIManager"):IsShown("FunctionSetAutoGen") then
    GetInst("MiniUIManager"):CloseUI("FunctionSetAutoGen")
    return
  end
  if GetInst("SingleEditorFrameManager"):IsShown() then
    if GetInst("MiniUIManager"):IsShown("NewTriggerStoreAutoGen") then
      GetInst("MiniUIManager"):CloseUI("NewTriggerStoreAutoGen")
      return
    end
    if GetInst("MiniUIManager"):IsShown("OriginalChooseAutoGen") then
      GetInst("MiniUIManager"):CloseUI("OriginalChooseAutoGen")
      return
    end
    if GetInst("SingleEditorFrameManager"):GetCtrl() then
      GetInst("SingleEditorFrameManager"):GetCtrl():SingleEditorFrameCloseBtn_OnClick()
    end
    return
  end
  if IsUIFrameShown("ChooseModsFrame") then
    ChooseModsFrameCloseBtn_OnClick()
    return
  end
  if ModsLib_CloseClick() then
    return
  end
  if IsUIFrameShown("InformFrame") then
    InformFrameClose_OnClick()
    return
  end
  if IsUIFrameShown("CSNoticeFrame") then
    getglobal("CSNoticeFrame"):Hide()
    return
  end
  if isDead then
    if IsUIFrameShown("GameSetFrame") then
      getglobal("GameSetFrame"):Hide()
      GetInst("ExitGameMenuInterface"):ShowExit()
      ClientCurGame:setInSetting(true)
    elseif IsUIFrameShown("SetMenuFrame") then
      getglobal("SetMenuFrame"):Hide()
      ClientCurGame:setInSetting(false)
    elseif GetInst("MiniUIManager"):IsShown("ExitGameMenuAutoGen") then
      GetInst("MiniUIManager"):CloseUI("ExitGameMenuAutoGen")
      ClientCurGame:setInSetting(false)
    else
      GetInst("ExitGameMenuInterface"):ShowExit()
      ClientCurGame:setInSetting(true)
    end
    return
  end
  if IsUIFrameShown("FriendChatFrame") then
    getglobal("FriendChatFrame"):Hide()
    return
  end
  if IsUIFrameShown("FriendFrame") then
    getglobal("FriendFrame"):Hide()
    return
  end
  if GetInst("MiniUIManager"):IsShown("npcDialogueFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("npcDialogueFrameAutoGen")
  end
  if IsUIFrameShown("ChooseOrganismFrame") then
    getglobal("ChooseOrganismFrame"):Hide()
    getglobal("CreateMonsterFrame"):Show()
    return
  end
  if IsUIFrameShown("AddTransferDestinationFrame") then
    getglobal("AddTransferDestinationFrame"):Hide()
    getglobal("TransferFrame"):Show()
    return
  end
  local chooseFrameShown = GetInst("MiniUIManager"):IsShown("OriginalChooseAutoGen")
  if IsUIFrameShown("TransferRuleSetFrame") and not chooseFrameShown then
    TransferRuleSetFrameClose()
    return
  end
  if IsUIFrameShown("TransferRuleSetFrame") and chooseFrameShown then
    GetInst("MiniUIManager"):CloseUI("OriginalChooseAutoGen")
    getglobal("TransferRuleSetFrame"):Show()
    getglobal("TransferFrame"):Show()
    return
  end
  if IsUIFrameShown("BookEditorFrame") then
    BookEditorCtrl.AntiActive()
    return
  end
  if IsUIFrameShown("MapFrame") then
    getglobal("MapFrame"):Hide()
    if getkv("Sleep_Notice_Frame_Show") then
      getglobal("SleepNoticeFrame"):Show()
      setkv("Sleep_Notice_Frame_Show", false)
    end
    if getkv("GUN_Magazine_Show") then
      getglobal("GunMagazine"):Show()
      setkv("GUN_Magazine_Show", false)
    end
    return
  end
  if PixelMapInterface and PixelMapInterface:IsShowMiniMap() then
    GetInst("MiniUIManager"):GetCtrl("pixelmap"):OnESCCall()
    return
  end
  if IsUIFrameShown("MultiLangEditFrame") then
    if IsUIFrameShown("TranslatingTipsFrame") then
      return
    else
      MultiLangEditFrameCloseBtn_OnClick()
      return
    end
  end
  if IsNpcShopBuyFrameShown() then
    HideNpcShopBuyFrame()
    return
  end
  if IsUIFrameShown("ActorSelectEditFrame") then
    getglobal("ActorSelectEditFrame"):Hide()
    return
  end
  if IsUIFrameShown("DeveloperEditTriggerDetail") then
    if GetInst("MiniUIManager"):IsShown("PaletteFrameAutoGen") then
      local ctrl = GetInst("MiniUIManager"):GetCtrl("PaletteFrame")
      if ctrl then
        ctrl:CloseBtnClicked()
      end
    end
    local selectctrl = "DeveloperSelectCtrl"
    local selectctrl = GetInst("UIManager"):GetCurCtrl()
    if selectctrl and selectctrl.CloseBtnClicked then
      selectctrl:CloseBtnClicked()
    end
    local ctrlName = "DeveloperEditTriggerDetailCtrl"
    local curCtrl = GetInst("UIManager"):GetCurCtrl()
    if curCtrl and curCtrl.CloseBtnClicked then
      curCtrl:CloseBtnClicked()
    end
    if GetInst("MiniUIManager"):IsShown("NewTriggerStoreAutoGen") then
      GetInst("MiniUIManager"):CloseUI("NewTriggerStoreAutoGen")
    end
    return
  elseif GetInst("MiniUIManager"):IsShown("EditScriptAutoGen") then
    GetInst("MiniUIManager"):CloseUI("EditScriptAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("ObjInfoEditAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ObjInfoEditAutoGen")
    if not CurMainPlayer:isSightMode() then
      CurMainPlayer:setSightMode(true)
    end
    return
  end
  if IsUIFrameShown("MapRuleStartSettingIntroduceEdit") then
    getglobal("MapRuleStartSettingIntroduceEdit"):Hide()
    return
  end
  if IsUIFrameShown("GameStartShowMapIntroduce") then
    press_btn("GameStartShowMapIntroduceCloseBtn")
    return
  end
  if IsUIFrameShown("SelectTeamFrame") then
    press_btn("SelectTeamFrameFooterRandomBtn")
    return
  end
  if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
    local curCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if curCtrl then
      local developerEditTrigger = GetInst("UIManager"):GetCtrl("DeveloperEditTrigger")
      if developerEditTrigger and developerEditTrigger:GetRemarkIsShown() then
        developerEditTrigger:RemarkSetPanelClose()
        return
      elseif GetInst("UIManager"):GetCtrl("MapRuleTeamEdit") then
        local mapRuleSetCtrl = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit")
        if mapRuleSetCtrl and mapRuleSetCtrl:getEditPageIsShow() then
          mapRuleSetCtrl:Close()
        end
      else
        curCtrl:OnCloseOuter()
      end
    end
    return
  end
  if IsUIFrameShown("ArchiveInfoFrameEx") then
    GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    return
  end
  if GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail") then
    GetInst("MiniUIManager"):CloseUI("ArchiveInfoDetailAutoGen")
    return
  end
  if IsUIFrameShown("ShopItemBuy") then
    GetInst("UIManager"):Close("ShopItemBuy")
    return
  end
  if IsUIFrameShown("ShopAdNpc") then
    GetInst("UIManager"):GetCtrl("ShopAdNpc"):CloseBtn_OnClick(true)
    return
  end
  if getglobal("ProductShopPanel") and getglobal("ProductShopPanel"):IsShown() then
    getglobal("ProductShopPanel"):Hide()
  end
  if IsUIFrameShown("ShopSkinDisplay") then
    local mvcFrame = GetInst("UIManager"):GetCtrl("ShopSkinDisplay")
    mvcFrame:CloseBtnClicked()
    return
  end
  if GetInst("MiniUIManager"):IsShown("StoreSkinDetailPage") then
    GetInst("MiniUIManager"):CloseUI("StoreSkinDetailPageAutoGen")
    return
  end
  if IsUIFrameShown("ShopRechargeGuide") then
    local mvcFrame = GetInst("UIManager"):GetCtrl("ShopRechargeGuide")
    mvcFrame:CloseBtnClicked()
    return
  end
  if GetInst("MiniUIManager"):IsShown("weaponGain") then
    GetInst("MiniUIManager"):CloseUI("weaponGainAutoGen")
    return
  end
  if IsUIFrameShown("ShareOnOptionMenuFrame") then
    getglobal("ShareOnOptionMenuFrame"):Hide()
    return
  end
  if GetInst("MiniUIManager"):IsShown("weaponSkinDetail") then
    GetInst("MiniUIManager"):CloseUI("weaponSkinDetailAutoGen")
    return
  end
  if GetInst("MiniUIManager"):IsShown("main_birthday_party_box") then
    GetInst("MiniUIManager"):CloseUI("main_birthday_party_boxAutoGen", true)
    return
  end
  if GetInst("MiniUIManager"):IsShown("StoreActionDetail") then
    GetInst("MiniUIManager"):CloseUI("StoreActionDetailAutoGen")
    return
  end
  if IsUIFrameShown("Shop") then
    local mvcFrame = GetInst("UIManager"):GetCtrl("Shop")
    mvcFrame:CloseBtnClicked()
    return
  end
  if GetInst("MiniUIManager"):IsShown("StoreMountsDetailspage") then
    GetInst("MiniUIManager"):CloseUI("StoreMountsDetailspageAutoGen")
    return
  end
  if GetInst("MiniUIManager"):IsShown("StoreMountsDetailspageNew") then
    GetInst("MiniUIManager"):CloseUI("StoreMountsDetailspageNewAutoGen")
    return
  end
  if IsUIFrameShown("Shop") then
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
    return
  end
  if GetInst("MiniUIManager"):IsShown("Store") then
    GetInst("StoreViewSwitcher"):CloseStoreSystem()
    return
  end
  if IsUIFrameShown("ResourceShopItemDetail") then
    local mvcFrame = GetInst("UIManager"):GetCtrl("ResourceShopItemDetail")
    mvcFrame:CloseBtnClicked()
    return
  end
  if IsUIFrameShown("ResourceShopKindSelect") then
    GetInst("UIManager"):Close("ResourceShopKindSelect")
    return
  end
  if IsUIFrameShown("ResourceShopPluginSelect") then
    GetInst("UIManager"):Close("ResourceShopPluginSelect")
    return
  end
  if IsUIFrameShown("ResourceShop") then
    local mvcFrame = GetInst("UIManager"):GetCtrl("ResourceShop")
    mvcFrame:CloseBtnClicked()
    return
  end
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    getglobal("MapRuleStartSettingScreenShotFrame"):Hide()
    return
  end
  if IsUIFrameShown("QQWeChatLoginPC") then
    GetInst("UIManager"):Close("QQWeChatLoginPC")
    return
  end
  if IsUIFrameShown("ComeBackFrame") then
    GetInst("UIManager"):Close("ComeBackFrame")
    return
  end
  if IsUIFrameShown("NewComeBackFrame") then
    GetInst("UIManager"):Close("NewComeBackFrame")
    return
  end
  if IsUIFrameShown("ComeBackEntrance") then
    GetInst("UIManager"):Close("ComeBackEntrance")
    return
  end
  if IsUIFrameShown("NewComeBackEntrance") then
    GetInst("UIManager"):Close("NewComeBackEntrance")
    return
  end
  if IsUIFrameShown("MobInteractBackpack") then
    GetInst("UIManager"):Close("MobInteractBackpack")
    return
  end
  if GetInst("MiniUIManager"):IsShown("TopPurchaseInMapAutoGen") then
    GetInst("MiniUIManager"):CloseUI("TopPurchaseInMapAutoGen")
    return
  end
  if GetInst("MiniUIManager"):IsShown("TriggerAdInMapAutoGen") then
    GetInst("MiniUIManager"):CloseUI("TriggerAdInMapAutoGen")
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    if IsUIFrameShown("HomeChestFrameFriend") and HomeChestFrameFriendListCloseBtn_OnClick then
      HomeChestFrameFriendListCloseBtn_OnClick()
      return
    end
    if IsUIFrameShown("HomeChestFrame") and HomeChestFrameBackBtn_OnClick then
      HomeChestFrameBackBtn_OnClick()
      return
    end
    if GetInst("MiniUIManager"):GetCtrl("FruitMain") then
      GetInst("MiniUIManager"):CloseUI("FruitMainAutoGen", true)
      return
    end
  end
  if IsUIFrameShown("Craft") then
    GetInst("UIManager"):GetCtrl("Craft"):CloseBtnClicked()
    return
  end
  if GetInst("MiniUIManager"):IsShown("PotFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("PotFrameAutoGen", true)
    return
  end
  if GetInst("MiniUIManager"):GetUI("MiniUIRiddlesMain") then
    GetInst("MiniUIManager"):CloseUI("MiniUIRiddlesMain")
    return
  end
  if GetInst("MiniUIManager"):GetUI("ForseGuideMain") and WorldMgr and WorldMgr.getGameMode and WorldMgr:getGameMode() ~= g_WorldType.OWTYPE_CREATE then
    MessageBox(5, GetS(86034), function(btn)
      if btn == "left" then
        local guideControl = GetInst("ForceGuideStepControl")
        if guideControl then
          guideControl:ExitGuide()
        end
      end
    end)
    return
  end
  if GetInst("MiniUIManager"):GetCtrl("SpecialItem") then
    local isVisible = GetInst("MiniUIManager"):GetCtrl("SpecialItem"):IsSpecilaItemSelectViewVisible()
    if isVisible then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_specialitem_select_view)
      return
    end
  end
  if ClientGameMgr:getCurGame():isInGame() then
    local t_HideFrame = {
      "HomeChestFrame",
      "PokedexFrame",
      "DeveloperModeSet"
    }
    for _, v in pairs(t_HideFrame) do
      local hideui = getglobal(v)
      if hideui and hideui:IsShown() then
        return
      end
    end
    local t_NewHideFrame = {
      "GameSettlementAutoGen",
      "ModsLibPkgAutoGen"
    }
    for _, v in pairs(t_NewHideFrame) do
      if GetInst("MiniUIManager"):IsShown(v) then
        return
      end
    end
    if CurWorld:isGameMakerMode() and CurWorld:isGameMakerToolMode() then
      if IsUIFrameShown("ToolModeFrameRevertBtn") then
        press_btn("ToolModeFrameRevertBtn")
        return
      end
      if GetInst("MiniUIManager"):IsShown("DisplayBoardMainAutoGen") then
        GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
        if not IsUIFrameShown("ToolObjLib") and TriggerObjLibMgr and TriggerObjLibMgr.getDisplayBoardMgr then
          local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
          if boardmgr and boardmgr.ShowDisplayBoardSelectView then
            boardmgr:ShowDisplayBoardSelectView()
          end
        end
        return
      end
      if IsUIFrameShown("ToolObjLib") then
        press_btn("ToolObjLibBodyCloseBtn")
        return
      end
    end
    if getglobal("AltarAwardsEdit"):IsShown() then
      GetInst("UIManager"):GetCtrl("AltarAwardsEdit"):CloseBtnClicked()
      return
    end
    if UIEditorDef and UIEditorDef:escBtnClick() then
      return
    end
    if GetInst("MiniUIManager"):IsShown("main_cameraAutoGen") then
      local node = GetInst("MiniUIManager"):GetUI("main_cameraAutoGen")
      if not (node and node.ctrl) or not node.ctrl.view then
        return
      end
      node.ctrl:Btn_closeClick()
      return
    end
  end
  if ClientCurGame:getName() == "SurviveGame" or ClientCurGame:getName() == "GameSurviveRecord" or ClientCurGame:getName() == "UGCModeGame" then
    if CurWorld:getOWID() == NewbieWorldId or CurWorld:getOWID() == NewbieWorldId2 then
      PlayMainFrameGuideSkip_OnClick()
    elseif GetIWorldConfig():getGameData("hideui") == 1 then
      AccelKey_HideUIToggle()
      return
    elseif GetInst("MiniUIManager"):IsShown("PaletteFrameAutoGen") then
      GetInst("MiniUIManager"):CloseUI("PaletteFrameAutoGen")
    elseif IsUIFrameShown("lettersFramePage") then
      GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):Btn_CloseClick()
      UIFrameMgr:setCurEditBox(nil)
    elseif IsUIFrameShown("ShopWareInfo") then
      GetInst("UIManager"):Close("ShopWareInfo")
    elseif IsUIFrameShown("Shop") then
      local mvcFrame = GetInst("UIManager"):GetCtrl("Shop")
      mvcFrame:CloseBtnClicked()
    elseif IsUIFrameShown("CreateBackpackFrame") then
      getglobal("CreateBackpackFrame"):Hide()
      UIFrameMgr:setCurEditBox(nil)
      if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
        GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
      end
    elseif IsUIFrameShown("BattleEndFrame") then
      return
    elseif GetInst("MiniUIManager"):IsShown("CameraFrameAutoGen") then
      GetInst("MiniUIManager"):CloseUI("CameraFrameAutoGen")
    elseif IsUIFrameShown("InstructionParserFrame") then
      getglobal("InstructionParserFrame"):Hide()
      if IsUIFrameShown("MItemTipsFrame") then
        getglobal("MItemTipsFrame"):Hide()
      end
    elseif IsUIFrameShown("SignalParserFrame") then
      SignalParserFrameCloseBtn_OnClick()
    elseif IsUIFrameShown("EncryptFrame") then
      EncryptFrameCloseBtn_OnClick()
    elseif IsUIFrameShown("ResourceCenterMoveFile") then
      GetInst("UIManager"):Close("ResourceCenterMoveFile")
    elseif IsUIFrameShown("ResourceCenterSelectFolder") then
      GetInst("UIManager"):Close("ResourceCenterSelectFolder")
    elseif IsUIFrameShown("ResourceCenter") then
      GetInst("UIManager"):GetCtrl("ResourceCenter"):OnEscape()
    elseif IsUIFrameShown("SetMenuFrame") then
      getglobal("SetMenuFrame"):Hide()
      ClientCurGame:setInSetting(false)
    elseif GetInst("MiniUIManager"):IsShown("ExitGameMenu") then
      GetInst("MiniUIManager"):CloseUI("ExitGameMenuAutoGen")
      ClientCurGame:setInSetting(false)
    elseif IsUIFrameShown("ActionLibraryFrame") then
      getglobal("ActionLibraryFrame"):Hide()
      if not CurMainPlayer:isSightMode() then
        CurMainPlayer:setSightMode(true)
      end
    elseif IsUIFrameShown("BookFrame") then
      BookFrameCloseBtn_OnClick()
    elseif IsUIFrameShown("ContainerSensorValue") then
      GetInst("UIManager"):GetCtrl("ContainerSensorValue"):CloseBtnClicked()
    elseif GetInst("MiniUIManager"):IsShown("TombStoneFramePageAutoGen") then
      GetInst("MiniUIManager"):CloseUI("TombStoneFramePageAutoGen")
    else
      if IsInHomeLandMap and IsInHomeLandMap() then
        if CurMainPlayer and GetClientInfo():isPC() then
          CurMainPlayer:setActionInputActive(true)
          CurMainPlayer:setMoveInputActive(true)
        end
        if IsUIFrameShown("PetMaterials") then
          GetInst("UIManager"):GetCtrl("PetMaterials"):CloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("PetSelect") then
          GetInst("UIManager"):GetCtrl("PetSelect"):CloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("PetNickModifyFrame") then
          getglobal("PetNickModifyFrame"):Hide()
          return
        end
        if IsUIFrameShown("FoodSelect") then
          GetInst("UIManager"):GetCtrl("FoodSelect"):CloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("PetNest") then
          GetInst("UIManager"):GetCtrl("PetNest"):CloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("PetExplore") then
          GetInst("UIManager"):GetCtrl("PetExplore"):CloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("PetSynthesis") then
          GetInst("UIManager"):GetCtrl("PetSynthesis"):CloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("HomeLevel") then
          GetInst("UIManager"):GetCtrl("HomeLevel"):CloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("HomelandShop") then
          GetInst("UIManager"):GetCtrl("HomelandShop"):CloseBtnClicked()
          return
        end
        if IsUIFrameShown("HomelandSell") then
          GetInst("UIManager"):GetCtrl("HomelandSell"):CloseBtnClicked()
          return
        end
        if IsUIFrameShown("HomelandBackpack") then
          GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackCloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("MysticalShop") then
          GetInst("UIManager"):GetCtrl("MysticalShop"):CloseBtnClicked()
          return
        end
        if IsUIFrameShown("FarmShop") then
          GetInst("UIManager"):GetCtrl("FarmShop"):CloseBtnClicked()
          return
        end
        if IsUIFrameShown("FarmlandUnlock") then
          GetInst("UIManager"):GetCtrl("FarmlandUnlock"):CloseBtnClicked()
          return
        end
        if IsUIFrameShown("RoomUIFrame") then
          RoomUIFrameCloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("HomelandStove") then
          GetInst("UIManager"):GetCtrl("HomelandStove"):HomelandStoveCloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("HomelandArchive") then
          GetInst("UIManager"):GetCtrl("HomelandArchive"):HomelandArchiveCloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("HomeEventRecord") then
          GetInst("UIManager"):GetCtrl("HomeEventRecord"):CloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("HomeLandChat") then
          GetInst("UIManager"):GetCtrl("HomeLandChat"):CloseBtnClicked()
          return
        end
        if IsUIFrameShown("HomeLandSysSet") then
          GetInst("UIManager"):GetCtrl("HomeLandSysSet"):CloseBtnClicked()
          return
        end
        if getglobal("GameSetFrame"):IsShown() then
          getglobal("GameSetFrame"):Hide()
          return
        end
        if IsUIFrameShown("HomeProducer") then
          GetInst("UIManager"):GetCtrl("HomeProducer"):HomeProducerClose_OnClick()
          return
        end
        if IsUIFrameShown("HomelandFodder") then
          GetInst("UIManager"):GetCtrl("HomelandFodder"):HomelandFodderCloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("HomelandRankUpgrade") then
          GetInst("UIManager"):GetCtrl("HomelandRankUpgrade"):HomelandRankUpgradeCloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("PetNest") then
          GetInst("UIManager"):GetCtrl("PetNest"):CloseBtn_OnClick()
          return
        end
        if IsUIFrameShown("PetExplore") then
          GetInst("UIManager"):GetCtrl("PetExplore"):CloseBtn_OnClick()
          return
        end
        if GetInst("MiniUIManager"):GetUI("MiniUIHomelandMenuMain") then
          GetInst("MiniUIManager"):CloseUI("MiniUIHomelandMenuMain")
          return
        end
        if GetInst("MiniUIManager"):GetUI("MiniUIHomelandUpgradeMain") then
          GetInst("MiniUIManager"):CloseUI("MiniUIHomelandUpgradeMain")
          return
        end
        if GetInst("MiniUIManager"):GetUI("MiniUIHomelandUpgradeDetailMain") then
          GetInst("MiniUIManager"):CloseUI("MiniUIHomelandUpgradeDetailMain")
          return
        end
        if GetInst("MiniUIManager"):GetUI("MiniUIFurnitureMain") then
          GetInst("MiniUIManager"):CloseUI("MiniUIFurnitureMain")
          return
        end
        if GetInst("MiniUIManager"):GetUI("MiniUISpecialFurnitureMain") then
          GetInst("MiniUIManager"):CloseUI("MiniUISpecialFurnitureMain")
          return
        end
        if GetInst("MiniUIManager"):GetUI("MiniUITaskMain") then
          GetInst("MiniUIManager"):CloseUI("MiniUITaskMain")
          return
        end
        if getglobal("HomeMainMorePanel"):IsShown() then
          GetInst("UIManager"):GetCtrl("HomeMain"):CloseMorePanel_OnClick()
          return
        else
          GetInst("UIManager"):GetCtrl("HomeMain"):MoreSetting_OnClick()
          return
        end
      end
      if ClientCurGame:isOperateUI() then
        if IsUIFrameShown("RoleFrame") then
          getglobal("RoleFrame"):Hide()
        end
        if IsUIFrameShown("ActorEditFrame") then
          ActorEditFrameCloseBtn_OnClick()
        end
        if IsUIFrameShown("FullyCustomModelSelect") then
          GetInst("UIManager"):GetCtrl("FullyCustomModelSelect"):CloseBtnClicked()
        end
        if IsUIFrameShown("FullyCustomModelEditor") then
          GetInst("UIManager"):GetCtrl("FullyCustomModelEditor"):CloseBtnClicked()
        end
        if IsUIFrameShown("Furnace") then
          GetInst("UIManager"):GetCtrl("Furnace"):CloseBtnClicked()
        end
        HideAllFrame(nil, false)
        getglobal("RoleAttrFrame"):Hide()
        getglobal("BackpackFrameMakeFrame"):Hide()
        getglobal("ChooseEnchantFrame"):Hide()
        getglobal("EnchantFrame"):Hide()
        if getglobal("CreateRoomFrame") then
          getglobal("CreateRoomFrame"):Hide()
        end
        GetInst("CloudPortalInterface"):SetShowPanel(false, 2)
      else
        if GetInst("MiniUIManager"):IsShown("UgcBluePrintListAutoGen") then
          GetInst("MiniUIManager"):CloseUI("UgcBluePrintListAutoGen")
          return
        end
        if IsUIFrameShown("UgcBluePrintFrame") then
          UgcBluePrintEsc()
          return
        end
        if not CurMainPlayer:isSightMode() then
          CurMainPlayer:setSightMode(true)
        else
          GetInst("ExitGameMenuInterface"):ShowExit()
          ClientCurGame:setInSetting(true)
        end
        getglobal("PcGuideKeySightMode"):Hide()
      end
    end
  elseif ClientCurGame:getName() ~= "MainMenuStage" or GetInst("MiniUIManager"):GetUI("MiniUILoginHomeMain") or GetInst("MiniUIManager"):GetUI("login_homepageAutoGen") then
  elseif IsUIFrameShown("SetMenuFrame") then
    getglobal("SetMenuFrame"):Hide()
  elseif not IsHideMainMenuFrames() then
    GetInst("ExitGameMenuInterface"):ShowExit()
  end
  if IsUIFrameShown("DeveloperStoreBuyItemFrame") then
    DeveloperStoreBuyItemFrameCloseBtn_OnClick()
    return
  end
end

function AccelKey_Space()
  if ClientGameMgr:getCurGame():isInGame() and CurWorld:getOWID() == NewbieWorldId then
    if getglobal("NoviceStoryFrame"):IsShown() then
      ConinuePlot()
    elseif getglobal("GuideHollowShade"):IsShown() then
      GuideHollowShade_OnClick()
    elseif getglobal("PCInstructionsFrame"):IsShown() then
      PCInstructionsFrameContentCloseBtn_OnClick()
    end
  end
  if getglobal("LobbyFrameNoviceEnterWorldFrame"):IsShown() then
    NoviceEnterWorldFrame_OnClick()
  end
end

function AccelKey_Left()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if ClientGameMgr:getCurGame():isInGame() and CurWorld:getOWID() == NewbieWorldId and getglobal("PCInstructionsFrame"):IsShown() then
    PCInstructionsFrameContentLeftBtn_OnClick()
  end
end

function AccelKey_HideUIToggle()
  if getglobal("FullyCustomModelSelect"):IsShown() or getglobal("FullyCustomModelEditor"):IsShown() then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    return
  end
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  local state = GetIWorldConfig():getGameData("hideui")
  if state == 1 then
    state = 0
  else
    state = 1
    if MiniUI_GameSettlement.IsShown() then
      curBattleState = 1
    elseif GetInst("MiniUIManager"):IsShown("BattleDeathFrameAutoGen") then
      curBattleState = 2
    elseif GetInst("MiniUIManager"):IsShown("BattleEndShadeFrameAutoGen") then
      curBattleState = 3
    elseif GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") then
      curBattleState = 4
    else
      curBattleState = 0
    end
  end
  GetIWorldConfig():setGameData("hideui", state)
  if state == 1 then
    getglobal("GameSetFrame"):Hide()
    HideAllUI()
    if SceneEditorUIInterface then
      SceneEditorUIInterface:HideRootNode()
    end
  elseif state == 0 then
    for i = 1, #t_UIName do
      local frame = getglobal(t_UIName[i])
      frame:Show()
    end
    if SceneEditorUIInterface then
      SceneEditorUIInterface:ShowRootNode()
      if IsUGCEditingHighMode() then
        GetInst("UGCCommon"):AfterHideAllUI()
        PlayMainFrameUIShow()
        GetInst("UGCCommon"):RefreshEditUI()
      end
    end
    local mvcFrame = GetInst("UIManager"):GetCtrl("StarStationInfo")
    if mvcFrame then
      local param = mvcFrame.model:GetIncomingParam()
      if CurMainPlayer and CurMainPlayer:isSittingInStarStationCabin() then
        GetInst("UIManager"):Open("StarStationInfo", param)
      end
    end
    if IsInHomeLandMap and IsInHomeLandMap() then
      getglobal("GongNengFrame"):Hide()
    end
    if IsUGCEditingHighMode() then
      getglobal("GongNengFrame"):Hide()
    end
    getglobal("GameSetFrame"):Hide()
    getglobal("UIHideFrame"):Hide()
    CurMainPlayer:setUIHide(false)
    if curBattleState == 1 or curBattleState == 3 then
      MiniUI_GameSettlement.ShowUI()
    elseif curBattleState == 2 then
      GetInst("MiniUIManager"):ShowUI("BattleDeathFrameAutoGen")
    elseif curBattleState == 4 then
      GetInst("MiniUIManager"):ShowUI("DeathFrameAutoGen")
    end
    if MapEditManager:GetIsStartEdit() then
      GetInst("MiniUIManager"):ShowUI("MapEditAutoGen")
      HideAllFrameMiniUI("MapEditAutoGen", true)
    end
  end
  ClientMgrAppalyGameSetData()
end

function AccelKey_Right()
  if ClientGameMgr:getCurGame():isInGame() and CurWorld:getOWID() == NewbieWorldId and getglobal("PCInstructionsFrame"):IsShown() then
    PCInstructionsFrameContentRightBtn_OnClick()
  end
end

function AccelKey_Alt()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if getglobal("MItemTipsFrame"):IsShown() then
    if getglobal("MItemTipsFrameAltTitle"):IsShown() then
      getglobal("MItemTipsFrame"):SetClientID(1)
      UpdateMItemTipsFrameInfo()
    else
      getglobal("MItemTipsFrame"):Hide()
    end
  end
end

function AccelKey_Map_Old()
  if GetRecordPkgManager():isRecordPlaying() or IsInHomeLandMap() then
    return
  end
  if IsUIFrameShown("DeveloperModeSet") then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
    return
  end
  CurMainPlayer:setSightMode(true)
  if getglobal("MapFrame"):IsShown() then
    getglobal("MapFrame"):Hide()
    if getkv("Sleep_Notice_Frame_Show") then
      getglobal("SleepNoticeFrame"):Show()
      setkv("Sleep_Notice_Frame_Show", false)
    end
    if getkv("GUN_Magazine_Show") then
      getglobal("GunMagazine"):Show()
      setkv("GUN_Magazine_Show", false)
    end
  else
    if GetInst("MiniUIManager"):IsShown("SceneShotFrameAutoGen") then
      return
    end
    if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
      return
    end
    if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
      return
    end
    CurMainPlayer:setSightMode(false)
    CompassOpenMap_OnClick()
  end
end

function AccelKey_Map()
  if UIEditorDef and UIEditorDef:rootNodeIsExist() and not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
    return
  end
  if not PixelMapInterface:UseNewSmallMap() then
    AccelKey_Map_Old()
    return
  end
  if GetRecordPkgManager():isRecordPlaying() or IsInHomeLandMap() then
    return
  end
  if IsUIFrameShown("DeveloperModeSet") then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
    return
  end
  if PixelMapInterface:IsShowMiniMap() then
    PixelMapInterface:HideMiniMap()
  elseif IsUIFrameShown("MapFrame") then
    getglobal("MapFrame"):Hide()
  else
    if GetInst("MiniUIManager"):IsShown("SceneShotFrameAutoGen") then
      return
    end
    if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
      return
    end
    if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
      return
    end
    PixelMapInterface:ShowMiniMap()
  end
end

function AccelKey_RuleSet()
  if IsUIFrameShown("DeveloperModeSet") then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if IsUIFrameShown("FriendFrame") then
    getglobal("FriendFrame"):Hide()
  end
  if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
    local curCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if curCtrl then
      curCtrl:CloseBtnClicked()
    end
  elseif IsUIFrameShown("GongNengFrameRuleSetGNBtn") then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/commonTexture"
    })
    GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
  end
end

function AccelKey_Number(n)
  if not ClientGameMgr:getCurGame():isInGame() then
    return
  end
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:IsGuiding() and guideControl:GetShortCutIndex() ~= n then
    return
  end
  if CurMainPlayer then
    local attrib = CurMainPlayer:getLivingAttrib()
    if attrib and attrib:getBuffEffectBankInfo(2034) then
      return
    end
  end
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc and worldDesc.worldtype == 9 then
    Log("Is Record Map:")
    if 1 <= n and n <= 7 then
      if GetRecordPkgManager():isEdit() then
        local replayTheater = GetInst("MiniUIManager"):GetCtrl("ReplayTheater")
        if GetInst("MiniUIManager"):IsShown("ReplayTheaterAutoGen") and replayTheater then
          if n == 2 then
            replayTheater:OnAccelKeyPreviewVideo()
          else
            replayTheater:ShortcutItemOnClick(n)
          end
        end
      elseif n == 1 then
        local replayTheater = GetInst("MiniUIManager"):GetCtrl("ReplayTheater")
        if GetInst("MiniUIManager"):IsShown("ReplayTheaterAutoGen") and replayTheater then
          replayTheater:ShortcutItemOnClick(n)
        end
      end
      return
    end
  end
  if CurWorld and CurWorld:isGameMakerToolMode() then
    if getglobal("ToolModeFrameRevertBtn"):IsShown() then
      return
    end
    if not GetInst("UIManager"):GetCtrl("ToolModeFrame"):CanSwitchToolMode() then
      return
    end
    local on = true
    if isAbroadEvn() and ns_version then
      on = check_apiid_ver_conditions(ns_version.display_board_switch, false)
    end
    if n == 1 then
      press_btn("ToolModeFrameToolFrameArea")
    elseif n == 2 then
      press_btn("ToolModeFrameToolFramePosition")
    elseif n == 3 then
      press_btn("ToolModeFrameToolFrameActor")
    elseif n == 4 and on then
      press_btn("ToolModeFrameToolFrameDisplayBoard")
    end
    return
  end
  if ClientCurGame:isOperateUI() then
    if CurSelectGridIndex < 0 then
      return
    end
    srcindex = n - 1 + ClientBackpack:getShortcutStartIndex()
    if getglobal("CreateBackpackFrame"):IsShown() or not ResourceCenterNewVersionSwitch and getglobal("MapModelLibFrame"):IsShown() or ResourceCenterNewVersionSwitch and HasUIFrame("ResourceCenter") and getglobal("ResourceCenter"):IsShown() then
      local itemId = CurSelectGridIndex + 1
      local itemDef = ItemDefCsv:get(itemId)
      if 0 < itemDef.UnlockFlag then
        local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
        if not unlock then
          ShowItemUnLockTips(hasUnlockInfo)
          return
        end
      end
      if CurWorld and CurWorld:isGodMode() then
        local itemId = ClientBackpack:getGridItem(srcindex)
        if itemId == 11806 then
          CurMainPlayer:removeLetter(srcindex)
        elseif itemId == ITEM_BLUEPRINT then
          CurMainPlayer:removeWorldStringByGridIndex(srcindex, ITEM_BLUEPRINT, BLUE_PRINT)
        elseif itemId == ITEM_INSTRUCTION then
          CurMainPlayer:removeWorldStringByGridIndex(srcindex, ITEM_INSTRUCTION, WSB_INSTRUCTION_CHIP)
        elseif itemId == ITEM_BOOK then
          CurMainPlayer:removeWorldStringByGridIndex(srcindex, ITEM_BOOK, BOOK)
        end
      end
      CurMainPlayer:setItem(itemId, srcindex)
      if not ResourceCenterNewVersionSwitch and getglobal("MapModelLibFrame"):IsShown() or ResourceCenterNewVersionSwitch and HasUIFrame("ResourceCenter") and getglobal("ResourceCenter"):IsShown() then
        statisticsUIInGame(30018, EnterRoomType)
      end
      SwapBlinkBtnName = "CreateBackpackFrameShortcutGrid" .. n
    elseif getglobal("HomelandBackpack"):IsShown() then
      local itemId = CurSelectGridIndex + 1
      local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId, true)
      if not homeItemDef then
        ShowGameTips(GetS(4028))
        return
      end
      local itemDef = ItemDefCsv:get(itemId)
      if not itemDef then
        return
      end
      local hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemId)
      if hasNum <= 0 then
        hasNum = 1
      end
      CurMainPlayer:setItem(itemId, srcindex, hasNum, curSelectGridSid)
      for i = 1, MAX_SHORTCUT do
        local ShortcutGrid = "HomelandBackpackShortcutGrid" .. i
        local blinkTexture = getglobal(ShortcutGrid .. "Check")
        if i ~= n and blinkTexture:IsShown() then
          blinkTexture:Hide()
        end
      end
      SwapBlinkBtnName = "HomelandBackpackShortcutGrid" .. n
    elseif getglobal("RoleFrame"):IsShown() or GetInst("MiniUIManager"):IsShown("RoleFrame") or getglobal("StorageBoxFrame"):IsShown() then
      srcnum = ClientBackpack:getGridNum(srcindex)
      if 0 < srcnum or 0 < ClientBackpack:getGridNum(CurSelectGridIndex) then
        if 0 < srcnum and IsGridIndexType(CurSelectGridIndex, EQUIP_START_INDEX) and not CanPutEquipItem(srcindex, CurSelectGridIndex) then
          return false
        end
        CurMainPlayer:swapItem(srcindex, CurSelectGridIndex)
      end
    end
    if getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):Hide()
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_item_tips_close)
  elseif CurMainPlayer:isInSpectatorMode() == true then
    if n == 1 then
      SpectatorLastPlayerBtn_OnClick()
    elseif n == 2 then
      SpectatorNextPlayerBtn_OnClick()
    elseif n == 3 and (ClientCurGame:getRuleOptionVal(41) == 2 or CurMainPlayer:getSpectatorMode() == 2) then
      SpectatorSwitchTypeBtn_OnClick()
    end
  else
    if CurMainPlayer:isShapeShift() then
      return
    end
    if GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain") and GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):GetScheduleKey() ~= nil then
      return
    end
    if not IsUGCEditing() or UGCModeMgr:GetGameType() ~= UGCGAMETYPE_BUILD then
      CurMainPlayer:setCurShortcut(n - 1)
    end
    if CurWorld:getOWID() == NewbieWorldId and n == 1 then
      CheckNoviceGuideProcess()
    end
  end
end

function AccelKey_Num0()
  AccelKey_Number(10)
end

function AccelKey_Num1()
  AccelKey_Number(1)
end

function AccelKey_Num2()
  AccelKey_Number(2)
end

function AccelKey_Num3()
  AccelKey_Number(3)
end

function AccelKey_Num4()
  AccelKey_Number(4)
end

function AccelKey_Num5()
  AccelKey_Number(5)
end

function AccelKey_Num6()
  AccelKey_Number(6)
end

function AccelKey_Num7()
  AccelKey_Number(7)
end

function AccelKey_Num8()
  AccelKey_Number(8)
end

function AccelKey_Num9()
  AccelKey_Number(9)
end

function AccelKey_MicSwitch()
  if IsInHomeLandMap() then
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  if isAbroadEvn() and IsProtectMode() then
    standReportEvent(1003, "MINI_VOICE_CHAT", "MicButton", "click", {standby1 = 2, standby2 = 1})
    ShowGameTips(GetS(20211), 3)
    return
  end
  if GetChannelConfig():getVersionParamInt("GVoiceSDKEnabled", 1) == 1 and not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    if GYouMeVoiceMgr:isJoinRoom() then
      if isAbroadEvn() then
        local result = GVoiceMicSwitch()
        if result == -2 then
          standReportEvent(1003, "MINI_VOICE_CHAT", "MicButton", "click", {standby1 = 2, standby2 = 2})
        else
          standReportEvent(1003, "MINI_VOICE_CHAT", "MicButton", "click", {standby1 = result})
        end
      else
        GetInst("GameVoiceManage"):GVoiceMicSwitch()
      end
    else
      GVoiceJoinRoomBtn_OnClick()
    end
  end
end

function AccelKey_SpeakerSwitch()
  if IsInHomeLandMap() then
    return
  end
  if GetChannelConfig():getVersionParamInt("GVoiceSDKEnabled", 1) == 1 and not GetInst("TeamVocieManage"):isInTeamVocieRoom() and GYouMeVoiceMgr:isJoinRoom() then
    if isAbroadEvn() then
      local result = GVoiceSpeakerSwitch()
      standReportEvent(1003, "MINI_VOICE_CHAT", "SpeakerButton", "click", {standby1 = result})
    else
      GetInst("GameVoiceManage"):GVoiceSpeakerSwitch()
    end
  end
end

g_fresh_file = {}
g_fresh_time = 0

function AccelKey_F12()
  if LuaInterface and LuaInterface:isdebug() then
    refresh_xml_or_lua()
  end
end

function AccelKey_F11()
  if GetClientInfo():isFullscreen() then
    getglobal("QQGameLogoFrame"):Hide()
    GetClientInfo():setFullscreen(false)
  else
    if isQQGamePc() then
      getglobal("QQGameLogoFrame"):Show()
    end
    GetClientInfo():setFullscreen(true)
  end
end

function AccelKey_KeyDescription()
end

function AccelKey_F1()
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if CurWorld == nil then
    if GetInst("MiniUIManager"):IsShown("KeyDescriptionFramePageAutoGen") then
      GetInst("MiniUIManager"):CloseUI("KeyDescriptionFramePageAutoGen")
      if CurMainPlayer then
        CurMainPlayer:setSightMode(true)
      end
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/adventure",
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/c_login"
      })
      GetInst("MiniUIManager"):OpenUI("KeyDescriptionFramePage", "miniui/miniworld/adventure/", "KeyDescriptionFramePageAutoGen", {})
      if CurMainPlayer then
        CurMainPlayer:setSightMode(false)
      end
    end
  elseif CurWorld:getOWID() == NewbieWorldId then
    if getglobal("PCInstructionsFrameContent"):IsShown() then
      CurMainPlayer:setSightMode(true)
      PCInstructionsFrameContentCloseBtn_OnClick()
    else
      getglobal("PCInstructionsFrameContent"):Show()
      CurMainPlayer:setSightMode(false)
    end
  elseif GetInst("MiniUIManager"):IsShown("KeyDescriptionFramePageAutoGen") then
    if UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_HIGH then
    else
      CurMainPlayer:setSightMode(true)
    end
    GetInst("MiniUIManager"):CloseUI("KeyDescriptionFramePageAutoGen")
  else
    CurMainPlayer:setSightMode(false)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("KeyDescriptionFramePage", "miniui/miniworld/adventure/", "KeyDescriptionFramePageAutoGen", {})
  end
end

function AccelKey_F2()
  Log("AccelKey_F2:")
  if IsShowTakePhotoMode() then
    return
  end
  if getglobal("GongNengFrameStartRecordBtn"):IsShown() then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc and worldDesc.worldtype ~= 9 then
      GongNengFrameVideoRecordBtn_OnClick()
    end
  end
end

function AccelKey_F3()
  if ClientGameMgr:getCurGame():isInGame() then
    if IsInHomeLandMap() then
      return
    end
    if GetInst("MiniUIManager"):IsShown("MapEditAutoGen") then
      return
    end
    if CurWorld and not IsUGCEditMode() then
      if not getglobal("ToolModeFrameToolModeBtn"):IsShown() then
        print("111:")
        return
      end
      if IsUIFrameShown("ToolModeFrame") and not IsUIFrameShown("DeveloperResourceLib") then
        press_btn("ToolModeFrameToolModeBtn")
      end
    end
  end
end

local iSimulateMobileScreenTestIndex = 1
_G.UseTestServerPort = 14835

function AccelKey_F5()
  if _G.UseTestServerIp then
    HideLobby()
    ShowLoadingFrame()
    print("AccelKey_F5: test server ", _G.UseTestServerIp, _G.UseTestServerPort)
    AccountManager:addRentHostAddress("1", _G.UseTestServerIp, _G.UseTestServerPort)
    AccountManager:requestConnectRentWorld(1000, "", 0, 1000, 0, "1")
  elseif GetClientInfo():isPC() and GetClientInfo().SetScreenSize and GetClientInfo():getApiId() == 999 then
    local t_ScreenData = {
      {
        width = 1560,
        height = 720,
        edge = 0
      },
      {
        width = 1280,
        height = 720,
        edge = 0
      },
      {
        width = 960,
        height = 720,
        edge = 0
      }
    }
    local screenData = t_ScreenData[iSimulateMobileScreenTestIndex]
    GetClientInfo():SetScreenSize(screenData.width, screenData.height)
    ShowGameTipsWithoutFilter("width:" .. screenData.width .. "  height:" .. screenData.height)
    GetInst("MiniUIManager"):resetAllAdaptScreen()
    iSimulateMobileScreenTestIndex = iSimulateMobileScreenTestIndex == #t_ScreenData and 1 or iSimulateMobileScreenTestIndex + 1
  end
end

function AccelKey_F6()
  if utils.env ~= 1 then
    return
  end
  _G.ForceUseCloudRoom = 1
  ShowGameTips("force use cloud room", 3)
end

function AccelKey_PlayerList()
end

function AccelKey_Store()
  if IsUIFrameShown("DeveloperModeSet") then
    return
  end
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  Log("LLLOG: AccelKey_Store:")
  GongNengFrameStoreGNBtn_OnClick()
end

function HideDevTools()
  if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
    local devToolsCtrl = GetInst("UIManager"):GetCtrl("DevTools")
    if devToolsCtrl then
      devToolsCtrl:CloseBtnClicked()
    end
  end
  HideMTipsInfo()
end

function AccelKey_StoreSkin()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    return
  end
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  Log("LLLOG: AccelKey_StoreSkin: O : Skin: \231\154\174\232\130\164")
  HideDevTools()
  ShopJumpTabView(2)
  AccelKey_JumpFromResourceCenter()
end

function AccelKey_StoreInventory()
  if not CheckPlayerActionState(ENABLE_STORAGE) then
    return
  end
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    return
  end
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  if GetInst("UGCCommon") and GetInst("UGCCommon"):IsSidebarFrameShow(SceneEditorUIDef.MAIN_TAB.TYPE_RES) then
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  Log("LLLOG: AccelKey_StoreInventory: I : Stash: \228\187\147\229\186\147")
  HideDevTools()
  ShopJumpTabView(8)
  AccelKey_JumpFromResourceCenter()
end

function AccelKey_StoreChargeMoney()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    return
  end
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  Log("LLLOG: AccelKey_StoreChargeMoney: P : Buy MiniBean: \232\191\183\228\189\160\229\184\129")
  HideDevTools()
  if GetInst("MiniUIManager"):IsShown("main_userinfocard") and GetInst("MiniUIManager"):GetCtrl("main_userinfocard") then
    GetInst("MiniUIManager"):GetCtrl("main_userinfocard"):SetLayer(true)
  end
  ShopJumpTabView(7)
  AccelKey_JumpFromResourceCenter()
  GetInst("PlayerInfoCardMgr"):CloseUI()
end

function AccelKey_JumpFromResourceCenter()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if HasUIFrame("ResourceCenter") and getglobal("ResourceCenter"):IsShown() then
    GetInst("UIManager"):Close("ResourceCenter")
  end
  if IsUIFrameShown("ResourceShop") then
    local mvcFrame = GetInst("UIManager"):GetCtrl("ResourceShop")
    mvcFrame:CloseBtnClicked()
    return
  end
end

function AccelKey_Friends()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if IsUIFrameShown("DeveloperModeSet") then
    return
  end
  if GetInst("MiniUIManager"):GetUI("main_player_freeAutoGen") then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if GetInst("UGCCommon") and GetInst("UGCCommon"):IsToolMode() then
    return
  end
  if IsUGCEditingHighMode() then
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  if not GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") and not IsUIFrameShown("MapRuleStartSettingScreenShotFrame") and not GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    local bShow = ModsLib_IsShown()
    if bShow then
      return
    end
    CurMainPlayer:setSightMode(true)
    if getglobal("RoomUIFrame"):IsShown() then
      getglobal("RoomUIFrame"):Hide()
    elseif getglobal("FriendUIFrame"):IsShown() then
      getglobal("FriendUIFrame"):Hide()
    elseif getglobal("FriendFrame"):IsShown() then
      getglobal("FriendFrame"):Hide()
    else
      CurMainPlayer:setSightMode(false)
      InteractiveBtn_OnClick()
    end
  end
end

function AccelKey_Mount()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    return
  end
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  if GetInst("MiniUIManager"):GetUI("main_player_freeAutoGen") then
    return
  end
  AccRideCallBtn_OnClick()
end

function AccelKey_Battle()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  if CurWorld and CurWorld:isGameMakerRunMode() and GetInst("MiniUIManager"):IsShown("RankAutoGen") and GetInst("MiniUIManager"):GetCtrl("Rank"):TabView() then
    return
  end
  if getglobal("BattleBtn"):IsShown() then
    if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
      GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_battleFrame"
      })
      GetInst("MiniUIManager"):OpenUI("BattleFrame", "miniui/miniworld/ugc_battleFrame", "BattleFrameAutoGen", {})
      standReportEvent("1003", "SCORE_BOARD", "-", "view")
    end
  end
end

function AccelKey_BuffStatus()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  if IsShowTakePhotoMode() then
    return
  end
  local num = MainPlayerAttrib:getBuffNum()
  local showNum = 0
  for i = 1, num do
    local info = MainPlayerAttrib:getBuffInfo(i - 1)
    if info and info.def and info.def.BuffType == 1 then
      showNum = showNum + 1
    end
  end
  if 0 < showNum then
    if not GetInst("MiniUIManager"):IsShown("BuffFramePageAutoGen") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/adventure",
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/c_login"
      })
      GetInst("MiniUIManager"):OpenUI("BuffFramePage", "miniui/miniworld/adventure/", "BuffFramePageAutoGen")
    else
      GetInst("MiniUIManager"):CloseUI("BuffFramePageAutoGen")
    end
  end
end

function AccelKey_Achievement_Proc()
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    GetInst("RoleAttrManager"):OpenRoleAttrFrame(3)
  else
    getglobal("RoleAttrFrame"):Show()
    RoleattrTabBtnTemplate_OnClick(3)
    GetInst("MiniUIManager"):OpenUI("task_main", "miniui/miniworld/newTaskSystem", "TaskMainCtrl")
  end
end

function AccelKey_Achievement()
  if IsShowTakePhotoMode() then
    return
  end
  if PlayAdventureNoteBtnCanShow() then
    AdventureNoteBtn_OnClick()
  end
  if IsShowTaskSystem() and GetInst("TaskSystemManager"):IsShowTask() then
    AdventureMode_OperCtrlPanel(1, "AccelKey_Achievement_Proc")
  end
end

function AccelKey_ModelLib()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    return
  end
  if CurWorld and not CurWorld:isGodMode() then
    return
  end
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    return
  end
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  if IsUIFrameShown("DeveloperModeSet") then
    return
  end
  if ResourceCenterNewVersionSwitch then
    GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromMap)
    if HasUIFrame("ResourceCenter") and getglobal("ResourceCenter"):IsShown() then
      GetInst("UIManager"):Close("ResourceCenter")
    elseif UGCModeMgr and UGCModeMgr:IsUGCMode() then
    else
      GetInst("UIManager"):Open("ResourceCenter", {UpdateView = true})
    end
  elseif getglobal("MapModelLibFrame"):IsShown() then
    getglobal("MapModelLibFrame"):Hide()
  else
    getglobal("MapModelLibFrame"):Show()
  end
end

g_loaded_list = {}

function checkLoadOnce(xml_file_name)
  if g_loaded_list[xml_file_name] then
  else
    gFunc_reloadXML(xml_file_name)
    g_loaded_list[xml_file_name] = 1
  end
end

function refresh_xml_or_lua()
  Log("call refresh_xml_or_lua")
  g_fresh_file = {}
  local luapath = "ui/accelkeysF12_init.lua"
  local fullpath = gFunc_ToPkgFullPath(luapath)
  local file = io.open(fullpath, "r")
  assert(file)
  for line in file:lines() do
    Log(line)
    if string.sub(line, 1, 2) == "--" then
    elseif string.find(line, ".xml") == nil and string.find(line, ".lua") == nil then
    else
      table.insert(g_fresh_file, line)
    end
  end
  file:close()
  if g_fresh_file and #g_fresh_file > 0 then
    for i = 1, #g_fresh_file do
      if string.find(g_fresh_file[i], "luascript/survivegameconfig.lua") then
        Log("reload lua file=" .. g_fresh_file[i])
        gFunc_reloadLUA(g_fresh_file[i])
        ApplySurviveGameConfig()
      elseif string.find(g_fresh_file[i], ".lua") then
        Log("reload lua file=" .. g_fresh_file[i])
        gFunc_reloadLUA(g_fresh_file[i])
      else
        Log("reload xml file=" .. g_fresh_file[i])
        local xmlIsMvc = false
        local xmlPath = g_fresh_file[i]
        if string.find(xmlPath, "/mvc/") then
          local match, fcount = string.gsub(xmlPath, "^.-/(%w+).xml$", "%1")
          if 0 < fcount and GetInst("UIManager") then
            xmlIsMvc = true
            GetInst("UIManager"):DelCtrl(match)
          end
        end
        if not xmlIsMvc then
          gFunc_reloadXML(xmlPath)
        else
          GameUI:LoadXMLFile(xmlPath)
        end
      end
    end
  end
end

function auto_refresh_xml(file_name)
  g_fresh_file = file_name
  if os.time() > g_fresh_time then
    g_fresh_time = os.time()
    gFunc_reloadXML(g_fresh_file)
  end
end

function AccelKey_CtrlNum1()
  AccelKey_CtrlNumber(1)
end

function AccelKey_CtrlNum2()
  AccelKey_CtrlNumber(2)
end

function AccelKey_CtrlNum3()
  AccelKey_CtrlNumber(3)
end

function AccelKey_CtrlNum4()
  AccelKey_CtrlNumber(4)
end

function AccelKey_CtrlNum5()
  AccelKey_CtrlNumber(5)
end

function AccelKey_CtrlNum6()
  AccelKey_CtrlNumber(6)
end

function AccelKey_CtrlNum7()
  AccelKey_CtrlNumber(7)
end

function AccelKey_CtrlNum8()
  AccelKey_CtrlNumber(8)
end

function AccelKey_CtrlNumber(n)
  if IsUGCEditing() then
    return
  end
  print("ctrl+", n)
  if GetInst("actionExpressionManager"):IsOpenNew() then
    GetInst("actionExpressionManager"):PlayActionExpression(n)
  else
    PlayActionExpression(n)
  end
end

function AccelKey_MenuNumber(n)
  n = n - 1
  if n == 0 then
    n = 10
  end
  if GetInst("actionExpressionManager"):IsOpenNew() then
    GetInst("actionExpressionManager"):SendPhrase(n)
  else
    SendPhraseBtnClicked(n)
  end
end

function AccelKey_N()
  threadpool:work(function()
    threadpool:wait(0.1)
    if GetInst("MiniUIManager"):IsShown("TopPurchaseInMapAutoGen") then
      GetInst("MiniUIManager"):GetCtrl("TopPurchaseInMap"):OnPressedN()
    end
  end)
end

function AccelKey_Y()
  if IsShowTakePhotoMode() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("TriggerAdInMapAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("TriggerAdInMap"):OnSureBtnClick()
    return
  end
  threadpool:work(function()
    threadpool:wait(0.1)
    if GetInst("MiniUIManager"):IsShown("TopPurchaseInMapAutoGen") then
      GetInst("MiniUIManager"):GetCtrl("TopPurchaseInMap"):OnPressedY()
    end
  end)
end

function AccelKey_MusicNumber(n, t)
  if not GetInst("MiniUIManager"):GetUI("main_player_freeAutoGen") then
    if n == InputKeyCode.SDLK_r and t == 0 then
      MusicPlayModeBtn_OnClick()
    end
    return
  end
  GetInst("MiniUIManager"):GetUI("main_player_freeAutoGen").ctrl:keyboardClick(n, t)
end

function AccelKey_X()
  if GetInst("MiniUIManager"):IsShown("SceneShotFrameAutoGen") then
    return
  end
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    return
  end
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  local resMainFrame = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if resMainFrame and resMainFrame:IsBagShown() then
    return
  end
  CharacterActionBtn_OnClick()
  if getglobal("CharacterActionFrame"):IsShown() then
    CurMainPlayer:setSightMode(false)
  else
    CurMainPlayer:setSightMode(true)
  end
end

function AccelKey_R_LivingTool()
  if IsUIFrameShown("ToolModeFrame") then
    print("elmer_58585858")
    GetInst("UIManager"):GetCtrl("ToolModeFrame"):ActorCreateClick()
  end
end

function AccelKey_Z()
  print("AccelKey_Z")
  if ClientGameMgr:getCurGame():isInGame() then
    AccRideChangeBtn_OnClick()
  end
end

function AccelKey_CtrlR()
  if ClientCurGame and ClientCurGame.getMainPlayer then
    ClientCurGame:getMainPlayer():teleportHome()
  end
end

function AccelKey_ScreenShotFrameFilter()
  if IsUIFrameShown("MapRuleStartSettingScreenShotFrame") then
    return true
  end
  if GetInst("ModsLibPkgManager"):IsModslibPkgScreenShotFrameShown() then
    return
  end
  return false
end

function AccelKey_DeveloperModeSet()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    return
  end
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    return
  end
  if ClientCurGame and ClientGameMgr:getCurGame():isInGame() and CurWorld and CurWorld:isGameMakerMode() and AccountManager:getMultiPlayer() == 0 then
    local uiName = "DeveloperModeSet"
    if IsUIFrameShown(uiName) then
      local DeveloperModeSetCtrl = GetInst("UIManager"):GetCtrl(uiName)
      if DeveloperModeSetCtrl and DeveloperModeSetCtrl.CloseBtnOnClicked then
        DeveloperModeSetCtrl:CloseBtnOnClicked()
      end
    else
      if IsUIFrameShown("DeveloperStoreMapPurchaseFrame") then
        DeveloperStoreMapPurchaseFrameCloseBtn_OnClick()
      end
      if IsUIFrameShown("DeveloperStoreSkuFrame") then
        DeveloperStoreSkuFrameCloseBtn_OnClick()
      end
      if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
        local devToolsCtrl = GetInst("UIManager"):GetCtrl("DevTools")
        if devToolsCtrl then
          devToolsCtrl:CloseBtnClicked()
        end
      end
      if ResourceCenterNewVersionSwitch then
        if HasUIFrame("ResourceCenter") and getglobal("ResourceCenter"):IsShown() then
          GetInst("UIManager"):Close("ResourceCenter")
        end
      elseif getglobal("MapModelLibFrame"):IsShown() then
        getglobal("MapModelLibFrame"):Hide()
      end
      ModsLib_CloseClick()
      if IsUIFrameShown("ToolObjLib") then
        press_btn("ToolObjLibBodyCloseBtn")
      end
      GetInst("UIManager"):Open(uiName)
    end
  end
end

function AccelKey_F4(enable)
  if not GetClientInfo():isPC() then
    return
  end
  if enable then
    GetInst("MiniUIManager"):OpenUI("FGuiHelperMain", "miniui/miniworld/fgui_helper", "FguiHelper", {})
  else
    GetInst("MiniUIManager"):CloseUI("FguiHelper")
  end
end

function AccelKeyDownEvent(key)
  local context = MNSandbox.SandboxContext():SetData_Number("result", key):SetData_Bool("isKeyDown", true)
  SandboxLua.eventDispatcher:Emit(nil, GameEventType.PCKeyEvent, context)
  SandboxLua.eventDispatcher:Emit(nil, GameEventType.PCKeyDownEvent, context)
end

function AccelKeyUpEvent(key)
  local context = MNSandbox.SandboxContext():SetData_Number("result", key):SetData_Bool("isKeyDown", false)
  SandboxLua.eventDispatcher:Emit(nil, GameEventType.PCKeyEvent, context)
end

function AccelKey_MULTIPLY()
  if not GetClientInfo():isPC() then
    return
  end
  if not PlatformUtility:isDebug() or not PlatformUtility:isPC() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("localTestTool") then
    GetInst("MiniUIManager"):CloseUI("localTestToolAutoGen")
  else
    GetInst("MiniUIManager"):OpenUI("localTestTool", "miniui/miniworld/localTestTool", "localTestToolAutoGen")
  end
end

function AccelKeyMouseWheel(delta)
  if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    local resMainFrame = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
    if resMainFrame and not resMainFrame:IsBagShown() then
      resMainFrame:OnMouseWheel(delta)
    end
  end
end

function IsAccelKeyEnable()
  local resMainFrame = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if resMainFrame and resMainFrame:IsBagShown() then
    return false
  end
  return true
end

function AdventureMode_OperCtrlPanel(oper, funcName)
  if type(oper) == "number" and type(funcName) == "string" then
    local b_result = false
    if oper == 0 then
      if b_result then
        local context = MNSandbox.SandboxContext():SetData_String("CloseCtrlPanel", "")
        SandboxLua.eventDispatcher:Emit(nil, "ClientGameUserInputEvent", context)
      end
    elseif oper == 1 then
      if b_result and not CurMainPlayer:isDead() then
        local context = MNSandbox.SandboxContext():SetData_String("OpenCtrlPanel", "")
        SandboxLua.eventDispatcher:Emit(nil, "ClientGameUserInputEvent", context)
        threadpool:work(function()
          threadpool:wait(LuaConstants:get().botCtrlPanelDelayTime or 0.1)
          _G[funcName]()
        end)
      else
        _G[funcName]()
      end
    end
  end
end

function OpenBackpackSandboxEvent()
  SandboxLua.eventDispatcher:Emit(nil, "sandboxEvent_openBackpack", MNSandbox.SandboxContext())
end
