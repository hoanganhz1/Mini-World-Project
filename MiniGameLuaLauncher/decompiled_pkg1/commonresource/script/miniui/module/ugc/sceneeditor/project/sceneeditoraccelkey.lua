function SceneEditor_AccelKeyEsc()
  if UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    AccelKey_Escape(false)
    
    return
  end
  if GetInst("MiniUIManager"):IsShown("NewTriggerStoreAutoGen") then
    GetInst("MiniUIManager"):CloseUI("NewTriggerStoreAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("VisualCodeMainView"):BackBtnCallBack()
    return
  end
  local OldFrameList = {
    "CommonHelp",
    "FriendChatFrame",
    "FriendFrame",
    "Shop",
    "ResourceShopItemDetail",
    "ResourceShopKindSelect",
    "ResourceShopPluginSelect",
    "ResourceShop",
    "MapEditBlockLib",
    "ResourceCenterMoveFile",
    "ResourceCenter",
    "ToolObjLib",
    "ResourceCenterAddFolder"
  }
  for i = 1, #OldFrameList do
    local uiframe = OldFrameList[i]
    if IsUIFrameShown(uiframe) then
      local mvcFrame = GetInst("UIManager"):GetCtrl(uiframe)
      if mvcFrame then
        if mvcFrame.CloseBtnClicked then
          mvcFrame:CloseBtnClicked()
        else
          GetInst("UIManager"):Close(uiframe)
        end
      else
        getglobal(uiframe):Hide()
      end
      return
    end
  end
  if GetInst("SingleEditorFrameManager"):IsShown() then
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
  if IsUIFrameShown("BookEditorFrame") then
    BookEditorCtrl.AntiActive()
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
  if GetInst("MiniUIManager"):IsShown("CustomModelAutoGen") then
    local customModelCtrl = GetInst("MiniUIManager"):GetCtrl("CustomModel")
    if customModelCtrl then
      customModelCtrl:CloseUIWithCallBack()
    end
    return
  end
  if GetInst("MiniUIManager"):IsShown("ResPoolMoveFolderAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ResPoolMoveFolderAutoGen")
    return
  end
  if GetInst("MiniUIManager"):IsShown("ResPoolSyncResAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ResPoolSyncResAutoGen")
    return
  end
  if GetInst("MiniUIManager"):IsShown("ResPoolManageResAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ResPoolManageResAutoGen")
    return
  end
  if GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_resource_pool)
    return
  end
  if GetInst("MiniUIManager"):IsShown("SceneShotFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("SceneShotFrameAutoGen")
    return
  end
  local mainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
  if mainFrame and mainFrame:BackActionCall() then
    return
  end
  if getglobal("GameSetFrame"):IsShown() then
    getglobal("GameSetFrame"):Hide()
    return
  end
  if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
    local devToolsCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if devToolsCtrl then
      devToolsCtrl:CloseBtnClicked()
    end
    return
  end
  if GetInst("MiniUIManager"):IsShown("ExitGameMenuAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ExitGameMenuAutoGen")
  elseif IsUIFrameShown("SetMenuFrame") then
    getglobal("SetMenuFrame"):Hide()
  else
    local bShow = true
    if GetInst("UGCCommon") and GetInst("UGCCommon"):HideExitGame() then
      bShow = false
    end
    if GetInst("MiniUIManager"):IsShown("SceneEditorSelectAreaMainAutoGen") then
      bShow = false
    end
    if bShow then
      GetInst("ExitGameMenuInterface"):ShowExit()
    end
  end
  if getglobal("OldUITipsHackItem") then
    getglobal("OldUITipsHackItem"):Hide()
  end
  SceneEditorSetMousePickItemTextShadow(255, 255, 255)
end

function SceneEditor_AccelKey_Chat()
  AccelKey_Chat()
end

function SceneEditor_AccelKey_Number(n)
  if not ClientCurGame then
    return
  end
  if not ClientCurGame:isInGame() then
    return
  end
  if ClientCurGame:isOperateUI() then
    if CurSelectGridIndex < 0 then
      return
    end
    local srcindex = n - 1 + ClientBackpack:getShortcutStartIndex()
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
      CurMainPlayer:setItem(itemId, srcindex)
      if not ResourceCenterNewVersionSwitch and getglobal("MapModelLibFrame"):IsShown() or ResourceCenterNewVersionSwitch and HasUIFrame("ResourceCenter") and getglobal("ResourceCenter"):IsShown() then
        statisticsUIInGame(30018, EnterRoomType)
      end
      SwapBlinkBtnName = "CreateBackpackFrameShortcutGrid" .. n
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
  elseif CurMainPlayer:isInSpectatorMode() == true then
  else
    if CurMainPlayer:isShapeShift() then
      return
    end
    if UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
      CurMainPlayer:setCurShortcut(n - 1)
    end
  end
end

function SceneEditor_AccelKey_Backpack()
  if GetInst("UGCCommon") and GetInst("UGCCommon"):IsToolMode() then
    return
  end
  if UGCModeMgr:GetGameType() == UGCGAMETYPE_HIGH then
    if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
      return
    end
  elseif UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    if GetInst("MiniUIManager"):IsShown("SceneShotFrameAutoGen") then
      return
    end
    AccelKey_Backpack()
  end
end

function SceneEditor_AccelKey_CtrlNumber(n)
end

function IsSceneEditorAccelKeyEnable()
  local resMainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorResourceMainFrame")
  if resMainFrame and resMainFrame:IsSearchPanelVisible() then
    return false
  end
  if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
    return false
  end
  if GetInst("MiniUIManager"):IsShown("MiniUIQQMusicPlayPianoMain") then
    return false
  end
  return true
end

function SceneEditor_AccelKey_N()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_N()
  end
end

function SceneEditor_AccelKey_X()
  SandboxLua.eventDispatcher:Emit(nil, "SceneEditor_AccelKey_X", MNSandbox.SandboxContext())
  if IsSceneEditorAccelKeyEnable() and UGCModeMgr and UGCModeMgr:IsRunning() then
    AccelKey_X()
  end
end

function SceneEditor_AccelKey_Y()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_Y()
  end
end

function SceneEditor_AccelKey_Z()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_Z()
  end
end

function SceneEditor_AccelKey_Alt()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_Alt()
    if getglobal("MItemTipsFrame"):IsShown() and not getglobal("MItemTipsFrameAltTitle"):IsShown() then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_item_tips_close)
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
      local param = {result = 308}
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onKeyEvent(param)
    end
  end
end

function SceneEditor_AccelKey_R_LivingTool()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_R_LivingTool()
  end
end

function SceneEditor_AccelKey_G()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_G()
  end
end

function SceneEditor_AccelKey_SortBackpack()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_SortBackpack()
  end
end

function SceneEditor_AccelKey_Battle()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_Battle()
  end
end

function SceneEditor_AccelKey_PlayerList()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_PlayerList()
  end
end

function SceneEditor_AccelKey_RuleSet()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_RuleSet()
  end
end

function SceneEditor_AccelKey_Map()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_Map()
  end
end

function SceneEditor_AccelKey_Achievement()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_Achievement()
  end
end

function SceneEditor_AccelKey_StoreSkin()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_StoreSkin()
  end
end

function SceneEditor_AccelKey_StoreInventory()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_StoreInventory()
  end
end

function SceneEditor_AccelKey_StoreChargeMoney()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_StoreChargeMoney()
  end
end

function SceneEditor_AccelKey_Friends()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_Friends()
  end
end

function SceneEditor_AccelKey_Mount()
  if IsSceneEditorAccelKeyEnable() and UGCModeMgr and UGCModeMgr:IsRunning() then
    AccelKey_Mount()
  end
end

function SceneEditor_AccelKey_BuffStatus()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_BuffStatus()
  end
end

function SceneEditor_AccelKey_ModelLib()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_ModelLib()
  end
end

function SceneEditor_AccelKey_DeveloperModeSet()
  if IsSceneEditorAccelKeyEnable() then
  end
end

function SceneEditor_AccelKey_OEM_3()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_OEM_3()
  end
end

function SceneEditor_AccelKey_ScreenShot()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_ScreenShot()
  end
end

function SceneEditor_AccelKey_F1()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_F1()
  end
end

function SceneEditor_AccelKey_F2()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_F2()
  end
end

function SceneEditor_AccelKey_MicSwitch()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_MicSwitch()
  end
end

function SceneEditor_AccelKey_SpeakerSwitch()
  if IsSceneEditorAccelKeyEnable() then
    AccelKey_SpeakerSwitch()
  end
end

local F4Time = 0

function SceneEditor_AccelKey_F4_release()
  if JustDoInDeveloperEnv() then
    return
  end
  if ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    if UGCModeMgr and UGCModeMgr:IsEditing() then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.change_game_to_run)
      if GetInst("MiniUIManager"):GetCtrl("MapEdit") then
        GetInst("MiniUIManager"):GetCtrl("MapEdit"):CloseUI()
      end
    elseif UGCModeMgr and UGCModeMgr:IsRunning() then
      EditorBackBtn_OnClick()
    end
    F4Time = os.time()
  end
end

function SceneEditor_AccelKey_F9(isAltDown)
  if IsUGCEditingHighMode() then
    if GetInst("MiniUIManager"):IsShown("SceneShotFrameAutoGen") then
      return
    end
    AccelKey_HideUIToggle()
  end
end
