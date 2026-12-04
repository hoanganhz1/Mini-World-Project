MAX_SHORTCUT = 8
ShortCut_SelectedIndex = -1
CurPlayerExpVal = 0
ShowBallOperateTipsTime = 0
local math = _G.math
local PlayMain = {}
_G.PlayMain = PlayMain

function PlayMain:onToggleRenderInfo(enable)
end

local BattleCoundBlinkingTime = 0
local BossHpShown = 0
local GVoiceSpeechUsageBeginTime = 0
local GetMuteFlag = 0
local lastTimeCombineTransform = 0
local checkingSleepingPlayers = true
local GVoiceJoinRoomBtnShown = false
local MobileTipsShowed = false
local coloredGunAndEgeSelectedColor = -1
local AvatarSummonIndex = 0
t_UIName = {
  "PlayMainFrame",
  "GongNengFrame"
}

function Playmain_ShowFlyBtn()
  print("Playmain_ShowFlyBtn:")
  local flybtn = getglobal("PlayMainFrameFly")
  flybtn:Show()
  flybtn:SetPoint("top", "PlayMainFrameFlyUp", "bottom", 0, 0)
end

function UIHideFrame_OnLoad()
end

function UIHideFrame_OnShow()
  if SdkManager:isShareEnabled() then
    getglobal("UIHideFrameScreenshotBtn"):Show()
  else
    getglobal("UIHideFrameScreenshotBtn"):Hide()
  end
  if GetClientInfo():isPC() then
    local state = GetIWorldConfig():getGameData("hideui")
    if state == 0 then
      getglobal("UIHideFrameScreenshotBtn"):Hide()
      getglobal("UIHideFrameExitBtn"):Hide()
    elseif state == 1 then
      getglobal("UIHideFrameExitBtn"):Show()
    end
  end
end

function UIHideFrame_OnClick()
end

function UIHideFrame_OnUpdate()
end

function UnhideAllUI()
  GetIWorldConfig():setGameData("hideui", 0)
  ClientMgrAppalyGameSetData()
  for i = 1, #t_UIName do
    local frame = getglobal(t_UIName[i])
    frame:Show()
  end
  getglobal("UIHideFrame"):Hide()
  if CurMainPlayer then
    CurMainPlayer:setUIHide(false)
  end
  if 0 < CUR_WORLD_MAPID and BossHpShown == 1 and not getglobal("BossHpFrame"):IsShown() then
    getglobal("BossHpFrame"):Show()
    BossHpShown = 0
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    ShowHomeMainUI()
    getglobal("GongNengFrame"):Hide()
    HomeLandGuideTaskCall("ShowUi", true)
  end
  GetInst("MiniUIManager"):ShowMiniUI()
end

function UIHideFrameExitBtn_OnClick()
  if IsUGCEditingHighMode() then
    if GetInst("MiniUIManager"):IsShown("SceneShotFrameAutoGen") then
      return
    end
    AccelKey_HideUIToggle()
    return
  end
  UnhideAllUI()
  if UIEditorDef then
    UIEditorDef:UIHideModelQuite()
  end
end

local function checkUpdateWaterCannonGunModelTexture(currentCount)
  local maxNum = LuaConstants:get().oxygen_pack_full_bullet_num
  local percent = math.ceil(currentCount / maxNum * 100)
  local texureid = 1
  if percent <= 0 then
    texureid = 1
  elseif percent <= 25 then
    texureid = 2
  elseif percent <= 60 then
    texureid = 3
  else
    texureid = 4
  end
  CurMainPlayer:updateToolModelTexture(texureid)
end

function SetGunMagazine(currentCount, maxCount, isColorGunInhale)
  if CurMainPlayer and CurMainPlayer:getUsingEmitter() then
    getglobal("GunMagazine"):Hide()
    getglobal("ColoreSelectedFrame"):Hide()
    getglobal("SetSightingTelescopeBtn"):Hide()
    GetInst("UgcMsgHandler"):GetToolsBar():dispatcher(SceneEditorUIDef.common.hide_autoaiming)
    return
  end
  if currentCount == -1 then
    getglobal("GunMagazine"):Hide()
    getglobal("ColoreSelectedFrame"):Hide()
    getglobal("SetSightingTelescopeBtn"):Hide()
    GetInst("UgcMsgHandler"):GetToolsBar():dispatcher(SceneEditorUIDef.common.hide_autoaiming)
  else
    local tips = getglobal("GunMagazineTips")
    local background = getglobal("GunMagazineBackground")
    local toolId = CurMainPlayer:getCurToolID()
    local coloredGunOrEgg = toolId == ITEM_COLORED_GUN or toolId == ITEM_COLORED_EGG or toolId == ITEM_COLORED_EGG_SMALL
    if coloredGunOrEgg or IsDyeableBlockLua(toolId) then
      local selection = getglobal("ColoreSelected")
      if CurMainPlayer:getSelectedColor() == -1 then
        tips:SetTextColor(255, 255, 255)
        selection:SetColor(255, 255, 255)
        selection:SetTexUV("icon_colour_c.png")
      else
        local curSelectedColor = CurMainPlayer:getSelectedColor()
        local isValidMode = not CurWorld or CurWorld:isGameMakerMode() or CurWorld:isCreativeMode()
        if isColorGunInhale then
          coloredGunAndEgeSelectedColor = curSelectedColor
        end
        if not isColorGunInhale and coloredGunOrEgg and isValidMode then
          if coloredGunAndEgeSelectedColor == -1 then
            tips:SetTextColor(255, 255, 255)
            selection:SetColor(255, 255, 255)
            selection:SetTexUV("icon_colour_c.png")
            CurMainPlayer:setSelectedColor(-1)
          else
            CurMainPlayer:setSelectedColor(coloredGunAndEgeSelectedColor)
            curSelectedColor = coloredGunAndEgeSelectedColor
            local r, g, b
            b = curSelectedColor % 256
            g = curSelectedColor / 256 % 256
            r = curSelectedColor / 65536 % 256
            tips:SetTextColor(r, g, b)
            selection:SetColor(r, g, b)
            selection:SetTexUV("icon_colour.png")
          end
        else
          local r, g, b
          b = curSelectedColor % 256
          g = curSelectedColor / 256 % 256
          r = curSelectedColor / 65536 % 256
          tips:SetTextColor(r, g, b)
          selection:SetColor(r, g, b)
          selection:SetTexUV("icon_colour.png")
        end
      end
      if IsDyeableBlockLua(toolId) and WorldMgr and WorldMgr:getSpecialType() == HOME_GARDEN_WORLD then
        return
      end
      getglobal("ColoreSelectedFrame"):Show()
      background:SetTexUV("icon_colour.png")
      tips:SetText(GetS(6034))
    else
      getglobal("ColoreSelectedFrame"):Hide()
      background:SetTexUV("icon_bullet.png")
      tips:SetTextColor(255, 255, 255)
      tips:SetText(currentCount .. "/" .. maxCount)
    end
    if CurMainPlayer:getCurToolID() == ITEM_WATER_CANNON then
      checkUpdateWaterCannonGunModelTexture(currentCount)
    end
    getglobal("GunMagazine"):Show()
    GetInst("UgcMsgHandler"):GetToolsBar():dispatcher(SceneEditorUIDef.common.show_autoaiming)
  end
end

function SetColoredGunOrEggSelectedColor(color)
  if CurWorld and not CurWorld:isGameMakerMode() and not CurWorld:isCreativeMode() then
    return
  end
  if not CurMainPlayer then
    coloredGunAndEgeSelectedColor = -1
    return
  end
  local toolId = CurMainPlayer:getCurToolID()
  if toolId == ITEM_COLORED_GUN or toolId == ITEM_COLORED_EGG or toolId == ITEM_COLORED_EGG_SMALL then
    coloredGunAndEgeSelectedColor = color
  end
end

function GetColoredGunOrEggSelectedColor()
  if CurWorld and not CurWorld:isGameMakerMode() and not CurWorld:isCreativeMode() then
    return -1
  end
  local toolId = CurMainPlayer:getCurToolID()
  if toolId == ITEM_COLORED_GUN or toolId == ITEM_COLORED_EGG or toolId == ITEM_COLORED_EGG_SMALL then
    return coloredGunAndEgeSelectedColor
  else
    return -1
  end
end

function SprayPaintChange(isNext)
  if not GetInst("MiniUIManager"):IsShown("GameSprayPaintAutoGen") then
    local index = ShortCut_SelectedIndex
    local step = isNext and -1 or 1
    index = index + step
    if index < 0 then
      index = MAX_SHORTCUT - 1
    end
    if index > MAX_SHORTCUT then
      index = 1
    end
    if CurMainPlayer ~= nil then
      CurMainPlayer:onSetCurShortcut(index)
      ShortCutFrame_Selected(index)
    end
  end
end

function UpdatePaintChangeBtn()
  if CurMainPlayer and CurMainPlayer:getCurToolID() == ITEM_PAINTTANK then
    local tips = getglobal("PaintChangeFrameTips")
    local background = getglobal("PaintChangeFrameBackground")
    local icon = getglobal("PaintChangeFrameIcon")
    tips:SetTextColor(255, 255, 255)
    tips:SetText(GetS(30612))
    background:SetTexUV("icon_colour.png")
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
        SetItemIcon(icon, curPaintItem.item_id)
        icon:Show()
      else
        icon:Hide()
      end
    else
      icon:Hide()
    end
    getglobal("PaintChangeFrame"):Show()
  else
    getglobal("PaintChangeFrame"):Hide()
  end
end

function UIHideFrameScreenshotBtn_OnClick()
  local id = CurWorld:getOWID()
  GongNengFrameScreenshotBtn_OnClick()
  HideAllUI()
end

function SurvivalGameNovice_OnClick()
  if not NoviceClickSwitch then
    return
  end
  if not AccountManager:getNoviceGuideState("welcome") then
    getglobal("GuideTipsFrame"):Hide()
    AccountManager:setNoviceGuideState("welcome", true)
    AccountManager:setCurNoviceGuideTask(2)
    ShowCurNoviceGuideTask()
    this:Hide()
  end
end

function ExtremityTipsFrame_OnShow()
  HideAllFrame("ExtremityTipsFrame", false)
  local descRich = getglobal("ExtremityTipsFrameDesc")
  if CurWorld:getCurMapID() == 2 then
    descRich:SetText(GetS(20207), 216, 187, 142)
    getglobal("ExtremityTipsFrameTitle"):SetText(GetS(20206))
    getglobal("ExtremityTipsFrameFightIcon"):SetTexUV("xtc_icon06")
    getglobal("ExtremityTipsFrameNotice"):Hide()
  else
    getglobal("ExtremityTipsFrameFightIcon"):SetTexUV("xtc_icon01")
    getglobal("ExtremityTipsFrameTitle"):SetText(GetS(3180))
    getglobal("ExtremityTipsFrameNotice"):Hide()
    descRich:SetText(GetS(3182), 216, 187, 142)
  end
  if not getglobal("ExtremityTipsFrame"):IsReshow() and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  if IsUGCEditing() then
    GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
  end
end

function ExtremityTipsFrame_OnHide()
  if not getglobal("ExtremityTipsFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function ExtremityTipsFrame_OnClick()
  getglobal("ExtremityTipsFrame"):Hide()
end

function newTotemMsgbox(x, y, z, mapid)
  local totempos = {
    x = x,
    y = y,
    z = z,
    mapid = mapid
  }
  MessageBox(5, GetS(9002), function(btn, totempos)
    if btn == "left" then
      WorldMgr:addTotemPoint(totempos.x, totempos.y, totempos.z, totempos.mapid)
    end
  end, totempos)
end

t_allFrame = {
  "CreateBackpackFrame",
  "StorageBoxFrame",
  "FurnaceOxyFrame",
  "RepairFrame",
  "CraftingTableFrame",
  "AchievementFrame",
  "BuffFrame",
  "EnchantFrame",
  "IntroduceFrame",
  "MonumentFrame",
  "MapFrame",
  "NpcTradeFrame",
  "StarConvertFrame",
  "ExtremityTipsFrame",
  "ArchiveGradeFrame",
  "RideFrame",
  "BattleEndFrame",
  "AccRideCallFrame",
  "FeedBackFrame",
  "RoleAttrFrame",
  "RoomUIFrame",
  "FriendUIFrame",
  "GameSetFrame",
  "ActivityFrame",
  "AdvertFrame",
  "MarketActivityFrame",
  "FeedBackFrame",
  "KeyDescriptionFrame",
  "OutGameConfirmFrame",
  "ScreenEffectFrame",
  "InstructionParserFrame",
  "SignalParserFrame",
  "BlueprintFrame",
  "ActionLibraryFrame",
  "CharacterActionFrame",
  "MeasureDistanceFrame",
  "DeveloperStoreSkuFrame",
  "DeveloperStoreBuyItemFrame",
  "DeveloperStoreMapPurchaseFrame",
  "BluePrintDrawingFrame",
  "MapModelLibFrame",
  "CreateMonsterFrame",
  "ChooseOrganismFrame",
  "TransferFrame",
  "ChooseTransferDestinationFrame",
  "GameSignEditFrame",
  "VehicleEditFrame",
  "ActorEditSelectModelFrame",
  "ActorEditFrame",
  "VehicleActioner",
  "FullyCustomModelSelect",
  "FullyCustomModelEditor",
  "scriptprint",
  "ToolModeFrame",
  "DeveloperRuntimeInfo",
  "ResourceCenter",
  "ResourceCenterMoveFile",
  "ResourceCenterSelectFolder",
  "ResourceCenterAddFolder",
  "ResourceShopPluginSelect",
  "ResourceShopKindSelect",
  "ResourceShop",
  "HomeMain",
  "AltarAwardsEdit",
  "Pot",
  "Craft",
  "Furnace",
  "CraftSelectMenu",
  "Inlay",
  "Merge",
  "Ldentify",
  "HolographicMainmenu",
  "HolographicCartoon",
  "HolographicFullScreen",
  "SleepNoticeFrame",
  "MItemTipsFrame",
  "ShopAdNpc",
  "NewSleepNoticeFrame",
  "FriendChatFrame"
}
local t_allFrame_miniui = {
  MessageBoxFrame = {
    closeFunc = function()
      GetInst("MessageBoxFrameMgr"):CloseUI()
    end
  },
  GiftPackFrame = {
    closeFunc = function()
      GetInst("GiftPackFrameMgr"):CloseUI()
    end
  }
}
local t_DeathFrames = {}
local t_DeathFrames_miniui = {
  "ExtremityDeathFrameAutoGen",
  "DeathFrameAutoGen",
  "BattleDeathFrameAutoGen"
}

function checkCanHideFrame(frameName)
  if frameName ~= "MessageBoxFrame" then
    return true
  end
  if AccountManager.is_policy_limit_login then
    return AccountManager:is_policy_limit_login()
  end
  return true
end

function HideAllFrame(frameName, isHideMain, isIgnoreMiniUI)
  local isShowHpInfo = HpBarFrame_IsShown()
  local isShowCompass = PixelMapInterface:IsShowCompass()
  local isDead = false
  local isDeadFrame = false
  for i = 1, #t_DeathFrames do
    local deathFrame = getglobal(t_DeathFrames[i], true)
    if not isDead and deathFrame and deathFrame:IsShown() then
      isDead = true
    end
    if not isDeadFrame and frameName == t_DeathFrames[i] then
      isDeadFrame = true
    end
  end
  if not isDead then
    for i = 1, #t_DeathFrames_miniui do
      local isShown = GetInst("MiniUIManager"):IsShown(t_DeathFrames_miniui[i])
      if isShown then
        isDead = true
      end
      if not isDeadFrame and frameName == t_DeathFrames_miniui[i] then
        isDeadFrame = true
      end
    end
  end
  if isDead and not isDeadFrame and frameName ~= nil then
    getglobal(frameName):Hide()
    return
  end
  
  local function needHide(hideFrameName)
    local ignoreCfg = {
      AccRideCallFrame = {
        "ToolModeFrame"
      }
    }
    local list = ignoreCfg[frameName]
    if list then
      for i = 1, #list do
        if hideFrameName == list[i] then
          return false
        end
      end
    end
    return true
  end
  
  for i = 1, #t_allFrame do
    if t_allFrame[i] ~= frameName and needHide(t_allFrame[i]) and checkCanHideFrame(t_allFrame[i]) then
      local frame = getglobal(t_allFrame[i], true)
      if frame and frame:IsShown() then
        local mvcFrame = GetInst("UIManager"):GetCtrl(t_allFrame[i])
        if mvcFrame then
          if mvcFrame.CloseBtnClicked then
            print("kekeke mvc CloseBtnClicked")
            mvcFrame:CloseBtnClicked()
          else
            GetInst("UIManager"):Close(t_allFrame[i])
          end
        else
          frame:Hide()
        end
      end
    end
  end
  for key, value in pairs(t_allFrame_miniui) do
    if key ~= frameName and needHide(key) and checkCanHideFrame(key) and value.closeFunc then
      value.closeFunc()
    end
  end
  if isHideMain then
    getglobal("GongNengFrame"):Hide()
    PlayMainFrameUIHide()
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    HomeLandGuideTaskCall("ShowUi", false)
  end
  if not isIgnoreMiniUI then
    GetInst("UGCCommon"):OnHideAllUI()
    if gFunc_IsNewMiniUIEnable and gFunc_IsNewMiniUIEnable() then
      if isAbroadEvn() then
        GetInst("MiniUIManager"):HideAllUIWithoutFrameName({
          "MainV2LobbyCtrl",
          "StarStationInfoFrameAutoGen",
          "TaskTrackCtrl",
          "MusicOpCompAutoGen",
          "VehicleAssemblyTipsAutoGen",
          "DeveloperUIRoot"
        })
        HideMiniLobby()
      else
        GetInst("MiniUIManager"):HideAllUIWithoutFrameName({
          "StarStationInfoFrameAutoGen",
          "TaskTrackCtrl",
          "MusicOpCompAutoGen",
          "VehicleAssemblyTipsAutoGen",
          "AIDebugMainAutoGen",
          "DeveloperUIRoot",
          "TeachingAutoGen"
        })
      end
    end
  end
  if ClientCurGame and ClientCurGame:isInGame() and GetInst("QQMusicPlayerManager") and GetInst("QQMusicPlayerManager"):IsMusicPlayerOpened() then
    GetInst("QQMusicPlayerManager"):OpenUI()
  end
  if ClientCurGame and ClientCurGame:isInGame() and GetInst("MiniClubPlayerManager") and GetInst("MiniClubPlayerManager"):IsOpen() then
    GetInst("MiniClubPlayerManager"):OpenUI()
  end
  if not (not isHideMain and ClientCurGame and ClientCurGame:isInGame() and isShowCompass) or IsInHomeLandMap and IsInHomeLandMap() then
  else
    PixelMapInterface:ShowCompass()
  end
  if not (ClientCurGame and ClientCurGame:isInGame()) or CurWorld then
  end
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld then
    HpBarFrame_Shown(isShowHpInfo)
  end
end

function HideAllFrameMiniUI(frameName, isHideMain)
  local isDead = false
  local isDeadFrame = false
  for i = 1, #t_DeathFrames_miniui do
    if not isDead and GetInst("MiniUIManager"):IsShown(t_DeathFrames_miniui[i]) then
      isDead = true
    end
    if not isDeadFrame and frameName == t_DeathFrames_miniui[i] then
      isDeadFrame = true
    end
  end
  if isDead and not isDeadFrame and frameName ~= nil then
    GetInst("MiniUIManager"):CloseUI(frameName)
    return
  end
  
  local function needHide(hideFrameName)
    local ignoreCfg = {
      AccRideCallFrame = {
        "ToolModeFrame"
      }
    }
    local list = ignoreCfg[frameName]
    if list then
      for i = 1, #list do
        if hideFrameName == list[i] then
          return false
        end
      end
    end
    return true
  end
  
  for i = 1, #t_allFrame do
    if t_allFrame[i] ~= frameName and needHide(t_allFrame[i]) and checkCanHideFrame(t_allFrame[i]) then
      local frame = getglobal(t_allFrame[i], true)
      if frame and frame:IsShown() then
        local mvcFrame = GetInst("UIManager"):GetCtrl(t_allFrame[i])
        if mvcFrame then
          if mvcFrame.CloseBtnClicked then
            print("kekeke mvc CloseBtnClicked")
            mvcFrame:CloseBtnClicked()
          else
            GetInst("UIManager"):Close(t_allFrame[i])
          end
        else
          frame:Hide()
        end
      end
    end
  end
  for key, value in pairs(t_allFrame_miniui) do
    if key ~= frameName and needHide(key) and checkCanHideFrame(key) and value.closeFunc then
      value.closeFunc()
    end
  end
  if isHideMain then
    getglobal("GongNengFrame"):Hide()
    PlayMainFrameUIHide()
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    HomeLandGuideTaskCall("ShowUi", false)
  end
  GetInst("UGCCommon"):OnHideAllUI()
  if gFunc_IsNewMiniUIEnable and gFunc_IsNewMiniUIEnable() then
    local ignoreFrames = GetNotGameFGUIList()
    if frameName ~= nil then
      local destIgnoreFrames = {}
      for k, v in pairs(ignoreFrames or {}) do
        if v then
          table.insert(destIgnoreFrames, k)
        end
      end
      table.insert(destIgnoreFrames, frameName)
      GetInst("MiniUIManager"):HideAllUIWithoutFrameName(destIgnoreFrames)
    else
      GetInst("MiniUIManager"):HideAllUI(ignoreFrames)
    end
  end
  if ClientCurGame and ClientCurGame:isInGame() and GetInst("QQMusicPlayerManager") and GetInst("QQMusicPlayerManager"):IsMusicPlayerOpened() then
    GetInst("QQMusicPlayerManager"):OpenUI()
  end
  if ClientCurGame and ClientCurGame:isInGame() and GetInst("MiniClubPlayerManager") and GetInst("MiniClubPlayerManager"):IsOpen() then
    GetInst("MiniClubPlayerManager"):OpenUI()
  end
  if not (not isHideMain and ClientCurGame and ClientCurGame:isInGame()) or IsInHomeLandMap and IsInHomeLandMap() then
  else
    PixelMapInterface:ShowCompass()
  end
  if not (ClientCurGame and ClientCurGame:isInGame()) or CurWorld then
  end
end

function GetNotGameFGUIList()
  if isAbroadEvn() then
    return {
      MainV2LobbyCtrl = true,
      MapArchiveListAutoGen = true,
      GameHallMainAutoGen = true,
      GuideStepView_CreateRole = true,
      GuideStepView_Lobby = true,
      GuideStepView_MultiLobby = true,
      GuideStepView_Single = true,
      GuideStepView_MoreGame = true,
      GuideStepView_Single = true,
      TaskTrackCtrl = true
    }
  else
    return {
      BotConversationsFrameAutoGen = true,
      TaskTrackCtrl = true,
      MusicOpCompAutoGen = true,
      AIDebugMainAutoGen = true,
      StarStationInfoFrameAutoGen = true
    }
  end
end

function ShowMainFrame()
  if GetIWorldConfig():getGameData("hideui") == 1 then
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    ShowHomeMainUI()
    getglobal("GongNengFrame"):Hide()
  else
    getglobal("GongNengFrame"):Show()
  end
  GetInst("UGCCommon"):AfterHideAllUI()
  PlayMainFrameUIShow()
  GetInst("UGCCommon"):RefreshEditUI()
end

function HideAllUI(isHideHideFrame)
  for i = 1, #t_UIName do
    local frame = getglobal(t_UIName[i])
    if frame and frame:IsShown() then
      frame:Hide()
    end
  end
  GetInst("StarStationManager"):closeStarStationView(3)
  for i = 1, #t_allFrame do
    local frame = getglobal(t_allFrame[i])
    if frame and frame:IsShown() and checkCanHideFrame(t_allFrame[i]) then
      local mvcFrame = GetInst("UIManager"):GetCtrl(t_allFrame[i])
      if mvcFrame then
        if mvcFrame.CloseBtnClicked then
          print("kekeke mvc CloseBtnClicked")
          mvcFrame:CloseBtnClicked()
        else
          GetInst("UIManager"):Close(t_allFrame[i])
        end
      else
        frame:Hide()
      end
    end
  end
  for key, value in pairs(t_allFrame_miniui) do
    if key ~= frameName and checkCanHideFrame(key) and value.closeFunc then
      value.closeFunc()
    end
  end
  if CUR_WORLD_MAPID > 0 then
    if IsUIFrameShown("BossHpFrame") then
      getglobal("BossHpFrame"):Hide()
      BossHpShown = 1
    end
    if IsUIFrameShown("PlotFrame") then
      getglobal("PlotFrame"):Hide()
    end
  end
  CurMainPlayer:setUIHide(true)
  if getglobal("UIHideFrame") then
    if not isHideHideFrame then
      getglobal("UIHideFrame"):Show()
    else
      getglobal("UIHideFrame"):Hide()
    end
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    HomeLandGuideTaskCall("ShowUi", false)
  end
end

local NeedOpenMakerRunGame = false

function OpenGameCloseBtn_OnClick()
  getglobal("OpenGame"):Hide()
  NeedOpenMakerRunGame = false
end

function OpenGameOkBtnBtn_OnClick()
  ClientCurGame:hostStartGame()
  getglobal("OpenGame"):Hide()
  NeedOpenMakerRunGame = false
end

function GetNeedOpenMarkRunGame()
  return NeedOpenMakerRunGame
end

function SetNeedOpenMarkRunGame(value)
  NeedOpenMakerRunGame = value
end

function OpenGame_OnLoad()
  OpenGame_AddGameEvent()
end

local actorInviteTimer
isPlayingactorInviteAni = false
isActorInviteBtnCoolingTime = false
MAX_ACTION_INVITE_TIME = 15

function OpenGame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.UpdateActorInvite, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateActorInvite, context)
    arg1 = GameEventType.UpdateActorInvite
    OpenGame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.WaitHostStartGame, function(context)
    NewEventBridgeOldEvent(GameEventType.WaitHostStartGame, context)
    arg1 = GameEventType.WaitHostStartGame
    OpenGame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.CloseHostStartGame, function(context)
    NewEventBridgeOldEvent(GameEventType.CloseHostStartGame, context)
    arg1 = GameEventType.CloseHostStartGame
    OpenGame_OnEvent()
  end)
end

function OpenGame_OnEvent()
  if arg1 == "GIE_WAITHOST_STARTGAME" and IsRoomOwner() then
    NeedOpenMakerRunGame = true
    getglobal("OpenGame"):Show()
  elseif arg1 == "GIE_CLOSE_HOST_STARTGAME" and IsRoomOwner() then
    NeedOpenMakerRunGame = false
    getglobal("OpenGame"):Hide()
  elseif arg1 == "GIE_UPDATE_ACTORINVITE" then
    if GetInst("actionExpressionManager"):IsOpenNew() then
      GetInst("actionExpressionManager"):HangleUpdateActorInviteEvent()
    else
      local ge = GameEventQue:getCurEvent()
      local info = {
        targetUin = ge.body.actorInvite.targetuin,
        actId = ge.body.actorInvite.actId,
        inviteType = ge.body.actorInvite.inviteType,
        lastTime = MAX_ACTION_INVITE_TIME + os.time()
      }
      if info.inviteType == 0 then
        local refuseTime = getkv("ActorInviteRefuseTime" .. info.targetUin) or nil
        local timeSpace = 180
        local time = getServerTime() - timeSpace * 60
        if refuseTime and tonumber(refuseTime) > tonumber(time) then
          return
        end
        ShowGameTips(GetS(15292))
        getglobal("ActorInviteTipBtn"):Show()
        local Ani = getglobal("ActorInviteTipBtnAni")
        if Ani then
          local actInviteDef = getActInviteDefById(info.actId)
          if actInviteDef then
            local imgUrl = "ui/mobile/effect/ui_zbhz_" .. actInviteDef.ActID .. ".png"
            Ani:SetTexture(imgUrl, true)
            Ani:SetUVAnimation(120, true)
          end
        end
        isPlayingactorInviteAni = true
        if actorInviteTimer then
          threadpool:kick(actorInviteTimer)
        end
        actorInviteTimer = threadpool:delay(MAX_ACTION_INVITE_TIME, function()
          isPlayingactorInviteAni = false
          getglobal("ActorInviteTipBtn"):Hide()
        end)
        setActorInviteInfo(info)
      elseif info.inviteType == 1 then
        local uin = CurMainPlayer:getUin()
        local targetUin = info.targetUin
        CurMainPlayer:playSkinAct(info.actId, uin, targetUin)
      elseif info.inviteType == 2 then
        ShowGameTips(GetS(15289))
      elseif info.inviteType == 3 then
        ShowGameTips(GetS(15290))
      end
    end
  elseif arg1 == "GE_WORLD_CHANGE" then
    Report418Event(3)
  end
end

function OpenGame_OnHide()
  if not getglobal("OpenGame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function OpenGame_OnShow()
  if not getglobal("OpenGame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

local RocketInSpace = false

function RocketUIFrameChange(isshow, posy)
  if isshow then
    if not getglobal("RocketUIFrame"):IsShown() then
      getglobal("RocketUIFrame"):Show()
    end
    if getglobal("MapFrame"):IsShown() then
      getglobal("RocketUIFrameLeft"):Hide()
    else
      getglobal("RocketUIFrameLeft"):Show()
    end
    if 25600 <= posy then
      posy = 25600
      if not RocketInSpace then
        RocketInSpace = true
        getglobal("RocketUIFrameMask"):Show()
        getglobal("RocketUIFrameMask"):SetBlendAlpha(0)
      end
    else
      if RocketInSpace then
        RocketInSpace = false
      end
      getglobal("RocketUIFrameMask"):Hide()
    end
    local offsetY = math.ceil(posy / 25600 * 190)
    getglobal("RocketUIFrameLeftIcon"):SetPoint("bottom", "RocketUIFrameLeftBkg", "bottom", 0, -3 - offsetY)
  else
    getglobal("RocketUIFrame"):Hide()
    RocketInSpace = false
  end
end

function RocketUIFrame_OnUpdate()
  if RocketInSpace then
    local alpha = getglobal("RocketUIFrameMask"):GetBlendAlpha() + 0.016666666666666666
    if 1 <= alpha then
      alpha = 1
      RocketInSpace = false
      getglobal("RocketUIFrameMask"):Hide()
      if CurMainPlayer then
        local rocket = CurMainPlayer:getRidingRocket()
        if rocket then
          local targetMapId = CurMainPlayer:getCurWorldMapId() == 0 and 2 or 0
          if CurMainPlayer:getCurWorldMapId() >= 0 and CurMainPlayer:getCurWorldMapId() <= 2 then
            getglobal("CompassBirthplace"):Show()
          else
            getglobal("CompassBirthplace"):Hide()
          end
          rocket:teleportMap(targetMapId)
        end
      end
    end
    GetMusicManager():SetMusicVolume(1 - alpha)
    getglobal("RocketUIFrameMask"):SetBlendAlpha(alpha)
  end
end

function PlayShortcut_OnLoad()
  this:setUpdateTime(0.1)
  this:RegisterEvent("GE_SPRAY_PAINT")
  PlayShortcut_AddGameEvent()
  for i = 1, MAX_SHORTCUT do
    local ShortcutBtn = getglobal("ToolShortcut" .. i)
    local ShortcutIcon = getglobal("ToolShortcut" .. i .. "Icon")
    if GetClientInfo():isMobile() then
      ShortcutBtn:SetPoint("left", "PlayShortcut", "left", (i - 1) * 80 + 85, -2)
      ShortcutBtn:SetSize(80, 80)
      ShortcutIcon:SetSize(68, 68)
    else
      ShortcutBtn:SetPoint("left", "PlayShortcut", "left", (i - 1) * 57 + 63, -2)
      ShortcutBtn:SetSize(57, 57)
    end
    local numFont = getglobal("ToolShortcut" .. i .. "Num")
    local numFontBG = getglobal("ToolShortcut" .. i .. "TagBkg")
    if GetClientInfo():isPC() then
      numFont:Show()
      numFontBG:Show()
    else
      numFont:Hide()
      numFontBG:Hide()
    end
  end
end

function PlayShortcut_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    PlayShortcut_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.ShortcoutSelected, function(context)
    NewEventBridgeOldEvent(GameEventType.ShortcoutSelected, context)
    arg1 = GameEventType.ShortcoutSelected
    PlayShortcut_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.SprayPaintChange, function(context)
    NewEventBridgeOldEvent(GameEventType.SprayPaintChange, context)
    arg1 = GameEventType.SprayPaintChange
    PlayShortcut_OnEvent()
  end)
end

ShortCutNoviceShow = false
ShortCutOffset = 0

function PlayShortcut_OnUpdate()
  if getglobal("PlayShortcut"):IsShown() and ShortCutNoviceShow then
    ShortCutOffset = ShortCutOffset + 25
    if ShortCutOffset > 100 then
      ShortCutOffset = 100
      ShortCutNoviceShow = false
    end
    getglobal("PlayShortcut"):SetPoint("bottom", "PlayMainFrame", "bottom", 0, 100 - ShortCutOffset)
  end
  for i = 1, MAX_SHORTCUT do
    local cdBkg = getglobal("ToolShortcut" .. i .. "CoolingBkg")
    local cdPrecent = getglobal("ToolShortcut" .. i .. "CoolingPercent")
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local cd = 0
    if CurMainPlayer ~= nil then
      local totaltime = 1
      if CurMainPlayer.getSkillCDNew then
        cd, totaltime = CurMainPlayer:getSkillCDNew(itemId, cd, totaltime)
      end
      if cd <= 0 then
        if CurMainPlayer.getSkillCD then
          cd = CurMainPlayer:getSkillCD(itemId)
        end
        if 0 < cd and CurMainPlayer.getTotalSkillCD then
          cd = CurMainPlayer:getTotalSkillCD(itemId)
        end
      end
      if 0 < cd then
        cdBkg:Show()
        if 0 < totaltime then
          local pro = cd / totaltime
          local size = 85
          if GetClientInfo():isPC() then
            size = 60
          end
          if 1 < pro then
            pro = 1
          end
          cdBkg:SetSize(size * 0.82, size * pro * 0.82)
          cdPrecent:SetText(string.format("%.1f", cd))
        end
      else
        cdBkg:Hide()
        cdPrecent:SetText("")
      end
    end
  end
  UpdateCountDown(1)
end

function ShortCutFrame_UpdateOneGrid(grid_index)
  local n = grid_index + 1
  if grid_index >= ClientBackpack:getShortcutStartIndex() then
    n = n - ClientBackpack:getShortcutStartIndex()
  end
  local ShortcutBtn = getglobal("ToolShortcut" .. n)
  local ShortcutIcon = getglobal("ToolShortcut" .. n .. "Icon")
  local ShortcutNum = getglobal("ToolShortcut" .. n .. "Count")
  local ShortDurBkg = getglobal("ToolShortcut" .. n .. "DurBkg")
  local ShortDur = getglobal("ToolShortcut" .. n .. "Duration")
  local maxDuration = 0
  if IsInHomeLandMap and IsInHomeLandMap() then
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemSid = ClientBackpack:getGridSidStr(grid_index)
    if 0 < itemId then
      local itemData = GetInst("HomeLandDataManager"):GetBackpackItemByItemIdAndSid(itemId, itemSid) or {}
      local extData = itemData.goods_extend
      if extData and extData.max_durability_value and extData.now_durability_value then
        maxDuration = extData.max_durability_value
        if CurMainPlayer and ClientBackpack then
          local grid = CurMainPlayer:getBackPack():index2Grid(grid_index)
          if grid then
            grid:setDuration(extData.now_durability_value)
          end
        end
      end
    end
  end
  UpdateGridContent(ShortcutIcon, ShortcutNum, ShortDurBkg, ShortDur, grid_index, maxDuration)
  local ban = getglobal("ToolShortcut" .. n .. "Ban")
  CheckItemIsBan(grid_index, ban, ShortcutIcon)
end

function ShortCutFrame_UpdateAllGrids()
  if not ClientBackpack then
    return
  end
  local maxIndex = MAX_SHORTCUT - 1
  for i = 0, maxIndex do
    ShortCutFrame_UpdateOneGrid(ClientBackpack:getShortcutStartIndex() + i)
  end
end

function MusicItem_Selected()
  if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.music_item_selected)
    return
  end
  if GetInst("MiniUIManager"):IsShown("MusicOpCompAutoGen") then
    GetInst("MiniUIManager"):CloseUI("MusicOpCompAutoGen", true)
  end
  local itemId = ClientBackpack:getGridItem(ClientBackpack:getShortcutStartIndex() + ShortCut_SelectedIndex)
  local main_player_free = GetInst("MiniUIManager"):GetUI("main_player_freeAutoGen")
  if main_player_free then
    GetInst("MiniUIManager"):CloseUI("main_player_freeAutoGen")
  end
  if itemId and 0 < itemId then
    local itemDef = ItemDefCsv:get(itemId)
    if itemDef.Type == ITEM_TYPE_MUSIC and GetInst("songBookDataManager") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/MusicOpComp",
        "miniui/miniworld/c_ingame"
      })
      GetInst("MiniUIManager"):OpenUI("MusicOpComp", "miniui/miniworld/MusicOpComp", "MusicOpCompAutoGen", {disableOperateUI = true})
      local musicOpCompCtrl = GetInst("MiniUIManager"):GetCtrl("MusicOpComp")
      if ClientCurGame:isInGame() and 0 < AccountManager:getMultiPlayer() then
        if GetInst("songBookDataManager"):checkSystemIsOpen() then
          musicOpCompCtrl:VisibleMusicPlayModeBtn(true)
        end
      else
        musicOpCompCtrl:VisibleMusicPlayModeBtn(true)
      end
      musicOpCompCtrl:VisibleMusicPreinstallBtn(true)
      local data = GetInst("songBookDataManager"):getCurData()
      if data then
        local nameStr = DefMgr:filterString(data.name)
        musicOpCompCtrl:UpdateMusicPreintallBtnTips(nameStr)
      end
    end
  end
end

function Update_MusicItem_select()
  if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    return
  end
  if GetInst("MiniUIManager"):IsShown("MusicOpCompAutoGen") then
    GetInst("MiniUIManager"):CloseUI("MusicOpCompAutoGen", true)
  end
  local itemId = ClientBackpack:getGridItem(ClientBackpack:getShortcutStartIndex() + ShortCut_SelectedIndex)
  if 0 < itemId then
    local itemDef = ItemDefCsv:get(itemId)
    if itemDef.Type == ITEM_TYPE_MUSIC and GetInst("songBookDataManager") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/MusicOpComp",
        "miniui/miniworld/c_ingame"
      })
      GetInst("MiniUIManager"):OpenUI("MusicOpComp", "miniui/miniworld/MusicOpComp", "MusicOpCompAutoGen", {disableOperateUI = true})
      local musicOpCompCtrl = GetInst("MiniUIManager"):GetCtrl("MusicOpComp")
      if ClientCurGame:isInGame() and 0 < AccountManager:getMultiPlayer() then
        if GetInst("songBookDataManager"):checkSystemIsOpen() then
          musicOpCompCtrl:VisibleMusicPlayModeBtn(true)
        end
      else
        musicOpCompCtrl:VisibleMusicPlayModeBtn(true)
      end
      musicOpCompCtrl:VisibleMusicPreinstallBtn(true)
      local data = GetInst("songBookDataManager"):getCurData()
      if data then
        local nameStr = DefMgr:filterString(data.name)
        musicOpCompCtrl:UpdateMusicPreintallBtnTips(nameStr)
      end
    end
  end
end

function ShortCutFrame_Selected(index)
  index = index % MAX_SHORTCUT
  getglobal("BackpackFrame")
  if getglobal("BackpackFramePackFrame"):IsShown() or getglobal("StorageBoxFrame"):IsShown() then
    return
  end
  if ShortCut_SelectedIndex >= 0 then
    local selbox = getglobal("ToolShortcut" .. ShortCut_SelectedIndex + 1 .. "Check")
    selbox:Hide()
  end
  ShortCut_SelectedIndex = index
  if getglobal("PlayMainFrame"):IsShown() and CurWorld ~= nil and CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 12 or taskId == 13 or taskId == 17 or taskId == 18 then
      SetGridEffectForNoviceGuide()
    end
  end
  local selbox = getglobal("ToolShortcut" .. ShortCut_SelectedIndex + 1 .. "Check")
  selbox:Show()
  MusicItem_Selected()
  UpdatePaintChangeBtn()
  if CurMainPlayer:getCurToolID() == ITEM_PAINTTANK then
    local spray_id = getglobal("PaintChangeFrame"):GetClientUserData(0)
    if spray_id and 0 < spray_id then
      Paint_ReportEvent("MINI_TOOL_BAR", "GraffitiChooseButton", "view")
    end
  end
end

function HideShortCutAllItemBoxTexture()
  for i = 1, MAX_SHORTCUT do
    local boxTexture = getglobal("ToolShortcut" .. i .. "Check")
    boxTexture:Hide()
  end
end

function PlayShortcut_OnEvent()
  local ge = GameEventQue:getCurEvent()
  if arg1 == "GE_BACKPACK_CHANGE" then
    local grid_index = ge.body.backpack.grid_index
    if grid_index >= ClientBackpack:getShortcutStartIndex() and grid_index < ClientBackpack:getShortcutStartIndex() + 1000 then
      ShortCutFrame_UpdateOneGrid(grid_index)
      if getglobal("RoleFrame"):IsShown() then
        UpdateRoleFrameShortcutOneGrid(grid_index)
      elseif getglobal("CreateBackpackFrame"):IsShown() then
        UpdateCreateBackpackFrameShortcutOneGrid(grid_index)
      elseif not ResourceCenterNewVersionSwitch and getglobal("MapModelLibFrame"):IsShown() then
        MapModelShortCutFrame_UpdateOneGrid(grid_index)
      elseif ResourceCenterNewVersionSwitch and HasUIFrame("ResourceCenter") and getglobal("ResourceCenter"):IsShown() then
        GetInst("UIManager"):GetCtrl("ResourceCenter"):UpdateShortCut(grid_index)
      elseif HasUIFrame("HomelandBackpack") and getglobal("HomelandBackpack"):IsShown() then
        GetInst("UIManager"):GetCtrl("HomelandBackpack"):UpdateOneShortcut(grid_index)
      end
    elseif grid_index < 0 then
      ShortCutFrame_UpdateAllGrids()
      if getglobal("RoleFrame"):IsShown() then
        UpdateRoleFrameShortcutAllGrid()
      elseif getglobal("CreateBackpackFrame"):IsShown() then
        UpdateCreateBackpackFrameShortcutAllGrid()
      elseif HasUIFrame("HomelandBackpack") and getglobal("HomelandBackpack"):IsShown() then
        GetInst("UIManager"):GetCtrl("HomelandBackpack"):UpdateShortcuts()
      end
    end
    if (grid_index >= ClientBackpack:getShortcutStartIndex() and grid_index < ClientBackpack:getShortcutStartIndex() + 1000 or grid_index >= BACKPACK_START_INDEX and grid_index <= BACK_PACK_GRID_MAX) and grid_index and 0 <= grid_index then
      local itemId = ClientBackpack:getGridItem(grid_index)
      local itemNum = ClientBackpack:getItemCountInNormalPack(itemId)
      if itemId and itemId ~= 0 then
        local context = MNSandbox.SandboxContext():SetData_Number("itemId", itemId):SetData_Number("itemNum", itemNum)
        SandboxLua.eventDispatcher:Emit(nil, "ITEM_ADD", context)
      end
    end
    SetGridEffectForNoviceGuide()
    MusicItem_Selected()
  elseif arg1 == "GE_SHORTCUT_SELECTED" then
    ShortCutFrame_Selected(ge.body.shortcut.selectgrid)
  elseif arg1 == "GE_SPRAY_PAINT" then
    SprayPaintChange(ge.body.spraypaint.isNext)
  end
end

function PlayShortcut_OnShow()
  updateLetters = MAX_SHORTCUT
  SetGridEffectForNoviceGuide()
  ShortCutFrame_UpdateAllGrids()
  if not IsUGCEditMode() and CurWorld and CurWorld:isGameMakerToolMode() then
    print("PlayShortcut_OnShow:XXX:")
    GetInst("UIManager"):GetCtrl("ToolModeFrame"):Refresh()
  end
  local startIndex = SHORTCUT_START_INDEX
  if ClientBackpack then
    startIndex = ClientBackpack:getShortcutStartIndex()
  end
  for i = 1, MAX_SHORTCUT do
    local ShortcutBtn = getglobal("ToolShortcut" .. i)
    ShortcutBtn:SetClientID(startIndex + i)
  end
end

function HideGridEffectForNoviceGuide()
  for i = 1, 6 do
  end
  for i = 1, BACK_PACK_GRID_MAX do
    if i <= 30 then
    end
  end
end

function SetGridEffectForNoviceGuide()
end

function ToolShortcutPlace(grid_index)
  if getglobal("StorageBoxFrame"):IsShown() then
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      CurMainPlayer:storeItem(grid_index, 1)
    end
  end
end

function SetToolShortcutTexture(btnName)
  HideShortCutAllItemBoxTexture()
  if btnName ~= nil then
    local texture = getglobal(btnName .. "Check")
    texture:Show()
  end
end

function ArchiveGradeBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if not getglobal("ArchiveGradeFrame"):IsShown() then
    getglobal("ArchiveGradeFrame"):Show()
  else
    getglobal("ArchiveGradeFrame"):Hide()
  end
end

function PlayAchievementBtn_OnClick()
  local AchievementFrame = getglobal("AchievementFrame")
  local riddlesUI = GetInst("MiniUIManager"):GetUI("MiniUIRiddlesMain")
  if not AchievementFrame:IsShown() and not riddlesUI then
    AchievementFrameType = 1
    AchievementFrame:Show()
    AchievementFrame:SetPoint("center", "$parent", "center", 0, 0)
  else
    AchievementFrame:Hide()
  end
end

function AccRideCallBtn_OnClick()
  if ClassList.UnitTestManager:GetInst():GetIsTest() then
    ClassList.UnitTestManager:GetInst():Start()
    return
  end
  if not CheckPlayerActionState(ENABLE_CALLRINDER) then
    ShowGameTipsWithoutFilter(GetS(34212), 3)
    return
  end
  local riddlesUI = GetInst("MiniUIManager"):GetUI("MiniUIRiddlesMain")
  if getglobal("AccRideCallFrame"):IsShown() then
    getglobal("AccRideCallFrame"):Hide()
  elseif not riddlesUI then
    getglobal("AccRideCallFrame"):Show()
  end
  if IsMyHomeMap() then
    if CurWorld:isGameMakerMode() then
      standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "Mount", "click")
    elseif CurWorld:isGameMakerRunMode() then
      standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "Mount", "click")
    end
  end
end

local function needShowRideAttackBtn(skinId)
  local filterIds = {
    64,
    75,
    103,
    196,
    197,
    278,
    306,
    307,
    333,
    344
  }
  for _, id in ipairs(filterIds) do
    if id == skinId then
      return false
    end
  end
  local skinDef = RoleSkinCsv:get(skinId)
  if skinDef and skinDef.SkillButton == 1 then
    return false
  end
  return true
end

function SetAccRideChangeBtnVisible(visible)
  if visible then
    getglobal("AccRideChangeBtn"):Show()
  else
    getglobal("AccRideChangeBtn"):Hide()
  end
  if GetInst("MiniUIManager"):GetUI("DeveloperUIRoot") then
    GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("AccRideChangeBtn"), visible)
  end
end

function AccRideChangeBtn_OnClick()
  if DisabledExecute() then
    return
  end
  if CurMainPlayer then
    if CurMainPlayer:isSleeping() or CurMainPlayer:isRestInBed() then
      CurMainPlayer:dismountActor()
      if CurMainPlayer:isShapeShift() then
        getglobal("AccRideAttackBtn"):Hide()
        getglobal("AccRideAttackLeftBtn"):Hide()
      end
    end
    if CurMainPlayer:InTransform() then
      CurMainPlayer:resetActorBody()
      return
    end
    local nowTime = AccountManager:getSvrTime()
    local skinId = GetMyInMapCurSkinId()
    local skinDef = RoleSkinCsv:get(skinId)
    if skinDef and skinDef.ChangeType == 2 then
      local diff = nowTime - lastTimeCombineTransform
      if 30 <= diff then
        if not CurMainPlayer:tryShapeShift(skinId) then
          return
        end
        lastTimeCombineTransform = nowTime
      else
        local rest = 30 - diff
        ShowGameTips(GetS(30356, rest))
      end
      return
    end
    if skinDef and skinDef.ChangeType > 0 then
      local changeRideId = skinDef.ChangeContact and skinDef.ChangeContact[0] or 0
      if CurMainPlayer:isShapeShift() then
        CurMainPlayer:dismountActor()
        getglobal("AccRideAttackBtn"):Hide()
        getglobal("AccRideAttackLeftBtn"):Hide()
        ActorComponentCallModule(CurMainPlayer, "EffectComponent", "playBodyEffectByName", skinDef.Effect)
      else
        local time = CurMainPlayer:getAccountHorseLiveAge(changeRideId) / 20
        if time < 0 then
          time = math.ceil(0 - time)
          ShowGameTips(GetS(100260, time))
          return
        end
        CurMainPlayer:tryShapeShift(skinId)
        if GetClientInfo():isMobile() and needShowRideAttackBtn(skinId) then
          getglobal("AccRideAttackBtn"):Show()
          getglobal("AccRideAttackLeftBtn"):Show()
        end
        if CurMainPlayer.getBody then
          local body = CurMainPlayer:getBody()
          if body and body.setSkinEffect3Playing then
            body:setSkinEffect3Playing(true)
          end
          ActorComponentCallModule(CurMainPlayer, "EffectComponent", "stopBodyEffectForTrigger", skinDef.Effect)
        end
      end
    end
    if getglobal("AccRideChangeBtnEffect"):IsShown() then
      getglobal("AccRideChangeBtnEffect"):Hide()
    end
  end
end

function AccRideAttackBtn_OnClick()
  if DisabledExecute() then
    return
  end
  if CurMainPlayer then
    CurMainPlayer:doSpecialSkill()
  end
end

function AccChangeMagazineCallBtn_OnClick()
  local itemid = CurMainPlayer:getCurToolID()
  if itemid == ITEM_COLORED_GUN or itemid == ITEM_COLORED_EGG or itemid == ITEM_COLORED_EGG_SMALL or IsDyeableBlockLua(itemid) then
    local curOpId = 0
    local val, val2 = 0, 0
    curOpId, val = CurWorld:getRuleOptionID(33, curOpId, val)
    curOpId, val2 = CurWorld:getRuleOptionID(12, curOpId, val2)
    if false == (CurWorld:isGameMakerRunMode() == true and val ~= 0 and val2 ~= 0) then
      SceneEditorUIInterface:OpenUI("PaletteFrameMain", "miniui/miniworld/PaletteFrame", "PaletteFrameAutoGen", {})
    end
  else
    CurMainPlayer:setReloadMagazine()
  end
end

function PaintChangeBtn_OnClick()
  local itemid = CurMainPlayer:getCurToolID()
  if itemid == ITEM_PAINTTANK then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp"
    })
    UIPackage:addPackage("miniui/miniworld/GameSprayPaint")
    GetInst("MiniUIManager"):OpenUI("GameSprayPaint", "miniui/miniworld/gameSprayPaint", "GameSprayPaintAutoGen", {})
  end
  Paint_ReportEvent("MINI_TOOL_BAR", "GraffitiChooseButton", "click")
end

function Compass_OnLoad()
  Compass_AddGameEvent()
end

function Compass_OnShow()
  local getglobal = _G.getglobal
  getglobal("CompassCircle1"):Hide()
  getglobal("CompassCircle2"):Hide()
  getglobal("CompassHintLine"):Hide()
  if CurWorld and CurWorld:getCurMapID() >= 0 and CurWorld:getCurMapID() <= 2 then
    getglobal("CompassBirthplace"):Show()
  else
    getglobal("CompassBirthplace"):Hide()
  end
end

function Compass_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.CompassChange, function(context)
    NewEventBridgeOldEvent(GameEventType.CompassChange, context)
    arg1 = GameEventType.CompassChange
    Compass_OnEvent()
  end)
end

function Compass_OnEvent()
  if arg1 == "GIE_COMPASS_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local compassData = ge.body.compass
    UpdateCompass(compassData)
  end
end

local Player_Max_Num = 40
local compass_update_flag = true

function Manipulate_CompassUpdate(isBool)
  compass_update_flag = isBool
end

local t_MapUITotemCache = {}

function GetMapUITotem(i)
  if not t_MapUITotemCache[i] then
    t_MapUITotemCache[i] = getglobal("CompassTotem" .. i)
  end
  return t_MapUITotemCache[i]
end

local t_MapUITransferCache = {}

function GetMapUITransfer(i)
  if not t_MapUITransferCache[i] then
    t_MapUITransferCache[i] = getglobal("CompassTransfer" .. i)
  end
  return t_MapUITransferCache[i]
end

local t_MapUIOPlayerCache = {}

function GetMapUIPlayer(i)
  if not t_MapUIOPlayerCache[i] then
    t_MapUIOPlayerCache[i] = getglobal("CompassPlayer" .. i)
  end
  return t_MapUIOPlayerCache[i]
end

local t_MapUIStationCache = {}

function GetMapUIStation(i)
  if not t_MapUIStationCache[i] then
    t_MapUIStationCache[i] = getglobal("CompassStarStation" .. i)
  end
  return t_MapUIStationCache[i]
end

local t_ComassUIName = {
  "Compass",
  "CompassBkg",
  "CompassPointer",
  "CompassDeathplace",
  "CompassDay",
  "CompassNight",
  "CompassSpecialNight"
}
local t_CompassUICache = {}

function GetCompassUI(uiName)
  if not t_CompassUICache[uiName] then
    t_CompassUICache[uiName] = getglobal(uiName)
  end
  return t_CompassUICache[uiName]
end

function ClearCompassUICache()
  t_CompassUICache = {}
end

local GetCompassUI = _G.GetCompassUI
local GetMapUITotem = _G.GetMapUITotem
local GetMapUITransfer = _G.GetMapUITransfer
local GetMapUIPlayer = _G.GetMapUIPlayer
local GetMapUIStation = _G.GetMapUIStation
local MAX_TOTEM_NUM = _G.MAX_TOTEM_NUM
local MAX_TRANSFER_NUM = _G.MAX_TRANSFER_NUM
local Player_Max_Num = _G.Player_Max_Num
local MAX_STARTSTATION_MAEKPOINT_NUM = _G.MAX_STARTSTATION_MAEKPOINT_NUM

function UpdateCompass(compassData)
  local ClientCurGame = _G.ClientCurGame
  if ClientCurGame == nil then
    return
  end
  if not GetCompassUI("Compass"):IsShown() then
    return
  end
  local angle = 90 - compassData.angle
  if compassData.rotmode == 0 then
    GetCompassUI("CompassBkg"):SetAngle(angle)
    GetCompassUI("CompassPointer"):SetAngle(0)
  else
    GetCompassUI("CompassPointer"):SetAngle(90 - angle)
    GetCompassUI("CompassBkg"):SetAngle(90)
  end
  local CompassBoss = GetCompassUI("CompassBoss")
  if compassData.guidex == -1000 then
    CompassBoss:Hide()
  else
    CompassBoss:Show()
    CompassBoss:SetPoint("center", "CompassBkg", "center", compassData.guidex, compassData.guidey)
    if compassData.hasboss then
      CompassBoss:SetTexUV("lzy_09")
    else
      CompassBoss:SetTexUV("lzy_altar")
    end
    if CurMainPlayer:getCurWorldMapId() == 0 and compass_update_flag and not GetCompassUI("InstanceTaskFrame"):IsShown() then
      GetCompassUI("InstanceTaskFrame"):Show()
    end
  end
  GetCompassUI("CompassBirthplace"):SetPoint("center", "CompassBkg", "center", compassData.spawnx, compassData.spawny)
  local CompassDeathplace = GetCompassUI("CompassDeathplace")
  if compassData.deadx == -1000 then
    CompassDeathplace:Hide()
  else
    CompassDeathplace:Show()
    CompassDeathplace:SetPoint("center", "CompassBkg", "center", compassData.deadx, compassData.deady)
  end
  local totemnum = WorldMgr and WorldManager.getTotemPointNum and WorldManager:getTotemPointNum() or 0
  for i = 1, MAX_TOTEM_NUM do
    local totem = GetMapUITotem(i)
    local totempos = compassData.totempos[i - 1]
    if totempos.px == -1000 then
      totem:Hide()
    else
      totem:Show()
      totem:SetPoint("center", "CompassBkg", "center", totempos.px, totempos.py)
      local size = 22
      size = size - math.ceil((totemnum - 1) * 1.7)
      if size < 8 then
        size = 8
      end
      totem:SetSize(size, size)
    end
  end
  local transfernum = 0
  for i = 1, MAX_TRANSFER_NUM do
    local transfer = GetMapUITransfer(i)
    local transferpos = compassData.transferpos[i - 1]
    if transferpos.px == -1000 then
      transfer:Hide()
    else
      transfer:Show()
      transfer:SetPoint("center", "CompassBkg", "center", transferpos.px, transferpos.py)
      transfernum = transfernum + 1
    end
  end
  if ClientCurGame:isInGame() then
    local hour = ClientCurGame:getGameTimeHour()
    local surviveDay = CurMainPlayer:getSurviveDay()
    local CompassDay = GetCompassUI("CompassDay")
    local CompassNight = GetCompassUI("CompassNight")
    if surviveDay % 4 == 0 and (18 <= hour or hour < 6) then
      GetCompassUI("CompassSpecialNight"):Show()
      CompassNight:Hide()
      CompassDay:Hide()
    else
      GetCompassUI("CompassSpecialNight"):Hide()
      if 6 <= hour and hour < 20 then
        CompassDay:Show()
        CompassNight:Hide()
      else
        CompassDay:Hide()
        CompassNight:Show()
      end
    end
  end
  if ClientCurGame:isInGame() then
    local playerNum = ClientCurGame:getNumPlayerBriefInfo()
    if type(Player_Max_Num) == "number" then
      for i = 1, Player_Max_Num do
        local player = GetMapUIPlayer(i)
        player:Hide()
        if i <= playerNum then
          local playerInfo = compassData.playerpos[i - 1]
          if playerInfo.px ~= -1000 then
            player:Show()
            player:SetPoint("center", "CompassBkg", "center", playerInfo.px, playerInfo.py)
            local size = 16
            if 5 < playerNum then
              size = size - math.ceil((playerNum - 5) * 0.3)
            end
            player:SetSize(size, size)
          end
        end
      end
    end
  end
  if ClientCurGame:isInGame() and MAX_STARTSTATION_MAEKPOINT_NUM then
    for i = 1, MAX_STARTSTATION_MAEKPOINT_NUM do
      local starStation = GetMapUIStation(i)
      local pos = compassData.starstationpos[i - 1]
      if pos.px == -1000 then
        starStation:Hide()
      else
        starStation:Show()
        starStation:SetPoint("center", "CompassBkg", "center", pos.px, pos.py)
      end
    end
  end
end

function CompassOpenMap_OnClick()
  for i = 1, #t_UIName do
    local frame = getglobal(t_UIName[i])
    if t_UIName[i] == "PlayMainFrame" then
      PlayMainFrameUIHide()
    else
      frame:Hide()
    end
  end
  GetInst("StarStationManager"):closeStarStationView(3)
  HideAllFrame("MapFrame", true)
  getglobal("MItemTipsFrame"):Hide()
  ClientCurGame:enableMinimap(true)
  getglobal("MapFrame"):Show()
  CurMainPlayer:setUIHide(true, true)
  if getglobal("SleepNoticeFrame"):IsShown() then
    setkv("Sleep_Notice_Frame_Show", true)
    getglobal("SleepNoticeFrame"):Hide()
  end
  if getglobal("NewSleepNoticeFrame"):IsShown() then
    setkv("NewSleep_Notice_Frame_Show", true)
    getglobal("NewSleepNoticeFrame"):Hide()
  end
  if getglobal("GunMagazine"):IsShown() then
    setkv("GUN_Magazine_Show", true)
    getglobal("GunMagazine"):Hide()
  end
end

AutoOpenPlayerInfo = true
local ApplyPermitsCD = -1

function InitMultiPlayerInfoFrame()
  ApplyPermitsCD = -1
  RoomInteractiveData.t_KickInfo = {}
end

function PlayerInfoKickPlayerBtn_OnClick()
  local index = this:GetClientUserData(0)
  if IsRoomOwner() and 0 < index then
    local briefInfo = ClientCurGame:getPlayerBriefInfo(index - 1)
    if briefInfo ~= nil then
      MessageBox(5, GetS(446, briefInfo.nickname))
      GetInst("MessageBoxFrameMgr"):SetClientUserData(0, briefInfo.uin)
      GetInst("MessageBoxFrameMgr"):SetClientUserData(1, 1)
      GetInst("MessageBoxFrameMgr"):SetClientString("\230\136\191\233\151\180\232\184\162\228\186\186")
      local extra = {
        cid = tostring(G_GetFromMapid())
      }
      standReportEvent("1003", "KICK_OUT_WARNNING", "-", "view", extra)
      standReportEvent("1003", "KICK_OUT_WARNNING", "ConfirmButton", "view", extra)
      standReportEvent("1003", "KICK_OUT_WARNNING", "CancleButton", "view", extra)
    end
  else
    ShowGameTips(GetS(448), 3)
  end
end

function AddTodayKickPlayerCount()
  local keyC = "KickPlayerCount"
  local keyD = "KickPlayerCountDate"
  local curDate = os.date("%m-%d")
  local saveC = getkv(keyC)
  local saveD = getkv(keyD)
  if saveD == curDate then
    setkv(keyC, (saveC or 0) + 1)
  else
    setkv(keyC, 1)
    setkv(keyD, curDate)
  end
end

function GetTodayKickPlayerCount()
  local keyC = "KickPlayerCount"
  local keyD = "KickPlayerCountDate"
  local curDate = os.date("%m-%d")
  local saveC = getkv(keyC)
  local saveD = getkv(keyD)
  if saveD == curDate then
    return saveC or 0
  else
    return 0
  end
end

function ConfirmKickPlayer(uin, kickertype)
  print("kekeke ConfirmKickPlayer", uin)
  local briefInfo = ClientCurGame:findPlayerInfoByUin(uin)
  if briefInfo then
    if RentPermitCtrl:IsRentRoom() == false then
      AccountManager:sendToClientKickInfo(0, briefInfo.uin)
    end
    kickertype = kickertype == nil and 1 or kickertype
    local kickername = AccountManager:getNickName()
    table.insert(RoomInteractiveData.t_KickInfo, {
      uin = briefInfo.uin,
      name = briefInfo.nickname,
      time = 0.5,
      kickername = kickername,
      kickertype = kickertype
    })
    AddTodayKickPlayerCount()
  end
end

function OnReceiveApplyPermits(uin)
  if PermitsCallModuleScript("getPlayerRoomCommonPermitsType") ~= ROOM_GAME_COMMON_SET_GUEST then
    local briefInfo = ClientCurGame:findPlayerInfoByUin(uin)
    if briefInfo then
      ChatDisplayTime = 10
      local sp = AccountManager:getBlueVipIconStr(briefInfo.uin) .. briefInfo.nickname
      RoomInteractiveData:AddRoomChat({
        type = "permits_msg",
        speaker = sp,
        uin = briefInfo.uin,
        id = RoomInteractiveData.msgId
      })
      RoomInteractiveData:UpdateRoomChat()
    end
  end
end

function MultiPlayerInfoReceiveApplyRefuseBtn_OnClick()
end

function MultiPlayerInfoReceiveApplyAgreeBtn_OnClick()
end

function MultiPlayerInfoApplyPermitsBtn_OnClick()
  if AccountManager:getMultiPlayer() == 2 and ClientCurGame:isInGame() then
    if 0 < ApplyPermitsCD then
      ShowGameTips(GetS(4982), 3)
    else
      ApplyPermitsCD = 10
      local uin = AccountManager:getUin()
      ClientCurGame:applyPermits(uin)
      ShowGameTips(GetS(1187), 3)
      getglobal("RoomUIFrameCenterFuncFrame"):Hide()
    end
  end
end

function OnRespApplyPermits(ret)
  if ret == 0 then
    ShowGameTips(GetS(4984), 3)
  elseif ret == 1 then
    ShowGameTips(GetS(4983), 3)
  end
  ApplyPermitsCD = -1
end

function MultiPlayerInfoInfo_OnShow()
end

function MultiPlayerInfoSwitch_OnClick()
end

function MultiPlayerInfo_OnLoad()
  this:setUpdateTime(0.1)
end

function MultiPlayerInfo_OnEvent()
end

function MultiPlayerInfo_OnUpdate()
  if not ClientCurGame:isInGame() then
    return
  end
  local num = ClientCurGame:getNumPlayerBriefInfo()
  local MultiPlayerInfoInfo = getglobal("MultiPlayerInfoInfo")
  if AutoOpenPlayerInfo and 0 < num then
    AutoOpenPlayerInfo = false
    if not MultiPlayerInfoInfo:IsShown() then
      getglobal("MultiPlayerInfoSwitchOn"):Hide()
      getglobal("MultiPlayerInfoSwitchOff"):Show()
      SetPlayerInfoState()
    end
  end
  if MultiPlayerInfoInfo:IsShown() and ClientCurGame:isInGame() then
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, 40 do
      local player = getglobal("MultiPlayerInfoInfoInfoPlayer" .. i)
      if i <= num then
        player:Show()
        local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
        if briefInfo ~= nil then
          local name = getglobal(player:GetName() .. "PlayerName")
          local hp = getglobal(player:GetName() .. "Hp")
          local hpBkg = getglobal(player:GetName() .. "HpBkg")
          local kick = getglobal(player:GetName() .. "KickPlayerBtn")
          local speakerIcon = getglobal(player:GetName() .. "SpeakerIcon")
          name:SetText(briefInfo.nickname)
          local ratio = briefInfo.hp / MainPlayerAttrib:getMaxHP()
          if 1 < ratio then
            ratio = 1
          end
          if CurWorld:isGodMode() then
            hp:Hide()
            hpBkg:Hide()
          else
            hpBkg:Show()
            hp:SetSize(ratio * 196, 3)
            if briefInfo.hp >= 15 then
              hp:SetColor(0, 255, 0)
            elseif briefInfo.hp >= 8 then
              hp:SetColor(255, 255, 0)
            else
              hp:SetColor(255, 0, 0)
            end
            if 0 >= briefInfo.hp then
              hp:Hide()
            else
              hp:Show()
            end
          end
          if IsRoomOwner() then
            kick:Show()
            kick:SetClientUserData(0, i)
          else
            kick:Hide()
            kick:SetClientUserData(0, 0)
          end
          local uiVipIcon1 = getglobal(player:GetName() .. "VipIcon1")
          local uiVipIcon2 = getglobal(player:GetName() .. "VipIcon2")
          local vipDisp = UpdateVipIcons(briefInfo.vipinfo, uiVipIcon1, uiVipIcon2)
          name:SetPoint("left", player:GetName(), "left", 27 + vipDisp.nextUiOffsetX, 0)
          if briefInfo.YMspeakerswitch == 0 then
            speakerIcon:Hide()
          else
            speakerIcon:Show()
          end
        end
      else
        player:Hide()
      end
    end
  end
  local height = 255
  if 5 < num then
    height = 255 + 51 * (num - 5)
  end
  getglobal("MultiPlayerInfoInfoInfoPlane"):SetSize(198, height)
  local t_RemoveIdx = {}
  for i = #RoomInteractiveData.t_KickInfo, 1, -1 do
    if 0 > RoomInteractiveData.t_KickInfo[i].time then
      if RentPermitCtrl:IsRentRoom() then
        RentPermitCtrl:KickPlayer(RoomInteractiveData.t_KickInfo[i].uin, 1, RoomInteractiveData.t_KickInfo[i].name, RoomInteractiveData.t_KickInfo[i].kickertype)
      else
        AccountManager:requestRoomKickPlayer(RoomInteractiveData.t_KickInfo[i].uin)
        local text = GetS(500, RoomInteractiveData.t_KickInfo[i].name)
        ShowGameTips(text, 3)
        text = GetS(700, RoomInteractiveData.t_KickInfo[i].name)
        ClientCurGame:sendChat(text, 1)
      end
      table.remove(RoomInteractiveData.t_KickInfo, i)
    else
      RoomInteractiveData.t_KickInfo[i].time = RoomInteractiveData.t_KickInfo[i].time - arg1
    end
  end
end

function MultiPlayerInfo_OnShow()
end

function GVoiceGenRoomToken()
  if ClientCurGame then
    local key
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      key = RentPermitCtrl:GetRentRoomID()
    end
    if "string" ~= type(key) or "" == key then
      if ClientCurGame.getHostUin then
        key = tostring(ClientCurGame:getHostUin())
      else
        key = ""
      end
    elseif not string.match(key, "^%d+_%d+$") then
      key = gFunc_getmd5(key)
    end
    return key
  end
  return ""
end

local GVoiceGuideTime = 10

function GVoiceGuide_OnUpdate()
  GVoiceGuideTime = GVoiceGuideTime - arg1
  if GVoiceGuideTime < 0 then
    getglobal("GVoiceGuide"):Hide()
    AccountManager:setNoviceGuideState("gvoiceguide", true)
  end
end

function GVoiceJoinRoomBtn_OnShow()
  if not GetInst("GameVoiceManage") or not GetInst("GameVoiceManage"):CheckAutoOpenVoice() then
    return
  end
  if GYouMeVoiceMgr:isJoinRoom() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) and not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    getglobal("GVoiceJoinRoomBtn"):Hide()
    getglobal("MicSwitchBtn"):Show()
    getglobal("SpeakerSwitchBtn"):Show()
    GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("SpeakerSwitchBtn"), true)
  end
end

function RefreshVoiceRoomBtns()
  if GYouMeVoiceMgr:isJoinRoom() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
    getglobal("GVoiceJoinRoomBtn"):Hide()
    GetInst("TeamVocieManage"):TeamButtonInit()
  end
end

function CancelSoundMute()
  if GetClientInfo():isPC() then
    threadpool:delay(0.01, function()
      GetClientInfo():setPause(false)
    end)
  end
end

function MultiChatBtn_OnClick()
  if isAbroadEvn() then
    AccelKey_Chat()
  else
    GetInst("ChatHelper"):OpenChatView()
    local chatViewCtrl = GetInst("MiniUIManager"):GetCtrl("chat_view")
    if chatViewCtrl then
      chatViewCtrl:SetChatViewType(1)
      if not chatViewCtrl:CheckMobile() then
        chatViewCtrl:UpdateEditBoxStatus(true)
      else
        chatViewCtrl:ResetTween()
        chatViewCtrl:SetViewDelayClose()
      end
    end
  end
  getglobal("ChatViewGuide"):Hide()
  setkv("chatViewGuideStepTwo", 1)
  standReportEvent("1003", "CHAT_NEWS_BOX", "ChatNewsBox", "click")
  CancelSoundMute()
end

function GVoiceJoinRoomBtn_OnClick()
  threadpool:work(function()
    if GetInst("CreditScoreService"):CheckLimitAction(GetInst("CreditScoreService"):GetTypeTbl().voice) then
      return
    end
    if (isAbroadEvn() or GetInst("GameVoiceManage") and GetInst("GameVoiceManage"):CheckAutoOpenVoice()) and CheckVoiceMuteStatus() and (isAbroadEvn() or checkCanOpenMicAndSpeaker()) then
      if GYouMeVoiceMgr and GYouMeVoiceMgr:isInit() then
        GetIWorldConfig():setGameData("speakerswitch", GetInst("TeamVocieManage").define.close)
        GetIWorldConfig():setGameData("micswitch", GetInst("TeamVocieManage").define.close)
        local ret = GYouMeVoiceMgr:joinVoiceRoom()
        if ret == YOUME_SUCCESS or GetClientInfo():isAndroid() and ret == YOUME_ERROR_REC_NO_PERMISSION_EXT then
        else
          ShowGameTips(GetS(3675, ret))
        end
      else
        ShowGameTips(GetS(3675, -1))
      end
    end
    local sid = "1001"
    if IsRoomOwner() then
      sid = "1003"
    end
    standReportEvent(sid, "MINI_VOICE_CHAT", "VoicechatButton", "click")
  end)
end

function MicSwitchBtn_OnHide()
  if not GetInst("GameVoiceManage") or not GetInst("GameVoiceManage"):CheckAutoOpenVoice() then
    return
  end
  if GYouMeVoiceMgr:isJoinRoom() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) and getglobal("PlayShortcut"):IsShown() and not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    getglobal("MicSwitchBtn"):Show()
    getglobal("SpeakerSwitchBtn"):Show()
    GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("SpeakerSwitchBtn"), true)
  end
end

function MicSwitchBtn_OnClick()
  if isAbroadEvn() then
    if IsProtectMode() then
      ShowGameTips(GetS(20211), 3)
      return
    end
    GVoiceMicSwitch()
  end
  if GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):MicSwitchBtn_OnClick()
  end
end

function SpeakerSwitchBtn_OnHide()
  if not GetInst("GameVoiceManage") or not GetInst("GameVoiceManage"):CheckAutoOpenVoice() then
    return
  end
  if GYouMeVoiceMgr:isJoinRoom() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) and getglobal("PlayShortcut"):IsShown() and not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    getglobal("MicSwitchBtn"):Show()
    getglobal("SpeakerSwitchBtn"):Show()
    GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("SpeakerSwitchBtn"), true)
  end
end

function SpeakerSwitchBtn_OnClick()
  if isAbroadEvn() then
    GVoiceSpeakerSwitch()
  elseif GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):SpeakerSwitchBtn_OnClick()
  end
end

function TeamMicSwitchBtn_OnClick()
  if isAbroadEvn() then
    if GetClientInfo():isAndroid() then
      if MINIW__CheckHasPermission and MINIW__CheckHasPermission(DevicePermission_MicroPhone) then
        GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuMicSwitchBtClick(false)
      else
        MessageBox(5, GetS(50125), function(btn)
          if btn == "left" and MINIW__OpenSystemSetting and GetClientInfo():isAndroid() then
            MINIW__OpenSystemSetting()
          end
        end)
        return
      end
    elseif GetClientInfo():isApple() then
      if SdkManager.CheckHasPermission and SdkManager:CheckHasPermission(DevicePermission_MicroPhone) then
        GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuMicSwitchBtClick(false)
      else
        MessageBox(5, GetS(50125), function(btn)
          if btn == "left" and SdkManager.OpenSystemSetting and GetClientInfo():isApple() then
            SdkManager:OpenSystemSetting()
          end
        end)
        return
      end
    else
      GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuMicSwitchBtClick(false)
    end
  else
    GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuMicSwitchBtClick(false)
  end
end

function TeamSpeakerSwitchBtn_OnClick()
  GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuSpeakerSwitchBtn(false)
end

function VoiceTipsFrame_OnLoad()
  this:setUpdateTime(0.05)
end

function VoiceTipsFrame_OnUpdate()
  local alpha = getglobal("VoiceTipsFrameIcon"):GetBlendAlpha() - 0.1
  if alpha < 0 then
    alpha = 0
    getglobal("VoiceTipsFrame"):Hide()
  end
  getglobal("VoiceTipsFrameIcon"):SetBlendAlpha(alpha)
end

function ReceiveVoiceBtn_OnClick()
end

function ReceiveVoiceBtn_OnMouseDown()
  YvMgr:recordStart("", "")
end

function ReceiveVoiceBtn_OnMouseUp()
  YvMgr:stopRecord()
end

TeamSetterCtrl = {
  ColorDefine = {
    {
      r = 255,
      g = 249,
      b = 235
    },
    {
      r = 255,
      g = 87,
      b = 69
    },
    {
      r = 69,
      g = 139,
      b = 225
    },
    {
      r = 37,
      g = 198,
      b = 105
    },
    {
      r = 255,
      g = 210,
      b = 0
    },
    {
      r = 255,
      g = 128,
      b = 64
    },
    {
      r = 163,
      g = 73,
      b = 164
    }
  },
  getBaseSettingMgr = function(self)
    if WorldMgr then
      local BaseSettingMgr = WorldMgr:getBaseSettingManager()
      return BaseSettingMgr
    end
    return nil
  end,
  getTeamsNum = function(self)
    local BaseSettingMgr = self:getBaseSettingMgr()
    local num = 0
    if BaseSettingMgr then
      for i = 1, 6 do
        if BaseSettingMgr:getTeamEnable(i) then
          num = num + 1
        end
      end
    end
    return num
  end,
  getEnabledTeamIdByIndex = function(self, index)
    local BaseSettingMgr = self:getBaseSettingMgr()
    local TeamId = 0
    if BaseSettingMgr then
      TeamId = BaseSettingMgr:getEnabledTeamIdByIndex(index)
    end
    return TeamId
  end,
  getIndexByTeamId = function(self, teamId)
    local BaseSettingMgr = self:getBaseSettingMgr()
    local index = 0
    if BaseSettingMgr then
      index = BaseSettingMgr:getIndexByTeamId(teamId)
    end
    return index
  end,
  getColorCfgByIndex = function(self, index)
    local TeamId = self:getEnabledTeamIdByIndex(index)
    local colorCfg = self.ColorDefine[TeamId + 1]
    return colorCfg
  end
}

function BattleBtn_OnLoad()
  BattleBtn_AddGameEvent()
end

function BattleBtn_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.CustomGameStage, function(context)
    NewEventBridgeOldEvent(GameEventType.CustomGameStage, context)
    arg1 = GameEventType.CustomGameStage
    BattleBtn_OnEvent()
  end)
end

function BattleBtn_OnEvent()
  if arg1 == "GE_CUSTOMGAME_STAGE" and getglobal("BattleBtn"):IsShown() then
    local ge = GameEventQue:getCurEvent()
    local stage = ge.body.cgstage.stage
    local gametime = ge.body.cgstage.gametime
    if stage == 3 or stage == 4 then
      if stage == 4 then
        getglobal("BattleBtnTime"):SetText(GetS(3191))
      end
      local teamNum = TeamSetterCtrl:getTeamsNum()
      if teamNum == 0 or CurMainPlayer:getTeam() == 0 then
        local score = ClientCurGame:getTeamScore(0)
        getglobal("BattleBtnScore1"):SetText(score)
        getglobal("BattleBtnScore1"):SetTextColor(255, 249, 235)
      else
        for i = 1, teamNum do
          local scoreFont = getglobal("BattleBtnScore" .. i)
          local teamId = TeamSetterCtrl:getEnabledTeamIdByIndex(i)
          local score = ClientCurGame:getTeamScore(teamId)
          local colorCfg = TeamSetterCtrl:getColorCfgByIndex(i)
          scoreFont:SetText(score)
          scoreFont:SetTextColor(colorCfg.r, colorCfg.g, colorCfg.b)
        end
      end
      if stage == 4 and gametime ~= 0 then
        return
      end
      if stage ~= 4 then
        local s = CurWorld:getCustonGameTime()
        local timeText = ""
        if s == 0 then
          timeText = GetS(680)
        else
          s = s - math.floor(ge.body.cgstage.gametime / 20)
          local min = math.floor(s / 60)
          s = s - min * 60
          timeText = min .. "m" .. s .. "s"
        end
        getglobal("BattleBtnTime"):SetText(timeText)
      end
    else
      getglobal("BattleBtnTime"):SetText(GetS(741))
      local teamNum = TeamSetterCtrl:getTeamsNum()
      if teamNum == 0 or CurMainPlayer:getTeam() == 0 then
        local score = ClientCurGame:getTeamScore(0)
        getglobal("BattleBtnScore1"):SetText(score)
        getglobal("BattleBtnScore1"):SetTextColor(255, 249, 235)
      else
        for i = 1, teamNum do
          local scoreFont = getglobal("BattleBtnScore" .. i)
          local score = ClientCurGame:getTeamScore(i)
          local colorCfg = TeamSetterCtrl:getColorCfgByIndex(i)
          scoreFont:SetText(score)
          scoreFont:SetTextColor(colorCfg.r, colorCfg.g, colorCfg.b)
        end
      end
    end
    local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
    if myBriefInfo ~= nil and myBriefInfo.teamid ~= 999 then
      local score = myBriefInfo.cgamevar and myBriefInfo.cgamevar[0] or 0
      if GetInst("WeekendCarnivalMgr") then
        GetInst("WeekendCarnivalMgr"):updateTeamScore(score)
      end
    end
  end
end

function BattleBtn_OnShow()
  getglobal("BattleBtn"):SetFrameStrataInt(2)
  getglobal("BattleBtn"):SetFrameLevel(3000)
  getglobal("BattleBtnTime"):Show()
  for i = 1, Team_Max_Num do
    local scoreFont = getglobal("BattleBtnScore" .. i)
    scoreFont:SetText("0")
  end
  local type = ClientCurGame and ClientCurGame.getRuleOptionVal and ClientCurGame:getRuleOptionVal(22)
  if type == 0 then
    getglobal("BattleBtnTime"):SetTextColor(255, 255, 255)
  elseif type == 1 then
    getglobal("BattleBtnTime"):SetTextColor(0, 255, 0)
  elseif type == 2 then
    getglobal("BattleBtnTime"):SetTextColor(255, 0, 0)
  end
  getglobal("BattleBtnTime"):SetText("0")
end

function BattleBtn_OnClick()
  if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_battleFrame"
    })
    GetInst("MiniUIManager"):OpenUI("BattleFrame", "miniui/miniworld/ugc_battleFrame", "BattleFrameAutoGen", {})
    standReportEvent("1003", "SCORE_BOARD", "-", "view")
  end
  if getglobal("BattleEndFrameScoreboardBtnUvA"):IsShown() then
    getglobal("BattleEndFrameScoreboardBtnUvA"):Hide()
  end
end

function BattlePrepareFrameStartGame_OnClick()
  ClientCurGame:hostStartGame()
end

function BattlePrepareFrame_OnLoad()
  this:setUpdateTime(0.1)
end

function BattlePrepareFrame_OnUpdate()
  if 0 < BattleCoundBlinkingTime then
    if getglobal("BattlePrepareFrameTips"):IsShown() then
      getglobal("BattlePrepareFrameTips"):Hide()
    else
      getglobal("BattlePrepareFrameTips"):Show()
    end
    BattleCoundBlinkingTime = BattleCoundBlinkingTime - 1
  end
end

function BattlePrepareFrame_OnShow()
  InitBattlePrepareFrame()
end

function InitBattlePrepareFrame()
  local num = ClientCurGame:getRuleOptionVal(11)
  getglobal("BattlePrepareFrameStartMinimum"):SetText(GetS(1339, num))
  getglobal("BattlePrepareFrameTips"):SetText(GetS(1343))
  getglobal("BattlePrepareFrameStartGame"):Hide()
  OnChangeNumOfPlayers()
end

function GetCurRoomPlayerNum()
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  local num = myBriefInfo.teamid == 999 and 0 or 1
  local playernum = ClientCurGame:getNumPlayerBriefInfo()
  for i = 1, playernum do
    local BriefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if BriefInfo ~= nil and BriefInfo.teamid ~= 999 then
      num = num + 1
    end
  end
  return num
end

function OnChangeNumOfPlayers(playerNum)
  if CurWorld and CurWorld:isGameMakerRunMode() and getglobal("BattlePrepareFrame"):IsShown() then
    local num = GetCurRoomPlayerNum()
    num = playerNum or num
    getglobal("BattlePrepareFramePlayersNum"):SetText(GetS(1340, num, ClientCurGame:getMaxPlayerNum()))
    if ClientCurGame:getGameStage() > 1 or ClientCurGame:getRuleOptionVal(10) ~= 0 then
      return
    end
    if num >= ClientCurGame:getRuleOptionVal(11) then
      if IsRoomOwner() or IsCloudServerRoomOwner() then
        if not getglobal("BattlePrepareFrameStartGame"):IsShown() then
          getglobal("BattlePrepareFrameTips"):SetText("")
          getglobal("BattlePrepareFrameStartGame"):Show()
          NeedOpenMakerRunGame = true
          getglobal("OpenGame"):Show()
          if GetInst("MiniUIManager") then
            GetInst("MiniUIManager"):PushUIViewToHistory("OpenGame", {enableEscapeClose = true, onAccelKey_Escape = OpenGameCloseBtn_OnClick}, true, true)
          end
        end
      else
        getglobal("BattlePrepareFrameTips"):SetText(GetS(1341))
      end
    elseif num < ClientCurGame:getRuleOptionVal(11) then
      if IsRoomOwner() or IsCloudServerRoomOwner() then
        if getglobal("BattlePrepareFrameStartGame"):IsShown() then
          getglobal("BattlePrepareFrameTips"):SetText(GetS(1343))
          getglobal("BattlePrepareFrameStartGame"):Hide()
          NeedOpenMakerRunGame = false
          getglobal("OpenGame"):Hide()
        end
      else
        getglobal("BattlePrepareFrameTips"):SetText(GetS(1343))
      end
    end
  end
  if getglobal("RoomUIFrame") and getglobal("RoomUIFrame"):IsShown() then
    RoomUIFramePlayerInfo_OnUpdate()
  end
end

function OnUpdateNumOfPlayers(num)
end

function OnChangeGameStage(stage)
  print("kekeke OnChangeGameStage", stage)
  if stage == 3 then
    getglobal("BattlePrepareFrame"):Hide()
    threadpool:work(function()
      local tryTime = 10
      while not ClientCurGame.getRuleOptionVal and 0 < tryTime do
        threadpool:wait(1)
        tryTime = tryTime - 1
      end
      if IsShowBattleBtn() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.SCORE) then
        getglobal("BattleBtn"):Show()
        SetBattleBtn()
      end
    end)
  end
  if 1 < stage and NeedOpenMakerRunGame and getglobal("OpenGame"):IsShown() then
    NeedOpenMakerRunGame = false
    getglobal("OpenGame"):Hide()
  end
end

function PlayerBuff_OnLoad()
  this:setUpdateTime(0.05)
  for i = 1, 5 do
    local buffBtn = getglobal("PlayerBuff" .. i)
    buffBtn:SetPoint("topleft", "PlayerBuff", "PlayerBuff", (i - 1) * 50, 0)
  end
end

function PlayerBuff_OnUpdate()
  ride = CurMainPlayer and CurMainPlayer:getRidingHorse()
  local buffnum = 0
  local attrib
  if MainPlayerAttrib and 0 < MainPlayerAttrib:getBuffNum() then
    buffnum = MainPlayerAttrib:getBuffNum()
    attrib = MainPlayerAttrib
  end
  if ride and ride:getLivingAttrib() then
    buffnum = ride:getLivingAttrib():getBuffNum()
    attrib = ride:getLivingAttrib()
  end
  if buffnum < 1 then
    for i = 1, 5 do
      local buffBtn = getglobal("PlayerBuff" .. i)
      if buffBtn:IsShown() then
        buffBtn:Hide()
      end
    end
    if getglobal("PlayerBuffMore"):IsShown() then
      getglobal("PlayerBuffMore"):Hide()
    end
    if getglobal("BuffFrame"):IsShown() then
      getglobal("BuffFrame"):Hide()
    end
    StarveBuffChange(false)
    return
  end
  local t_buff = {}
  local t_buffScript = {}
  for i = 1, buffnum do
    if attrib then
      local info = attrib:getBuffInfo(i - 1)
      if info and info.def and info.def.BuffType == 1 then
        local time = math.ceil(info.ticks * 0.05)
        table.insert(t_buff, {
          iconName = info.def.IconName,
          remaintime = time,
          buffid = info.def.ID
        })
        if info.def.ScriptName ~= nil and info.def.ScriptName ~= "" then
          table.insert(t_buffScript, info.def.ScriptName)
        end
      end
    end
  end
  for i = 1, 5 do
    local buffBtn = getglobal("PlayerBuff" .. i)
    if i <= #t_buff then
      if t_buff[i].iconName ~= "" or SingleEditorFrame_Switch_New then
        if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.BUFF) then
          buffBtn:Show()
        end
        local icon = getglobal("PlayerBuff" .. i .. "Icon")
        local time = getglobal("PlayerBuff" .. i .. "RemainTime")
        local timetext = t_buff[i].remaintime .. "s"
        if t_buff[i].remaintime > 60 then
          if t_buff[i].remaintime >= 9999 then
            timetext = GetS(1350)
          else
            timetext = math.floor(t_buff[i].remaintime / 60) .. "m"
          end
        end
        time:SetText(timetext)
        if SingleEditorFrame_Switch_New then
          local path = GetInst("ModsLibDataManager"):GetStatusIconPath(t_buff[i].buffid)
          icon:SetTexture(path, true)
        else
          icon:SetTexture("ui/bufficons/" .. t_buff[i].iconName .. ".png")
        end
      else
        buffBtn:Hide()
      end
    else
      buffBtn:Hide()
    end
  end
  if CurWorld:isCreativeMode() then
    for i = 1, 5 do
      local buffBtn = getglobal("PlayerBuff" .. i)
      buffBtn:Hide()
    end
  end
  if 5 < #t_buff and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.BUFF) then
    getglobal("PlayerBuffMore"):Show()
  else
    getglobal("PlayerBuffMore"):Hide()
  end
  local hasStarveBuff = false
  for i = 1, #t_buffScript do
    if string.find(t_buffScript[i], "StarveBuff") then
      hasStarveBuff = true
    end
  end
end

function StarveBuffChange(hasStarveBuff)
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    return
  end
  local hpWidth = getglobal("PlayerHPBarCur"):GetWidth()
  local foodWidth = getglobal("PlayerHungerBarCur"):GetWidth()
  if hasStarveBuff then
    getglobal("PlayerHPBarIcon"):SetTexUV("icon_heart")
    getglobal("PlayerHPBarCur"):SetTexUV("img_blood_strip_red")
    getglobal("PlayerHungerBarIcon"):SetTexUV("icon_chicken_leg")
    getglobal("PlayerHungerBarCur"):SetTexUV("img_blood_strip_yellow")
  else
    getglobal("PlayerHPBarIcon"):SetTexUV("icon_heart")
    getglobal("PlayerHPBarCur"):SetTexUV("img_blood_strip_red")
    getglobal("PlayerHungerBarIcon"):SetTexUV("icon_chicken_leg")
    getglobal("PlayerHungerBarCur"):SetTexUV("img_blood_strip_yellow")
  end
  getglobal("PlayerHPBarCur"):ChangeTexUVWidth(hpWidth)
  getglobal("PlayerHungerBarCur"):ChangeTexUVWidth(foodWidth)
end

function PlayerBuff_OnClick()
  if not GetInst("MiniUIManager"):IsShown("BuffFramePageAutoGen") then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("BuffFramePage", "miniui/miniworld/adventure/", "BuffFramePageAutoGen")
  else
    GetInst("MiniUIManager"):CloseUI("BuffFramePageAutoGen", true)
  end
end

local HP = ComplexAnimatorFactory:newOverflowBarAnimator()
PlayMain.HP = HP

function HP:onLoad()
  self:AddGameEvent()
  this:setUpdateTime(0.05)
  self:setBarUI("PlayerHPBarBkg")
  self:setCurValueUI("PlayerHPBarCur")
  self:setLossValueUI("PlayerHPBarLoss")
  self:setOverflowValueUI("PlayerHPBarOverflow")
  self:setCurOverflowValueUI("PlayerHPBarCurOverflow")
  self:setCursorUI("PlayerHPBarCursor")
  self:setMin(0)
  self:setValueChangeCount(10)
  self.ui = getglobal("PlayerHPBar")
  self.fsLifeNum = getglobal("PlayerHPBarLifeNum")
  self.fsRatio = getglobal("PlayerHPBarRatio")
end

function HP:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    self:onEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayerAttrReset, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrReset, context)
    arg1 = GameEventType.PlayerAttrReset
    self:onEvent()
  end)
end

function HP:onEvent()
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    self:change()
  elseif arg1 == "GE_PLAYERATTR_RESET" then
    self:reset()
  end
end

function HP:change()
  if not MainPlayerAttrib then
    return
  end
  local ceil = math.ceil
  local floor = math.floor
  local cur = MainPlayerAttrib:getHP()
  local max = MainPlayerAttrib:getMaxHP()
  local overflow = MainPlayerAttrib:getOverflowHP()
  self:set(floor(cur))
  self:setMax(ceil(max))
  self:setOverflow(ceil(overflow))
  local szFormat = "%d/%d"
  local szRatio
  if cur <= 0.001 then
    cur = 0
  end
  if cur < 1 then
    cur = ceil(cur)
  else
    cur = floor(cur)
  end
  if LuaInterface and LuaInterface:shouldUseNewHpRule() then
    local curArmor = CurMainPlayer:getArmor()
    local armor = 0
    local armorUi = getglobal("PlayerArmorBarRatio")
    if curArmor < 1 then
      armor = ceil(curArmor)
    else
      armor = floor(curArmor)
    end
    armorUi:Hide()
    if 0 < armor then
      self.fsRatio:SetText(string.format("%d(+%d)", cur, armor))
    else
      self.fsRatio:SetText(floor(cur))
    end
  else
    szRatio = szFormat:format(cur, ceil(max))
    self.fsRatio:SetText(szRatio)
  end
  local lifeNum = CurMainPlayer:getLeftLifeNum()
  if 0 <= lifeNum then
    self.fsLifeNum:SetText(CurMainPlayer:getLeftLifeNum())
  else
    self.fsLifeNum:SetText("")
  end
  self:notifyChange()
end

local Strength = ComplexAnimatorFactory:newOverflowBarAnimator()
PlayMain.Strength = Strength

function Strength:onLoad()
  self:AddGameEvent()
  this:setUpdateTime(0.05)
  self:setBarUI("PlayerStrengthBarBkg")
  self:setCurValueUI("PlayerStrengthBarCur")
  self:setLossValueUI("PlayerStrengthBarLoss")
  self:setOverflowValueUI("PlayerStrengthBarOverflow")
  self:setCurOverflowValueUI("PlayerStrengthBarCurOverflow")
  self:setCursorUI("PlayerStrengthBarCursor")
  self:setMin(0)
  self:setValueChangeCount(10)
  self.fsRatio = getglobal("PlayerStrengthBarRatio")
  self.texExhaustionWarning = getglobal("PlayerStrengthBarExhaustionWarning")
  self.texCur = getglobal("PlayerStrengthBarCur")
  self.CurColorAnimator = AnimatorFactory:newColorAnimator(self):setRepeatCount(99999):setReverseMode(true):setDuration(1):setOldRGB(255, 255, 255):setNewRGB(255, 100, 100):setUI(self.texCur)
  self.ExhaustionWarningAnimator = AnimatorFactory:newAlphaAnimator(self):setRepeatCount(4):setReverseMode(true):setDuration(0.5):setAlphaFrom(0):setAlphaTo(1):setUI(self.texExhaustionWarning)
end

function Strength:onUpdate()
  self.super.onTick(self)
  self.CurColorAnimator:onUpdate(arg1)
  self.ExhaustionWarningAnimator:onUpdate(arg1)
end

function Strength:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    self:onEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayerAttrReset, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrReset, context)
    arg1 = GameEventType.PlayerAttrReset
    self:onEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.FlashExhaustionWarning, function(context)
    NewEventBridgeOldEvent(GameEventType.FlashExhaustionWarning, context)
    arg1 = GameEventType.FlashExhaustionWarning
    self:onEvent()
  end)
end

function Strength:onEvent()
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    self:change()
  elseif arg1 == "GE_PLAYERATTR_RESET" then
    self:reset()
  elseif arg1 == "GE_FLASH_EXHAUSTION_WARNING" then
    self:flashExhaustionWarning()
  end
end

function Strength:onAnimationEnd(Animator)
  if Animator == self.ExhaustionWarningAnimator then
    self.texExhaustionWarning:Hide()
  end
end

function Strength:onAnimationCancel(Animator)
  if Animator == self.CurColorAnimator then
    self.texCur:SetColor(255, 255, 255)
  end
end

function Strength:change()
  if not MainPlayerAttrib then
    return
  end
  local ceil = math.ceil
  local floor = math.floor
  local cur = MainPlayerAttrib:getStrength()
  local max = MainPlayerAttrib:getMaxStrength()
  local overflow = MainPlayerAttrib:getOverflowStrength()
  self:set(floor(cur))
  self:setMax(ceil(max))
  self:setOverflow(ceil(overflow))
  local szRatio
  if cur <= 0.001 then
    cur = 0
  end
  if LuaInterface and LuaInterface:shouldUseNewHpRule() then
    local curPerseverance = CurMainPlayer:getPerseverance()
    local Perseverance = 0
    local PerseveranceUi = getglobal("PlayerPerseveranceBarRatio")
    if curPerseverance < 1 then
      Perseverance = ceil(curPerseverance)
    else
      Perseverance = floor(curPerseverance)
    end
    PerseveranceUi:Hide()
    if 0 < Perseverance then
      self.fsRatio:SetText(string.format("%d(+%d)", floor(cur), Perseverance))
    else
      self.fsRatio:SetText(floor(cur))
    end
  else
    szRatio = string.format("%d/%d", floor(cur), ceil(max + overflow))
    self.fsRatio:SetText(szRatio)
  end
  if MainPlayerAttrib:isExhausted() then
    self.texCur:SetTexUV("img_blood_strip_yellow_h.png")
    if not self.CurColorAnimator:isAnimating() then
      self.CurColorAnimator:start()
    end
  else
    self.texCur:SetTexUV("img_blood_strip_yellow.png")
    self.CurColorAnimator:cancel()
  end
  self:notifyChange()
end

function Strength:flashExhaustionWarning()
  if not MainPlayerAttrib:isExhausted() then
    self.texExhaustionWarning:Hide()
    if self.ExhaustionWarningAnimator:isAnimating() then
      self.ExhaustionWarningAnimator:cancel()
    end
    return
  end
  if self.ExhaustionWarningAnimator:isAnimating() then
    return
  end
  self.texExhaustionWarning:Show()
  self.ExhaustionWarningAnimator:start()
end

local ArmorAnim = ComplexAnimatorFactory:newOverflowBarAnimator()
PlayMain.ArmorAnim = ArmorAnim

function ArmorAnim:onLoad()
  self:AddGameEvent()
  this:setUpdateTime(0.05)
  self:setBarUI("PlayerArmorBarBkg")
  self:setCurValueUI("PlayerArmorBarCur")
  self:setLossValueUI("PlayerArmorBarLoss")
  self:setOverflowValueUI("PlayerArmorBarOverflow")
  self:setCurOverflowValueUI("PlayerArmorBarCurOverflow")
  self:setCursorUI("PlayerArmorBarCursor")
  self:setMin(0)
  self:setValueChangeCount(10)
  self.ui = getglobal("PlayerArmorBar")
  self.fsRatio = getglobal("PlayerArmorBarRatio")
  getglobal("PlayerArmorBarBkg"):Hide()
  getglobal("PlayerArmorBarIcon"):Hide()
  getglobal("PlayerArmorBarRatio"):Hide()
end

function ArmorAnim:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    self:onEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayerAttrReset, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrReset, context)
    arg1 = GameEventType.PlayerAttrReset
    self:onEvent()
  end)
end

function ArmorAnim:onEvent()
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    self:change()
  elseif arg1 == "GE_PLAYERATTR_RESET" then
    self:reset()
  end
end

function ArmorAnim:change()
  if not CurMainPlayer then
    return
  end
  local ceil = math.ceil
  local floor = math.floor
  local cur = CurMainPlayer:getArmor()
  local max = 100
  local overflow = 0
  self:set(floor(cur))
  self:setMax(ceil(max))
  self:setOverflow(ceil(overflow))
  local szFormat = "%d/%d"
  local szRatio
  if cur <= 0.001 then
    cur = 0
  end
  self:notifyChange()
end

local PerseveranceAnim = ComplexAnimatorFactory:newOverflowBarAnimator()
PlayMain.PerseveranceAnim = PerseveranceAnim

function PerseveranceAnim:onLoad()
  self:AddGameEvent()
  this:setUpdateTime(0.05)
  self:setBarUI("PlayerPerseveranceBarBkg")
  self:setCurValueUI("PlayerPerseveranceBarCur")
  self:setLossValueUI("PlayerPerseveranceBarLoss")
  self:setOverflowValueUI("PlayerPerseveranceBarOverflow")
  self:setCurOverflowValueUI("PlayerPerseveranceBarCurOverflow")
  self:setCursorUI("PlayerPerseveranceBarCursor")
  self:setMin(0)
  self:setValueChangeCount(10)
  self.ui = getglobal("PlayerPerseveranceBar")
  self.fsRatio = getglobal("PlayerPerseveranceBarRatio")
  getglobal("PlayerPerseveranceBarBkg"):Hide()
  getglobal("PlayerPerseveranceBarIcon"):Hide()
  getglobal("PlayerPerseveranceBarRatio"):Hide()
end

function PerseveranceAnim:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    self:onEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayerAttrReset, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrReset, context)
    arg1 = GameEventType.PlayerAttrReset
    self:onEvent()
  end)
end

function PerseveranceAnim:onEvent()
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    self:change()
  elseif arg1 == "GE_PLAYERATTR_RESET" then
    self:reset()
  end
end

function PerseveranceAnim:change()
  if not CurMainPlayer then
    return
  end
  local ceil = math.ceil
  local floor = math.floor
  local cur = CurMainPlayer:getPerseverance()
  local max = 100
  local overflow = 0
  self:set(floor(cur))
  self:setMax(ceil(max))
  self:setOverflow(ceil(overflow))
  local szFormat = "%d/%d"
  local szRatio
  if cur <= 0.001 then
    cur = 0
  end
  self:notifyChange()
end

local RideHP = ComplexAnimatorFactory:newOverflowBarAnimator()
PlayMain.RideHP = RideHP

function RideHP:onLoad()
  self:AddGameEvent()
  this:setUpdateTime(0.05)
  self:setBarUI("RideHPBarBkg")
  self:setCurValueUI("RideHPBarCur")
  self:setLossValueUI("RideHPBarLoss")
  self:setOverflowValueUI("RideHPBarOverflow")
  self:setCurOverflowValueUI("RideHPBarCurOverflow")
  self:setCursorUI("RideHPBarCursor")
  self:setMin(0)
  self:setValueChangeCount(10)
  self:debug(true)
  self.ui = getglobal("RideHPBar")
  self.fsRatio = getglobal("RideHPBarRatio")
end

function RideHP:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    self:onEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayerAttrReset, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrReset, context)
    arg1 = GameEventType.PlayerAttrReset
    self:onEvent()
  end)
end

function RideHP:onEvent()
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    self:change()
  elseif arg1 == "GE_PLAYERATTR_RESET" then
    self:reset()
  end
end

function RideHP:change()
  if not CurMainPlayer then
    return
  end
  local ride = CurMainPlayer:getRidingHorse()
  if ride == nil then
    return
  end
  local ceil = math.ceil
  local floor = math.floor
  local cur = ride:getMobAttrib():getHP()
  local max = ride:getMobAttrib():getMaxHP()
  local overflow = 0
  self:set(floor(cur))
  self:setMax(ceil(max))
  self:setOverflow(ceil(overflow))
  local szFormat = "%d/%d"
  local szRatio
  if cur <= 0.001 then
    cur = 0
  end
  if cur < 1 then
    szRatio = szFormat:format(ceil(cur), ceil(max))
  else
    szRatio = szFormat:format(floor(cur), ceil(max))
  end
  self.fsRatio:SetText(szRatio)
  self:notifyChange()
end

local RideVacantBar = ComplexAnimatorFactory:newOverflowBarAnimator()
PlayMain.RideVacantBar = RideVacantBar

function RideVacantBar:onLoad()
  self:AddGameEvent()
  this:setUpdateTime(0.05)
  self:setBarUI("RideVacantBarBkg")
  self:setCurValueUI("RideVacantBarCur")
  self:setLossValueUI("RideVacantBarLoss")
  self:setOverflowValueUI("RideVacantBarOverflow")
  self:setCurOverflowValueUI("RideVacantBarCurOverflow")
  self:setCursorUI("RideVacantBarCursor")
  self:setMin(0)
  self:setValueChangeCount(10)
  self.fsRatio = getglobal("RideVacantBarRatio")
end

function RideVacantBar:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    self:onEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayerAttrReset, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrReset, context)
    arg1 = GameEventType.PlayerAttrReset
    self:onEvent()
  end)
end

function RideVacantBar:onEvent()
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    self:change()
  elseif arg1 == "GE_PLAYERATTR_RESET" then
    self:reset()
  end
end

function RideVacantBar:change()
  if not CurMainPlayer then
    return
  end
  local ride = CurMainPlayer:getRidingHorse()
  if ride == nil then
    return
  end
  local ceil = math.ceil
  local floor = math.floor
  local cur = ActorComponentCallModule(ride, "VacantComponent", "getCurVacantEnergy") or 0
  local max = ActorComponentCallModule(ride, "VacantComponent", "getMaxVacantEnergy") or 0
  local overflow = 0
  self:set(floor(cur))
  self:setMax(ceil(max))
  self:setOverflow(ceil(overflow))
  local szFormat = "%d/%d"
  local szRatio
  if cur <= 0.001 then
    cur = 0
  end
  if cur < 1 then
    szRatio = szFormat:format(ceil(cur), ceil(max))
  else
    szRatio = szFormat:format(floor(cur), ceil(max))
  end
  self.fsRatio:SetText(szRatio)
  self:notifyChange()
end

function RideChargeFrame_OnLoad()
  RideChargeFrame_AddGameEvent()
  for i = 1, 5 do
    local line = getglobal("RideChargeFrameLine" .. i)
    if GetClientInfo():isPC() then
      line:SetSize(4, 14)
      line:SetPoint("lefe", "RideChargeFrameBkg", "left", 37 + (i - 1) * 27, -9)
    else
      line:SetSize(4, 19)
      line:SetPoint("lefe", "RideChargeFrameBkg", "left", 48 + (i - 1) * 43, -10)
    end
    local line = getglobal("BallChargeFrameLine" .. i)
    if GetClientInfo():isPC() then
      line:SetSize(4, 14)
      line:SetPoint("lefe", "BallChargeFrameBkg", "left", 37 + (i - 1) * 27, -8)
    else
      line:SetSize(4, 19)
      line:SetPoint("lefe", "BallChargeFrameBkg", "left", 48 + (i - 1) * 43, -10)
    end
  end
end

function RideChargeFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    RideChargeFrame_OnEvent()
  end)
end

local function RideChargeFrame_ResetCommonChargeUI(chargeUI, chargeUIIcon)
  if chargeUI then
    chargeUI:SetTextureHuiresXml("ui/mobile/texture2/old_operateframe.xml")
    chargeUI:SetTexUV("04.png")
  end
  if chargeUIIcon then
    chargeUIIcon:SetTextureHuiresXml("ui/mobile/texture2/outgame2/uitex3.xml")
    chargeUIIcon:SetTexUV("sdjm_icon_shuxing02.png")
    chargeUIIcon:SetSize(40, 40)
  end
end

function RideChargeFrame_OnEvent()
  if not CurMainPlayer then
    return
  end
  local width = 163
  local height = 14
  if GetClientInfo():isMobile() then
    width = 257
    height = 17
  end
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    local ride = CurMainPlayer:getRidingHorse()
    if ride ~= nil then
      local curCharge = ride:getCurCharge()
      local maxCharge = ride:getMaxCharge()
      local ratio = curCharge / maxCharge
      if 0 < curCharge and not getglobal("CharacterActionFrame"):IsShown() then
        getglobal("RideChargeFrame"):Show()
      else
        getglobal("RideChargeFrame"):Hide()
      end
      local chargeUI = getglobal("RideChargeFrameCharge")
      local chargeUIBkg = getglobal("RideChargeFrameBkg")
      local chargeUIIcon = getglobal("RideChargeFrameChargeIcon")
      local isShowLine = true
      local bambo = false
      if ride:getHorseDef().ID == 4509 or ride:getHorseDef().ID == 4510 then
        if ride:getBamboDragonFlyState() == 1 or ratio == 1 then
          bambo = true
        end
        if ride:getBamboDragonFlyState() == 0 and ratio == 1 then
          getglobal("RideChargeFrame"):Hide()
        elseif not getglobal("CharacterActionFrame"):IsShown() then
          getglobal("RideChargeFrame"):Show()
        end
      end
      local pVacantComponent = ride:GetComponentByName("VacantComponent")
      if ride:isTriggerSkillCharge() or bambo then
        chargeUI:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
        chargeUI:SetTexUV("sjb_jindu.png")
        isShowLine = bambo
      elseif pVacantComponent and ActorComponentCallModule(ride, "VacantComponent", "IsVacantType") then
        chargeUI:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
        chargeUI:SetTexUV("img_energy01.png")
        if ride:getHorseDef().ID == 3245 then
          chargeUIIcon:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
          chargeUIIcon:SetTexUV("icon_xk_tuanzi.png")
          chargeUIIcon:SetSize(38, 41)
        elseif ride:getHorseDef().ID == 3262 then
          chargeUIIcon:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
          chargeUIIcon:SetTexUV("icon_xk_wowoshou.png")
          chargeUIIcon:SetSize(62, 37)
        else
          RideChargeFrame_ResetCommonChargeUI(chargeUI, chargeUIIcon)
        end
      else
        RideChargeFrame_ResetCommonChargeUI(chargeUI, chargeUIIcon)
      end
      for i = 1, 5 do
        local line = getglobal("RideChargeFrameLine" .. i)
        if isShowLine then
          line:Show()
        else
          line:Hide()
        end
      end
      getglobal("RideChargeFrameCharge"):ChangeTexUVWidth(ratio * 257)
      getglobal("RideChargeFrameCharge"):SetSize(ratio * width, height)
      getglobal("RideChargeFrameChargeShield"):ChangeTexUVWidth(ratio * 257)
      if 0 >= ride:getShieldCoolingTicks() then
        local shieldSize = 60 < ratio * width and 60 or ratio * width
        getglobal("RideChargeFrameChargeShield"):SetSize(shieldSize, height)
      else
        getglobal("RideChargeFrameChargeShield"):SetSize(0, height)
      end
    elseif getglobal("RideChargeFrame"):IsShown() then
      getglobal("RideChargeFrame"):Hide()
    end
  end
end

function OnBallChargeChange(charge)
  local width = 168
  local height = 14
  if GetClientInfo():isMobile() then
    width = 257
    height = 17
  end
  local ratio = charge / 100
  charge = charge == 0 and 1 or charge
  if 0 < charge and not getglobal("CharacterActionFrame"):IsShown() then
    getglobal("BallChargeFrame"):Show()
    getglobal("BallChargeFrameAimRegion"):Hide()
    getglobal("BallChargeFrameAimRegionBg"):Hide()
    getglobal("BallChargeFrameCharge"):ChangeTexUVWidth(ratio * 257)
    getglobal("BallChargeFrameCharge"):SetSize(ratio * width, height)
  else
    getglobal("BallChargeFrame"):Hide()
  end
end

function IsInsideStarDuqi()
  if MainPlayerAttrib == nil then
    return
  end
  local bRet = true
  local num = MainPlayerAttrib:getBuffNum()
  Log("IsInsideStarDuqi, num = " .. num)
  for i = 1, num do
    local info = MainPlayerAttrib:getBuffInfo(i - 1)
    Log("IsInsideStarDuqi, id = " .. info.buffid)
    if info and info.buffid and (info.buffid == 65 or info.buffid == 66) then
      Log("IsInsideStarDuqi: 1111")
      bRet = false
      break
    end
  end
  if true == bRet then
    if CurMainPlayer:isInsideNoOxygenBlock() then
      Log("IsInsideStarDuqi: 2222")
      bRet = true
    else
      bRet = false
    end
  end
  return bRet
end

function PlayerOxygenPackage_OnLoad()
  local Anim = getglobal("PlayerOxygenPackageBarAnim")
  local AnimRed = getglobal("PlayerOxygenPackageBarAnimRed")
  AnimRed:SetUVAnimation(33, true)
  Anim:SetUVAnimation(83, true)
end

local function isShowOxygenPackage()
  return MainPlayerAttrib:isEquipOxygenpack()
end

local function UpdateOxygenPackageValue()
  if not isShowOxygenPackage() then
    return false
  end
  local PlayerOxygenPackageBar = getglobal("PlayerOxygenPackageBar")
  local redProcess = getglobal("PlayerOxygenPackageBarRed")
  local blueProcess = getglobal("PlayerOxygenPackageBarBlue")
  local ratio = getglobal("PlayerOxygenPackageBarRatio")
  local AnimRed = getglobal("PlayerOxygenPackageBarAnimRed")
  local curvalue = MainPlayerAttrib:getEquipItemDuration(EQUIP_SLOT_TYPE.EQUIP_PIFENG)
  local maxValue = MainPlayerAttrib:getEquipItemMaxDuration(EQUIP_SLOT_TYPE.EQUIP_PIFENG)
  local percent = curvalue / maxValue
  local value = math.floor(percent * 100)
  if value <= 30 then
    redProcess:Show()
    AnimRed:Show()
    blueProcess:Hide()
  else
    AnimRed:Hide()
    blueProcess:Show()
    redProcess:Hide()
  end
  local width = 268
  local height = 16
  blueProcess:SetSize(width * percent, height)
  redProcess:SetSize(width * percent, height)
  ratio:SetText(string.format("%d/%d", value, 100))
  return true
end

function PlayOxygenBar_OnLoad()
  PlayOxygenBar_AddGameEvent()
end

local isShowOxygen = false
local forceInWater = false
local showDuqiIcon = false

local function updateOxygenValue()
  if not isShowOxygen then
    return
  end
  local PlayerOxygenBar = getglobal("PlayerOxygenBar")
  local PlayerDuqiBar = getglobal("PlayerDuqiBar")
  local PlayerOxygenPackageBar = getglobal("PlayerOxygenPackageBar")
  PlayerOxygenBar:SetCurValue(MainPlayerAttrib:getOxygen() / 10, false)
  local value = 10 - MainPlayerAttrib:getOxygen()
  if showDuqiIcon then
    showDuqiIcon = false
    value = 0
  end
  PlayerDuqiBar:SetCurValue(value / 10, false)
end

local function checkShowOxygenBarShow()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    return
  end
  local PlayerOxygenBar = getglobal("PlayerOxygenBar")
  local PlayerDuqiBar = getglobal("PlayerDuqiBar")
  local PlayerOxygenPackageBar = getglobal("PlayerOxygenPackageBar")
  local duqizhao = getglobal("StarDuqiZhao")
  local isInLiqiud = false
  if CurMainPlayer and (CurMainPlayer:isInWater() or CurMainPlayer:getCurMapID() == BlockUtil.G.MAPID_MENGYANSTAR) then
    isInLiqiud = true
  end
  if (isInLiqiud or isShowOxygen) and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.OXYGEN) then
    if isShowOxygenPackage() then
      PlayerOxygenPackageBar:Show()
      PlayerOxygenBar:Hide()
      PlayerDuqiBar:Hide()
      UpdateOxygenPackageValue()
    else
      PlayerOxygenPackageBar:Hide()
      PlayerOxygenBar:Show()
      PlayerOxygenBar:SetClientUserData(0, 1)
      if IsInsideStarDuqi() then
        showDuqiIcon = true
        PlayerDuqiBar:Show()
        PlayerDuqiBar:SetClientUserData(0, 1)
        duqizhao:Show()
      elseif duqizhao:IsShown() then
        duqizhao:Hide()
      end
      updateOxygenValue()
    end
  else
    PlayerOxygenPackageBar:Hide()
    PlayerOxygenBar:Hide()
    PlayerOxygenBar:SetClientUserData(0, 0)
    PlayerDuqiBar:Hide()
    PlayerDuqiBar:SetClientUserData(0, 0)
    duqizhao:Hide()
  end
end

function PlayOxygenBar_AddGameEvent()
  local PlayerOxygenBar = getglobal("PlayerOxygenBar")
  local PlayerDuqiBar = getglobal("PlayerDuqiBar")
  local duqizhao = getglobal("StarDuqiZhao")
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    updateOxygenValue()
    PlayOxygenBar_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.ShowOxygen, function(context)
    NewEventBridgeOldEvent(GameEventType.ShowOxygen, context)
    arg1 = GameEventType.ShowOxygen
    local paramData = context:GetParamData()
    local isShow = paramData.isShow
    if isShow and not CurWorld:isGodMode() then
      isShowOxygen = true
    else
      isShowOxygen = false
    end
    checkShowOxygenBarShow()
    UpdateGuideSwim(isShow)
    PlayOxygenBar_OnEvent()
  end)
end

function PlayerOxygenPackage_OnUpdate()
  checkShowOxygenBarShow()
end

function PlayOxygenBar_OnUpdate()
  checkShowOxygenBarShow()
end

function PlayOxygenBar_OnEvent()
  local PlayerOxygenBar = getglobal("PlayerOxygenBar")
  local PlayerDuqiBar = getglobal("PlayerDuqiBar")
  local duqizhao = getglobal("StarDuqiZhao")
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    updateOxygenValue()
  elseif arg1 == "GE_SHOW_OXYGEN" then
    local ge = GameEventQue:getCurEvent()
    if ge.body.oxygen.show and not CurWorld:isGodMode() then
      isShowOxygen = true
    else
      isShowOxygen = false
    end
    checkShowOxygenBarShow()
    UpdateGuideSwim(ge.body.oxygen.show)
  end
end

function UpdateGuideSwim(inWater)
  local num = GetIWorldConfig():getGameData("guideswim")
  if num < 3 then
    if GetClientInfo():isPC() then
      getglobal("PlayerOxygenBarTips"):SetText(GetS(3560))
    else
      getglobal("PlayerOxygenBarTips"):SetText(GetS(3559))
    end
    getglobal("PlayerOxygenBarTipsBkg"):Show()
    getglobal("PlayerOxygenBarTips"):Show()
  else
    getglobal("PlayerOxygenBarTipsBkg"):Hide()
    getglobal("PlayerOxygenBarTips"):Hide()
  end
  if not inWater then
    if forceInWater and num < 3 then
      num = num + 1
      GetIWorldConfig():setGameData("guideswim", num)
    end
  else
    forceInWater = true
  end
end

function JumpChargeFrame_OnLoad()
  for i = 1, 5 do
    local line = getglobal("JumpChargeFrameLine" .. i)
    if GetClientInfo():isPC() then
      line:SetSize(4, 14)
      line:SetPoint("left", "JumpChargeFrameBkg", "left", 37 + (i - 1) * 27, 0)
    else
      line:SetSize(4, 19)
      line:SetPoint("left", "JumpChargeFrameBkg", "left", 48 + (i - 1) * 43, 0)
    end
    line:Show()
  end
  local onEvent
  SubscribeGameEvent(nil, GameEventType.JumpChargeUpdate, function(context)
    NewEventBridgeOldEvent(GameEventType.JumpChargeUpdate, context)
    arg1 = GameEventType.JumpChargeUpdate
    local param = context:GetParamData()
    if onEvent then
      onEvent(param)
    end
  end)
  
  function onEvent(param)
    if not CurMainPlayer or not param then
      return
    end
    local curCharge = param.curCharge
    local maxCharge = param.maxCharge
    local width = 163
    local height = 14
    if GetClientInfo():isMobile() then
      width = 257
      height = 17
    end
    if arg1 == "GE_JUMP_CHARGE_UPDATE" then
      local strFrameName = "JumpChargeFrame"
      local frame = getglobal(strFrameName)
      local ratio = curCharge / maxCharge
      if 0 < curCharge and not getglobal("CharacterActionFrame"):IsShown() then
        frame:Show()
      else
        frame:Hide()
        return
      end
      local chargeUIIcon = getglobal(strFrameName .. "ChargeIcon")
      chargeUIIcon:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      chargeUIIcon:SetTexUV("super_jump.png")
      chargeUIIcon:SetSize(47, 49)
      local chargeUI = getglobal(strFrameName .. "Charge")
      chargeUI:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      chargeUI:SetTexUV("img_energy01.png")
      chargeUI:ChangeTexUVWidth(ratio * 257)
      chargeUI:SetSize(ratio * width, height)
      local shieldUI = getglobal(strFrameName .. "ChargeShield")
      local shieldSize = 60 < ratio * width and 60 or ratio * width
      shieldUI:ChangeTexUVWidth(ratio * 257)
      shieldUI:SetSize(shieldSize, height)
      shieldUI:Hide()
    end
  end
end

local Hunger = ComplexAnimatorFactory:newOverflowBarAnimator()
PlayMain.Hunger = Hunger

function Hunger:onLoad()
  self:AddGameEvent()
  this:setUpdateTime(0.05)
  self:setBarUI("PlayerHungerBarBkg")
  self:setCurValueUI("PlayerHungerBarCur")
  self:setLossValueUI("PlayerHungerBarLoss")
  self:setOverflowValueUI("PlayerHungerBarOverflow")
  self:setCurOverflowValueUI("PlayerHungerBarCurOverflow")
  self:setCursorUI("PlayerHungerBarCursor")
  self:setMin(0)
  self:setValueChangeCount(10)
  self.fsRatio = getglobal("PlayerHungerBarRatio")
end

function Hunger:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    self:onEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayerAttrReset, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrReset, context)
    arg1 = GameEventType.PlayerAttrReset
    self:onEvent()
  end)
end

function Hunger:onEvent()
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    self:change()
  elseif arg1 == "GE_PLAYERATTR_RESET" then
    self:reset()
  end
end

function Hunger:change()
  if not MainPlayerAttrib then
    return
  end
  local ceil = math.ceil
  local floor = math.floor
  local cur = MainPlayerAttrib:getFoodLevel()
  local max = MainPlayerAttrib:getFoodMaxLevel()
  self:setMax(ceil(max))
  self:set(floor(cur))
  local szRatio
  if cur <= 0.001 then
    cur = 0
  end
  szRatio = string.format("%d/%d", floor(cur), ceil(max))
  self.fsRatio:SetText(szRatio)
  self:notifyChange()
end

function PlayerExpBarStar_OnClick()
  if IsStandAloneMode() then
    return
  end
  if gIsSingleGame then
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("StarConvertFrame", "miniui/miniworld/StarConvertFrame", "StarConvertFrameAutoGen", {})
end

function PlayerExpBar_OnLoad()
  PlayerExpBar_AddGameEvent()
end

function PlayerExpBar_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    PlayerExpBar_OnEvent()
  end)
end

function PlayerExpBar_OnEvent()
  if arg1 == "GE_PLAYERATTR_CHANGE" then
    if not MainPlayerAttrib then
      return
    end
    local exp = MainPlayerAttrib:getExp()
    if exp ~= CurPlayerExpVal then
      SetExpBar()
      CurPlayerExpVal = exp
    end
  end
end

function PlayerExpBar_OnShow()
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    getglobal("PlayerExpBar"):Hide()
  end
end

function SetExpBar()
  local exp = MainPlayerAttrib:getExp()
  local starNum = math.floor(exp / EXP_STAR_RATIO)
  getglobal("PlayerExpBarStarText"):SetText(starNum)
  if 1000 <= starNum and not getglobal("StarConvertFrame"):IsShown() then
    getglobal("PlayerExpBarStarText"):SetText("999+")
  end
  local expBarVal = (exp - starNum * EXP_STAR_RATIO) / EXP_STAR_RATIO
  getglobal("PlayerExpBarExp"):SetWidth(500 * expBarVal)
  local uv = getglobal("PlayerExpBarUVAnimationTex")
  uv:SetPoint("right", "PlayerExpBarExp", "right", 20, 0)
  uv:SetUVAnimation(80, false)
  uv:Show()
  local curStarNum = math.floor(CurPlayerExpVal / EXP_STAR_RATIO)
  if starNum > curStarNum then
    local starUV = getglobal("PlayerExpBarStarUV")
    starUV:SetUVAnimation(100, false)
    starUV:Show()
    GetMusicManager():PlaySound2D("sounds/ui/info/experience_star.ogg", 1)
  end
  SetRoleFrameStarNum(expBarVal, starNum)
end

function SetRoleFrameStarNum(expBarVal, starNum)
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    if GetInst("MiniUIManager"):IsShown("RoleFrame") then
      GetInst("MiniUIManager"):GetCtrl("RoleFrame"):SetRoleFrameStarNum(expBarVal, starNum)
    end
  else
    local RoleFrameStarNum = getglobal("RoleFrameStarNum")
    local RoleFrameStarPro = getglobal("RoleFrameStarNumPro")
    RoleFrameStarPro:SetWidth(120 * expBarVal)
    RoleFrameStarNum:SetText(starNum)
  end
end

local m_PlayerLevelExpSwitch = true

function PlayerLevelExp_OnLoad()
  if m_PlayerLevelExpSwitch then
    PlayerLevelExp_AddGameEvent()
  end
end

function PlayerLevelExp_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerGainLevelExp, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerGainLevelExp, context)
    arg1 = GameEventType.PlayerGainLevelExp
    PlayerGainLevelExp_OnEvent()
  end)
end

function PlayerGainLevelExp_OnEvent()
  if m_PlayerLevelExpSwitch and arg1 == "GE_PLAYER_GAIN_LEVEL_EXP" then
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule and gameRule:isNoExpMode() then
      return
    end
    local ge = GameEventQue:getCurEvent()
    local state = ge.body.playerLevelExp.state
    local uin = ge.body.playerLevelExp.uin
    SetLevelBar(true)
    if state == 1 then
      PlayerGainLevelExp_UpgradeEffect(uin)
    elseif state == 2 then
    end
  end
end

function PlayerGainLevelExp_UpgradeEffect(uin)
  local curLevel = MainPlayerAttrib:getCurLevel()
  local mainUin = CurMainPlayer and CurMainPlayer:getUin() or uin
  if mainUin == uin then
    ShowGameTips(GetS(34248, tostring(curLevel)))
  end
  if uin and 0 < uin and ClientCurGame and ClientCurGame.getPlayerByUin then
    player = ClientCurGame:getPlayerByUin(uin)
    if player then
      ActorComponentCallModule(player, "EffectComponent", "playBodyEffectByName", "Lvup")
      ActorComponentCallModule(player, "EffectComponent", "setBodyEffectScale", "Lvup", 2)
      ActorComponentCallModule(player, "SoundComponent", "playSound", "npc.lvup", 1, 1)
    end
  end
end

function SetLevelBar(bPlayEffect)
  if m_PlayerLevelExpSwitch then
    local pro = getglobal("PlayerLevelBarPro")
    local effect = getglobal("PlayerLevelBarEffect")
    local rate = getglobal("PlayerLevelBarRate")
    local level = getglobal("PlayerLevelBarLevel")
    local curExp = MainPlayerAttrib:getCurLevelExp()
    local curLevel = MainPlayerAttrib:getCurLevel()
    local maxLevel = MainPlayerAttrib:getMaxLevel()
    local upLevelExp = 0
    local width = 0
    local maxWidth = 500
    if curLevel >= maxLevel then
      upLevelExp = MainPlayerAttrib:getLevelExp(maxLevel)
      curExp = upLevelExp
      width = maxWidth
    else
      upLevelExp = MainPlayerAttrib:getLevelExp(curLevel)
      width = maxWidth * curExp / upLevelExp
    end
    width = maxWidth < width and maxWidth or width
    width = 0 < width and width or 0
    level:SetText("Lv" .. curLevel)
    rate:SetText(curExp .. "/" .. upLevelExp)
    pro:SetWidth(width)
    if bPlayEffect then
      effect:SetPoint("right", "PlayerLevelBarPro", "right", 20, 0)
      effect:SetUVAnimation(80, false)
      effect:Show()
    end
    getglobal("RoleFrame")
    local RoleFrameLevelBar = getglobal("RoleFrameLevelBar")
    local RoleFrameLevelPro = getglobal("RoleFrameLevelBarPro")
    local RoleFrameLevelLvl = getglobal("RoleFrameLevelBarLevel")
    local RoleFrameLevelRate = getglobal("RoleFrameLevelBarRate")
    local isOpenLevelMode = false
    if WorldMgr then
      local BaseSettingMgr = WorldMgr:getBaseSettingManager()
      if BaseSettingMgr and BaseSettingMgr:isOpenLevelModel() then
        isOpenLevelMode = true
      end
    end
    if isOpenLevelMode and CurWorld and CurWorld:isGameMakerRunMode() then
      RoleFrameLevelBar:Show()
      RoleFrameLevelBarWidth = 322 * curExp / upLevelExp
      RoleFrameLevelBarWidth = RoleFrameLevelBarWidth > 322 and 322 or RoleFrameLevelBarWidth
      RoleFrameLevelPro:SetWidth(RoleFrameLevelBarWidth)
      RoleFrameLevelLvl:SetText("Lv" .. curLevel)
      RoleFrameLevelRate:SetText(curExp .. "/" .. upLevelExp)
    else
      RoleFrameLevelBar:Hide()
    end
  end
end

function PlayerHPBar_ShowOrHide(bShow)
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    bShow = false
  end
  if bShow then
    HpBarFrame_ShowHpBar(true)
  else
    HpBarFrame_ShowHpBar(false)
  end
end

function PlayerHUBar_ShowOrHide(bShow)
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    bShow = false
  end
  if bShow then
    HpBarFrame_ShowHpBar(true)
  else
    HpBarFrame_ShowHpBar(false)
  end
end

function RideHPBar_ShowOrHide(bShow)
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    bShow = false
  elseif IsUGCEditing() then
    bShow = false
  end
  if bShow then
    getglobal("RideHPBar"):Show()
    if CurMainPlayer then
      local ride = CurMainPlayer:getRidingHorse()
      if ride and ride:GetComponentByName("VacantComponent") and ActorComponentCallModule(ride, "VacantComponent", "IsVacantType") then
        getglobal("RideVacantBar"):Show()
      end
    end
  else
    getglobal("RideHPBar"):Hide()
    getglobal("RideVacantBar"):Hide()
  end
end

function PlayerHungerBar_ShowOrHide(bShow)
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    bShow = false
  end
  if bShow then
    HpBarFrame_ShowHuBar(true)
  else
    HpBarFrame_ShowHuBar(false)
  end
end

function InteractiveBtn_ShowOrHide(bShow)
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    bShow = false
  end
  if bShow then
    getglobal("InteractiveBtn"):Show()
  else
    getglobal("InteractiveBtn"):Hide()
  end
end

function LevelExpBar_ShowOrHide(bShow)
  local levelBar = getglobal("PlayerLevelBar")
  local expBar = getglobal("PlayerExpBar")
  if bShow then
    local isOpenLevelMode = false
    if WorldMgr then
      local BaseSettingMgr = WorldMgr:getBaseSettingManager()
      if BaseSettingMgr and BaseSettingMgr:isOpenLevelModel() then
        isOpenLevelMode = true
      end
    end
    if isOpenLevelMode and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.OBJECT) then
      levelBar:Show()
      expBar:Hide()
    else
      levelBar:Hide()
      expBar:Show()
    end
  else
    levelBar:Hide()
    expBar:Hide()
  end
end

function PlayMainFrameSneakBtn_OnClick()
  if getglobal("PlayMainFrameSneak"):IsChecked() then
    if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
      CurMainPlayer:changeMoveFlag(1, false)
    else
      CurMainPlayer:setSneaking(false)
    end
    ShowGameTips(GetS(104), 3)
    BPReportSneaking(false)
  else
    if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
      CurMainPlayer:changeMoveFlag(1, true)
    else
      CurMainPlayer:setSneaking(true)
    end
    ShowGameTips(GetS(105), 3)
    BPReportSneaking(true)
  end
end

function PlayMainFrameSneakBtn_OnMouseDown()
  if CurMainPlayer.triggerInputEvent then
    CurMainPlayer:triggerInputEvent(16, "Down")
  end
end

function PlayMainFrameSneakBtn_OnMouseUp()
  if CurMainPlayer.triggerInputEvent then
    CurMainPlayer:triggerInputEvent(16, "Up")
  end
end

function PlayMainFrameSneakBtn_OnMouseDownUpdate()
  if CurMainPlayer.triggerInputEvent then
    CurMainPlayer:triggerInputEvent(16, "OnPress")
  end
end

function PlayMainFrameRideBtn_OnClick()
  if CurMainPlayer:isShapeShift() then
    getglobal("AccRideAttackBtn"):Hide()
    getglobal("AccRideAttackLeftBtn"):Hide()
  end
  CurMainPlayer:dismountActor()
end

function TotalSleepingNums()
  local num = 1
  if ClientCurGame and ClientCurGame.getNumPlayerBriefInfo then
    num = ClientCurGame:getNumPlayerBriefInfo() + 1
  end
  return num
end

function CurrentSleepingNums()
  local num = 0
  if CurWorld and CurWorld:getActorMgr() then
    num = CurWorld:getActorMgr():sleepingMembers()
  end
  return num
end

function PlayMainFrameSleepBtn_OnClick()
  if CurMainPlayer and CurMainPlayer.trySleep then
    CurMainPlayer:trySleep()
  end
  local frame = getglobal("SleepNoticeFrame")
  if frame and frame:IsShown() then
    local title = getglobal("SleepNoticeFrameTitle")
    local sleepBtn = getglobal("SleepNoticeFrameLeftBtn")
    local leaveBtn = getglobal("SleepNoticeFrameRightBtn")
    local middleBtn = getglobal("SleepNoticeFrameMiddleBtn")
    local waitingBtn = getglobal("SleepNoticeFrameLeftBtnWaiting")
    if title and sleepBtn and leaveBtn and middleBtn and waitingBtn then
      if ClientCurGame:isInGame() and AccountManager:getMultiPlayer() > 0 then
        if sleepBtn:IsShown() then
          sleepBtn:Hide()
        end
        waitingBtn:Show()
      else
        title:SetText("\231\157\161\232\167\137\228\184\173...")
        sleepBtn:Hide()
        leaveBtn:Hide()
        middleBtn:Show()
      end
    end
  end
end

function PlayMainFrameFlyBtn_OnClick()
  if DisabledExecute() then
    return
  end
  if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
    CurMainPlayer:changeMoveFlag(0, not CurMainPlayer:getFlying())
  else
    CurMainPlayer:setFlying(not CurMainPlayer:getFlying())
  end
  if CurWorld and ShowFlyTips then
    ShowFlyTips()
  end
  local body = CurMainPlayer:getBody()
  if AccountManager and 0 < AccountManager:getMultiPlayer() and body.clearAction and body.isPlayingSkinAct and body:isPlayingSkinAct() then
    body:clearAction()
  end
end

function PlayMainFrameFlyDown_OnMouseUp()
  CurMainPlayer:cancelMoveUp(-1)
end

function PlayMainFrameFlyDown_OnMouseDown()
  CurMainPlayer:setMoveUp(-1)
end

function PlayMainFrameFlyDown_OnClick()
end

local FrontFlyUpPosX = -1
local FrontFlyUpPosY = -1

function PlayMainFrameFlyUp_OnMouseUp()
  CurMainPlayer:cancelMoveUp(1)
  FrontFlyUpPosX = -1
  FrontFlyUpPosY = -1
end

function PlayMainFrameFlyUp_OnMouseDown()
  CurMainPlayer:setMoveUp(1)
end

function PlayMainFrameFlyUp_OnClick()
end

function CanOpenBackpack()
  if CurWorld and CurWorld:getOWID() ~= NewbieWorldId then
    return true
  end
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if lv == 1 and step ~= 19 then
    return false
  end
  return true
end

function PlayMainFrameBackpackBtn_OnClick_Proc()
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    GetInst("RoleAttrManager"):OpenRoleAttrFrame()
  else
    getglobal("RoleAttrFrame"):Show()
    if ClientCurGame.showOperateUI then
      ClientCurGame:showOperateUI(false)
    end
  end
end

function PlayMainFrameBackpackBtn_OnClick()
  if not CanOpenBackpack() then
    return
  end
  local StorageBoxFrame = getglobal("StorageBoxFrame")
  if StorageBoxFrame:IsShown() then
    StorageBoxFrame:Hide()
  end
  standReportEvent("1003", "MINI_TOOL_BAR", "BagButton", "click")
  if IsInHomeLandMap and IsInHomeLandMap() then
    Homeland_StandReport_MainUIView("HomelandBackpack", "click")
    GetInst("UIManager"):Open("HomelandBackpack")
  elseif CurWorld:isGodMode() then
    local CreateBackpackFrame = getglobal("CreateBackpackFrame")
    if CreateBackpackFrame:IsShown() then
      CreateBackpackFrame:Hide()
    else
      CreateBackpackFrame:Show()
      if ClientCurGame.showOperateUI then
        ClientCurGame:showOperateUI(false)
      end
    end
  elseif getglobal("RoleAttrFrame"):IsShown() then
    getglobal("RoleAttrFrame"):Hide()
  elseif GetInst("MiniUIManager"):IsShown("RoleAttrFrame") then
    GetInst("MiniUIManager"):CloseUI("RoleAttrFrameAutoGen")
  else
    if not checkCanOpenBackpack() then
      return
    end
    AdventureMode_OperCtrlPanel(1, "PlayMainFrameBackpackBtn_OnClick_Proc")
  end
  OpenBackpackSandboxEvent()
end

function checkCanOpenBackpack()
  if CurWorld:isGameMakerRunMode() then
    if nil == CurMainPlayer.checkCanOpenBackpack then
      return true
    end
    if not CurMainPlayer:checkCanOpenBackpack() then
      ShowGameTips("\228\189\160\232\162\171\233\153\144\229\136\182\230\151\160\230\179\149\230\137\147\229\188\128\232\131\140\229\140\133")
      return false
    end
  end
  return true
end

function PlayMainFrameGuideSkip_OnClick()
  if GetInst("MessageBoxFrameMgr"):IsShown() then
    GetInst("MessageBoxFrameMgr"):CloseUI()
  else
    if CurWorld and CurWorld:getOWID() == NewbieWorldId2 and getglobal("NewbieSkinTryPlay") and getglobal("NewbieSkinTryPlay"):IsShown() then
      return
    end
    standReportEvent("3801", "NEWPLAYER_MAP_SKIP", "Skip", "view")
    standReportEvent("3801", "NEWPLAYER_MAP_SKIP", "OK", "view")
    standReportEvent("3801", "NEWPLAYER_MAP_SKIP", "Quite", "view")
    MessageBox(16, GetS(3763))
    GetInst("MessageBoxFrameMgr"):SetClientString("\230\150\176\230\137\139\229\188\149\229\175\188\233\128\128\229\135\186")
  end
end

function GuideSkip()
  StatisticsTools:send(true, true)
  IsSkipFromGuideOrFirstMap = true
  IsFirstEnterNoviceGuide = false
  if CurWorld and CurWorld:getOWID() == NewbieWorldId then
    GoToMainMenu()
  elseif CurWorld and CurWorld:getOWID() == NewbieWorldId2 then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl then
      ctrl:Refresh()
    end
    if GetInst("mainDataMgr"):GetSwitch() == false and NewbieGuideManager:GetPlayerTypeID() == NewbieGuideManager.NEW_PLAYER_TYPEID then
      if not NewbieGuideManager:RequestSelectSkinPlay() then
        GoToMainMenu()
      end
    else
      GoToMainMenu()
    end
  end
  GongNengFrame_SetVipBtnForceHide(false)
  getglobal("GongNengFrameQQBlueVipBtn"):Show()
  getglobal("GongNengFrameStoreGNBtn"):Show()
  getglobal("GongNengFrameActivityGNBtn"):Show()
  if friendservice.enabled then
    getglobal("GongNengFrameFriendBtn"):Show()
  elseif IsInHomeLandMap and IsInHomeLandMap() then
    InteractiveBtn_ShowOrHide(false)
  elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.INVITE) then
    InteractiveBtn_ShowOrHide(false)
  else
    InteractiveBtn_ShowOrHide(true)
  end
  AccountManager:setCurGuideStep(1)
  KillAllCutScene()
  ClearNoviceActor()
  SetGuideStep(nil)
  if IsStandAloneMode("") then
    MessageBox(4, GetS(25835))
  end
  DeepLinkQueue:dequeue()
end

function GuideSkip_Edu(skipType)
  if GetInst("MessageBoxFrameMgr"):IsShown() then
    GetInst("MessageBoxFrameMgr"):CloseUI()
  end
  HideUI2GoMainMenu()
  ClearInstanceData()
  ClearMultiLangEdit()
  HideVehicleTips()
  AccountManager:setCurGuideStep(1)
  KillAllCutScene()
  ClearNoviceActor()
  SetGuideStep(nil)
  CurMainPlayer:setMoveInputActive(false)
  if not GetClientInfo():isPC() and MCodeMgr then
    local tParam = {
      0,
      "MiniWorldGuideFinished",
      skipType
    }
    MCodeMgr:miniCodeCallBack(-1001, JSON:encode(tParam))
  end
  MiniCodeApi:quitWorld(true, nil, true, nil, {})
end

function PlayMainFrame_OnLoad()
  PlayMainFrame_AddGameEvent()
  this:setUpdateTime(0.05)
  getglobal("BattleCountDownFrame"):setUpdateTime(0.05)
  getglobal("ScreenEffectFrame"):setUpdateTime(0.05)
  getglobal("OverLookArrowFrame"):setUpdateTime(0.05)
  if GetClientInfo():isPC() then
    getglobal("MultiPlayerInfoInfo"):SetHeight(285)
    getglobal("MultiPlayerInfoInfoTips"):Show()
  else
    getglobal("MultiPlayerInfoInfo"):SetHeight(269)
    getglobal("MultiPlayerInfoInfoTips"):Hide()
  end
  getglobal("RocketUIFrame"):setUpdateTime(0.05)
end

local altmanMusicCfg = {
  [471] = "sounds/music/bgm_urutoramanDiga.ogg",
  [472] = "sounds/music/bgm_urutoramanDaina.ogg",
  [473] = "sounds/music/bgm_urutoramanGaia.ogg",
  [474] = "sounds/music/bgm_urutoramanZero.ogg",
  [475] = "sounds/music/bgm_urutoramanGinga.ogg"
}
lastMusicName = ""
local altmanMusicTimer
isPlayingAtlmanMusic = false
CUR_WORLD_MAPID = 0

function PlayMainFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.FlyModeChange, function(context)
    NewEventBridgeOldEvent(GameEventType.FlyModeChange, context)
    arg1 = GameEventType.FlyModeChange
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.InfoTips, function(context)
    NewEventBridgeOldEvent(GameEventType.InfoTips, context)
    arg1 = GameEventType.InfoTips
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.EnterWorld, function(context)
    NewEventBridgeOldEvent(GameEventType.EnterWorld, context)
    arg1 = GameEventType.EnterWorld
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.UpdateBossState, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateBossState, context)
    arg1 = GameEventType.UpdateBossState
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.UpdateCalledBossState, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateCalledBossState, context)
    arg1 = GameEventType.UpdateCalledBossState
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.LeaveWorld, function(context)
    NewEventBridgeOldEvent(GameEventType.LeaveWorld, context)
    arg1 = GameEventType.LeaveWorld
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OpenContainer, function(context)
    NewEventBridgeOldEvent(GameEventType.OpenContainer, context)
    arg1 = GameEventType.OpenContainer
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.CloseContainer, function(context)
    NewEventBridgeOldEvent(GameEventType.CloseContainer, context)
    arg1 = GameEventType.CloseContainer
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.NeedContainerPassword, function(context)
    NewEventBridgeOldEvent(GameEventType.NeedContainerPassword, context)
    arg1 = GameEventType.NeedContainerPassword
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.ToggleGameMode, function(context)
    NewEventBridgeOldEvent(GameEventType.ToggleGameMode, context)
    arg1 = GameEventType.ToggleGameMode
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RidingChange, function(context)
    NewEventBridgeOldEvent(GameEventType.RidingChange, context)
    arg1 = GameEventType.RidingChange
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.Statistic, function(context)
    NewEventBridgeOldEvent(GameEventType.Statistic, context)
    arg1 = GameEventType.Statistic
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RidingEnterWaterOrLand, function(context)
    NewEventBridgeOldEvent(GameEventType.RidingEnterWaterOrLand, context)
    arg1 = GameEventType.RidingEnterWaterOrLand
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayerShapeShift, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerShapeShift, context)
    arg1 = GameEventType.PlayerShapeShift
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PreOpenEditFcmUI, function(context)
    NewEventBridgeOldEvent(GameEventType.PreOpenEditFcmUI, context)
    arg1 = GameEventType.PreOpenEditFcmUI
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OpenEditFullyCustomModel, function(context)
    NewEventBridgeOldEvent(GameEventType.OpenEditFullyCustomModel, context)
    arg1 = GameEventType.OpenEditFullyCustomModel
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.CloseEditFullyCustomModel, function(context)
    NewEventBridgeOldEvent(GameEventType.CloseEditFullyCustomModel, context)
    arg1 = GameEventType.CloseEditFullyCustomModel
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.NpcShopOpen, function(context)
    NewEventBridgeOldEvent(GameEventType.NpcShopOpen, context)
    arg1 = GameEventType.NpcShopOpen
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OpenEditActorModel, function(context)
    NewEventBridgeOldEvent(GameEventType.OpenEditActorModel, context)
    arg1 = GameEventType.OpenEditActorModel
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MainPlayerIde, function(context)
    NewEventBridgeOldEvent(GameEventType.MainPlayerIde, context)
    arg1 = GameEventType.MainPlayerIde
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayAltmanMusic, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayAltmanMusic, context)
    arg1 = GameEventType.PlayAltmanMusic
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.BuffChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BuffChange, context)
    arg1 = GameEventType.BuffChange
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.QQMusicPlayer, function(context)
    NewEventBridgeOldEvent(GameEventType.QQMusicPlayer, context)
    arg1 = GameEventType.QQMusicPlayer
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniClubPlayer, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniClubPlayer, context)
    arg1 = GameEventType.MiniClubPlayer
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.CustomGameStage, function(context)
    NewEventBridgeOldEvent(GameEventType.CustomGameStage, context)
    arg1 = GameEventType.CustomGameStage
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.ManualEmitterUpdate, function(context)
    NewEventBridgeOldEvent(GameEventType.ManualEmitterUpdate, context)
    arg1 = GameEventType.ManualEmitterUpdate
    PlayMainFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.EasyModeGuideCheck, function(context)
    NewEventBridgeOldEvent(GameEventType.EasyModeGuideCheck, context)
    arg1 = GameEventType.EasyModeGuideCheck
    PlayMainFrame_OnEvent()
  end)
  if isAbroadEvn() then
    SandboxLua.eventDispatcher:CreateEvent(nil, "VIEW_SIGN_CONTENT")
    SandboxLua.eventDispatcher:SubscribeEvent(nil, "VIEW_SIGN_CONTENT", function(context)
      local paramData = context:GetParamData()
      GetInst("UIManager"):Open("CommonHelp", {
        textTitle = GetS(21686),
        textContent = paramData.text
      })
    end)
  end
  if GetInst("BattleDeathFrameManager") then
    GetInst("BattleDeathFrameManager"):InitUI()
  end
  if GetInst("DeathFrameManager") then
    GetInst("DeathFrameManager"):InitUI({})
  end
end

local netHandle = {}
local playerExploreTaskMgr = {}
local tipsOnShowSchedulerKeys = {}

function UnRegisterTipsSchedulerEvent(text)
  if text and tipsOnShowSchedulerKeys[text] then
    GetInst("MiniUIScheduler"):unreg(tipsOnShowSchedulerKeys[text])
    tipsOnShowSchedulerKeys[text] = nil
  end
end

function UnRegisterAllTipsSchedulerEvents()
  for key, value in pairs(tipsOnShowSchedulerKeys) do
    if value then
      GetInst("MiniUIScheduler"):unreg(value)
      tipsOnShowSchedulerKeys[key] = nil
    end
  end
end

function RegisterTipsSchedulerEvent(text)
  if text then
    UnRegisterTipsSchedulerEvent(text)
    tipsOnShowSchedulerKeys[text] = GetInst("MiniUIScheduler"):regGloabel(function()
      UnRegisterTipsSchedulerEvent(text)
    end, tipsDisplayTime, 0, 0, false)
  end
end

function PlayMainFrame_OnEvent()
  if arg1 == "GIE_FLYMODE_CHANGE" then
    if (CurWorld and CurWorld:isGodMode() or CurMainPlayer:isInSpectatorMode()) and not CurMainPlayer:getFlying() then
      CurMainPlayer:setMoveUp(0)
      local PlayMainFrameFlyDown = getglobal("PlayMainFrameFlyDown")
      local PlayMainFrameFlyUp = getglobal("PlayMainFrameFlyUp")
      if PlayMainFrameFlyDown:IsShown() then
        PlayMainFrameFlyDown:ClearPushState()
        UIFrameMgr:frameHide(PlayMainFrameFlyDown)
      end
      if PlayMainFrameFlyUp:IsShown() then
        PlayMainFrameFlyDown:ClearPushState()
        UIFrameMgr:frameHide(PlayMainFrameFlyUp)
      end
      local PlayMainFrameFly = getglobal("PlayMainFrameFly")
      if PlayMainFrameFly:IsChecked() then
        PlayMainFrameFly:SetChecked(false)
      end
    end
    if CurWorld and CurWorld:getOWID() ~= NewbieWorldId and CurWorld:getOWID() ~= NewbieWorldId2 and GetClientInfo():isMobile() then
      if CurMainPlayer:isFlying() then
        if getglobal("AccRideCallBtn"):IsShown() then
          getglobal("AccRideCallBtn"):Hide()
        end
        if getglobal("AccRideChangeBtn"):IsShown() then
          SetAccRideChangeBtnVisible(false)
        end
        if getglobal("AccSummonBtn"):IsShown() then
          SetAccSummonBtnVisible(false)
        end
      else
        if not getglobal("AccRideCallBtn"):IsShown() and CurMainPlayer:getMountType() ~= MOUNT_DRIVE and not MapEditManager:GetIsStartEdit() and not isEducationalVersion and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
          if isAbroadEvn() then
            if IsNeedShowAccRideCallBtn() then
              getglobal("AccRideCallBtn"):Show()
            end
          else
            getglobal("AccRideCallBtn"):Show()
          end
        end
        local skinId = GetMyInMapCurSkinId()
        local skinDef = RoleSkinCsv:get(skinId)
        if not getglobal("AccRideChangeBtn"):IsShown() and skinDef and 0 < skinDef.ChangeType and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
          SetAccRideChangeBtnVisible(true)
        end
        if skinDef and skinDef.SummonID and skinDef.SummonID ~= "" and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
          SetAccSummonBtnVisible(true)
          standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "GameOpenSummon", "view", {standby1 = skinId})
        else
          SetAccSummonBtnVisible(false)
        end
      end
    end
    if getglobal("AccRideChangeBtn"):IsShown() then
      if getglobal("AccRideCallBtn"):IsShown() then
        getglobal("AccRideChangeBtn"):SetPoint("right", "AccRideCallBtn", "left", -3, 0)
      else
        getglobal("AccRideChangeBtn"):SetPoint("center", "AccRideCallBtn", "center", 0, 0)
      end
    end
    if getglobal("AccRideChangeBtn"):IsShown() then
      getglobal("AccSummonBtn"):SetPoint("right", "AccRideChangeBtn", "left", -3, 0)
    elseif getglobal("AccRideCallBtn"):IsShown() then
      getglobal("AccSummonBtn"):SetPoint("right", "AccRideCallBtn", "left", -3, 0)
    else
      getglobal("AccSummonBtn"):SetPoint("center", "AccRideCallBtn", "center", 0, 0)
    end
    if CurWorld and ShowFlyTips then
      ShowFlyTips()
    end
  elseif arg1 == "GIE_INFO_TIPS" then
    local ge = GameEventQue:getCurEvent()
    local text = ge.body.infotips.info
    if not tipsOnShowSchedulerKeys[text] then
      ShowGameTips(text, 3)
      RegisterTipsSchedulerEvent(text)
    end
  elseif arg1 == "GIE_ENTER_WORLD" then
    local ge = GameEventQue:getCurEvent()
    local mapid = ge.body.enterworld.mapid
    CUR_WORLD_MAPID = mapid
    EnterWorld(mapid)
    Streaming.enterWorld()
    SetPlayerPurchaseFlag(false)
    ArchiveLoadGameEnvent()
    GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromMap)
    SaveCurWorldArchivePropSetting(true)
    gCreateRoomWorldID = nil
    threadpool:work(function()
      CurMainPlayer:addAchievement(1, ACHIEVEMENT_ENTER_WORLD, mapid)
      local guideControl = GetInst("ForceGuideStepControl")
      if not guideControl or not guideControl:GetNeedForceGuide() then
        CurMainPlayer:updateTaskSysProcess(TASKSYS_START_GAME)
      end
      CurMainPlayer:updateTaskSysProcess(TASKSYS_ENTER_WORLD, mapid)
    end)
    SandboxLua.eventDispatcher:Emit(nil, "ENTER_WORLD", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SurviveGameEnterSubscibeMsgHandle()
  elseif arg1 == "GIE_UPDATE_BOSS_STATE" then
    local ge = GameEventQue:getCurEvent()
    local hp = ge.body.bossstate.hp
    local monsterId = ge.body.bossstate.id
    UpdateBossHpFrame(hp, monsterId)
    PlayMusicByBoss(hp, monsterId)
  elseif arg1 == "GIE_UPDATE_CALLED_BOSS_STATE" then
    local ge = GameEventQue:getCurEvent()
    local hp = ge.body.bossscalledtate.hp
    local monsterId = ge.body.bossscalledtate.id
    local timestep = ge.body.bossscalledtate.timestep
    UpdateBossHpFrame2(hp, timestep, monsterId)
  elseif arg1 == "GIE_LEAVE_WORLD" then
    Streaming.leaveWorld()
    local ge = GameEventQue:getCurEvent()
    local mapid = ge.body.enterworld.mapid
    if getglobal("BossHpFrame"):IsShown() then
      getglobal("BossHpFrame"):Hide()
    end
    if getglobal("IntroduceFrame"):IsShown() then
      getglobal("IntroduceFrame"):Hide()
    end
    GetInst("MiniUIManager"):CloseUI("TaskTrackCtrl")
    SandboxLua.eventDispatcher:Emit(nil, "LEAVE_WORLD", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SurviveGameLeaveUnSubscibeMsgHandle()
    lastMusicName = ""
    if GetInst("UgcMsgHandler") then
      GetInst("UgcMsgHandler"):ClearUpGameUI()
    end
  elseif arg1 == "GE_OPEN_CONTAINER" then
    local ge = GameEventQue:getCurEvent()
    local baseindex = ge.body.opencontainer.baseindex
    local blockId = ge.body.opencontainer.blockid
    local blockpos = {
      x = ge.body.opencontainer.posx or 0,
      y = ge.body.opencontainer.posy or 0,
      z = ge.body.opencontainer.posz or 0
    }
    if baseindex == STOVE_START_INFEX then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/Stove",
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/c_login"
      })
      GetInst("MiniUIManager"):OpenUI("StoveFrame", "miniui/miniworld/Stove/", "StoveFrameAutoGen", blockpos)
    elseif baseindex == FURNACE_START_INDEX then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/compose"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_innerCommon"
      })
      GetInst("MiniUIManager"):OpenUI("main_furnace", "miniui/miniworld/compose", "MiniUIFurnaceMain", {itemId = blockId})
    elseif baseindex == SENSOR_START_INDEX then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/adventure",
        "miniui/miniworld/c_login"
      })
      GetInst("MiniUIManager"):OpenUI("inductionFrame", "miniui/miniworld/adventure", "inductionFrameAutoGen", {ge})
    elseif baseindex == EMITTER_START_INDEX or baseindex == FUNNEL_START_INDEX or baseindex == STORAGE_START_INDEX and isNewBoxFrame(blockId) or baseindex == DETECTIONPIPE_START_INDEX then
      SetBoxContainerInfo(baseindex, blockId, blockpos)
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/adventure",
        "miniui/miniworld/ArchiveInfoDetail"
      })
      GetInst("MiniUIManager"):OpenUI("storageBoxFrame", "miniui/miniworld/adventure", "storageBoxFrameAutoGen", {ge})
    elseif baseindex == STORAGE_START_INDEX or baseindex == FUNNEL_START_INDEX or baseindex == EMITTER_START_INDEX or baseindex == SENSOR_START_INDEX or baseindex == COLLIDER_START_INDEX then
      SetBoxContainerInfo(baseindex, blockId, blockpos, true)
    elseif baseindex == NPCTRADE_START_INDEX then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/adventure",
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/c_login"
      })
      GetInst("MiniUIManager"):OpenUI("NpcTradeFrame", "miniui/miniworld/adventure/", "NpcTradeFrameAutoGen", {})
    elseif baseindex == HORSE_EQUIP_INDEX then
      UIFrameMgr:frameShow(getglobal("RideFrame"))
    elseif baseindex == FURNACE_OXY_START_INDEX then
      NewFurnaceOxyFrame_OnShow(ge)
    elseif baseindex == BLUEPRINT_START_INDEX then
      Log("OpenBlueprint:")
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_common"
      })
      GetInst("MiniUIManager"):OpenUI("main_blueprint", "miniui/miniworld/ugc_blueprint", "main_blueprintAutoGen")
    elseif baseindex == INTERPRETER_START_INDEX then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/adventure",
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/c_login"
      })
      GetInst("MiniUIManager"):OpenUI("InstructionParserFramePage", "miniui/miniworld/adventure/", "InstructionParserFramePageAutoGen", {})
    elseif baseindex == BUILDBLUEPRINT_START_INDEX then
      UIFrameMgr:frameShow(getglobal("BluePrintDrawingFrame"))
    elseif baseindex == CUSTOMMODEL_START_INDEX then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_custommodel"
      })
      GetInst("MiniUIManager"):OpenUI("CustomModelMainFrame", "miniui/miniworld/ugc_custommodel", "CustomModelAutoGen", {blockID = blockId, disableOperateUI = false})
    elseif baseindex == BRUSHMONSTER_START_INDEX then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/adventure",
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/c_login"
      })
      GetInst("MiniUIManager"):OpenUI("CreateMonsterFramePage", "miniui/miniworld/adventure/", "CreateMonsterFramePageAutoGen", {pos = blockpos})
    elseif baseindex == SIGNS_START_INDEX then
      OpenGameSignEditFrame(blockId, blockpos)
    elseif baseindex == ACTIONER_START_INDEX then
      OpenVehicleActioner()
    elseif baseindex == SENSOR_VALUE_START_INDEX then
      local param = {}
      param.blockid = blockId
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/adventure",
        "miniui/miniworld/c_login"
      })
      GetInst("MiniUIManager"):OpenUI("lightSensorFrame", "miniui/miniworld/adventure", "lightSensorFrameAutoGen", param)
    elseif baseindex == TOMBSTONE_STRAT_INDEX then
      local param = {bid = blockId}
      OpenTombStoneUI(param)
    elseif baseindex == ALTAR_STRAT_INDEX then
      local param = {}
      param.blockid = blockId
      local usenew = true
      if usenew then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common",
          "miniui/miniworld/c_ingame",
          "miniui/miniworld/common_comp",
          "miniui/miniworld/adventure",
          "miniui/miniworld/c_login"
        })
        GetInst("MiniUIManager"):OpenUI("AltarAwardsFrame", "miniui/miniworld/adventure/", "AltarAwardsFrameAutoGen", param)
      else
        GetInst("UIManager"):Open("AltarAwardsEdit", param)
      end
    elseif baseindex == MANUAL_EMITTER_START_INDEX then
      ShowUseEmitterUI()
    end
  elseif arg1 == "GE_NEED_CONTAINER_PASSSWORD" then
    local ge = GameEventQue:getCurEvent()
    local x = ge.body.needContainerpassword.pos_x
    local y = ge.body.needContainerpassword.pos_y
    local z = ge.body.needContainerpassword.pos_z
    local state = ge.body.needContainerpassword.state
    AirlinerOpenPasswordBox(state)
  elseif arg1 == "GE_CLOSE_CONTAINER" then
    local ge = GameEventQue:getCurEvent()
    if ge.body.opencontainer then
      local baseindex = ge.body.opencontainer.baseindex
      if baseindex == FURNACE_START_INDEX then
        GetInst("UIManager"):Hide("Furnace")
      elseif baseindex == STORAGE_START_INDEX or baseindex == FUNNEL_START_INDEX or baseindex == INTERPRETER_START_INDEX or baseindex == EMITTER_START_INDEX or baseindex == SENSOR_START_INDEX or baseindex == COLLIDER_START_INDEX then
        UIFrameMgr:frameHide(getglobal("StorageBoxFrame"))
      elseif baseindex == NPCTRADE_START_INDEX then
        UIFrameMgr:frameHide(getglobal("NpcTradeFrame"))
      elseif baseindex == HORSE_EQUIP_INDEX then
        UIFrameMgr:frameHide(getglobal("RideFrame"))
      elseif baseindex == INTERPRETER_START_INDEX then
        UIFrameMgr:frameHide(getglobal("InstructionParserFrame"))
      elseif baseindex == SENSOR_VALUE_START_INDEX then
        UIFrameMgr:frameHide(getglobal("ContainerSensorValueFrame"))
      elseif baseindex == MANUAL_EMITTER_START_INDEX then
        HideUseEmitterUI()
      end
    end
  elseif arg1 == "GE_TOGGLE_GAMEMODE" then
    HideAllFrame(nil, false)
    if CurWorld:isGodMode() and not GetClientInfo():isPC() then
      ClientBackpack:setCreateModeShortCut()
    elseif CurMainPlayer:getFlying() then
      if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
        CurMainPlayer:changeMoveFlag(0, false)
      else
        CurMainPlayer:setFlying(false)
      end
    end
    PlayMainFrameUIShow()
    GetInst("TriggerMapInteractiveInterFace"):LeveGameGame()
    GetInst("NewDeveloperStoreInterface"):LeveaGame()
    GetInst("TriggerMapInteractiveInterFace"):InGame()
    GetInst("NewDeveloperStoreInterface"):InGame()
    if CurWorld:isGameMakerMode() then
      LivingToolMgr:showAllPreviewLives(true)
      if ClientCurGame:getRuleOptionVal(GMRULE_SAVEMODE) == 1 then
        HomelandCallModuleScript("HomelandPetModule", "setSummonPet")
      end
      if GetInst("MiniUIManager") then
        if GetInst("MiniUIManager"):GetCtrl("clubMain") then
          LeaveMusicClub()
        end
        if DealMusicClubIns and DealMusicClubIns.setOnce then
          DealMusicClubIns:setOnce()
        end
      end
    elseif CurWorld:isGameMakerRunMode() then
      LivingToolMgr:showAllPreviewLives(false)
      LivingToolMgr:createLivesInWorld()
      TriggerObjLibMgr:CreateDropItemInWorld(true)
      CurWorld:quitToolMode()
      if AccountManager and AccountManager:getMultiPlayer() == 0 and CurMainPlayer and DealMusicClubIns and DealMusicClubIns.updateAreaId then
        DealMusicClubIns:updateAreaId(CurMainPlayer:getCurWorldMapId())
      end
      if TriggerObjLibMgr and TriggerObjLibMgr.getDisplayBoardMgr then
        local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
        if boardmgr and boardmgr.ShowDisplayBoardSelectView then
          boardmgr:ShowDisplayBoardSelectView()
        end
      end
    end
    ShowToActivityFrame()
    GetInst("UGCCommon"):ToggleGameMode()
    if isAbroadEvn() then
      if WorldMgr then
        local gameRule = WorldMgr:getGameMakerManager()
        if gameRule and gameRule:getPlayerBaseModelID(CUSTOM_MODEL_ENABLE, 0) then
          return
        end
      end
      if GetInst("eventMgr") then
        print("\230\155\180\230\150\176avatar \229\136\183\230\150\176\232\163\133\230\137\174")
        GetInst("eventMgr"):dispatch(EnumGameEvent.Player_Seat_Info_Refresh)
      end
    end
  elseif arg1 == "GIE_RIDING_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local rideType = ge.body.ridingchange.ridetype
    if CurMainPlayer then
      UpdateMainFucBtn(rideType)
      SetMainUIState()
    end
  elseif arg1 == "GE_STATISTIC" then
    local ge = GameEventQue:getCurEvent()
    local id = ge.body.statisticinfo.id
    local worldtype = ge.body.statisticinfo.worldtype
    local p1 = ge.body.statisticinfo.param1
    local p2 = ge.body.statisticinfo.param2
    local p3 = ge.body.statisticinfo.param3
    local p4 = ge.body.statisticinfo.param4
    local p5 = ge.body.statisticinfo.param5
    local p6 = ge.body.statisticinfo.param6
    local p7 = ge.body.statisticinfo.param7
    if p1 and p1 == "param_to_str" then
      statisticsInGameToStr(id, worldtype, p2, p3, p4, p5, p6, p7)
    else
      statisticsInGame(id, worldtype, p1, p2, p3, p4, p5, p6, p7)
    end
  elseif arg1 == "GIE_RIDING_ENTERWATERORLAND" then
    local ge = GameEventQue:getCurEvent()
    local bInWater = ge.body.gameevent.result == 1
    if bInWater then
      local baricon = getglobal("ChickenEnergyFrameIcon")
      baricon:SetTextureHuiresXml("ui/mobile/texture2/outgame2/uitex3.xml")
      baricon:SetTexUV("sdjm_icon_shuxing02.png")
      getglobal("ChickenEnergyFrame"):Show()
    else
      getglobal("ChickenEnergyFrame"):Hide()
    end
  elseif arg1 == "GE_PLAYER_SHAPE_SHIFT" then
    local ge = GameEventQue:getCurEvent()
    local state = ge.body.shapeshiftinfo.state
    if state then
      if ShortCut_SelectedIndex >= 0 then
        getglobal("ToolShortcut" .. ShortCut_SelectedIndex + 1 .. "Check"):Hide()
      end
    elseif ShortCut_SelectedIndex >= 0 then
      getglobal("ToolShortcut" .. ShortCut_SelectedIndex + 1 .. "Check"):Show()
    end
  elseif arg1 == "GE_OPEN_EDIT_ACTORMODEL" then
    if GetInst("MiniUIManager"):GetUI("ActorModelEditAutoGen") then
      GetInst("MiniUIManager"):ShowUI("ActorModelEditAutoGen")
    else
      GetInst("MiniUIManager"):OpenUI("ActorModelEdit", "miniui/miniworld/ugc_actorModelEdit", "ActorModelEditAutoGen")
    end
  elseif arg1 == "GE_MAINPLAYER_DIE" then
    if ClientCurGame:isInGame() and (ClientCurGame:getGameStage() == 4 or CurMainPlayer ~= nil and CurMainPlayer.getGameResults and CurMainPlayer:getGameResults() > 0) then
      return
    end
    if not CurWorld then
      return
    end
    if AvatarSummonIndex > 0 then
      if CurWorld and CurWorld:isRemoteMode() then
        local params = {
          objid = CurMainPlayer:getObjId(),
          summonid = 0
        }
        SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.BUZZ.AVATAR_SUMMON_TOHOST, params)
      else
        CurMainPlayer:avatarSummon(0)
      end
      AvatarSummonIndex = 0
    end
  elseif arg1 == "GIE_PLAY_ALTMANMUSIC" then
    local ge = GameEventQue:getCurEvent()
    local blockid = ge.body.playAltmanMusic.blockId
    if altmanMusicCfg[blockid] then
      GetMusicManager():StopMusic()
      GetMusicManager():PlayMusic(altmanMusicCfg[blockid], false)
      isPlayingAtlmanMusic = true
      if altmanMusicTimer then
        threadpool:kick(altmanMusicTimer)
      end
      altmanMusicTimer = threadpool:delay(100, function()
        GetMusicManager():StopMusic()
        GetMusicManager():PlayMusic(lastMusicName, true)
        isPlayingAtlmanMusic = false
      end)
    end
  elseif arg1 == "GIE_BUFF_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local buffId = ge.body.buffChange.buffId
    local changeType = ge.body.buffChange.changeType
    if buffId == 96 and (changeType == 1 or changeType == 2) then
      GetMusicManager():StopMusic()
      GetMusicManager():PlayMusic(lastMusicName, true)
      isPlayingAtlmanMusic = false
      if altmanMusicTimer then
        threadpool:kick(altmanMusicTimer)
      end
    end
  elseif arg1 == "GIE_QQMUSIC_PLAYER" then
    local ge = GameEventQue:getCurEvent()
    if GetInst("QQMusicPlayerManager") then
      GetInst("QQMusicPlayerManager"):HandleEvent(ge)
    end
  elseif arg1 == "GIE_MINICLUB_PLAYER" then
    local ge = GameEventQue:getCurEvent()
    if GetInst("MiniClubPlayerManager") then
      GetInst("MiniClubPlayerManager"):HandleEvent(ge)
    end
  elseif arg1 == "GE_CUSTOMGAME_STAGE" then
    local ge = GameEventQue:getCurEvent()
    local stage = ge.body.cgstage.stage
    local gametime = ge.body.cgstage.gametime
    if YearMonsterGameOnStageChange then
      YearMonsterGameOnStageChange(stage)
    end
  elseif arg1 == "GE_MANUAL_EMITTER_UPDATE" then
    local ge = GameEventQue:getCurEvent()
    local id = ge.body.manualEmitterUpdate.type
    local time = ge.body.manualEmitterUpdate.time
    local totaltime = ge.body.manualEmitterUpdate.total
    if GetInst("MiniUIManager"):IsShown("ManualEmitterMain") then
      local ctrl = GetInst("MiniUIManager"):GetCtrl("ManualEmitterMain")
      if ctrl then
        ctrl:UpdateItemIcon(id, time, totaltime)
      end
    end
  elseif arg1 == "GE_EASYMODE_GUIDE_CHECK" then
    local ge = GameEventQue:getCurEvent()
    local deathTimes = ge.body.easyModeGuideCheck.deathTimes
    Playmain_OnEasyModeGuideCheck(deathTimes)
  end
  FCM_OnEvent(arg1)
end

function ShowSleepNoticeFrame()
  if FesivialActivity:TonightIsTiangou() then
    ShowGameTips(GetS(86019))
    return
  end
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  local getOutOfBed = getglobal("PlayMainFrameBedName")
  if getOutOfBed then
    getOutOfBed:SetText(GetS(86021))
    getOutOfBed:Show()
  end
  local frame = getglobal("SleepNoticeFrame")
  if frame then
    frame:Show()
    local title = getglobal("SleepNoticeFrameTitle")
    local sleepBtn = getglobal("SleepNoticeFrameLeftBtn")
    local leaveBtn = getglobal("SleepNoticeFrameRightBtn")
    local middleBtn = getglobal("SleepNoticeFrameMiddleBtn")
    local waitingBtn = getglobal("SleepNoticeFrameLeftBtnWaiting")
    if title and sleepBtn and leaveBtn and middleBtn and waitingBtn then
      waitingBtn:Hide()
      middleBtn:Hide()
      sleepBtn:Show()
      leaveBtn:Show()
      if ClientCurGame:isInGame() and AccountManager:getMultiPlayer() > 0 then
        threadpool:work(function()
          local num = 0
          local totalNum = TotalSleepingNums()
          checkingSleepingPlayers = true
          while checkingSleepingPlayers do
            num = CurrentSleepingNums()
            totalNum = TotalSleepingNums()
            getglobal("SleepNoticeFrameTitle"):SetText(tostring(num) .. "/" .. tostring(totalNum) .. "\228\186\186\229\135\134\229\164\135\231\157\161\232\167\137")
            if num == totalNum then
              getglobal("SleepNoticeFrameTitle"):SetTextColor(90, 234, 10)
            else
              getglobal("SleepNoticeFrameTitle"):SetTextColor(250, 122, 15)
            end
            threadpool:wait(0.5)
          end
        end)
      else
        getglobal("SleepNoticeFrameTitle"):SetText("\229\135\134\229\164\135\231\157\161\232\167\137\229\149\166~")
        getglobal("SleepNoticeFrameTitle"):SetTextColor(90, 234, 10)
      end
    end
  end
  HideSleepNoticeFrame()
  PlayMainFrameSleepBtn_OnClick()
  NewShowSleepNoticeFrame()
end

function NewShowSleepNoticeFrame()
  if AccountManager:getMultiPlayer() > 0 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/adventure"
    })
    GetInst("MiniUIManager"):OpenUI("newSleepNoticeFrame", "miniui/miniworld/adventure", "newSleepNoticeFrameAutoGen")
  else
    GetInst("MiniUIManager"):CloseUI("newSleepNoticeFrameAutoGen")
  end
end

function isNewBoxFrame(blockid)
  local adventureBox = {
    730,
    734,
    735,
    757,
    758,
    759,
    801,
    969,
    974,
    979,
    1231,
    1180,
    1181,
    371,
    998,
    999,
    390008,
    150022,
    1035,
    200370,
    200379
  }
  for k, v in ipairs(adventureBox) do
    if blockid == v then
      return true
    end
  end
  return false
end

function HideSleepNoticeFrame()
  if ClientCurGame and ClientCurGame.setOperateUI and not IsUGCEditing() then
    ClientCurGame:setOperateUI(false)
  end
  local frame = getglobal("SleepNoticeFrame")
  if frame and frame:IsShown() then
    frame:Hide()
    checkingSleepingPlayers = false
  end
  GetInst("MiniUIManager"):CloseUI("newSleepNoticeFrameAutoGen")
end

function HideNewSleepNoticeFrame(ignoreOperateUI)
  if ClientCurGame and ClientCurGame.setOperateUI and not ignoreOperateUI then
    ClientCurGame:setOperateUI(false)
  end
  local newframe = getglobal("NewSleepNoticeFrame")
  if newframe and newframe:IsShown() then
    newframe:Hide()
    checkingSleepingPlayers = false
  end
  GetInst("MiniUIManager"):CloseUI("newSleepNoticeFrameAutoGen")
end

function UpdateMainFucBtn(rideType)
  getglobal("PlayMainFrameFly"):Hide()
  getglobal("PlayMainFrameSneak"):Hide()
  RideHPBar_ShowOrHide(false)
  PlayerHPBar_ShowOrHide(false)
  getglobal("PlayMainFrameRide"):Hide()
  getglobal("PlayMainFrameBed"):Hide()
  getglobal("ChickenEnergyFrame"):Hide()
  HideNewSleepNoticeFrame()
  setVehicleUI(false)
  HideUseEmitterUI()
  local type = CurMainPlayer:getMountType()
  if 0 < type then
    if CurMainPlayer:getOPWay() == 0 and not CurMainPlayer:isShapeShift() then
      if type == 2 then
        getglobal("PlayMainFrameBed"):Show()
      else
        getglobal("PlayMainFrameRide"):Show()
      end
      if type == MOUNT_SLEEP and CurWorld and CurWorld.isDaytime and not CurWorld:isDaytime() then
        repeat
          PlayMainFrameSleepBtn_OnClick()
          NewShowSleepNoticeFrame()
          do break end -- pseudo-goto
          ShowSleepNoticeFrame()
        until true
      end
    end
    if type == MOUNT_RIDE then
      local ride = CurMainPlayer:getRidingHorse()
      if ride ~= nil then
        if IsInHomeLandMap and IsInHomeLandMap() then
        else
          PlayMain.RideHP:reset()
          RideHPBar_ShowOrHide(true)
          if ride:hasHorseSkill(HORSE_SKILL_MUTATE_FLY) then
            getglobal("ChickenEnergyFrame"):Show()
          end
        end
      elseif not CurWorld:isCreativeMode() and not CurWorld:isGameMakerMode() then
        if IsInHomeLandMap and IsInHomeLandMap() then
          PlayerHPBar_ShowOrHide(false)
        elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HPBAR) then
          PlayerHPBar_ShowOrHide(false)
        else
          PlayerHPBar_ShowOrHide(true)
        end
      end
    elseif type == MOUNT_DRIVE then
      getglobal("PlayMainFrameRide"):Hide()
      getglobal("PlayMainFrameBed"):Hide()
      setVehicleUI(true)
      if GetInst("MiniUIManager"):IsShown("PackingCMAutoGen") then
        GetInst("MiniUIManager"):GetCtrl("PackingCM"):OnCloseBtnClicked()
      end
      if GetInst("MiniUIManager"):IsShown("MapEditAutoGen") then
        GetInst("MiniUIManager"):GetCtrl("MapEdit"):CloseUI()
      end
    elseif type == MOUNT_MANIPULATE_EMITTER then
      if CurMainPlayer:getUsingEmitter() then
        getglobal("PlayMainFrameRide"):Show()
        getglobal("PlayMainFrameBed"):Hide()
        ShowUseEmitterUI()
      else
        getglobal("PlayMainFrameRide"):Hide()
        HideUseEmitterUI()
      end
    end
    if CurWorld:isGodMode() then
      if CurMainPlayer:isFlying() then
        if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
          CurMainPlayer:changeMoveFlag(0, false)
        else
          CurMainPlayer:setFlying(false)
        end
      end
    else
      local rocket = CurMainPlayer:getRidingRocket()
      if type ~= MOUNT_RIDE or rocket then
        if IsInHomeLandMap and IsInHomeLandMap() then
          PlayerHPBar_ShowOrHide(false)
        elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HPBAR) then
          PlayerHPBar_ShowOrHide(false)
        else
          PlayerHPBar_ShowOrHide(true)
        end
      end
    end
  elseif CurWorld:isGodMode() then
    if CurMainPlayer:getOPWay() == 0 and GetClientInfo():isMobile() then
      getglobal("PlayMainFrameFly"):Show()
    end
  else
    if GetClientInfo():isMobile() and CurMainPlayer:getOPWay() == 0 then
      if not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.SNEAK) or not CheckPlayerActionState(ENABLE_SNEAK) then
        getglobal("PlayMainFrameSneak"):Hide()
      else
        getglobal("PlayMainFrameSneak"):Show()
      end
    end
    if IsInHomeLandMap and IsInHomeLandMap() then
      PlayerHPBar_ShowOrHide(false)
    elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HPBAR) then
      PlayerHPBar_ShowOrHide(false)
    else
      PlayerHPBar_ShowOrHide(true)
    end
  end
end

function UpdateUIBtnByOPWayChange()
  if CurMainPlayer:getOPWay() == 1 then
    getglobal("PlayMainFrameSneak"):Hide()
    getglobal("PlayMainFrameRide"):Hide()
    getglobal("PlayMainFrameBed"):Hide()
    getglobal("PlayMainFrameFly"):Hide()
    if GetClientInfo():isPC() and not getkv("ball_operate_guide") then
      ShowBallOperateTipsTime = 10
      getglobal("PcGuideKeySightModeTips"):SetText(GetS(1348))
      getglobal("PcGuideKeySightMode"):Show()
      setkv("ball_operate_guide", true)
    end
    if CurWorld and CurWorld:isGodMode() and CurMainPlayer and CurMainPlayer:isFlying() then
      if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
        CurMainPlayer:changeMoveFlag(0, false)
      else
        CurMainPlayer:setFlying(false)
      end
    end
  elseif CurMainPlayer:getOPWay() == 3 then
    getglobal("PlayMainFrameSneak"):Hide()
    getglobal("PlayMainFrameRide"):Hide()
    getglobal("PlayMainFrameBed"):Hide()
    getglobal("PlayMainFrameFly"):Hide()
    if GetClientInfo():isPC() and not getkv("basketball_operate_guide") then
      ShowBallOperateTipsTime = 10
      getglobal("PcGuideKeySightModeTips"):SetText(GetS(29999))
      local lWidth = getglobal("PcGuideKeySightModeTips"):GetTextExtentWidth(GetS(29999))
      getglobal("PcGuideKeySightMode"):SetWidth(lWidth + 30)
      getglobal("PcGuideKeySightMode"):Show()
      setkv("basketball_operate_guide", true)
    end
    if CurWorld and CurWorld:isGodMode() and CurMainPlayer and CurMainPlayer:isFlying() then
      if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
        CurMainPlayer:changeMoveFlag(0, false)
      else
        CurMainPlayer:setFlying(false)
      end
    end
  elseif CurMainPlayer:getOPWay() == 5 then
    getglobal("PlayMainFrameSneak"):Hide()
    getglobal("PlayMainFrameRide"):Hide()
    getglobal("PlayMainFrameBed"):Hide()
    getglobal("PlayMainFrameFly"):Hide()
    if GetClientInfo():isPC() and not getkv("pushsnowball_operate_guide") then
      ShowBallOperateTipsTime = 10
      getglobal("PcGuideKeySightModeTips"):SetText(GetS(86042))
      local lWidth = getglobal("PcGuideKeySightModeTips"):GetTextExtentWidth(GetS(86042))
      getglobal("PcGuideKeySightMode"):SetWidth(lWidth + 30)
      getglobal("PcGuideKeySightMode"):Show()
      setkv("pushsnowball_operate_guide", true)
    end
    if CurWorld and CurWorld:isGodMode() and CurMainPlayer and CurMainPlayer:isFlying() then
      if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
        CurMainPlayer:changeMoveFlag(0, false)
      else
        CurMainPlayer:setFlying(false)
      end
    end
  elseif 0 < CurMainPlayer:getMountType() then
    if CurMainPlayer:getMountType() ~= MOUNT_DRIVE then
      getglobal("PlayMainFrameRide"):Show()
    end
  elseif CurWorld then
    if CurWorld:isGodMode() then
      if GetClientInfo():isMobile() then
        getglobal("PlayMainFrameFly"):Show()
      end
    elseif GetClientInfo():isMobile() then
      if not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.SNEAK) or not CheckPlayerActionState(ENABLE_SNEAK) then
        getglobal("PlayMainFrameSneak"):Hide()
      else
        getglobal("PlayMainFrameSneak"):Show()
      end
    end
  end
end

TraceBlockIsShow = false
local t_BGM = {
  [0] = {
    day = {
      "sounds/music/bgm_day_1.ogg",
      "sounds/music/bgm_day_2.ogg",
      "sounds/music/bgm_day_3.ogg",
      "sounds/music/bgm_day_4.ogg",
      "sounds/music/bgm_day_5.ogg"
    },
    night = {
      "sounds/music/bgm_night_1.ogg",
      "sounds/music/bgm_night_2.ogg",
      "sounds/music/bgm_night_3.ogg",
      "sounds/music/bgm_night_4.ogg",
      "sounds/music/bgm_night_5.ogg"
    }
  },
  [1] = {
    day = {
      "sounds/music/bgm_earthcore_day_1.ogg"
    },
    night = {
      "sounds/music/bgm_earthcore_night_1.ogg"
    }
  },
  [2] = {
    day = {
      "sounds/music/bgm_planet_day_1.ogg",
      "sounds/music/bgm_planet_day_2.ogg",
      "sounds/music/bgm_planet_day_3.ogg",
      "sounds/music/bgm_planet_day_4.ogg"
    },
    night = {
      "sounds/music/bgm_planet_night_1.ogg",
      "sounds/music/bgm_planet_night_2.ogg",
      "sounds/music/bgm_planet_night_3.ogg"
    }
  }
}
local t_BGMAmbient = {
  day = {
    [BIOME_RAINFOREST] = {
      "sounds/env/Jungleday.ogg"
    },
    [BIOME_VOLCANO] = {
      "sounds/env/volcano.ogg"
    },
    [BIOME_AIR_PLAINS] = {
      "sounds/env/skypiea.ogg"
    }
  },
  night = {
    [BIOME_RAINFOREST] = {
      "sounds/env/Junglenight.ogg"
    },
    [BIOME_VOLCANO] = {
      "sounds/env/volcano.ogg"
    },
    [BIOME_AIR_PLAINS] = {
      "sounds/env/skypiea.ogg"
    }
  }
}
local BGMVoidNight = "sounds/music/bgm_void_night.ogg"
PlayBossMusic = false
MusicFrequency = 300
LeaveRoomType = 0
SendMsgWaitTime = 0
_G.LastBiomeType = -1
local lastMapID = 0
if GetClientInfo():isPC() and not AccountManager:getNoviceGuideState("guidekey") then
  GuideKeyountdown = 60
end

function PlayMusicByBoss(code, bossId)
  if code == -1 then
    if not isPlayingAtlmanMusic then
      GetMusicManager():StopMusic()
    end
    PlayBossMusic = false
    MusicFrequency = -1
  elseif code == -2 then
    if not isPlayingAtlmanMusic then
      GetMusicManager():StopMusic()
    end
    PlayBossMusic = true
    if 3502 <= bossId and bossId <= 3504 then
      if not isPlayingAtlmanMusic then
        GetMusicManager():PlayMusic("sounds/music/boss_earthcore_1.ogg", true)
      end
      lastMusicName = "sounds/music/boss_earthcore_1.ogg"
    elseif bossId == 3510 or bossId == 3514 then
      if not isPlayingAtlmanMusic then
        GetMusicManager():PlayMusic("sounds/music/boss_golem_1.ogg", true)
      end
      lastMusicName = "sounds/music/boss_golem_1.ogg"
    elseif bossId == 3515 then
      if not isPlayingAtlmanMusic then
        GetMusicManager():PlayMusic("sounds/music/boss_voidwalker_1.ogg", true)
      end
      lastMusicName = "sounds/music/boss_voidwalker_1.ogg"
    elseif bossId == 3516 then
      if not isPlayingAtlmanMusic then
        GetMusicManager():PlayMusic("sounds/music/boss_voidwalker_2.ogg", true)
      end
      lastMusicName = "sounds/music/boss_voidwalker_2.ogg"
    elseif bossId == 3519 then
      if not isPlayingAtlmanMusic then
        GetMusicManager():PlayMusic("sounds/music/boss_nianshou.ogg", true)
      end
      lastMusicName = "sounds/music/boss_nianshou.ogg"
    end
  end
end

local function getCurBiomeType()
  if CurMainPlayer then
    local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
    x = math.floor(x / 100)
    z = math.floor(z / 100)
    if CurWorld.getBiomeType then
      local biometype = CurWorld:getBiomeType(x, z)
      if biometype >= BIOME_VOLCANO and biometype <= BIOME_VOLCANO_CORE then
        return BIOME_VOLCANO
      end
      return biometype
    end
  end
  return 0
end

local begin_time = 0
local flag = 1
local BGMSound_ChangeVal = 0.01
local BGMSound_CurVal = 0
local checkTimeTbl = {
  checkBiomeTypeTime = 0,
  checkKickPlayerTime = 0,
  checkUpdatePlaymate = 0,
  checkRestOrSleepTime = 0,
  checkStopActorInviteActTime = 0
}

function PlayMainFrame_OnUpdate()
  local musicMode = 0
  local id = 0
  local curBiometype
  if checkTimeTbl.checkBiomeTypeTime >= 1 then
    checkTimeTbl.checkBiomeTypeTime = 0
    curBiometype = getCurBiomeType()
  else
    checkTimeTbl.checkBiomeTypeTime = checkTimeTbl.checkBiomeTypeTime + arg1
  end
  local ugcEditing = UGCModeMgr and UGCModeMgr:IsEditing()
  musicMode, id = CurWorld:getBGMusicMode(id)
  if musicMode == 0 and CurWorld:getOWID() ~= NewbieWorldId and CurWorld:getOWID() ~= NewbieWorldId2 then
    PlayMainFrame_ProcessPlayBGM()
  end
  if curBiometype then
    UpdateBiomeAmbient(curBiometype)
    LastBiomeType = curBiometype
  end
  BGMSound_CurVal = BGMSound_CurVal + BGMSound_ChangeVal
  if BGMSound_CurVal < 0 then
    GetMusicManager():PlayBGMSound2D2DControl("", BGMSound_CurVal, true)
  elseif BGMSound_CurVal <= 1 then
    GetMusicManager():SetBGMSoundVolume(BGMSound_CurVal)
  end
  if not ugcEditing then
    checkTimeTbl.checkKickPlayerTime = checkTimeTbl.checkKickPlayerTime + arg1
    if 1 <= checkTimeTbl.checkKickPlayerTime then
      checkTimeTbl.checkKickPlayerTime = 0
      QueryAndKickPlayerInBlackList()
    end
  end
  if not ugcEditing then
    checkTimeTbl.checkUpdatePlaymate = checkTimeTbl.checkUpdatePlaymate + arg1
    if 1 <= checkTimeTbl.checkUpdatePlaymate then
      checkTimeTbl.checkUpdatePlaymate = 0
      UpdatePlaymateInGame()
    end
  end
  if CurWorld:getOWID() == NewbieWorldId then
    if AccountManager:getCurNoviceGuideTask() == 4 and not TraceBlockIsShow then
      TraceBlockIsShow = CurMainPlayer:beginTraceBlock(650)
    elseif AccountManager:getCurNoviceGuideTask() == 6 and not TraceBlockIsShow then
      TraceBlockIsShow = CurMainPlayer:beginTraceBlock(200)
    end
    getglobal("CharacterActionBtn"):Hide()
  end
  if SetViewDistanceByFPS and not CurMainPlayer:isFlying() then
    SetViewDistanceByFPS()
  end
  if SwapBlinkBtnName ~= nil then
    local blinkTexture = getglobal(SwapBlinkBtnName .. "Check")
    if 0 < SwapBlinkTime then
      SwapBlinkTime = SwapBlinkTime - 1
      if blinkTexture:IsShown() then
        blinkTexture:Hide()
      else
        blinkTexture:Show()
      end
    else
      if blinkTexture:IsShown() then
        blinkTexture:Hide()
      end
      SwapBlinkBtnName = nil
      SwapBlinkTime = 4
    end
  end
  if GetClientInfo():isPC() and not AccountManager:getNoviceGuideState("guidekey") then
    GuideKeyountdown = GuideKeyountdown - arg1
    if 0 > GuideKeyountdown then
      AccountManager:setNoviceGuideState("guidekey", true)
      GuideKey_Finish()
    end
  end
  if 0 < ApplyPermitsCD then
    ApplyPermitsCD = ApplyPermitsCD - arg1
    if ApplyPermitsCD <= 0 then
      ApplyPermitsCD = -1
    end
  end
  if 0 < SendMsgWaitTime then
    SendMsgWaitTime = SendMsgWaitTime - arg1
    if 0 >= SendMsgWaitTime then
      if LeaveRoomType == 1 then
        GoToMainMenu()
      elseif LeaveRoomType == 2 then
        GameExit()
      elseif LeaveRoomType == 3 then
      end
    end
  end
  if 0 < ShowBallOperateTipsTime then
    ShowBallOperateTipsTime = ShowBallOperateTipsTime - arg1
    if 0 > ShowBallOperateTipsTime then
      getglobal("PcGuideKeySightMode"):Hide()
      getglobal("PcGuideKeySightModeTips"):SetText(GetS(3839))
      getglobal("PcGuideKeySightMode"):SetWidth(420)
    end
  end
  local tipsFrame = getglobal("PhysxTipsFrame")
  local bkg = getglobal("PhysxTipsFrameBkg")
  local name = getglobal("PhysxTipsFrameName")
  if CurWorld and CurWorld:isGodMode() and GetIWorldConfig():getGameData("physxparam") == 1 and DebugMgr:getMapStability() < 30 and begin_time == 0 then
    begin_time = os.time()
  end
  local cur_lang = get_game_lang()
  local end_time = os.time()
  local staytime = end_time - begin_time
  local mobile_offset = 0
  if GetClientInfo():isMobile() then
    mobile_offset = -60
  end
  if CurWorld then
    if CurWorld:isGodMode() then
      if GetIWorldConfig():getGameData("physxparam") == 0 then
        tipsFrame:Hide()
      elseif DebugMgr:getMapStability() < 30 then
        if cur_lang == 0 or cur_lang == 2 then
          if DebugMgr:IsDevBuild() == true and GetIWorldConfig():getGameData("fpsbuttom") == 1 then
            tipsFrame:SetPoint("topleft", "PlayMainFrame", "topleft", 285 + mobile_offset, 40)
          elseif DebugMgr:IsDevBuild() == true or GetIWorldConfig():getGameData("fpsbuttom") == 1 then
            tipsFrame:SetPoint("topleft", "PlayMainFrame", "topleft", 173 + mobile_offset, 40)
          elseif DebugMgr:IsDevBuild() == false and GetIWorldConfig():getGameData("fpsbuttom") == 0 then
            tipsFrame:SetPoint("topleft", "PlayMainFrame", "topleft", 5, 40)
          end
        elseif DebugMgr:IsDevBuild() == true and GetIWorldConfig():getGameData("fpsbuttom") == 1 then
          tipsFrame:SetPoint("TOPLEFT", "PlayMainFrame", "TOPLEFT", 205 + mobile_offset, 40)
        elseif DebugMgr:IsDevBuild() == true or GetIWorldConfig():getGameData("fpsbuttom") == 1 then
          tipsFrame:SetPoint("TOPLEFT", "PlayMainFrame", "TOPLEFT", 120 + mobile_offset, 40)
        elseif DebugMgr:IsDevBuild() == false and GetIWorldConfig():getGameData("fpsbuttom") == 0 then
          tipsFrame:SetPoint("TOPLEFT", "PlayMainFrame", "TOPLEFT", 5, 40)
        end
        bkg:SetPoint("topleft", "PhysxTipsFrame", "topleft", -2, -5)
        name:SetPoint("center", "PhysxTipsFrameBkg", "center", 0, 3)
        if staytime <= 3 and flag == 1 then
          tipsFrame:Show()
        else
          begin_time = 0
          flag = 0
          tipsFrame:Hide()
        end
      else
        begin_time = 0
        flag = 1
        tipsFrame:Hide()
      end
    else
      tipsFrame:Hide()
    end
  else
    tipsFrame:Hide()
  end
  if CurWorld and CurWorld:isGameMakerRunMode() then
    if ClientCurGame:getGameStage() ~= CGAME_STAGE_SHOWINTROS then
      managePassPortCountDown()
    end
  else
    managePassPortCountDown()
  end
  checkTimeTbl.checkRestOrSleepTime = checkTimeTbl.checkRestOrSleepTime + arg1
  if 1 <= checkTimeTbl.checkRestOrSleepTime then
    checkTimeTbl.checkRestOrSleepTime = 0
    if true then
      local daytime = CurWorld:getHours()
      local hour = math.floor(daytime)
      local min = math.floor((daytime - hour) * 60)
      local RestOrSleep = (not CurMainPlayer.isRestInBed or not CurMainPlayer:isRestInBed()) and CurMainPlayer.isSleeping and CurMainPlayer:isSleeping()
      if CurWorld and hour == 18 and min == 0 and CurMainPlayer.isRestInBed and CurMainPlayer:isRestInBed() and not getglobal("SleepNoticeFrame"):IsShown() then
        repeat
          if GetInst("MiniUIManager"):IsShown("BuffFramePageAutoGen") then
            GetInst("MiniUIManager"):CloseUI("BuffFramePageAutoGen", true)
          end
          PlayMainFrameSleepBtn_OnClick()
          NewShowSleepNoticeFrame()
          do break end -- pseudo-goto
          ShowSleepNoticeFrame()
        until true
        CurMainPlayer:getLivingAttrib():removeBuff(80)
      elseif CurWorld and hour == 6 and min == 0 and RestOrSleep and getglobal("SleepNoticeFrame"):IsShown() then
        HideNewSleepNoticeFrame()
        else
          HideSleepNoticeFrame()
          CurMainPlayer:getLivingAttrib():addBuff(80, 1)
        end
      end
  end
  CheckShowWaterPressureGuage()
  if not ugcEditing then
    UpdateRiddleBird()
    checkTimeTbl.checkStopActorInviteActTime = checkTimeTbl.checkStopActorInviteActTime + arg1
    if checkTimeTbl.checkStopActorInviteActTime >= 0.25 then
      stopActorInviteAct()
    end
    checkShowOxygenBarShow()
    CheckShowThermometerFrame()
  end
  CheckShowDigProFrame()
end

function PlayMainFrame_ProcessPlayBGM()
  if not PlayBossMusic then
    if WorldMgr and WorldMgr.isVoidNight and WorldMgr:isVoidNight() then
      if BGMVoidNight and lastMusicName ~= BGMVoidNight then
        lastMusicName = BGMVoidNight
        GetMusicManager():StopMusic()
        GetMusicManager():PlayMusic(BGMVoidNight, true)
        MusicFrequency = 0
      else
      end
      HollowNightActivity_HollowNightStatusChange(true)
      if CurMainPlayer.isSleeping and not CurMainPlayer:isSleeping() then
        HollowNightActivity_GameEventReport("explore_on", 0)
      end
    else
      MusicFrequency = MusicFrequency - arg1
      if CurWorld and CurWorld:getCurMapID() ~= lastMapID then
        lastMapID = CurWorld:getCurMapID()
        if CurWorld:getCurMapID() ~= 2 then
          MusicFrequency = -1
        end
      end
      if MusicFrequency < 0 and not FesivialActivity:TonightIsTiangou() then
        MusicFrequency = math.random(250, 300)
        local curMapId = CurWorld and CurWorld:getCurMapID() or 0
        local hour = ClientCurGame:getGameTimeHour()
        local timeType = 7 <= hour and hour <= 18 and "day" or "night"
        local t = t_BGM[curMapId][timeType]
        if not isPlayingAtlmanMusic then
          GetMusicManager():StopMusic()
        end
        local randomIndex = math.random(1, #t)
        print("kekeke playMusic", t, randomIndex, t[randomIndex])
        MiniLog("Play Normal " .. t[randomIndex] .. " BGM")
        if not isPlayingAtlmanMusic then
          GetMusicManager():PlayMusic(t[randomIndex], false)
          lastMusicName = t[randomIndex]
        end
      end
      if WorldMgr and WorldMgr.isAdventureMode and WorldMgr:isAdventureMode() then
        HollowNightActivity_HollowNightStatusChange(false)
      end
    end
  end
  if curBiometype and curBiometype ~= LastBiomeType then
    if BGMSound_CurVal < 0 then
      BGMSound_CurVal = 0
    elseif 1 < BGMSound_CurVal then
      BGMSound_CurVal = 1
    end
    local hour = ClientCurGame:getGameTimeHour()
    local timeType = 7 <= hour and hour <= 18 and "day" or "night"
    local sound = t_BGMAmbient[timeType][curBiometype] or ""
    if sound ~= "" then
      local randomIndex = math.random(1, #sound)
      sound = sound[randomIndex]
      BGMSound_ChangeVal = 0.025
      GetMusicManager():PlayBGMSound2D2DControl(sound, BGMSound_CurVal, true)
    else
      BGMSound_ChangeVal = -0.025
    end
  end
end

function UpdateBiomeAmbient(biometype)
  if biometype == LastBiomeType then
    return
  end
end

function EnterWorld(mapid)
  local curWorldId
  HideMiniLobby(true)
  if mapid == 0 or mapid == 2 then
    UpdateTaskTrackFrame()
    if getglobal("BossHpFrame"):IsShown() then
      getglobal("BossHpFrame"):Hide()
    end
    if getglobal("IntroduceFrame"):IsShown() then
      getglobal("IntroduceFrame"):Hide()
    end
    local worldid = 0
    local isRoomOwner = IsRoomOwner()
    if isRoomOwner or AccountManager:getMultiPlayer() == 0 then
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc then
        worldid = wdesc.fromowid
        if wdesc.fromowid == 0 then
          worldid = wdesc.worldid
        end
      end
      curWorldId = worldid
    else
      worldid = DeveloperFromOwid
      curWorldId = worldid
      local csroomid = GetCurrentCSRoomId()
      if csroomid and csroomid ~= "" then
        worldid = "" .. worldid .. "_" .. csroomid
      end
    end
    if worldid and worldid ~= 0 then
      local mapflage = "ExtremityTipsFrame_Space" .. "_" .. worldid
      if mapid == 2 and not getkv(mapflage) then
        setkv(mapflage, true)
        if GetRecordPkgManager():isRecordPlaying() == false then
          OpenExtremityTipsFrame()
        end
      end
    end
    if mapid == 0 then
      PlayBGMusicByMainWorld()
    elseif mapid == 2 then
      MusicFrequency = 77
      if not isPlayingAtlmanMusic then
        GetMusicManager():PlayMusic("sounds/music/bgm_planet_land.ogg", false)
      end
      lastMusicName = "sounds/music/bgm_planet_land.ogg"
    end
  else
  end
  ResetTaskTrackSys()
  GetInst("TaskSystemManager"):UpdateTrack()
  SetCurIntanceGoal(mapid)
  getglobal("CharacterActionBtn"):Show()
  UpdataActionDate()
  if showActorInviteReddot() then
    getglobal("CharacterActionRedTag"):Show()
  else
    getglobal("CharacterActionRedTag"):Hide()
  end
  lastTimeCombineTransform = 0
  AvatarSummonIndex = 0
  MobileTipsShowed = false
  if AccountManager then
    local isRoomOwner = IsRoomOwner()
    if AccountManager:getMultiPlayer() == 0 or isRoomOwner then
      if CurMainPlayer and DealMusicClubIns and DealMusicClubIns.updateAreaId then
        DealMusicClubIns:updateAreaId(mapid)
      end
    elseif MusicClubSyncIns then
      MusicClubSyncIns:ReqAreaPos(GetMyUin(), mapid)
    end
  end
  local cInterface = GetInst("CreationCenterInterface")
  if cInterface then
    local wdesc = AccountManager:getCurWorldDesc()
    cInterface:EnterDvpModeTime(wdesc)
  end
  GetInst("TriggerMapInteractiveInterFace"):InGame()
  GetInst("NewDeveloperStoreInterface"):InGame()
  GetInst("GameTimeLenthReport"):InGame()
  GetInst("HideUnmoderatedTextManger"):InGame()
  if GetInst("BestPartnerManager") then
    GetInst("BestPartnerManager"):InGame()
  end
  if isAbroadEvn() then
  else
    GetInst("ChatHelper"):OpenChatView()
  end
  GetInst("NewDeveloperStoreInterface"):InGame()
  if GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):EnterGame()
  end
end

function SetMainUIState()
  if not CurMainPlayer then
    return
  end
  local ride = CurMainPlayer:getRidingHorse()
  local vehicle = CurMainPlayer:getDrivingVehicle()
  local mountType = CurMainPlayer:getMountType()
  if CurWorld:isCreativeMode() then
    getglobal("PlayMainFrameSneak"):Hide()
    PlayerHPBar_ShowOrHide(false)
    HpBarFrame_ShowStBar(false)
    PlayerHungerBar_ShowOrHide(false)
    LevelExpBar_ShowOrHide(false)
    getglobal("GongNengFrameRuleSetGNBtn"):Hide()
    getglobal("GongNengFramePluginLibBtn"):Hide()
    if 0 < mountType then
      getglobal("PlayMainFrameFly"):Hide()
      if mountType ~= MOUNT_DRIVE then
        if mountType == 2 then
          getglobal("PlayMainFrameBed"):Show()
        else
          getglobal("PlayMainFrameRide"):Show()
        end
      end
    else
      getglobal("PlayMainFrameBed"):Hide()
      getglobal("PlayMainFrameRide"):Hide()
      if CurMainPlayer:getOPWay() == 0 then
        if GetClientInfo():isMobile() then
          getglobal("PlayMainFrameFly"):Show()
        end
      else
        getglobal("PlayMainFrameFly"):Hide()
      end
    end
    if ride ~= nil then
      if IsInHomeLandMap and IsInHomeLandMap() then
      else
        RideHPBar_ShowOrHide(true)
        PlayMain.RideHP:reset()
        if ride:hasHorseSkill(HORSE_SKILL_MUTATE_FLY) then
          getglobal("ChickenEnergyFrame"):Show()
        end
      end
    else
      RideHPBar_ShowOrHide(false)
      getglobal("ChickenEnergyFrame"):Hide()
    end
  elseif CurWorld:isGameMakerMode() then
    getglobal("PlayMainFrameSneak"):Hide()
    PlayerHPBar_ShowOrHide(false)
    HpBarFrame_ShowStBar(false)
    PlayerHungerBar_ShowOrHide(false)
    LevelExpBar_ShowOrHide(false)
    local wdesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() ~= 0 or wdesc and wdesc.realowneruin ~= AccountManager:getUin() then
      getglobal("GongNengFrameRuleSetGNBtn"):Hide()
      getglobal("GongNengFramePluginLibBtn"):Hide()
    else
      if not UGCModeMgr or not UGCModeMgr:IsUGCMode() then
        getglobal("GongNengFrameRuleSetGNBtn"):Show()
        if EnableDeveloper then
          getglobal("GongNengFramePluginLibBtn"):Show()
        end
      else
        getglobal("GongNengFrameRuleSetGNBtn"):Hide()
        getglobal("GongNengFramePluginLibBtn"):Hide()
      end
      local retTag = getglobal("GongNengFrameRuleSetGNBtnRedTag")
      if not AccountManager:getNoviceGuideState("editmode") then
        retTag:Show()
      else
        retTag:Hide()
      end
    end
    if GetClientInfo():isMobile() then
      if 0 < mountType then
        if mountType ~= MOUNT_DRIVE then
          getglobal("PlayMainFrameSneak"):Hide()
          if mountType == 2 then
            getglobal("PlayMainFrameBed"):Show()
          else
            getglobal("PlayMainFrameRide"):Show()
          end
        end
      else
        getglobal("PlayMainFrameBed"):Hide()
        getglobal("PlayMainFrameRide"):Hide()
        if CurMainPlayer:getOPWay() == 0 then
          getglobal("PlayMainFrameFly"):Show()
        else
          getglobal("PlayMainFrameFly"):Hide()
        end
      end
    end
    if ride ~= nil then
      if IsInHomeLandMap and IsInHomeLandMap() then
      else
        PlayMain.RideHP:reset()
        RideHPBar_ShowOrHide(true)
        if ride:hasHorseSkill(HORSE_SKILL_MUTATE_FLY) then
          getglobal("ChickenEnergyFrame"):Show()
        end
      end
    elseif vehicle ~= nil then
    else
      RideHPBar_ShowOrHide(false)
      getglobal("ChickenEnergyFrame"):Hide()
    end
  else
    getglobal("PlayMainFrameFly"):Hide()
    getglobal("GongNengFrameRuleSetGNBtn"):Hide()
    getglobal("GongNengFramePluginLibBtn"):Hide()
    local sfFlag = MainPlayerAttrib:strengthFoodShowState()
    if 0 < sfFlag then
      if MainPlayerAttrib:useCompatibleStrength() then
        if IsInHomeLandMap and IsInHomeLandMap() then
          HpBarFrame_ShowStBar(false)
        elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HPBAR) then
          HpBarFrame_ShowStBar(false)
        else
          HpBarFrame_ShowStBar(true)
        end
        PlayerHungerBar_ShowOrHide(false)
      else
        if IsInHomeLandMap and IsInHomeLandMap() then
          PlayerHungerBar_ShowOrHide(false)
        elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HUNGER) then
          PlayerHungerBar_ShowOrHide(false)
        else
          PlayerHungerBar_ShowOrHide(true)
        end
        HpBarFrame_ShowStBar(false)
      end
    else
      HpBarFrame_ShowStBar(false)
      PlayerHungerBar_ShowOrHide(false)
    end
    if GetClientInfo():isMobile() then
      if 0 < mountType then
        if mountType ~= MOUNT_DRIVE then
          getglobal("PlayMainFrameSneak"):Hide()
          if mountType == 2 then
            getglobal("PlayMainFrameBed"):Show()
          else
            getglobal("PlayMainFrameRide"):Show()
          end
        end
      else
        getglobal("PlayMainFrameBed"):Hide()
        getglobal("PlayMainFrameRide"):Hide()
        if not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.SNEAK) or not CheckPlayerActionState(ENABLE_SNEAK) then
          getglobal("PlayMainFrameSneak"):Hide()
        else
          getglobal("PlayMainFrameSneak"):Show()
        end
      end
    end
    if ride ~= nil then
      if IsInHomeLandMap and IsInHomeLandMap() then
      else
        RideHPBar_ShowOrHide(true)
        PlayMain.RideHP:reset()
        PlayerHPBar_ShowOrHide(false)
        if ride:hasHorseSkill(HORSE_SKILL_MUTATE_FLY) then
          getglobal("ChickenEnergyFrame"):Show()
        end
      end
      HpBarFrame_ShowStBar(false)
      PlayerHungerBar_ShowOrHide(false)
    else
      RideHPBar_ShowOrHide(false)
      if IsInHomeLandMap and IsInHomeLandMap() then
        PlayerHPBar_ShowOrHide(false)
      elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HPBAR) then
        PlayerHPBar_ShowOrHide(false)
      else
        PlayerHPBar_ShowOrHide(true)
      end
      getglobal("ChickenEnergyFrame"):Hide()
    end
    local starbkg1 = getglobal("PlayerExpBarStarBkg1")
    if CurMainPlayer ~= nil and CurMainPlayer:isInSpectatorMode() then
      starbkg1:Hide()
      LevelExpBar_ShowOrHide(false)
    else
      starbkg1:Show()
      if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.OBJECT) then
        local gameRule = WorldMgr:getGameMakerManager()
        if gameRule and gameRule:isNoExpMode() then
          LevelExpBar_ShowOrHide(false)
        else
          LevelExpBar_ShowOrHide(true)
        end
      end
    end
    if CurWorld:isCreateRunMode() then
      starbkg1:SetTexUV("juese_xingxing03.png")
    elseif CurWorld:isExtremityMode() then
      starbkg1:SetTexUV("juese_xingxing02.png")
    elseif CurWorld:isFreeMode() then
      starbkg1:SetTexUV("juese_xingxing06.png")
    elseif CurWorld:isGameMakerRunMode() then
      starbkg1:SetTexUV("juese_xingxing04.png")
    elseif CurWorld:isSurviveMode() then
      starbkg1:SetTexUV("juese_xingxing05.png")
    elseif CurWorld:isCreativeMode() or CurWorld:isGameMakerMode() then
      starbkg1:Hide()
    end
  end
  if CurMainPlayer:getOPWay() == 1 or CurMainPlayer:getOPWay() == 3 then
    getglobal("PlayMainFrameRide"):Hide()
    getglobal("PlayMainFrameBed"):Hide()
    getglobal("PlayMainFrameSneak"):Hide()
  end
  GongNengFrame_OnBtnVisibleChange()
end

function SetAttriVal()
  if not CurMainPlayer then
    return
  end
  local lifeNum = CurMainPlayer:getLeftLifeNum()
  if 0 <= lifeNum then
    getglobal("PlayerHPBarLifeNum"):SetText(CurMainPlayer:getLeftLifeNum())
    if GetInst("MiniUIManager"):IsShown("HpBarFrameAutoGen") then
      GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):setHp(CurMainPlayer:getLeftLifeNum())
    end
  else
    if GetInst("MiniUIManager"):IsShown("HpBarFrameAutoGen") then
      GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):setHp(0)
    end
    getglobal("PlayerHPBarLifeNum"):SetText("")
  end
  CurPlayerExpVal = MainPlayerAttrib:getExp()
  local starNum = math.floor(CurPlayerExpVal / EXP_STAR_RATIO)
  if starNum < 1000 then
    getglobal("PlayerExpBarStarText"):SetText(starNum)
  else
    getglobal("PlayerExpBarStarText"):SetText("999+")
  end
  local expBarVal = (CurPlayerExpVal - starNum * EXP_STAR_RATIO) / EXP_STAR_RATIO
  getglobal("PlayerExpBarExp"):SetWidth(500 * expBarVal)
  SetRoleFrameStarNum(expBarVal, starNum)
  SetLevelBar(false)
end

function SetGVoiceBtnState()
  local isJoinRoom = GYouMeVoiceMgr:isJoinRoom()
  local YouMeVocieEnable = GetInst("GameVoiceManage") and GetInst("GameVoiceManage"):YouMeVocieCanEnable()
  if isAbroadEvn() then
    YouMeVocieEnable = GYouMeVoiceMgr:isJoinRoom() and GetChannelConfig():YouMeVocieEnable() and not RoomInteractiveData:IsSocialHallRoom()
  end
  if GYouMeVoiceMgr and isJoinRoom and YouMeVocieEnable then
    if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
      GetInst("TeamVocieManage"):TeamButtonInit()
      if isAbroadEvn() then
        getglobal("MicSwitchBtn"):Show()
        getglobal("SpeakerSwitchBtn"):Show()
      end
      local sid = "1003"
      standReportEvent(sid, "MINI_VOICE_CHAT", "MicButton", "view")
      standReportEvent(sid, "MINI_VOICE_CHAT", "SpeakerButton", "view")
    end
    if isAbroadEvn() then
      if GetIWorldConfig():getGameData("micswitch") == 0 then
        local ret = YouMeVoiceMgr:setMicrophoneMute(true)
        if ret == -2 then
          OnSetMicrophoneMute(YOUME_EVENT_LOCAL_MIC_OFF)
        end
      else
        local ret = YouMeVoiceMgr:setMicrophoneMute(false)
        if ret == -2 then
          OnSetMicrophoneMute(YOUME_EVENT_LOCAL_MIC_OFF)
        end
      end
      if GetIWorldConfig():getGameData("speakerswitch") == 0 then
        print("SetGVoiceBtnState \229\133\179\233\151\173\230\137\172\229\163\176\229\153\168")
        YouMeVoiceMgr:setSpeakerMute(true)
      else
        print("SetGVoiceBtnState \230\137\147\229\188\128\230\137\172\229\163\176\229\153\168")
        YouMeVoiceMgr:setSpeakerMute(false)
      end
    end
    if not AccountManager:getNoviceGuideState("gvoiceguide") then
      GVoiceGuideTime = 10
      if GetClientInfo():isPC() then
        getglobal("GVoiceGuideText"):SetText(GetS(3793))
      else
        getglobal("GVoiceGuideText"):SetText(GetS(3794))
      end
      getglobal("GVoiceGuide"):Show()
    end
  else
    getglobal("MicSwitchBtn"):Hide()
    getglobal("SpeakerSwitchBtn"):Hide()
  end
end

function HideUI2NewbieWorld()
  local lv = AccountManager:getCurGuideLevel()
  local step = AccountManager:getCurGuideStep()
  if CurWorld and CurWorld:getOWID() == NewbieWorldId then
    if lv == 1 and step == 23 then
      getglobal("PlayShortcut"):Show()
      getglobal("PlayMainFrameBackpack"):Show()
    else
      getglobal("PlayShortcut"):Hide()
      getglobal("PlayMainFrameBackpack"):Hide()
    end
  else
    getglobal("PlayShortcut"):Show()
    getglobal("PlayMainFrameBackpack"):Show()
  end
  getglobal("PlayerBuff"):Hide()
  if AccountManager:getCurNoviceGuideTask() < 17 then
    PlayerHPBar_ShowOrHide(false)
  elseif IsInHomeLandMap and IsInHomeLandMap() then
    PlayerHPBar_ShowOrHide(false)
  elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HPBAR) then
    PlayerHPBar_ShowOrHide(false)
  else
    PlayerHPBar_ShowOrHide(true)
  end
  LevelExpBar_ShowOrHide(false)
  HpBarFrame_ShowStBar(false)
  PlayerHungerBar_ShowOrHide(false)
  getglobal("PlayerOxygenBar"):Hide()
  getglobal("TaskTrackFrame"):Hide()
  getglobal("PlayMainFrameSneak"):Hide()
  getglobal("PlayMainFrameFly"):Hide()
  getglobal("PlayMainFrameRide"):Hide()
  getglobal("PlayMainFrameBed"):Hide()
  RideHPBar_ShowOrHide(false)
  getglobal("Compass"):Hide()
  getglobal("ArchiveGradeBtn"):Hide()
  getglobal("PlayAchievementBtn"):Hide()
  getglobal("AdventureNoteBtn"):Hide()
  getglobal("EditorBackBtn"):Hide()
  GongNengFrame_SetVipBtnForceHide(true)
  getglobal("AccRideCallBtn"):Hide()
  SetAccSummonBtnVisible(false)
  getglobal("MultiPlayerInfo"):Hide()
  getglobal("MultiChatBtn"):Hide()
  getglobal("MicSwitchBtn"):Hide()
  getglobal("SpeakerSwitchBtn"):Hide()
  getglobal("ReceiveVoiceBtn"):Hide()
  getglobal("GVoiceJoinRoomBtn"):Hide()
  getglobal("BattleBtn"):Hide()
  if GetClientInfo():isPC() then
    getglobal("PlayMainFrameGuideSkip"):Hide()
    getglobal("PlayMainFrameGuideSkipPc"):Show()
  else
    getglobal("PlayMainFrameGuideSkip"):Show()
    getglobal("PlayMainFrameGuideSkipPc"):Hide()
  end
  getglobal("PcGuideKeyTips"):Hide()
  getglobal("GongNengFrame"):Hide()
end

function PlayMainFrameUIShow()
  if isEducationalVersion then
    getglobal("GongNengFrameMenuArrow"):Hide()
  end
  if not ClientCurGame then
    return
  end
  if ClientCurGame.showOperateUI then
    ClientCurGame:showOperateUI(true)
  end
  if CurMainPlayer then
    local itemId = CurMainPlayer:getCurToolID()
    if itemId == ITEM_COLORED_GUN or itemId == ITEM_COLORED_EGG or itemId == ITEM_COLORED_EGG_SMALL then
    elseif CurWorld and CurWorld:isGodMode() and IsDyeableBlockLua(itemId) then
    else
      getglobal("ColoreSelectedFrame"):Hide()
      getglobal("GunMagazine"):Hide()
      GetInst("UgcMsgHandler"):GetToolsBar():dispatcher(SceneEditorUIDef.common.hide_autoaiming)
    end
  end
  getglobal("VoiceTipsFrame"):Hide()
  getglobal("PlayMainFrameFlyDown"):Hide()
  getglobal("PlayMainFrameFlyUp"):Hide()
  getglobal("TeamMicSwitchBtn"):Hide()
  getglobal("TeamSpeakerSwitchBtn"):Hide()
  if CurWorld and (CurWorld:getOWID() == NewbieWorldId or CurWorld:getOWID() == NewbieWorldId2) then
    HideUI2NewbieWorld()
    StatisticsTools:send(true, true)
  else
    getglobal("PlayMainFrameGuideSkip"):Hide()
    getglobal("PlayMainFrameGuideSkipPc"):Hide()
    if IsInHomeLandMap() then
      getglobal("PlayerBuff"):SetPoint("topleft", "PlayMainFrame", "topleft", 27, 103)
    else
      getglobal("PlayerBuff"):SetPoint("topleft", "PlayMainFrame", "topleft", 27, 72)
    end
    if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.BUFF) then
      getglobal("PlayerBuff"):Show()
    end
    if IsInHomeLandMap and IsInHomeLandMap() then
      PixelMapInterface:HideCompass()
      if HideChangeViewBtn then
        HideChangeViewBtn()
      end
    elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
      PixelMapInterface:HideCompass()
      if HideChangeViewBtn then
        HideChangeViewBtn()
      end
    else
      PixelMapInterface:ShowCompass()
      if ShowChangeViewBtn then
        ShowChangeViewBtn()
      end
    end
    if CurMainPlayer ~= nil and CurMainPlayer:isInSpectatorMode() then
      getglobal("PlayShortcut"):Hide()
      getglobal("PlayMainFrameBackpack"):Hide()
    elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.OBJECT) then
      getglobal("PlayShortcut"):Hide()
      getglobal("PlayMainFrameBackpack"):Hide()
    elseif not IsUGCEditing() then
      getglobal("PlayShortcut"):Show()
      getglobal("PlayMainFrameBackpack"):Show()
    end
    getglobal("GongNengFrameStoreGNBtn"):Show()
    if isAbroadEvn() then
      if getkv("Lobby_ReqConfig") or GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() then
        getglobal("GongNengFrameActivityGNBtn"):Show()
      else
        getglobal("GongNengFrameActivityGNBtn"):Hide()
      end
    else
      getglobal("GongNengFrameActivityGNBtn"):Show()
    end
    getglobal("GongNengFrameFriendBtn"):Show()
    UpdatePaintChangeBtn()
    if IsOpenTrack then
      local curTrack = AchievementMgr:getCurTrackID()
      if 0 < curTrack then
        AchievementMgr:setCurTrackID(curTrack)
      else
        local curMainTaskId = GetCurMainTaskId()
        AchievementMgr:setCurTrackID(curMainTaskId)
      end
      UpdateTaskTrackFrame()
    else
      getglobal("TaskTrackFrame"):Hide()
    end
    SetMainUIState()
    getglobal("MicSwitchBtn"):Hide()
    getglobal("SpeakerSwitchBtn"):Hide()
    getglobal("GVoiceJoinRoomBtn"):Hide()
    if AccountManager:getMultiPlayer() ~= 0 then
      if IsInHomeLandMap and IsInHomeLandMap() then
        InteractiveBtn_ShowOrHide(false)
        getglobal("MultiChatBtn"):Hide()
        GetInst("MiniUIManager"):CloseUI("chat_viewAutoGen")
      elseif RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
        InteractiveBtn_ShowOrHide(false)
        getglobal("MultiChatBtn"):Hide()
        GetInst("MiniUIManager"):CloseUI("chat_viewAutoGen")
      else
        if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.INVITE) then
          InteractiveBtn_ShowOrHide(true)
        else
          InteractiveBtn_ShowOrHide(false)
        end
        if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.CHAT) then
          getglobal("MultiChatBtn"):Show()
        else
          getglobal("MultiChatBtn"):Hide()
        end
      end
      if PlayAchievementBtnCanShow() then
        getglobal("PlayAchievementBtn"):Show()
      else
        getglobal("PlayAchievementBtn"):Hide()
      end
      getglobal("ArchiveGradeBtn"):Hide()
      getglobal("ArchiveGradeFinishBtn"):Hide()
      if PlayAdventureNoteBtnCanShow() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
        getglobal("AdventureNoteBtn"):Show()
      else
        getglobal("AdventureNoteBtn"):Hide()
      end
      if IsInHomeLandMap and IsInHomeLandMap() then
      elseif isAbroadEvn() and GYouMeVoiceMgr and GYouMeVoiceMgr:isInit() and not GYouMeVoiceMgr:isJoinRoom() and GetChannelConfig():YouMeVocieEnable() and not RoomInteractiveData:IsSocialHallRoom() then
        if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
          getglobal("GVoiceJoinRoomBtn"):Show()
        end
      elseif isAbroadEvn() and GYouMeVoiceMgr and GYouMeVoiceMgr:isJoinRoom() and not RoomInteractiveData:IsSocialHallRoom() then
        if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
          getglobal("MicSwitchBtn"):Show()
          getglobal("SpeakerSwitchBtn"):Show()
          standReportEvent("1003", "MINI_VOICE_CHAT", "MicButton", "view")
          standReportEvent("1003", "MINI_VOICE_CHAT", "SpeakerButton", "view")
        end
      elseif GYouMeVoiceMgr and GYouMeVoiceMgr:isInit() and not GYouMeVoiceMgr:isJoinRoom() and GetInst("GameVoiceManage") and GetInst("GameVoiceManage"):CheckAutoOpenVoice() then
        if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
          getglobal("GVoiceJoinRoomBtn"):Show()
          if not GVoiceJoinRoomBtnShown then
            standReportEvent("1003", "MINI_VOICE_CHAT", "VoicechatButton", "view")
            GVoiceJoinRoomBtnShown = true
          end
        end
      elseif GYouMeVoiceMgr and GYouMeVoiceMgr:isJoinRoom() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
        GetInst("TeamVocieManage"):TeamButtonInit()
      end
    else
      InteractiveBtn_ShowOrHide(false)
      getglobal("MultiPlayerInfo"):Hide()
      if IsInHomeLandMap and IsInHomeLandMap() then
        getglobal("MultiChatBtn"):Hide()
      elseif RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
        InteractiveBtn_ShowOrHide(false)
        getglobal("MultiChatBtn"):Hide()
        GetInst("MiniUIManager"):CloseUI("chat_viewAutoGen")
      elseif not ifNetworkStateOK() then
        getglobal("MultiChatBtn"):Hide()
      elseif UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.CHAT) then
        getglobal("MultiChatBtn"):Show()
      else
        getglobal("MultiChatBtn"):Hide()
      end
      getglobal("ReceiveVoiceBtn"):Hide()
      if PlayAchievementBtnCanShow() then
        getglobal("PlayAchievementBtn"):Show()
      else
        getglobal("PlayAchievementBtn"):Hide()
      end
      if PlayAdventureNoteBtnCanShow() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
        getglobal("AdventureNoteBtn"):Show()
      else
        getglobal("AdventureNoteBtn"):Hide()
      end
      getglobal("GVoiceJoinRoomBtn"):Hide()
    end
    if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
      getglobal("AccRideCallBtn"):SetPoint("bottomright", "PlayMainFrame", "bottomright", -9, -246)
    end
    if HasAnyRideOrPet() and not isEducationalVersion and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
      getglobal("AccRideCallBtn"):Show()
    else
      getglobal("AccRideCallBtn"):Hide()
    end
    if GetClientInfo():isMobile() then
      if CurMainPlayer:isFlying() then
        if getglobal("AccRideCallBtn"):IsShown() then
          getglobal("AccRideCallBtn"):Hide()
        end
      elseif not getglobal("AccRideCallBtn"):IsShown() and not isEducationalVersion and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
        if isAbroadEvn() then
          if IsNeedShowAccRideCallBtn() then
            getglobal("AccRideCallBtn"):Show()
          end
        else
          getglobal("AccRideCallBtn"):Show()
        end
      end
    end
    if getglobal("AccRideCallBtn"):IsShown() then
      getglobal("AccRideChangeBtn"):SetPoint("right", "AccRideCallBtn", "left", -3, 0)
    else
      getglobal("AccRideChangeBtn"):SetPoint("center", "AccRideCallBtn", "center", 0, 0)
    end
    local skinId = GetMyInMapCurSkinId()
    local skinDef = RoleSkinCsv:get(skinId)
    if skinDef and 0 < skinDef.ChangeType and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
      SetAccRideChangeBtnVisible(true)
      local t = getkv("first_use_change_skin") or {}
      local showEffect = true
      for i = 1, #t do
        if t[i] == skinId then
          showEffect = false
        end
      end
      if showEffect then
        getglobal("AccRideChangeBtnEffect"):SetUVAnimation(100, true)
        table.insert(t, skinId)
        setkv("first_use_change_skin", t)
      else
        getglobal("AccRideChangeBtnEffect"):Hide()
      end
    else
      SetAccRideChangeBtnVisible(false)
    end
    if skinDef and skinDef.SummonID and skinDef.SummonID ~= "" and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
      SetAccSummonBtnVisible(true)
      standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "GameOpenSummon", "view", {standby1 = skinId})
    else
      SetAccSummonBtnVisible(false)
    end
    if getglobal("AccRideChangeBtn"):IsShown() then
      getglobal("AccSummonBtn"):SetPoint("right", "AccRideChangeBtn", "left", -3, 0)
    elseif getglobal("AccRideCallBtn"):IsShown() then
      getglobal("AccSummonBtn"):SetPoint("right", "AccRideCallBtn", "left", -3, 0)
    else
      getglobal("AccSummonBtn"):SetPoint("center", "AccRideCallBtn", "center", 0, 0)
    end
    if CurMainPlayer and CurMainPlayer:isShapeShift() and GetClientInfo():isMobile() and needShowRideAttackBtn(skinId) then
      getglobal("AccRideAttackBtn"):Show()
      getglobal("AccRideAttackLeftBtn"):Show()
    else
      getglobal("AccRideAttackBtn"):Hide()
      getglobal("AccRideAttackLeftBtn"):Hide()
    end
    SetAttriVal()
    if IsInHomeLandMap and IsInHomeLandMap() then
      ShowHomeMainUI()
      HomeLandGuideTaskCall("ShowUi", true)
      getglobal("GongNengFrame"):Hide()
    elseif GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
      getglobal("GongNengFrame"):Hide()
    else
      getglobal("GongNengFrame"):Show()
    end
    UpdatePlaymainForIosReview()
    SwitchGongNengFrameMenu(false)
    getglobal("BattleBtn"):Hide()
    getglobal("BattlePrepareFrame"):Hide()
    if CurWorld and CurWorld:isGameMakerRunMode() then
      local showIntrosOrSelect = false
      if ClientCurGame:getGameStage() <= CGAME_STAGE_RUN then
        local newPlayerFlag = true
        if CurMainPlayer and CurMainPlayer.isNewPlayer then
          newPlayerFlag = CurMainPlayer:isNewPlayer()
        end
        local needShowIntro, needShowTeams = false, false
        local makermgr = WorldMgr:getGameMakerManager()
        if newPlayerFlag and makermgr and makermgr.getNeedShowPrepareFrame then
          needShowIntro = makermgr:getNeedShowPrepareFrame(1)
          needShowTeams = makermgr:getNeedShowPrepareFrame(2)
        end
        if needShowIntro then
          makermgr:setCustomGameStage(CGAME_STAGE_SHOWINTROS)
          showIntrosOrSelect = true
        elseif needShowTeams then
          makermgr:setCustomGameStage(CGAME_STAGE_SELECTTEAM)
          showIntrosOrSelect = true
        end
      end
      if not showIntrosOrSelect then
        if ClientCurGame:getGameStage() < CGAME_STAGE_RUN and AccountManager:getMultiPlayer() ~= 0 then
          getglobal("BattlePrepareFrame"):Show()
        elseif IsShowBattleBtn() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.SCORE) then
          getglobal("BattleBtn"):Show()
          SetBattleBtn()
        end
      end
    end
    if GetClientInfo():isPC() and not AccountManager:getNoviceGuideState("guidekey") and not isEducationalVersion then
      getglobal("PcGuideKeyTips"):Show()
    else
      getglobal("PcGuideKeyTips"):Hide()
    end
    if isAbroadEvn() and RentPermitCtrl and RentPermitCtrl.rentRoomInfo and RentPermitCtrl.rentRoomInfo.isCloudArchive then
      getglobal("OpenGame"):Hide()
      getglobal("BattlePrepareFrameStartGame"):Hide()
    elseif NeedOpenMakerRunGame then
      getglobal("OpenGame"):Show()
    end
    SpectatorModeChange()
    local uin = AccountManager:getUin()
    if getkv("BackPackPaint_Onlick" .. uin) then
      getglobal("PlayMainFrameBackpackRedTag"):Hide()
    else
      getglobal("PlayMainFrameBackpackRedTag"):Show()
    end
  end
  if GetClientInfo():isPC() then
    getglobal("PlayMainFrameFly"):Hide()
    getglobal("PlayMainFrameRide"):Hide()
    getglobal("PlayMainFrameBed"):Hide()
    local ride = CurMainPlayer:getRidingHorse()
    if ride ~= nil then
      getglobal("PlayMainFrameRide"):Show()
    end
    if CurMainPlayer.isRestInBed and CurMainPlayer:isRestInBed() then
      getglobal("PlayMainFrameBed"):Show()
    end
  end
  if CurMainPlayer:getMountType() == MOUNT_DRIVE then
    setVehicleUI(true)
  else
    setVehicleUI(false)
  end
  if CurWorld and CurWorld:isGameMakerToolMode() and GetInst("UIManager"):GetCtrl("ToolModeFrame") then
    print("PlayMainFrameUIShow:XXX:")
    GetInst("UIManager"):GetCtrl("ToolModeFrame"):Refresh()
  end
  if isEducationalVersion then
    getglobal("AccRideCallBtn"):Hide()
  end
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    getglobal("AccRideCallBtn"):Hide()
    SetAccRideChangeBtnVisible(false)
    SetAccSummonBtnVisible(false)
    PlayerHPBar_ShowOrHide(false)
    PlayerHungerBar_ShowOrHide(false)
    if not GetInst("MiniUIManager"):GetCtrl("clubMain").SwicthBack then
      getglobal("PlayShortcut"):Hide()
      getglobal("PlayMainFrameBackpack"):Hide()
      getglobal("PlayerExpBarStar"):Hide()
      getglobal("PlayerExpBar"):Hide()
      getglobal("PhraseLibraryFrameUnFold"):Hide()
    end
    LevelExpBar_ShowOrHide(false)
  end
  if UGCModeMgr and UGCModeMgr:IsRunning() and getglobal("EditorBackBtn") then
    if (CanChangeGameMode() or _isTempMap) and not isInTeam then
      getglobal("EditorBackBtn"):Show()
      local edge = UIFrameMgr:GetScreenEdge()
      local scaleX = UIFrameMgr:GetScreenScaleX()
      if scaleX == 0 then
        scaleX = 1
      end
      local x = 50 - edge / scaleX
      getglobal("EditorBackBtn"):SetPoint("bottomleft", "PlayMainFrame", "bottomleft", x, -35)
    else
      getglobal("EditorBackBtn"):Hide()
    end
  else
    getglobal("EditorBackBtn"):Hide()
  end
  ShowChangeColorBtn()
  GetInst("MiniClubInterface"):SetIsMiniClub(false)
  GetInst("HideUnmoderatedTextManger"):initData()
  if GetInst("ShareArchiveInterface").StartTryPlayTime then
    GetInst("ShareArchiveInterface"):StartTryPlayTime()
  end
  GetInst("MiniUIManager"):ShowUI("ToolsBarAutoGen")
  if GetInst("UgcMsgHandler"):GetToolsBar() then
    GetInst("UgcMsgHandler"):GetToolsBar():dispatcher(SceneEditorUIDef.common.show_autoaiming)
  end
  RoleSkin_Helper:SetRoleSkinGeniusBuff()
  UpdateMainFucBtn(0)
end

function UpdatePlaymainForIosReview()
  if IsInIosSpecialReview() then
    getglobal("GongNengFrameFriendBtn"):Hide()
    InteractiveBtn_ShowOrHide(false)
    getglobal("GongNengFrameStoreGNBtn"):Hide()
    getglobal("GongNengFrameActivityGNBtn"):Hide()
    getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):Hide()
  end
end

function GuideKey_Finish()
  getglobal("PcGuideKeyTips"):Hide()
end

function IsShowBattleBtn()
  if not CurWorld then
    return false
  end
  local optionId = 0
  local val = 0
  optionId, val = CurWorld:getRuleOptionID(30, optionId, val)
  if val == 1 then
    return true
  else
    return false
  end
end

function PlayMainFrameUIHide()
  getglobal("PlayShortcut"):Hide()
  getglobal("PlayerBuff"):Hide()
  PlayerHPBar_ShowOrHide(false)
  HpBarFrame_ShowStBar(false)
  LevelExpBar_ShowOrHide(false)
  PlayerHungerBar_ShowOrHide(false)
  getglobal("TaskTrackFrame"):Hide()
  getglobal("PlayMainFrameSneak"):Hide()
  getglobal("PlayMainFrameFly"):Hide()
  getglobal("PlayMainFrameRide"):Hide()
  getglobal("PlayMainFrameBed"):Hide()
  RideHPBar_ShowOrHide(false)
  getglobal("Compass"):Hide()
  getglobal("ArchiveGradeFinishBtn"):Hide()
  getglobal("ArchiveGradeBtn"):Hide()
  getglobal("PlayAchievementBtn"):Hide()
  getglobal("AdventureNoteBtn"):Hide()
  getglobal("EditorBackBtn"):Hide()
  if friendservice.enabled then
    getglobal("GongNengFrameFriendBtn"):Hide()
  else
    InteractiveBtn_ShowOrHide(false)
  end
  getglobal("AccRideCallBtn"):Hide()
  SetAccSummonBtnVisible(false)
  getglobal("MultiPlayerInfo"):Hide()
  getglobal("MultiChatBtn"):Hide()
  getglobal("MicSwitchBtn"):Hide()
  getglobal("SpeakerSwitchBtn"):Hide()
  getglobal("GVoiceJoinRoomBtn"):Hide()
  getglobal("ReceiveVoiceBtn"):Hide()
  getglobal("PlayMainFrameBackpack"):Hide()
  getglobal("BattleBtn"):Hide()
  getglobal("RocketUIFrame"):Hide()
  getglobal("EncryptFrame"):Hide()
  SetAccRideChangeBtnVisible(false)
  getglobal("AccRideAttackBtn"):Hide()
  getglobal("AccRideAttackLeftBtn"):Hide()
  getglobal("GongNengFrameDeveloperStoreBtn"):Hide()
  getglobal("PaintChangeFrame"):Hide()
  GetInst("MiniUIManager"):HideUI("ToolsBarAutoGen")
  HideUseEmitterUI()
end

gPassPortEndTime = -2
gPassPortLastTime = 0

function PlayMainFrame_OnShow()
  print("PlayMainFrame_OnShow:")
  threadpool:work(function()
    GetInst("LuaRequireMgr"):MapLoadingRequire()
  end)
  local WMCtrl = GetInst("UIManager"):GetCtrl("WaterMark")
  if WMCtrl and WMCtrl.UpdateGameTypeStr then
    WMCtrl:UpdateGameTypeStr()
  end
  gPassPortEndTime = -2
  GVoiceJoinRoomBtnShown = false
  if CurWorld then
    print("function PlayMainFrame_OnShow isAbroadEvn()", isAbroadEvn())
    if isAbroadEvn() then
      getglobal("TeamSpeakerSwitchBtn"):Hide()
      getglobal("TeamMicSwitchBtn"):Hide()
      print("function PlayMainFrame_OnShow RoomInteractiveData:IsSocialHallRoom()()", RoomInteractiveData:IsSocialHallRoom(), YouMeVoiceMgr:isJoinRoom())
      if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() and YouMeVoiceMgr:isJoinRoom() then
        getglobal("TeamSpeakerSwitchBtn"):Show()
        getglobal("TeamMicSwitchBtn"):Show()
      end
      local owid = CurWorld:getOWID()
      if owid then
        setkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.LAST_PLAY_TIME .. tostring(owid), os.time())
        setkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.PLAY_TIME_CHECK_POINT_TIME .. tostring(owid), os.time())
        if GetInst("NewMapCommonControl") then
          GetInst("NewMapCommonControl"):StartAddupPlayTime(owid)
        end
      end
    end
    if NewbieWorldId2 == CurWorld:getOWID() then
      if ClientCurGame.showOperateUI then
        ClientCurGame:showOperateUI(true)
      end
      if getkv(AccountManager:getUin() .. "_finishNewGuide") ~= 1 and not IsSkipFromGuideOrFirstMap and not isEducationalVersion then
        GetInst("UIManager"):Open("RookieGuide")
        GetInst("UIManager"):GetCtrl("RookieGuide"):showType({type = 4})
        if ClientCurGame and not ClientCurGame:isOperateUI() then
          ClientCurGame:setOperateUI(true)
        end
      end
      getglobal("BattlePrepareFrame"):Hide()
    end
    if not CurWorld:isSurviveMode() or CurWorld:isFreeMode() then
      getglobal("PlayMainFrameBackpackNormal"):SetTexUV("icon_backpack")
      getglobal("PlayMainFrameBackpackPushed"):SetTexUV("icon_backpack")
    else
      getglobal("PlayMainFrameBackpackNormal"):SetTexUV("icon_robot")
      getglobal("PlayMainFrameBackpackPushed"):SetTexUV("icon_robot")
    end
  end
  EnterGameEventReport()
  SandboxLua.eventDispatcher:Emit(nil, "MiniBase_GameLaunchFinish", MNSandbox.SandboxContext():SetData_Number("code", 0))
  local sceneID = ""
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    sceneID = "1003"
  else
    sceneID = "1001"
  end
  standReportEvent(sceneID, "MINI_SOUND_Illusion", "-", "view")
  threadpool:work(function()
    local reviveAdPositionId, authorUin, mapId = GetInst("DeathFrameManager"):GetReviveAdPositionId()
    if reviveAdPositionId == 105 then
      if ad_data_new.allSenceIdList then
        ad_data_new.getAdInfoBySence(ad_data_new.allSenceIdList.developerMap)
      end
    elseif ad_data_new.allSenceIdList then
      ad_data_new.getAdInfoBySence(ad_data_new.allSenceIdList.map)
    end
  end)
  ShopInit()
  NeedOpenMakerRunGame = false
  getglobal("OpenGame"):Hide()
  getglobal("RocketUIFrame"):Hide()
  PlayMainFrameUIShow()
  InitScreenEffect()
  if GetClientInfo():isMobile() == false then
    getglobal("PlayMainFrameSneak"):Hide()
  else
    local st = getglobal("SetSightingTelescopeBtn")
    if CurMainPlayer:hasSightingTelescope() then
      st:Show()
    else
      st:Hide()
    end
  end
  getglobal("BattleCountDownFrame"):Hide()
  getglobal("GasInfo"):Hide()
  KillInfoFrame_InitProfile()
  if AccountManager:getMultiPlayer() ~= 0 then
    SetAllForbidSpeakerBtnStatus()
  end
  AccountGameModeClass:UpGameModeUI()
  getglobal("PlayMainFramePassPortCountDownFrame"):Hide()
  getglobal("CSStateNoticeFrame"):Hide()
  if IsUIFrameShown("MiniWorksFrame") then
    getglobal("MiniWorksFrame"):Hide()
  end
  if IsUIFrameShown("LobbyFrame") then
    getglobal("LobbyFrame"):Hide()
  end
  if GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):InitUI()
  end
  if GetInst("MiniClubPlayerManager") and GetInst("MiniClubPlayerManager"):IsOpen() then
    GetInst("MiniClubPlayerManager"):OpenUI()
  end
  if GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):OnEnterGame()
  end
  if GetInst("CloudPortalInterface") then
    GetInst("CloudPortalInterface"):OnEnterGame()
  end
  if GetInst("MatchPartyInterface") then
    GetInst("MatchPartyInterface"):ShowReMatchBtn()
  end
  RoomUIFrame_SetChatBubbleSwitchState()
  ReqMobileDataPackageState()
  ShowToActivityFrame()
  if GetInst("BestPartnerManager") then
    GetInst("BestPartnerManager"):InGameReport()
  end
  if GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):HideTip()
  end
  Update_MusicItem_select()
  GetInst("UGCCommon"):UIEnterWorldShowEx()
  if isAbroadEvn() and Universe_PlayMainFrame_OnShow then
    Universe_PlayMainFrame_OnShow()
  end
end

function ReqMobileDataPackageState()
  if IsInHomeLandMap and IsInHomeLandMap() then
    return
  end
  if MobileTipsShowed then
    return
  end
  MobileTipsShowed = true
  if get_game_env() ~= 1 and GetClientInfo():getNetworkState() ~= 2 then
    return
  end
  local uin_ = AccountManager:getUin() or get_default_uin()
  local sign_, s2t_, pure_s2t_ = get_login_sign()
  local time_ = os.time()
  local auth_ = gFunc_getmd5(time_ .. sign_ .. uin_)
  local default_param = {
    uin = uin_,
    auth = auth_,
    time = time_,
    s2t = pure_s2t_
  }
  local url = ""
  if get_game_env() == 1 then
    url = "https://h5.miniworldplus.com/api/traffic/user/getStatus?"
  else
    url = "https://actapi.mini1.cn/api/flow/user/getStatus?"
  end
  for k, v in pairs(default_param) do
    if k ~= "uin" then
      url = url .. "&" .. k .. "=" .. v
    else
      url = url .. k .. "=" .. v
    end
  end
  url = url .. s2t_
  
  local function _callback(retstr)
    local ret = JSON:decode(retstr)
    if ret and ret.code == 200 and ret.data == 0 then
      CheckMobileDataPackageState()
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, _callback)
end

function CheckMobileDataPackageState()
  local uid = AccountManager:getUin() or ""
  if ns_version and ns_version.mobile_data_package.open == 1 and check_apiid_ver_conditions(ns_version.mobile_data_package) then
    if ns_version.mobile_data_package.clear_record == 1 then
      setkv("mobile_data_day_" .. uid, nil)
      setkv("mobile_data_total_" .. uid, 0)
    end
    local total = getkv("mobile_data_total_" .. uid) or 0
    if total < ns_version.mobile_data_package.total_show_limit then
      local lastTime, curTime, count
      local isNextDay = false
      if getkv("mobile_data_day_" .. uid) then
        lastTime = os.date("%Y.%m.%d", getkv("mobile_data_day_" .. uid).time):split(".")
        count = getkv("mobile_data_day_" .. uid).count
      else
        lastTime = {
          "0",
          "0",
          "0"
        }
        count = 0
      end
      local curTime = os.date("%Y.%m.%d", AccountManager:getSvrTime()):split(".")
      for i = #curTime, 1, -1 do
        if lastTime[i] ~= curTime[i] then
          isNextDay = true
          count = 0
          break
        end
      end
      if isNextDay then
        local param = {}
        param.time = AccountManager:getSvrTime()
        param.count = 1
        setkv("mobile_data_day_" .. uid, param)
      else
        if 2 <= count and count - 2 < ns_version.mobile_data_package.day_show_limit then
          MobileDataPackageShowTips()
          total = total + 1
          setkv("mobile_data_total_" .. uid, total)
        end
        local param = {}
        param.time = AccountManager:getSvrTime()
        param.count = count + 1
        setkv("mobile_data_day_" .. uid, param)
      end
    end
  end
end

function MobileDataPackageShowTips()
  local sceneID = "1003"
  local mapId = G_GetFromMapid()
  local uid = AccountManager:getUin()
  standReportEvent(sceneID, "MINI_DATAPACKAGE_TOP_1", "-", "view")
  standReportEvent(sceneID, "MINI_DATAPACKAGE_TOP_1", "ClickButton", "view")
  GetInst("MiniUIManager"):OpenUI("CommonTips", "miniui/miniworld/CommonTips", "CommonTipsAutoGen", {
    titleText = GetS(7000001),
    btnText = GetS(7000002),
    cb = function()
      standReportEvent(sceneID, "MINI_DATAPACKAGE_TOP_1", "ClickButton", "click", {
        cid = tostring(mapId),
        uid = tostring(uid)
      })
      g_jump_ui_switch[1004]()
    end,
    time = 5
  })
end

function EnterGameEventReport()
  if not isAbroadEvn() then
    local standby3 = GetInst("GameVoiceManage") and GetInst("GameVoiceManage"):GetGameVocieType()
    local standby4 = GetInst("TeamVocieManage"):GeTeamId()
  end
  if CurWorld then
    local cid = "0"
    local stanby1_1, stanby1_2, stanby1_3 = "", "", ""
    if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
      if AccountManager:getMultiPlayer() == 0 then
        stanby1_2 = 1
      elseif IsArchiveMapCollaborationMode() then
        stanby1_2 = 3
      else
        stanby1_2 = 2
      end
      local worldInfo = AccountManager:findWorldDesc(CurWorld:getOWID())
      if worldInfo then
        if 1 < worldInfo.realowneruin and worldInfo.owneruin ~= worldInfo.realowneruin then
          cid = worldInfo.fromowid
          stanby1_1 = 2
        elseif worldInfo.worldid then
          cid = worldInfo.worldid
          stanby1_1 = 1
        end
        if worldInfo.worldtype then
          if worldInfo.worldtype == 0 then
            stanby1_3 = 1
          elseif worldInfo.worldtype == 1 then
            stanby1_3 = 2
          else
            stanby1_3 = 3
          end
        end
      end
      local reportb = {
        cid = tostring(cid),
        standby1 = stanby1_1 .. stanby1_2 .. stanby1_3,
        standby3 = standby3,
        standby4 = standby4
      }
      standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "-", "view", reportb)
      standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "MoreTelescopicBar", "view")
    elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      if DeveloperFromOwid then
        cid = DeveloperFromOwid
      elseif standReportGameExitParam and DeveloperFromOwid.cid then
        cid = DeveloperFromOwid.cid
      end
      local reportb = {
        cid = tostring(cid),
        standby1 = "11",
        standby3 = standby3,
        standby4 = standby4
      }
      standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "-", "view", reportb)
      standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "-", "view", reportb)
    else
      local roomDesc = AccountManager:getCurHostRoom()
      if roomDesc then
        if roomDesc.fromowid and 0 < roomDesc.fromowid then
          cid = tostring(roomDesc.fromowid)
        elseif roomDesc.owid and 0 < roomDesc.owid then
          cid = tostring(roomDesc.owid)
        elseif roomDesc.wid and 0 < roomDesc.wid then
          cid = tostring(roomDesc.wid)
        elseif roomDesc.map_type then
          cid = roomDesc.map_type
        end
        if roomDesc.connect_mode then
          stanby1_1 = roomDesc.connect_mode + 1
        end
        if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
          stanby1_2 = 4
        elseif roomDesc.extraData then
          local t_extra = JSON:decode(roomDesc.extraData)
          if t_extra and t_extra.platform then
            if t_extra.platform == 1 then
              stanby1_2 = 3
            else
              stanby1_2 = 2
            end
          end
        end
      end
      local reportb = {
        cid = tostring(cid),
        standby1 = stanby1_1 .. stanby1_2,
        standby3 = standby3,
        standby4 = standby4
      }
      standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "-", "view", reportb)
      standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "-", "view", reportb)
    end
  end
end

function PlayMainFrame_OnHide()
  if SwapBlinkBtnName ~= nil then
    local blinkTexture = getglobal(SwapBlinkBtnName .. "Check")
    if blinkTexture:IsShown() then
      blinkTexture:Hide()
    end
    SwapBlinkBtnName = nil
  end
  BattleCoundBlinkingTime = 0
  GetInst("UIManager"):Close("ToolModeFrame")
  GetInst("UIManager"):Close("ToolObjLib")
  GetInst("UIManager"):Close("VehicleDriveMode")
  getglobal("CSStateNoticeFrame"):Hide()
  ClosePreStartGameFrame()
  PlayMain.HP:reset()
  PlayMain.Strength:reset()
  PlayMain.RideHP:reset()
  PlayerHungerBar_ShowOrHide(false)
  PlayerHPBar_ShowOrHide(false)
  HpBarFrame_ShowStBar(false)
  if altmanMusicTimer then
    threadpool:kick(altmanMusicTimer)
  end
  isPlayingAtlmanMusic = false
  if getglobal("RoomMatchBtn") then
    getglobal("RoomMatchBtn"):Hide()
  end
  GetInst("MiniUIManager"):HideUI("chat_viewAutoGen")
  PixelMapInterface:HideCompass()
  GetInst("MiniUIManager"):CloseUI("thermometerFrameAutoGen")
  GetInst("MiniUIManager"):CloseUI("digproFrameAutoGen")
  GetInst("MiniUIManager"):CloseUI("QQMusicPlayerAutoGen", true)
  UnRegisterAllTipsSchedulerEvents()
  GetInst("MiniUIManager"):CloseUI("MusicOpCompAutoGen")
  if isAbroadEvn() and Universe_PlayMainFrame_OnHide then
    Universe_PlayMainFrame_OnHide()
  end
end

function SetBattleBtn()
  local teamNum = TeamSetterCtrl:getTeamsNum()
  if teamNum == 0 then
    teamNum = 1
  end
  local teamId = CurMainPlayer:getTeam()
  if teamId == 0 then
    teamNum = 1
  end
  local teamIndex = TeamSetterCtrl:getIndexByTeamId(teamId)
  getglobal("BattleBtnMyTeamBkg"):Hide()
  local myTeamScoreName
  for i = 1, Team_Max_Num do
    local score = getglobal("BattleBtnScore" .. i)
    if i <= teamNum then
      score:Show()
      if i == teamIndex then
        myTeamScoreName = score:GetName()
      end
    else
      score:Hide()
    end
    local colon
    if i ~= 6 then
      colon = getglobal("BattleBtnColon" .. i)
    end
    if colon ~= nil then
      if i <= teamNum - 1 then
        colon:Show()
      else
        colon:Hide()
      end
    end
  end
  local width = 102 + (teamNum - 1) * 80
  getglobal("BattleBtn"):SetWidth(width)
  if teamId == 0 then
    myTeamScoreName = getglobal("BattleBtnScore1"):GetName()
  end
  if myTeamScoreName then
    getglobal("BattleBtnMyTeamBkg"):SetPoint("Center", myTeamScoreName, "Center", 0, -22)
    getglobal("BattleBtnMyTeamBkg"):Show()
    getglobal("BattleBtnMyTeamBkg1"):SetPoint("Center", myTeamScoreName, "Center", 0, 20)
    getglobal("BattleBtnMyTeamBkg1"):Show()
  end
end

function OnChangeTeam()
  Log("OnChangeTeam")
  getglobal("BattleBtnMyTeamBkg"):Hide()
  local myTeamScoreName
  local teamId = CurMainPlayer:getTeam()
  local teamIndex = TeamSetterCtrl:getIndexByTeamId(teamId)
  for i = 1, Team_Max_Num do
    local score = getglobal("BattleBtnScore" .. i)
    if i == teamIndex then
      myTeamScoreName = score:GetName()
    end
  end
  if teamId == 0 then
    myTeamScoreName = getglobal("BattleBtnScore1"):GetName()
  end
  if myTeamScoreName then
    getglobal("BattleBtnMyTeamBkg"):SetPoint("Center", myTeamScoreName, "Center", 0, -22)
    getglobal("BattleBtnMyTeamBkg"):Show()
    getglobal("BattleBtnMyTeamBkg1"):SetPoint("Center", myTeamScoreName, "Center", 0, 20)
    getglobal("BattleBtnMyTeamBkg1"):Show()
  end
  if not GetInst("TeamVocieManage"):isInTeamVocieRoom() and GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):DealChangeTeam()
  end
end

function BattleCountDownFrame_OnUpdate()
  if getglobal("BattleCountDownFrame"):IsShown() then
    local alpha = getglobal("BattleCountDownFrameIcon"):GetBlendAlpha() - 0.04
    if alpha < 0 then
      getglobal("BattleCountDownFrame"):Hide()
    else
      getglobal("BattleCountDownFrameIcon"):SetBlendAlpha(alpha)
    end
  end
end

local t_BattleCoolDownIconInfo = {
  [10] = {
    iconName = "wfms_shuzi010",
    width = 238,
    height = 176
  },
  [9] = {
    iconName = "wfms_shuzi09",
    width = 238,
    height = 176
  },
  [8] = {
    iconName = "wfms_shuzi08",
    width = 238,
    height = 176
  },
  [7] = {
    iconName = "wfms_shuzi07",
    width = 238,
    height = 176
  },
  [6] = {
    iconName = "wfms_shuzi06",
    width = 238,
    height = 176
  },
  [5] = {
    iconName = "wfms_shuzi05",
    width = 238,
    height = 176
  },
  [4] = {
    iconName = "wfms_shuzi04",
    width = 238,
    height = 176
  },
  [3] = {
    iconName = "wfms_shuzi03",
    width = 238,
    height = 176
  },
  [2] = {
    iconName = "wfms_shuzi02",
    width = 238,
    height = 176
  },
  [1] = {
    iconName = "wfms_shuzi01",
    width = 238,
    height = 176
  },
  [0] = {
    iconName = "wfms_go",
    width = 294,
    height = 131
  }
}

function BattleCountDown(code, isrocket)
  if getglobal("BattlePrepareFrame"):IsShown() then
    if getglobal("BattlePrepareFrameStartGame"):IsShown() then
      getglobal("BattlePrepareFrameStartGame"):Hide()
    end
    if 0 <= code then
      getglobal("BattlePrepareFrameTips"):SetText(GetS(1342, code))
    end
  end
  if code == 5 and not isrocket then
    BattleCoundBlinkingTime = 4
  else
    BattleCoundBlinkingTime = 0
  end
  if code <= 3 or isrocket then
    if t_BattleCoolDownIconInfo[code] then
      getglobal("BattleCountDownFrameIcon"):SetBlendAlpha(1)
      getglobal("BattleCountDownFrameIcon"):SetTexture("ui/mobile/texture2/bigtex/" .. t_BattleCoolDownIconInfo[code].iconName .. ".png", false, false)
      getglobal("BattleCountDownFrameIcon"):SetSize(t_BattleCoolDownIconInfo[code].width, t_BattleCoolDownIconInfo[code].height)
      if not getglobal("BattleCountDownFrame"):IsShown() then
        getglobal("BattleCountDownFrame"):Show()
      end
    else
      getglobal("BattleCountDownFrame"):Hide()
    end
  end
end

function AdventureNoteBtn_OnClick()
  if GetInst("MiniUIManager"):IsShown("AdvantureNoteAutoGen") then
    GetInst("MiniUIManager"):CloseUI("AdvantureNoteAutoGen")
  else
    SceneEditorUIInterface:OpenUI("AdvantureNote", "miniui/miniworld/NpcTalkSet", "AdvantureNoteAutoGen", {})
  end
end

function EditorBackBtn_OnClick()
  if GetInst("UGCCommon"):turnModel(2) then
    SceneEditorRemovePreviewTip()
    ChangeGameModeBtn_OnClick()
  end
end

function PlayAdventureNoteBtnCanShow()
  if IsInHomeLandMap and IsInHomeLandMap() then
    return false
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    return false
  end
  if isAbroadEvn() then
    if CurWorld then
      if CurWorld:isGameMakerRunMode() or CurWorld:isFreeMode() then
        return true
      else
        return false
      end
    else
      return false
    end
  elseif CurWorld:isGameMakerRunMode() or CurWorld:isFreeMode() then
    return true
  else
    return false
  end
end

function PlayAchievementBtnCanShow()
  if IsShowTaskSystem() then
    return false
  end
  if not CurWorld then
    return false
  end
  if CurWorld and CurWorld:isCreativeMode() then
    return false
  end
  if CurWorld and CurWorld:isExtremityMode() then
    return false
  end
  if CurWorld and CurWorld:isCreateRunMode() then
    return false
  end
  if CurWorld and CurWorld:isGameMakerMode() then
    return false
  end
  if CurWorld and CurWorld:isGameMakerRunMode() then
    return false
  end
  if CurWorld and CurWorld:isFreeMode() then
    return false
  end
  return true
end

local ScreenEffectFrameLoopShow = false
local ScreenEffectFrameAlphaIncSpeed = 0.2

function ScreenEffect_OnUpdate()
  if getglobal("ScreenEffectFrame"):IsShown() then
    local alpha = getglobal("ScreenEffectFrameBkg"):GetBlendAlpha() - ScreenEffectFrameAlphaIncSpeed
    if ScreenEffectFrameLoopShow then
      if alpha < 0.05 then
        alpha = 0.05
        ScreenEffectFrameAlphaIncSpeed = 0 - ScreenEffectFrameAlphaIncSpeed
      elseif 0.95 < alpha then
        alpha = 0.95
        ScreenEffectFrameAlphaIncSpeed = 0 - ScreenEffectFrameAlphaIncSpeed
      end
    elseif alpha < 0 then
      alpha = 0
      getglobal("ScreenEffectFrame"):Hide()
    end
    getglobal("ScreenEffectFrameBkg"):SetBlendAlpha(alpha)
  end
end

function ShowScreenEffect(type, isLoop, incSpeed)
  if not getglobal("ScreenEffectFrame"):IsShown() then
    if isLoop ~= nil then
      ScreenEffectFrameLoopShow = isLoop
    else
      ScreenEffectFrameLoopShow = false
    end
    if incSpeed then
      ScreenEffectFrameAlphaIncSpeed = incSpeed
    else
      ScreenEffectFrameAlphaIncSpeed = 0.2
    end
    if type == 1 then
      getglobal("ScreenEffectFrameBkg"):SetTextureHuiresXml("ui/mobile/texture0/outgame.xml")
      getglobal("ScreenEffectFrameBkg"):SetTexUV("speedline.png")
    elseif type == 2 then
      getglobal("ScreenEffectFrameBkg"):SetTextureHuiresXml("ui/mobile/texture0/outgame.xml")
      getglobal("ScreenEffectFrameBkg"):SetTexUV("powerline.png")
    elseif type == 3 then
      getglobal("ScreenEffectFrameBkg"):SetTexture("ui/mobile/texture0/bigtex/fog.png")
    end
    getglobal("ScreenEffectFrameBkg"):SetBlendAlpha(1)
    getglobal("ScreenEffectFrame"):Show()
  end
end

function ShowScreenEffectToClient(uin, type, isLoop, incSpeed)
  local contents = {
    uin = uin,
    type = type,
    isloop = isLoop,
    incspeed = incSpeed
  }
  SandboxLuaMsg.sendToClient(uin, SANDBOX_LUAMSG_NAME.Survive.SKILL_TIMELINE_SHOWUI_TOCLIENT, contents)
end

function InitScreenEffect()
  getglobal("ScreenEffectFrame"):Hide()
end

function ViewModeChange()
  if CurMainPlayer and CurMainPlayer:getViewMode() ~= 3 then
    getglobal("OverLookArrowFrame"):Hide()
  elseif not getglobal("OverLookArrowFrame"):IsShown() then
    getglobal("OverLookArrowFrame"):Show()
  end
  local modelId = CurMainPlayer:getViewMode()
  if modelId == 0 then
    modelId = 1
  elseif modelId == 2 then
    modelId = 2
  elseif modelId == 1 then
    modelId = 3
  elseif modelId == 3 then
    modelId = 4
  end
  if SetFrameOnGetViewChange then
    SetFrameOnGetViewChange(modelId)
  end
end

function OverLookArrowFrame_OnUpdate()
  if CurMainPlayer then
    local angle = CurMainPlayer:getOverLookAngleToScreen()
    getglobal("OverLookArrowFrameBkg"):SetAngle(angle)
  end
end

function TaskTrackFrame_OnShow()
end

local mouseDown = false

function GetTaskTrackMouseDown()
  return mouseDown
end

function SetTaskTrackMouseDown(state)
  mouseDown = state
end

function TaskTrackFrame_OnMouseDown()
  mouseDown = true
  OnClickAnimation("OnMouseDown", {
    "TaskTrackFrameBkg"
  }, {scale = 0.95})
end

function TaskTrackFrame_OnClick()
  if not getglobal("AchievementFrame"):IsShown() then
    getglobal("AchievementFrame"):Show()
  end
  local achievementId = AchievementMgr:getCurTrackID()
  ShowAchievementById(achievementId)
end

g_TaskFrameStartPosX = 12
g_TaskFrameStartPosY = 140
g_TaskFrameStartCurX = 12
g_TaskFrameStartCurY = 140

function TaskTrackFrame_OnMouseMove()
  if not mouseDown then
    return
  end
  g_TaskFrameStartCurX = g_TaskFrameStartPosX - arg1 + arg3
  g_TaskFrameStartCurY = g_TaskFrameStartPosY - arg2 + arg4
  getglobal("TaskTrackFrame"):SetPoint("topleft", "PlayMainFrame", "topleft", g_TaskFrameStartCurX, g_TaskFrameStartCurY)
end

function TaskTrackFrame_OnMouseUp()
  mouseDown = false
  if g_TaskFrameStartCurX < 1 then
    g_TaskFrameStartCurX = 1
  end
  local fScale = UIFrameMgr:GetScreenScale()
  local screenWidth = GetScreenWidth() / fScale
  local screenHeight = GetScreenHeight() / fScale
  if g_TaskFrameStartCurX > screenWidth - 253 then
    g_TaskFrameStartCurX = screenWidth - 253
  end
  if 1 > g_TaskFrameStartCurY then
    g_TaskFrameStartCurY = 1
  end
  if g_TaskFrameStartCurY > screenHeight - 106 then
    g_TaskFrameStartCurY = screenHeight - 106
  end
  getglobal("TaskTrackFrame"):SetPoint("topleft", "PlayMainFrame", "topleft", g_TaskFrameStartCurX, g_TaskFrameStartCurY)
  g_TaskFrameStartPosX = g_TaskFrameStartCurX
  g_TaskFrameStartPosY = g_TaskFrameStartCurY
  OnClickAnimation("OnMouseUp", {
    "TaskTrackFrameBkg"
  }, {scale = 0.95})
end

function ResetTaskTrackFrame()
  g_TaskFrameStartPosX = 12
  g_TaskFrameStartPosY = 140
  g_TaskFrameStartCurX = 12
  g_TaskFrameStartCurY = 140
  getglobal("TaskTrackFrame"):SetPoint("topleft", "PlayMainFrame", "topleft", g_TaskFrameStartCurX, g_TaskFrameStartCurY)
end

function GetCurMainTaskId()
  if not AchievementMgr.getAchievementIDsByGroup then
    return 0
  end
  local strIDs = AchievementMgr:getAchievementIDsByGroup(2)
  local t_MainTask = StringSplit(strIDs, ",")
  if type(t_MainTask) ~= "table" then
    return 0
  end
  table.sort(t_MainTask, function(a, b)
    local numa = tonumber(a) or 999999999
    local numb = tonumber(b) or 999999999
    return numa < numb
  end)
  local passTask = {}
  
  local function findNextTrack(achievementDef)
    if achievementDef ~= nil and 2 == achievementDef.Group then
      if passTask[achievementDef.ID] then
        return passTask[achievementDef.ID]
      end
      passTask[achievementDef.ID] = 0
      local achievementState = AchievementMgr:getAchievementState(CurMainPlayer:getObjId(), achievementDef.ID)
      if achievementState == ACTIVATE_UNCOMPLETE then
        local num = achievementDef.GoalNum
        local arryNum = AchievementMgr:getAchievementArryNum(CurMainPlayer:getObjId(), achievementDef.ID)
        if num > arryNum then
          passTask[achievementDef.ID] = achievementDef.ID
          return achievementDef.ID
        else
          local nextAchievementDef = AchievementMgr:getAchievementDef(achievementDef.NextTrackID)
          if nextAchievementDef then
            local nextID = findNextTrack(nextAchievementDef)
            passTask[achievementDef.ID] = nextID
            return nextID
          end
        end
      elseif achievementState > ACTIVATE_UNCOMPLETE then
        local nextAchievementDef = AchievementMgr:getAchievementDef(achievementDef.NextTrackID)
        if nextAchievementDef then
          local nextID = findNextTrack(nextAchievementDef)
          passTask[achievementDef.ID] = nextID
          return nextID
        end
      end
    end
    return 0
  end
  
  for i = 1, #t_MainTask do
    local achievementId = tonumber(t_MainTask[i]) or 0
    local achievementDef = AchievementMgr:getAchievementDef(achievementId)
    local id = findNextTrack(achievementDef)
    if 0 < id then
      return id
    end
  end
  return 0
end

function UpdateTaskTrackFrame()
  if IsShowTaskSystem() then
    return
  end
  if not CurWorld then
    return
  end
  if CurWorld:isGodMode() then
    return
  end
  if CurWorld:getOWID() == NewbieWorldId or CurWorld:getOWID() == NewbieWorldId2 then
    return
  end
  local achievementId = AchievementMgr:getCurTrackID()
  local achievementDef = DefMgr:getAchievementDef(achievementId)
  local TaskTrackFrame = getglobal("TaskTrackFrame")
  if 0 < achievementId and achievementDef ~= nil then
    TaskTrackFrame:Show()
    local num = achievementDef.GoalNum
    local arryNum = AchievementMgr:getAchievementArryNum(CurMainPlayer:getObjId(), achievementDef.ID)
    local szText = achievementDef.TrackDesc .. "#n(" .. arryNum .. "/" .. num .. ")"
    if num <= arryNum then
    end
    getglobal("TaskTrackFrameTitle"):SetText(achievementDef.Name)
    getglobal("TaskTrackFrameDesc"):SetText(szText, 255, 255, 255)
    SetItemIcon(getglobal("TaskTrackFrameIcon"), achievementDef.IconID)
    UpdateTaskReward(achievementId)
  else
    TaskTrackFrame:Hide()
  end
end

function TaskTrackRewardItemBtn_Onclick()
  local itemId = this:GetClientUserData(0)
  local name = this:GetName()
  SetMTipsInfo(-1, name, false, itemId)
end

function UpdateTaskReward(achievementId)
  local achievementDef = AchievementMgr:getAchievementDef(achievementId)
  if achievementDef == nil then
    return
  end
  local hasReward = false
  for i = 1, 2 do
    local rewardIcon = getglobal("TaskTrackFrameReward" .. i)
    local numFont = getglobal("TaskTrackFrameRewardNum" .. i)
    local rewardItemBtn = getglobal("TaskTrackFrameRewardItemBtn" .. i)
    if achievementDef.RewardID[i - 1] > 0 then
      hasReward = true
      if achievementDef.RewardType[i - 1] == 0 then
        SetItemIcon(rewardIcon, achievementDef.RewardID[i - 1])
        rewardItemBtn:SetClientUserData(0, achievementDef.RewardID[i - 1])
      elseif achievementDef.RewardType[i - 1] == 1 then
        rewardIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
        rewardIcon:SetTexUV("icon_xingxing.png")
        rewardItemBtn:SetClientUserData(0, -1)
      elseif achievementDef.RewardType[i - 1] == 2 then
        rewardIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
        rewardIcon:SetTexUV("icon_coin")
        rewardItemBtn:SetClientUserData(0, -2)
      end
      numFont:SetText("\195\151" .. achievementDef.RewardNum[i - 1])
    else
      rewardIcon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      numFont:SetText("")
      rewardItemBtn:SetClientUserData(0, 0)
    end
  end
end

function SetSightingTelescopeFrame(visible)
  local set_btn = getglobal("SetSightingTelescopeBtn")
  if GetClientInfo():isMobile() and CurMainPlayer:hasSightingTelescope() then
    set_btn:Show()
  else
    set_btn:Hide()
  end
end

function SetSightingTelescopeFrame_OnClick()
  CurMainPlayer:setSightingTelescope()
end

local KillInfoFrameDisplayTime = 0
local KillInfoFrame_CWKills = 1
local KillInfoFrame_DescStrID = {
  6365,
  6366,
  6367,
  6368,
  6369,
  6370,
  6371,
  6372,
  6373,
  6374
}
local KillInfoFrame_TeamInfo = {
  {
    name = 748,
    r = 255,
    g = 249,
    b = 235
  },
  {
    name = 713,
    r = 237,
    g = 73,
    b = 22
  },
  {
    name = 714,
    r = 4,
    g = 255,
    b = 246
  },
  {
    name = 715,
    r = 26,
    g = 238,
    b = 22
  },
  {
    name = 717,
    r = 237,
    g = 223,
    b = 22
  },
  {
    name = 718,
    r = 237,
    g = 144,
    b = 22
  },
  {
    name = 716,
    r = 194,
    g = 22,
    b = 237
  }
}

function KillInfoFrame_OnShow()
end

function KillInfoFrame_OnHide()
  GetInst("MiniUIManager"):CloseUI("zhongzhongyijiAutoGen")
end

function KillInfoFrame_OnUpdate()
  KillInfoFrameDisplayTime = KillInfoFrameDisplayTime - arg1
  local bkg = getglobal("KillInfoFrameTxBkg")
  if KillInfoFrameDisplayTime <= 3 then
    Log("KillInfoFrame_OnUpdate: KillInfoFrameDisplayTime = " .. KillInfoFrameDisplayTime)
    local alpha1 = bkg:GetBlendAlpha()
    alpha1 = alpha1 - 0.25 * arg1 / 3
    if alpha1 < 0 then
      alpha1 = 0
    end
    bkg:SetBlendAlpha(alpha1)
    if KillInfoFrameDisplayTime <= 0 then
      this:Hide()
      bkg:SetBlendAlpha(0.25)
    end
  end
end

function ShowKillInfoFrame(beKillUin, CWKills)
  Log("ShowKillInfoFrame:")
  Log("beKillUin = " .. beKillUin)
  Log("CWKills = " .. CWKills)
  local myUin = GetMyUin()
  local otherUin = beKillUin
  KillInfoFrame_CWKills = CWKills or 1
  KillInfoFrame_GetProfile(myUin, Resp_ShowKillInfoFrame_GetMyProfile, otherUin)
  Report418Event(2)
end

g_KillInfoFrame_AllProfile = {}

function KillInfoFrame_InitProfile()
  g_KillInfoFrame_AllProfile = nil
  g_KillInfoFrame_AllProfile = {}
end

function KillInfoFrame_GetProfile(_op_uin, _callback, _userdata)
  local uin_ = getLongUin(_op_uin)
  local url_ = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. uin_ .. "&" .. "fast=110" .. "&" .. http_getS1Map()
  Log("url_ = " .. url_)
  if _callback then
    local data = {
      userdata = _userdata,
      bFlag = false,
      otherUin = _op_uin
    }
    if g_KillInfoFrame_AllProfile and #g_KillInfoFrame_AllProfile > 0 then
      for i = 1, #g_KillInfoFrame_AllProfile do
        if _op_uin == g_KillInfoFrame_AllProfile[i].profile.uin then
          data.bFlag = true
          Log("KillInfoFrame_GetProfile: Have Existed!!!uin = " .. _op_uin)
          _callback(g_KillInfoFrame_AllProfile[i], data)
          return
        end
      end
    end
    ns_http.func.rpc(url_, _callback, data, nil, ns_http.SecurityTypeHigh)
  end
end

function Resp_ShowKillInfoFrame_GetMyProfile(ret, data)
  Log("Resp_ShowKillInfoFrame_GetMyProfileInfo:")
  local bFlag = data.bFlag
  local _otherUin = data.userdata
  if ret and ret.ret == 0 and ret.profile then
    Log("_otherUin = " .. _otherUin)
    if bFlag == false then
      Log("LLLOG:Don`t Existed !!")
      table.insert(g_KillInfoFrame_AllProfile, ret)
    end
    KillInfoFrame_GetProfile(_otherUin, Resp_ShowKillInfoFrame_GetOtherProfile, ret)
  end
end

function Resp_ShowKillInfoFrame_GetOtherProfile(ret, data)
  Log("Resp_ShowKillInfoFrame_GetOtherProfile:")
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("MatchTypeChoose") then
    return
  end
  local myRet = data.userdata
  local bFlag = data.bFlag
  local otherUin = data.otherUin
  local killinfoFrame = getglobal("KillInfoFrame")
  local myName = getglobal("KillInfoFrameMyName")
  local otherName = getglobal("KillInfoFrameOtherName")
  if ret and ret.ret == 0 and ret.profile then
    Log("myRet:")
    var_dump(myRet)
    Log("ret:")
    var_dump(ret.profile)
    if bFlag == false then
      Log("LLLOG:Don`t Existed !!")
      table.insert(g_KillInfoFrame_AllProfile, ret)
    end
    if killinfoFrame:IsShown() then
      killinfoFrame:Hide()
    end
    killinfoFrame:Show()
    KillInfoFrameDisplayTime = 5
    local num = ClientCurGame:getNumPlayerBriefInfo()
    local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
    local otherBriefInfo
    for i = 1, num do
      otherBriefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if otherBriefInfo.uin == otherUin then
        break
      end
    end
    if myRet.profile.RoleInfo and ret.profile.RoleInfo then
      print("AllOK:")
      local myNameStr = myRet.profile.RoleInfo.NickName or ""
      local otherNameStr = ret.profile.RoleInfo.NickName or ""
      KillInfoFrame_SetName("KillInfoFrameMyName", myNameStr, myBriefInfo.teamid + 1)
      KillInfoFrame_SetName("KillInfoFrameOtherName", otherNameStr, otherBriefInfo.teamid + 1)
      KillInfoFrame_SetHead(ret.profile.uin, "KillInfoFrameOtherHead", ret)
      KillInfoFrame_SetHead(GetMyUin(), "KillInfoFrameMyHead", myRet)
      local player = CurWorld:getActorMgr():findActorByWID(myBriefInfo.uin)
      if not player then
        return
      end
      local itemid = player:getCurToolID()
      local skinId = WeaponSkin_HelperModule:GetSkinID(myRet.profile.uin, itemid)
      local config = ns_shop_all_skinid_weaponskin_config[skinId] and ns_shop_all_skinid_weaponskin_config[skinId][1] or nil
      if config and config.EffectBtn ~= 0 then
        getglobal("KillInfoFrameDesc"):Hide()
        getglobal("KillInfoFrameBkg"):Hide()
        getglobal("KillInfoFrameTxBkg"):Hide()
        getglobal("KillInfoFrameDesc"):Hide()
        getglobal("KillInfoFrameMyHead"):SetPoint("topleft", "KillInfoFrame", "topleft", 61, 0)
        getglobal("KillInfoFrameOtherHead"):SetPoint("topright", "KillInfoFrame", "topright", -85, 0)
        GetInst("MiniUIManager"):CloseUI("zhongzhongyijiAutoGen")
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/zhongzhongyiji"
        })
        GetInst("MiniUIManager"):OpenUI(config.EffectName .. "jisha", "miniui/miniworld/zhongzhongyiji", "zhongzhongyijiAutoGen", {
          killNum = 10 < KillInfoFrame_CWKills and 10 or KillInfoFrame_CWKills,
          disableOperateUI = true,
          keep = true
        })
      else
        getglobal("KillInfoFrameDesc"):Show()
        getglobal("KillInfoFrameBkg"):Show()
        getglobal("KillInfoFrameTxBkg"):Show()
        getglobal("KillInfoFrameDesc"):Show()
        getglobal("KillInfoFrameMyHead"):SetPoint("topleft", "KillInfoFrame", "topleft", 35, 0)
        getglobal("KillInfoFrameOtherHead"):SetPoint("topright", "KillInfoFrame", "topright", -35, 0)
        local descObj = getglobal("KillInfoFrameDesc")
        local strDesc = ""
        if KillInfoFrame_CWKills <= #KillInfoFrame_DescStrID then
          strDesc = GetS(KillInfoFrame_DescStrID[KillInfoFrame_CWKills])
        else
          strDesc = GetS(KillInfoFrame_DescStrID[#KillInfoFrame_DescStrID])
        end
        descObj:SetText(strDesc)
      end
    end
  end
end

function KillInfoFrame_SetHead(uin, strHeadBtn, ret)
  local uin = ret.profile.uin or uin or 1
  local model = ret.profile.RoleInfo.Model or 0
  local skinid = ret.profile.RoleInfo.SkinID or 0
  local hasAvatar = ret.profile.RoleInfo.HasAvatar or 0
  local strHeadIcon = strHeadBtn .. "Icon"
  local strHeadFrame = strHeadBtn .. "IconFrame"
  local headObj = getglobal(strHeadIcon)
  if ret.profile.header and ret.profile.header.url then
    SetUserHeadIconByUrl(ret.profile.header.url, ret.profile.header.checked, uin, headObj)
  else
    HeadCtrl:SetPlayerHeadByUin(strHeadIcon, uin, model, skinid, hasAvatar)
  end
  HeadFrameCtrl:SetPlayerheadFrameName(strHeadFrame, ret.profile.head_frame_id)
end

function KillInfoFrame_SetName(nameUi, nameStr, teamId)
  Log("KillInfoFrame_SetName: nameStr = " .. nameStr .. ", teamId = " .. teamId)
  local nameObj = getglobal(nameUi)
  nameObj:SetText(nameStr)
  nameObj:SetTextColor(KillInfoFrame_TeamInfo[teamId].r, KillInfoFrame_TeamInfo[teamId].g, KillInfoFrame_TeamInfo[teamId].b)
end

function GasInfo_OnLoad()
  GasInfo_AddGameEvent()
end

function GasInfo_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.SyncSasTime, function(context)
    NewEventBridgeOldEvent(GameEventType.SyncSasTime, context)
    arg1 = GameEventType.SyncSasTime
    GasInfo_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.SyncPlayerNum, function(context)
    NewEventBridgeOldEvent(GameEventType.SyncPlayerNum, context)
    arg1 = GameEventType.SyncPlayerNum
    GasInfo_OnEvent()
  end)
end

function GasInfo_OnEvent()
  local ge = GameEventQue:getCurEvent()
  local gasframe = getglobal("GasInfo")
  if CurWorld ~= nil and CurWorld:isGameMakerRunMode() then
    local curOpId, val = 0, 0
    curOpId, val = CurWorld:getRuleOptionID(35, curOpId, val)
    if not val then
      gasframe:Hide()
      return
    end
  else
    gasframe:Hide()
    return
  end
  gasframe:Show()
  if arg1 == "GE_SYNC_GAS_TIME" then
    local stage = ge.body.gastimeinfo.stage
    local cur_t = ge.body.gastimeinfo.cur_time
    local beg_t = ge.body.gastimeinfo.beg_time
    local end_t = ge.body.gastimeinfo.end_time
    if stage == 1 then
      getglobal("GasInfoTimeTitle"):SetText(GetS(8011))
    elseif stage == 2 then
      getglobal("GasInfoTimeTitle"):SetText(GetS(8012))
    elseif stage == 3 then
      getglobal("GasInfoTimeTitle"):SetText(GetS(8015))
    elseif stage == 4 then
      getglobal("GasInfoTimeTitle"):SetText(GetS(8019))
    elseif stage == 5 then
      getglobal("GasInfoTimeTitle"):SetText(GetS(8020))
      getglobal("GasInfoTime"):SetText("")
    end
    if stage ~= 5 then
      local s, m, ratio
      s = end_t - cur_t
      ratio = s / (end_t - beg_t)
      if 0 <= s then
        m = math.floor(s / 60)
        s = s - m * 60
        getglobal("GasInfoTime"):SetText(m .. ":" .. s)
      end
    end
  elseif arg1 == "GE_SYNC_PLAYER_NUM" then
    local alive = ge.body.playerinfo.alive
    local all = ge.body.playerinfo.all
    getglobal("GasInfoPlayerNumber"):SetText(alive .. "/" .. all)
  end
end

function GasInfo_OnUpdate()
  local gasframe = getglobal("GasInfo")
  if CurWorld == nil or not CurWorld:isGameMakerRunMode() then
    gasframe:Hide()
  end
end

function ChickenEnergyFrame_OnUpdate()
  local ride = CurMainPlayer:getRidingHorse()
  if ride == nil then
    return
  end
  local isRush = ride:hasWaterSkill(4)
  local energyBar = getglobal("ChickenEnergyFrameBar")
  local energy = ride:getEnergy()
  local isFatigue = ride:isTired()
  if not isRush then
    local baricon = getglobal("ChickenEnergyFrameIcon")
    baricon:SetTextureHuiresXml("ui/mobile/texture2/old_operateframe.xml")
    baricon:SetTexUV("zq_fly.png")
  end
  if not isFatigue then
    energyBar:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
    energyBar:SetTexUV("zq_jindu.png")
    if GetClientInfo():isMobile() then
      energyBar:SetSize(energy * 2.46, 13)
    else
      energyBar:SetSize(energy * 1.66, 13)
    end
  else
    energyBar:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
    energyBar:SetTexUV("sjb_jindu.png")
    if GetClientInfo():isMobile() then
      energyBar:SetSize(energy * 2.46, 13)
    else
      energyBar:SetSize(energy * 1.66, 13)
    end
  end
end

function CharacterActionBtn_OnClick()
  if not isAbroadEvn or not isAbroadEvn() then
    GetInst("PlayerExpressionManager"):OpenActionExpression()
    return
  end
  if IsInHomeLandMap() then
    Homeland_StandReport_MainUIView("ShortcutPhrase", "click")
  end
  if GetInst("actionExpressionManager"):IsOpenNew() then
    if GetInst("MiniUIManager"):IsShown("actionExpression") then
      GetInst("actionExpressionManager"):CloseActionExpression()
      Homeland_StandReportSingleEvent("PHRASE", "Close", "click", {})
    else
      GetInst("actionExpressionManager"):OpenActionExpression()
    end
  elseif getglobal("CharacterActionFrame"):IsShown() then
    if getglobal("ActionLibraryFrame"):IsShown() then
      getglobal("ActionLibraryFrame"):Hide()
    end
    getglobal("CharacterActionFrame"):Hide()
    Homeland_StandReportSingleEvent("PHRASE", "Close", "click", {})
  else
    getglobal("CharacterActionFrame"):Show()
  end
  setkv("IsShownCharacterActionRedTag", 1)
  getglobal("CharacterActionRedTag"):Hide()
end

function ActorBeInviteBtn_OnClick()
  getglobal("ActorInviteTipBtn"):Hide()
  getglobal("CharacterActionFrame"):Show()
  ShowActorInvite(true)
end

function MusicPlayModeBtn_OnClick()
  if CurMainPlayer:isDead() then
    return
  end
  if CurMainPlayer then
    local attrib = CurMainPlayer:getLivingAttrib()
    if attrib and attrib:getBuffEffectBankInfo(2034) then
      return
    end
  end
  if GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") then
    return
  end
  if not GetInst("MiniUIManager"):IsShown("MusicOpCompAutoGen") then
    return
  end
  local musicOpCompCtrl = GetInst("MiniUIManager"):GetCtrl("MusicOpComp")
  if not musicOpCompCtrl or not musicOpCompCtrl:IsMusicPlayModeBtnVisible() then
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
  local itemId = ClientBackpack:getGridItem(ClientBackpack:getShortcutStartIndex() + ShortCut_SelectedIndex)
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
        standReportEvent("1003", "MINI_TOOL_BAR", "EnterFreePlay", "click")
      end
    end
  end
end

function MusicPreinstallBtn_OnClick()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/music_roleplay",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("main_songbook", "miniui/miniworld/music_roleplay", "main_songbookAutoGen", {
    callback = function()
      local data = GetInst("songBookDataManager"):getCurData()
      if data then
        local nameStr = DefMgr:filterString(data.name)
        local musicOpCompCtrl = GetInst("MiniUIManager"):GetCtrl("MusicOpCompAutoGen")
        if musicOpCompCtrl then
          musicOpCompCtrl:UpdateMusicPreintallBtnTips(nameStr)
        end
      end
    end
  })
  if CurWorld then
    standReportEvent("1003", "MINI_TOOL_BAR", "EnterMusicLibrary", "click")
  end
end

local PC_VehicleKeyMgr = {
  MAX_KEY_PC = 21,
  MAX_KEY_FIRSTLINE_PC = 16,
  key = {},
  t_del = {},
  InitKey = function(self)
    print("PC VehicleKeyMgr key_Init:")
    self.key = {
      {
        id = 1,
        name = "W",
        value = 87,
        uv = "icon_speedup"
      },
      {
        id = 2,
        name = "A",
        value = 65,
        uv = "icon_turnleft"
      },
      {
        id = 3,
        name = "S",
        value = 83,
        uv = "icon_speeddown"
      },
      {
        id = 4,
        name = "D",
        value = 68,
        uv = "icon_turnright"
      },
      {
        id = 5,
        name = "R",
        value = 82,
        uv = "icon_turnover"
      },
      {
        id = 6,
        name = "Shift",
        value = 16,
        uv = "icon_getout"
      }
    }
  end,
  GetKeyTable = function(self)
    return self.key
  end,
  UpdateKeyCtrl = function(self)
    print("PC VehicleKeyMgr UpdateKeyCtrl:")
    local key = self.key
    self.t_del = {}
    local vehicle = CurMainPlayer and CurMainPlayer:getDrivingVehicle() or nil
    if vehicle then
      if vehicle:getEngineNum() <= 0 then
        for i = 1, #key do
          if key[i].name == "W" or key[i].name == "S" then
            table.insert(self.t_del, i)
          end
        end
      end
      if vehicle:getSteeringSwitch() == false then
        for i = 1, #key do
          if key[i].name == "A" or key[i].name == "D" then
            table.insert(self.t_del, i)
          end
        end
      end
    end
    if #self.t_del > 0 then
      table.sort(self.t_del, function(a, b)
        return b < a
      end)
      self:DeleteKey()
    end
    self:UpdateKeyUI()
  end,
  UpdateKeyUI = function(self)
    local btn_name = "PC_VehicleShortCut"
    print("Current Key:", self.key)
    for i = 1, self.MAX_KEY_PC do
      if i <= #self.key then
        getglobal(btn_name .. i .. "Name"):SetText(self.key[i].name)
        getglobal(btn_name .. i .. "Icon"):SetTexUV(self.key[i].uv)
      end
    end
    local key_num = #self.key
    print("PC VehicleKeyMgr key_UpdatePos:", key_num)
    local btn_name = "PC_VehicleShortCut"
    for i = 1, self.MAX_KEY_PC do
      if i <= key_num then
        getglobal(btn_name .. i):Show()
      else
        getglobal(btn_name .. i):Hide()
      end
    end
    local firstline_key = key_num
    local line = 1
    if key_num > self.MAX_KEY_FIRSTLINE_PC then
      firstline_key = self.MAX_KEY_FIRSTLINE_PC
      line = 2
    end
    local btn_width = 61
    local interval = 12
    local width = (btn_width + interval) * firstline_key - interval
    getglobal("PC_VehicleControlFrame"):SetWidth(width)
    getglobal("PC_VehicleControlFrame"):SetHeight(btn_width + (btn_width + 10) * (line - 1))
    for i = 1, firstline_key do
      getglobal(btn_name .. i):SetPoint("bottomleft", "PC_VehicleControlFrame", "bottomleft", (i - 1) * (btn_width + interval), 0)
    end
    for i = self.MAX_KEY_FIRSTLINE_PC + 1, key_num do
      if i < 19 then
        getglobal(btn_name .. i):SetPoint("bottom", btn_name .. tostring(i - 14), "top", 0, -10)
      else
        getglobal(btn_name .. i):SetPoint("bottom", btn_name .. tostring(i - 6), "top", 0, -10)
      end
    end
  end,
  DeleteKey = function(self)
    if #self.t_del == 0 then
      return
    end
    print("DeleteKey:", self.t_del)
    for i = 1, #self.t_del do
      table.remove(self.key, self.t_del[i])
    end
    self.t_del = {}
  end,
  TiggerKeyPressed = function(self, idx, ispressed)
    if self.key[idx] and self.key[idx].value then
      local value = self.key[idx].value
      if value == _G.vehicle_config.left_key then
        VehicleControlInput:setSteerLeftKeyPressed(ispressed)
      elseif value == _G.vehicle_config.right_key then
        VehicleControlInput:setSteerRightKeyPressed(ispressed)
      elseif value == _G.vehicle_config.forward_key then
        VehicleControlInput:setAccelKeyPressed(ispressed)
      elseif value == _G.vehicle_config.backward_key then
        VehicleControlInput:setBrakeKeyPressed(ispressed)
      elseif value == _G.vehicle_config.leave_key then
        CurMainPlayer:dismountActor()
      elseif value == _G.vehicle_config.reset_key then
        local vehicle = CurMainPlayer:getDrivingVehicle()
        if vehicle then
          vehicle:reset()
        end
      end
    end
  end
}
local Mobile_VehicleKeyMgr = {
  MAX_KEY_MOBILE = 21,
  MAX_KEY_MOBILE_RECT = 8,
  MAX_KEY_MOBILE_CIRCLE = 8,
  key = {},
  Init = function(self)
    print("Mobile VehicleKey Mgr: Init")
    self.key = {
      {
        id = 1,
        name = "R",
        value = 82
      },
      {
        id = 2,
        name = "Shift",
        value = 16
      }
    }
  end,
  UpdateKeyPos = function(self)
    print("Mobile Vehicle Mgr: UpdateKeyPos")
    getglobal("Mobile_Circle_VehicleControlFrameBtn3"):Show()
    getglobal("Mobile_Circle_VehicleControlFrameBtn5"):Show()
    local icon3 = getglobal("Mobile_Circle_VehicleControlFrameBtn3Icon")
    local icon5 = getglobal("Mobile_Circle_VehicleControlFrameBtn5Icon")
    icon3:SetTexUV("icon_turnover")
    icon5:SetTexUV("icon_getout")
  end,
  TiggerKeyPressed = function(self, idx, ispressed)
    if idx == 3 then
      idx = 1
    end
    if idx == 5 then
      idx = 2
    end
    print("Mobile VehicleKeyMgr TriggerKeyPressed:", idx, ispressed)
    if self.key[idx] and self.key[idx].value then
      local value = self.key[idx].value
      if value == _G.vehicle_config.leave_key then
        CurMainPlayer:dismountActor()
      elseif value == _G.vehicle_config.reset_key then
        local vehicle = CurMainPlayer:getDrivingVehicle()
        if vehicle then
          vehicle:reset()
        end
      end
    end
  end
}

function VehicleKeyMgrGetInstance(platform)
  print("VehicleKeyMgrGetInstance:", platform)
  if platform == "PC" then
    return PC_VehicleKeyMgr
  elseif platform == "Mobile" then
    return Mobile_VehicleKeyMgr
  end
end

function PC_VehicleControlFrame_OnShow(...)
  if not getglobal("PC_VehicleControlFrame"):IsReshow() then
    local keyMgr = VehicleKeyMgrGetInstance("PC")
    if keyMgr then
      keyMgr:InitKey()
      keyMgr:UpdateKeyCtrl()
    end
  end
end

function VehicleControlBtnTemplate_OnMouseDown(...)
  local idx = this:GetClientID()
  local keyMgr
  if GetClientInfo():isPC() then
    keyMgr = VehicleKeyMgrGetInstance("PC")
  elseif GetClientInfo():isMobile() then
    keyMgr = VehicleKeyMgrGetInstance("Mobile")
  end
  if not keyMgr then
    return
  end
  keyMgr:TiggerKeyPressed(idx, true)
end

function VehicleControlBtnTemplate_OnMouseUp(...)
  local idx = this:GetClientID()
  local keyMgr
  if GetClientInfo():isPC() then
    keyMgr = VehicleKeyMgrGetInstance("PC")
  elseif GetClientInfo():isMobile() then
    keyMgr = VehicleKeyMgrGetInstance("Mobile")
  end
  if not keyMgr then
    return
  end
  keyMgr:TiggerKeyPressed(idx, false)
end

function MobileVehicleCircleBtnTemplate_OnClick(...)
  local idx = this:GetClientID()
  local keyMgr = VehicleKeyMgrGetInstance("Mobile")
  if keyMgr then
    keyMgr:TiggerKeyPressed(idx, true)
  end
end

local MAX_KEY_MOBILE_RECT = 8

function Mobile_Circle_VehicleControlFrame_OnShow(...)
  if not getglobal("Mobile_Rect_VehicleControlFrame"):IsReshow() then
    local keyMgr = VehicleKeyMgrGetInstance("Mobile")
    if not keyMgr then
      return
    end
    keyMgr:Init()
    keyMgr:UpdateKeyPos()
  end
end

local t_NeedHide = {}

function setVehicleUI(isshown)
  if not CurMainPlayer then
    return
  end
  local vehicle = CurMainPlayer:getDrivingVehicle()
  local t_vehiclestate = {
    getglobal("VehicleState")
  }
  local t_vehiclespeedstate = {
    getglobal("VehicleSpeedState")
  }
  for i = 1, #t_vehiclestate do
    t_vehiclestate[i]:Hide()
  end
  for i = 1, #t_vehiclespeedstate do
    t_vehiclespeedstate[i]:Hide()
  end
  local t_HideFrame = {
    getglobal("GunMagazine"),
    getglobal("CharacterActionFrame"),
    getglobal("ColoreSelectedFrame"),
    getglobal("ToolModeFrame")
  }
  if not CurMainPlayer then
    return
  end
  if ActorComponentCallModule(CurMainPlayer, "RiddenComponent", "isVehicleController") then
    table.insert(t_HideFrame, getglobal("PlayShortcut"))
    table.insert(t_HideFrame, getglobal("PlayMainFrameBackpack"))
    if UGCModeMgr and UGCModeMgr:IsEditing() then
      SceneEditorUIInterface:HideNode()
      GetInst("MiniUIManager"):HideMiniUI()
    end
  end
  if isshown == true then
    if #t_NeedHide == 0 then
      for i = 1, #t_HideFrame do
        if t_HideFrame[i]:IsShown() then
          print("t_HideFrame", i)
          table.insert(t_NeedHide, t_HideFrame[i])
        end
      end
    end
    for i = 1, #t_NeedHide do
      local mvcFrame = GetInst("UIManager"):GetCtrl(t_HideFrame[i]:GetName())
      if mvcFrame then
        GetInst("UIManager"):Close(t_HideFrame[i]:GetName())
      else
        t_NeedHide[i]:Hide()
      end
    end
    getglobal("PlayMainFrameDismountVehicle"):Hide()
    if ActorComponentCallModule(CurMainPlayer, "RiddenComponent", "isVehicleController") then
      local param = {disableOperateUI = true}
      GetInst("UIManager"):Open("VehicleDriveMode", param)
    else
      GetInst("UIManager"):Close("VehicleDriveMode")
      if CurMainPlayer:getMountType() == MOUNT_DRIVE and GetClientInfo():isMobile() then
        getglobal("PlayMainFrameDismountVehicle"):Show()
      end
    end
    if ActorComponentCallModule(CurMainPlayer, "RiddenComponent", "isVehicleDriver") and vehicle:hasFuel() then
      for i = 1, #t_vehiclestate do
        t_vehiclestate[i]:Show()
      end
    end
    if ActorComponentCallModule(CurMainPlayer, "RiddenComponent", "isVehicleDriver") then
      for i = 1, #t_vehiclespeedstate do
        t_vehiclespeedstate[i]:Show()
      end
    end
    if vehicle:getEngineType() then
      for i = 1, #t_vehiclestate do
        t_vehiclestate[i]:Hide()
      end
    end
    getglobal("AccRideCallBtn"):Hide()
  else
    if 0 < #t_NeedHide then
      for i = 1, #t_NeedHide do
        if not t_NeedHide[i]:IsShown() then
          local mvcFrame = GetInst("UIManager"):GetCtrl(t_HideFrame[i]:GetName())
          if mvcFrame then
            GetInst("UIManager"):Open(t_HideFrame[i]:GetName())
          else
            t_NeedHide[i]:Show()
          end
        end
      end
      t_NeedHide = {}
    end
    if UGCModeMgr and UGCModeMgr:IsEditing() then
      GetInst("MiniUIManager"):ShowMiniUI()
      SceneEditorUIInterface:ShowNode()
    end
    GetInst("UIManager"):Close("VehicleDriveMode")
    for i = 1, #t_vehiclestate do
      t_vehiclestate[i]:Hide()
    end
    if not isEducationalVersion then
      local _show = true
      if isAbroadEvn() then
        _show = IsNeedShowAccRideCallBtn()
      end
      if _show and CurWorld and CurWorld:getOWID() ~= NewbieWorldId and CurWorld:getOWID() ~= NewbieWorldId2 and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
        getglobal("AccRideCallBtn"):Show()
      else
        getglobal("AccRideCallBtn"):Hide()
      end
    end
    if getglobal("AccRideCallBtn"):IsShown() then
      getglobal("AccRideChangeBtn"):SetPoint("right", "AccRideCallBtn", "left", -3, 0)
    else
      getglobal("AccRideChangeBtn"):SetPoint("center", "AccRideCallBtn", "center", 0, 0)
    end
    if getglobal("PlayMainFrameDismountVehicle"):IsShown() then
      getglobal("PlayMainFrameDismountVehicle"):Hide()
    end
  end
  local vehicle = CurMainPlayer:getDrivingVehicle()
  if vehicle == nil or vehicle:getMinPartsCost() == 999 or not ActorComponentCallModule(CurMainPlayer, "RiddenComponent", "isVehicleDriver") then
    getglobal("VehicleStateFuelScale"):Hide()
    getglobal("VehicleStateFuelCursor"):Hide()
    getglobal("VehicleStateFuelIcon"):Hide()
  else
    getglobal("VehicleStateFuelScale"):Show()
    getglobal("VehicleStateFuelCursor"):Show()
    getglobal("VehicleStateFuelIcon"):Show()
  end
  if isEducationalVersion then
    getglobal("AccRideCallBtn"):Hide()
  end
end

function VehicleState_OnLoad(...)
  this:setUpdateTime(0.25)
end

function VehicleState_OnUpdate(...)
  getglobal("VehicleStateFuelCursor"):SetPoint("bottom", "VehicleStateFuelScale", "bottomleft", 200, -11)
  local vehicle = CurMainPlayer:getDrivingVehicle()
  print("_curspeed", "987")
  if CurMainPlayer:getMountType() == MOUNT_DRIVE and vehicle ~= nil then
    print("_curspeed", "213")
    local curSpeed = vehicle:getCurSpeedShow()
    getglobal("VehicleCurSpeed"):SetText(curSpeed)
    local fuelrate = vehicle:getMinPartsCost()
    if fuelrate then
      local scale = getglobal("VehicleStateFuelScale"):GetWidth()
      local width = (scale - 6) * fuelrate
      getglobal("VehicleStateFuelCursor"):SetPoint("bottom", "VehicleStateFuelScale", "bottomleft", width + 3, -11)
    end
  end
end

function OnBasketBallChargeChange(charge, adjust_region_min, adjust_region_max)
  local width = 168
  local height = 14
  if GetClientInfo():isMobile() then
    width = 257
    height = 17
  end
  local ratio = charge / 100
  charge = charge == 0 and 1 or charge
  if 0 < charge and not getglobal("CharacterActionFrame"):IsShown() then
    getglobal("BallChargeFrame"):Show()
    local charge_width = ratio * width
    if adjust_region_min ~= -1 and adjust_region_max ~= -1 then
      local aim_minx_ration = adjust_region_min / 100
      local aim_maxx_ration = adjust_region_max / 100
      local aim_width = (aim_maxx_ration - aim_minx_ration) * width
      local pc_aim_width = (aim_maxx_ration - aim_minx_ration) * 257
      if adjust_region_min <= charge and charge <= adjust_region_max then
        getglobal("BallChargeFrameAimRegion"):SetPoint("left", "BallChargeFrameBkg", "left", aim_minx_ration * width, 0)
        getglobal("BallChargeFrameAimRegion"):ChangeTexUVWidth(pc_aim_width)
        getglobal("BallChargeFrameAimRegion"):SetSize(charge_width - aim_minx_ration * width, height)
        getglobal("BallChargeFrameAimRegion"):Show()
      end
      if charge < adjust_region_min then
        getglobal("BallChargeFrameAimRegion"):Hide()
      end
      getglobal("BallChargeFrameAimRegionBg"):SetPoint("left", "BallChargeFrameBkg", "left", aim_minx_ration * width, 0)
      getglobal("BallChargeFrameAimRegionBg"):ChangeTexUVWidth(pc_aim_width)
      getglobal("BallChargeFrameAimRegionBg"):SetSize(aim_width, height)
      getglobal("BallChargeFrameAimRegionBg"):Show()
    else
      getglobal("BallChargeFrameAimRegion"):Hide()
      getglobal("BallChargeFrameAimRegionBg"):Hide()
    end
    getglobal("BallChargeFrameCharge"):ChangeTexUVWidth(ratio * 257)
    getglobal("BallChargeFrameCharge"):SetSize(charge_width, height)
  else
    getglobal("BallChargeFrame"):Hide()
  end
end

function ChangePlayerCallBack()
  if not CurMainPlayer then
    return
  end
  local skinId = GetMyInMapCurSkinId()
  local skinDef = RoleSkinCsv:get(skinId)
  if skinDef and skinDef.ChangeType > 0 and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
    SetAccRideChangeBtnVisible(true)
    if CurMainPlayer:isShapeShift() then
      if GetClientInfo():isMobile() and needShowRideAttackBtn(skinId) then
        getglobal("AccRideAttackBtn"):Show()
        getglobal("AccRideAttackLeftBtn"):Show()
      end
    else
      getglobal("AccRideAttackBtn"):Hide()
      getglobal("AccRideAttackLeftBtn"):Hide()
    end
  else
    SetAccRideChangeBtnVisible(false)
  end
  if skinDef and skinDef.SummonID and skinDef.SummonID ~= "" and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
    SetAccSummonBtnVisible(true)
    standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "GameOpenSummon", "view", {standby1 = skinId})
  else
    if 0 < AvatarSummonIndex then
      if CurWorld and CurWorld:isRemoteMode() then
        local params = {
          objid = CurMainPlayer:getObjId(),
          summonid = 0
        }
        SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.BUZZ.AVATAR_SUMMON_TOHOST, params)
      else
        CurMainPlayer:avatarSummon(0)
      end
      AvatarSummonIndex = 0
    end
    SetAccSummonBtnVisible(false)
  end
  if getglobal("AccRideChangeBtn"):IsShown() then
    getglobal("AccSummonBtn"):SetPoint("right", "AccRideChangeBtn", "left", -3, 0)
  elseif getglobal("AccRideCallBtn"):IsShown() then
    getglobal("AccSummonBtn"):SetPoint("right", "AccRideCallBtn", "left", -3, 0)
  else
    getglobal("AccSummonBtn"):SetPoint("center", "AccRideCallBtn", "center", 0, 0)
  end
  ShowChangeColorBtn()
  RoleSkin_Helper:SetRoleSkinGeniusBuff()
  if GetInst("MiniUIManager"):IsShown("main_actionExpressionAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("main_actionExpression"):RefreshView()
  end
end

function CSNoticeFrame_OnShow()
  HideAllFrame("CSNoticeFrame", false)
  if not getglobal("CSNoticeFrame"):IsReshow() and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
end

function CSNoticeFrame_OnHide()
  if not getglobal("CSNoticeFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function managePassPortCountDown()
  if gPassPortEndTime < 0 then
    return
  end
  local nowTime = AccountManager:getSvrTime()
  if nowTime == gPassPortLastTime then
    return
  end
  gPassPortLastTime = nowTime
  local timelab = getglobal("PlayMainFramePassPortCountDownFrameTime")
  timelab:SetText(getCountDownTime(gPassPortEndTime))
  local countdown = getglobal("PlayMainFramePassPortCountDownFrame")
  if nowTime >= gPassPortEndTime then
    gPassPortEndTime = -2
    if ClientCurGame and ClientCurGame:isInGame() then
      getglobal("PassPortConfirmBuyFrame"):Show()
    end
    countdown:Hide()
  elseif not countdown:IsShown() then
    countdown:Show()
  end
end

function getCountDownTime(endTime)
  local nowTime = AccountManager:getSvrTime()
  local leftSecond = endTime - nowTime
  if leftSecond <= 0 then
    return GetS(23041, 0, "00:00:00")
  end
  local day, countdown = 0, ""
  if 86400 < leftSecond then
    day = math.floor(leftSecond / 86400)
    leftSecond = leftSecond % 86400
  end
  countdown = countdown .. string.format("%02d:", math.floor(leftSecond / 3600))
  leftSecond = leftSecond % 3600
  countdown = countdown .. string.format("%02d:", math.floor(leftSecond / 60))
  leftSecond = leftSecond % 60
  countdown = countdown .. string.format("%02d", leftSecond)
  return GetS(23041, day, countdown)
end

function OnActorHorseMounted(isMounted)
  if GetClientInfo():isMobile() then
    local itemid = CurMainPlayer:getCurToolID()
    local itemDef = ItemDefCsv:get(itemid)
    if isMounted and not getglobal("MapFrame"):IsShown() and (not itemDef or itemDef ~= nil and itemDef.UseTarget ~= ITEM_USE_GUN) then
      getglobal("AccRideAttackBtn"):Show()
      getglobal("AccRideAttackLeftBtn"):Show()
    else
      getglobal("AccRideAttackBtn"):Hide()
      getglobal("AccRideAttackLeftBtn"):Hide()
    end
  end
end

function BattleIntroShow()
  if CurWorld and CurWorld:isGameMakerRunMode() and not IsUIFrameShown("GameStartShow") then
    GetInst("UIManager"):Open("GameStartShow")
  end
end

function TeamSelectedShow(sec)
  if not CurWorld or not CurWorld:isGameMakerRunMode() then
    return
  end
  if 0 < sec and not IsUIFrameShown("SelectTeam") then
    GetInst("UIManager"):Open("SelectTeam")
  end
  local teamCtrl = GetInst("UIManager"):GetCtrl("SelectTeam")
  if not teamCtrl then
    return
  end
  if 0 < sec then
    teamCtrl:TimeUpdate(sec)
  else
    teamCtrl:RandomBtnClick()
  end
end

function TeamSelectedUpdate(sec)
  if not CurWorld or not CurWorld:isGameMakerRunMode() then
    return
  end
  local teamCtrl = GetInst("UIManager"):GetCtrl("SelectTeam")
  if not teamCtrl or not IsUIFrameShown("SelectTeam") then
    return
  end
  if 0 < sec then
    teamCtrl:TimeUpdate(sec)
  else
    teamCtrl:RandomBtnClick()
  end
end

function ClosePreStartGameFrame()
  if IsUIFrameShown("GameStartShow") then
    GetInst("UIManager"):Close("GameStartShow")
  end
  if IsUIFrameShown("SelectTeam") then
    GetInst("UIManager"):Close("SelectTeam")
  end
end

function CheckSkinCanUse(skinId)
  if skinId == 0 then
    return true
  end
  if skinId == 324 then
    skinId = 323
  end
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  local id_costDefs = AccountManager:get_skincostdef()[skinId]
  local bVipSkin = false
  if id_costDefs then
    local key, costDef = next(id_costDefs)
    if costDef.VipType == 1 then
      bVipSkin = true
    end
  end
  local bVip = GetInst("MembersSysMgr"):IsMember()
  if bVipSkin then
    skinTime = bVip and -1 or 0
  end
  if skinTime == 0 then
    if skinId == 91 then
      skinTime = AccountManager:getAccountData():getSkinTime(90)
    end
    if skinId == 97 then
      skinTime = AccountManager:getAccountData():getSkinTime(96)
    end
  end
  return skinTime ~= 0
end

function VoiceWarnningCallback(warnData)
  print("voice warnning", warnData)
  local isshow = false
  if MessageBox ~= nil and GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    isshow = true
  elseif MessageBox ~= nil and ClientCurGame:isInGame() and GYouMeVoiceMgr:isInChannel(warnData.roomId or 0) ~= 0 then
    isshow = true
  end
  if isshow then
    ShowGameTipsWithoutFilter(GetS(10721))
  else
    print("\232\173\166\229\145\138: \231\142\169\229\174\182\228\184\141\229\156\168\229\175\185\229\186\148\231\154\132\232\175\173\233\159\179\230\136\191\233\151\180\228\184\173\239\188\129")
  end
end

function VoiceMuteCallback(muteInfo)
  print("mute call back", muteInfo)
  ns_data.muteData[1] = 1
  ns_data.muteData[2] = muteInfo.mute_time
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    local delayTime = (ns_data.muteData[2] and {
      ns_data.muteData[2] - getServerNow()
    } or {0})[1]
    print("delay time: ", delayTime)
    if delayTime <= 0 then
      return
    end
    GYouMeVoiceMgr:setMicrophoneMute(true)
    if MessageBox ~= nil then
      ShowGameTipsWithoutFilter(GetS(10724, string.format("%02d:%02d:%02d", math.floor(delayTime / 3600), math.floor(delayTime % 3600 / 60), delayTime % 3600 % 60)))
    end
  elseif ClientCurGame:isInGame() then
    print("server time: ", getServerNow())
    local delayTime = (ns_data.muteData[2] and {
      ns_data.muteData[2] - getServerNow()
    } or {0})[1]
    print("delay time: ", delayTime)
    if delayTime <= 0 then
      return
    end
    local isInRoom = GYouMeVoiceMgr and GYouMeVoiceMgr:isInChannel(muteInfo.roomId or 0) ~= 0
    if GYouMeVoiceMgr then
      GYouMeVoiceMgr:quitRoom()
      MiniLog("hx VoiceMuteCallback", GetMyUin(), debug.traceback())
    end
    if IsInHomeLandMap and IsInHomeLandMap() then
      getglobal("GVoiceJoinRoomBtn"):Hide()
    elseif not UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.INVITE) then
      getglobal("GVoiceJoinRoomBtn"):Hide()
    else
      getglobal("GVoiceJoinRoomBtn"):Show()
    end
    getglobal("MicSwitchBtn"):Hide()
    getglobal("SpeakerSwitchBtn"):Hide()
    if isInRoom and MessageBox ~= nil then
      ShowGameTipsWithoutFilter(GetS(10724, string.format("%02d:%02d:%02d", math.floor(delayTime / 3600), math.floor(delayTime % 3600 / 60), delayTime % 3600 % 60)))
    end
  else
    print("\231\166\129\232\168\128: \231\142\169\229\174\182\228\184\141\229\156\168\229\175\185\229\186\148\231\154\132\232\175\173\233\159\179\230\136\191\233\151\180\228\184\173\239\188\129")
  end
end

function CheckVoiceMuteStatus()
  if get_game_env() >= 10 then
    return true
  end
  if ns_data.muteData then
    if ns_data.muteData[1] == nil then
      if GetMuteFlag == 0 then
        SetGetMuteFlag()
        WWW_GetMuteData(true, function(succ)
          SetGetMuteFlag()
          if not succ or GetInst("TeamVocieManage"):isInTeamVocieRoom() then
          else
            GVoiceJoinRoomBtn_OnClick()
          end
        end)
      end
      return false
    elseif ns_data.muteData[1] == -1 then
      return true
    else
      local delayTime = (ns_data.muteData[2] and {
        ns_data.muteData[2] - getServerNow()
      } or {0})[1]
      if delayTime <= 0 then
        return true
      end
      MessageBox(4, GetS(10724, string.format("%02d:%02d:%02d", math.floor(delayTime / 3600), math.floor(delayTime % 3600 / 60), delayTime % 3600 % 60)))
      return false
    end
  end
  return false
end

function VoiceAccountFreeze(callback, data)
  if IsRoomOwner() then
    threadpool:work(function()
      AccountManager:sendToClientKickInfo(2)
      if not PlatformUtility:isPureServer() then
        SafeCallFunc(GetInst("ArchiveLobbyRecordManager").CacheAddRecord, GetInst("ArchiveLobbyRecordManager"))
      end
      threadpool:wait(0.5)
      callback(data)
    end)
  else
    callback(data)
  end
end

function SetGetMuteFlag()
  GetMuteFlag = (GetMuteFlag + 1) % 2
end

function HasAnyRideOrPet()
  local allpet = GetInst("HomeLandDataManager"):GetAllPetData()
  local hasAnyIdlePet = false
  for _, v in ipairs(allpet) do
    local state = GetStateByServerId(v.pet_server_id, v)
    if state == 0 then
      hasAnyIdlePet = true
      break
    end
  end
  print("i have pet state: ", tostring(hasAnyIdlePet), #allpet)
  return 0 < AccountManager:getAccountData():getHorseNum() or hasAnyIdlePet
end

function UpdateAccRideCallBtnShow()
  local guideControl = GetInst("ForceGuideStepControl")
  local isnotguide = true
  if guideControl and guideControl:IsGuiding() then
    isnotguide = false
  end
  local _show = true
  if isAbroadEvn() then
    _show = IsNeedShowAccRideCallBtn()
  end
  if _show and not isEducationalVersion and CurWorld and CurWorld:getOWID() ~= NewbieWorldId2 and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) and isnotguide then
    getglobal("AccRideCallBtn"):Show()
  else
    getglobal("AccRideCallBtn"):Hide()
  end
  if CurWorld and CurWorld:getOWID() ~= NewbieWorldId and CurWorld:getOWID() ~= NewbieWorldId2 and GetClientInfo():isMobile() and isnotguide then
    if CurMainPlayer:isFlying() then
      if getglobal("AccRideCallBtn"):IsShown() then
        getglobal("AccRideCallBtn"):Hide()
      end
      if getglobal("AccRideChangeBtn"):IsShown() then
        SetAccRideChangeBtnVisible(false)
      end
      if getglobal("AccSummonBtn"):IsShown() then
        SetAccSummonBtnVisible(false)
      end
    else
      if not getglobal("AccRideCallBtn"):IsShown() and CurMainPlayer:getMountType() ~= MOUNT_DRIVE and not MapEditManager:GetIsStartEdit() and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
        local _show = true
        if isAbroadEvn() then
          _show = IsNeedShowAccRideCallBtn()
        end
        if _show and not isEducationalVersion then
          getglobal("AccRideCallBtn"):Show()
        end
      end
      local skinId = GetMyInMapCurSkinId()
      local skinDef = RoleSkinCsv:get(skinId)
      if not getglobal("AccRideChangeBtn"):IsShown() and skinDef and skinDef.ChangeType > 0 and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
        SetAccRideChangeBtnVisible(true)
      end
      if skinDef and skinDef.SummonID and skinDef.SummonID ~= "" then
        SetAccSummonBtnVisible(true)
        standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "GameOpenSummon", "view", {standby1 = skinId})
      else
        SetAccSummonBtnVisible(false)
      end
    end
  end
  if getglobal("AccRideChangeBtn"):IsShown() then
    if getglobal("AccRideCallBtn"):IsShown() then
      getglobal("AccRideChangeBtn"):SetPoint("right", "AccRideCallBtn", "left", -3, 0)
    else
      getglobal("AccRideChangeBtn"):SetPoint("center", "AccRideCallBtn", "center", 0, 0)
    end
  end
  if getglobal("AccRideChangeBtn"):IsShown() then
    getglobal("AccSummonBtn"):SetPoint("right", "AccRideChangeBtn", "left", -3, 0)
  elseif getglobal("AccRideCallBtn"):IsShown() then
    getglobal("AccSummonBtn"):SetPoint("right", "AccRideCallBtn", "left", -3, 0)
  else
    getglobal("AccSummonBtn"):SetPoint("center", "AccRideCallBtn", "center", 0, 0)
  end
end

function AddExpResult(op, result)
  ShowLoadLoopFrame(false)
  if result and result == 1 then
    if op == 1 then
      GetInst("UIManager"):GetCtrl("ShopAdNpc"):RefreshGoodListLogicHandle()
    elseif op == 2 then
      GetInst("UIManager"):GetCtrl("ShopAdNpc"):BuyGoodLogicHandle()
    end
  else
    ShowGameTipsWithoutFilter(GetS(555))
    if op == 1 then
      local info = GetInst("UIManager"):GetCtrl("ShopAdNpc").model:GetManualRefreshGoodInfo()
      standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Refresh", "purchase_failed", {
        standby1 = info.Price,
        standby2 = info.PriceType
      })
    elseif op == 2 then
      local propDef = GetInst("UIManager"):GetCtrl("ShopAdNpc").model:GetCurSelectGoodInfo()
      local eventTb = {
        standby1 = propDef.ItemId,
        standby2 = propDef.ItemNum,
        standby3 = propDef.PriceType
      }
      standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "Buy", "purchase_failed", eventTb)
    end
  end
end

function DoSSTaskDevGoodsGet(uin)
  SandboxLuaMsg.sendToHost("get_dev_goods", {uin = uin})
end

function DoSSTaskNpcShopGoodsGet(_uin, _itemid)
  SandboxLuaMsg.sendToHost("get_npcshop_goods", {uin = _uin, itemid = _itemid})
end

function OnMpClientEnterGame()
  uploadSkinInfo()
  uploadHorseInfo()
end

function CheckSkinCanUse(skinId)
  if skinId == 0 then
    return true
  end
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  local id_costDefs = AccountManager:get_skincostdef()[skinId]
  local bVipSkin = false
  if id_costDefs then
    local key, costDef = next(id_costDefs)
    if costDef.VipType == 1 then
      bVipSkin = true
    end
  end
  local bVip = GetInst("MembersSysMgr"):IsMember()
  if bVipSkin then
    skinTime = bVip and -1 or 0
  end
  if skinTime == 0 then
    if skinId == 91 then
      skinTime = AccountManager:getAccountData():getSkinTime(90)
    end
    if skinId == 97 then
      skinTime = AccountManager:getAccountData():getSkinTime(96)
    end
  end
  return skinTime ~= 0
end

function uploadSkinInfo()
  print("call uploadSkinInfo")
  local accountData = AccountManager:getAccountData()
  local Account = accountData.Account
  local leveldb = accountData.leveldb
  local BillDataSvr = Account.BillDataSvr
  local RoleSkinNum = BillDataSvr.RoleSkinNum
  local RoleSkinInfo = BillDataSvr.RoleSkinInfo
  local tbSkin = {}
  local now = getServerTime()
  local skinCostDef = AccountManager:get_skincostdef()
  
  local function isVipSkin(skinId)
    local id_costDefs = skinCostDef[skinId]
    if id_costDefs then
      local key, costDef = next(id_costDefs)
      if costDef.VipType == 1 then
        return 1
      end
    end
    return 0
  end
  
  print("call uploadSkinInfo 1 now:", now)
  if RoleSkinInfo then
    for key, tbInfo in pairs(RoleSkinInfo) do
      local ExpireTime = tbInfo.ExpireTime
      print("uploadSkinInfo skininfo1:", tbInfo)
      if ExpireTime < 0 or now < ExpireTime then
        table.insert(tbSkin, {
          id = tbInfo.SkinID,
          vip = isVipSkin(tbInfo.SkinID)
        })
      end
    end
  end
  local exRoleSkinInfo = leveldb.RoleSkinInfo
  if exRoleSkinInfo then
    for key, tbInfo in pairs(exRoleSkinInfo) do
      print("uploadSkinInfo skininfo2:", tbInfo)
      local ExpireTime = tbInfo.ExpireTime
      if ExpireTime < 0 or now < ExpireTime then
        table.insert(tbSkin, {
          id = tbInfo.SkinID,
          vip = isVipSkin(tbInfo.SkinID)
        })
      end
    end
  end
  print("uploadSkinInfo:", tbSkin)
  local tbInfo = {
    skins = tbSkin,
    vip = GetInst("MembersSysMgr"):IsMember()
  }
  if CurMainPlayer then
    CurMainPlayer:UploadCheckInfo2Host(4, table2json(tbInfo))
  end
end

function uploadHorseInfo()
  if AccountManager and AccountManager.getAccountData then
    local horses = AccountManager:getAccountData():getHorse_all()
    local horse_ids = {}
    for i = 1, #horses do
      local horse_info = horses[i]
      if isShapeShiftHorse and not isShapeShiftHorse(horse_info.RiderID) then
        horse_ids[#horse_ids + 1] = horse_info.RiderID + horse_info.RiderLevel
      end
    end
    if CurMainPlayer then
      CurMainPlayer:UploadCheckInfo2Host(5, table2json(horse_ids))
    end
  end
end

function doExchangeItemResult(type, result)
  ShowLoadLoopFrame(false)
  if result == 1 then
    if type == 1 then
      GetInst("UIManager"):GetCtrl("ShopAdNpc"):ShowBuyGood()
    end
  else
    ShowGameTips(GetS(9286), 3)
  end
end

function OnBuyAdShopResult(tabId, goodId, result)
  ShowLoadLoopFrame(false)
  if result and result == 1 then
    GetInst("UIManager"):GetCtrl("ShopAdNpc"):ProcessBuyLogicSuccess(tabId, goodId)
  else
    ShowGameTipsWithoutFilter(GetS(555))
    local propDef = GetInst("UIManager"):GetCtrl("ShopAdNpc").model:GetCurSelectGoodInfo()
    local eventTb = {
      standby1 = propDef.ItemId,
      standby2 = propDef.ItemNum,
      standby3 = propDef.PriceType
    }
    standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "Buy", "purchase_failed", eventTb)
  end
end

function startMapTeleport(telContent)
  print("call startMapTeleport", telContent)
  if isAbroadEvn() and SocialRoomMatchService and SocialRoomMatchService:IsPartyGameMatching() then
    SocialRoomMatchService:OnReceiveMatchFinish(telContent)
    return
  end
  local playerUin = AccountManager:getUin()
  if AccountManager:getMultiPlayer() > 0 and GetIsHost(playerUin) then
    ShowLoadLoopFrame2(true, "startMapTeleport", 3, GetS(111717))
    threadpool:delay(2, function()
      ShowLoadLoopFrame2(false, "startMapTeleport")
      AccountManager:sendToClientKickInfo(2)
      GetInst("CloudPortalInterface"):StartTransfer(telContent)
    end)
  else
    GetInst("CloudPortalInterface"):StartTransfer(telContent)
  end
end

function PlayMainActivityAwakenBtn_OnShow()
  standReportEvent("1003", "AWAKEN_RELEASE_MOVIE", "ReleaseButton", "view")
end

local tick = 0

function stopActorInviteAct()
  tick = tick + 1
  if not (not (tick < 9) and CurMainPlayer and CurMainPlayer.getLocoMotion) or not CurMainPlayer.getBody then
    return
  end
  tick = 0
  local loc = CurMainPlayer:getLocoMotion()
  local body = CurMainPlayer:getBody()
  local x, y, z = loc.m_Position.x, loc.m_Position.y, loc.m_Position.z
  local lastPos = {
    x = 0,
    y = 0,
    z = 0
  }
  lastPos.x = loc.m_TickPosition.m_LastTickPos.x
  lastPos.y = loc.m_TickPosition.m_LastTickPos.y
  lastPos.z = loc.m_TickPosition.m_LastTickPos.z
  if AccountManager and 0 < AccountManager:getMultiPlayer() and (x ~= lastPos.x or y ~= lastPos.y or z ~= lastPos.z) and body.clearAction and body.isPlayingSkinAct and body:isPlayingSkinAct() then
    body:clearAction()
  end
end

function PlayMainRoomMatchBtn_OnClick()
  standReportEvent("1003", "QUICK_REPLACE_ROOM", "ReplaceIcon", "click")
  GetInst("MatchPartyInterface"):OpenReMatchUI()
end

function Show_PlayMainAskAddFriend()
  if ClientCurGame and ClientCurGame:isInGame() and not friendservice.showAskAddFriend and friendservice.popMsg[1] then
    if GetGameSetData_IgnoreFriendAdd() == 2 or CurWorld:isGameMakerMode() then
      RemoveAskAddFriendPop()
      return
    end
    if getkv("noShowAddFriendFrameDate") == nil or CanShowAskAddFriendFrame() then
      friendservice.showAskAddFriend = true
      if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
        standReportEvent("1003", "ADD_FRIENDS", "-", "view")
      else
        standReportEvent("1001", "ADD_FRIENDS", "-", "view")
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/userInfoInteract",
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp"
      })
      local data = friendservice.popMsg[1]
      data.disableOperateUI = true
      GetInst("MiniUIManager"):OpenUI("main_addfriend", "miniui/miniworld/userInfoInteract", "main_addfriendAutoGen", data)
    end
  end
end

function GetChangeColorSkinID()
  local changeColorSkinID = {}
  if CurMainPlayer then
    local baseSkinId = GetMyInMapCurSkinId()
    local skinDef = RoleSkinCsv:get(baseSkinId)
    if skinDef and skinDef.ChangeSkinID and skinDef.ChangeSkinID ~= "" then
      local changeSkinTab = split(skinDef.ChangeSkinID, ",")
      for _, value in ipairs(changeSkinTab) do
        local splitData = split(value, "_")
        if next(splitData) and splitData[2] then
          table.insert(changeColorSkinID, tonumber(splitData[2]) or 0)
        end
      end
    end
  end
  return changeColorSkinID
end

function CanShowChangeColorBtn(skinid)
  if skinid == 323 or skinid == 324 then
    return false
  end
  return true
end

function ShowChangeColorBtn()
  if ClientCurGame and ClientCurGame:isInGame() then
    local ishad = false
    local changeColorSkinID = GetChangeColorSkinID()
    for _, value in ipairs(changeColorSkinID) do
      local skinTime = AccountManager:getAccountData():getSkinTime(value)
      if skinTime == -1 then
        ishad = true
        break
      end
    end
    local IllusionEffect = ""
    if CurMainPlayer then
      local baseSkinId = GetMyInMapCurSkinId()
      local skinDef = RoleSkinCsv:get(baseSkinId)
      if skinDef then
        IllusionEffect = skinDef.IllusionEffect
      end
      ishad = ishad and CanShowChangeColorBtn(baseSkinId)
    end
    if ishad and IllusionEffect == "" then
      getglobal("AccChangeColorBtn"):Show()
      if getglobal("AccRideChangeBtn"):IsShown() then
        getglobal("AccChangeColorBtn"):SetPoint("right", "AccRideChangeBtn", "left", -3, 0)
      elseif getglobal("AccRideCallBtn"):IsShown() then
        getglobal("AccChangeColorBtn"):SetPoint("right", "AccRideCallBtn", "left", -3, 0)
      else
        getglobal("AccChangeColorBtn"):SetPoint("center", "AccRideCallBtn", "center", 0, 0)
      end
      local showEffect = true
      local noshowDate = getkv("first_change_color_skin_day")
      if noshowDate then
        local secondOfToday = os.time({
          day = noshowDate.day,
          month = noshowDate.month,
          year = noshowDate.year,
          hour = 23,
          min = 59,
          sec = 59
        })
        if secondOfToday > AccountManager:getSvrTime() then
          showEffect = false
        else
          showEffect = true
        end
      end
      if showEffect then
        getglobal("AccChangeColorBtnEffect"):SetUVAnimation(100, true)
        setkv("first_change_color_skin_day", os.date("*t", getServerTime()))
      else
        getglobal("AccChangeColorBtnEffect"):Hide()
      end
      standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "GameOpenSkinChange", "view")
    else
      getglobal("AccChangeColorBtn"):Hide()
    end
  end
end

function AccChangeColorBtn_OnClick()
  local seatSkinId = 0
  local seatID = AccountManager:avatar_seat_current()
  local seatInfo = GetInst("ShopDataManager"):GetSkinSeatInfo(seatID)
  seatInfo = seatInfo or GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  if seatInfo then
    seatSkinId = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo.def)
  end
  if CurMainPlayer and ClientCurGame:isInGame() then
    local skinId = GetMyInMapCurSkinId()
    local skinDef = RoleSkinCsv:get(skinId)
    if skinDef then
      local changeColorSkinID = 0
      changeColorSkinID = skinDef.ChangeOrder or 0
      if 0 < changeColorSkinID then
        local skinTime = AccountManager:getAccountData():getSkinTime(changeColorSkinID)
        if skinTime ~= -1 then
          local allChangeColorSkin = GetChangeColorSkinID()
          for _, value in ipairs(allChangeColorSkin) do
            local skinTime = AccountManager:getAccountData():getSkinTime(value)
            if skinTime == -1 then
              changeColorSkinID = value
              break
            end
          end
        end
        local model = AccountManager:getRoleModel()
        local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), changeColorSkinID)
        local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
        if player then
          if seatSkinId ~= 0 and seatSkinId == changeColorSkinID then
            local seatID = AccountManager:avatar_seat_current()
            if seatID and 0 < seatID then
              local code, uSeatInfo = AccountManager:avatar_seat_info(seatID)
              if code == ErrorCode.OK then
                CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob(), tostring(seatID or ""))
              else
                CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
              end
            else
              CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
            end
          else
            CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
          end
        end
        UpdataActionShow()
        standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "GameOpenSkinChange", "click")
        if getglobal("AccChangeColorBtnEffect"):IsShown() then
          getglobal("AccChangeColorBtnEffect"):Hide()
        end
      end
    end
  end
end

local activityVisualCfgMgrConfigBtnLink

function ShowToActivityFrame()
  getglobal("ToActivityFrame"):Hide()
  local showTime = getkv("__EntryToActivityShow__")
  local isCanShow = not showTime or showTime < getServerTime()
  if isCanShow then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc then
      if worldDesc.worldtype == 1 or worldDesc.worldtype == 4 then
        GetEntryToActivityConfig()
      else
        getglobal("ToActivityFrame"):Hide()
      end
    end
  end
end

function GetEntryToActivityConfig()
  local function callfun(config)
    if not config then
      return
    end
    if not ClientCurGame or not ClientCurGame:isInGame() then
      return
    end
    if config.EntryToActivity then
      local isInTime = CheckActivityTime(config.EntryToActivity.rangeTime)
      local isInSetVer = CheckActivityVersion(config.EntryToActivity.minVersion, config.EntryToActivity.maxVersion)
      local toActivityFrame = getglobal("ToActivityFrame")
      if isInTime and isInSetVer then
        standReportEvent("1012", "MINI_INMAP_POP", "-", "view", {
          cid = tostring(G_GetFromMapid())
        })
        toActivityFrame:Show()
        local content = config.EntryToActivity.content or ""
        content = "#ccccccc" .. content .. "#n"
        local decTex = getglobal("ToActivityFrameDec")
        decTex:SetText(content)
        local btnTitle = config.EntryToActivity.btnTitle or ""
        getglobal("ToActivityFrameJumpBtnTitle"):SetText(btnTitle)
        local btnLink = config.EntryToActivity.btnLink or ""
        activityVisualCfgMgrConfigBtnLink = btnLink
        local h = decTex:GetTotalHeight()
        decTex:SetHeight(h)
        local frameH = toActivityFrame:GetHeight()
        if h > frameH + 10 then
          toActivityFrame:SetHeight(h + 10)
        end
      else
        toActivityFrame:Hide()
      end
    end
  end
  
  local key = "EntryToActivity"
  local tb = GetInst("VisualCfgMgr"):GetCfg(key) or {}
  if not tb[key] then
    GetInst("VisualCfgMgr"):ReqCfg(key, function(code, ret)
      if code == 0 then
        tb = GetInst("VisualCfgMgr"):GetCfg(key) or {}
        if tb[key] and callfun then
          callfun(tb[key])
        end
      end
    end)
  else
    callfun(tb[key])
  end
end

function JumpToActivityBtn_OnClick()
  if activityVisualCfgMgrConfigBtnLink then
    local num = tonumber(activityVisualCfgMgrConfigBtnLink)
    if num and g_jump_ui_switch[num] then
      local param = {}
      if num == 76 then
        param.comeFrom = 2
      end
      g_jump_ui_switch[num](param)
    else
      open_http_link(activityVisualCfgMgrConfigBtnLink)
    end
    standReportEvent("1012", "MINI_INMAP_POP", "Button", "click", {
      cid = tostring(G_GetFromMapid())
    })
  end
end

function ToActivityClose_OnClick()
  getglobal("ToActivityFrame"):Hide()
  local nowNum = getServerTime()
  local t = os.date("*t", nowNum + 86400)
  local nextShow = os.time({
    year = t.year,
    month = t.month,
    day = t.day,
    hour = 0,
    min = 0,
    sec = 0
  })
  setkv("__EntryToActivityShow__", nextShow)
  standReportEvent("1012", "MINI_INMAP_POP", "Close", "click", {
    cid = tostring(G_GetFromMapid())
  })
end

function CheckActivityTime(configRangeTime)
  if not configRangeTime or type(configRangeTime) ~= "table" or #configRangeTime ~= 2 then
    return
  end
  local startTime = tonumber(configRangeTime[1] / 1000)
  local endTime = tonumber(configRangeTime[2] / 1000)
  if startTime and endTime then
    local now = getServerTime()
    local isInTime = startTime <= now and endTime >= now
    return isInTime
  end
  return nil
end

function CheckActivityVersion(_minVersion, _maxVersion)
  local curVersion = GetClientInfo():GetClientVersion()
  local _min = _minVersion
  local _max = _maxVersion
  local minVer = _min and _min ~= "" and GetClientInfo():clientVersionFromStr(_min) or nil
  local maxVer = _max and _max ~= "" and GetClientInfo():clientVersionFromStr(_max) or nil
  minVer = tonumber(minVer)
  maxVer = tonumber(maxVer)
  local isInSetVer = false
  if minVer and maxVer then
    isInSetVer = curVersion >= minVer and curVersion <= maxVer
  elseif minVer and not maxVer then
    isInSetVer = curVersion >= minVer
  elseif not minVer and maxVer then
    isInSetVer = curVersion <= maxVer
  elseif not minVer and not maxVer then
    isInSetVer = true
  end
  return isInSetVer
end

function PlayMainHP_OnHide()
  if getglobal("PlayerArmorBar") then
  end
  HpBarFrame_ShowArmorBar(false)
end

function PlayMainHP_OnShow()
  if LuaInterface and LuaInterface:shouldUseNewHpRule() then
    HpBarFrame_ShowArmorBar(true)
  else
    HpBarFrame_ShowArmorBar(false)
  end
end

function PlayMainStrength_OnHide()
  if getglobal("PlayerPerseveranceBar") then
  end
  HpBarFrame_ShowPerBar(false)
end

function PlayMainStrength_OnShow()
  if LuaInterface and LuaInterface:shouldUseNewHpRule() then
    HpBarFrame_ShowPerBar(true)
  else
    HpBarFrame_ShowPerBar(false)
  end
end

function ShowEnterMapAnim()
  threadpool:work(function()
    while true do
      if not (getglobal("PlayMainFrame"):IsShown() and CurMainPlayer) or getglobal("LoadingFrame"):IsShown() or not CurMainPlayer:getBody():checkEntityRes() then
        threadpool:wait(0.01)
      elseif isAbroadEvn() then
        CurMainPlayer:playAnim(SEQ_ENTERWORLD)
        threadpool:delay(5.5, function()
          if CurMainPlayer and CurMainPlayer:getBody() and CurMainPlayer:getBody():hasAnimPlaying(SEQ_ENTERWORLD) then
            CurMainPlayer:playAnim(SEQ_STAND)
          end
        end)
        return
      else
        CurMainPlayer:playAnim(SEQ_ENTERWORLD)
        return
      end
    end
  end)
end

function OldUITipsHackItem_MouseLeave()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    if getglobal("MItemTipsFrame"):GetClientID() > 0 then
      return
    end
    CurSelectGridIndex = -1
    HideMTipsInfo()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_item_tips_close)
  end
end

function DisabledExecute()
  if CurMainPlayer and CurMainPlayer:getLivingAttrib() and (CurMainPlayer:getLivingAttrib():hasBuff(1021) or CurMainPlayer:getLivingAttrib():getBuffEffectBankInfo(2034)) then
    return true
  end
  return false
end

function SetAccSummonBtnVisible(visible)
  if visible then
    getglobal("AccSummonBtn"):Show()
  else
    getglobal("AccSummonBtn"):Hide()
  end
  if GetInst("MiniUIManager"):GetUI("DeveloperUIRoot") then
    GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("AccSummonBtn"), visible)
  end
end

function AccSummonBtn_OnClick()
  if CurMainPlayer then
    if CurMainPlayer:isSleeping() or CurMainPlayer:isRestInBed() then
      CurMainPlayer:dismountActor()
      if CurMainPlayer:isShapeShift() then
        getglobal("AccRideAttackBtn"):Hide()
        getglobal("AccRideAttackLeftBtn"):Hide()
      end
    end
    local skinId = GetMyInMapCurSkinId()
    local skinDef = RoleSkinCsv:get(skinId)
    standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "GameOpenSummon", "click", {standby1 = skinId})
    if skinDef and skinDef.SummonID and skinDef.SummonID ~= "" then
      local summonList = split(skinDef.SummonID, ",")
      AvatarSummonIndex = AvatarSummonIndex + 1
      AvatarSummonIndex = AvatarSummonIndex > #summonList and 0 or AvatarSummonIndex
      if 0 < AvatarSummonIndex then
        local summonID = summonList[AvatarSummonIndex]
        local def = SummonDefCsv:get(summonID)
        if def then
          local summonTip = def.SummonTip
          local summonAct = def.SummonAction
          local summoneffect = def.SummonEffect
          local summonSound = def.SummonSound
          CurMainPlayer:getBody():setAnimSwitchIsCall(true)
          ActorComponentCallModule(CurMainPlayer, "EffectComponent", "playBodyEffectByName", summoneffect)
          if CurMainPlayer then
            CurMainPlayer:switchActView()
            threadpool:delay(0.01, function()
              CurMainPlayer:playAnim(SEQ_AVATAT_SUMMON)
            end)
          end
        end
      else
        ShowGameTips(GetS(30515))
        if CurWorld and CurWorld:isRemoteMode() then
          local params = {
            objid = CurMainPlayer:getObjId(),
            summonid = 0
          }
          SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.BUZZ.AVATAR_SUMMON_TOHOST, params)
        else
          CurMainPlayer:avatarSummon(0)
        end
      end
    end
  end
end

function AvatarSummonEvent()
  if not CurMainPlayer then
    return
  end
  local skinId = GetMyInMapCurSkinId()
  local skinDef = RoleSkinCsv:get(skinId)
  if skinDef and skinDef.SummonID and skinDef.SummonID ~= "" then
    local summonList = split(skinDef.SummonID, ",")
    if 0 < AvatarSummonIndex then
      CurMainPlayer:getBody():setAnimSwitchIsCall(false)
      local summonID = summonList[AvatarSummonIndex]
      local def = SummonDefCsv:get(summonID)
      if def then
        local summonTip = def.SummonTip
        local summoneffect = def.SummonEffect
        local summonSound = def.SummonSound
        if ActorComponentCallModule then
          ActorComponentCallModule(CurMainPlayer, "SoundComponent", "playSound", "summon." .. summonSound, 1, 1)
        else
          CurMainPlayer:playSound("summon." .. summonSound, 1, 1)
        end
        ActorComponentCallModule(CurMainPlayer, "EffectComponent", "stopBodyEffectForTrigger", summoneffect)
        if CurWorld and CurWorld:isRemoteMode() then
          local params = {
            objid = CurMainPlayer:getObjId(),
            summonid = summonID
          }
          SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.BUZZ.AVATAR_SUMMON_TOHOST, params)
        else
          CurMainPlayer:avatarSummon(summonID)
        end
        ShowGameTips(summonTip)
      end
    end
  end
end

function AutoRoleEquip(worldid, uin)
  local cloud = "NotCloud"
  if ClientMgr and ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    cloud = "Cloud"
  end
  local ret = getkv("FristEnterWorldAutoRoleEquip" .. worldid .. uin .. cloud) or false
  if ret then
    return
  end
  local success = false
  for i = 1, MAX_SHORTCUT do
    local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
    local itemid = ClientBackpack:getGridItem(grid_index)
    if 0 < itemid then
      local itemDef = ToolDefCsv:get(itemid)
      if itemDef then
        local itemType = itemDef.Type
        if itemType == 16 then
          itemType = 12
        end
        local index = -1
        if 8 <= itemType and itemType <= 12 then
          if itemType == 8 then
            index = 0
          elseif itemType == 9 then
            index = 1
          elseif itemType == 10 then
            index = 2
          elseif itemType == 11 then
            index = 3
          end
          if 0 <= index then
            CurMainPlayer:moveItem(grid_index, 7000, 1)
            CurMainPlayer:moveItem(7000, 8000 + index, 1)
            success = true
          end
        end
      end
    end
  end
  if success then
    setkv("FristEnterWorldAutoRoleEquip" .. worldid .. uin .. cloud, true)
  end
end

local PtrRotation = {
  [1] = {angle = -90},
  [2] = {angle = 0},
  [3] = {angle = 90},
  [4] = {angle = 150}
}

local function isShowWaterPressureGuage()
  if MainPlayerAttrib == nil then
    return false
  end
  local itemid = MainPlayerAttrib:getEquipItem(EQUIP_SLOT_TYPE.EQUIP_HEAD)
  if itemid == 11642 or itemid == 11645 then
    return true
  end
  return false
end

function CheckShowWaterPressureGuage()
  local showWaterPressureGauges = isShowWaterPressureGuage()
  if showWaterPressureGauges then
    getglobal("WaterPressureGauges"):Show()
  else
    getglobal("WaterPressureGauges"):Hide()
  end
end

function CheckShowThermometerFrame()
  local guideControl = GetInst("ForceGuideStepControl")
  local isnotguide = true
  if guideControl and guideControl:IsGuiding() then
    isnotguide = false
  end
  local isShowTempMode = WorldMgr and WorldMgr:isShowTempMode() or false
  local isTemperatureActive = WorldMgr and WorldMgr:GetWorldTemperatureActive() or false
  if isShowTempMode == true and isTemperatureActive == true and isnotguide then
    if MainPlayerAttrib == nil then
      GetInst("MiniUIManager"):CloseUI("thermometerFrameAutoGen")
      return
    end
    if not GetInst("MiniUIManager"):IsShown("thermometerFrameAutoGen") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/adventure"
      })
      GetInst("MiniUIManager"):OpenUI("thermometerFrame", "miniui/miniworld/adventure", "thermometerFrameAutoGen", {})
    elseif GetInst("MiniUIManager"):GetCtrl("thermometerFrame") then
      GetInst("MiniUIManager"):GetCtrl("thermometerFrame"):onShow()
    end
  elseif GetInst("MiniUIManager"):IsShown("thermometerFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("thermometerFrameAutoGen")
    return
  end
end

function CheckShowDigProFrame()
  if CurMainPlayer == nil then
    return
  end
  local playerControl = tolua.cast(CurMainPlayer, "PlayerControl")
  local isShow = false
  local Ctrl
  if CurMainPlayer:getPCControl() then
    Ctrl = CurMainPlayer:getPCControl()
  elseif CurMainPlayer:getTouchControl() then
    Ctrl = CurMainPlayer:getTouchControl()
  end
  if Ctrl and Ctrl:isShowDigProgress() then
    isShow = true
  end
  if isShow == true and playerControl and playerControl:getDigProgress() >= 0 then
    if MainPlayerAttrib then
      if not GetInst("MiniUIManager"):IsShown("digproFrameAutoGen") then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/adventure"
        })
        GetInst("MiniUIManager"):OpenUI("digproFrame", "miniui/miniworld/adventure", "digproFrameAutoGen", {})
      elseif GetInst("MiniUIManager"):GetCtrl("digproFrame") then
        GetInst("MiniUIManager"):GetCtrl("digproFrame"):onShow()
      end
    elseif GetInst("MiniUIManager"):IsShown("digproFrameAutoGen") then
      GetInst("MiniUIManager"):CloseUI("digproFrameAutoGen")
      return
    end
  elseif GetInst("MiniUIManager"):IsShown("digproFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("digproFrameAutoGen")
    return
  end
end

function ReplaceItemIdToItemName(desc)
  if desc == nil or desc == "" then
    return ""
  else
    local _, count = desc:gsub("%@item%_", "")
    print(count)
    local resultDesc = desc
    if 0 < count then
      for i = 1, count do
        local _, resultCount = resultDesc:gsub("%@item%_", "")
        if 0 < resultCount then
          local itemIdString = resultDesc:match("%@item%_.-%#")
          if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
            local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
            local itemDef = ItemDefCsv:get(itemId)
            local repleaseName = itemDef and itemDef.Name or ""
            repleaseName = "%#c0aba1d" .. repleaseName .. "%#n"
            local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName)
            resultDesc = repleaseDesc
          end
        end
      end
    end
    return resultDesc
  end
end

function WaterPressureGauges_onTick()
  if MainPlayerAttrib == nil then
    return
  end
  local waterpressure = MainPlayerAttrib:getWaterPressure()
  if 4 < waterpressure then
    waterpressure = 4
  end
  if waterpressure < 1 then
    waterpressure = 1
  end
  local config = PtrRotation[waterpressure]
  local waterpressureptr = getglobal("WaterPressPtr")
  waterpressureptr:SetAngle(config.angle)
end

function MiscSwitchBtnTemplate_OnClick()
end

function MiscTip_OnLoad()
end

function MiscTip_OnShow()
  getglobal("MiscTipTipBg"):SetBlendAlpha(0.6)
  getglobal("MiscTipTipBgArrow"):SetBlendAlpha(0.6)
end

function MiscTip_OnUpdate()
end

function SpeakerTip_OnLoad()
end

function SpeakerTip_OnShow()
  getglobal("SpeakerTipTipBg"):SetBlendAlpha(0.6)
  getglobal("SpeakerTipTipBgArrow"):SetBlendAlpha(0.6)
end

function SpeakerTip_OnUpdate()
end

function MiscFrameTip_OnShow()
  local richText = getglobal("MiscFrameTipRichTxt")
  richText:SetText(GetS(111286))
end

function MiscFrameTip_OnUpdate()
end

function MiscTipMiscCtrl_OnClick()
  if GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):MiscTipMiscCtrl_OnClick()
  end
end

function MiscTipMiscAll_OnClick()
  if GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):MiscTipMiscAll_OnClick()
  end
end

function MiscTipMiscTeam_OnClick()
  if GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):MiscTipMiscTeam_OnClick()
  end
end

function SpeakerTipSpeakerCtrl_OnClick()
  if GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):SpeakerTipSpeakerCtrl_OnClick()
  end
end

function SpeakerTipSpeakerAll_OnClick()
  if GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):SpeakerTipSpeakerAll_OnClick()
  end
end

function SpeakerTipSpeakerTeam_OnClick()
  if GetInst("GameVoiceManage") then
    GetInst("GameVoiceManage"):SpeakerTipSpeakerTeam_OnClick()
  end
end

function ShowUseEmitterUI()
  if not GetInst("MiniUIManager"):IsShown("ManualEmitterMain") then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common"
    })
    GetInst("MiniUIManager"):OpenUI("ManualEmitterMain", "miniui/miniworld/adventure", "ManualEmitterMainAutoGen", {disableOperateUI = true})
  else
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ManualEmitterMain")
    if ctrl then
      ctrl:UpdateItemIcon(1, 1, 1)
    end
  end
end

function HideUseEmitterUI()
  GetInst("MiniUIManager"):CloseUI("ManualEmitterMainAutoGen")
end

function SurviveGameEnterSubscibeMsgHandle()
  local function playerCloseUINet(content)
    local ui = content.uiName
    
    if ui == "MobInteractBackpack" then
      GetInst("UIManager"):Close("MobInteractBackpack")
    end
  end
  
  netHandle.playerCloseUIHandle = SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.PLAYER_CLOSE_UI, playerCloseUINet)
  
  local function actorShowExchangeItem(content)
    local actorId = content.actorId
    if CurWorld and actorId then
      local mob = CurWorld:getActorMgr():findMobByWID(actorId)
      if mob then
        local exchangeItem = content.exchangeItem or 0
        local exchangeNum = content.exchangeNum or 0
        local saleItem = content.saleItem or 0
        local saleNum = content.saleNum or 0
        local tick = content.tick or -1
        local isActor = content.isActor
        if isActor == nil then
          isActor = false
        end
        mob:getBody():setHeadExchangeDisplayIcon(exchangeItem, saleItem, isActor, exchangeNum, saleNum, tick)
      end
    end
  end
  
  netHandle.actorShowExchangeItemHandle = SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.SHOW_EXCHANGE_ITEM_ICON, actorShowExchangeItem)
  
  local function actorShowHeadIconByPath(content)
    local actorId = content.actorId
    if CurWorld and actorId then
      local mob = CurWorld:getActorMgr():findMobByWID(actorId)
      if mob then
        local imageResPath = content.imageResPath or 0
        local imageResUVName = content.imageResUVName or 0
        local imageWidth = content.imageWidth or 0
        local imageHeight = content.imageHeight or 0
        mob:getBody():setHeadIconByPath(imageResPath, imageResUVName, imageWidth, imageHeight)
      end
    end
  end
  
  netHandle.actorShowHeadIconByPathHandle = SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.SHOW_HEAD_ICON_BY_PATH, actorShowHeadIconByPath)
  
  local function playerExploreTask()
    if ClientCurGame and ClientCurGame:isInGame() then
      if not CurMainPlayer then
        return
      end
      local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
      if not playerExploreTaskMgr.lastPos then
        playerExploreTaskMgr.lastPos = {
          x = x,
          y = y,
          z = z
        }
      end
      local lastPos = playerExploreTaskMgr.lastPos
      local moveDist = math.floor(math.sqrt((x - lastPos.x) * (x - lastPos.x) + (z - lastPos.z) * (z - lastPos.z)) / 100)
      playerExploreTaskMgr.lastPos = {
        x = x,
        y = y,
        z = z
      }
      if CurWorld and CurWorld.getBiomeType then
        local biometype = CurWorld:getBiomeType(math.floor(x / 100), math.floor(z / 100))
        userTaskReportedGlobal(-1, UserTaskReportType_EXPLORE, biometype, moveDist, 60)
      end
    end
  end
  
  local px, py, pz = CurMainPlayer:getPosition(0, 0, 0)
  playerExploreTaskMgr.lastPos = {
    x = px,
    y = py,
    z = pz
  }
  playerExploreTaskMgr.timer = threadpool:timer(2592000, 60, playerExploreTask, nil)
  DriftBottlePullContent()
  netHandle.surviveReport = SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.SURVIVE_REPORT, SurviveTaskReportInGame)
  
  local function drfitBottleGet(content)
    local uin = AccountManager:getUin()
    local _, str = DriftBottleGetContent(nil, uin)
    local retContent = {
      str = str,
      uin = uin,
      spawnType = content.spawnType,
      x = content.x,
      y = content.y,
      z = content.z
    }
    SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.Survive.DRIFTBOTTLE_GETHOST, retContent)
  end
  
  netHandle.driftBottleGet = SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.DRIFTBOTTLE_GET, drfitBottleGet)
  
  local function manualEmitterUpdate(content)
    if not CurWorld then
      return
    end
    if not WorldMgr then
      return
    end
    if not content then
      return
    end
    local type = content.type
    local uin = content.uin
    local x = content.x
    local y = content.y
    local z = content.z
    local player = WorldMgr:getPlayerByUin(uin)
    if not player then
      return
    end
    local pos = WCoord:new_local()
    pos.x = x
    pos.y = y
    pos.z = z
    if CurWorld:isRemoteMode() then
      if type == 1 then
        player:mountEmitter(pos)
      elseif type == 2 then
        player:disMountEmitterClient(pos)
      elseif type == 3 then
        player:operateManualEmitterClient(pos)
      end
    elseif type == 2 then
      player:disMountEmitter(pos)
    elseif type == 3 then
      player:operateManualEmitter(pos)
    end
  end
  
  netHandle.manualEmitter = SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.MANUAL_EMITTER, manualEmitterUpdate)
  
  local function DragonFlowerAttack(content)
    if not CurWorld then
      return
    end
    if not WorldMgr then
      return
    end
    if not content then
      return
    end
    local x = content.x
    local y = content.y
    local z = content.z
    local angle = content.angle
    local pos = WCoord:new_local()
    pos.x = x
    pos.y = y
    pos.z = z
    CurWorld:dragonFlowerAttack(angle, pos)
  end
  
  netHandle.voidDragonFlowerAttack = SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.VOID_DRAGON_FLOWER_ATTACK, DragonFlowerAttack)
end

function SurviveGameLeaveUnSubscibeMsgHandle()
  if netHandle.playerCloseUIHandle then
    SandboxLuaMsg:unSubscibeMsgHandle(netHandle.playerCloseUIHandle)
    netHandle.playerCloseUIHandle = nil
  end
  if netHandle.actorShowExchangeItemHandle then
    SandboxLuaMsg:unSubscibeMsgHandle(netHandle.actorShowExchangeItemHandle)
    netHandle.actorShowExchangeItemHandle = nil
  end
  if netHandle.actorShowHeadIconByPathHandle then
    SandboxLuaMsg:unSubscibeMsgHandle(netHandle.actorShowHeadIconByPathHandle)
    netHandle.actorShowHeadIconByPathHandle = nil
  end
  if playerExploreTaskMgr.timer then
    playerExploreTaskMgr.timer = nil
    playerExploreTaskMgr.lastPos = nil
    threadpool:kick(playerExploreTaskMgr.timer)
  end
  if netHandle.surviveReport then
    SandboxLuaMsg:unSubscibeMsgHandle(netHandle.surviveReport)
    netHandle.surviveReport = nil
  end
  if netHandle.driftBottleGet then
    SandboxLuaMsg:unSubscibeMsgHandle(netHandle.driftBottleGet)
    netHandle.driftBottleGet = nil
  end
  if netHandle.manualEmitter then
    SandboxLuaMsg:unSubscibeMsgHandle(netHandle.manualEmitter)
    netHandle.manualEmitter = nil
  end
  if netHandle.voidDragonFlowerAttack then
    SandboxLuaMsg:unSubscibeMsgHandle(netHandle.voidDragonFlowerAttack)
    netHandle.voidDragonFlowerAttack = nil
  end
end

function ComboAtkTimer_Show(param)
  if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() then
    local uiNode = GetInst("MiniUIManager"):GetUI("ComboAtkTimerAutoGen")
    if uiNode then
      uiNode.ctrl.model:SetIncomingParam({disableOperateUI = true, waitTime = param})
      if GetInst("MiniUIManager"):IsShown("ComboAtkTimerAutoGen") then
        uiNode:onRenew()
      else
        GetInst("MiniUIManager"):ShowUI("ComboAtkTimerAutoGen")
      end
    else
      GetInst("MiniUIManager"):OpenUI("ComboAtkTimerFramePage", "miniui/miniworld/adventure", "ComboAtkTimerAutoGen", {disableOperateUI = true, waitTime = param})
    end
  end
end

function ComboAtkTimer_Close()
  GetInst("MiniUIManager"):HideUI("ComboAtkTimerAutoGen")
end

local isAlreadyReport = false

function FirstEnterGameDelayReportEvent()
  threadpool:delay(5, function()
    if CurWorld and ReportPlayGameToFirebase then
      ReportPlayGameToFirebase(CurWorld:getOWID())
    end
    print("AppFlyerEvent Map5S map_open_5s", isAlreadyReport)
    if not isAlreadyReport then
      isAlreadyReport = true
      StatisticsTools:appsFlyer("map_open_5s")
      print("AppFlyerEvent map_open_5s report_success")
    end
  end)
end

local view_order = {
  0,
  3,
  2,
  1,
  4
}
local view_model_to_id = {
  [0] = 1,
  [1] = 3,
  [2] = 2,
  [3] = 4,
  [4] = 5
}

local function getNextViewMode(viewmode)
  local nextindex = 1
  for i, mode in ipairs(view_order) do
    if mode == viewmode then
      nextindex = i + 1
      break
    end
  end
  if nextindex > #view_order then
    nextindex = 1
  end
  return view_order[nextindex]
end

function ChangeViewBtn_OnClick()
  local oldmode = GetClientInfo():getGameData("view")
  local nextMode = getNextViewMode(oldmode - 1)
  local nextid = view_model_to_id[nextMode]
  standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "View", "click", {standby1 = nextMode})
  TickBtnOnClick_ViewSet(nextid)
end

function AddItemHistoryToFile(id)
  local owid = CurWorld:getOWID()
  local mapId = CurWorld:getCurMapID()
  local path = "data/" .. "ItemGetHistory/w" .. owid .. "/" .. "m_" .. mapId
  local localData = GetInst("LocalDataManager"):CreatePlayerData("root", path):GetDataChunk()
  local historystr = localData.historystr
  local history = {}
  if historystr == nil or historystr == "" then
    historystr = ""
  end
  for value in string.gmatch(historystr, "[^,]+") do
    table.insert(history, tonumber(value))
  end
  for _, value in ipairs(history) do
    if value == id then
      return
    end
  end
  table.insert(history, id)
  local addStr = table.concat(history, ",")
  localData.historystr = addStr
end

function AddItemHistoryToClient(id, playerID)
  AddItemHistoryToFile(id)
end

function AddItemHistory(id, playerID)
  if CurWorld == nil then
    return
  end
  local param = {itemID = id, objID = playerID}
  if playerID == CurMainPlayer:getObjId() then
    AddItemHistoryToFile(id)
  else
    SandboxLuaMsg.sendToClient(playerID, SANDBOX_LUAMSG_NAME.Survive.BLOCK_TOOLBOX_HISTORY, param)
  end
end

function CheckItemHistory(id)
  if CurWorld == nil then
    return
  end
  local owid = CurWorld:getOWID()
  local mapId = CurWorld:getCurMapID()
  local path = "data/" .. "ItemGetHistory/w" .. owid .. "/" .. "m_" .. mapId
  local localData = GetInst("LocalDataManager"):CreatePlayerData("root", path):GetDataChunk()
  local historystr = localData.historystr
  local history = {}
  if historystr == nil or historystr == "" then
    return false
  end
  for value in string.gmatch(historystr, "[^,]+") do
    table.insert(history, tonumber(value))
  end
  for _, value in ipairs(history) do
    if value == id then
      return true
    end
  end
  return false
end

function Playmain_OnEasyModeGuideCheck(deathTimes)
  if not CurWorld then
    return
  end
  local bNeverShowAgain = CurWorld:IsEasyGuideTipsNeverShow()
  if bNeverShowAgain then
    return
  end
  local str = GetS(86056)
  if deathTimes == 1 then
    str = GetS(86071)
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("MessageBoxCheckBox", "miniui/miniworld/MessageBox", "MessageBoxCheckBoxAutoGen", {
    content = str,
    checkBoxFunc = function()
      bNeverShowAgain = not bNeverShowAgain
      CurWorld:setEasyGuideTipsNeverShow(bNeverShowAgain)
    end,
    sureFunc = function()
      if WorldMgr then
        local isAdvantureMode = WorldMgr:isSurviveMode() and not WorldMgr:isExtremityMode()
        local otherPlayerNum = ClientCurGame and ClientCurGame.getNumPlayerBriefInfo and ClientCurGame:getNumPlayerBriefInfo() or 0
        local isSingleGame = AccountManager and AccountManager.getMultiPlayer and AccountManager:getMultiPlayer() == 0
        local bShowSwitchDiffBtn = isAdvantureMode and (isSingleGame or IsRoomOwner()) and otherPlayerNum == 0
        if bShowSwitchDiffBtn then
          WorldMgr:surviveGameToggleDiffMode()
          RefreshStrengthConsumptionCfg()
          ShowGameTips(GetS(86058))
        else
          ShowGameTips("multiplayer mode can't toggle diff mode!!!")
        end
      end
    end,
    cancelFunc = function()
    end,
    tipTxt = GetS(30135),
    ignoreCheckBoxKV = true,
    fullScreen = {Type = "Normal", bkgName = "n12"}
  })
end

function UpdateMicSwitchBtnTexture()
  local icon = getglobal("MicSwitchBtnIcon")
  if ClientMgr:getGameData("micswitch") == 0 then
    icon:SetTexUV("icon_voice_no")
    icon:SetSize(38, 37)
  else
    icon:SetTexUV("icon_voice")
    icon:SetSize(22, 32)
  end
end

function UpdateSpeakerSwitchBtnTexture()
  local icon = getglobal("SpeakerSwitchBtnIcon")
  if ClientMgr:getGameData("speakerswitch") == 0 then
    icon:SetTexUV("icon_horn_no")
  else
    icon:SetTexUV("icon_horn")
  end
end

function GVoiceMicSwitch(isOpen)
  if ClientMgr:getGameData("micswitch") == 0 then
    local rst = GYouMeVoiceMgr:setMicrophoneMute(false)
    if rst == -2 then
      ShowGameTips(GetS(1207), 3)
    end
  else
    GYouMeVoiceMgr:setMicrophoneMute(true)
  end
  voiceManager.IsLocalOperateMacAndSpeaker = true
end

function GVoiceSpeakerSwitch(isOpen)
  local result
  if GetClientInfo():getGameData("speakerswitch") == 0 then
    print("GVoiceSpeakerSwitch \230\137\147\229\188\128\230\137\172\229\163\176\229\153\168")
    result = 1
    YouMeVoiceMgr:setSpeakerMute(false)
  else
    print("GVoiceSpeakerSwitch \229\133\179\233\151\173\230\137\172\229\163\176\229\153\168")
    result = 0
    YouMeVoiceMgr:setSpeakerMute(true)
  end
  voiceManager.IsLocalOperateMacAndSpeaker = true
  return result
end

function SetVoiceTipsInfo(uvName)
  getglobal("VoiceTipsFrameIcon"):SetTexUV(uvName)
  if string.find(uvName, "icon_voice_no") ~= nil then
    getglobal("VoiceTipsFrame"):SetSize(82, 80)
  elseif string.find(uvName, "icon_voice") ~= nil then
    getglobal("VoiceTipsFrame"):SetSize(60, 82)
  else
    getglobal("VoiceTipsFrame"):SetSize(82, 82)
  end
  getglobal("VoiceTipsFrameIcon"):SetBlendAlpha(1)
  if not getglobal("VoiceTipsFrame"):IsShown() then
    getglobal("VoiceTipsFrame"):Show()
  end
end

function ShowChangeViewBtn()
  if not isAbroadEvn() then
    return
  end
  local cvBtn = getglobal("ChangeViewBtn")
  if cvBtn and not cvBtn:IsShown() then
    cvBtn:Show()
  end
end

function HideChangeViewBtn()
  if not isAbroadEvn() then
    return
  end
  local cvBtn = getglobal("ChangeViewBtn")
  if cvBtn and cvBtn:IsShown() then
    cvBtn:Hide()
  end
end
