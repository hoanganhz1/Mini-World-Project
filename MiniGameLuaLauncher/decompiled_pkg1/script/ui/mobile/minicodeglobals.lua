function RefreshLobbyFrameForEdu()
  if not isEducationalVersion then
    return
  end
  VehicleMgr:loadPhysicsPartsConnectInfo()
  getglobal("GongNengFrameScreenshotBtn"):Hide()
  getglobal("GongNengFrameOpenCameraModeBtn"):Hide()
  getglobal("GongNengFrameMenuArrow"):Hide()
  getglobal("GongNengFrameSettingBtn"):Hide()
  getglobal("PcGuideKeySightMode"):Hide()
  GetInst("UIManager"):Close("ToolModeFrame")
  GetIWorldConfig():setGameData("autojump", 1)
  if not GetClientInfo():isMobile() then
    GetIWorldConfig():setGameData("view_distance", 4)
  end
  getglobal("AccRideCallBtn"):Hide()
  MiniCode = class.MiniCode.new()
  MiniCode:setVisible_noticeboard(false)
  local wdesc = AccountManager:getCurWorldDesc()
  local mapOwnerUin = wdesc and wdesc.realowneruin or nil
  local uin = AccountManager:getUin()
  if CurWorld and CurWorld:isGameMakerMode() and not GetClientInfo():isMobile() and mapOwnerUin and uin and uin == mapOwnerUin then
    getglobal("GongNengFrameRuleSetGNBtn"):Show()
    getglobal("GongNengFrameModelLibBtn"):Show()
    getglobal("GongNengFramePluginLibBtn"):Show()
    if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.SHOP) then
      getglobal("GongNengFrameDeveloperStoreBtn"):Show()
    end
    GongNengFrameUILibBtn_Show()
    getglobal("GongNengFrameModelLibBtn"):SetPoint("right", "GongNengFrameRuleSetGNBtn", "left", -7, 0)
    getglobal("GongNengFramePluginLibBtn"):SetPoint("right", "GongNengFrameModelLibBtn", "left", -7, 0)
    getglobal("GongNengFrameDeveloperStoreBtn"):SetPoint("right", "GongNengFramePluginLibBtn", "left", -7, 0)
    getglobal("GongNengFrameUILibBtn"):SetPoint("right", "GongNengFrameDeveloperStoreBtn", "left", -7, 0)
    if IsEduToB() and not MCodeMgr:getRule(-5) then
      getglobal("GongNengFrameRuleSetGNBtn"):Hide()
      getglobal("GongNengFrameModelLibBtn"):Hide()
      getglobal("GongNengFramePluginLibBtn"):Hide()
      getglobal("GongNengFrameDeveloperStoreBtn"):Hide()
      getglobal("GongNengFrameUILibBtn"):Hide()
    end
  else
    getglobal("GongNengFrameRuleSetGNBtn"):Hide()
    getglobal("GongNengFrameModelLibBtn"):Hide()
    getglobal("GongNengFramePluginLibBtn"):Hide()
    getglobal("GongNengFrameDeveloperStoreBtn"):Hide()
    getglobal("GongNengFrameUILibBtn"):Hide()
  end
  getglobal("DevToolsTabTypeBoxDevEditTrigger"):Hide()
  getglobal("DevToolsTabTypeBoxScript"):Hide()
  getglobal("DevToolsRuleConverBtn"):Hide()
  local gameLab = getglobal("MiniLobbyFrameGameMode")
  if gameLab then
    gameLab:Hide()
  end
  local gameModeUI = getglobal("PlayMainFrameGameMode")
  if gameModeUI then
    gameModeUI:Hide()
  end
  local exGameLab = getglobal("MiniLobbyExGameMode")
  if exGameLab then
    exGameLab:Hide()
  end
  if 0 < AccountManager:getMultiPlayer() then
    getglobal("CoordSelectionFrameToolModeBtn"):Hide()
  else
    getglobal("CoordSelectionFrameToolModeBtn"):Show()
  end
  if getglobal("RSConnectLostFrame"):IsShown() then
    getglobal("RSConnectLostFrame"):Hide()
  end
  GetIWorldConfig():setGameData("physxparam", 0)
  if 0 < AccountManager:getMultiPlayer() then
    getglobal("GongNengFrameDeveloperStoreBtn"):Hide()
    getglobal("MultiChatBtn"):Hide()
    InteractiveBtn_ShowOrHide(flase)
  end
  getglobal("StarConvertFrameConvertBtn"):Hide()
end

function IsEduToB()
  if not isEducationalVersion then
    return false
  end
  return MCodeMgr:getChannel() == 1000 or MCodeMgr:getChannel() >= 800 and MCodeMgr:getChannel() <= 899
end

function BattleEndFrameCloseBtn_OnClick_Edu()
  if isEducationalVersion then
    getglobal("BattleFrame"):Hide()
    getglobal("BattleEndFrame"):Hide()
    getglobal("BattleEndFrameSpectatorModeBtn"):Hide()
    HideUI2GoMainMenu()
    local result = {0}
    MCodeMgr:miniCodeCallBack(-22, JSON:encode(result))
  end
end

function BattleEndFrameOnShow_Edu()
  if not isEducationalVersion then
    return
  end
  getglobal("BattleEndFrameShareBtn"):Hide()
  getglobal("BattleEndFrameScoreboardBtn"):Hide()
  getglobal("BattleEndFrameCloseBtn"):Hide()
  if _G.MiniCodeGuanQiaFrame then
    _G.MiniCodeGuanQiaFrame = false
    getglobal("BattleEndFrameView"):deleteBackgroundEffect("particles/Ribbon.ent")
    getglobal("BattleEndFrameView"):deleteBackgroundEffect("particles/Ribbon_h.ent")
  else
    getglobal("BattleEndFrameView"):setActorPosition(0, -15, 500, 0)
  end
  getglobal("BattleEndFrameMapDesc"):Hide()
end

function BattleDeathFrameOnShow_Edu()
end

function SettingFrameOnShow_Edu()
  if not isEducationalVersion then
    return
  end
  getglobal("SetMenuFrameLeftSetFrameRecordSwitchBtn"):Hide()
  getglobal("ScreenShotFrameLock"):Hide()
  getglobal("SetMenuFrameFeedBackBtn"):Hide()
  getglobal("SetMenuFrameLeftSetFrameCreateRoomBtnNormal"):SetGray(true)
  getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):Disable()
  getglobal("SetMenuFrameLeftSetFrameChangeGameModeBtnNormal"):SetGray(true)
  getglobal("SetMenuFrameLeftSetFrameChangeGameModeBtn"):Disable()
  getglobal("SetMenuFrameLeftSetFrameChangePublicBtn"):Hide()
  getglobal("SetMenuFrameFeedBackBtn2"):Show()
  getglobal("SetMenuFrameFeedBackBtn2Normal"):SetGray(true)
  getglobal("SetMenuFrameFeedBackBtn2"):Disable()
  getglobal("SetMenuFrameGameSetBtnNormal"):SetGray(true)
  getglobal("SetMenuFrameGameSetBtn"):Disable()
  getglobal("SetMenuFrameInformBtnNormal"):SetGray(true)
  getglobal("SetMenuFrameInformBtn"):Disable()
  HideWebView_Edu()
end

function IsTipTextForbiddenByEdu(text)
  if not isEducationalVersion then
    return false
  end
  if text == GetS(3752) or text == GetS(771) or text == GetS(100235) or text == GetS(3690) or text == GetS(3691) or text == GetS(3692) or text == GetS(3693) or text == GetS(21595) then
    return true
  else
    return false
  end
end

function HideWebView_Edu()
  if isEducationalVersion and not GetClientInfo():isPC() and MCodeMgr then
    local tParam = {
      0,
      "hide_webview"
    }
    MCodeMgr:miniCodeCallBack(-1001, JSON:encode(tParam))
    local jsonStr = JSON:encode({
      event = "hideOrShowStrategy",
      content = false
    })
    MCodeMgr:doAction(-1, JSON:encode({
      "edu_miniui_jsbNativeCall",
      -1,
      jsonStr
    }), 1)
  end
end

function ShowWebView_Edu()
  if isEducationalVersion and not GetClientInfo():isPC() and MCodeMgr then
    local tParam = {
      0,
      "show_webview"
    }
    MCodeMgr:miniCodeCallBack(-1001, JSON:encode(tParam))
    local jsonStr = JSON:encode({
      event = "hideOrShowStrategy",
      content = true
    })
    MCodeMgr:doAction(-1, JSON:encode({
      "edu_miniui_jsbNativeCall",
      -1,
      jsonStr
    }), 1)
  end
end

function IsEduTouristMode()
  if isEducationalVersion and CurMainPlayer:getUin() == 1 then
    return true
  else
    return false
  end
end

function ShowIdentificationDialog_Edu(ddiRet)
  if not isEducationalVersion then
    return
  end
  local stringId = 21681
  if ddiRet == ErrorCode.NETWORK_ERROR then
    stringId = 21678
  end
  MessageBox(4, GetS(stringId), function()
    ShowWebView_Edu()
  end)
end

function InitShortcuts_Edu()
  local itemlist = {
    104,
    100,
    206,
    1001,
    11100,
    1138,
    1142,
    10500
  }
  for i = 1, 8 do
    CurMainPlayer:getBackPack():addItem(itemlist[i], 1)
  end
end

function OnLeaveMap()
  if not isEducationalVersion then
    return
  end
  local view = getglobal("BattleEndFrameView")
  if view then
    for i = 1, 6 do
      local body = view:getActorBody(i - 1)
      if body then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          view:detachActorBody(body, i - 1)
        else
          body:detachUIModelView(view, i - 1)
        end
      end
    end
  end
  if getglobal("BattleFrame") and getglobal("BattleFrame"):IsShown() then
    getglobal("BattleFrame"):Hide()
  end
  if getglobal("BattleEndFrame") and getglobal("BattleEndFrame"):IsShown() then
    getglobal("BattleEndFrame"):Hide()
  end
  if getglobal("BattleEndFrameSpectatorModeBtn") and getglobal("BattleEndFrameSpectatorModeBtn"):IsShown() then
    getglobal("BattleEndFrameSpectatorModeBtn"):Hide()
  end
  HideUI2GoMainMenu()
  ModsLib_OnLeave()
  if getglobal("CreateBackpackFrame") and getglobal("CreateBackpackFrame"):IsShown() then
    getglobal("CreateBackpackFrame"):Hide()
  end
  if getglobal("ResourceCenter") and getglobal("ResourceCenter"):IsShown() then
    getglobal("ResourceCenter"):Hide()
  end
  if getglobal("MapEditExitBtn") and getglobal("MapEditExitBtn"):IsShown() then
    GetInst("UIManager"):GetCtrl("MapEditBlockLib"):CloseBtnClicked()
  end
end

function CreateMonsterDef_Edu()
  local copyList = {
    3837,
    3837,
    3837,
    3837,
    3400,
    3402,
    3403,
    3407,
    3408,
    3409,
    3417,
    3418,
    3419,
    3837
  }
  local hasAvatar = {
    true,
    true,
    true,
    true,
    false,
    false,
    false,
    false,
    false,
    false,
    false,
    false,
    false,
    true
  }
  local modelList = {
    "140004",
    "140001",
    "p8",
    "p2",
    "110003",
    "110002",
    "110029",
    "110010",
    "110010",
    "110022",
    "110017",
    "110056",
    "110057",
    "140065"
  }
  local ModelTypeList = {
    20004,
    20003,
    10008,
    10002,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0
  }
  for i = 1, 14 do
    MCodeMgr:createOneMonsterDef(i, copyList[i], modelList[i], ModelTypeList[i], hasAvatar[i])
  end
end

local offestForEduGuideArrow = -28

function Edu_OnUpdate()
  if not isEducationalVersion then
    return
  end
  local frame = getglobal("ToolShortcut2PointArrowForEdu")
  if frame and frame:IsShown() then
    if 0 <= offestForEduGuideArrow then
      offestForEduGuideArrow = -25
    else
      offestForEduGuideArrow = offestForEduGuideArrow + 3
    end
    frame:SetPoint("bottom", "ToolShortcut2", "top", 0, offestForEduGuideArrow)
  end
end

function OnGainFocus_MiniCode(...)
  UIFrameMgr:setCurEditBox(getglobal("ChatInputBox"))
  UIFrameMgr:setCurEditBox(nil)
end

function notifyJsUnlockItem_MiniCode(uin)
  local tNeedCheckItemIdS = {
    419,
    420,
    424,
    427,
    428,
    429,
    539,
    551,
    552,
    553,
    554,
    854,
    855,
    856,
    857,
    858,
    859,
    860,
    861,
    862,
    863,
    864,
    865,
    866,
    867,
    868,
    869,
    870,
    871,
    872,
    873,
    874,
    875,
    876,
    877,
    881,
    883,
    884,
    885,
    886,
    888,
    890,
    892,
    893,
    894,
    895,
    896,
    897,
    898,
    899,
    900,
    926,
    927,
    928,
    929,
    931,
    933,
    934,
    935,
    936,
    940,
    941,
    942,
    943,
    945,
    946,
    947,
    948,
    949,
    960,
    961,
    962,
    963,
    964,
    965,
    966,
    967,
    968,
    969,
    970,
    971,
    972,
    973,
    974,
    975,
    976,
    977,
    978,
    979,
    1060,
    1101,
    1102,
    1103,
    1104,
    1105,
    1106,
    1107,
    1108,
    1109,
    1110,
    1111,
    1112,
    1113,
    1114,
    1115,
    1116,
    1117,
    1118,
    1119,
    1120,
    1136,
    1137,
    1145,
    1158,
    1159,
    1160,
    1161,
    1164,
    1165,
    1747,
    1748,
    1749,
    1750,
    1751,
    1752,
    12253,
    12280,
    12281,
    12283,
    12284,
    12291,
    12589,
    12830,
    13609,
    13610,
    13611,
    13612,
    13613,
    13614,
    13615,
    13616,
    13617,
    13618,
    13619,
    13808,
    15506,
    15507,
    15508,
    15519,
    15520
  }
  local tUnlocked = {}
  for i = 1, #tNeedCheckItemIdS do
    if isItemUnlockByItemId(tNeedCheckItemIdS[i]) then
      local unlockedId = tNeedCheckItemIdS[i]
      if 10000 < unlockedId then
        unlockedId = unlockedId - 10000
      end
      tUnlocked[#tUnlocked + 1] = unlockedId
    end
  end
  if MCodeMgr then
    print(">>>>>>>>>>>>>>>>>>>>>>>>>>>")
    print(JSON:encode(tUnlocked))
    MCodeMgr:onUnlockItem(tostring(uin), JSON:encode(tUnlocked))
  end
end

function setMainFrameUI(name, visible)
  print(">>>>", name, visible)
  if name == "Backpack" or name == "Rocket" then
    return
  end
  if not getglobal(name) then
    return
  end
  getglobal(name):Hide()
end

function checkCanOpenBackpack_MiniCode()
  local status = MCodeMgr:getMainPlayUIStatus("Backpack")
  if not status then
    ShowGameTips("\229\189\147\229\137\141\229\133\179\229\141\161\230\154\130\230\151\182\230\151\160\230\179\149\228\189\191\231\148\168\232\131\140\229\140\133")
  end
  return status
end

function checkCanOpenPlayerHPBar_Minicode()
  if not MCodeMgr:getMainPlayUIStatus("PlayerHPBar") then
    PlayerHPBar_ShowOrHide(false)
  end
end

function checkCanOpenPlayerHunger_Minicode()
  if not MCodeMgr:getMainPlayUIStatus("PlayerHungerBar") then
    PlayerHungerBar_ShowOrHide(false)
  end
end

function checkCanOpenFlyBtn_Minicode()
  if not MCodeMgr:getMainPlayUIStatus("PlayMainFrameFly") then
    getglobal("PlayMainFrameFly"):Hide()
  end
end

function checkCanOpenSneakBtn_MiniCode()
  if not MCodeMgr:getMainPlayUIStatus("PlayMainFrameSneak") then
    getglobal("PlayMainFrameSneak"):Hide()
  end
end

function checkCanOpenRocket_MiniCode()
end

function checkCanOpenPlayerExp_MiniCode()
  if not MCodeMgr:getMainPlayUIStatus("PlayerExpBar") then
    LevelExpBar_ShowOrHide(false)
  end
end

function resetLevelRules_MiniCode()
  print(">>>> resetLevelRules_MiniCode start")
  MCodeMgr:setMouseFilter(false)
  MCodeMgr:setMouseFilter(false, 0)
  MCodeMgr:allowFlying(true)
  getglobal("ChatContentFrame"):Show()
  getglobal("PlayShortcut"):Show()
  getglobal("PlayMainFrameBackpack"):Show()
  MCodeMgr:setRule(-3, true)
  print(">>>> resetLevelRules_MiniCode end")
end

function showUISwitch_MiniCode()
  for i = 1, #t_UIName do
    local frame = getglobal(t_UIName[i])
    frame:Show()
  end
  getglobal("GameSetFrame"):Hide()
  getglobal("UIHideFrame"):Hide()
  if CurMainPlayer then
    CurMainPlayer:setUIHide(false)
    UnhideAllUI()
  end
end

function hideUISwitch_Minicode()
  GetIWorldConfig():setGameData("hideui", 1)
  getglobal("GameSetFrame"):Hide()
  HideAllUI()
end
