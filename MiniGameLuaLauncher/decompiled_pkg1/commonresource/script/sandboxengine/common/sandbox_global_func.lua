local isSandboxHideOldUi = false
local OldUiWhiteList = {}
local OldUiHideList = {
  GongNengFrame = true,
  CompassOpenMap = true,
  PlayShortcut = true,
  PlayerHPBar = true,
  PlayerExpBar = true,
  PlayMainFrameBackpack = true,
  Compass = true,
  AccRideCallBtn = true,
  ArchiveGradeBtn = true,
  ChangeViewBtn = true,
  AdventureNoteBtn = true,
  PlayerHungerBar = true,
  GVoiceJoinRoomBtn = true,
  MultiChatBtn = true,
  BattleBtn = true,
  InteractiveBtn = true,
  PlayMainFrameSneak = true,
  PlayMainFrame = true,
  AccRideChangeBtn = true,
  AccSummonBtn = true,
  PlayerBuff = true
}
local OldChildUiHideList = {
  PlayMainFrame = {PlayerBuff = true}
}
local MiniUiHideList = {
  main_minimap = true,
  main_minimapAutoGen = true,
  HpBarFrame = true,
  layout_guide = true,
  hpbar = true,
  stbar = true
}
local TipsHideStr = {
  "daily_sign disable"
}
local g_OldShowGameTips

local function IsUiFrameMgrNull()
  return tolua.isnull(UIFrameMgr)
end

local function SandboxShowGameTips(text, type, itemId, num, bNoLimit, withoutFilter)
  if isSandboxHideOldUi then
    for key, value in ipairs(TipsHideStr) do
      if string.find(text, value) ~= nil then
        return
      end
    end
  end
  if g_OldShowGameTips then
    g_OldShowGameTips(text, type, itemId, num, bNoLimit, withoutFilter)
  end
end

local function SandboxGetGlobal(name, ignoreDynamicLoadFile)
  local frame = g_sandbox_old_getglobal(name, ignoreDynamicLoadFile)
  if frame and isSandboxHideOldUi and OldUiHideList[name] then
    local oldGongNengFrameShow = frame.Show
    
    local function newShowFunc(...)
      if isSandboxHideOldUi then
        return
      end
      oldGongNengFrameShow(...)
    end
    
    frame.Show = newShowFunc
  end
  return frame
end

function SandboxOverrideMiniUi()
  local miniuimgr = GetInst("MiniUIManager")
  if not miniuimgr or isHadOverrideMiniUi or not isSandboxHideOldUi then
    return
  end
  isHadOverrideMiniUi = true
  local oldOpenUIFunc = miniuimgr.OpenUI
  
  local function newOpenUIFunc(...)
    local paramList = {
      ...
    }
    local name = paramList[2]
    if MiniUiHideList[name] and isSandboxHideOldUi then
      return
    end
    oldOpenUIFunc(...)
  end
  
  miniuimgr.OpenUI = newOpenUIFunc
  local oldShowUIFunc = miniuimgr.ShowUI
  
  local function newShowUIFunc(...)
    local paramList = {
      ...
    }
    local name = paramList[2]
    if MiniUiHideList[name] and isSandboxHideOldUi then
      return
    end
    oldShowUIFunc(...)
  end
  
  miniuimgr.ShowUI = newShowUIFunc
end

local function SafeOperate(name, isShow)
  if getglobal(name) then
    if isShow then
      getglobal(name):Show()
    else
      getglobal(name):Hide()
    end
  end
end

local function SetChildFrameVisible(frame, tValue)
  for k, v in pairs(tValue) do
    local childFrame = frame:GetChildFrame(k)
    if nil ~= childFrame then
      if v then
        childFrame:Hide()
      else
        childFrame:Show()
      end
    end
  end
end

local function SafeShowExitBtn(isShowExitBtn)
  if isAbroadEvn() then
    isShowExitBtn = gIsHideExitUI and gIsHideExitUI() or isShowExitBtn
    print("[SafeShowExitBtn]\229\188\186\229\136\182\230\152\190\231\164\186\233\128\128\229\135\186\230\140\137\233\146\174isShowExitBtn=", isShowExitBtn)
    if getglobal("GongNengFrame") then
      SafeOperate("GongNengFrameSettingBtn", isShowExitBtn)
      SafeOperate("GongNengFrameExitBtn", isShowExitBtn)
    end
  else
    SafeOperate("GongNengFrameSettingBtn", true)
    if getglobal("GongNengFrameExitBtn") then
      if isShowExitBtn then
        SafeOperate("GongNengFrame", true)
        SafeOperate("GongNengFrameExitBtn", true)
      else
        SafeOperate("GongNengFrameExitBtn")
      end
    end
  end
end

function SandboxHidePlayMainUi(isHide)
  if IsUiFrameMgrNull() then
    return
  end
  if isHide then
    if CurMainPlayer then
      CurMainPlayer:setUIHide(true)
    end
  else
    if CurMainPlayer then
      CurMainPlayer:setUIHide(false)
    end
    if GameUI then
      GameUI:setUIHide(false)
    end
  end
  isSandboxHideOldUi = isHide
  if isHide then
    for k, v in pairs(OldUiHideList) do
      SafeOperate(k)
    end
    for k, v in pairs(OldChildUiHideList) do
      local frame = getglobal(k)
      if nil ~= frame then
        SetChildFrameVisible(frame, v)
      end
    end
    local miniuiMgr = GetInst("MiniUIManager")
    if miniuiMgr then
      for k, v in pairs(MiniUiHideList) do
        if miniuiMgr:IsShown(k) then
          miniuiMgr:HideUI(k)
        end
      end
    end
  end
  SafeShowExitBtn(isHide)
  SandboxOverrideMiniUi()
end

function SandboxInputEscHandle()
  local menuFrame = getglobal("SetMenuFrame")
  if not menuFrame then
    return 0
  end
  if menuFrame:IsShown() then
    SetMenuFrame_OnClick()
    return 1
  else
    GongNengFrameSetGNBtn_OnClick()
  end
  return 0
end

function SandboxOverrideOldUiShow()
  if IsHadOverrideOldUiShow then
    return
  end
  IsHadOverrideOldUiShow = true
  if g_OldShowGameTips ~= _G.ShowGameTips then
    g_OldShowGameTips = _G.ShowGameTips
  end
  _G.ShowGameTips = SandboxShowGameTips
  if g_sandbox_old_getglobal ~= SandboxGetGlobal then
    g_sandbox_old_getglobal = _G.getglobal
  end
  _G.getglobal = SandboxGetGlobal
end

function SandboxExitGame()
  if GongNengFrameExitBtn_OnClick then
    GongNengFrameExitBtn_OnClick()
  elseif GongNengFrameExitGNBtn_OnClick then
    GongNengFrameExitGNBtn_OnClick()
  end
end

function SandboxCoreUIEndPlay()
  GetInst("MiniUIManager"):CloseUI("chat_view")
end

function SandboxChatViewChange(vis, posx, poxy, scalex, scaley)
  if GetInst("MiniUIManager") then
    local chatViewCtrl = GetInst("MiniUIManager"):GetCtrl("chat_view")
    if chatViewCtrl and chatViewCtrl.view and chatViewCtrl.view.root then
      local content = chatViewCtrl.view.root:getChild("content")
      local size = chatViewCtrl.view.root:getSize()
      content:setPosition(posx * size.width / 1280, poxy * size.height / 720)
      content:setScale(scalex, scaley)
      content:setVisible(vis)
    end
  end
end

function SandboxShowChatView()
  if MultiChatBtn_OnClick then
    MultiChatBtn_OnClick()
  end
end

function SandboxResetChatView()
  GetInst("MiniUIManager"):CloseUI("chat_viewAutoGen")
  SandboxShowChatView()
end

function SandboxShowRoomInfoView()
  if InteractiveBtn_OnClick then
    InteractiveBtn_OnClick()
  end
end

function SandboxShowSettingBtn()
  if GameSet_OnClick then
    GameSet_OnClick()
  end
end

function SandboxGameSetBtnShow()
  if GameSetBtn_OnShow then
    GameSetBtn_OnShow()
  end
end

function SandboxGameSetBtnHide()
  if GameSetBtn_OnHide then
    GameSetBtn_OnHide()
  end
end

function SandboxMicSwitchBtn()
  if MicSwitchBtn_OnClick then
    MicSwitchBtn_OnClick()
  end
end

function SandboxHornSwitchBtn()
  if SpeakerSwitchBtn_OnClick then
    SpeakerSwitchBtn_OnClick()
  end
end

function SandboxGetHeadTexture(icon, uin)
  if not HeadCtrl then
    return
  end
  uin = tonumber(uin)
  local model = 0
  local skinId = 0
  local isHeadAvt = 0
  local headUrl
  local url = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. uin .. "&" .. http_getS1Map()
  
  local function callback(data)
    if data and data.ret == 0 then
      local profile = data.profile or {}
      local roleInfo = profile.RoleInfo
      if roleInfo then
        isHeadAvt = tonumber(roleInfo.HasAvatar) or 0
        skinId = tonumber(roleInfo.SkinID) or 0
        model = tonumber(roleInfo.Model) or 0
      end
      local header = profile.header
      if header then
        headUrl = header.url
      end
      HeadCtrl:SetPlayerHeadByUin(icon, uin, model, skinId, isHeadAvt)
    else
      MiniLog("\232\175\183\230\177\130\231\142\169\229\174\182profile\229\164\177\232\180\165:", url)
    end
  end
  
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function GetCloudServiceMapApiUrlByCountryCode()
  if ns_version and ns_version.cloud_service_map and ns_version.cloud_service_country and ns_version.cloud_apiUrl then
    local cz = gFunc_getCountry()
    local serverMaps = ns_version.cloud_service_map or {}
    local serCountry = ns_version.cloud_service_country or {}
    local czIdx = serCountry[cz]
    if czIdx then
      local info = serverMaps[czIdx]
      if info then
        return info.apiUrl
      end
    end
    return ns_version.cloud_apiUrl
  end
  return ""
end

function SetSandboxAssetProgress(text)
  if IsUiFrameMgrNull() then
    return
  end
  local loadTipUi = getglobal("LoadingFrameSandboxAssetTips")
  if not loadTipUi or not text then
    return
  end
  loadTipUi:SetText(text)
  local debugTips = getglobal("LoadingFrameSandboxAssetDebugTips")
  if IsDebug() then
    local r, g, b = 255, 0, 0
    loadTipUi:SetTextColor(r, g, b)
    debugTips:SetTextColor(r, g, b)
  end
end

function IsDebug()
  return LuaInterface and LuaInterface:isdebug()
end

function SandboxSendFriendApply(uin)
  GetInst("BattleEndFriendListGData"):AddFriend(uin)
end

function SandboxHasFriend(uin)
  return GetFriendDataByUin(uin) ~= nil
end

function SandboxRegisterServiceListeners()
  RegisterServiceListeners()
  if not friendservice.enabled or GetClientInfo():isEditorEditingMode() then
    return
  end
  friendservice.load()
end

function SandboxGetFriendList()
  local uinTable = {}
  for k, v in pairs(GetFriendList()) do
    if v then
      table.insert(uinTable, v.uin)
    end
  end
  if 0 < #uinTable then
    return TableToStr(uinTable)
  end
  return ""
end

function SandboxFriendFollow(targetUin)
  MiniLog("SandboxFriendFollow", targetUin)
  if GetInst("InviteFriendListInterface") then
    MiniLog("SandboxFriendFollowSucceed")
    GetInst("InviteFriendListInterface"):FriendFollow(targetUin)
  end
end

function SandboxOpenInviterList()
  MiniLog("SandboxOpenInviterList")
  if GetInst("InviteFriendListInterface") then
    MiniLog("SandboxOpenInviterListSucceed")
    GetInst("InviteFriendListInterface"):OpenInviterList()
  end
end

function SandboxYouMeInit()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:isInit()
  end
  return false
end

function StudioStandReportEvent(sID, cID, oID, event, eventTbStr)
  MiniLog("StudioStandReportEvent eventTbStr=" .. eventTbStr)
  if not eventTbStr or type(eventTbStr) ~= "string" then
    return
  end
  local eventTb = json2table(eventTbStr)
  MiniLog("StudioStandReportEvent start eventTbStr=" .. tostring(TableToStr(eventTb)))
  standReportEvent(sID, cID, oID, event, eventTb)
end

function StudioOpenMiniCoinRechargeWindow()
  MiniLog("MiniStudio-Studio Open MiniCoin Recharge Window")
  local env_ = get_game_env()
  if env_ < 10 then
    MiniLog("MiniStudio-Domestic Open MiniCoin Recharge Window")
    DeveloperStoreOpenCoinConvertFrame_OnClick()
  else
    MiniLog("MiniStudio-Oversea Open MiniCoin Recharge Window")
    JumpToMiniCoinRechargeFrame()
  end
end

function SandboxGetMiniCoinNumber()
  local num = AccountManager:getAccountData():getMiniCoin()
  return num
end
