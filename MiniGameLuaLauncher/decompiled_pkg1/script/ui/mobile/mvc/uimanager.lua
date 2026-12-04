EnableDynamicLoadFile = true
local UIManager = Class("UIManager")
local instance
local getglobal = _G.getglobal

function UIManager:GetInst()
  if instance == nil then
    instance = ClassList.UIManager.instance()
  end
  return instance
end

function UIManager:Init()
  self.uiCtrlOpenList = {}
  self.uiCtrlCloseList = {}
  self.uiHiddenFrameStack = {}
  self.animList = {}
  self.animTickTime = 0.03
  self.animSumTickTime = 0
end

local tbUiNeedPkgConfig = {
  ShopMountsWarehouse = "Otherfun",
  FriendCloudArchive = "Otherfun",
  UnactiveCloudArchive = "Otherfun",
  HomeChestFrame = "Otherfun",
  ResourceShop = "Otherfun",
  ArchiveUseAction = "Otherfun",
  LuckSquareGame = "Otherfun",
  ModsLib = "Otherfun",
  MyModsEditorFrame = "Otherfun",
  ShopARFactory = "Otherfun",
  shopgashapon = "Otherfun",
  shopadvert = "Otherfun",
  HomelandShop = "Otherfun",
  PetExplore = "Otherfun",
  BeanReward = "Otherfun",
  comCompetition_homepage = "Otherfun",
  pvp_homepage = "Otherfun",
  MapDescShare = "Otherfun",
  DeveloperParticleLib = "Particles",
  bgmusic_select = "Sounds",
  DeveloperSoundLib = "Sounds",
  DeveloperMobEdit = "Extentity",
  AllModelSelector = "Extentity",
  Material = "Textureres"
}
_G.UINeedPkgConfig = tbUiNeedPkgConfig
_G.FuncNeedPkgConfig = {}

function UIManager:CheckUINeedPkg(uiName)
  if not _G.IsSmallPkg then
    return true
  end
  local key = tbUiNeedPkgConfig[uiName]
  if not key then
    MiniLog("lsj CheckUINeedPkg cant find key", uiName)
    return true
  end
  return self:CheckIncrementPkg(key)
end

function UIManager:CheckFuncNeedPkgs(pkgs)
  if not _G.IsSmallPkg then
    return true
  end
  if type(pkgs) ~= "table" then
    MiniLog("CheckFuncNeedPkgs pkgs is not table.........")
    return true
  end
  for _, key in ipairs(pkgs) do
    if not self:CheckIncrementPkg(key) then
      return false
    end
  end
  return true
end

function UIManager:CheckIncrementPkg(key)
  if not key then
    MiniLog("CheckIncrementPkg------ key is nil")
    return true
  end
  local pkginfo = ModuleResMgr:GetPkgInfoByKey(string.lower(key))
  if not pkginfo or pkginfo.titleStrId == 0 then
    MiniLog("lsj CheckUINeedPkg cant find pkginfo", uiName)
    return true
  end
  if pkginfo.curState == PKG_ST_LOADED then
    return true
  end
  if pkginfo.curState == PKG_ST_DOWNLOAD_SUCCESS or pkginfo.curState == PKG_ST_BIN_MERGING then
    ShowGameTips(GetS(9262))
    return false
  end
  
  local function getProgressDesc(pkginfo)
    local msg = ""
    local strProp = string.format("%0.1f", pkginfo.progress * 100)
    msg = msg .. GetS(32103, strProp) .. "#n"
    local remainsize = (1 - pkginfo.progress) * pkginfo.fileSize / 1048576
    local sizeT = string.format("#cfa7a0f%.1fM#n", remainsize)
    msg = msg .. "\n" .. GetS(55386, sizeT)
    return msg
  end
  
  if pkginfo.curState == PKG_ST_NEED_DOWNLOAD or pkginfo.curState == PKG_ST_DOWNLOADING or pkginfo.curState == PKG_ST_INIT or pkginfo.curState == PKG_ST_LOCAL_FILE or pkginfo.curState == PKG_ST_YIELD then
    if IsStandAloneMode() then
      ShowGameTips(GetS(25832), 3)
      return
    end
    local msg = GetS(55279, GetS(pkginfo.titleStrId)) .. [[


]]
    local dlgId = 72
    local callback
    local rptInfo = {
      cid = tostring(G_GetFromMapid()),
      standby1 = key
    }
    rptInfo.standby3 = tostring(pkginfo.progress)
    if pkginfo.curState == PKG_ST_NEED_DOWNLOAD then
      rptInfo.standby2 = 3
      if 0 < pkginfo.progress then
        msg = msg .. getProgressDesc(pkginfo)
      else
        local sizeT = string.format("%.1fM", pkginfo.fileSize / 1048576)
        msg = msg .. GetS(55384, sizeT)
      end
      
      function callback()
        standReportEvent("9946", "RESOURCE_LACK_POPUP", "Confrim-Button", "click", rptInfo)
        ModuleResMgr:DownloadPkgByKey(key)
        ShowModuleResDownloader({
          effectindex = pkginfo.index
        })
      end
    elseif pkginfo.curState == PKG_ST_INIT or pkginfo.curState == PKG_ST_LOCAL_FILE or pkginfo.curState == PKG_ST_YIELD then
      rptInfo.standby2 = 1
      dlgId = 73
      msg = msg .. getProgressDesc(pkginfo)
      
      function callback()
        standReportEvent("9946", "RESOURCE_LACK_POPUP", "Confrim-Button", "click", rptInfo)
        ShowModuleResDownloader()
      end
    else
      rptInfo.standby2 = 4
      dlgId = 73
      msg = msg .. getProgressDesc(pkginfo)
      
      function callback()
        standReportEvent("9946", "RESOURCE_LACK_POPUP", "Confrim-Button", "click", rptInfo)
        ShowModuleResDownloader()
      end
    end
    msg = msg .. [[

#c888888(]] .. GetS(55385) .. [[
)

]]
    MessageBox(dlgId, msg, callback, nil, false, false, true)
    standReportEvent("9946", "RESOURCE_LACK_POPUP", "-", "view", rptInfo)
    return false
  end
  return true
end

function UIManager:IsPkgLoaded(key)
  if not _G.IsSmallPkg then
    MiniLog("[IsPkgLoaded]is not small pkg")
    return true
  end
  if not key then
    MiniLog("[IsPkgLoaded]key is nil")
    return true
  end
  local pkginfo = ModuleResMgr:GetPkgInfoByKey(string.lower(key))
  if not pkginfo or pkginfo.titleStrId == 0 then
    MiniLog("[IsPkgLoaded]cant find pkginfo,key=", key)
    return true
  end
  if pkginfo.curState == PKG_ST_LOADED then
    return true
  end
  MiniLog("[IsPkgLoaded]is not loaded,key=", key)
  return false
end

function UIManager:ShowWithPkgCheck(uiName)
  if not self:CheckUINeedPkg(uiName) then
    return false
  end
  local obj = getglobal(uiName)
  if obj then
    obj:Show()
    return true
  end
  return false
end

function UIManager:Open(uiName, param)
  if not self:CheckUINeedPkg(uiName) then
    return false
  end
  local uiCtrl, uiIndex = self:GetCtrl(uiName, "uiCtrlOpenList")
  if uiCtrl and not uiCtrl.view.root:IsShown() then
    self:Close(uiName)
    uiCtrl = nil
  end
  if not uiCtrl then
    uiCtrl, uiIndex = self:GetCtrl(uiName, "uiCtrlCloseList")
    if uiCtrl and uiIndex then
      self:DeleteFromCloseList(uiIndex)
      self:AddToOpenList(uiCtrl)
      if param then
        uiCtrl.model:SetIncomingParam(param)
      end
    else
      if EnableDynamicLoadFile then
        local uiPath = self:GetPath(uiName)
        if not HasUIFrame(uiName) then
          GameUI:ParseUIInXml(uiPath)
        end
      end
      uiCtrl = self:CreateCtrl(uiName, param)
      if not uiCtrl then
        MiniLog("uiCtrl is nil, check lua file loaded uiName=", uiName)
        return
      end
      self:CreateModel(uiName, uiCtrl)
      self:CreateView(uiName, uiCtrl)
      self:AddToOpenList(uiCtrl)
      if uiCtrl.super then
        uiCtrl.super:Start()
      end
      uiCtrl:Start()
    end
    uiCtrl.view.root:Show()
    if uiCtrl.super then
      uiCtrl.super:Refresh()
    end
    uiCtrl:Refresh(true)
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushUIViewToHistory(uiName, uiCtrl, true)
    end
  end
  return true
end

function UIManager:Close(uiName)
  local uiCtrl, uiIndex = self:GetCtrl(uiName, "uiCtrlOpenList")
  if uiCtrl and uiIndex then
    uiCtrl.view.root:Hide()
    self:DeleteFromOpenList(uiIndex)
    self:AddToCloseList(uiCtrl)
    if uiCtrl.super then
      uiCtrl.super:Reset()
    end
    uiCtrl:Reset()
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PopUIViewHistory(uiName)
    end
  end
end

function UIManager:Show(uiName)
  local uiCtrl, uiIndex = self:GetCtrl(uiName, "uiCtrlOpenList")
  if uiCtrl and not uiCtrl.view.root:IsShown() then
    self:Hide(uiName)
    uiCtrl = nil
  end
  if not uiCtrl then
    uiCtrl, uiIndex = self:GetCtrl(uiName, "uiCtrlCloseList")
    if uiCtrl and uiIndex then
      self:DeleteFromCloseList(uiIndex)
      self:AddToOpenList(uiCtrl)
      uiCtrl.view.root:Show()
      if uiCtrl.super then
        uiCtrl.super:Refresh()
      end
    end
  end
end

function UIManager:Hide(uiName)
  local uiCtrl, uiIndex = self:GetCtrl(uiName, "uiCtrlOpenList")
  if uiCtrl and uiIndex then
    uiCtrl.view.root:Hide()
    self:DeleteFromOpenList(uiIndex)
    self:AddToCloseList(uiCtrl)
    if uiCtrl.super then
      uiCtrl.super:Reset()
    end
  end
end

function UIManager:HideAll()
  for i = #self.uiCtrlOpenList, 1, -1 do
    local aCtrl = self.uiCtrlOpenList[i]
    if not tolua.isnull(aCtrl.view.root) then
      aCtrl.view.root:Hide()
    end
    if aCtrl.super then
      aCtrl.super:Reset()
    end
    table.remove(self.uiCtrlOpenList, i)
    self:AddToCloseList(aCtrl)
  end
end

function UIManager:DelCtrl(uiName)
  local uiCtrl, uiIndex = self:GetCtrl(uiName, "uiCtrlOpenList")
  if uiCtrl and uiIndex then
    uiCtrl.view.root:Hide()
    self:DeleteFromOpenList(uiIndex)
    if uiCtrl.super then
      uiCtrl.super:Reset()
    end
  end
  local uiCtrl, uiIndex = self:GetCtrl(uiName, "uiCtrlCloseList")
  if uiCtrl and uiIndex then
    uiCtrl.view.root:Hide()
    self:DeleteFromCloseList(uiIndex)
    if uiCtrl.super then
      uiCtrl.super:Reset()
    end
  end
end

function UIManager:GetCtrl(uiName, listName)
  if listName then
    if self[listName] and 0 < #self[listName] then
      for i = 1, #self[listName] do
        local aCtrl = self[listName][i]
        local ctrlName = uiName .. "Ctrl"
        if aCtrl and aCtrl.className == ctrlName then
          return aCtrl, i
        end
      end
    else
    end
  else
    for i = 1, #self.uiCtrlOpenList do
      local aCtrl = self.uiCtrlOpenList[i]
      local ctrlName = uiName .. "Ctrl"
      if aCtrl and aCtrl.className == ctrlName then
        return aCtrl, i
      end
    end
    for i = 1, #self.uiCtrlCloseList do
      local aCtrl = self.uiCtrlCloseList[i]
      local ctrlName = uiName .. "Ctrl"
      if aCtrl and aCtrl.className == ctrlName then
        return aCtrl, i
      end
    end
  end
  return nil
end

function UIManager:GetOpenCtrl(uiName)
  for i = 1, #self.uiCtrlOpenList do
    local aCtrl = self.uiCtrlOpenList[i]
    local ctrlName = uiName .. "Ctrl"
    if aCtrl and aCtrl.className == ctrlName then
      return aCtrl, i
    end
  end
  return nil
end

function UIManager:GetCurCtrl()
  local list = self.uiCtrlOpenList
  local curIndex = #list
  local ctrl = list[curIndex]
  return ctrl
end

function UIManager:Push2HiddenFrame(uiName, bOnlyHide, mvcParam)
  if bOnlyHide == nil then
    bOnlyHide = true
  end
  local frame = getglobal(uiName)
  if frame then
    local bshow = frame:IsShown()
    local node = {}
    local mvcFrame = self:GetCtrl(uiName)
    node.uiName = uiName
    node.bshow = bshow
    node.bOnlyHide = bOnlyHide
    node.mvcParam = mvcParam
    if bshow then
      if mvcFrame then
        if bOnlyHide then
          self:Hide(uiName)
        else
          self:Close(uiName)
        end
      else
        frame:Hide()
      end
    end
    table.insert(self.uiHiddenFrameStack, node)
  end
end

function UIManager:PopLastFrame()
  local len = #self.uiHiddenFrameStack
  if 0 < len then
    local node = self.uiHiddenFrameStack[len]
    local bshow = node.bshow
    local bOnlyHide = node.bOnlyHide
    local uiName = node.uiName
    local mvcFrame = self:GetCtrl(uiName)
    if bshow then
      if mvcFrame then
        if bOnlyHide then
          self:Show(uiName)
        else
          self:Open(uiName, node.mvcParam)
        end
      else
        getglobal(uiName):Show()
      end
    end
    table.remove(self.uiHiddenFrameStack, len)
  end
end

function UIManager:CreateCtrl(uiName, param)
  local uiCtrlName = uiName .. "Ctrl"
  if not ClassList[uiCtrlName] then
    MiniLog("UIManager:CreateCtrl(uiName,param) exception", debug.traceback())
    MiniLog("UIManager:CreateCtrl ERROR:", uiName, param)
    return
  end
  local uiCtrl = ClassList[uiCtrlName]:Create(param)
  return uiCtrl
end

function UIManager:CreateView(uiName, uiCtrl)
  local uiViewName = uiName .. "View"
  local uiView = ClassList[uiViewName]:Create({
    define = uiCtrl.define
  })
  uiCtrl.super.view = uiView
  uiCtrl.view = uiView
  return uiView
end

function UIManager:CreateModel(uiName, uiCtrl)
  local uiModelName = uiName .. "Model"
  local uiModel = ClassList[uiModelName]:Create({
    define = uiCtrl.define
  })
  uiCtrl.super.model = uiModel
  uiCtrl.model = uiModel
  return uiModel
end

function UIManager:AddToOpenList(uiCtrl)
  table.insert(self.uiCtrlOpenList, uiCtrl)
end

function UIManager:AddToCloseList(uiCtrl)
  table.insert(self.uiCtrlCloseList, uiCtrl)
end

function UIManager:DeleteFromOpenList(uiIndex)
  table.remove(self.uiCtrlOpenList, uiIndex)
end

function UIManager:DeleteFromCloseList(uiIndex)
  table.remove(self.uiCtrlCloseList, uiIndex)
end

function F12_RELOAD(name_)
  if GetInst("UIManager") then
    GetInst("UIManager"):DelCtrl(name_)
  end
end

function UIManager:InitXmlPathList()
  self.uiXmlPathList = {
    {
      path = "ui/mobile/qrcode/QRCodeScanner.xml",
      name = "ARUnlockResultFrame|ECommercialMiniCoinRewardFrame"
    },
    {
      path = "ui/mobile/selectrole.xml",
      name = "InputRoleNameFrame|SelectRoleFrame|SelectRoleView"
    },
    {
      path = "ui/mobile/lobby.xml",
      name = "ArchiveBackupGuide|ArchiveBox|ArchiveBox|ArchiveBtn|ArchiveFilterFrame|BackgroundFrame|Comment|CreateArchive|GongNengFrame|GongNengFrame7k7kBlueVipBtn|GongNengFrameActivityGNBtn|GongNengFrameFriendBtn|GongNengFrameGameDataBtn|GongNengFrameModBtn|GongNengFrameQQBlueVipBtn|GongNengFrameSetGNBtn|GongNengFrameStoreGNBtn|InteractiveBtn|LobbyFrame|LobbyFrameCloseBtn|MiniWorksArchiveInfoFrame|MiniWorksMapCommentBox|MiniWorksMapCommentBoxCommentFunc|MiniWorksMapCommentBoxIntroduce|CodeBtn|MiniWorksShareMapFrame|MiniWorksShareMapFrameArchive|MiniWorksShareMapFrameBox|MultiLangSelectFrame|MultiLangSelectHelpFrame|OwCommentBox|SelectMapLangFrame|ShareArchiveInfoFrame|ShareBtn|ShareListBox|VideoConversionFrame|WorldBackupFrame|WorldBackupMsgBox|parentCheck"
    },
    {
      path = "ui/mobile/createworld.xml",
      name = "CreateWorldFrame|RegulationsTipsFrame"
    },
    {
      path = "ui/mobile/advancedset.xml",
      name = "AdvancedSetFrame|ChooseFlatTypeFrame"
    },
    {
      path = "ui/mobile/map.xml",
      name = "MapFrame"
    },
    {
      path = "ui/mobile/testmodel.xml",
      name = "TestmodelFrame"
    },
    {
      path = "ui/mobile/misc.xml",
      name = "AntiAddictMsgFrame"
    },
    {
      path = "ui/mobile/multiplayerlobby.xml",
      name = "MultiplayerLobbyFrame"
    },
    {
      path = "ui/mobile/achievement.xml",
      name = "ARTWORK|AchievementBtn|AchievementDecs|AchievementFrame|AchievementIconInfo|AchievementLine"
    },
    {
      path = "ui/mobile/playmain.xml",
      name = "AccRideAttackBtn|AccRideAttackLeftBtn|AccRideCallBtn|AccRideChangeBtn|AdventureNoteBtn|ArchiveGradeBtn|ArchiveGradeFinishBtn|BallChargeFrame|BattleBtn|BattleCountDownFrame|BattlePrepareFrame|CSNoticeFrame|CSStateNoticeFrame|CharacterActionBtn|CharacterActionRedTag|ChickenEnergyFrame|ColoreSelected|ColoreSelectedFrame|Compass|ExtremityTipsFrame|GVoiceGuide|GVoiceJoinRoomBtn|GasInfo|GunMagazine|GunMagazineChangeBtn|PaintChangeFrame|PaintChangeBtn|ItemUseEffect|KillInfoFrame|MicSwitchBtn|Mobile_Circle_VehicleControlFrame|Mobile_Rect_VehicleControlFrame|Mobile_VehicleShortCut|MultiChatBtn|MultiPlayerInfo|OpenGame|OverLookArrowFrame|PC_VehicleControlFrame|PC_VehicleShortCut|PcGuideKeySightMode|PcGuideKeyTips|PhysxTipsFrame|PlayAchievementBtn|PlayLeftGongNeng|PlayMainFrame|PlayShortcut|PlayerBuff|PlayerDuqiBar|PlayerExpBar|PlayerFoodLevelBar|PlayerHPBar|PlayerStrengthBar|PlayerOxygenBar|ReceiveVoiceBtn|RideChargeFrame|RideHpFrame|RocketUIFrame|ScreenEffectFrame|SetSightingTelescopeBtn|SpeakerSwitchBtn|StarDuqiZhao|SurvivalGameNovice|TaskTrackFrame|ToolShortcut|UIHideFrame|VehicleCurSpeed|VehicleCurSpeedUnit|VehicleState|VehicleTipsFrame|VoiceTipsFrame"
    },
    {
      path = "ui/mobile/backpack.xml",
      name = "BPSearchBox|BackpackFrame|CreateBackpackFrame|CreateBox|CreateBox|GiftPackFrame|GiftPackFrameItemList|GiftPackFrameTitle|MiniProductBox"
    },
    {
      path = "ui/mobile/roleattr.xml",
      name = "BackpackFrameMakeFrame|MiniProductBox|RoleAttrFrame|RoleFrame"
    },
    {
      path = "ui/mobile/craftingtable.xml",
      name = "CraftingTableFrame|NormalProductBox"
    },
    {
      path = "ui/mobile/chatframe.xml",
      name = "ChatContentFrame|ChatContentText|ChatInputBox|ChatInputFrame"
    },
    {
      path = "ui/mobile/HomelandFarmTipFrame.xml",
      name = "HomelandFarmTipFrame"
    },
    {
      path = "ui/mobile/storagebox.xml",
      name = "EncryptFrame|EncryptFrameTitle|EncryptNumber|MoveProgressBar|MoveProgressBarFrame|MoveProgressTex|StorageBoxFrame|SensorDistanceFrame"
    },
    {
      path = "ui/mobile/repair.xml",
      name = "RepairFrame|RepairStuffBox|WaitRepairBox"
    },
    {
      path = "ui/mobile/enchant.xml",
      name = "ChooseEnchantFrame|EnchantAttrTipsFrame|EnchantBottomBox|EnchantFrame|EnchantRandomBox|EnchantTopBox"
    },
    {
      path = "ui/mobile/buff.xml",
      name = "BuffFrame"
    },
    {
      path = "ui/mobile/instance.xml",
      name = "BossHpFrame|InstanceTaskFrame|IntroduceFrame|MonumentFrame|PlotFrame"
    },
    {
      path = "ui/mobile/guide.xml",
      name = "BlackBorderFrame|GuideFingerFrame|GuideFontFrame|GuideGrayBkgFrame|GuideHollowShade|GuideHollowTex|GuideHollowTex|GuideOperateFrame|GuideTargetFrame|GuideTaskFrame|GuideTipsFrame|NoviceAwardFrame|NoviceGuideEndFrame|NoviceStoryFrame|PCGuideOperateFrame|PCInstructionsFrame|TaskFrame|TaskGetEffectFrame|TaskTipsFrame"
    },
    {
      path = "ui/mobile/room.xml",
      name = "CloudServerPassWordFrame|CreatRoomMapFrame|CreatRoomSetFrame|CreatRoomTypeFrame|CreateRoomArchiveBox|CreateRoomArchiveBox|CreateRoomFrame|CreateRoomTestPCSpeedBtn|LinkRoomPassWordFrame|MapMapBox|MapRoomBox|RoomFrame|RoomFrameInfo|RoomFrameNoMapTips|RoomRoomBox"
    },
    {
      path = "ui/mobile/convert.xml",
      name = "AutoUseCoinSwitch|BeanConvertFrame|StarConvertFrame"
    },
    {
      path = "ui/mobile/npctrade.xml",
      name = "NpcTradeFrame"
    },
    {
      path = "ui/mobile/account.xml",
      name = "OursValidateFrame|AccountLoginFrame|AccountLoginFrameFaceBookLoginBtn|AccountLoginFrameLoginBtn|AccountLoginTipsFrame|AccountSecuritySettingsBtn|ActivateAccountFrame|ActivateAccountFrameActivateBtn|ActiveTipsFrame|BindingFaceBookGoogleFrame|BindingPhoneEmailFrame|Check4399AccountFrame|EmailValidateFrame|Login4399Frame|LoginSafetyCheckFrame|PhoneValidateFrame|SecuritySettingContent|TipsTemplate"
    },
    {
      path = "ui/mobile/friend.xml",
      name = "SearchFriendFrame|AddingFriends|ApplyAddFrame|BlackListPanel|ChatEmojiFrame|ChatEmojiFrameMask|FollowingPlayerActionFrame|FollowingPlayerActionFrameMask|FollowingPlayers|FriendFrame|FriendHelpFrame|FriendQRCodeFrame|MyFriends|MyGroups|NearbyFriends|QQAuthorizeBox|QQAuthorizeEmpty|RecentPlaymate"
    },
    {
      path = "ui/mobile/interactive.xml",
      name = "Achive|AdjustTeamBtn|AllMuteSwitch|Attention|AttentionBox|DownAchiveBox|Fans|FansBox|FriendChatBox|FriendUIFrame|MicSwitch|Mute5Minutes|MuteInfinitely|NoneMute|RandSpawnModeSwitch|RoomBlacklistView|RoomChatBox|RoomDisableItemSwitch|RoomInviteFriend|RoomInviteFriendBox|RoomInviteGroup|RoomInviteGroupBox|RoomManageView|RoomPermissionRentToggle|RoomUIFrame|RoomUIFrameFuncOptionCSAuthority|RoomUIFrameRoomName|RoomUIHelpBox|RoomUIHelpFrame|RoomVoiceSwitch|SpeakerSwitch|MusicPlayerSwitch"
    },
    {
      path = "ui/mobile/archivegrade.xml",
      name = "ArchiveGradeFrame"
    },
    {
      path = "ui/mobile/ride.xml",
      name = "AccRideCall|AccRideCallBox|AccRideCallFrame|EquipRideBox|RideFrame"
    },
    {
      path = "ui/mobile/battle.xml",
      name = "BattleDeathFrame|BattleEndFrame"
    },
    {
      path = "ui/mobile/homechest.xml",
      name = "ConfirmAgainOpenFruitFrame|ExpCursorTex|ExpTex|FriendChestBox|FriendExpCursorTex|FriendExptex|GoodsBox|GoodsItem|HomeChestFrame|HomeChestGuideFrame|LoveProgressTex|OpenFruitFrame|PurchaseItem"
    },
    {
      path = "ui/mobile/pokedex.xml",
      name = "PokedexFrame|PokedexSeries|PokedexSeriesBox|PokedexType|PokedexTypeBox"
    },
    {
      path = "ui/mobile/createworldrule.xml",
      name = "CreateWorldRuleFrame|WorldRuleBox"
    },
    {
      path = "ui/mobile/activity4399.xml",
      name = "Activity4399Frame"
    },
    {
      path = "ui/mobile/vipqq.xml",
      name = "SuperVipQQFrame|VipQQBtnTipsPC|VipQQFrame|VipQQHelpTips|VipQQHelpTipsMobile"
    },
    {
      path = "ui/mobile/debug_menu.xml",
      name = "DebugMenuFrame"
    },
    {
      path = "ui/mobile/debug_camera.xml",
      name = "DebugCameraFrame"
    },
    {
      path = "ui/mobile/debug_cutscene.xml",
      name = "DebugCutSceneFrame"
    },
    {
      path = "ui/mobile/share.xml",
      name = "GamesharingFrame|MiniWorkShareFrame|ScreenshotStyleFrame|ShareOnGetItem|ShareOnOptionMenuFrame|ShareOnScreenshot|ShareActivityFrame|ShareFriendPayQrCodeFrame"
    },
    {
      path = "ui/mobile/miniworks.xml",
      name = "AttentionConnoisseur|AttentionConnoisseurBox|ChosenArchive|ChosenArchiveBox|CollectArchive|CollectArchiveBox|ConnoisseurArchive|ConnoisseurArchiveBox|EvaluationInvite|EvaluationInviteBox|MainArchiveBox|MapActivityArchiveBox|MaterialInfoFrame|MaterialInfoFrameMask|Materials|MiniWorksFrame|MiniWorksFrameChosen|MiniWorksFrameConnoisseur|MiniWorksFrameMapActivity|MiniWorksFrameMaterial|MiniWorksFramePlayer|MiniWorksFrameReview|MiniWorksFrameSearch1DelBtn|MiniWorksFrameSearch1SwitchBtn|MiniWorksFrameSearch1SwitchBtnBkg|MiniWorksFrameSearch1SwitchBtnIcon|MiniWorksFrameSearch1SwitchBtnType|MiniWorksHelpFrame|MiniWorksSelfCenterAttentionConnoisseurPage|MiniWorksSelfCenterEvaluationInvitePage|MiniWorksSelfCenterHomePage|MiniWorksSelfCenterProductionPage|MiniWorksSelfCenterPurchasePage|MiniWorksSelfCenterSubscribePage|PlayerArchiveBox|PlayerArchiveBoxPlayerMapsRefresh|ProductionPageInfoFrame|ProductionPageMapBox|ProductionPageMapFrame|ReviewArchive|ReviewArchiveBox|ReviewArchiveBox|ReviewArchiveBox|ReviewArchiveBox|SearchArchive|SearchArchiveBox|SearchArchiveBoxHistoryRecord|SearchArchiveBoxHotRecommend|SearchAuthor|SearchHotWord|SearchRecord|SubscribePageBox|Theme|ThemeArchive|ThemeArchiveBox|ThemeListBox|WaitDownMapFrame|WorksHelpBox"
    },
    {
      path = "ui/mobile/mapmaterial.xml",
      name = "MapMaterialFrame|MapMaterialInfoFrame|MapMaterialInfoFrameMask|MaterialMods"
    },
    {
      path = "ui/mobile/mymods.xml",
      name = "ModArchive|ModArchiveInfoFrame|ModChosenArchiveBox|MyModsFrame|MyModsHelpFrame"
    },
    {
      path = "ui/mobile/mapmodschoose.xml",
      name = "ChooseModsFrame|ChooseModsHelpBox|ChooseModsHelpFrame|ModsStorageBox|SelectedMod|SelectedModsBox|StorageMod"
    },
    {
      path = "ui/mobile/mymods_editor.xml",
      name = "MyModsEditorFrame|TabSettingFrame|ChooseOriginalFrame"
    },
    {
      path = "ui/mobile/singleeditor.xml",
      name = "ConditionParamEndTime|ConditionParamItem|ConditionParamItemQuantity|ConditionParamStartTime|ConditionParamTask|EditorLine|EditorModelView|EditorMultiOption|EditorMultiOptionBox|EditorMultiOptionFrame|EditorOption|EditorOptionBox|EditorOptionFrame|EditorSelection|EditorSingleOption|EditorSlider|EditorSwitch|NPCStoreAddItemBtn|NPCStoreEditorFeatureEditFrame|NPCStoreEditorFeatureEditParamFrame|NewEditorFeatureEditFrame|NewEditorFeatureEditParamFrame|NewEditorFeatureItemAdd|NewEditorFeatureLine|NewEditorFeatureOption|NewEditorFeatureOptionBox|NewEditorFeatureOptionFrame|NewEditorFeaturePackageAdd|NewEditorFeatureSelection|NewEditorFeatureSlider|NewEditorModelView|NewEditorNPCStoreItemAdd|NewSingleEditBox|NewSingleEditorFrame|NewSingleEditorIcon|NewSingleFeatureOptionBtn|PackSingleEditorSlider|PackSingleEditorSwitch|PackageEditorFeatureEditFrame|PackageEditorFeatureEditParamFrame|PhysxMatSlider|PhysxMaterialEditFrame|PhysxMaterialNameEdit|PhysxMaterialOptionSelect|PhysxSingleEditorOption|PhysxSingleEditorSlider|PhysxSingleEditorSwitch|SingleEditorAttrBox|SingleEditorFeature|SingleEditorFrame|SingleEditorIcon|SingleEditorInteraction|SingleEditorLine|SingleEditorMultiOption|SingleEditorNPCStoreItemSet|SingleEditorNPCStoreSet|SingleEditorOption|SingleEditorPackage|SingleEditorSelection|SingleEditorSlider|SingleEditorSwitch|SingleEditorTab"
    },
    {
      path = "ui/mobile/seltemplate_editor.xml",
      name = "SelTemplateEditorFrame|EditorSelNewBtn|EditorSelfTPLBtn"
    },
    {
      path = "ui/mobile/playercenter.xml",
      name = "CenterCollectArchive|CenterCollectArchiveBox|CenterConnoisseurArchive|CenterConnoisseurArchiveBox|PCenterPhoto|PlayerCenterFrame|PlayerCenterFrameHeadChange|PlayerCenterFrameHelpBox|PlayerCenterFrameHelpFrame|ReportFrame|SelfInfoArchive|SelfInfoArchiveBox|UnlockCostCommFrame"
    },
    {
      path = "ui/mobile/key_description.xml",
      name = "KeyDescriptionFrame"
    },
    {
      path = "ui/mobile/doluainteractive.xml",
      name = "DoluaChatBox|DoluaChatBoxContent|DoluaChatBoxPlane|DoluaChatEdit|DoluaChatEditBkg|DoluaChatEditChenDi|DoluaChatInput|DoluaUIFrame"
    },
    {
      path = "ui/mobile/vip7k7k.xml",
      name = "Vip7k7kBtnTipsPC|Vip7k7kFrame|Vip7k7kHelpTips"
    },
    {
      path = "ui/mobile/realnameauth.xml",
      name = "RealNameAuthFrame"
    },
    {
      path = "ui/mobile/letters.xml",
      name = "LettersAuthor|LettersContext|LettersContext|LettersContextTip|LettersFrame|LettersSlidingFrame|LettersSlidingFrame|LettersTitle|LettersTitle|LettersTitle2Text|SepratingLine"
    },
    {
      path = "ui/mobile/Spectator.xml",
      name = "SpectatorFrame|SpectatorPlayerName"
    },
    {
      path = "ui/mobile/connoisseur.xml",
      name = "ConnoisseurHelpFrame|ConnoisseurInfoFrame|ConnoisseurTestFailFrame|ConnoisseurTestPassFrame|QuestionnaireFrame"
    },
    {
      path = "ui/mobile/furnaceOxy.xml",
      name = "FurnaceOxyFrame|FurnaceOxyFuelBox|FurnaceOxyStuffBox|OxygenDegreeFrame|testOxyCover"
    },
    {
      path = "ui/mobile/reportsystem.xml",
      name = "CreditFrame|CreditScoreHelpFrame|ReportOptionBox|ReportOptionFrame|ReportsystemFrame"
    },
    {
      path = "ui/mobile/signalparser.xml",
      name = "SignalParserBox|SignalParserFrame"
    },
    {
      path = "ui/mobile/Instructionparser.xml",
      name = "InstructionParserFrame|InstructionStuffBox"
    },
    {
      path = "ui/mobile/developerstore.xml",
      name = "DeveloperChooseOriginalFrame|DeveloperExtractPropFrame|DeveloperOriginalGrid|DeveloperOriginalGridBox|DeveloperStoreBuyItemFrame|DeveloperStoreItemSetFrame|DeveloperStoreItemSetFrameAdSwitchBtn|DeveloperStoreItemSetFrameDetailList|DeveloperStoreItemSetFrameItemLable|DeveloperStoreItemSetFrameMoneyType|DeveloperStoreItemSetFramePropType|DeveloperStoreItemSetFrameSafetyCheckTips|DeveloperStoreItemSetFrameSliderBar|DeveloperStoreItemSetFrameSwitch|DeveloperStoreItemSetFrameTitleName|DeveloperStoreItemSetFrameValue|DeveloperStoreMapPurchaseFrame|DeveloperStoreMapPurchaseFrameProp|DeveloperStoreMapPurchaseFramePropBox|DeveloperStoreSkuFrame|PassPortBuySuccessFrame|PassPortConfirmBuyFrame|PropTypeTipsFrame"
    },
    {
      path = "ui/mobile/measuredistance.xml",
      name = "MeasureDistanceFrame"
    },
    {
      path = "ui/mobile/characteraction.xml",
      name = "ActionLibraryBox|ActionLibraryFrame|CharacterActionFrame|ExpressionShortcut|PhraseLibraryFrame|PhraseLibraryFrameMask|PhraseTemplate"
    },
    {
      path = "ui/mobile/blueprintdrawing.xml",
      name = "BluePrintDrawingFrame|BluePrintDrawingFrameTitle|BluePrintDrawingHelpFrame|BluePrintRightBox"
    },
    {
      path = "ui/mobile/friendchat.xml",
      name = "ChangGroupNameFrame|ChatEmojiFrame|ChatEmojiFrameMask|ChatMessages|FriendChatFrame|GroupChatInviteFriendFrame|GroupChatInviteFriendItem|GroupChatInviteFriendScrollView|GroupFriendFrame|GroupFriendFrameMemberList|GroupFriendFrameOperateBox|GroupFriendFrameOperateBoxLine|GroupFriendFrame_Authority|MainFuncFrameAddToGroupChatBtn|MainFuncFrameGroupDeleteBtn|MainFuncFrameGroupDetailBtn|MainFuncFrameGroupGotoTopBtn|MainFuncFrameGroupIgnoreBtn"
    },
    {
      path = "ui/mobile/playercenter_new.xml",
      name = "DynamicPublishFrame|MoodPublishFrame|ZoneHeadEdit"
    },
    {
      path = "ui/mobile/PlayerExhibitionCenter.xml",
      name = "DynamicHandleFrame|ExhibitionAchieveShareFrame|ExhibitionAchieveSuccessFrame|ExhibitionAchievements|ExhibitionInfo|ExhibitionInfoPage|ExhibitionInfoPage2CommentSlider|ExhibitionMapEditFrameTemplate|ExhibitionMapFrame|ExhibitionPhotoEdit|ExhibitionRecomendFrame|ExhibitionReward|ExhibitionRewardBox|ExhibitionRewardFrame|LatestDynamicBox|MyDynamicBox|ObtainAchieveRewardFrame|PlayerCenterDataEdit|PlayerCenterSetFrame|PlayerExhibitionCenter|UnlockPhotoFrame|NewPlayerCenterMedalView"
    },
    {
      path = "ui/mobile/mapmodellib.xml",
      name = "CustomModelMoveFrame|MapModelLibFrame|ModelClassModifyFrame|MoveModelTips"
    },
    {
      path = "ui/mobile/createmonster.xml",
      name = "ChooseOrganismFrame|CreateMonsterFrame|OrganismGrid|OrganismGridBox|SingleCreateAttrBox|SingleCreateLine|SingleCreateSelection|SingleCreateSlider|SingleCreateSwitch"
    },
    {
      path = "ui/mobile/LanguageTranslation.xml",
      name = "GameSignEditFrame"
    },
    {
      path = "ui/mobile/bookEditor.xml",
      name = "BookEditorFrame|BookEditorLeftItem|BookEditorRightPanel1Item|BookEditorRightPanel2Item"
    },
    {
      path = "ui/mobile/book.xml",
      name = "BookFrame"
    },
    {
      path = "ui/mobile/multilangedit.xml",
      name = "MultiLangEditFrame|TranslateAllConfirmFrame|TranslatingTipsFrame"
    },
    {
      path = "ui/mobile/activityMain.xml",
      name = "ActivityMainFrame"
    },
    {
      path = "ui/mobile/advert.xml",
      name = "AdvertFrame|AdvertFrameBigPic|AdvertFramePicBtn|AdvertFramePicFrame|AdvertSlideCell"
    },
    {
      path = "ui/mobile/activity.xml",
      name = "AchievementRewardBtn|ActivationCodeRewardBtn|ActivityFrame|ActivityFrameZhishuShare|ActivityReward|ActivityRewardBox|ActivityRewardBtn|ChannelRewardFrame|CommSlideInfoFrame|ExchangeConfirmFrame|ExchangeRecordItemTemplate|ExchangeRecordPanel|FriendRecallBtn|GameRewardFrame|GetMiniBeanRewardBtn|LoginReward|LoginRewardBtn|MiniTreasuryBtn|RewardTypeBox|SelectCountFrame|ShareReservationBtn|SociallyUseful201903Btn|SociallyUseful2019BlessingFrame|TreasureItemTemplate|TreasureTitleItem|TreasureTitleItemTemplate|TreasuryExchangeItem|TreasuryExchangeTemplate|Zhishu201803Btn|Zhishu201803ProgressTex|ZhishuInputTextFrame"
    },
    {
      path = "ui/mobile/marketactivity.xml",
      name = "MAFSlideCell|MarketActivityFrame|MarketActivityFrameFuli"
    },
    {
      path = "ui/mobile/ingame_announcement.xml",
      name = "IngameAnnouncementFrame"
    },
    {
      path = "ui/mobile/sift.xml",
      name = "SiftFrame|SiftFrameBigPic|SiftFramePicBtn|SiftFramePicFrame|SiftSlideCell"
    },
    {
      path = "ui/mobile/mvc/AREngine/AREngine.xml",
      name = "ARTestFrame"
    },
    {
      path = "ui/mobile/mvc/ARMotionCapture/ARMotionCapture.xml",
      name = "ARMotionCapture"
    },
    {
      path = "ui/mobile/mvc/template/Template.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MapReward/MapReward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/select/DeveloperSelect.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/resourceLib/DeveloperResourceLib.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/scriptResourceLib/ScriptDeveloperResourceLib.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/editScript/DeveloperEditScript.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/editTrigger/DeveloperEditTrigger.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/editTriggerItem/DeveloperEditTriggerItem.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/editTriggerDetail/DeveloperEditTriggerDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/editTriggerVarLib/DeveloperEditTriggerVarLib.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/editTriggerList/DeveloperEditTriggerList.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/toolmode/ToolModeFrame.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/toolObjLib/ToolObjLib.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/runtimeInfo/DeveloperRuntimeInfo.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/scriptprint/scriptprint.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/uiScriptEdit/uiScriptEdit.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/chat/Chat.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/chat/selectIcon/GroupChatSelectIcon.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/chat/share/GroupChatShare.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/fullycustommodel/select/FullyCustomModelSelect.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/fullycustommodel/editor/FullyCustomModelEditor.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/fullycustommodel/loading/FullyCustomModelLoading.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/fullycustommodel/import/FullyCustomModelImport.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/Shop.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopCommend/ShopCommend.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopSkinLib/ShopSkinLib.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopCustomSkinLib/ShopCustomSkinLib.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopGain/ShopGain.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopGashapon/ShopGashapon.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopARFactory/ShopARFactory.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopARScore/ShopARScore.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopCustomSkinEdit/ShopCustomSkinEdit.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopSkinDisplay/ShopSkinDisplay.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopMounts/ShopMounts.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopMountsMall/ShopMountsMall.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopRole/ShopRole.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopItem/ShopItem.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopCustomSkinSave/ShopCustomSkinSave.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopWishList/ShopWishList.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopWarehouse/ShopWarehouse.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopWareInfo/ShopWareInfo.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopGift/ShopGift.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopPrizeDraw/ShopPrizeDraw.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopFragment/ShopFragMent.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopAdvert/ShopAdvert.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopFriendGift/ShopFriendGift.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopPreferential/ShopPreferential.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopRechargeGuide/ShopRechargeGuide.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopGetReward/ShopGetReward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopSprayPaint/ShopSprayPaint.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopWeapon/ShopWeapon.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopSeatInstruction/ShopSeatInstruction.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopSeatBuy/ShopSeatBuy.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/lobby/CloudServerLobby.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/detail/CloudServerDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/upgrade/CloudServerUpgrade.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/buy/CloudServerBuy.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/createroom/CloudServerCreateRoom.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/management/CloudServerManagement.xml",
      name = "CloudServerManagement|CloudServerNotice"
    },
    {
      path = "ui/mobile/mvc/cloudserver/managementDilatation/CloudServerDilatation.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/managementPlayer/CloudServerPlayer.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/managementArchive/CloudServerArchive.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/managementCopy/CloudServerCopy.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/managementAdd/CloudServerAdd.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/blacklist/CloudServerBlackList.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/managementUpload/BackupsUpload.xml",
      name = "CloudServerBackupsUpload"
    },
    {
      path = "ui/mobile/mvc/cloudserver/verupgrade/CSVersionUpgrade.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/batprocess/CSBatProcess.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/reportingsystem/CloudServerReportingSys.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/cloudserver/appeal/CloudServerAppeal.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/account/Safety/IdentityName/IdentityNameAuth.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/account/Safety/PhtoneBinding/PhtoneBindingAward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/account/Safety/VerifyCode/VerifyCode.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/account/Mode/GameMode.xml",
      name = "AccountGameMode"
    },
    {
      path = "ui/mobile/mvc/account/NewRealNameAuth/NewRealNameAuth.xml",
      name = "NewRealNameAuth"
    },
    {
      path = "ui/mobile/mvc/account/NewRealNameAuth/CutDownTimer.xml",
      name = "CutDownTimer"
    },
    {
      path = "ui/mobile/mvc/ad/startGameAdPopup/StartGameAdPopup.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homechest/goldenfruit/goldenfruit.xml",
      name = "GoldenFruitDetail|GoldenFruitEffectFrame|GoldenFruitPrizeFrame|GoldenFruitPrizePreview"
    },
    {
      path = "ui/mobile/mvc/mapEdit/mapEditBlockLib/MapEditBlockLib.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/OfficialRewardCenter/OfficialRewardCenter.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/OfficialRewardCenterNew/OfficialRewardCenterNew.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/archive/ArchiveBuy/ArchiveBuy.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/archive/ArchiveNotEnough/ArchiveNotEnough.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/archive/ArchiveHelp/ArchiveHelp.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/archive/ArchiveUseAction/ArchiveUseAction.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/archive/ArchiveActionEdit/ArchiveActionEdit.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/archive/ArchiveActionEdit/BasicActions/BasicActions.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/archive/ArchiveAppeal/ArchiveAppeal.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/archive/ArchiveAppealWithIdentity/ArchiveAppealWithIdentity.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/archive/ArchiveDownload/ArchiveDownload.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/vehicle/actioner/VehicleActioner.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/vehicle/drivemode/VehicleDriveMode.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/common/commonHelp/CommonHelp.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/MiniWorks.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/main/MiniWorksMain.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/template/MiniWorksTemplate.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/mapTemplate/MiniWorksMapTemplate.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/mapTemplateCommend/MapTemplateCommend.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/commendDetail/MiniWorksCommendDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/messagebox/MiniWorksMapMessageBox.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/archiveInfoFrameEx/ArchiveInfoFrameEx.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/friendPay/mb/FriendPayFrame.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/friendPay/pc/PCFriendPayFrame.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/ResourceCenter.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/selectFolder/ResourceCenterSelectFolder.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/moveFile/ResourceCenterMoveFile.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/addFolder/ResourceCenterAddFolder.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/createBoard/ResourceCenterCreateBoard.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/pluginPkgMgr/ResourceCenterPluginPkgMgr.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/pluginPkgImportSelect/ResourceCenterPluginPkgImportSelect.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/uiPkgMgr/ResourceCenterUIPkgMgr.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/soundLib/ResourceCenterSoundLib.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/customPicMgr/ResourceCenterCustomPicMgr.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/addPic/ResourceCenterAddPic.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceCenter/uploadFailed/ResourceCenterUploadFailed.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/ResourceShop.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/firstPage/ResourceShopFirstPage.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/kind/ResourceShopKind.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/search/ResourceShopSearch.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/specialTopic/ResourceShopTopic.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/mine/ResourceShopMine.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/itemDetail/ResourceShopItemDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/model/ResourceShopModel.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/kindSelect/ResourceShopKindSelect.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/pluginSelect/ResourceShopPluginSelect.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/resource/resourceShop/itemTips/ResourceShopItemTips.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/MaterialLib.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/firstPage/MaterialLibFirstPage.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/kind/MaterialLibKind.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/search/MaterialLibSearch.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/specialTopic/MaterialLibTopic.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/mine/MaterialLibMine.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/itemDetail/MaterialLibItemDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/model/MaterialLibModel.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/kindSelect/MaterialLibKindSelect.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/pluginSelect/MaterialLibPluginSelect.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/itemTips/MaterialLibItemTips.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MaterialLib/material/MaterialLibMaterial.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/enterlog/Enterlog.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/watermark/WaterMark.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/BasicSettings.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/BasicSetting.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/ItemSetting/BasicSettingItemSetting.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/EquipSetting/BasicSettingEquipSetting.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/PlayerAttr/BasicSettingPlayerAttr.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/PlayerAttr/ExpValueEdit/ExpValueEdit.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/PlayerAttr/PlayerModelSelector/PlayerModelSelector.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/PlayerAttr/AllModelSelector/AllModelSelector.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/MapRule/MapRule.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/MapRule/StartSetting/MapRuleStartSetting.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/MapRule/teamEdit/MapRuleTeamEdit.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/MapRule/PlayerArchive/MapRulePlayerArchive.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/MapRule/Interactive/MapRuleInteractiveSetting.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/WorldSetting/WorldSetting.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/PlayerSetting/PlayerSetting.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/DisplaySetting/DisplaySetting.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/GameStartShow/GameStartShow.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/DevTools/BasicSettings/GameStartShow/SelectTeam.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/container/container_sensorvalue.xml",
      name = "ContainerSensorValue"
    },
    {
      path = "ui/mobile/mvc/modifyname/ModifyName.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/gameplaymain/TombStone/TombStone.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/BTDebug/BTDebug.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/strongpopup/StrongPopup.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/buyAndGifts/BuyAndGifts.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/QQWeChatLoginPC/QQWeChatLoginPC.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/account/QQWechatLoginEntry/QQWechatLoginEntry.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/account/NumberPwdLogin/NumberPwdLogin.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/account/TextPwdLogin/TextPwdLogin.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/account/QQWechatAccessTokenLogin/QQWechatAccessTokenLogin.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/logout/Logout.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/feedback/Feedback.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/externalRecommend/ExternalRecommend.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/AccountBind/AccountBind.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/AccountManage/AccountManage.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/ActivateAccount/ActivateAccount.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/PhoneBind/PhoneBind.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/BindConfirm/BindConfirm.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/PhoneValidate/PhoneValidate.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/CommonAccountPlane/CommonAccountPlane.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/LoginSafety/LoginSafety.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/AccountSysLogin/LoginUI/LoginUI.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newAccountSystem/AccountSysLogin/SwitchAccountUI/SwitchAccountUI.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/ShareArchive/ShareArchive.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/ShareArchive/ShareArchiveTopic/ShareArchiveTopic.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shouQ/miniLobbyFriends/MiniLobbyShouQFriends.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/ComeBackEntrance/ComeBackEntrance.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/ComeBackFrame/ComeBackFrame.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/HotMap/HotMap.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/NewSkinShop/NewSkinShop.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/AdventurePanel/AdventurePanel.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/ComeBackFrame/ComeBackFrame.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/ComeBackEntrance/ComeBackEntrance.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/NewComeBackTask/NewComeBackTask.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/NewComeBackEntrance/NewComeBackEntrance.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/NewComeBackFrame/NewComeBackFrame.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/NewNewSkinShop/NewNewSkinShop.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/comeBackSystem/NewHotMap/NewHotMap.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/lobby/MiniLobbyEx/MiniLobbyEx.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/lobby/lobbyMapArchiveList/lobbyMapArchiveList.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/lobby/mapdetailinfo/MapDetailInfo.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/lobby/mapdetailinfodata/MapDetailInfoData.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/altar/AltarAwardsEdit.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/playerArchiveSlots/PlayerArchiveSlots.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/tempMapTrace/TempMapTrace.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MobInteractBackpack/MobInteractBackpack.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/global/global.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/homelandfarm/FarmShop/FarmShop.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/homelandfarm/MysticalShop/MysticalShop.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/homelandfarm/FarmlandUnlock/FarmlandUnlock.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/homemain/HomeMain.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/eventrecord/HomeEventRecord.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/homelevel/HomeLevel.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/loading/HomeLandLoading.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/backpack/HomelandBackpack.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/sell/HomelandSell.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/HomelandShop.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandshopfurniture/HomelandShopFurniture.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandshopblueprint/HomelandShopBlueprint.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandshopexpand/HomelandShopExpand.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandshopexpand/HomelandShopExpandConfirm.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandshopexpand/succBox/SuccBox.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandshopseriesfurniture/HomelandShopSeriesFurniture.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandshoppet/HomelandShopPet.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandShopOpenBox/HomelandShopOpenBox.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandshopdunhuang/HomelandShopDunHuang.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/shop/homelandshopblock/HomelandShopBlock.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/blockcall/BGMusic.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/blockcall/BlockSetGravity.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/blockcall/BlockSetWeather.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/blockcall/BlockSetHonorFrame.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newOnlineHall/MapRoom/MapRoom.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newOnlineHall/MapRoom/SimpleMapDown.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newOnlineHall/RoomConnectLost/NRSConnectLost.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newOnlineHall/RoomMatch/RoomMatch.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newOnlineHall/RoomMatchNew/RoomMatchNew.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newOnlineHall/NormalRoomDetail/NormalRoomDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newOnlineHall/CloudRoomDetail/CloudRoomDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newOnlineHall/RoomPassWordInput/RoomPassWordInput.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newSearchPlatform/NSearchPlatform.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/newOnlineHall/RentDebug/RentDebug.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/PetsPlay/FoodSelect/FoodSelect.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/PetsPlay/PetNest/PetNest.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/PetsPlay/PetExplore/PetExplore.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/PetsPlay/PetSelect/PetSelect.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/PetsPlay/PetMaterials/PetMaterials.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/PetsPlay/PetSynthesis/PetSynthesis.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/PetsPlay/PetAward/PetAward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/closet/HomelandCloset.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/homeProducer/HomeProducer.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/chat/HomeLandChat.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/setting/SysSet/HomeLandSysSet.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/stove/HomelandStove.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/rank/upgrade/HomelandRankUpgrade.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/archive/HomelandArchive.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/modeSet/DeveloperModeSet.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/developer/modeSet/quickEntry/DeveloperQuickEntry.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/pcAdvertisement/PcAdvertisement.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/motionVerify/MotionVerify.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/account/KuaiShou/KuaiShouBindMessageBox/KuaiShouBindMessageBox.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopAdvert/ShopAdvertLottery/ShopAdvertLottery.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/noviceWelfare/noviceWelfare.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/GuideTask/HomeLandGuideTask.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceDialogs/WorkSpaceDialogs.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceDetail/WorkSpaceDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceDetail/WorkSpaceMemberList/WorkSpaceMemberList.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceDialogs/WorkSpaceApplyJoin/WorkSpaceApplyJoin.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceLobby/WorkSpaceLobby.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceLobby/WorkSpaceCreate/WorkSpaceCreate.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceLobby/WorkSpaceCreateEnsure/WorkSpaceCreateEnsure.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceLobby/WorkSpaceSearch/WorkSpaceSearch.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceLobby/WorkSpaceSearchLobby/WorkSpaceSearchLobby.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceDetail/WorkSpaceApplyList/WorkSpaceApplyList.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceDetail/WorkSpaceInvite/WorkSpaceInvite.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/WorkSpace/WorkSpaceDetail/WorkSpaceSet/WorkSpaceSet.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/rune/merge/Merge.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/rune/ldentify/Ldentify.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/rune/inlay/Inlay.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/craftSelectMenu/CraftSelectMenu.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/Furnace/Furnace.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/craft/Craft.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/pot/Pot.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/unlockCraftItem/UnlockCraftItem.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/StarStation/StarStationInfo/StarStationInfo.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/StarStation/StarStationStarTravel/StarStationStarTravel.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/StarStation/StarStationTransfer/StarStationTransfer.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/holographic/mainmenu/HolographicMainmenu.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/holographic/cartoon/HolographicCartoon.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/holographic/fullscreen/HolographicFullScreen.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopAdNpc/ShopAdNpc.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopItemBuy/ShopItemBuy.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/UserTask/NoviceTask/NoviceTask.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/UserTask/RewardTipsFrame/RewardTipsFrame.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopFirstRecharge/ShopFirstRecharge.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopAdLocate/ShopAdLocate.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewbieGuide/NewbieCreateRole/NewbieCreateRole.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewbieGuide/NewbieOlineHall/NewbieOlineHall.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewbieGuide/NewbieMapCreate/NewbieMapCreate.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewbieGuide/NewbieSkinTryPlay/NewbieSkinTryPlay.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopLotteryGift/ShopLotteryGift.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/rookieGuide/RookieGuide.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/createWorldTempDetail/createWorldTempDetail.xml",
      name = "createWorldTempDetail"
    },
    {
      path = "ui/mobile/mvc/createWorldTemplete/createWorldTemplete.xml",
      name = "createWorldTemplete"
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBattlePass.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBPSeasonShow/NewBPSeasonShow.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/BirthdayParty/BirthdayPartyLetter/BirthdayPartyLetter.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/BirthdayParty/BirthdayPartyGiftBox/BirthdayPartyGiftBox.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBattlePassReward/NewBattlePassReward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBPLevelUp/NewBPLevelUp.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBPAward/NewBPAward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBPBuyLevel/NewBPBuyLevel.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBPBuyCard/NewBPBuyCard.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBattlePassMission/NewBattlePassMission.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBattlePassExchange/NewBattlePassExchange.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewBattlePass/NewBattlePassMission/BPMissionPush/BPMissionPush.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopSubscription/ShopSubscription.xml",
      name = "ShopSubscription|ShopSubscriptionTimeSlot"
    },
    {
      path = "ui/mobile/mvc/shop/shopSubscriptionExplain/ShopSubscriptionExplain.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/homeland/fodder/HomelandFodder.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/topic/MiniWorksTopic.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/topic/MiniWorksTopicDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/shop/shopAskForGift/ShopAskForGift.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/creatorFestival/CreatorFestival.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/creatorFestival/creatorFestivalLottery/CreatorFestivalLottery.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewPlayerCenter/NewPlayerCenterWardrobe/NewPlayerCenterWardrobe.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/NewPlayerCenter/NewPlayerCenterMiniShow/NewPlayerCenterMiniShow.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/deepLink/openMapRoomDetail/OpenMapRoomDetail.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/sharesnapshot/ShareSnapShot.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/minilobby/AntiAddictionBox/AntiAddictionBox.xml",
      name = "AntiAddictionBox"
    },
    {
      path = "ui/mobile/mvc/account/ParentsGuard/ParentsGuardFrame.xml",
      name = "ParentsGuardFrame"
    },
    {
      path = "ui/mobile/mvc/account/ParentsGuard/ParentsGuardTips.xml",
      name = "ParentsGuardTips"
    },
    {
      path = "ui/mobile/mvc/LuckSquareGame/LuckSquareGame.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/LuckSquareGame/LuckSquareGetReward/LuckSquareGetReward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/LuckSquareGame/LuckSquareGetPray/LuckSquareGetPray.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/LuckSquareGame/LuckSquareGetPrayReward/LuckSquareGetPrayReward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/LuckSquareGame/LuckSquareRevive/LuckSquareRevive.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/LuckSquareGame/LuckSquareReviveReward/LuckSquareReviveReward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/LuckSquareGame/LuckSquareGameOver/LuckSquareGameOver.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/LuckSquareGame/LuckSquareConfirmOver/LuckSquareConfirmOver.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/LuckSquareGame/LuckSquarePlayDesc/LuckSquarePlayDesc.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/ActivityConcert/ActivityConcertPaper/ActivityConcertPaper.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/ActivityConcert/ActivityConcertFacePic/ActivityConcertFacePic.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/spittingShelter/spittingShelter.xml",
      name = "spittingShelter"
    },
    {
      path = "ui/mobile/recommendmap.xml",
      name = "RecommendMapFrame"
    },
    {
      path = "ui/mobile/newsift.xml",
      name = "NewSiftFrame"
    },
    {
      path = "ui/mobile/overseasadventureguide.xml",
      name = "AdventureGuideFrame|StandModeFrame"
    },
    {
      path = "ui/mobile/mvc/more_reward_show/MoreRewardExhibition.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/popups/MiniWorksPopups.xml",
      name = ""
    },
    {
      path = "ui/mobile/online_lobby/OnlineLobby.xml",
      name = "NoneMapFrameTips"
    },
    {
      path = "ui/mobile/mvc/map/recommend/PopularRecommend.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/map/deeplink/DeepLinkMap.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/pushopentip/PushOpenTip.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/pushopentip/PushOpenTip.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/index/center_recommend/MapRecommend.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/index/content/MiniContent.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/index/CreationMode/CreationMode.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/index/developer/DeveloperDialog.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/index/map_dialog/MapDialog.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/index/SurvivalMode/SurvivalMode.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/MiniCenter/MiniCenter.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/miniworks/search/MiniWorksFrameSearch.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/BindingEmailAward/EmailBindingAward.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/CloudArchive/CreateCloudArchive/CreateCloudArchive.xml",
      name = ""
    },
    {
      path = "ui/mobile/mvc/createRoomInviteFriend/createroominvitefriend.xml",
      name = "CreateRoomInviteFriend"
    }
  }
  if EnableDynamicLoadFile then
    local tempPaths = deep_copy_table(self.uiXmlPathList)
    if g_LoadDiffResMgr then
      g_LoadDiffResMgr:AddDynamicUIList(tempPaths)
    end
    self.uiXmlPathList = {}
    threadpool:work(function()
      for i = 1, #tempPaths do
        local aPathTable = tempPaths[i]
        if g_LoadDiffResMgr then
          g_LoadDiffResMgr:UpdateDynamicUIList(aPathTable)
        end
        local aPath = aPathTable.path
        local aKey = aPathTable.name
        if aKey == "" then
          local aReversePath = string.reverse(aPath)
          local slashPos = string.find(aReversePath, "/")
          local reverseKey = string.sub(aReversePath, 5, slashPos - 1)
          aKey = string.reverse(reverseKey)
          self.uiXmlPathList[aKey] = aPathTable
        else
          local keys = utils.split(aKey, "|")
          for _, v in ipairs(keys) do
            self.uiXmlPathList[v] = aPathTable
          end
        end
      end
    end)
  end
end

function UIManager:GetPath(uiName)
  if not self.uiXmlPathList then
    return nil
  end
  local pathTable = self.uiXmlPathList[uiName]
  if pathTable then
    if not pathTable.isLoaded then
      pathTable.isLoaded = true
      return pathTable.path
    end
  else
    for k, v in pairs(self.uiXmlPathList) do
      if not v.isLoaded and string.find(uiName, k) then
        v.isLoaded = true
        return v.path
      end
    end
  end
  return nil
end

function UIManager:resetPathLoadState(uiName)
  local pathTable = self.uiXmlPathList[uiName]
  if pathTable then
    if pathTable.isLoaded then
      pathTable.isLoaded = false
      return pathTable.path
    end
  else
    for k, v in pairs(self.uiXmlPathList) do
      if self:IsMatchPathKey(uiName, k) and v.isLoaded then
        v.isLoaded = false
        return v.path
      end
    end
  end
end

function UIManager:IsMatchPathKey(uiName, key)
  local key = utils.split(key, "|")
  for i = 1, #key do
    local aKey = key[i]
    if string.find(uiName, aKey) then
      return true
    end
  end
  return false
end

function UIManager:DispatchCtrlCallback(clsCtrl, eventName, eventData)
  if eventName ~= "GE_MVC_ON_CTRL_CALLBACK" then
    return false
  end
  if not clsCtrl then
    return false
  end
  local ctrl = GetInst("UIManager"):GetCtrl(eventData.onCtrlCallback.szCtrlName)
  if not ctrl then
    return false
  end
  if ctrl == clsCtrl and clsCtrl.view.root:IsShown() then
    local func = ctrl[eventData.onCtrlCallback.szFuncName]
    if func then
      func(ctrl)
      return true
    end
  end
  return false
end

function UIManager:FadeIn(uiName, param, durationTime, offsetY)
  self:Open(uiName, param)
  local animParam = {}
  animParam.animType = 1
  animParam.offsetY = offsetY
  animParam.durationTime = durationTime or 0.5
  self:StartAnim(uiName, animParam, true)
end

function UIManager:FadeOut(uiName, durationTime)
  local function callback(uiName)
    self:Close(uiName)
  end
  
  local animParam = {}
  animParam.animType = 1
  animParam.durationTime = durationTime or 0.5
  self:StartAnim(uiName, animParam, false, callback)
end

function UIManager:StartAnim(uiName, animParam, bIsEnter, callback)
  if uiName and animParam and animParam.animType and HasUIFrame(uiName) then
    local frame = getglobal(uiName)
    local animNode = {}
    animNode.uiName = uiName
    animNode.frame = frame
    animNode.height = frame:GetHeight()
    animNode.originalPosOffsetY = 0
    animNode.originalPosOffsetX = 0
    animNode.curPosOffset = 0
    animNode.isPlaying = true
    animNode.bNeedClear = false
    animNode.animType = animParam.animType
    animNode.bIsEnter = bIsEnter
    animNode.callback = callback
    if animParam.animType == 1 then
      animNode.originalPosOffsetX = frame:GetAnchorOffsetX()
      if bIsEnter then
        animNode.originalPosOffsetY = animParam.offsetY or 0
        animNode.curPosOffset = -animNode.height
        frame:SetAnchorOffset(animNode.originalPosOffsetX, animNode.curPosOffset)
        animNode.speed = (animNode.originalPosOffsetY + animNode.height) / animParam.durationTime
      else
        animNode.originalPosOffsetY = frame:GetAnchorOffsetY()
        animNode.curPosOffset = animNode.originalPosOffsetY
        animNode.originalPosOffsetY = -animNode.height
        animNode.speed = -(animNode.curPosOffset + animNode.height) / animParam.durationTime
      end
    end
    animNode.dtOffset = 0
    table.insert(self.animList, animNode)
  end
end

function UIManager:Update(dt)
  self.animSumTickTime = self.animSumTickTime + dt
  if self.animSumTickTime >= self.animTickTime then
    self.animSumTickTime = self.animSumTickTime - self.animTickTime
    if self.animList and #self.animList > 0 then
      local bDirty = false
      for i = 1, #self.animList do
        local isCompleted = false
        local animNode = self.animList[i]
        if not animNode.isPlaying then
          animNode.isPlaying = true
        end
        animNode.dtOffset = animNode.dtOffset + self.animTickTime * animNode.speed
        if 1 <= animNode.dtOffset or animNode.dtOffset <= -1 then
          animNode.curPosOffset = animNode.curPosOffset + animNode.dtOffset
          animNode.dtOffset = 0
          if animNode.bIsEnter then
            if animNode.curPosOffset >= animNode.originalPosOffsetY then
              isCompleted = true
              animNode.bNeedClear = true
              animNode.curPosOffset = animNode.originalPosOffsetY
            end
          elseif animNode.curPosOffset <= animNode.originalPosOffsetY then
            isCompleted = true
            animNode.bNeedClear = true
          end
          animNode.frame:SetAnchorOffset(animNode.originalPosOffsetX, animNode.curPosOffset)
          if isCompleted then
            bDirty = true
            if animNode.callback then
              animNode.callback(animNode.uiName)
            end
          end
        end
      end
      if bDirty then
        for i = #self.animList, 1, -1 do
          if self.animList[i].bNeedClear then
            table.remove(self.animList, i)
          end
        end
      end
    end
  end
end
