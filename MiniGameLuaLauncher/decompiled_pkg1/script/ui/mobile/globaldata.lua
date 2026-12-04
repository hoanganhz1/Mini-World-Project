local setmetatable = _G.setmetatable
local getmetatable = _G.getmetatable
local table = _G.table
local string = _G.string
local tostring = _G.tostring
local tonumber = _G.tonumber
local type = _G.type
local os = _G.os
local next = _G.next
local total_time = 3000000
local interval = 3
local map_fps = 0
local fps_timer = 0
local exit_reason = -1
local const_normalExitCode = -1
local exit_reason = const_normalExitCode
g_Privacy_Agreement_Url_Index = "11"
g_Article_Agreement_Url_Index = "12"
g_Children_Privacy_Agreement_Url_Index = "13"
local CJson = require("cjson")
local enum_payType = {
  minicion = 0,
  battalPass = 1,
  vip = 2
}
_G.g_enum_payType = enum_payType
ns_const = {__INT32__ = 2147483648, __UINT32__ = 4294967296}
WWWConfigLoaded = {}
ServerGMUin = {}
ns_data = {
  cf_md5s = {},
  patch_hotfix_error = 0,
  grlc = 0,
  server_map_topic = {},
  server_map_homepage = {},
  server_plugin = {},
  server_advert_config = {},
  mods_1000 = {},
  self_profile = nil,
  player_map_prefs = nil,
  prize_comment_history = nil,
  node_info = nil,
  needRefreshMarketActivityUI = false,
  friend_ignore_list = nil,
  mod_unlock_list = nil,
  my_creator_level = -1,
  open_room_wait_time = 2,
  alone_timeout = 10,
  alone_tips_show = false,
  login_alone_tips_show = false,
  muteData = {},
  itemUnlockedInfo = {},
  buildingBagSimpleInfo = {},
  business_def = {},
  speed_zip_down_start = false,
  cloud_server_cfg = {},
  use_mod_download_cache = 0
}
g_download_root = "data/http/ma/"
g_photo_root = "data/http/photo/"
g_audio_root = "data/http/customaudio/"
g_http_root = ""
g_http_root_map = ""
g_http_root_mail = ""
g_http_check_string = ""
g_http_root_voice = ""
g_server_interval = 0
g_client_start = 0
G_Battle_UI = {
  leftTitle = {
    text = "",
    uiName = "BattleEndFrameLeftTitle"
  },
  rightTitle = {
    text = "",
    uiName = "BattleEndFrameRightTitle"
  },
  leftDesc = {
    text = "",
    uiName = "BattleEndFrameLeftDesc"
  },
  leftLittleDesc = {
    text = "",
    uiName = "BattleEndFrameLeftLittleDesc"
  },
  rightLittleDesc = {
    text = "",
    uiName = "BattleEndFrameRightLittleDesc"
  },
  battleBtn = {isShow = true, uiName = "BattleBtn"},
  result = {
    isShow = true,
    uiName = "BattleEndFrameResult"
  },
  resultBkg = {
    isShow = true,
    uiName = "BattleEndFrameResultBkg"
  },
  reopen = {
    isShow = true,
    uiName = "BattleEndFrameReopen"
  }
}
g_developerstore_redpoint_records = {}
g_from_activity_ui_open_account_manager_ui = 0
g_community_enter_stamp = 0
local g_log_id = 0
local g_scene_id = 0

function get_log_id()
  return g_log_id or 0
end

function set_log_id(id)
  g_log_id = id
end

function get_scene_id()
  return g_scene_id or 0
end

function set_scene_id(id)
  g_scene_id = id
end

function get_session_id()
  if ReportMgr and ReportMgr.getSession_id then
    return ReportMgr:getSession_id() or 0
  end
  return 0
end

function get_game_session_id()
  local SessionId = ""
  if ReportMgr and ReportMgr.getGameSessionId then
    SessionId = ReportMgr:getGameSessionId() or ""
  end
  return SessionId
end

function gGenerateGameSessionId(worldId)
  if ReportMgr.updateGameSessionId then
    return ReportMgr:generateGameSessionId(tostring(worldId))
  else
    return ReportMgr:generateGameSessionId()
  end
end

function gGetPrevGameSessionId()
  if ReportMgr.getPrevGameSession then
    return ReportMgr:getPrevGameSession()
  end
  return ""
end

function gClearGameSessionId()
  if ReportMgr.clearGameSessionId then
    local gameSessionId = get_game_session_id()
    LogGameEvent("\230\184\133\233\153\164\230\151\165\229\191\151\229\133\172\229\143\130 gameSessionId=", gameSessionId)
    ReportMgr:clearGameSessionId()
  end
end

function gUpdateGameSessionId()
  local worldId = gGetReportWorldId()
  if ReportMgr.updateGameSessionId then
    ReportMgr:updateGameSessionId(worldId)
    local gameSessionId = get_game_session_id()
    LogGameEvent("\230\155\180\230\150\176\230\151\165\229\191\151\229\133\172\229\143\130 worldId=", worldId, ",gameSessionId=", gameSessionId)
  end
end

function resetLogIdAndSceneId()
  g_log_id = 0
  g_scene_id = 0
end

function IsInRecords(uin, mapid)
  local uin_rmaps = g_developerstore_redpoint_records[uin]
  if uin_rmaps then
    for i = 1, #uin_rmaps do
      if mapid and uin_rmaps[i] == mapid then
        return true
      end
    end
  end
  return false
end

function IsCanShowRedPoint(uin, mapid)
  if IsInRecords(uin, mapid) then
    return false
  end
  return true
end

function ChangeRedPointRecords(uin, mapid)
  if IsInRecords(uin, mapid) then
    return
  end
  local uin_rmaps = g_developerstore_redpoint_records[uin]
  if g_developerstore_redpoint_records and uin_rmaps then
    table.insert(uin_rmaps, mapid)
  elseif g_developerstore_redpoint_records then
    g_developerstore_redpoint_records[uin] = {mapid}
  end
end

function addWWWGrlc()
  ns_data.grlc = ns_data.grlc + 1
  return "grlc=" .. ns_data.grlc
end

function InitServerUrls()
  print("InitServerUrls")
  g_http_root = ClientUrl:GetUrlString("Http")
  print("g_http_root = " .. g_http_root)
  if get_version_ma_map_url then
    g_http_root_map = get_version_ma_map_url()
  else
    g_http_root_map = ClientUrl:GetUrlString("HttpMap")
  end
  print("g_http_root_map = " .. g_http_root_map)
  g_http_root_mail = ClientUrl:GetUrlString("HttpMail")
  print("g_http_root_mail = " .. g_http_root_mail)
  g_http_check_string = ClientUrl:GetUrlString("HttpCheckString")
  if ClientUrl:GetUrlString("HttpReportPic") then
    g_http_report_pic = ClientUrl:GetUrlString("HttpReportPic") or ""
  else
    g_http_report_pic = ""
  end
  if ClientUrl:GetUrlString("HttpCommon") then
    g_http_common = ClientUrl:GetUrlString("HttpCommon") or ""
  else
    g_http_common = ""
  end
  g_http_root_voice = ClientUrl:GetUrlString("HttpVoice")
end

g_game_env = nil

function get_game_env()
  if not g_game_env then
    g_game_env = GetIWorldConfig():getGameData("game_env")
  end
  return g_game_env
end

function set_game_env(e_)
  GetIWorldConfig():setGameData("game_env", e_)
end

function getServerNow()
  return os.time() - g_server_interval
end

function setServerNow(time_)
  g_server_interval = os.time() - time_
  if g_client_start == 0 then
    g_client_start = getServerNow()
  end
end

function get_game_lang()
  return GetIWorldConfig():getGameData("lang")
end

function get_game_lang_code()
  return GetClientInfo():getLanguageCode()
end

function set_game_country(country)
  if gFunc_setCountry and country then
    gFunc_setCountry(country)
  end
end

function clear_game_country()
  if gFunc_clearCountry then
    gFunc_clearCountry()
  end
end

function get_country_ip()
  if gFunc_getCountryIP then
    return gFunc_getCountryIP()
  end
  return ""
end

function set_country_ip(country)
  if gFunc_setCountryIP and country then
    gFunc_setCountryIP(country)
  end
end

function get_game_country_os()
  if gFunc_getCountryOs then
    return gFunc_getCountryOs()
  end
  return ""
end

function get_lang_os()
  if gFunc_getLanguageOs then
    return gFunc_getLanguageOs()
  end
  return ""
end

function get_device_ip()
  if gFunc_GetDeviceIp then
    return gFunc_GetDeviceIp()
  end
  return ""
end

function get_device_firsttime()
  if gFunc_GetDeviceFirstTime then
    return gFunc_GetDeviceFirstTime()
  end
  return ""
end

function get_device_lasttime()
  if gFunc_GetDeviceLastTime then
    return gFunc_GetDeviceLastTime()
  end
  return ""
end

function get_device_accountcountry()
  if gFunc_GetDeviceAccountCountry then
    return gFunc_GetDeviceAccountCountry()
  end
  return ""
end

function getShortUin(uin_)
  if not isAbroadEvn() then
    return uin_
  end
  local uinIsString = type(uin_) == "string"
  if uin_ then
    local uin = tonumber(uin_)
    if uin and 1000000000 < uin then
      uin_ = uin - 1000000000
    end
  end
  if uinIsString then
    return tostring(uin_)
  else
    return uin_
  end
end

function getLongUin(uin_)
  if not isAbroadEvn() then
    return uin_
  end
  local uinIsString = type(uin_) == "string"
  if uin_ then
    local uin = tonumber(uin_)
    if uin and uin < 1000000000 then
      uin_ = uin + 1000000000
    end
  end
  if uinIsString then
    return tostring(uin_)
  else
    return uin_
  end
end

function getDebugString()
  local env_ = get_game_env()
  if env_ == 1 or env_ == 11 then
    return "_debug"
  elseif env_ == 2 or env_ == 12 then
    return "_test2"
  else
    return ""
  end
end

function getLuaConfigName(name_)
  return name_ .. getDebugString() .. ".lua"
end

function getForeignDirString()
  local env_ = get_game_env()
  if 10 <= env_ then
    return "foreign/"
  else
    return ""
  end
end

function getLuaConfigFileInfo(name_)
  Log("call getLuaConfigFileInfo=" .. name_)
  local file_name_ = g_http_root .. "miniw/" .. getForeignDirString() .. "ma/" .. getLuaConfigName(name_)
  local download_ = g_download_root .. getLuaConfigName(name_)
  print("getLuaConfigFileInfo(): name_ = ", name_)
  print("getLuaConfigFileInfo(): file_name_ = ", file_name_)
  print("getLuaConfigFileInfo(): download_ = ", download_)
  return file_name_, download_
end

function getLuaConfigFileInfoWithLang(name_)
  local file_name = name_
  local fileUrl = ""
  local downloadName = ""
  local nowLang = get_game_lang()
  if GameEnum.eUniverseOperationLangs[nowLang] then
    file_name = file_name .. "_" .. nowLang .. getDebugString()
    fileUrl = g_http_root .. "miniw/" .. getForeignDirString() .. "ma/" .. file_name .. ".lua"
    downloadName = g_download_root .. file_name .. ".lua"
  else
    file_name = file_name .. getDebugString()
    fileUrl = g_http_root .. "miniw/" .. getForeignDirString() .. "ma/" .. file_name .. ".lua"
    downloadName = g_download_root .. file_name .. ".lua"
  end
  return file_name, fileUrl, downloadName
end

function isAbroadEvn()
  return get_game_env() >= 10
end

function resetLangText(t, txt_name)
  local lang_now = get_game_lang()
  if isAbroadEvn() then
    if txt_name == "txt" then
      Log("resetLangText ====================")
    end
    local key_ = txt_name
    if 0 < lang_now then
      key_ = txt_name .. "_" .. lang_now
    end
    if t[key_] then
      t[txt_name] = t[key_]
    elseif t[txt_name .. "_x"] then
      t[txt_name] = t[txt_name .. "_x"]
    elseif t[txt_name .. "_1"] then
      t[txt_name] = t[txt_name .. "_1"]
    elseif txt_name == "title" then
      t[txt_name] = nil
    end
  elseif 0 < lang_now then
    local lang_ = txt_name .. "_" .. lang_now
    if t[lang_] then
      t[txt_name] = t[lang_]
    end
  end
end

function GetRoleSkinDisplayJumpConfig(skinId)
  local config = ns_shop_config2.SkinDetailsPageJump
  if not (config and skinId and config[skinId] and config[skinId].action and g_jump_ui_switch[config[skinId].action]) or not check_apiid_ver_conditions(config[skinId]) then
    return nil
  end
  return config[skinId]
end

function GetRoleSkinJumpConfig(skinId)
  local config = ns_shop_config2.SkinJumpConfig
  if not (config and skinId and config[skinId] and config[skinId].action) or not g_jump_ui_switch[config[skinId].action] then
    return nil
  end
  if IsRoleSkinJumpToSwitchOpen == nil then
    if check_apiid_ver_conditions(config) then
      IsRoleSkinJumpToSwitchOpen = true
    else
      IsRoleSkinJumpToSwitchOpen = false
    end
  end
  if IsRoleSkinJumpToSwitchOpen then
    return config[skinId]
  end
  return nil
end

g_jump_ui_switch = {
  [1] = function(type)
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.mounts, type)
  end,
  [2] = function(type)
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.skinLib, type)
  end,
  [3] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.role)
  end,
  [4] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.item)
  end,
  [5] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.recharge)
  end,
  [6] = function()
    if not threadpool.running then
      g_DelayedTaskMgr:PushTask(function()
        JumpToHomeChest()
      end, "JumpToHomeChest")
    else
      JumpToHomeChest()
    end
  end,
  [7] = function()
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    ActivitBtnFunc("ShareReservation")
  end,
  [8] = function()
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    ActivitBtnFunc("GetMiniBeanReward")
  end,
  [9] = function()
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    ActivitBtnFunc("ActivationCodeReward")
  end,
  [10] = function()
    JumpToMiniWorks()
  end,
  [11] = function(param)
    JumpToMultiplayer(param)
  end,
  [12] = function()
    InteractiveBtn_OnClick()
  end,
  [13] = function()
    FeedBackBtn_OnClick()
  end,
  [15] = function()
    JumpToMiniWorks()
  end,
  [16] = function()
    OpenMarketActivityFrame()
  end,
  [17] = function()
    LobbyFrameAccountBtn_OnClick()
    AccountSecuritySettingsBtn_OnClick()
  end,
  [18] = function()
    JumpToMiniWorks()
    MiniworksGotoLabel(8)
  end,
  [19] = function()
    JumpToPlayerCenter()
  end,
  [20] = function()
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    ActivitBtnFunc("FriendRecall")
  end,
  [21] = function()
    JumpToMiniWorks()
    MiniworksGotoLabel(4)
  end,
  [22] = function()
    JumpToCommunity()
  end,
  [23] = function(shequ_info_)
    MiniLobbyFrameBottomCommunity_with_info(shequ_info_)
  end,
  [24] = function(url_)
    if IsShouQChannel() then
      JumpToQQBuLuo()
    else
      g_openBrowserUrlAuth(url_)
    end
  end,
  [25] = function(wid_)
    Log("OpenMapInfo:woid_ = " .. wid_)
    ShowMiniWorksMapDetailByMapID(wid_)
  end,
  [26] = function(param)
    Log("open_avatar")
    threadpool:work(function()
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      local inst = GetInst("SkinShopRecommendConfig")
      local tabData = inst:getTabData()
      if param and (type(param) == "table" or type(param) == "number") then
        local function refreshFunc()
          local ShopCustomSkinLibv2Ctrl = GetInst("MiniUIManager"):GetCtrl("ShopCustomSkinLibv2")
          
          if type(param) == "table" then
            if ShopCustomSkinLibv2Ctrl then
              ShopCustomSkinLibv2Ctrl:JumpWithShare(param)
            else
              GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):JumpWithShare(param)
            end
          elseif type(param) == "number" then
            if ShopCustomSkinLibv2Ctrl then
              ShopCustomSkinLibv2Ctrl:JumpWithModelID(param)
            else
              GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):JumpWithModelID(param)
            end
          end
        end
        
        ShopJumpTabView(shoptabDta.customSkinLib, 6, {
          tabType = tabData.customSkinLibv2.index
        })
        refreshFunc()
      else
        ShopJumpTabView(shoptabDta.customSkinLib, param, {
          tabType = tabData.customSkinLibv2.index
        })
      end
    end)
  end,
  [27] = function()
    InteractiveBtn_OnClick()
    press_btn("MyFriendsEntry1ChatBtn")
    press_btn("FriendFrameChatMiniCaptionTypeBtn1")
  end,
  [28] = function()
    JumpToLocalMap()
    CreateArchive_OnClick()
    if GetInst("MiniUIManager"):IsShown("CreateWorldAutoGen") then
      if GetInst("MiniUIManager"):GetCtrl("CreateWorld") then
        local createWorldCtrl = GetInst("MiniUIManager"):GetCtrl("CreateWorld")
        createWorldCtrl:CreateWorldModeSelectBtnTemplate_OnClick(createWorldCtrl.view.widgets.mainnode[3], nil)
      end
    else
      CreateWorldFrameAdvancedSetBtn_OnClick()
      CreateWorldTabBtnTemplate_OnClick(2)
    end
  end,
  [29] = function(id)
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    local frame_name = "MiniTreasury" .. (id or 1)
    local btnName = frame_name .. "Btn"
    ActivitBtnFunc(frame_name)
    local list = getglobal("RewardTypeBox")
    local btnHeight = 100
    local offsetY = -(tonumber(id) - 1) * 100
    list:setCurOffsetY(offsetY)
    getglobal(btnName):SetChecked(true)
  end,
  [30] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.commend)
  end,
  [31] = function(gid)
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    if type(gid) == "number" or type(gid) == "string" then
      gid = tonumber(gid)
      ShopJumpTabView(shoptabDta.gift, 0, nil, nil, gid)
    else
      ShopJumpTabView(shoptabDta.gift, 0, gid)
    end
  end,
  [32] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.prizeDraw)
  end,
  [33] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.advert)
  end,
  [34] = function()
    MiniLobbyFrameTopComeBackBtn_OnClick()
  end,
  [35] = function()
    threadpool:work(function()
      JumpToBattlePass()
    end)
  end,
  [36] = function(id, enterType, params)
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.skinLib, enterType)
    if type(id) == "string" then
      id = tonumber(id)
    end
    if not id or type(id) ~= "number" then
      return
    end
    onOpenShopSetFrameLevel()
    if not GetInst("UIManager"):GetCtrl("Shop") then
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.commend)
      GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
    end
    GetInst("UIManager"):GetCtrl("Shop"):SetShopResetCall(function()
      onCloseShopSetFrameLevel()
    end)
    GetInst("UIManager"):Open("ShopSkinDisplay", {
      skinId = id,
      tabType = 2,
      enterType = enterType or 0,
      params = params
    })
  end,
  [37] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.advert, nil, {tabType = 2})
  end,
  [38] = function(AdPosition)
    SiftFramePlayAd(AdPosition)
  end,
  [39] = function()
    GetInst("UIManager"):Open("noviceWelfare")
  end,
  [40] = function()
    JumpToLocalMap()
    CreateArchive_OnClick()
    CreateWorldTabBtnTemplate_OnClick(2)
  end,
  [41] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.subscription)
  end,
  [42] = function()
    JumpToLocalMap()
  end,
  [43] = function()
    if BirthdayPartyMgr then
      BirthdayPartyMgr:ShowRightView()
    end
  end,
  [44] = function()
    getglobal("MiniWorksFrame"):Show()
    MiniworksGotoLabel(10)
  end,
  [45] = function()
    GetInst("UIManager"):Open("CreatorFestival")
  end,
  [46] = function()
    getglobal("MiniWorksFrame"):Show()
    MiniworksGotoLabel(11)
  end,
  [47] = function()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/activitychinesestyle",
      "miniui/miniworld/c_activity"
    })
    GetInst("MiniUIManager"):OpenUI("main", "miniui/miniworld/activitychinesestyle", "MiniUINationalDayMain")
  end,
  [48] = function()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/weekend_package",
      "miniui/miniworld/c_weekend_package"
    })
    GetInst("MiniUIManager"):OpenUI("WeekendGift", "miniui/miniworld/weekend_package", "WeekendGiftAutoGen")
  end,
  [49] = function()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/signin",
      "miniui/miniworld/c_activity"
    })
    GetInst("MiniUIManager"):OpenUI("main_guard", "miniui/miniworld/signin", "main_guardAutoGen")
  end,
  [50] = function(id)
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    local frame_name = "LuckSquare"
    local btn_name = frame_name .. "Btn"
    ActivitBtnFunc(frame_name)
    getglobal(btn_name):SetChecked(true)
  end,
  [51] = function(id)
    if ActivityConcertMgr then
      ActivityConcertMgr:ShowActivityPaper()
    end
  end,
  [52] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.sprayPaint, nil, {tabType = 3})
  end,
  [53] = function(id)
    GetInst("countryTreasureDataMgr"):InitPlayerData()
  end,
  [54] = function(id)
    GetInst("MiNiMusicFestivalService"):OpenUI()
  end,
  [55] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.gashapon)
  end,
  [56] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.gashapon, nil, {
      subTabType = shoptabDta.mountsMall
    })
  end,
  [57] = function()
    if if_show_weapon() then
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      if if_show_shop_weaponStyle() then
        ShopJumpTabView(shoptabDta.exclusive, nil, {subTabType = 17})
      else
        ShopJumpTabView(shoptabDta.customSkinLib, nil, {tabType = 3})
      end
    end
  end,
  [58] = function(id)
    local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(id)
    if weaponDef then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/c_shop"
      })
      GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {weaponDef = weaponDef, enterType = 1})
    end
  end,
  [59] = function(id)
    GetInst("developerDataMgr"):openPanel()
  end,
  [64] = function()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/newNoviceTask",
      "miniui/miniworld/c_newNoviceTask"
    })
    GetInst("MiniUIManager"):OpenUI("NewNoviceTaskLanding", "miniui/miniworld/newNoviceTask", "NewNoviceTaskLandingAutoGen")
  end,
  [65] = function()
    GetInst("chinesenewyearMgr"):openMainMapUI()
    GetInst("TangDynastyService"):OpenUI("main_mlbxtrAutoGen")
  end,
  [66] = function()
    GetInst("chinesenewyearMgr"):openMainMapUI()
    GetInst("chinesenewyearMgr"):openTangyearUI()
  end,
  [67] = function()
    GetInst("chinesenewyearMgr"):openMainMapUI()
    GetInst("chinesenewyearMgr"):openYearbeastUI()
  end,
  [68] = function()
    GetInst("chinesenewyearMgr"):openMainMapUI()
    GetInst("chinesenewyearMgr"):openMarketUI()
  end,
  [69] = function()
    GetInst("chinesenewyearMgr"):openMainMapUI()
    GetInst("chinesenewyearMgr"):openMoneyGodUI()
  end,
  [70] = function()
    GetInst("chinesenewyearMgr"):openMainMapUI()
  end,
  [71] = function()
    GetInst("chinesenewyearMgr"):openMainMapUI()
    GetInst("chinesenewyearMgr"):openShangyuanUI()
  end,
  [72] = function(url)
    GetInst("PvpCompetitionManager"):openPvpEventByNotice(url)
  end,
  [73] = function()
    GetInst("ActivityAwakenManager"):OpenHall()
  end,
  [74] = function()
    GetInst("MiniWorkerManger"):OpenMiniWorkerMainView()
  end,
  [75] = function()
    GetInst("BoatFestivalManager"):OpenMainView()
  end,
  [76] = function(param)
    GetInst("NationalCreateFestivalMgr"):OpenMainView(param)
  end,
  [77] = function(param)
    GetInst("SocialHallDataMgr"):JumpToSocialScene()
  end,
  [91] = function(url)
    local apiId = GetClientInfo():GetAppId()
    if GetClientInfo():isAndroid() and apiId == 7 then
      local hmsVersionCode = InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("getHmsVersionCode"):setSignature("()I"):build():invokeStatic():getInt()
      if hmsVersionCode < 30003300 then
        open_http_link(url)
      else
        InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("onHwConfirmAndRewardBtn"):setSignature("()V"):build():invokeStatic()
      end
    elseif apiId == 2 or apiId == 13 then
      local result = Android:GetRealNameResult(2)
      if result == false then
        if GetClientInfo():isAndroid() then
          InvocationBuilder():setClassName("org/appplay/platformsdk/TMobileSDK"):setMethodName("callSdkCertification"):setSignature("()V"):build():invokeStatic()
        end
      else
        ShowGameTips("\229\183\178\229\174\140\230\136\144\229\174\158\229\144\141\232\174\164\232\175\129")
      end
    end
  end,
  [92] = function()
    local state, age = AccountSafetyCheck:MiniAutonymCheckState()
    if state then
      if age > IdentityNameAuthClass.AdultAge then
        MessageBox(4, GetS(5994))
      else
        MessageBox(4, GetS(5995))
      end
    else
      IdentityNameAuthClass.IsShow = true
      local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
      if adsType then
        ShowIdentityNameAuthFrame(true, nil, nil, nil, nil, adsType, true)
      else
        ShowIdentityNameAuthFrame(true)
      end
    end
  end,
  [93] = function()
    share_to_friend()
  end,
  [94] = function(url_)
    g_openBrowserUrlNoAuth(url_, 1)
  end,
  [95] = function()
    StatisticsAD("onclick", 15)
    SdkAdOnClick()
  end,
  [96] = function(url_, code_)
    if not GetClientInfo():CheckAppExist("com.app.Minibox") then
      g_openBrowserUrlAuth(url_)
    elseif GetClientInfo():pullTPApp("miniapp", "") then
      ns_data.needRefreshMarketActivityUI = true
    end
  end,
  [97] = function(url_, code_)
    Zhishu201803_out_share_OnClick()
  end,
  [98] = function(url_, code_)
    g_openShareUrlAuth(url_, code_)
  end,
  [99] = function(url_)
    open_http_link(url_)
  end,
  [100] = function()
    local state = AccountManager:hasBindedPhone()
    if state == 1 then
      MessageBox(4, GetS(22018))
    else
      ShowPhtoneBindingAwardFrame()
    end
  end,
  [1082] = function(url)
    ActivityMainFrame:Close()
    GetInst("CommonCompetitionManager"):openPvpEventByNotice(url)
  end,
  [1092] = function(action_url)
    ActivityMainFrame:Close()
    GetInst("CommonCompetitionManager"):directOpenCommonCompetitionRank(action_url)
  end,
  [1093] = function(action_url)
    ActivityMainFrame:Close()
    GetInst("CommonCompetitionManager"):directOpenCommonCompetitionActionReward(action_url)
  end,
  [300] = function()
    GetInst("ActivityDouluoManager"):OpenMainUI()
  end,
  [301] = function()
    GetInst("ActivityDouluoManager"):OpenMainUI()
    GetInst("ActivityDouluoManager"):OpenStage1()
  end,
  [302] = function()
    GetInst("ActivityDouluoManager"):OpenMainUI()
    GetInst("ActivityDouluoManager"):OpenStage2()
  end,
  [303] = function()
    GetInst("ActivityDouluoManager"):OpenMainUI()
    GetInst("ActivityDouluoManager"):OpenStage3()
  end,
  [304] = function()
    GetInst("ActivityDouluoManager"):OpenMainAndRank()
  end,
  [461] = function()
    JumpToPlayerCenter()
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabStudio)
  end,
  [462] = function()
    if GetInst("WorkSpaceDataManager") then
      GetInst("WorkSpaceDataManager"):UpdateSelfWorkInfo()
    end
  end,
  [467] = function()
    if check_topic_link_open() then
      local web = ClientUrl:GetUrlString("HttpDeveloperCenter", "/activity/apply-quality-map/index.html")
      local tmpCfg = ns_version.work_space
      if tmpCfg and tmpCfg.vipInviteUrl then
        web = tmpCfg.vipInviteUrl
      end
      local url = string.format("s6_%s?from=2&portrait=1", web)
      print("NewMiniWorksMainCtrl:specialLoaderCallBack url:", url)
      open_http_link(url)
    end
  end,
  [1000] = function()
    local activityTreasureMgr = activityTreasureMgr
    if activityTreasureMgr then
      activityTreasureMgr:MiniLobbyTreasureActivityBtn_OnClick()
    end
  end,
  [1001] = function(url_)
    local activityWholeCreateMgr = GetInst("activityWholeCreateMgr")
    if activityWholeCreateMgr then
      activityWholeCreateMgr:JumpWholeCreateView(url_)
    end
  end,
  [1083] = function()
    EnterOwnHomeLand()
  end,
  [1085] = function(...)
    activityRechargeRewardMgr:OpenCanViewRechargeView(...)
  end,
  [1088] = function(id)
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.weapon)
    if type(id) == "string" then
      id = tonumber(id)
    end
    if id and type(id) == "number" then
      local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(id)
      if weaponDef then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common",
          "miniui/miniworld/common_comp",
          "miniui/miniworld/c_shop"
        })
        GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {weaponDef = weaponDef})
      end
    end
  end,
  [1094] = function()
    MiniLobbyFrameCenterMiniWorks_OnClick(true)
  end,
  [1095] = function()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/guideu1"
    })
    GetInst("MiniUIManager"):OpenUI("MisraDiscountMallMain", "miniui/miniworld/MisraDiscountMall", "MisraDiscountMallAutoGen", {})
  end,
  [1091] = function(param)
    SocialHallActivityManager:ShowPuzzel(param)
  end
}
g_jump_ui_switch[1080] = function(activityId)
  print("jump to strong pop", activityId)
  if not activityId then
    print("Error: jump strong pop Info not have activity id info")
    return
  end
  local strongPopupConfigArray = CanViewNoticeStrongPop.mArray_strongPopupConfig
  for i, v in pairs(strongPopupConfigArray) do
    if tonumber(v.id) == tonumber(activityId) then
      GetInst("UIManager"):Open("StrongPopup", v)
      return
    end
  end
end
g_jump_ui_switch[1081] = function(mapId)
  print("jump mapId is", mapId)
  if setReportParamsCache then
    setReportParamsCache("46", "FACE_POPUP", "GameStartButton")
  end
  local mapIdTable = {}
  mapIdTable.mapId = tostring(mapId)
  mapIdTable.type = launchGameEnterType.quickEnter
  mapIdTable.createRoomType = launchGameCreateRoomType.autoCreate
  JsBridge:launchGame(mapIdTable)
end

function welfare_jump_report(btn_goto_type, task_id)
  if task_id then
    if task_id == 13136 then
      check_ma_share("gongyi201903btn")
      ActivityMainCtrl:Active(ActivityMainCtrl.def.type.welfare, true)
      ActivityMainCtrl:RequestWelfareRewardData()
    elseif task_id == 13135 then
      local http_req_url = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=jump&jump=" .. btn_goto_type .. "&id=" .. task_id .. "&" .. http_getS1()
      ns_http.func.rpc(http_req_url, nil, nil, nil, true)
      ActivityMainCtrl:RequestWelfareRewardData()
    end
  end
end

function share_to_friend()
  local tShareParams = {}
  tShareParams.shareType = t_share_data.ShareType.URL
  tShareParams.content = GetS(21550 + os.time() % 3)
  if ns_version.qq_share and ns_version.qq_share.inside_game and check_apiid_ver_conditions(ns_version.qq_share.inside_game) then
    tShareParams.imageUrl = ns_version.qq_share.inside_game.pic_url or ""
    tShareParams.url = ns_version.qq_share.inside_game.action_url or ""
    tShareParams.title = ns_version.qq_share.inside_game.title or ""
    tShareParams.content = ns_version.qq_share.inside_game.content or GetS(21550 + os.time() % 3)
    if tShareParams.url and string.sub(tShareParams.url, 1, 1) == "s" and string.sub(tShareParams.url, 3, 3) == "_" then
      tShareParams.url = url_addParams(tShareParams.url)
    end
  end
  t_share_data:SetMiniShareParameters(tShareParams)
  SetShareScene("MarketActivity", "")
  local title_, content_, url_, pic_url_
  if ns_version.qq_share and ns_version.qq_share.outer_game and check_apiid_ver_conditions(ns_version.qq_share.outer_game) then
    title_ = ns_version.qq_share.outer_game.title or ""
    content_ = ns_version.qq_share.outer_game.content or ""
    url_ = ns_version.qq_share.outer_game.action_url or ""
    pic_url_ = ns_version.qq_share.outer_game.pic_url or ""
    if url_ and string.sub(url_, 1, 1) == "s" and string.sub(url_, 3, 3) == "_" then
      url_ = url_addParams(url_)
    end
  end
  MiniwShare(pic_url_, url_, title_, content_)
end

function press_btn(name_)
  print("ShowActivityByType(): name_ = ", name_)
  local btn_ = getglobal(name_)
  print("ShowActivityByType(): btn_ = ", btn_)
  if btn_ then
    getglobal(name_):OnMouseDown(1, 1, 100, 100, 0)
    getglobal(name_):OnMouseUp(1, 0, 100, 100, 0)
  end
end

function cb_press_btn(name_)
  Log("cb_press_btn: [ " .. (name_ or "nil") .. " ]")
end

function g_openBrowserUrlNoAuth(url, type_)
  type_ = type_ or 1
  gFunc_openBrowserUrl(url, type_)
end

function g_openBrowserUrlAuth(url, type_)
  http_openBrowserUrl(url, type_)
end

function g_openShareUrlAuth(url, string_code)
  url = url or ""
  local uin_ = AccountManager:getUin() or 0
  if uin_ < 1000 then
    ShowGameTips(GetS(1073), 3)
    return
  end
  local long_url_ = url_addParams_share98(url)
  local nickName = AccountManager:getNickName()
  long_url_ = long_url_ .. "&nickname=" .. gFunc_urlEscape(nickName)
  Log("g_openShareUrlAuth=" .. long_url_)
  if SdkManager:isShareEnabled() then
    StartShareUrl(long_url_, string_code)
  else
    GetClientInfo():clickCopy(long_url_)
    ShowGameTips(GetS(739), 3)
  end
end

function http_openBrowserUrl(url_, type_)
  type_ = type_ or 1
  if string.sub(url_, 1, 1) == "s" and string.sub(url_, 3, 3) == "_" then
    url_ = url_addParams(url_)
  end
  if url_ then
    url_ = FilterZeroWidthChar(url_)
    if string.find(tostring(url_), "openBrowser=2", 0, true) or string.find(tostring(url_), "openbrowser=2", 0, true) then
      type_ = 2
    elseif string.find(tostring(url_), "openBrowser=1", 0, true) or string.find(tostring(url_), "openbrowser=1", 0, true) then
      type_ = 1
    elseif string.find(tostring(url_), "openBrowser=3", 0, true) or string.find(tostring(url_), "openbrowser=3", 0, true) then
      if GetClientInfo():isHarmony() then
        ShowGameTipsWithoutFilter("\230\173\163\229\156\168\231\187\180\230\138\164\228\184\173")
        return
      else
        http_openWindowBrowserUrl(url_)
        return
      end
    end
    gFunc_openBrowserUrl(url_, type_)
  end
end

function http_openWindowBrowserUrl(szUrl, nLeft, nTop, nWidth, nHeight)
  if string.sub(szUrl, 1, 1) == "s" and string.sub(szUrl, 3, 3) == "_" then
    szUrl = url_addParams(szUrl)
  end
  nLeft = nLeft or 0
  nTop = nTop or 0
  nWidth = nWidth or 0
  nHeight = nHeight or 0
  gFunc_openWindowBrowserUrl(szUrl, nLeft, nTop, nWidth, nHeight)
  GetClientInfo():setPause(true)
end

function GetDayTime(second)
  local day = math.floor(second / 86400)
  local remain = second - day * 86400
  local hour = math.floor(remain / 3600)
  remain = remain - hour * 3600
  local minute = math.floor(remain / 60)
  return day, hour, minute
end

function CalculateStringWidth(str)
  local language = get_game_lang()
  if language ~= 3 then
    local lenInByte = #tostring(str)
    local width = 0
    local i = 1
    while lenInByte >= i do
      local curByte = string.byte(str, i)
      local byteCount = 0
      if 224 <= curByte then
        width = width + 2
        byteCount = 3
      else
        width = width + 1
        byteCount = 1
      end
      i = i + byteCount
    end
    return width
  else
    local lenInByte = #tostring(str)
    local width = 0
    local i = 1
    while lenInByte >= i do
      local curByte = string.byte(str, i)
      if curByte <= 127 then
        width = width + 1
      end
      i = i + 1
    end
    local realWidth = math.ceil((lenInByte - width) / 4) + width
    return realWidth
  end
end

function CalculateStringReturnCount(str)
  local returnCount = 0
  local lenInByte = #tostring(str)
  local i = 1
  while lenInByte >= i do
    local curByte = string.byte(str, i)
    if curByte == 10 then
      returnCount = returnCount + 1
    end
    i = i + 1
  end
  return returnCount
end

function IsEmptyString(str)
  if str == "" then
    return true
  end
  local emptyCount = 0
  local lenInByte = #tostring(str)
  local i = 1
  while lenInByte >= i do
    local curByte = string.byte(str, i)
    if curByte == 0 or curByte == 32 then
      emptyCount = emptyCount + 1
    end
    i = i + 1
  end
  if emptyCount == lenInByte then
    return true
  else
    return false
  end
end

function IsTableEqual(table1, table2)
  local isEqual = true
  if not table1 or not table2 then
    isEqual = false
  else
    for k, v in pairs(table1) do
      local v2 = table2[k]
      if v2 == nil then
        isEqual = false
        break
      elseif type(v) ~= type(v2) then
        isEqual = false
        break
      elseif type(v) == "table" then
        isEqual = IsTableEqual(v, v2)
        if not isEqual then
          break
        end
      elseif v ~= v2 then
        isEqual = false
        break
      end
    end
  end
  return isEqual
end

function deep_copy_table(obj)
  if type(obj) == "table" then
    local temp = {}
    for k, v in pairs(obj) do
      if v == nil then
        temp[k] = nil
      elseif v == false then
        temp[k] = false
      else
        temp[k] = deep_copy_table(v)
      end
    end
    return temp
  elseif type(obj) == "string" or type(obj) == "number" or type(obj) == "boolean" then
    return obj
  elseif type(obj) == "function" then
    return obj
  end
end

function trimUrlFile(url)
  local ret = url
  local pos = string.find(ret, "?")
  if pos then
    ret = string.sub(ret, 1, pos - 1)
  end
  pos = ns_advert.func.reverseFind(ret, "/")
  if pos then
    ret = string.sub(ret, pos + 1)
  end
  return ret
end

function varTablePrinter(t, name)
  print(t, name)
end

function var_dump(t, name)
  print(t, name)
end

function safe_string2table(txt)
  if not txt then
    return
  end
  local ret = {}
  local config_ = "do local ret =\n" .. txt .. [[

return ret end]]
  local func = loadstring(config_)
  Log("type=" .. type(func))
  if func and type(func) == "function" then
    ret = func()
    if ret and type(ret) == "table" then
    else
      Log("ERROR: table data error = [" .. (txt or "nil") .. "]" .. gDebugTraceback())
      return {}
    end
  else
    xpcall(function()
      ret = JSON:decode(txt)
    end, function()
      print("try to parse JSON error----->>>")
    end)
  end
  return ret or {}
end

function table_tostring(t)
  local mark = {}
  local assign = {}
  
  local function ser_table(tbl, parent)
    mark[tbl] = parent
    local tmp = {}
    local type = type
    local string = string
    local table = table
    local tostring = tostring
    for k, v in pairs(tbl) do
      local key = type(k) == "number" and "[" .. k .. "]" or "[" .. string.format("%q", k) .. "]"
      if type(v) == "table" then
        local dotkey = parent .. key
        if mark[v] then
          table.insert(assign, dotkey .. "=" .. mark[v] .. "")
        else
          table.insert(tmp, key .. "=" .. ser_table(v, dotkey))
        end
      elseif type(v) == "string" then
        table.insert(tmp, key .. "=" .. string.format("%q", v))
      elseif type(v) == "number" or type(v) == "boolean" then
        table.insert(tmp, key .. "=" .. tostring(v))
      end
    end
    return "{" .. table.concat(tmp, ",") .. "}"
  end
  
  return ser_table(t, "ret") .. table.concat(assign, "")
end

function table_loadstring(strData)
  if strData == nil then
    return
  end
  local f = loadstring("do local ret=" .. strData .. " return ret end")
  if f then
    return f()
  end
end

global_kv_cache = {}

function getallkv(pfilename_, puin_)
  local uin_ = puin_ or AccountManager:getUin()
  if puin_ or 1000 <= uin_ then
    local filename_ = pfilename_ or "pic_cache"
    global_kv_cache[filename_] = global_kv_cache[filename_] or {}
    if global_kv_cache[filename_][uin_] and type(global_kv_cache[filename_][uin_]) == "table" then
      return global_kv_cache[filename_][uin_]
    end
    local file_ = g_photo_root .. filename_ .. "_" .. uin_ .. ".list"
    local s_ = gFunc_readTxtFile(file_)
    local t_ = table_loadstring(s_)
    t_ = t_ or {}
    global_kv_cache[filename_][uin_] = t_
    return t_
  end
end

function getkv(k, pfilename_, puin_)
  local uin_ = puin_ or AccountManager:getUin()
  if puin_ or 1000 <= uin_ then
    local filename_ = pfilename_ or "pic_cache"
    global_kv_cache[filename_] = global_kv_cache[filename_] or {}
    if global_kv_cache[filename_][uin_] and type(global_kv_cache[filename_][uin_]) == "table" then
      return global_kv_cache[filename_][uin_][k]
    end
    local file_ = g_photo_root .. filename_ .. "_" .. uin_ .. ".list"
    local s_ = gFunc_readTxtFile(file_)
    local t_ = table_loadstring(s_)
    t_ = t_ or {}
    global_kv_cache[filename_][uin_] = t_
    return t_[k]
  end
end

function savekv(filename_, uin_)
  local file_ = g_photo_root .. filename_ .. "_" .. uin_ .. ".list"
  if not global_kv_cache[filename_][uin_] or type(global_kv_cache[filename_][uin_]) ~= "table" then
    local s_ = gFunc_readTxtFile(file_)
    local t_ = table_loadstring(s_)
    t_ = t_ or {}
    global_kv_cache[filename_][uin_] = {}
    for key, value in pairs(global_neesave_kv[filename_][uin_]) do
      global_kv_cache[filename_][uin_][key] = value
    end
  else
  end
  local s_ = table_tostring(global_kv_cache[filename_][uin_])
  GetInst("UgcFileSystem"):SaveFile(file_, s_)
end

function setkv(k, v, pfilename_, puin_)
  local uin_ = puin_ or AccountManager:getUin()
  uin_ = tonumber(uin_)
  puin_ = tonumber(puin_)
  if puin_ or uin_ and 1000 <= uin_ then
    local filename_ = pfilename_ or "pic_cache"
    global_kv_cache[filename_] = global_kv_cache[filename_] or {}
    if global_kv_cache[filename_][uin_] and type(global_kv_cache[filename_][uin_]) == "table" then
      global_kv_cache[filename_][uin_][k] = v
    end
    local file_ = g_photo_root .. filename_ .. "_" .. uin_ .. ".list"
    local s_ = gFunc_readTxtFile(file_)
    local t_ = table_loadstring(s_)
    t_ = t_ or {}
    t_[k] = v
    s_ = table_tostring(t_)
    gFunc_writeTxtFile(file_, s_)
  end
end

function clearkv(k, pfilename_, puin_)
  local uin_ = puin_ or AccountManager:getUin()
  if puin_ or 1000 <= uin_ then
    local filename_ = pfilename_ or "pic_cache"
    global_kv_cache[filename_] = global_kv_cache[filename_] or {}
    if global_kv_cache and global_kv_cache[filename_] and global_kv_cache[filename_][uin_] then
      global_kv_cache[filename_][uin_] = {}
    end
  end
end

function getFunctionVpValue(function_, targert_name_)
  for i = 1, 128 do
    local k, v = debug.getupvalue(function_, i)
    if k then
      Log("getupvalue " .. k .. " / " .. type(v))
      if k == targert_name_ then
        Log("find tupvalue " .. k .. " / " .. type(v))
        return v
      end
    else
      break
    end
  end
end

function setFunctionVpValue(function_, targert_name_, value)
  for i = 1, 128 do
    local k, v = debug.getupvalue(function_, i)
    if k then
      if k == targert_name_ then
        Log("find tupvalue " .. k .. " / " .. type(v))
        return debug.setupvalue(function_, i, value)
      end
    else
      break
    end
  end
  return nil
end

function getFileExt(path_)
  local ret_ = ""
  if path_ then
    ret_ = path_:match(".+%.(%w+)$")
  end
  return ret_
end

function string_trim(s)
  return string.gsub(s, "^%s*(.-)%s*$", "%1")
end

function getHttpUrlLastPart(str_)
  local ts_ = string.reverse(str_)
  local k, i = string.find(ts_, "/")
  if not i then
    return str_
  end
  local m = string.len(ts_) - i + 2
  return string.sub(str_, m)
end

function copy_table(ori_tab)
  if type(ori_tab) ~= "table" then
    return nil
  end
  local new_tab = {}
  for i, v in pairs(ori_tab) do
    local vtyp = type(v)
    if vtyp == "table" then
      new_tab[i] = copy_table(v)
    elseif vtyp == "thread" then
      new_tab[i] = v
    elseif vtyp == "userdata" then
      new_tab[i] = v
    else
      new_tab[i] = v
    end
  end
  return new_tab
end

function tableNotEmpty(t)
  if type(t) == "table" then
    for k, v in pairs(t) do
      if k then
        return true
      end
    end
  end
  return false
end

uu = {}

function uu.get_time_stamp(str_)
  local s_ret = 0
  if str_ then
    if type(str_) == "number" then
      return str_
    elseif type(str_) == "string" and 19 <= #str_ then
      local ret = {}
      ret.year = tonumber(string.sub(str_, 1, 4)) or 2016
      ret.month = tonumber(string.sub(str_, 6, 7)) or 1
      ret.day = tonumber(string.sub(str_, 9, 10)) or 1
      ret.hour = tonumber(string.sub(str_, 12, 13)) or 0
      ret.min = tonumber(string.sub(str_, 15, 16)) or 0
      ret.sec = tonumber(string.sub(str_, 18, 19)) or 0
      s_ret = os.time(ret)
    end
  end
  return s_ret
end

function uu.to_str(v)
  local t_ = type(v)
  if t_ == "string" or t_ == "number" then
    return v .. "(" .. t_ .. ")"
  elseif t_ == "nil" then
    return "nil" .. "(" .. t_ .. ")"
  elseif t_ == "boolean" then
    if v then
      return "true" .. "(" .. t_ .. ")"
    else
      return "false" .. "(" .. t_ .. ")"
    end
  elseif t_ == "table" then
    return table.tostring(v) .. "(" .. t_ .. ")"
  else
    return tostring(v) .. "(" .. t_ .. ")"
  end
end

function WWW_get_cf_info_first()
  if ns_data.try_get_cf_info_first then
    return
  end
  Log("call WWW_get_cf_info_first")
  local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=get_cf_info&" .. http_getS1()
  local deviceId = GetClientInfo():getDeviceID() or ""
  local deviceParam = "&device_id=" .. deviceId
  reward_list_url_ = reward_list_url_ .. deviceParam
  ns_http.func.rpc(reward_list_url_, WWW_get_cf_info_first_callback, nil, nil, true)
  ns_data.try_get_cf_info_first = true
end

function WWW_get_cf_info_first_callback(ret)
  Log("call WWW_get_cf_info_first_callback")
  if type(ret) == "table" then
    if _G.g_writeFile then
      _G.g_writeFile("downloadMd5", table2json(ret))
    end
    ns_data.cf_md5s = ret
    if ret and ret.old_ui_flag then
      setkv("abtest_old_ui_flag", tonumber(ret.old_ui_flag))
    end
    if ns_data.cf_md5s._speed_zip_ then
      WWW_file_speed_zip()
      return
    end
    some_init_after_get_cf_info()
  else
    Log("WWW_get_cf_info_first_callback ret error.")
  end
end

function some_init_after_get_cf_info()
  WWW_file_shop_config()
  WWW_file_shop_config2()
  if WWW_file_get_black_tools then
    WWW_file_get_black_tools()
  end
  if _G.IsServerBuild then
    ns_data.info_update_finished = true
  end
end

function WWW_file_speed_zip()
  ns_data.speed_zip_down_start = true
  local name_ = "_speed_zip_"
  local url_ = ns_data.cf_md5s.cdn .. ns_data.cf_md5s[name_] .. ".zip"
  local file_name_ = g_download_root .. "cf_acc_pkg.lua"
  if gFunc_isStdioFileExist(file_name_) then
    ns_data.speed_zip_down_start = false
    some_init_after_get_cf_info()
    return
  end
  local server_request_id = gen_gid()
  if TechRecordUtils then
    TechRecordUtils.RecordReq("9999", ETechRecordType.Download_cfg_zip_file, {url = url_}, {request_id = server_request_id})
  end
  local userData = {filename = file_name_, request_id = server_request_id}
  ns_http.func.downloadFile(url_, file_name_, ns_data.cf_md5s[name_], WWW_file_speed_zip_callback, userData)
end

function get_speed_zip_dir()
  return g_download_root .. "speed_zip/"
end

function WWW_file_speed_zip_callback(userData, code, http_code)
  local filename = userData and userData.filename or ""
  if not gFunc_isStdioFileExist(filename or "") then
    ns_data.speed_zip_down_start = false
    some_init_after_get_cf_info()
    if TechRecordUtils then
      TechRecordUtils.RecordResp("9999", ETechRecordType.Download_cfg_zip_file, ETechRecordCode.Data_Empty, nil, {http_code = http_code}, userData)
    end
    return
  end
  if TechRecordUtils then
    TechRecordUtils.RecordResp("9999", ETechRecordType.Download_cfg_zip_file, ETechRecordCode.OK, nil, {http_code = http_code}, userData)
  end
  local dir = get_speed_zip_dir()
  if not gFunc_isStdioDirExist(dir) then
    gFunc_makeStdioDir(dir)
  end
  threadpool:work(function()
    CSOWorld:unzipFile2StdioDir(filename, dir)
    threadpool:wait(0.01)
    local ncount = 1
    for key, value in pairs(ns_data.cf_md5s) do
      local temppath = dir .. value
      if gFunc_isStdioFileExist(temppath) then
        local _, file_name_ = getLuaConfigFileInfo(key)
        if gFunc_setSmallFileTxt and gFunc_setSmallFileTxt(temppath, ns_http.sec, file_name_) then
          Log("gFunc_setSmallFileTxt ok" .. temppath .. "--" .. file_name_)
        else
          Log("gFunc_setSmallFileTxt failed" .. temppath .. "--" .. file_name_)
        end
        ncount = ncount + 1
        if ncount % 10 == 0 then
          threadpool:wait(0.01)
        end
      end
    end
    gFunc_deleteStdioDir(dir)
    ns_data.speed_zip_down_start = false
    some_init_after_get_cf_info()
  end)
end

function WWW_file_version()
  local requestId = gen_gid()
  local file_name_, download_ = getLuaConfigFileInfo("version")
  if TechRecordUtils then
    TechRecordUtils.RecordReq("10000", ETechRecordType.Query_Activity_List, {}, {request_id = requestId})
  end
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.version, WWW_file_version_callback, "cdn", {request_id = requestId})
end

function WWW_file_version2()
  do return end
  local file_name_, download_ = getLuaConfigFileInfo("version2")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.version2, WWW_file_version2_callback, "cdn")
end

function WWW_file_start_notice()
  local file_name_, download_ = getLuaConfigFileInfo("start_notice")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.start_notice, WWW_file_start_notice_callback, "cdn")
end

function WWW_file_tongji()
  local file_name_, download_ = getLuaConfigFileInfo("tongji")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.tongji, WWW_file_tongji_callback, "cdn")
end

function WWW_file_player_report()
  local file_name_, download_ = getLuaConfigFileInfo("player_report")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.player_report, WWW_file_player_report_callback, "cdn")
end

function WWW_file_garden()
  local file_name_, download_ = getLuaConfigFileInfo("garden")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.garden, WWW_file_server_garden_callback, "cdn")
end

function WWW_file_shop_config()
  local file_name_, download_ = getLuaConfigFileInfo("shop_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.shop_config, WWW_file_server_shop_config_callback, "cdn")
end

function WWW_file_shop_config2()
  local file_name_, download_ = getLuaConfigFileInfo("shop_config2")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.shop_config2, WWW_file_server_shop_config2_callback, "cdn")
end

function WWW_file_gift_config()
  local file_name_, download_ = getLuaConfigFileInfo("gift_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.gift_config, WWW_file_server_gift_config_callback, "cdn")
end

function WWW_file_treasure_chest_config()
  local file_name_, download_ = getLuaConfigFileInfo("treasure_chest_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.treasure_chest_config, WWW_file_server_treasure_chest_config_callback, "cdn")
end

function WWW_file_minidian_config()
  local file_name_, download_ = getLuaConfigFileInfo("minidian_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.minidian_config, WWW_file_server_ns_minidian_config_callback, "cdn")
end

function WWW_file_minidian_lottery_config()
  local cfgName = "minidian_lottery"
  local file_name_, download_ = getLuaConfigFileInfo(cfgName)
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s[cfgName], WWW_file_minidian_lottery_config_callback, "cdn")
end

function WWW_file_manor_config()
  local file_name_, download_ = getLuaConfigFileInfo("manor_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.manor_config, WWW_file_manor_config_callback, "cdn")
end

function WWW_file_comeback_config()
  if check_apiid_ver_conditions(ns_version.back_conf, false) then
    local file_name_, download_ = getLuaConfigFileInfo("back_config")
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.back_config, WWW_file_server_ns_back_config_callback, "cdn")
  end
end

function WWW_file_business_welfare_config()
  local file_name_, download_ = getLuaConfigFileInfo("business_welfare_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.business_welfare_config, WWW_file_business_welfare_config_callback, "cdn")
end

function WWW_file_business_paint_config()
  local file_name_, download_ = getLuaConfigFileInfo("business_painting")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.business_painting, WWW_file_business_paint_config_callback, "cdn")
end

function WWW_miniui_trigger_config()
  local file_name_, download_ = getLuaConfigFileInfo("trigger_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.trigger_config, WWW_miniui_trigger_config_callback, "cdn")
  local file_name_, download_ = getLuaConfigFileInfo("trigger_config_ex")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.trigger_config_ex, WWW_miniui_trigger_config_ex_callback, "cdn")
end

function WWW_file_business_weapon_config()
  local file_name_, download_ = getLuaConfigFileInfo("business_mall_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.business_mall_config, WWW_file_business_weaponskin_config_callback, "cdn")
end

function WWW_file_business_vip_config()
end

function WWW_file_business_config()
  local file_name_, download_ = getLuaConfigFileInfo("business_general_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.business_general_config, WWW_file_business_config_callback, "cdn")
end

function WWW_file_business_def()
  local file_name_, download_ = getLuaConfigFileInfo("business_def")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.business_def, WWW_file_business_def_callback, "cdn")
end

function WWW_file_ugc_config()
  local file_name, fileUrl, downloadName = getLuaConfigFileInfoWithLang("ugc_config")
  ns_http.func.downloadLuaConfig(fileUrl, downloadName, ns_data.cf_md5s[file_name], WWW_file_ugc_config_callback, "cdn")
end

function WWW_file_sysmsg_config()
  ShowGameTipsWithoutFilter("WWW_file_sysmsg_config")
  local file_name_, download_ = getLuaConfigFileInfo("msgcenter_channel")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.msgcenter_channel, WWW_file_sysmsg_config_callback, "cdn")
end

function WWW_file_sysmsg_config_callback(ret)
  GetInst("MessageCenterDataMgr"):Init()
  if type(ret) == "table" and next(ret) then
    GetInst("MessageCenterDataMgr"):SetStaticData(ret)
  end
end

function WWW_file_game_hall_config()
  pcall(function()
    print("---\230\139\137\229\143\150\229\164\167\229\142\133\229\143\175\232\167\134\229\140\150\233\133\141\231\189\174--", GetInst("GameHallDataManager"))
    if GetInst("GameHallDataManager") then
      GetInst("GameHallDataManager"):ReqCfg(0.5)
      threadpool:work(function()
        GetInst("GameHallDataManager"):SyncGetRoomConfig()
      end)
    else
      GetInst("VisualCfgMgr"):ReqCfg("GameLobby")
    end
  end)
end

function WWW_file_comeback_status()
  local platform = GetClientInfo():getPlatform()
  local ver = GetClientInfo():GetClientVersionStr()
  local apiid = GetClientInfo():GetAppId()
  local country = get_game_country() or "nil"
  local s1 = http_getS1()
  local param = string.format("%s&p=%s&a=%s&v=%s&c=%s", s1, platform, apiid, ver, country)
  local cf_url_ = g_http_root .. "miniw/mission?act=back_status&" .. param
  DebugMissionLog("\229\155\158\230\181\129-\230\151\167\229\155\158\230\181\129-\232\175\183\230\177\130\231\138\182\230\128\129[WWW_file_comeback_status]cf_url_:", cf_url_)
  ns_http.func.rpc(cf_url_, WWW_get_back_status_callback, nil, nil, true)
end

function WWW_firstrecharge_Status()
  newfirstrecharge_status = {isShowRenew = true}
  if if_show_first_pay() then
    local url = g_http_common .. "miniw/business?"
    local reqParams = {
      act = "chargereward_statusinfo",
      platform = GetClientInfo():getPlatform()
    }
    local paramStr, md5 = http_getParamMD5(reqParams)
    url = table.concat({
      url,
      paramStr,
      "&md5=",
      md5
    })
    threadpool:work(function()
      ns_http.func.rpc(url, WWW_firstrecharge_Status_callback, nil, nil, true, true)
    end)
  end
end

function WWW_file_birthday_party_config()
  local file_name_, download_ = getLuaConfigFileInfo("birthday")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.birthday, WWW_file_birthday_party_config_callback, "cdn")
end

function WWW_file_activity_concert_config()
  local file_name_, download_ = getLuaConfigFileInfo("concert")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.concert, WWW_file_activity_concert_config_callback, "cdn")
end

function WWW_file_business_advert_config()
  local file_name_, download_ = getLuaConfigFileInfo("business_advert_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.business_advert_config, WWW_file_business_advert_config_callback, "cdn")
end

ns_version = {}
action_conf = {}

function WWW_file_version2_callback(ret)
  Log("call WWW_file_version2_callback")
  if type(ret) == "table" then
    ns_hotfix.last_ret = ret
    ns_hotfix.check_version2(ret)
  else
    Log("WWW_file_version2_callback ret error.")
  end
end

function RedoHotfixFile()
  if not ns_hotfix then
    return
  end
  ns_hotfix.checked_version2 = false
  if ns_hotfix.last_ret then
    ns_hotfix.check_version2(ns_hotfix.last_ret)
  else
    WWW_file_version2()
  end
end

ns_shop_config = {}
ns_shop_config2 = {}
ns_gift_config = {}
ns_treasure_chest_config = {}
ns_minidian_config = {}
ns_battle_pass_conf = {}
ns_recharge_status_conf = {}

function WWW_file_server_shop_config_callback(ret)
  Log("call WWW_file_server_shop_config_callback")
  ns_shop_config = ret
end

function WWW_file_server_shop_config2_callback(ret)
  Log("call WWW_file_server_shop_config2_callback")
  ns_shop_config2 = ret or ns_shop_config or {}
  if ns_shop_config2.Pushactivity and ns_shop_config2.Pushactivitynew then
    ns_shop_config2.Pushactivity = ns_shop_config2.Pushactivitynew
    if ns_shop_config2.Pushactivity.gift_list then
      ns_shop_config2.Pushactivity.event_list = {}
      for key, value in pairs(ns_shop_config2.Pushactivity.gift_list) do
        if not ns_shop_config2.Pushactivity.event_list[value.eventid] then
          ns_shop_config2.Pushactivity.event_list[value.eventid] = {}
        end
        table.insert(ns_shop_config2.Pushactivity.event_list[value.eventid], value)
      end
    end
  end
  local eventMgr = GetInst("eventMgr")
  if eventMgr then
    eventMgr:dispatch(EnumGameEvent.CfgGet_ShopCfg2)
  end
end

function WWW_file_server_gift_config_callback(ret)
  Log("call WWW_file_server_gift_config_callback")
  ns_gift_config = ret
  GetInst("ShopConfig"):InitGiftConfig()
end

function WWW_file_server_ns_minidian_config_callback(ret)
  ns_minidian_config = ret
  GetInst("ShopConfig"):InitAdvertSwitchConfig()
  local shopAdvertCtrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
  if shopAdvertCtrl then
    shopAdvertCtrl:FilterAndSortPart()
  end
end

function WWW_file_minidian_lottery_config_callback(ret)
  ns_minidian_lottery_config = ret
end

ns_luck_square_config = {}
business_welfare_config = {}
ns_birthday_config = {}

function WWW_file_business_welfare_config_callback(ret)
  WWW_file_server_business_shop_gift_callback(ret)
  if ret and ret.lucky_block then
    ns_luck_square_config = ret.lucky_block
  end
  if ret and ret.birthday_block then
    ns_birthday_config = ret.birthday_block
  end
  if ret then
    business_welfare_config = ret
  end
end

ns_paint_config = {}

function WWW_file_business_paint_config_callback(ret)
  WWW_file_business_chatBubble_config_callback(ret)
  WWW_file_business_broadcast_config_callback(ret)
  if ret then
    ns_paint_config = ret
    GetInst("ShopPaintDataManager"):RequestOwnedInfo(true)
  end
end

function WWW_file_business_broadcast_config_callback(ret)
  if ret then
    ns_business_config.broadcast.orig = ret.BroadcastDef
    GetInst("BroadcastMgr"):Init()
  end
end

function WWW_file_business_chatBubble_config_callback(ret)
  if ret then
    ns_business_config.bubble_cfg.orig = ret.bubble_attr
    ns_business_config.bubble_cfg.reorg = nil
    GetInst("ChatBubbleMgr"):Init()
  end
end

ns_shop_forever_weaponskin_config = {}
ns_shop_all_weaponskin_config = {}
ns_shop_all_skinid_weaponskin_config = {}

function WWW_file_business_weaponskin_config_callback(ret)
  if ret and ret.gunskin and ret.gunskin and next(ret.gunskin) then
    for k, v in pairs(ret.gunskin) do
      local cur_lang = get_game_lang()
      if g_gunskins and g_gunskins[cur_lang] and g_gunskins[cur_lang][k] then
        for key, nv in pairs(g_gunskins[cur_lang][k]) do
          v[key] = nv
        end
      end
      if v.ExpireTimeType and v.ExpireTimeType == 5 then
        table.insert(ns_shop_forever_weaponskin_config, v)
      end
      table.insert(ns_shop_all_weaponskin_config, v)
      if v.SkinID then
        if not ns_shop_all_skinid_weaponskin_config[v.SkinID] then
          ns_shop_all_skinid_weaponskin_config[v.SkinID] = {}
        end
        table.insert(ns_shop_all_skinid_weaponskin_config[v.SkinID], v)
      end
    end
  end
end

function WWW_file_battle_pass_callback(ret)
  if ret then
    ns_battle_pass_conf = ret
    if GetInst("NewBattlePassDataManager") then
      GetInst("NewBattlePassDataManager"):InitBPSeasonInfo()
      GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo(nil, true)
      GetInst("NewBattlePassService"):GetBPPlayerSeasonRewardInfo()
      ReqBattlePassMissionStatusInfos(nil, nil, true)
      BatchReportNewBP()
      GetInst("NewBattlePassDataManager"):DownLoadBPShowInfo()
    end
  end
end

function WWW_get_cdn_node_info()
  Log("call WWW_get_cdn_node_info")
  if ns_version.cdn_node_near_url then
    local url_ = ns_version.cdn_node_near_url .. "/miniw/upload/?act=info_node"
    url_ = UrlAddAuth(url_)
    
    local function cb_(ret_)
      if ret_ and ret_.ret == 0 and ret_.n then
        ns_data.node_info = ret_
      end
    end
    
    ns_http.func.rpc(url_, cb_, nil, nil, true)
  end
end

comeback_config = {}

function WWW_file_server_ns_back_config_callback(ret)
  if not ret or not ret[1] then
    return
  end
  comeback_config = ret[1]
  if comeback_config then
    WWW_file_comeback_status()
  end
end

function WWW_get_back_status_callback(ret)
  DebugMissionLog("\229\155\158\230\181\129-\230\151\167\229\155\158\230\181\129-\230\142\165\230\148\182\231\138\182\230\128\129[WWW_get_back_status_callback]\232\191\148\229\155\158ret")
  if ret and ret.ret == 0 then
    GetInst("ComeBackSysConfig"):InitComeBackStatus(ret.msg.status or 0)
    GetInst("ComeBackSysConfig"):InitComeBackLeaveDays(ret.msg.interval or 0)
    ShowMiniLobbyRoomBoxBtn()
  else
    DebugMissionLog("\229\155\158\230\181\129-\230\151\167\229\155\158\230\181\129-\230\142\165\230\148\182\231\138\182\230\128\129[WWW_get_back_status_callback]invalid ret=", ret)
  end
end

function WWW_miniui_trigger_config_callback(ret)
  WWWConfigLoaded.trigger_config = true
  local is_pc_debug = LuaInterface and LuaInterface:isdebug() and LuaInterface:ispc() or false
  if is_pc_debug then
    return
  end
  if ret and type(ret) == "table" and ret.developermgr and _G.GameVMConfig then
    _G.GameVMConfig = ret
  end
end

function WWW_miniui_trigger_config_ex_callback(ret)
  WWWConfigLoaded.trigger_config_ex = true
  local is_pc_debug = LuaInterface and LuaInterface:isdebug() and LuaInterface:ispc() or false
  if is_pc_debug then
    return
  end
  if ret and type(ret) == "table" and _G.GameVMConfigEx then
    _G.GameVMConfigEx = ret
  end
end

ns_loading_list = {}
ns_loading_state = {}
ns_start_notice = {}
ns_notice_by_time = {}

function WWW_file_start_notice_callback(ret)
  Log("call WWW_file_start_notice_callback")
  if not ret then
    return
  end
  if type(ret) == "table" then
    if ret and ret.notice_select and not ns_start_notice.txt then
      local select_id_, showcount_, interval_
      for i = 1, #ret.notice_select do
        if check_apiid_ver_conditions(ret.notice_select[i]) then
          select_id_ = ret.notice_select[i].id
          showcount_ = ret.notice_select[i].showcount or 1
          interval_ = ret.notice_select[i].interval or 86400
          break
        end
      end
      if select_id_ then
        for i = 1, #ret do
          if select_id_ == ret[i].id then
            resetLangText(ret[i], "txt")
            resetLangText(ret[i], "brief")
            ns_start_notice.txt = ret[i].txt
            ns_start_notice.brief = ret[i].brief
            ns_start_notice.type = ret[i].type
            ns_start_notice.NoticeCode = ret[i].NoticeCode
            Log("get start_notice ok, id    = " .. select_id_)
            Log("get start_notice ok, txt   = " .. (ns_start_notice.txt or ""))
            Log("get start_notice ok, brief = " .. (ns_start_notice.brief or ""))
            if showcount_ and interval_ then
              local player_id_ = GetIWorldConfig():getGameDataPath("GameData.Notice", "code")
              local player_showcount_ = 0
              local player_last_show_ = 0
              if player_id_ == select_id_ then
                player_showcount_ = GetIWorldConfig():getGameDataPath("GameData.Notice", "showcount")
                player_last_show_ = GetIWorldConfig():getGameDataPath("GameData.Notice", "last_time")
              else
                GetIWorldConfig():setGameDataPath("GameData.Notice", "code", select_id_)
              end
              if interval_ < getServerNow() - player_last_show_ then
                player_showcount_ = 0
                GetIWorldConfig():setGameDataPath("GameData.Notice", "last_time", getServerNow())
              end
              if showcount_ > player_showcount_ then
                player_showcount_ = player_showcount_ + 1
                GetIWorldConfig():setGameDataPath("GameData.Notice", "showcount", player_showcount_)
                local popup = container:load_from_file("update_btn_popup_already") or false
                if popup == true then
                  LoginScreenFrameNoticeBtn_OnClick()
                  break
                end
                LoginScreenFrame_PopupUpdateFrame()
              end
            end
            break
          end
        end
      else
        Log("can not get start_notice from config file")
      end
    end
    if ret and ret.notice_by_time and hasAlreadyLoadedAllInGameAnnounceContents(ret.notice_by_time) == 0 then
      ns_notice_by_time = {}
      for i = 1, #ret.notice_by_time do
        if 10 < i then
          break
        end
        if check_apiid_ver_conditions(ret.notice_by_time[i]) then
          local receive_data_item = {}
          receive_data_item.id = ret.notice_by_time[i].id
          local start_time_ = uu.get_time_stamp(ret.notice_by_time[i].start_show_time)
          local end_time_ = uu.get_time_stamp(ret.notice_by_time[i].end_show_time)
          receive_data_item.start_time = start_time_
          receive_data_item.end_time = end_time_
          receive_data_item.show_count = ret.notice_by_time[i].show_count
          receive_data_item.interval = ret.notice_by_time[i].interval
          receive_data_item.single_show_count = ret.notice_by_time[i].single_show_count
          receive_data_item.apiids = ret.notice_by_time[i].apiids
          receive_data_item.version_min = ret.notice_by_time[i].version_min
          ns_notice_by_time[#ns_notice_by_time + 1] = receive_data_item
        end
      end
      if #ns_notice_by_time ~= 0 then
        for idx = 1, #ns_notice_by_time do
          local select_id = ns_notice_by_time[idx].id
          for r_idx = 1, #ret do
            if select_id == ret[r_idx].id then
              resetLangText(ret[r_idx], "txt")
              resetLangText(ret[r_idx], "brief")
              ns_notice_by_time[idx].txt = ret[r_idx].txt
              ns_notice_by_time[idx].brief = ret[r_idx].brief
              ns_notice_by_time[idx].hasDisplay = false
            end
          end
        end
        sortInGameAnnounceByStartTime()
      end
    end
  end
end

function hasAlreadyLoadedAllInGameAnnounceContents(remote_notice_by_time)
  local isAllSame = 0
  if #ns_notice_by_time == 0 or #ns_notice_by_time ~= #remote_notice_by_time then
    return isAllSame
  end
  for idx = 1, #remote_notice_by_time do
    local r_item = remote_notice_by_time[idx]
    local l_item = ns_notice_by_time[idx]
    if r_item.id ~= l_item.id or r_item.start_show_time ~= l_item.start_time or r_item.end_show_time ~= l_item.end_time or r_item.show_count ~= l_item.show_count or r_item.interval ~= l_item.interval or r_item.single_show_count ~= l_item.single_show_count or r_item.apiids ~= l_item.apiids or r_item.langs ~= l_item.langs or r_item.version_min ~= l_item.version_min then
      return isAllSame
    end
  end
  return 1
end

function sortInGameAnnounceByStartTime()
  table.sort(ns_notice_by_time, function(tb1, tb2)
    return tb1.start_time < tb2.start_time
  end)
end

function getLastAnnounceStartTime()
  local last_notice_time = 0
  if #ns_notice_by_time ~= 0 then
    last_notice_time = ns_notice_by_time[1].end_time
    for idx = 2, #ns_notice_by_time do
      local item_data = ns_notice_by_time[idx]
      if last_notice_time < item_data.end_time then
        last_notice_time = item_data.end_time
      end
    end
  end
  return last_notice_time
end

ns_tongji = {}

function WWW_file_tongji_callback(ret)
  Log("call WWW_file_tongji_callback")
  if type(ret) == "table" then
    if ret.action_id then
      ns_tongji.action_id = {}
      for k, v in pairs(ret.action_id) do
        ns_tongji.action_id[v] = 1
        Log("add ignore tongji " .. v)
      end
    end
    if ret.list_701 then
      ns_tongji.list_701 = {}
      for k, v in pairs(ret.list_701) do
        ns_tongji.list_701[v] = 1
        Log("add ignore tongji " .. v)
      end
    end
  end
end

ns_player_report = {}

function WWW_file_player_report_callback(ret)
  Log("call WWW_file_player_report_callback")
  if type(ret) == "table" then
    if ret and ret.content then
      for i = 1, #ret.content do
        if type(ret.content[i]) == "table" then
          resetLangText(ret.content[i], "title")
        end
        for j = 1, #ret.content[i] do
          if type(ret.content[i][j]) == "table" then
            resetLangText(ret.content[i][j], "text")
          end
        end
      end
    end
    ns_player_report = ret
  end
end

ns_server_filter = {}
manor_config = {}

function WWW_file_manor_config_callback(ret)
  if type(ret) == "table" then
    manor_config = ret
  end
end

function WWW_file_birthday_party_config_callback(ret)
  if type(ret) == "table" and BirthdayPartyMgr then
    BirthdayPartyMgr:SetPartyConfig(ret)
    if BirthdayPartyMgr:ParseCfgForSwitch() then
      BirthdayPartyMgr:SyncPlayerBirthData()
    end
  end
end

function WWW_file_activity_concert_config_callback(ret)
  if ActivityConcertMgr then
    if type(ret) == "table" then
      ActivityConcertMgr:SetConcertConfig(ret)
    else
      ActivityConcertMgr:SetConcertConfig()
    end
  end
end

newfirstrecharge_status = {isShowRenew = true}

function WWW_firstrecharge_Status_callback(ret)
  print("kgq WWW_firstrecharge_Status_callback", ret)
  if ret and ret.ret == ErrorCode.OK then
    local charge_status = {
      rechargeType = ret.type,
      first_charge_status = ret.first_charge_status,
      second_charge_status = ret.second_charge_status,
      amount = ret.amount,
      isShowRenew = true
    }
    newfirstrecharge_status = charge_status
    MiniLobbyFrame_ShowFirstRechargeBtn(charge_status, true)
  end
end

business_advert_config = {}

function WWW_file_business_advert_config_callback(ret)
  business_advert_config = ret
end

function if_alert_no_pass()
  if AccountManager:isBindAccount() then
    return false
  end
  return check_apiid_ver_conditions(ns_version.alert_no_pass)
end

function if_ewm_share()
  return check_apiid_ver_conditions(ns_version.ewm_share)
end

function if_kid_protect()
  return check_apiid_ver_conditions(ns_version.kid_protect)
end

function if_show_cellphone()
  return check_apiid_ver_conditions(ns_version.friend_cellphone, true)
end

function if_check_bind_email_recharge()
  return check_apiid_ver_conditions(ns_version.check_bind_email_recharge, true)
end

function if_test_route_info()
  return check_apiid_ver_conditions(ns_version.test_route_info)
end

function if_open_facebook_prize()
  if ns_version.facebook_prize and ns_version.facebook_prize.url then
    return check_apiid_ver_conditions(ns_version.facebook_prize)
  end
  return false
end

function if_show_experter_push_map()
  return check_apiid_ver_conditions(ns_version.experter_push_map)
end

function if_open_google_translate()
  return check_apiid_ver_conditions(ns_version.google_translate)
end

function if_open_live_omlet()
  return check_apiid_ver_conditions(ns_version.live_omlet)
end

function if_enable_deep_link()
  return check_apiid_ver_conditions(ns_version.deep_link)
end

function if_open_google_translate_friend_chat()
  ns_version.google_translate2 = ns_version.google_translate2 or {}
  return check_apiid_ver_conditions(ns_version.google_translate2.friend_chat)
end

function if_open_google_translate_worker_shop()
  ns_version.google_translate2 = ns_version.google_translate2 or {}
  return check_apiid_ver_conditions(ns_version.google_translate2.worker_shop)
end

function if_open_google_translate_map_letter()
  ns_version.google_translate2 = ns_version.google_translate2 or {}
  return check_apiid_ver_conditions(ns_version.google_translate2.map_letter)
end

function if_open_google_translate_room(num)
  ns_version.google_translate2 = ns_version.google_translate2 or {}
  if 2000 < num then
    return check_apiid_ver_conditions(ns_version.google_translate2.room)
  else
    return check_apiid_ver_conditions(ns_version.google_translate2.room_server)
  end
end

function if_open_google_translate_author_self(...)
  ns_version.google_translate2 = ns_version.google_translate2 or {}
  return check_apiid_ver_conditions(ns_version.google_translate2.author_self)
end

function if_open_AR_lobby()
  return check_apiid_ver_conditions(ns_version.ARControl_lobby)
end

function if_open_AR_store()
  if GetClientInfo():isPC() then
    return check_apiid_ver_conditions(ns_version.ARControl_store_pc)
  else
    return check_apiid_ver_conditions(ns_version.ARControl_store_mb)
  end
end

function if_open_ar_factory()
  return check_apiid_ver_conditions(ns_version.ar_factory_btn)
end

function if_open_ar_drawing()
  return check_apiid_ver_conditions(ns_version.ar_drawing_btn)
end

function if_open_ar_motion()
  return check_apiid_ver_conditions(ns_version.ar_motion_btn)
end

function if_open_ar_motion_seat()
  return check_apiid_ver_conditions(ns_version.ar_motion_seat)
end

function if_open_AR_allow_bg()
  return check_apiid_ver_conditions(ns_version.ARControl_switch_bg)
end

function get_AR_mobile_type_table()
  return ns_version.ARControl_close_mobile_type
end

function if_open_AR_seat()
  if GetClientInfo():isPC() then
    return check_apiid_ver_conditions(ns_version.AR_place_pc)
  else
    return check_apiid_ver_conditions(ns_version.AR_place_mb)
  end
end

function if_open_show_AR_tex()
  return check_apiid_ver_conditions(ns_version.AR_show_pic)
end

function if_open_avatar1000()
  return check_apiid_ver_conditions(ns_version.avatar1000)
end

function if_open_sociallyuseful201903_btn()
  if get_game_lang() == 15 and ns_ma.ext_gift and ns_ma.ext_gift.gongyi201903btn and ns_ma.ext_gift.gongyi201903btn.open then
    return true
  else
    return false
  end
end

function if_open_sy201903SeeBlessing_btn()
  if ns_ma.ext_gift and ns_ma.ext_gift.gongyi201903btn and ns_ma.ext_gift.gongyi201903btn.btn1 then
    return check_apiid_ver_conditions(ns_ma.ext_gift.gongyi201903btn.btn1)
  else
    return false
  end
end

function if_open_sy201903SeeActivity_btn()
  if ns_ma.ext_gift and ns_ma.ext_gift.gongyi201903btn and ns_ma.ext_gift.gongyi201903btn.btn2 then
    return check_apiid_ver_conditions(ns_ma.ext_gift.gongyi201903btn.btn2)
  else
    return false
  end
end

function if_open_statistic_by_world(id)
  Log("call if_open_statistic_by_world, id1=" .. (id or "nil"))
  if id and ns_tongji.action_id and ns_tongji.action_id[id] then
    Log("ignore if_open_statistic_by_world by config, id=" .. id)
    return false
  end
  return check_apiid_ver_conditions(ns_version.statisticByWorld)
end

function if_open_show_fps()
  return check_apiid_ver_conditions(ns_version.show_fps)
end

function if_show_qq_hall_btn()
  Log("call if_show_qq_hall_btn")
  if ns_version.qq_hall_btn and ns_version.qq_hall_btn.url then
    return check_apiid_ver_conditions(ns_version.qq_hall_btn)
  end
  return false
end

function if_open_word_search()
  return check_apiid_ver_conditions(ns_version.open_word_search)
end

function if_open_creator_buy_inside()
  return check_apiid_ver_conditions(ns_version.creator_buy_inside)
end

function if_open_creator_buy_config()
  return check_apiid_ver_conditions(ns_version.creator_buy_config)
end

function if_open_creator_creator_remind()
  return check_apiid_ver_conditions(ns_version.creator_remind)
end

function if_open_chat3rdCheck()
  return check_apiid_ver_conditions(ns_version.chat3rdCheck, true)
end

function if_map_plugin_entrance()
  return check_apiid_ver_conditions(ns_version.map_plugin_entrance, false)
end

function if_open_creator_password(userlevel)
  if not userlevel then
    return false
  end
  if ns_version.creator_buy_config and ns_version.creator_buy_config.passcard_level then
    return userlevel >= ns_version.creator_buy_config.passcard_level
  end
  return 3 <= userlevel
end

function UseNewGenTempMap()
  return true
end

function show_resourcefirstpage_officialNum()
  if ns_version.res_shop_firstpage and ns_version.res_shop_firstpage.officialnum then
    local officialnum = ns_version.res_shop_firstpage.officialnum or 2
    return officialnum
  end
  return 2
end

function password_pop_time()
  if ns_version.creator_buy_config and ns_version.creator_buy_config.weak_net_wait_time then
    return ns_version.creator_buy_config.weak_net_wait_time
  end
  return 15
end

function if_open_group_chat()
  return check_apiid_ver_conditions(ns_version.gchat)
end

function if_open_scene_fallback()
  if gIsSingleGame then
    return true
  end
  return check_apiid_ver_conditions(ns_version.scene_fallback)
end

function if_open_reward()
  return check_apiid_ver_conditions(ns_version.open_tips, false)
end

function if_open_rent_server_room_report_thumb()
  if ns_version.rent then
    return ns_version.rent.report_thumb == 1
  end
  return false
end

function getCloudBuyHttp()
  if ns_version and ns_version.rent and ns_version.rent.buy then
    return ns_version.rent.buy.http
  end
  return nil
end

function if_can_buy_rent_server()
  if not (ns_version and ns_version.rent) or not ns_version.rent.buy then
    return false
  end
  local config = ns_version.rent.buy
  if config.allOpen ~= 1 then
    local is_developer = g_DeveloperInfo
    local uin = AccountManager:getUin()
    if is_developer == nil then
      is_developer = AccountManager:dev_developer_info(uin) == ErrorCode.OK
    end
    if not is_developer then
      return false
    end
  end
  if config.open == 0 then
    return false
  end
  return check_apiid_ver_conditions(config)
end

function if_can_search_rent_server()
  if ns_version.rent then
    return check_apiid_ver_conditions(ns_version.rent.search)
  end
  return false
end

function if_open_alter_name()
  return check_apiid_ver_conditions(ns_version.change_name)
end

function if_open_mapupload_autonymcheck()
  return check_apiid_ver_conditions(ns_version.upload_map_auth_notice)
end

function if_open_cmupload_autonymcheck()
  return check_apiid_ver_conditions(ns_version.upload_cm_auth_notice)
end

function if_open_cmdownload_autonymcheck()
  return check_apiid_ver_conditions(ns_version.download_cm_goods_count)
end

function if_show_onlineshop()
  return check_apiid_ver_conditions(ns_version.outer_shop)
end

function if_show_onlineMiniLottery()
  if not ns_version.mini_lottery then
    return false
  end
  return check_apiid_ver_conditions(ns_version.mini_lottery)
end

function if_show_shop_subTabGashapon()
  if ns_shop_config2 and ns_shop_config2.shop_ShopGashaponOrder and ns_shop_config2.shop_ShopGashaponOrder.switch and tonumber(ns_shop_config2.shop_ShopGashaponOrder.switch) == 1 then
    return check_apiid_ver_conditions(ns_shop_config2.shop_ShopGashaponOrder)
  end
  return false
end

function if_show_acc_logincheck_switch()
  return check_apiid_ver_conditions(ns_version.show_acc_login_btn)
end

function if_open_OnlineFilterCheckSwitch()
  return check_apiid_ver_conditions(ns_version.OnlineFilterCheckSwitch)
end

function if_show_friend_pay()
  return check_apiid_ver_conditions(ns_shop_config2.friend_pay) and (not IsBattlePassPay or IsBattlePassPay <= 0)
end

function if_show_first_pay()
  return check_apiid_ver_conditions(ns_version.firstpay)
end

function if_show_friend_wechat_want()
  if ns_shop_config2 and ns_shop_config2.demand_skin_conf2 then
    local createTime = AccountManager:get_account_create_time() or 0
    local register_days = ns_shop_config2.demand_skin_conf2.register_time_len or 0
    local curTime = AccountManager:getSvrTime() or 0
    return check_apiid_ver_conditions(ns_shop_config2.demand_skin_conf2) and register_days * 86400 <= curTime - createTime
  else
    return false
  end
end

function if_show_miniCoin_friendPay()
  if ns_shop_config2 and ns_shop_config2.demand_minicoin_conf then
    local createTime = AccountManager:get_account_create_time() or 0
    local register_days = ns_shop_config2.demand_minicoin_conf.register_time_len or 0
    local curTime = AccountManager:getSvrTime() or 0
    return check_apiid_ver_conditions(ns_shop_config2.demand_minicoin_conf) and register_days * 86400 <= curTime - createTime
  else
    return false
  end
end

function if_show_BPCard_friendPay()
  if ns_shop_config2 and ns_shop_config2.demand_battlepass_conf then
    local createTime = AccountManager:get_account_create_time() or 0
    local register_days = ns_shop_config2.demand_battlepass_conf.register_time_len or 0
    local curTime = AccountManager:getSvrTime() or 0
    local bOpenCfg = check_apiid_ver_conditions(ns_shop_config2.demand_battlepass_conf)
    local moreThen7Day = register_days * 86400 <= curTime - createTime
    return bOpenCfg and moreThen7Day
  else
    return false
  end
end

function if_can_use_music_block()
  if ns_version and ns_version.music_config then
    return check_apiid_ver_conditions2(ns_version.music_config)
  end
  return false
end

function if_can_look_music_block()
  if ns_version and ns_version.music_config and ns_version.music_config.players_look == 1 then
    return true
  end
  return false
end

function if_can_use_cportal_block()
  if ns_version and ns_version.cportal_config then
    return check_apiid_ver_conditions2(ns_version.cportal_config)
  end
  return false
end

function get_cloud_tranfer_autoreject_time()
  local rejectTime = 10
  if ns_version and ns_version.cportal_config then
    rejectTime = ns_version.cportal_config.autoreject_time
  end
  return rejectTime or 10
end

function get_local_open_chat_bubble()
  if GetClientInfo():isPureServer() == true then
    return true
  end
  return GetGameSetData_LocalChatBubble() == 1
end

function if_can_show_chat_bubble()
  return get_local_open_chat_bubble() and if_cfg_switch_open_chat_bubble()
end

function if_cfg_switch_open_chat_bubble()
  if ns_version and ns_version.chat_bubble_config then
    return check_apiid_ver_conditions(ns_version.chat_bubble_config)
  end
  return false
end

function if_can_open_chat_bubble()
  if ns_version and ns_version.chat_bubble_config and ns_version.chat_bubble_config.open then
    return check_apiid_ver_conditions(ns_version.chat_bubble_config.open)
  end
  return false
end

function if_open_gf_second_page(type_)
  if ns_data.server_map_homepage and ns_data.server_map_homepage.show_second_page and ns_data.server_map_homepage.show_second_page[type_] then
    return check_apiid_ver_conditions(ns_data.server_map_homepage.show_second_page[type_])
  end
  return false
end

function if_open_miniwork_template()
  return check_apiid_ver_conditions(ns_version.template_page, false)
end

function if_close_safety_funcheck()
  if IsOverseasVer() or isAbroadEvn() then
    return true
  end
  return check_apiid_ver_conditions(ns_version.close_safety_funcheck, false)
end

function if_open_friendgift()
  if ns_shop_config2 then
    return check_apiid_ver_conditions(ns_shop_config2.open_friendgift)
  else
    return false
  end
end

function if_open_weapongift()
  return false
end

function if_open_vipgift()
  if ns_shop_config2 and ns_shop_config2.VipSystemConfig and ns_shop_config2.VipSystemConfig.Open_vipgift then
    return check_apiid_ver_conditions(ns_shop_config2.VipSystemConfig.Open_vipgift)
  else
    return false
  end
end

function if_open_wantgift()
  if ns_shop_config2 and ns_shop_config2.demand_skin_conf then
    local createTime = AccountManager:get_account_create_time() or 0
    local register_days = ns_shop_config2.demand_skin_conf.register_time_len or 0
    local curTime = AccountManager:getSvrTime() or 0
    return check_apiid_ver_conditions(ns_shop_config2.demand_skin_conf) and ns_shop_config2.demand_skin_conf.open == 1 and register_days * 86400 <= curTime - createTime
  else
    return false
  end
end

function if_not_open_ArchiveWorldDesc_check()
  return check_apiid_ver_conditions(ns_version.not_open_wdesc_check)
end

function if_show_shop_subscription()
  if ns_shop_config2 and ns_shop_config2.shop_subscription then
    return check_apiid_ver_conditions(ns_shop_config2.shop_subscription) and ns_shop_config2.shop_subscription.isShow and ns_shop_config2.shop_subscription.isShow == 1
  else
    return false
  end
end

function if_close_red_point_tips(func)
  local funcEnum = {
    [1] = "reset_password"
  }
  if ns_version and ns_version.close_red_point_tips and ns_version.close_red_point_tips[funcEnum[func]] then
    return check_apiid_ver_conditions(ns_version.close_red_point_tips[funcEnum[func]])
  end
end

function if_show_shop_weaponStyle()
  return true
end

function if_show_weapon()
  if ns_shop_config2 and ns_shop_config2.shop_WeaponSkin_Switch then
    return check_apiid_ver_conditions(ns_shop_config2.shop_WeaponSkin_Switch) and ns_shop_config2.shop_WeaponSkin_Switch.switch and ns_shop_config2.shop_WeaponSkin_Switch.switch == 1
  else
    return false
  end
end

function if_show_fragment_convert()
  MiniLog("ns_shop_config2.shop_FragmentConvert_Switch", ns_shop_config2.shop_FragmentConvert_Switch)
  if ns_shop_config2 and ns_shop_config2.shop_FragmentConvert_Switch then
    MiniLog("check switch", check_apiid_ver_conditions(ns_shop_config2.shop_FragmentConvert_Switch) and ns_shop_config2.shop_FragmentConvert_Switch.switch and ns_shop_config2.shop_FragmentConvert_Switch.switch == 1)
    return check_apiid_ver_conditions(ns_shop_config2.shop_FragmentConvert_Switch) and ns_shop_config2.shop_FragmentConvert_Switch.switch and ns_shop_config2.shop_FragmentConvert_Switch.switch == 1
  else
    return false
  end
end

function get_push_chat_push_channel()
  local condition_configs = ns_version.pushchat
  if not condition_configs then
    return nil
  end
  if condition_configs.allopen == 1 then
    return condition_configs.pushchannel or 1
  end
  if not condition_configs.apiids then
    return 0
  end
  if condition_configs.apiids ~= "*" then
    local finder_ = "," .. GetClientInfo():GetAppId() .. ","
    local ret = string.find("," .. condition_configs.apiids .. ",", finder_)
    if not ret then
      return 0
    end
  end
  if not condition_configs.uins then
    return 0
  elseif condition_configs.uins == "*" then
    return condition_configs.pushchannel or 0
  end
  local uin = AccountManager:getUin()
  local tmpUin = uin % 1000
  local pos_ = string.find("," .. condition_configs.uins .. ",", "," .. tmpUin .. ",")
  if not pos_ then
    return 0
  end
  return condition_configs.pushchannel or 0
end

function Show_MiniLobby_ActivityBtn()
  if ns_version.minilobby_activity_config and type(ns_version.minilobby_activity_config) == "table" then
    local count = #ns_version.minilobby_activity_config
    for i = 1, count do
      local appids_version = ns_version.minilobby_activity_config[i]
      local finder_ = "," .. GetClientInfo():GetAppId() .. ","
      local ret = string.find("," .. appids_version.apiids .. ",", finder_)
      if ret then
        if appids_version.version_min then
          if GetClientInfo():GetClientVersion() > GetClientInfo():clientVersionFromStr(appids_version.version_min) then
            return false
          end
        elseif appids_version.version_max then
          if GetClientInfo():GetClientVersion() < GetClientInfo():clientVersionFromStr(appids_version.version_max) then
            return false
          end
        else
          return false
        end
      end
    end
  end
  return true
end

function check_develop_indentify_open()
  local env = GetIWorldConfig():getGameData("game_env") or 0
  if 10 <= env then
    return ns_version.creator_indentify_overside and ns_version.creator_indentify_overside.open == 1
  end
  return true
end

function check_topic_link_open()
  if ns_data and ns_data.server_map_homepage and ns_data.server_map_homepage.miniworksTopicSwitch and ns_data.server_map_homepage.miniworksTopicSwitch.allOpen then
    if ns_data.server_map_homepage.miniworksTopicSwitch.allOpen == 1 then
      return true
    else
      return check_apiid_ver_conditions(ns_data.server_map_homepage.miniworksTopicSwitch)
    end
  end
  return false
end

function check_creator_link_open()
  if ns_version and ns_version.PlayerCenterCreatorSwitch then
    if ns_version.PlayerCenterCreatorSwitch.both and tonumber(ns_version.PlayerCenterCreatorSwitch.both) == 1 then
      if ns_version.PlayerCenterCreatorSwitch.apiids_no and ns_version.PlayerCenterCreatorSwitch.versions_no then
        local bothCount = 0
        local apiids_no = StringSplit(ns_version.PlayerCenterCreatorSwitch.apiids_no, ",")
        local versions_no = StringSplit(ns_version.PlayerCenterCreatorSwitch.versions_no, ",")
        for i = 1, #apiids_no do
          local apiid_no = apiids_no[i]
          if tonumber(apiid_no) == tonumber(GetClientInfo():GetAppId()) then
            bothCount = bothCount + 1
            break
          end
        end
        for i = 1, #versions_no do
          local version_no = versions_no[i]
          if GetClientInfo():clientVersionFromStr(version_no) == GetClientInfo():GetClientVersion() then
            bothCount = bothCount + 1
            break
          end
        end
        if bothCount == 2 then
          return false
        else
          return true
        end
      else
        return check_apiid_ver_conditions(ns_version.PlayerCenterCreatorSwitch)
      end
    else
      return check_apiid_ver_conditions(ns_version.PlayerCenterCreatorSwitch)
    end
  end
  return false
end

function get_FCM_download_timeout()
  return ns_version.model_download_timeout or 10
end

function checkRoomExitBtnConditions()
  if ns_version and ns_version.exitbutton_config then
    local exitBtnCfg = ns_version.exitbutton_config
    if exitBtnCfg.control == 0 then
      return false
    elseif exitBtnCfg.control == 1 then
      if not check_apiid_ver_conditions(exitBtnCfg) then
        return false
      end
      if exitBtnCfg.version_min then
        local version_min_ = GetClientInfo():clientVersionFromStr(exitBtnCfg.version_min)
        local version_now_ = GetClientInfo():clientVersion()
        if version_min_ > version_now_ then
          Log("exitBtn version_min check fail")
          return false
        end
      end
      if exitBtnCfg.version_max then
        local version_max_ = GetClientInfo():clientVersionFromStr(exitBtnCfg.version_max)
        local version_now_ = GetClientInfo():clientVersion()
        if version_max_ < version_now_ then
          Log("exitBtn version_max check fail")
          return false
        end
      end
      if exitBtnCfg.onCountrys and AccountManager.account and AccountManager.account.svrinfo then
        local finder_ = "," .. AccountManager.account.svrinfo.country .. ","
        local ret = string.find("," .. exitBtnCfg.onCountrys .. ",", finder_)
        if ret then
        else
          Log("exitBtn onCountrys check fail \228\184\141\229\156\168\229\136\151\232\161\168\228\184\173")
          return false
        end
      elseif exitBtnCfg.offCountrys and AccountManager.account and AccountManager.account.svrinfo then
        local finder_ = "," .. AccountManager.account.svrinfo.country .. ","
        local ret = string.find("," .. exitBtnCfg.offCountrys .. ",", finder_)
        if ret then
          Log("exitBtn countrys check fail \229\156\168\231\166\129\230\173\162\229\136\151\232\161\168\228\184\173")
          return false
        end
      end
      return true
    end
  end
  return false
end

function getCreateLevel()
  return ns_data.my_creator_level
end

function check_apiid_ver_conditions(condition_configs, default_)
  if condition_configs then
    if condition_configs.super_uin_list then
      local uin = AccountManager:getUin()
      local pos_ = string.find("," .. condition_configs.super_uin_list .. ",", "," .. uin .. ",")
      if pos_ then
        Log("in super_uin_list")
        return true
      end
    end
    if condition_configs.uin_list then
      local uin = AccountManager:getUin()
      local pos_ = string.find("," .. condition_configs.uin_list .. ",", "," .. uin .. ",")
      if pos_ then
      else
        Log("not in uin_list \231\153\189\229\144\141\229\141\149")
        return false
      end
    end
    if condition_configs.creator_level then
      local level_ = getCreateLevel() or -1
      if level_ < condition_configs.creator_level then
        return false
      end
    end
    if condition_configs.apiids then
      local finder_ = "," .. GetClientInfo():GetAppId() .. ","
      local ret = string.find("," .. condition_configs.apiids .. ",", finder_)
      if ret then
      else
        Log("apiids check fail \228\184\141\229\156\168\229\136\151\232\161\168\228\184\173")
        return false
      end
    elseif condition_configs.apiids_no then
      local finder_ = "," .. GetClientInfo():GetAppId() .. ","
      local ret = string.find("," .. condition_configs.apiids_no .. ",", finder_)
      if ret then
        Log("apiids_no check fail \229\156\168\231\166\129\230\173\162\229\136\151\232\161\168\228\184\173")
        return false
      end
    end
    if condition_configs.version_min then
      local version_min_ = GetClientInfo():clientVersionFromStr(condition_configs.version_min)
      local version_now_ = GetClientInfo():GetClientVersion()
      print("version=" .. version_min_ .. "/" .. version_now_)
      if version_min_ > version_now_ then
        print("version_min check fail")
        return false
      end
    end
    if condition_configs.version_max then
      local version_max_ = GetClientInfo():clientVersionFromStr(condition_configs.version_max)
      local version_now_ = GetClientInfo():GetClientVersion()
      Log("version=" .. version_max_ .. "/" .. version_now_)
      if version_max_ < version_now_ then
        Log("version_max check fail")
        return false
      end
    end
    if condition_configs.lang then
      local lang_ = get_game_lang()
      Log("lang=" .. lang_ .. " | " .. condition_configs.lang)
      if lang_ == condition_configs.lang then
      else
        Log("lang check fail")
        return false
      end
    end
    if condition_configs.langs then
      local finder_ = "," .. get_game_lang() .. ","
      local ret = string.find("," .. condition_configs.langs .. ",", finder_)
      Log("langs=" .. finder_ .. " | " .. condition_configs.langs)
      if ret then
      else
        Log("langs check fail")
        return false
      end
    elseif condition_configs.langs_no then
      if not isAbroadEvn() then
        condition_configs.langs_no = "7,9,16"
      end
      local finder_ = "," .. get_game_lang() .. ","
      local ret = string.find("," .. condition_configs.langs_no .. ",", finder_)
      if ret then
        Log("langs_no check fail --\229\156\168\231\166\129\230\173\162\229\136\151\232\161\168\228\184\173")
        return false
      end
    end
    if condition_configs.start_time then
      local now_ = getServerNow()
      local start_time_ = uu.get_time_stamp(condition_configs.start_time)
      if now_ < start_time_ then
        Log("start_time check fail")
        return false
      end
    end
    if condition_configs.end_time then
      local now_ = getServerNow()
      local end_time_ = uu.get_time_stamp(condition_configs.end_time)
      if now_ > end_time_ then
        Log("end_time check fail")
        return false
      end
    end
    local countrys = condition_configs.countrys or condition_configs.onCountrys
    local noCountrys = condition_configs.noCountrys or condition_configs.offCountrys
    if countrys and AccountManager.account and AccountManager.account.svrinfo then
      local finder_ = "," .. get_game_country() .. ","
      local ret = string.find("," .. countrys .. ",", finder_)
      if ret then
      else
        Log("countrys check fail \228\184\141\229\156\168\229\136\151\232\161\168\228\184\173")
        return false
      end
    elseif noCountrys and AccountManager.account and AccountManager.account.svrinfo then
      local finder_ = "," .. get_game_country() .. ","
      local ret = string.find("," .. noCountrys .. ",", finder_)
      if ret then
        Log("countrys check fail \229\156\168\231\166\129\230\173\162\229\136\151\232\161\168\228\184\173")
        return false
      end
    end
    return true
  elseif default_ then
    return true
  else
    return false
  end
end

function check_apiid_ver_conditions2(condition_configs, default_)
  if condition_configs then
    if condition_configs.players_type == -1 then
      return false
    elseif condition_configs.players_type == 0 then
    elseif condition_configs.players_type == 1 then
      local is_developer = g_DeveloperInfo
      local uin = AccountManager:getUin()
      if is_developer == nil then
        is_developer = AccountManager:dev_developer_info(uin) == ErrorCode.OK
      end
      if not is_developer then
        return false
      end
    elseif condition_configs.players_type == 2 and not GetInst("WorkSpaceDataManager"):isInWorkSpace() then
      return false
    end
  end
  return check_apiid_ver_conditions(condition_configs, default_)
end

local lua_http_error_report_rate = getServerNow() % 1000

function lua_http_error_report(event_, code_, url_, fn_, task_id_)
  do return end
  Log("call lua_http_error_report")
  if ns_version.http_error_report and ns_version.http_error_report[event_] and ns_version.http_error_report[event_].rate and lua_http_error_report_rate < ns_version.http_error_report[event_].rate then
    local url_ = g_http_root_map .. "miniw/map/?act=report_event&k=" .. event_ .. "&v1=" .. code_ .. "&v2=" .. ns_http.func.base64_encode(url_) .. "&v3=" .. fn_
    if task_id_ and 0 < task_id_ then
      local cost_time_ = HttpFileUpDownMgr:getCostTime(task_id_)
      local net_speed_ = HttpFileUpDownMgr:getNetSpeed(task_id_)
      local remote_ip_ = HttpFileUpDownMgr:getRemoteIp(task_id_)
      url_ = url_ .. "&v4=" .. cost_time_ .. "&v5=" .. net_speed_ .. "&v6=" .. remote_ip_
    else
      Log("no task_id")
    end
    url_ = UrlAddAuth(url_)
    
    local function cb_(ret_)
      Log("ret=" .. (ret_ or "nil"))
    end
    
    ns_http.func.rpc_string(url_, cb_)
  end
end

function lua_http_ok_report(event_, url_, fn_, task_id_)
  do return end
  Log("call lua_http_ok_report")
  if ns_version.http_error_report and ns_version.http_error_report[event_] and ns_version.http_error_report[event_].rate and lua_http_error_report_rate < ns_version.http_error_report[event_].rate then
    local url_ = g_http_root_map .. "miniw/map/?act=report_event&k=" .. event_ .. "&v1=200&v2=" .. ns_http.func.base64_encode(url_) .. "&v3=" .. fn_
    if task_id_ and 0 < task_id_ then
      if HttpFileUpDownMgr.getCostTime then
        local cost_time_ = HttpFileUpDownMgr:getCostTime(task_id_)
        local net_speed_ = HttpFileUpDownMgr:getNetSpeed(task_id_)
        local remote_ip_ = HttpFileUpDownMgr:getRemoteIp(task_id_)
        url_ = url_ .. "&v4=" .. cost_time_ .. "&v5=" .. net_speed_ .. "&v6=" .. remote_ip_
      end
    else
      Log("no task_id")
    end
    url_ = UrlAddAuth(url_)
    
    local function cb_(ret_)
      Log("ret=" .. (ret_ or "nil"))
    end
    
    ns_http.func.rpc_string(url_, cb_)
  end
end

function ns_data.IsGameFunctionProhibited(szKey, nTemporaryProhibitionTipsId, nForeverProhibitonTipsId)
  if not szKey then
    return false
  end
  local profile = WWW_get_self_profile()
  if not (profile and profile.wb_list) or not profile.wb_list[szKey] then
    return false
  end
  local tempTable = profile.wb_list[szKey]
  if not (tempTable and tempTable.b) or not tempTable.et then
    return false
  end
  if tempTable.b == 1 then
    local nProhibitionTipsId
    if tempTable.et == 0 or not tempTable.et then
      ShowGameTips(GetS(nForeverProhibitonTipsId))
    elseif tempTable.et >= getServerNow() then
      local dateFormat = "%Y-%m-%d %H:%M"
      local cmpNum = tonumber(nTemporaryProhibitionTipsId) or 0
      if nTemporaryProhibitionTipsId == 9789 or nTemporaryProhibitionTipsId == 10572 or nTemporaryProhibitionTipsId == 25824 or 10577 <= cmpNum and cmpNum <= 10613 then
        ShowGameTipsWithoutFilter(GetS(nTemporaryProhibitionTipsId, os.date(dateFormat, tempTable.et)), 3)
      else
        ShowGameTips(GetS(nTemporaryProhibitionTipsId, os.date(dateFormat, tempTable.et)))
      end
    else
      return false
    end
    return true
  else
    return false
  end
end

function ns_data.IsGameFunctionProhibitedByActTime(szKey, nTemporaryProhibitionTipsId, nForeverProhibitonTipsId)
  if not szKey then
    return false
  end
  local profile = WWW_get_self_profile()
  if not (profile and profile.wb_list) or not profile.wb_list[szKey] then
    return false
  end
  local tempTable = profile.wb_list[szKey]
  if not (tempTable and tempTable.b) or not tempTable.et then
    return false
  end
  if tempTable.b == 1 then
    local nProhibitionTipsId
    local svrTime = AccountManager:getSvrTime()
    if tempTable.et == 0 or not tempTable.et then
      ShowGameTips(GetS(nForeverProhibitonTipsId))
    elseif svrTime <= tempTable.et then
      local dateFormat = "%Y-%m-%d %H:%M"
      local cmpNum = tonumber(nTemporaryProhibitionTipsId) or 0
      if nTemporaryProhibitionTipsId == 9789 or nTemporaryProhibitionTipsId == 10572 or nTemporaryProhibitionTipsId == 25824 or 10577 <= cmpNum and cmpNum <= 10613 then
        ShowGameTipsWithoutFilter(GetS(nTemporaryProhibitionTipsId, os.date(dateFormat, tempTable.et)), 3)
      else
        ShowGameTips(GetS(nTemporaryProhibitionTipsId, os.date(dateFormat, tempTable.et)))
      end
    else
      return false
    end
    return true
  else
    return false
  end
end

function ns_data.CheckSelfProfileBlackStat()
  local profile = WWW_get_self_profile()
  local black_stat = profile and profile.black_stat
  return black_stat and (black_stat == 1 or black_stat == 2)
end

function WWW_GetMuteData(ignoreData, callback)
  if not IsEnableYouMeVoice() or get_game_env() >= 10 then
    return
  end
  if (ignoreData or ns_data and ns_data.muteData and not next(ns_data.muteData)) and AccountManager and AccountManager:getUin() then
    local src_uin = AccountManager:getUin()
    local cur_time = os.time()
    local s2_, s2t_, pure_s2t_ = get_login_sign()
    if pure_s2t_ == "" then
      return
    end
    local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
    local url = ""
    local callbackUrl = ""
    if ns_version and ns_version.punisher and ns_version.punisher.voice and ns_version.punisher.voice.callback and next(ns_version.punisher.voice.callback) then
      local num = #ns_version.punisher.voice.callback
      local idx = (src_uin or 0) % num + 1
      print("Idx is: ", idx)
      callbackUrl = ns_version.punisher.voice.callback[idx]
    end
    url = CreateFriendRequest("/server/punisher")
    url.url = callbackUrl .. url.path
    url = url:addparam("apiid", GetClientInfo():GetAppId()):addparam("cmd", "query_mute"):addparam("lang", get_game_lang()):addparam("s2t", pure_s2t_):addparam("time", cur_time):addparam("token", token):addparam("ver", GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())):finish()
    url = url .. "&uin=" .. src_uin
    print("get mute data")
    Log(url)
    ns_http.func.rpc_string_raw(url, function(ret)
      print(ret)
      local mute = JSON:decode(ret)
      if mute and mute.mute_level then
        ns_data.muteData[1] = mute.mute_level
        ns_data.muteData[2] = mute.mute_time
        if callback then
          callback(true)
        end
      elseif callback then
        callback(false)
      end
    end, nil, nil, true)
  end
end

function WWW_get_self_profile()
  print("call WWW_get_self_profile")
  if ns_data.self_profile then
    print("has set self_profile")
    return ns_data.self_profile
  else
    local profile_ = getkv("profile")
    local uin_ = AccountManager:getUin()
    if profile_ and profile_.uin and uin_ == profile_.uin then
      ns_data.self_profile = profile_
      print("use profile cache")
    end
    print("get profile from www")
    local uin_ = AccountManager:getUin()
    if 1000 <= uin_ then
      if HeadCtrl.headInfo then
        PlayerCenterFrame_setTarget()
      else
        ns_playercenter.func.WWW_get_player_profile(uin_, refresh_WWW_get_self_profile)
      end
    end
    return profile_
  end
end

function WWW_update_self_profile()
  MiniLog("[playerProfile]call WWW_update_self_profile")
  local uin_ = AccountManager:getUin()
  if 1000 <= uin_ then
    ns_playercenter.func.WWW_get_player_profile(uin_, refresh_WWW_get_self_profile)
  end
end

function refresh_WWW_get_self_profile(ret)
  cost_time = os.time()
  local uin_ = AccountManager:getUin()
  if 1000 <= uin_ then
    if ret and ret.profile and ret.profile.uin == uin_ then
      local lobbyUI = _G.MainLobbyMgr:GetLobbyUI()
      if lobbyUI then
        lobbyUI:refreshPlayer(ret.profile)
      else
        print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\229\136\183\230\150\176\229\164\177\232\180\165")
      end
      if ns_data.self_profile == ret.profile then
        print("[playerProfile]call refresh_WWW_get_self_profile \230\149\176\230\141\174\228\184\128\232\135\180\239\188\140\230\151\160\233\161\187\229\136\183\230\150\176")
        return
      end
      print("[playerProfile]call refresh_WWW_get_self_profile ret=", ret)
      ns_data.self_profile = ret.profile
      setkv("profile", ns_data.self_profile)
      if not ns_playercenter.server_ret_pool[uin_] then
        ns_playercenter.server_ret_pool[uin_] = ret
      end
      if HeadCtrl.headInfo == nil then
        HeadCtrl:HeadInit()
      else
        HeadCtrl:HeadReset()
      end
      HeadCtrl:LoadAvatarBody()
      HeadCtrl:MiniwMainHead()
    else
      Log("uin not match")
    end
  end
end

function getExpert()
  local t_expert = {
    stat = 0,
    score = 0,
    points = 0,
    level = 0
  }
  if ns_data.self_profile and ns_data.self_profile.expert and ns_data.self_profile.expert.stat then
    t_expert.stat = ns_data.self_profile.expert.stat
    t_expert.score = ns_data.self_profile.expert.score or 0
    t_expert.points = ns_data.self_profile.expert.points or 12
    t_expert.level = ns_data.self_profile.expert.level or 0
  end
  return t_expert
end

function WWW_file_map_topic()
  Log("call WWW_file_map_topic")
  local file_name_, download_ = getLuaConfigFileInfo("map_topic")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.map_topic, WWW_file_map_topic_callback, "cdn")
end

function WWW_file_map_topic_callback(ret)
  Log("call WWW_file_map_topic_callback")
  RespTopicList(ret)
end

function WWW_file_map_homepage()
  Log("call WWW_file_map_homepage")
  local file_name_, download_ = getLuaConfigFileInfo("homepage")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.homepage, WWW_file_map_homepage_callback, "cdn")
end

function WWW_file_map_homepage_callback(ret)
  Log("call WWW_file_map_homepage_callback")
  ns_data.server_map_homepage = ret
  if ns_data.server_map_homepage and type(ns_data.server_map_homepage.creator) == "table" then
    resetLangText(ns_data.server_map_homepage.creator, "title")
    Log("creator-title=" .. ns_data.server_map_homepage.creator.title)
  end
  
  local function callback()
    RespMainPageData(ret)
  end
  
  GetInst("VisualCfgMgr"):ReqCfg("MiniWorks", callback)
end

function WWW_file_map_teamup_map(callBack)
  Log("call WWW_file_map_teamup_map")
  if "function" == type(callBack) then
    local file_name_, download_ = getLuaConfigFileInfo("teamup_map")
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.teamup_map, callBack, "cdn")
  end
end

function WWW_file_plugin(callback)
  Log("call WWW_file_plugin")
  local file_name_, download_ = getLuaConfigFileInfo("plugin")
  callback = callback or WWW_file_plugin_callback
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.plugin, callback, "cdn")
end

function WWW_file_plugin_callback(ret)
  Log("call WWW_file_plugin_callback")
  ns_data.server_plugin = ret
  RespMaterialMods(ns_data.server_plugin)
end

function WWW_file_social_scene_config()
  local file_name_, download_ = getLuaConfigFileInfo("social_scene_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.social_scene_config, WWW_file_social_scene_config_callback, "cdn")
end

function WWW_file_rent_advert_config()
  Log("call WWW_file_rent_advert_config")
  local file_name_, download_ = getLuaConfigFileInfo("advert_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.advert_config, WWW_file_rent_advert_config_callback, "cdn")
end

function WWW_file_rent_advert_config_callback(ret)
  WWWConfigLoaded.advert_config = true
  Log("call WWW_file_rent_advert_config_callback")
  ns_data.server_advert_config = ret
  FesivialActivity:InitConfig(ns_data.server_advert_config)
  if ret then
    if ret.AgoraConfig and not _G.IsServerBuild then
      Streaming.createAgoraEngine()
    end
    local npc_list = {}
    if ret.new_npc_list and check_apiid_ver_conditions(ret.new_npc_list) and ret.new_npc_list.npc_list and next(ret.new_npc_list.npc_list) then
      for i = 1, #ret.new_npc_list.npc_list do
        if check_apiid_ver_conditions(ret.new_npc_list.npc_list) then
          table.insert(npc_list, ret.new_npc_list.npc_list[i].npc)
        end
      end
    end
    if npc_list and next(npc_list) then
      local jsonList = JSON:encode(npc_list)
      GetGameInfo():SetGameVar("npc_list", "" .. jsonList)
    elseif ret.npc_list then
      local jsonList = JSON:encode(ret.npc_list)
      GetGameInfo():SetGameVar("npc_list", "" .. jsonList)
    end
  end
end

function GetAdShopGoodInfo(tabId, goodId)
  print("GetAdShopGoodInfo call get_adshop_good_cfg")
  local NpcAd_Config = ns_data.server_advert_config.adnpc_cfg
  if not NpcAd_Config or not NpcAd_Config.good_list then
    print("GetAdShopGoodInfo no config or no good list!!!!!!")
    return 0, 0, 0, 0, 0
  end
  DebugTools.printTable(NpcAd_Config, "ad_config")
  local def
  local itemType = tabId - 1
  for i = 1, #NpcAd_Config.good_list do
    local value = NpcAd_Config.good_list[i]
    if value.ItemType == itemType and value.ID == goodId then
      def = value
      break
    end
  end
  if not def then
    return 0, 0, 0, 0, 0
  end
  DebugTools.printTable(def, "goods")
  if def then
    local priceType = def.PriceType
    if def.PriceType == 4 then
      priceType = 40011904
    end
    return def.IsWareHouse, priceType, def.Price, def.ItemId, def.ItemNum
  end
  print("GetAdShopGoodInfo can't find goods def!!!!!!")
  return 0, 0, 0, 0, 0
end

function open_pay_link(originURL, actname)
  local destURL = GetInst("MutualParamsMgr"):ConvertUrl(originURL)
  print("open_pay_link", destURL)
  print("open_pay_link originURL=", originURL)
  http_openBrowserUrl(destURL, 1)
end

function statisticsUIInGame(event_id, worldtype, ...)
  if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc then
      worldtype = worldDesc.worldtype
    end
  end
  statisticsInGame(event_id, worldtype, ...)
end

function statisticsInGame(event_id, worldtype, ...)
  local t_k = {}
  local t_p = {}
  for i = 1, 4 do
    t_k[i] = nil
    t_p[i] = nil
    local param = select(i, ...)
    if param ~= "" then
      if t_p[1] == "param_to_str" or param == "param_to_str" then
        if type(param) == "string" then
          t_k[i] = "%s"
          t_p[i] = param
        elseif tonumber(param) then
          local v = tonumber(param)
          if v > math.pow(2, 32) then
            t_k[i] = "%lld"
          else
            t_k[i] = "%d"
          end
          t_p[i] = tonumber(param)
        end
      elseif tonumber(param) then
        local v = tonumber(param)
        if v > math.pow(2, 32) then
          t_k[i] = "%lld"
        else
          t_k[i] = "%d"
        end
        t_p[i] = tonumber(param)
      elseif type(param) == "string" then
        t_k[i] = "%s"
        t_p[i] = param
      end
    end
  end
  print("kekeke statisticsInGame event_id extend", event_id, extend)
  print("kekeke statisticsInGame t_k", t_k)
  print("kekeke statisticsInGame t_p", t_p)
  if 0 <= worldtype then
    local activeDays = 0
    if AccountManager.get_active_days then
      activeDays = AccountManager:get_active_days()
      if 15 <= activeDays then
        activeDays = 3
      elseif 8 <= activeDays then
        activeDays = 2
      elseif 2 <= activeDays then
        activeDays = 1
      else
        activeDays = 0
      end
    end
    local gameType = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
    local ownMap = 0
    local worldDesc = AccountManager:getCurWorldDesc()
    if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      ownMap = 1
    end
    if event_id == 30009 then
      AddStatictisSurviveGameTime(t_p[1], t_p[2], ownMap, activeDays, worldtype, gameType)
    elseif t_p[1] == "param_to_str" then
      statisticsGameEvent(event_id, "%s", tostring(ownMap), "%s", tostring(activeDays), "%s", tostring(worldtype), "%s", gameType, t_k[2], t_p[2], t_k[3], t_p[3], t_k[4], t_p[4])
    elseif t_p[1] == "common_front" then
      statisticsGameEvent(event_id, "%d", ownMap, "%d", activeDays, "%d", worldtype, "%s", gameType, t_k[2], t_p[2], t_k[3], t_p[3], t_k[4], t_p[4])
    else
      statisticsGameEvent(event_id, t_k[1], t_p[1], t_k[2], t_p[2], t_k[3], t_p[3], t_k[4], t_p[4], "%d", ownMap, "%d", activeDays, "%d", worldtype, "%s", gameType)
    end
  else
    statisticsGameEvent(event_id, t_k[1], t_p[1], t_k[2], t_p[2], t_k[3], t_p[3], t_k[4], t_p[4])
  end
end

function statisticsInGameToStr(event_id, worldtype, ...)
  local t_p = {}
  local n = select("#", ...)
  for i = 1, n do
    t_p[i] = nil
    local param = select(i, ...)
    if param ~= "" and tostring(param) then
      t_p[i] = param
    end
  end
  print("kekeke statisticsInGameToStr t_p", t_p)
  if 0 <= worldtype then
    local activeDays = 0
    if AccountManager.get_active_days then
      activeDays = AccountManager:get_active_days()
      if 15 <= activeDays then
        activeDays = 3
      elseif 8 <= activeDays then
        activeDays = 2
      elseif 2 <= activeDays then
        activeDays = 1
      else
        activeDays = 0
      end
    end
    local gameType = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
    local ownMap = 0
    local worldDesc = AccountManager:getCurWorldDesc()
    if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      ownMap = 1
    end
    statisticsGameEventNew(event_id, ownMap, activeDays, worldtype, gameType, t_p[1], t_p[2], t_p[3], t_p[4], t_p[5], t_p[6])
  else
    statisticsGameEventNew(event_id, t_p[1], t_p[2], t_p[3], t_p[4], t_p[5], t_p[6])
  end
end

function statisticsGameEvent(event_id, ...)
  if isEducationalVersion then
    return
  end
  if ns_tongji.action_id and ns_tongji.action_id[event_id] then
    Log("ignore statisticsGameEvent " .. event_id)
    return
  else
    print("statisticsGameEvent: ", event_id, ...)
  end
  local platform0 = GetClientInfo():getPlatform()
  local platform
  if GetClientInfo():isPC() then
    platform = 3
  elseif GetClientInfo():isAndroid() then
    platform = 1
  elseif GetClientInfo():isApple() then
    platform = 2
  else
    platform = 0
  end
  local params = {
    iappid = platform,
    idomain = GetClientInfo():GetAppId(),
    vuin = AccountManager:getUin(),
    iversion = GetClientInfo():GetClientVersion(),
    vcountry = "CN",
    ieventTime = os.time(),
    ioptype = 10000,
    iactionid = event_id
  }
  params.vcountry = get_game_country()
  local ind_i32 = 1
  local ind_i64 = 1
  local ind_s32 = 1
  local ind_s128 = 1
  local n = select("#", ...)
  for i = 1, n, 2 do
    local raw_key = select(i, ...)
    local value = select(i + 1, ...)
    if raw_key and value then
      local key
      if raw_key == "%d" then
        key = "iparam_" .. ind_i32
        ind_i32 = ind_i32 + 1
      elseif raw_key == "%lld" then
        key = "ireserve_" .. ind_i64
        ind_i64 = ind_i64 + 1
      elseif raw_key == "%s" then
        key = "vparam_" .. ind_s32
        ind_s32 = ind_s32 + 1
      elseif raw_key == "%lls" then
        key = "vreserve_" .. ind_s128
        ind_s128 = ind_s128 + 1
      end
      if key then
        if event_id == 701 and key == "vreserve_1" and ns_tongji.list_701 and ns_tongji.list_701[value] then
          Log("ignore 701 " .. value)
          return
        else
        end
        params[key] = value
      end
    end
    if raw_key == "save" and value and GetClientInfo():getNetworkState() == 0 then
      saveStatisticsGameEventFile(params)
      if event_id == 10300 then
        saveStatisticsOfflineLoginDataFile(params)
      end
    end
    if raw_key == "save_uin" and value then
      saveStatisticsData(params)
    end
  end
  local datastr = JSON:encode(params) or ""
  if datastr == "" then
    Log("datastr josn empty===" .. gDebugTraceback())
    assert(0)
    return
  end
  StatisticsTools:post(datastr)
end

function statisticsGameEventNew(event_id, ...)
  if ns_tongji.action_id and ns_tongji.action_id[event_id] then
    Log("ignore statisticsGameEventNew " .. event_id)
    return
  else
    print("statisticsGameEventNew: ", event_id, ...)
  end
  local platform
  if GetClientInfo():isPC() then
    platform = 3
  elseif GetClientInfo():isAndroid() then
    platform = 1
  elseif GetClientInfo():isApple() then
    platform = 2
  else
    platform = 0
  end
  local params = {
    iappid = platform,
    idomain = GetClientInfo():GetAppId(),
    vuin = AccountManager:getUin(),
    iversion = GetClientInfo():GetClientVersion(),
    vcountry = "",
    ieventTime = os.time(),
    ioptype = 10000,
    iactionid = event_id,
    DeviceID = GetClientInfo():getDeviceID() or ""
  }
  params.vcountry = get_game_country()
  local ind_s32 = 1
  local n = select("#", ...)
  for i = 1, n do
    local value = select(i, ...)
    if value and tostring(value) then
      local key = "vparam_" .. ind_s32
      params[key] = tostring(value)
      ind_s32 = ind_s32 + 1
    end
  end
  local datastr = JSON:encode(params) or ""
  if datastr == "" then
    Log("datastr josn empty===" .. gDebugTraceback())
    assert(0)
    return
  end
  StatisticsTools:post(datastr)
end

function get_account_register_day()
  local day_ = 0
  if AccountManager and AccountManager.get_account_create_time then
    local time_ = AccountManager:get_account_create_time() or 0
    if 0 < time_ then
      day_ = math.floor((getServerNow() - time_) / 86400)
    end
  end
  return day_
end

function statisticsGameMonster(event_id, cID, event_code, MonsterIDType, ...)
  local params = {}
  params.standby1 = ""
  params.standby2 = ""
  local day_ = get_account_register_day()
  local n = select("#", ...)
  for i = 1, n do
    local value = select(i, ...)
    if i == 1 then
      params.standby2 = params.standby2 + tostring(value) .. "_" + tostring(day_ <= 1 and 1 or 0)
    elseif i == n and value and value ~= -1 then
      params.standby3 = value
    end
  end
  local monsterIDlist = split(MonsterIDType, "-")
  for i = 1, #monsterIDlist do
    if monsterIDlist[i] ~= "" then
      params.standby1 = monsterIDlist[i]
      standReportEvent(event_id, cID, "", event_code, params)
    end
  end
end

local g_params = {}

function saveStatisticsGameEventFile(jsonStr)
  table.insert(g_params, jsonStr)
  local file_ = "data/statistics_game_event.plist"
  local jsonFile = JSON:encode(g_params)
  gFunc_writeTxtFile(file_, jsonFile)
end

function GuideOfflineDataUpload()
  if readStatisTicsGameEventFile() then
    gFunc_deleteStdioFile("data/statistics_game_event.plist")
  end
end

function readStatisTicsGameEventFile()
  local file_ = "data/statistics_game_event.plist"
  local s_ = gFunc_readTxtFile(file_)
  local datas = JSON:decode(s_) or ""
  if datas == "" then
    return false
  end
  for k, v in pairs(datas) do
    local time = "20181101"
    if v.ieventTime ~= nil then
      if os.time() - tonumber(v.ieventTime) > 604800 then
        gFunc_deleteStdioFile("data/statistics_game_event.plist")
        return false
      end
      time = os.date("%Y%m%d", v.ieventTime)
    end
    if v.vparam_1 ~= nil then
      if v.iparam_1 == nil then
        statisticsGameEvent(902, "%s", v.vparam_1, "%s", time, "%s", os.date("%Y%m%d%H%M%S", os.time()))
      else
        statisticsGameEvent(902, "%s", v.vparam_1, "%s", time, "%d", v.iparam_1, "%s", os.date("%Y%m%d%H%M%S", os.time()))
      end
    end
  end
  return true
end

local t_datas = {}

function saveStatisticsData(jsonStr)
  table.insert(t_datas, jsonStr)
  local file_ = "data/StatisticsData.plist"
  local jsonFile = JSON:encode(t_datas)
  gFunc_writeTxtFile(file_, jsonFile)
end

function readStatisticsData()
  local file_ = "data/StatisticsData.plist"
  local s_ = gFunc_readTxtFile(file_)
  local datas = JSON:decode(s_) or ""
  if datas == "" then
    return false
  end
  for k, v in pairs(datas) do
    if v.vuin < 1000 then
      v.vuin = AccountManager:getUin()
      local datastr = JSON:encode(v)
      StatisticsTools:post(datastr)
    end
  end
  gFunc_deleteStdioFile(file_)
end

function OnFrameUpdate(deltatime)
  if AnimMgr then
    AnimMgr:update(deltatime)
  end
  if UpdateThumbnailDownload then
    UpdateThumbnailDownload(deltatime)
  end
  if FriendServiceUpdate then
    FriendServiceUpdate(deltatime)
  end
  if UpdateSkuTime then
    UpdateSkuTime(deltatime)
  end
  if GetInst("UIManager") then
    GetInst("UIManager"):Update(deltatime)
  end
  if LobbyMusicPlayer then
    LobbyMusicPlayer:Tick(deltatime)
  end
  if YouMeVoiceMgr then
    YouMeVoiceMgr:Update(deltatime)
  end
end

local m_LoginData = {}

function OfflineLoginDataUpload()
  if readStatisTicsOfflineLoginFile() then
    gFunc_deleteStdioFile("data/StatisticsLoginData.plist")
  end
end

function saveStatisticsOfflineLoginDataFile(jsonStr)
  table.insert(m_LoginData, jsonStr)
  local file_ = "data/StatisticsLoginData.plist"
  local jsonFile = JSON:encode(m_LoginData)
  gFunc_writeTxtFile(file_, jsonFile)
end

function readStatisTicsOfflineLoginFile()
  local file_ = "data/StatisticsLoginData.plist"
  local s_ = gFunc_readTxtFile(file_)
  local datas = JSON:decode(s_) or ""
  if datas == "" then
    return false
  end
  for k, v in pairs(datas) do
    local time = "20181101"
    if v.ieventTime ~= nil then
      if os.time() - tonumber(v.ieventTime) > 604800 then
        gFunc_deleteStdioFile("data/StatisticsLoginData.plist")
        return false
      end
      time = os.date("%Y%m%d", v.ieventTime)
    end
    if os.date("%Y%m%d", os.time()) == os.date("%Y%m%d", v.ieventTime) then
      gFunc_deleteStdioFile("data/StatisticsLoginData.plist")
      return false
    end
    local report_time = getkv("otr", "online_count") or 0
    if v.vparam_1 ~= nil then
      statisticsGameEvent(10300, "%s", v.vparam_1, "%s", time, "%d", report_time)
    end
  end
  return true
end

function check_clearThumbFile()
  if g_has_check_clearThumbFile then
    return
  end
  g_has_check_clearThumbFile = true
  Log("call check_clearThumbFile")
  if ns_version.clear_cache_day and ns_version.clear_cache_day > 0 then
    Log("call clear_cache_day=" .. ns_version.clear_cache_day)
    local now_ = getServerNow()
    local last_time = getkv("clearThumbFile_day") or 0
    if math.abs(now_ - last_time) > ns_version.clear_cache_day * 86400 then
      setkv("clearThumbFile_day", now_)
      local ret = GetMiniDataFileManager():clearThumbFile(1)
      Log("call clearThumbFile, ret=" .. ret)
    else
      Log("clearThumbFile less days=" .. ns_version.clear_cache_day)
    end
  end
end

function load_prize_comment_history()
  if ns_data.prize_comment_history then
  else
    ns_data.prize_comment_history = getkv("pch", "pch") or {}
    local now_ = os.time()
    for k, v in pairs(ns_data.prize_comment_history) do
      v.last_time = v.last_time or now_
      if now_ - v.last_time > 2592000 then
        v = nil
      end
    end
  end
end

function add_prize_comment_history(wid_, uin_, cai_)
  if wid_ and uin_ then
    load_prize_comment_history()
    ns_data.prize_comment_history[wid_] = ns_data.prize_comment_history[wid_] or {}
    if ns_data.prize_comment_history[wid_][uin_] then
      if type(ns_data.prize_comment_history[wid_][uin_]) == "table" then
      else
        ns_data.prize_comment_history[wid_][uin_] = {d = 1}
      end
    else
      ns_data.prize_comment_history[wid_][uin_] = {}
    end
    if cai_ and cai_ == 1 then
      ns_data.prize_comment_history[wid_][uin_].c = 1
    else
      ns_data.prize_comment_history[wid_][uin_].d = 1
    end
    ns_data.prize_comment_history[wid_].last_time = os.time()
    setkv("pch", ns_data.prize_comment_history, "pch")
  end
end

function get_prize_comment_history(wid_, uin_, cai_)
  local ret_ = false
  if wid_ then
    load_prize_comment_history()
    if ns_data.prize_comment_history[wid_] and ns_data.prize_comment_history[wid_][uin_] then
      if type(ns_data.prize_comment_history[wid_][uin_]) == "table" then
      else
        ns_data.prize_comment_history[wid_][uin_] = {
          d = 1,
          last_time = os.time()
        }
      end
      if cai_ and cai_ == 1 then
        if ns_data.prize_comment_history[wid_][uin_].c then
          ret_ = true
        end
      elseif ns_data.prize_comment_history[wid_][uin_].d then
        ret_ = true
      end
    end
  end
  return ret_
end

function load_player_map_prefs()
  if ns_data.player_map_prefs then
  else
    ns_data.player_map_prefs = getkv("player_map_prefs") or {}
    local now_ = os.time()
    for k, v in pairs(ns_data.player_map_prefs) do
      v.last_time = v.last_time or now_
      if now_ - v.last_time > 86400 then
        v = nil
      end
    end
  end
end

function add_map_prefs(label_, score_)
  load_player_map_prefs()
  if label_ then
    ns_data.player_map_prefs[label_] = ns_data.player_map_prefs[label_] or {cc = 0}
    ns_data.player_map_prefs[label_].cc = ns_data.player_map_prefs[label_].cc + score_
    ns_data.player_map_prefs[label_].last_time = os.time()
  end
  setkv("player_map_prefs", ns_data.player_map_prefs)
end

function get_map_prefs_string()
  local txt_ = ""
  load_player_map_prefs()
  if ns_data.player_map_prefs then
    for k, v in pairs(ns_data.player_map_prefs) do
      txt_ = txt_ .. k .. "," .. v.cc .. ","
    end
  end
  if 0 < #txt_ then
    txt_ = "&prefs=" .. txt_
  end
  return txt_
end

function get_map_prefs_tab()
  local txt_ = ""
  local tb = {}
  load_player_map_prefs()
  if ns_data.player_map_prefs then
    for k, v in pairs(ns_data.player_map_prefs) do
      txt_ = txt_ .. k .. "," .. v.cc .. ","
    end
  end
  if 0 < #txt_ then
    tb.prefs = txt_
  end
  return tb
end

local useTpAuth

function UseTpRealNameAuth()
  if useTpAuth == nil then
    useTpAuth = GetClientInfo():useTpRealNameAuth()
  else
    return useTpAuth
  end
end

function check_global_timed_event()
  if g_client_start == 0 then
    return
  end
  WWW_ma_online_time()
  report_online_time()
end

g_game_passed_time = false

function report_online_time()
  if not g_game_passed_time then
    g_game_passed_time = 0
    local report_time_ = getkv("otr", "online_count") or 0
    if 0 < report_time_ then
      report_to_td(report_time_)
    end
    setkv("otr", 0, "online_count")
  else
    g_game_passed_time = getServerNow() - g_client_start
    Log("call report_online_time, setkv=" .. g_game_passed_time)
    setkv("otr", g_game_passed_time, "online_count")
  end
end

function report_to_td(report_time_)
  Log("call report_to_td=" .. report_time_)
  statisticsGameEvent(8001, "%d", report_time_)
  local GoogleAnalytics = _G.GoogleAnalytics
  GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.GAME_PASSED_TIME):SetValue(report_time_):Post()
end

function private_get_online_desc(task_, stat)
  local ret = ""
  if task_ and task_.task_conditions and task_.task_conditions.online_time then
    local online_time_cc_ = getkv("online_time_count", "online_count") or 0
    if stat and 0 < stat then
      local t2 = math.ceil(task_.task_conditions.online_time / 60)
      ret = "(" .. t2 .. "/" .. t2 .. ")"
    else
      local t1 = math.floor(online_time_cc_ / 60)
      local t2 = math.ceil(task_.task_conditions.online_time / 60)
      if t1 > t2 then
        t1 = t2
      end
      ret = "(" .. t1 .. "/" .. t2 .. ")"
    end
  end
  return ret
end

ns_td_exposure_click = {
  td = {},
  cc = 0
}

function ns_td_exposure_click.report_all()
  Log999("call ns_td_exposure_click.report_all")
  for k, v in pairs(ns_td_exposure_click.td) do
    ns_td_exposure_click.report_once(k, v)
  end
  ns_td_exposure_click.td = {}
  ns_td_exposure_click.cc = 0
end

function ns_td_exposure_click.report_once(action_id, t)
  if t and t[1] then
    statisticsGameEvent(action_id, "%d", t[1], "%d", t[2], "%d", t[3], "%d", t[4], "%d", t[5], "%d", t[6], "%d", t[7], "%d", t[8], "%d", t[9], "%d", t[10], "%d", t[11], "%d", t[12], "%d", t[13], "%d", t[14], "%d", t[15], "%d", t[16], "%d", t[17], "%d", t[18], "%d", t[19], "%d", t[20])
  end
end

function ns_td_exposure_click.add(action_id, ad_id)
  Log999("call ns_td_exposure_click: " .. action_id .. " . " .. ad_id)
  if not ns_td_exposure_click.td[action_id] then
    ns_td_exposure_click.td[action_id] = {}
  end
  table.insert(ns_td_exposure_click.td[action_id], ad_id)
  ns_td_exposure_click.cc = ns_td_exposure_click.cc + 1
  if #ns_td_exposure_click.td[action_id] >= 15 then
    ns_td_exposure_click.report_once(action_id, ns_td_exposure_click.td[action_id])
    ns_td_exposure_click.td[action_id] = {}
  elseif ns_td_exposure_click.cc >= 50 then
    ns_td_exposure_click.report_all()
  end
end

function split(s, delim)
  if type(delim) ~= "string" or string.len(delim) <= 0 then
    return
  end
  local start = 1
  local t = {}
  while true do
    local pos = string.find(s, delim, start, true)
    if not pos then
      break
    end
    table.insert(t, string.sub(s, start, pos - 1))
    start = pos + string.len(delim)
  end
  table.insert(t, string.sub(s, start))
  return t
end

function parseUrl(url)
  local t1
  t1 = split(url, ",")
  url = t1[1]
  t1 = split(t1[1], "?")
  url = t1[2]
  t1 = split(t1[2], "&")
  local res = {}
  for k, v in pairs(t1) do
    i = 1
    t1 = split(v, "=")
    res[t1[1]] = {}
    res[t1[1]] = t1[2]
    i = i + 1
  end
  return res
end

function pairsByKeys(t)
  local a = {}
  for n in pairs(t) do
    a[#a + 1] = n
  end
  table.sort(a)
  local i = 0
  return function()
    i = i + 1
    return a[i], t[a[i]]
  end
end

function tableQsort(list, func)
  if type(list) == "table" and 0 < #list then
    local function QsortFun(list, low, height)
      if height < low then
        return
      end
      local i = low
      local j = height
      local key = list[low]
      while true do
        if true then
          if func(key, list[i]) or i == height then
          else
            i = i + 1
          end
        else
          while true do
            if not func(key, list[j]) or j == low then
              break
            end
            j = j - 1
          end
          if i >= j then
            break
          end
          local temp = list[i]
          list[i] = list[j]
          list[j] = temp
        end
      end
      local temp = list[low]
      list[low] = list[j]
      list[j] = temp
      QsortFun(list, low, j - 1)
      QsortFun(list, j + 1, height)
    end
    
    QsortFun(list, 1, #list)
  end
end

function check_wid(wid_)
  local r1_, w1_ = check_wid2(wid_)
  return r1_, "w" .. w1_
end

function check_wid2(wid_)
  local ret
  if type(wid_) == "number" then
    ret = wid_
  else
    if type(wid_) == "string" then
      if string.sub(wid_, 1, 1) == "w" then
        ret = tonumber(string.sub(wid_, 2)) or 0
      else
        ret = tonumber(wid_) or 0
      end
    else
    end
  end
  if ret <= ns_const.__INT32__ then
    Log("wid error:" .. (wid_ or "nil"))
    return false, 0
  else
    return true, ret
  end
end

function wid_compare(pw1_, pw2_)
  local r1_, w1_ = check_wid2(pw1_)
  local r2_, w2_ = check_wid2(pw2_)
  if r1_ and r2_ and w1_ == w2_ then
    return true
  end
  return false
end

local productions_1000_model_list

function WWW_down_1000_productions()
  local url_ = g_http_root_map .. "miniw/profile?act=get_user_productions&op_uin=1000&" .. http_getS1Map()
  Log("WWW_down_1000_productions url_=" .. url_)
  ns_http.func.rpc(url_, cb_WWW_down_1000_productions, nil, nil, true)
end

function cb_WWW_down_1000_productions(ret)
  print("cb_WWW_down_1000_productions", ret)
  local list_ = ""
  if ret and ret.list then
    local list = {}
    for k, v in pairs(ret.list) do
      list_ = v.id
      list[k] = list_
      SetRetList("" .. v.id, v)
    end
    SetAvatarModelPartList(list)
    DownloadAvatarModelFromServer()
  end
end

function WWW_down_productions_by_list(plist_)
  local url_ = g_http_root_map .. "miniw/profile?act=get_production_detail_list&list=" .. plist_ .. "&" .. http_getS1Map()
  print("down url_=" .. url_)
  ns_http.func.rpc(url_, cb_WWW_down_productions_by_list, nil, nil, true)
end

local g_productions_root_path = "data/http/productions/"
local downloadErrorFile = {}

function cb_WWW_down_productions_by_list(ret)
  if gFunc_getmd5(table.tostring(downloadErrorFile)) == gFunc_getmd5(table.tostring(ret)) then
    return
  end
  downloadErrorFile = {}
  
  local function get_url_last_md5(url_)
    for i = #url_, 1, -1 do
      if string.sub(url_, i, i) == "/" then
        return string.sub(url_, i + 1)
      end
    end
    return nil
  end
  
  if ret then
    local hint = getglobal("NewStoreFrameSkinPage3PartFilterTopDownloadHint")
    if not hint:IsShown() then
      hint:Show()
    end
    local tempNum = 0
    productions_1000_model_list = ret
    for k, v in pairs(ret) do
      if v and v.url and v._k_ then
        local md5_ = get_url_last_md5(v.url)
        local file_path = g_productions_root_path .. v._k_ .. ".zip"
        
        local function cb_download_ok_(obj, errcode)
          print("cb_download_ok_=", k, errcode, obj)
          if errcode == 0 then
            UIActorBodyManager:unAvatarResZip(v._k_)
          else
            table.insert(downloadErrorFile, obj)
          end
          if 9 < k - tempNum then
            tempNum = k
            updateAvatarPartInfoLayout()
          end
          if not next(ret, k) then
            hint:Hide()
            updateAvatarPartInfoLayout()
            if 0 < #downloadErrorFile then
              cb_WWW_down_productions_by_list(downloadErrorFile)
            end
          end
        end
        
        local modelID = v.pos
        local part = AvtPartInfo:GetPartPartID(modelID)
        if part and 0 < part then
          local verifyFile = "data/http/productions/1000_" .. modelID .. "/" .. modelID .. g_AvatarPartInfo_Table.Official.ServerInfo[part].Format
          if gFunc_isStdioFileExist(g_productions_root_path .. v._k_ .. ".zip") and gFunc_getStdioFileSize(g_productions_root_path .. v._k_ .. ".zip") and gFunc_getSmallFileMd5(g_productions_root_path .. v._k_ .. ".zip") == md5_ then
            if not gFunc_isStdioFileExist(verifyFile) then
              unAvatarResFile(g_productions_root_path, v._k_)
            end
          else
            ns_http.func.downloadFile(v.url, file_path, md5_, cb_download_ok_, v)
          end
        else
          ns_http.func.downloadFile(v.url, file_path, md5_, cb_download_ok_, v)
        end
        if not next(ret, k) then
          hint:Hide()
        end
      end
    end
  end
end

function examine_assign_productions(uinInfo)
  if productions_1000_model_list and 10 < #productions_1000_model_list then
    local uin = uinInfo.Uin
    for i = 1, #uinInfo.Info do
      local modelID = uinInfo.Info[i].ModelID
      AddAvatarPart(uin, modelID)
    end
  else
    examine_assign_productions_by_id(uinInfo)
  end
end

function examine_assign_productions_by_id(uinInfo)
  local list = ""
  for i = 1, #uinInfo.Info do
    if i == 1 then
      list = "1000_" .. uinInfo.Info[i].ModelID
    else
      list = list .. ",1000_" .. uinInfo.Info[i].ModelID
    end
  end
  local url_ = g_http_root_map .. "miniw/profile?act=get_production_detail_list&list=" .. list .. "&" .. http_getS1Map()
  ns_http.func.rpc(url_, cb_examine_assign_productions_by_list, uinInfo, nil, true)
end

function cb_examine_assign_productions_by_list(ret, uinInfo)
  local function get_url_last_md5(url_)
    for i = #url_, 1, -1 do
      if string.sub(url_, i, i) == "/" then
        return string.sub(url_, i + 1)
      end
    end
    return nil
  end
  
  if ret and 0 < #ret then
    productions_1000_model_list = ret
    for i = 1, #ret do
      if ret[i] and ret[i].url and ret[i]._k_ then
        local md5_ = get_url_last_md5(ret[i].url)
        local file_path = g_productions_root_path .. ret[i]._k_ .. ".zip"
        
        local function cb_download_ok_(obj, errcode)
          unAvatarResFile(g_productions_root_path, obj._k_)
          AddAvatarPart(uinInfo.Uin, obj.pos)
        end
        
        if gFunc_isStdioFileExist(g_productions_root_path .. ret[i]._k_ .. ".zip") and gFunc_getSmallFileMd5(g_productions_root_path .. ret[i]._k_ .. ".zip") == md5_ then
          unAvatarResFile(g_productions_root_path, ret[i]._k_)
          AddAvatarPart(uinInfo.Uin, ret[i].pos)
        else
          ns_http.func.downloadFile(ret[i].url, file_path, md5_, cb_download_ok_, ret[i])
        end
      end
    end
  end
end

_G.MVPUtils = {DEBUG_MODE = true}

function MVPUtils:registerDisplayFunctionFromView(clsPresenter, clsView)
  clsView.DEBUG_MODE = self.DEBUG_MODE
  local szPresenterFuncName
  for szFuncName, func in pairs(clsView) do
    if string.sub(szFuncName, 1, 7) == "display" and type(func) == "function" then
      szPresenterFuncName = "display" .. string.sub(szFuncName, 8)
      clsPresenter[szPresenterFuncName] = function(self, ...)
        local clsView = clsPresenter.m_clsView
        if self.DEBUG_MODE then
          clsView[szFuncName](clsView, ...)
        elseif clsView[szFuncName] then
          clsView[szFuncName](clsView, ...)
        end
      end
    end
    if string.sub(szFuncName, 1, 7) == "Display" and type(func) == "function" then
      szPresenterFuncName = "Display" .. string.sub(szFuncName, 8)
      clsPresenter[szPresenterFuncName] = function(self, ...)
        local clsView = clsPresenter.m_clsView
        if self.DEBUG_MODE then
          clsView[szFuncName](clsView, ...)
        elseif clsView[szFuncName] then
          clsView[szFuncName](clsView, ...)
        end
      end
    end
  end
end

function MVPUtils:registerRequestFunctionFromModel(clsPresenter, clsModel)
  clsModel.DEBUG_MODE = self.DEBUG_MODE
  local clsModels = {}
  local clsIterated = clsModel
  while clsIterated do
    clsModels[#clsModels + 1] = clsIterated
    clsIterated = getmetatable(clsIterated)
  end
  clsIterated = nil
  for i = 1, #clsModels do
    for szFuncName, func in pairs(clsModels[i]) do
      if string.sub(szFuncName, 1, 7) == "request" and type(func) == "function" then
        szPresenterFuncName = "request" .. string.sub(szFuncName, 8)
        clsPresenter[szPresenterFuncName] = function(self, ...)
          local clsModel = clsPresenter.m_clsModel
          if self.DEBUG_MODE then
            return clsModel[szFuncName](clsModel, ...)
          elseif clsModel[szFuncName] then
            return clsModel[szFuncName](clsModel, ...)
          end
        end
      end
      if string.sub(szFuncName, 1, 7) == "Request" and type(func) == "function" then
        szPresenterFuncName = "Request" .. string.sub(szFuncName, 8)
        clsPresenter[szPresenterFuncName] = function(self, ...)
          local clsModel = clsPresenter.m_clsModel
          if self.DEBUG_MODE then
            return clsModel[szFuncName](clsModel, ...)
          elseif clsModel[szFuncName] then
            return clsModel[szFuncName](clsModel, ...)
          end
        end
      end
    end
  end
end

function MVPUtils:registerGameEventFunction(clsPresenter)
  function clsPresenter:onGameEvent()
    self.m_clsView:onGameEvent(arg1)
    
    self.m_clsModel:onGameEvent(arg1)
  end
  
  function clsPresenter:onLoad()
    if self.m_clsView.onLoad then
      self.m_clsView:onLoad()
      self.m_clsView.onLoad = nil
    end
    if self.m_clsModel.onLoad then
      self.m_clsModel:onLoad()
      self.m_clsModel.onLoad = nil
    end
  end
  
  function clsPresenter:onUpdate()
    if self.m_clsView.onUpdate then
      self.m_clsView:onUpdate()
    end
    if self.m_clsModel.onUpdate then
      self.m_clsModel:onUpdate()
    end
  end
end

function MVPUtils:registerSelfViewModel(clsPresenter, clsView, clsModel)
  clsPresenter.m_clsView = clsView
  clsPresenter.m_clsModel = clsModel
  self:registerDisplayFunctionFromView(clsPresenter, clsView)
  self:registerRequestFunctionFromModel(clsPresenter, clsModel)
  self:registerGameEventFunction(clsPresenter)
  clsView.mCallback = clsPresenter
  clsModel.mCallback = clsPresenter
  clsView:init()
  clsModel:init()
end

function OnlineSourceStatistics(worldid, isHost)
  local openmapBtnChecked = getglobal("RoomFrameOpenmapBtnChecked")
  local viewType = 0
  local language = get_game_lang()
  local multiGameLabel = EnterSurviveGameInfo.StatisticsData.MultiGameLabel or 0
  if openmapBtnChecked:IsShown() then
    viewType = 0
  else
    viewType = 1
  end
  if getglobal("FriendFrame"):IsShown() then
    multiGameLabel = 15
  elseif getglobal("PlayerExhibitionCenter"):IsShown() then
    multiGameLabel = 14
  elseif PEC_GetJumpToFrameName() == "LobbyFrame" then
    multiGameLabel = 12
  elseif not IsRoomFrameShown() then
    multiGameLabel = 13
  elseif WorksArchiveMsgCheck.isWorksInto then
    multiGameLabel = 11
  end
  statisticsGameEventNew(9501, multiGameLabel, viewType, isHost and 0 or 1, language, worldid or 0)
end

function ReqCheckString(content, extendData, desUinList, funtype)
  local time = AccountManager:getSvrTime()
  local env = GetIWorldConfig():getGameData("game_env")
  local url = g_http_check_string .. "miniw/wordwall?act=checktxt&key=%s&time=%d&env=%d&token=0&source=1&function=%s"
  local uin = AccountManager:getUin()
  content = string.gsub(content, "#", "")
  url = string.format(url, content, time, env, funtype)
  url = url .. "&" .. http_getRealNameMobileSum(content)
  if desUinList then
    url = url .. "&des_uin=" .. desUinList
  end
  ns_http.func.rpc_string(url, RespCheckString, extendData)
end

function RespCheckString(ret, extendData)
  local retTable = JSON:decode(ret)
  if retTable then
    if retTable.ret ~= 0 then
      if retTable.ret == 6 then
        ShowGameTips(GetS(121))
      elseif retTable.ret == 25 then
        ShowGameTipsWithoutFilter(GetS(100218))
      elseif retTable.ret == 26 then
        ShowGameTipsWithoutFilter(GetS(10643))
      elseif retTable.ret == 27 then
        ShowGameTipsWithoutFilter(GetS(22037))
      elseif retTable.ret == 4 then
        ShowGameTips(GetS(3893))
      else
        ShowGameTips(GetS(3468) .. "(" .. retTable.ret .. ")")
      end
      if extendData and extendData.type and extendData.type == "UIEditorTextInput" then
        RespCheckUIEditorTextInput(extendData, false)
      end
      return
    elseif extendData then
      if extendData.type and extendData.type == "SendChat" then
        RespCheckSendChat(extendData.content, extendData)
      elseif extendData.type and extendData.type == "UIEditorTextInput" then
        RespCheckUIEditorTextInput(extendData, true)
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(37), 3)
  end
end

function OpenSafeTipsView()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(31045),
    textContent = GetS(31046)
  })
end

function GetEnableDynamicLoadFile()
  return EnableDynamicLoadFile
end

function IsUserOuterChecker(uin)
  local listids
  if ns_version and ns_version.outer_checker_uin and ns_version.outer_checker_uin.list then
    listids = ns_version.outer_checker_uin.list
  end
  local matchuin = "," .. uin .. ","
  local checked = listids and string.find("," .. listids .. ",", matchuin) or false
  return checked ~= false
end

function DeveloperAdCheckerUser(uin)
  local listids
  if ns_version and ns_version.outer_checker_uin and ns_version.outer_checker_uin.ad_list then
    listids = ns_version.outer_checker_uin.ad_list
  end
  local matchuin = "," .. uin .. ","
  local checked = listids and string.find("," .. listids .. ",", matchuin) or false
  return checked
end

function ShowStandAloneTips(callback)
  if ns_data and ns_data.alone_tips_show == false then
    ShowGameTips(GetS(35206))
  end
end

_G.isNeedCheckIOSOverseaForGuangDong = false

function CheckIosOverseaForGuangDongGamers()
  if not _G.isNeedCheckIOSOverseaForGuangDong then
    return
  end
  if not AccountManager:isLogin() then
    return
  end
  local apiId = GetClientInfo():GetAppId()
  if 345 ~= apiId and 346 ~= apiId then
    return
  end
  local province = AccountManager.account and AccountManager.account.svrinfo and AccountManager.account.svrinfo.province or nil
  local isGuangDongIp = province and province == "GD"
  if isGuangDongIp then
    GetIWorldConfig():setGameData("game_env", 0)
    local hint_str = GetS(1119)
    MessageBox(14, hint_str)
  end
end

function ReportWaterInfoAfterLogin()
  if not GetClientInfo():IsDevBuild() then
    return
  end
  local accout = GetLoginAccount()
  local uin_ = AccountManager:getUin() or 0
  local from = 0
  local ip = ""
  local accountDelay = 0
  if AccountManager.get_outer_ip_and_delay then
    ip, accountDelay = AccountManager:get_outer_ip_and_delay()
  end
  local device = GetClientInfo():getDeviceID() or ""
  local country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil
  local lang = get_game_lang() or "nil"
  local version = GetClientInfo():GetClientVersionStr() or "nil"
  local apiid = GetClientInfo():GetAppId() or 999
  local svnname = GetClientInfo():getSvnUserName() or ""
  local svnlastupdatetime = GetClientInfo():getLastUpdateTime() or ""
  
  local function CreateWaterInfoUrl(_path)
    local builder = {
      path = _path,
      url = _path,
      authparams = ""
    }
    builder.__index = builder
    
    function builder:addparam(name, value, url_escape)
      if #self.authparams > 0 then
        self.url = self.url .. "&"
        self.authparams = self.authparams .. "&"
      else
        self.url = self.url .. "?"
      end
      if url_escape then
        self.url = self.url .. name .. "=" .. gFunc_urlEscape(value)
      else
        self.url = self.url .. name .. "=" .. value
      end
      self.authparams = self.authparams .. name .. "=" .. value
      return self
    end
    
    function builder:finish()
      local md5 = gFunc_getmd5(self.authparams .. "f5711eb1640712de051e5aedc35329c3")
      self.url = self.url .. "&auth=" .. md5
      return self.url
    end
    
    return builder
  end
  
  local tmpUrl = ClientUrl:GetUrlString("HttpInnerAccount", "server/inner_account")
  local url = CreateWaterInfoUrl(tmpUrl):addparam("accout", tostring(accout)):addparam("apiid", tostring(apiid)):addparam("act", "inner_account_Report"):addparam("country", tostring(country)):addparam("device", tostring(device)):addparam("from", "0"):addparam("ip", tostring(ip)):addparam("lang", tostring(lang)):addparam("svnname", tostring(svnname)):addparam("svntime", tostring(svnlastupdatetime)):addparam("uin", tostring(uin_)):addparam("ver", tostring(version)):finish()
  
  local function response_callback(ret)
    print("----ret-----", ret)
    local jret, dataTable = pcall(JSON.decode, JSON, ret)
    if jret == true and dataTable and dataTable.result == 0 then
      print("===report success===")
    end
  end
  
  ns_http.func.rpc_string_raw(url, response_callback)
end

function GetLoginAccount()
  local fileName = "EmileNumber"
  local path = "data/" .. fileName .. ".txt"
  local ff = io.open(path, "r")
  local content
  if ff then
    content = ff:read("*all")
    content = ns_http.func.base64_decode(content)
    ff:close()
  end
  return content
end

function ForceSwitchGameEnv()
  MessageBox(14, GetS(71008), nil, nil, nil, nil, nil, nil, GetS(71009))
  set_game_env(0)
  ns_hotfix.clearErrorProtectCountPatch()
end

local function on_9502_fun()
  local param = {}
  local handler = {}
  
  local function upData(bEnter, ...)
    if bEnter then
      param = {
        ...
      }
      statisticsGameEventNew(9502, ...)
    elseif 0 < #param then
      local res = {
        ...
      }
      local suc = 1
      local reason
      if not res[1] then
        suc = 0
        reason = res[2]
      end
      statisticsGameEventNew(9502, param[1], param[2], param[3], param[4], param[5], param[6], param[7], param[8], suc, reason)
      param = {}
    end
  end
  
  function handler.OnEnterRoomStatistics(roomuin, roomIdx, roomType, wid, label, roomid)
    local openmapBtnChecked = getglobal("RoomFrameOpenmapBtnChecked")
    local viewType = 0
    local multiGameLabel = EnterSurviveGameInfo.StatisticsData.MultiGameLabel or 0
    if openmapBtnChecked:IsShown() then
      viewType = 0
    else
      viewType = 1
    end
    upData(true, multiGameLabel, viewType, roomuin, roomIdx, roomType, wid, label, roomid)
  end
  
  function handler.OnEnterRoomResultStatistics(bSuc, reason)
    upData(false, bSuc, reason)
  end
  
  return handler
end

statistics_9502_handler = on_9502_fun()

local function on_9500_fun()
  local cachedata = {}
  local handler = {}
  handler.bServer = true
  handler.lastTime = nil
  handler.intervalTime = 5
  
  function handler.beginTick()
    if not handler.bServer then
      return
    end
    threadpool:timer(2592000, handler.intervalTime, handler.upData)
  end
  
  function handler.addData(index)
    if not handler.bServer then
      return
    end
    local roomCache = AllRoomManager.RoomsCache[index]
    if roomCache and next(roomCache) ~= nil then
      local roomType = 0
      local roomDesc
      if roomCache.type == AllRoomManager.RoomType.Normal then
        roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
        roomType = 3
        if roomDesc.isServer then
          roomType = 2
        end
      elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
        roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
        roomType = 1
      end
      if roomDesc then
        local openmapBtnChecked = getglobal("RoomFrameOpenmapBtnChecked")
        local viewType = 0
        local multiGameLabel = EnterSurviveGameInfo.StatisticsData.MultiGameLabel or 0
        if openmapBtnChecked:IsShown() then
          viewType = 0
        else
          viewType = 1
        end
        local language = get_game_lang()
        local roomUin, roomId
        if roomDesc.owneruin then
          roomUin = getShortUin(roomDesc.owneruin)
          roomId = ""
        elseif roomDesc._k_ then
          roomUin, roomId = getRoomUinAndRoomID(roomDesc._k_)
        end
        local gameLabel = roomDesc.gamelabel or roomDesc.label
        gameLabel = GetLabel2Owtype(gameLabel or 0)
        cachedata[index] = {
          multiGameLabel,
          viewType,
          language,
          roomUin,
          index,
          roomType,
          roomDesc.map_type or roomDesc.fromowid or roomDesc.wid,
          gameLabel,
          roomDesc.createtime or roomDesc.init_time,
          roomId
        }
      end
    end
  end
  
  handler.unpack = _G.unpack
  
  function handler.upData()
    local max = table.maxn(cachedata)
    if 0 < max then
      local data = {
        cachedata[max][1],
        cachedata[max][2],
        cachedata[max][3]
      }
      for i = 4, 10 do
        for t = 1, max do
          data[i] = data[i] or ""
          cachedata[t] = cachedata[t] or {}
          data[i] = data[i] .. (cachedata[t][i] or "") .. ","
        end
        data[i] = string.sub(data[i], 1, -2)
      end
      statisticsGameEventNew(9500, handler.unpack(data))
      cachedata = {}
    end
  end
  
  return handler
end

statistics_9500_handler = on_9500_fun()

function GetStatusIconPathByType(type)
  local define
  if GetInst("ModsLibSelectorMgr") then
    define = GetInst("ModsLibSelectorMgr").define
  end
  if define and define.SelectorType and define.SelectorCfg and define.SelectorType.StateIcon then
    local stateIconCfg = define.SelectorCfg[define.SelectorType.StateIcon]
    if stateIconCfg and stateIconCfg.filePath then
      local path = stateIconCfg.filePath[type] or ""
      return path
    end
  end
  return ""
end

reportCardName = {
  "MINI_MUTIPLAYERLOBBY_ALLCON_1",
  "MINI_MUTIPLAYERLOBBY_ADVCON_1",
  "MINI_MUTIPLAYERLOBBY_CRECON_1",
  "MINI_MUTIPLAYERLOBBY_BATCON_1",
  "MINI_MUTIPLAYERLOBBY_ELECON_1",
  "MINI_MUTIPLAYERLOBBY_PUZCON_1",
  "MINI_MUTIPLAYERLOBBY_PARCON_1",
  "MINI_MUTIPLAYERLOBBY_OTHCON_1",
  "MINI_MUTIPLAYERLOBBY_ALLCON_2",
  "MINI_MUTIPLAYERLOBBY_ADVCON_2",
  "MINI_MUTIPLAYERLOBBY_CRECON_2",
  "MINI_MUTIPLAYERLOBBY_BATCON_2",
  "MINI_MUTIPLAYERLOBBY_ELECON_2",
  "MINI_MUTIPLAYERLOBBY_PUZCON_2",
  "MINI_MUTIPLAYERLOBBY_PARCON_2",
  "MINI_MUTIPLAYERLOBBY_OTHCON_2",
  "MINI_MUTIPLAYERLOBBY_ALLCON_3",
  "MINI_MUTIPLAYERLOBBY_ADVCON_3",
  "MINI_MUTIPLAYERLOBBY_CRECON_3",
  "MINI_MUTIPLAYERLOBBY_BATCON_3",
  "MINI_MUTIPLAYERLOBBY_ELECON_3",
  "MINI_MUTIPLAYERLOBBY_PUZCON_3",
  "MINI_MUTIPLAYERLOBBY_PARCON_3",
  "MINI_MUTIPLAYERLOBBY_OTHCON_3"
}
G_ReportCardNameMashFilterType = {
  [1] = "MINI_MUTIPLAYERLOBBY_ALLCON_1",
  [2] = "MINI_MUTIPLAYERLOBBY_ADVCON_1",
  [3] = "MINI_MUTIPLAYERLOBBY_CRECON_1",
  [4] = "MINI_MUTIPLAYERLOBBY_BATCON_1",
  [5] = "MINI_MUTIPLAYERLOBBY_ELECON_1",
  [6] = "MINI_MUTIPLAYERLOBBY_PUZCON_1",
  [7] = "MINI_MUTIPLAYERLOBBY_PARCON_1",
  [8] = "MINI_MUTIPLAYERLOBBY_OTHCON_1"
}
G_ReportCardNameMashFilterTypePlayerRoom = {
  [1] = "MINI_MUTIPLAYERLOBBY_ALLCON_3",
  [2] = "MINI_MUTIPLAYERLOBBY_ADVCON_3",
  [3] = "MINI_MUTIPLAYERLOBBY_CRECON_3",
  [4] = "MINI_MUTIPLAYERLOBBY_BATCON_3",
  [5] = "MINI_MUTIPLAYERLOBBY_ELECON_3",
  [6] = "MINI_MUTIPLAYERLOBBY_PUZCON_3",
  [7] = "MINI_MUTIPLAYERLOBBY_PARCON_3",
  [8] = "MINI_MUTIPLAYERLOBBY_OTHCON_3"
}
G_ReportCardNameMashFilterTypeRecently = {
  [1] = "MINI_MUTIPLAYERLOBBY_ALLCON_4",
  [2] = "MINI_MUTIPLAYERLOBBY_ADVCON_4",
  [3] = "MINI_MUTIPLAYERLOBBY_CRECON_4",
  [4] = "MINI_MUTIPLAYERLOBBY_BATCON_4",
  [5] = "MINI_MUTIPLAYERLOBBY_ELECON_4",
  [6] = "MINI_MUTIPLAYERLOBBY_PUZCON_4",
  [7] = "MINI_MUTIPLAYERLOBBY_PARCON_4",
  [8] = "MINI_MUTIPLAYERLOBBY_OTHCON_4"
}

function ReportGetFilterMutCID(filterType)
  filterType = filterType or 8
  if GetPlayerRoomClickedState and GetPlayerRoomClickedState() then
    return G_ReportCardNameMashFilterTypePlayerRoom[filterType] or G_ReportCardNameMashFilterTypePlayerRoom[8]
  else
    return G_ReportCardNameMashFilterType[filterType] or G_ReportCardNameMashFilterType[8]
  end
end

G_Report_Append_Datas = {}

function SetStandReportAppendArgs(key, value)
  if nil == key or "string" == type(key) then
    G_Report_Append_Datas[key] = value
  end
end

function RemoveStandReportAppendArgs(key, value)
  if (nil == key or "string" == type(key)) and G_Report_Append_Datas[key] == value then
    G_Report_Append_Datas[key] = nil
  end
end

function isFguiStartMainReport(sID, cID)
  if IsShowFguiStartMain and IsShowFguiStartMain() and tonumber(sID) == 4 and (cID == "MINI_ARCHIVEMAP_MANAGEMAP_1" or cID == "MINI_MAPINFO_NODOWMLOAD_DETAIL") then
    return true
  end
  if IsShowFguiMain and IsShowFguiMain() and tonumber(sID) == 9999 then
    return true
  end
  return false
end

local _last_rpt_info = {}

function SaveLastStandRptInfo(sID, cID, oID)
  sID = sID or ""
  cID = cID or ""
  oID = oID or ""
  if sID ~= "" and cID ~= "" and oID ~= "" then
    _last_rpt_info = {
      sID = sID,
      cID = cID,
      oID = oID
    }
  end
end

local _last_game_in_info = {}

function SaveLastGameOpenJoinRptInfo(sID, cID, oID)
  sID = sID or ""
  cID = cID or ""
  oID = oID or ""
  _last_game_in_info = {
    sID = sID,
    cID = cID,
    oID = oID
  }
  if _last_game_in_info.sID == "" then
    _last_game_in_info.sID = _last_rpt_info.sID or ""
  end
  if _last_game_in_info.cID == "" then
    _last_game_in_info.cID = _last_rpt_info.cID or ""
  end
  if _last_game_in_info.oID == "" then
    _last_game_in_info.oID = _last_rpt_info.oID or ""
  end
end

function GetLastGameOpenJoinRptInfo()
  return _last_game_in_info
end

local _last_rpt_click_info = {}

function SaveLastClickRptInfo(sID, cID, oID)
  sID = sID or ""
  cID = cID or ""
  oID = oID or ""
  if sID ~= "" and cID ~= "" and oID ~= "" then
    _last_rpt_click_info = {
      sID = sID,
      cID = cID,
      oID = oID
    }
  end
end

function GetLastClickRptInfo()
  return _last_rpt_click_info
end

local _last_rpt_sID = ""

function getLastRptsID()
  return _last_rpt_sID or ""
end

local _check_nil_ss_evts = {
  quick_start = true,
  game_join_1 = true,
  game_join_2 = true,
  game_join_failed_2 = true
}

function reportImmediatelyCheck(sID, cID, oID, event)
  if ns_version and ns_version.report_immediately == false then
    return
  end
  if GameEnum and GameEnum.reportImmediately_Cfg[sID] then
    if GameEnum.reportImmediately_Cfg[sID].type == GameEnum.eReportImmediatelyType.eAll then
      if ReportMgr and ReportMgr.sendStatistics then
        ReportMgr:sendStatistics()
      end
    else
      for key, var in pairs(GameEnum.reportImmediately_Cfg[sID].match) do
        if (var[1] == nil or var[1] == cID) and (var[2] == nil or var[2] == oID) and (var[3] == nil or var[3] == event) and ReportMgr and ReportMgr.sendStatistics then
          ReportMgr:sendStatistics()
        end
      end
    end
  end
end

reportWorksCardName = {
  "MINI_WORKSHOP_CHOICEREC_1",
  "MINI_WORKSHOP_FORYOUREC_1",
  "MINI_WORKSHOP_CONNOISSEURREC_1",
  "MINI_WORKSHOP_CHOICEREC_2",
  "MINI_WORKSHOP_FORYOUREC_2",
  "MINI_WORKSHOP_CONNOISSEURREC_2",
  "MINI_WORKSHOP_MAPREC_1",
  "MINI_WORKSHOP_NICEMAP_1",
  "MINI_WORKSHOP_PLAYERMAP_1",
  "MINI_WORKSHOP_TEXTURE_1",
  "MINI_WORKSHOP_SUBJECT_1",
  "MINI_WORKSHOP_COLLECT_1",
  "MINI_WORKSHOP_CREARTERSEARCH_1"
}

function PlayerExitMapNotification(uin)
  if ARMotionCapture and ARMotionCapture.ClearMotionData then
    ARMotionCapture:ClearMotionData(uin)
  end
end

standReportGameOpenParam = {}

function InsertStandReportGameOpenParamArg(tab)
  if type(tab) == "table" then
    standReportGameOpenParam = standReportGameOpenParam or {}
    for key, value in pairs(tab) do
      standReportGameOpenParam[key] = value
    end
  end
  GetInst("blackboardMgr"):write_update(GameEnum.eBlackboardKey.eCachForGameOpenReport, tab)
end

standReportGameJoinParam = {}
standReportGameJoinParam_universe = {}

function CalculateUniqueCode()
  local uin_ = AccountManager:getUin() or 0
  local time = os.time()
  local rd = math.random(1, 99999)
  local str = string.format("%012d%012d", uin_, time)
  return str .. gFunc_getmd5(str .. tostring(rd))
end

function InsertStandReportGameJoinParamArg(tab)
  if type(tab) == "table" then
    standReportGameJoinParam = standReportGameJoinParam or {}
    for key, value in pairs(tab) do
      standReportGameJoinParam[key] = value
    end
  end
  GetInst("blackboardMgr"):write_update(GameEnum.eBlackboardKey.eCachForGameJoinReport, standReportGameJoinParam)
  if type(tab) == "table" then
    standReportGameJoinParam_universe = standReportGameJoinParam_universe or {}
    for key, value in pairs(tab) do
      standReportGameJoinParam_universe[key] = value
    end
  end
  standReportGameJoinParam.trace_id = tab.trace_id or ""
  standReportGameJoinParam.alg_inter = tab.alg_inter or ""
end

standReportGameExitParam = nil

function reportGameJoinCallFailed1(errorcode, roomDesc)
  if inGameReportMgr then
    inGameReportMgr:GetInst():endReportScheduler()
  end
  GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eCid_forCrashReport)
  local tb = {}
  if type(standReportGameJoinParam) == "table" then
    tb = table.clone(standReportGameJoinParam)
  end
  local cid = "0"
  if roomDesc then
    if roomDesc.fromowid and roomDesc.fromowid > 0 then
      cid = tostring(roomDesc.fromowid)
    elseif roomDesc.owid and 0 < roomDesc.owid then
      cid = tostring(roomDesc.owid)
    elseif roomDesc.wid and 0 < roomDesc.wid then
      cid = tostring(roomDesc.wid)
    elseif roomDesc.map_type then
      cid = roomDesc.map_type
    end
  end
  tb.cid = cid
  tb.standby1 = errorcode
  tb.standby2 = nil
  tb.standby3 = nil
  standReportEvent(tb.sceneid or "", tb.cardid or "", tb.compid or "", "game_join_failed_1", tb)
  ImmediateReportData()
end

function countOnceFps()
  if map_fps == 0 then
    map_fps = GameUI:GetFrameRate()
    print("star_fsp == " .. map_fps)
  else
    local fps = GameUI:GetFrameRate()
    map_fps = (map_fps + fps) / 2
    map_fps = string.format("%0.2f", map_fps)
  end
end

function playerEnterRoomRecordFps()
  if 0 < fps_timer then
    threadpool:kick(fps_timer)
    fps_timer = 0
  end
  game_start_time = 0
  fps_timer = threadpool:timer(total_time, interval, countOnceFps, nil)
end

function getAverageFps()
  return map_fps
end

function G_GetCurWorldRptDev(cid)
  if not tonumber(cid) then
  elseif AccountManager:getMultiPlayer() ~= 0 then
  else
    local worldDesc = AccountManager:findWorldDesc(tonumber(cid))
    if not worldDesc then
    else
      local gameMode
      if WorldMgr and WorldMgr.getGameMode then
        gameMode = WorldMgr:getGameMode()
      else
        gameMode = worldDesc.worldtype
      end
      if gameMode ~= 4 and gameMode ~= 5 and gameMode ~= 1 then
      elseif worldDesc.realowneruin ~= AccountManager:getUin() then
      else
        return 1
      end
    end
  end
  return 0
end

function reportPlayerEnterWorldNativeCall(playerUin)
  if IsRoomOwner() and playerUin then
    local tb = table.clone(standReportGameExitParam or {})
    tb.standby1 = playerUin
    standReportEvent("1003", "-", "-", "player_join", tb)
    if IsMyFriend(playerUin) then
      GetInst("UserTaskInterface"):UserTaskEventReport("OnlineMapWithFriend", 1)
    end
    FesivialActivity:OnPlayerJoinGame(playerUin)
    Interactive_NotifyRoomInfoParam(playerUin)
  end
end

function reportPlayerLeaveWorldNativeCall(playerUin)
  if IsRoomOwner() and playerUin then
    local tb = table.clone(standReportGameExitParam or {})
    tb.standby1 = playerUin
    standReportEvent("1003", "-", "-", "player_exit", tb)
  end
end

function reportGameExitNativeCall()
  if inGameReportMgr then
    inGameReportMgr:GetInst():endReportScheduler()
  end
  GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eCid_forCrashReport)
  local tb = standReportGameExitParam or {}
  local by3 = ""
  if not voiceManager.YouMeSpeechBeginTime or voiceManager.YouMeSpeechBeginTime == 0 then
    by3 = "0_"
  else
    by3 = tostring(getServerTime() - voiceManager.YouMeSpeechBeginTime) .. "_"
  end
  voiceManager.YouMeSpeechBeginTime = 0
  RoomInteractiveData.VoiceOpenMicTotalTime = RoomInteractiveData.VoiceOpenMicTotalTime or 0
  if RoomInteractiveData.VoiceOpenMicTimeStamp and RoomInteractiveData.VoiceOpenMicTimeStamp ~= 0 then
    RoomInteractiveData.VoiceOpenMicTotalTime = RoomInteractiveData.VoiceOpenMicTotalTime + (getServerTime() - RoomInteractiveData.VoiceOpenMicTimeStamp)
  else
    RoomInteractiveData.VoiceOpenMicTotalTime = 0
  end
  by3 = by3 .. RoomInteractiveData.VoiceOpenMicTotalTime
  standReportEvent(tb.sceneid or "", tb.cardid or "", tb.compid or "", "game_exit", {
    standby1 = map_fps,
    standby2 = exit_reason,
    standby3 = by3
  })
  SetExitReason(const_normalExitCode)
  if 0 < fps_timer then
    threadpool:kick(fps_timer)
    fps_timer = 0
  end
  standReportGameExitParam = nil
  threadpool:work(function()
    GetInst("UserTaskInterface"):PlayerExitGame()
  end)
  RoomInteractiveData.VoiceOpenMicTimeStamp = 0
  RoomInteractiveData.VoiceOpenMicTotalTime = 0
  Is_EnGame = false
  if GetInst("MiniUIManager"):IsShown("actionExpression") then
    GetInst("actionExpressionManager"):CloseActionExpression()
  end
end

function reportGameCreateNativeCall()
  threadpool:work(function()
    GetInst("UserTaskInterface"):UserTaskEventReport("MapCreate", 1)
  end)
end

local recordMapidTb = {}

function reportMapDownloadEvent(mapid, event, sid, cid, oid, tb)
  if not mapid then
    return
  end
  tb = tb or {}
  mapid = tostring(mapid)
  if event == "download_begin" then
    recordMapidTb[mapid] = {
      sid = sid,
      cid = cid,
      oid = oid,
      tb = tb
    }
    tb.cid = mapid
    pcall(function()
      local owid = tonumber(mapid)
      local map = mapservice.mapInfoCache[owid]
      if map and recordMapidTb[mapid] and recordMapidTb[mapid].tb then
        local str = string.format("%s/%s/%s", tostring(map.download_dir), tostring(map.download_node), tostring(map.download_md5))
        recordMapidTb[mapid].tb.button_state = str
      end
    end)
  elseif event == "download_ok" then
    if recordMapidTb[mapid] then
      local obj = recordMapidTb[mapid]
      if "table" == type(tb) then
        for key, value in pairs(tb) do
          obj.tb[key] = value
        end
      end
      standReportEvent(obj.sid, obj.cid, obj.oid, "map_downloaded", obj.tb)
      recordMapidTb[mapid] = nil
      threadpool:work(function()
        GetInst("UserTaskInterface"):UserTaskEventReport("MapDownload", 1)
      end)
    end
  elseif event == "download_error" and recordMapidTb[mapid] then
    local obj = recordMapidTb[mapid]
    if "table" == type(tb) then
      for key, value in pairs(tb) do
        obj.tb[key] = value
      end
    end
    standReportEvent(obj.sid, obj.cid, obj.oid, "map_download_failed", obj.tb)
    recordMapidTb[mapid] = nil
  end
end

function G_CheckABTestSwitchOfAllCloud()
  return ABTestMgr.IsABHitExpAccount("exp_hall_cloud_rs")
end

function G_CheckABTestSwitchOfAllCloudCompare()
  return CheckABTestCompare("exp_hall_cloud_rs")
end

function G_CheckABTestSwitchOfSecRoomDispense()
  local ret = false
  if ABTestMgr.IsABHitExpAccount then
    local key = "exp_hall_UI_01"
    if "table" == type(ns_version) and "string" == type(ns_version.cfg_abtestkey_of_new_game) then
      key = ns_version.cfg_abtestkey_of_new_game
    end
    if ABTestMgr.IsABHitExpAccount(key) then
      ret = true
    end
  end
  return ret
end

function WWW_get_building_bag_unlock_info(isReset)
  if not LoginService:IsLoginStatus() then
    return
  end
  if not isReset and ns_data.itemUnlockedInfo and next(ns_data.itemUnlockedInfo) then
    return
  end
  if isReset then
    ns_data.itemUnlockedInfo = {}
  end
  
  local function callback(ret)
    print("WWW_get_building_bag_unlock_info \229\147\141\229\186\148 ret=", ret)
    if ret and ret.ret == 0 then
      ns_data.itemUnlockedInfo = ret.data
      BpReportEventOnHold("itembook", true)
    end
  end
  
  local uin_ = AccountManager:getUin() or 0
  if uin_ < 1000 then
    return
  end
  local s2, s2t = get_login_sign()
  print("WWW_get_building_bag_unlock_info \232\175\183\230\177\130 s2=", s2, ",s2t=", s2t, gDebugTraceback())
  local url = GetInst("HomeLandService"):Getserver() .. "miniw/manor?act=building_bag_unlock_info&" .. http_getS1Map(true)
  local session_id = get_session_id()
  local log_id = get_log_id()
  local scene_id = get_scene_id()
  url = url .. "&session_id=" .. session_id .. "&log_id=" .. log_id .. "&scene_id=" .. scene_id
  ns_http.func.rpc(url, callback, nil, GetHomeLandHttpPri(), true)
end

function getItemUnlockedInfo()
  return ns_data.itemUnlockedInfo or {}
end

function getItemUnlockInfoItems()
  return ns_data.itemUnlockedInfo.items or {}
end

function updateItemUnlockInfoItemsById(itemId, flag)
  itemId = tonumber(itemId)
  if not ns_data.itemUnlockedInfo.items then
    return
  end
  ns_data.itemUnlockedInfo.items[itemId] = flag or false
end

function isItemUnlockedById(itemId)
  itemId = tonumber(itemId)
  if not ns_data.itemUnlockedInfo.items then
    return false
  end
  return ns_data.itemUnlockedInfo.items[itemId] or false
end

function getItemUnlockInfoGroupRewardById(groudId)
  if not ns_data.itemUnlockedInfo.group_reward then
    return 0
  end
  return ns_data.itemUnlockedInfo.group_reward[groudId] or 0
end

function updateItemUnlockInfoGroupRewardById(groudId, flag)
  if not ns_data.itemUnlockedInfo.group_reward then
    return
  end
  ns_data.itemUnlockedInfo.group_reward[groudId] = flag or 0
end

function setItemUnlockedDataFirstShow(flag)
  if not ns_data.itemUnlockedInfo then
    return
  end
  ns_data.itemUnlockedInfo.first_show = flag
end

function getItemUnlockedDataFirstShow()
  if not ns_data.itemUnlockedInfo then
    return false
  end
  return ns_data.itemUnlockedInfo.first_show or false
end

function getItemUnlockedDataFirstReward()
  if not ns_data.itemUnlockedInfo then
    return nil
  end
  return ns_data.itemUnlockedInfo.first_reward
end

function isItemUnlockByItemId(itemId, canShowInAloneMode)
  if IsEnableHomeLand and IsEnableHomeLand() then
    if CurWorld and CurWorld:isGameMakerRunMode() and WorldMgr and WorldMgr:getSpecialType() ~= 1 then
      return true, true, 390
    end
    if not canShowInAloneMode and (not ns_data.itemUnlockedInfo or not next(ns_data.itemUnlockedInfo)) then
      return false, false, 3252
    end
    local lockFlag = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemId, GetInst("HomeLandConfig").define.functionIdCfg.Unlock)
    if lockFlag then
      return isItemUnlockedById(itemId) or false, true, 390
    else
      local itemDef = ItemDefCsv:get(itemId)
      if itemDef and itemDef.UnlockFlag > 0 then
        local tid = itemId
        if itemDef.gamemod and 0 < itemDef.CopyID then
          tid = itemDef.CopyID
        end
        return isItemUnlockedById(tid) or false, true, 390
      end
    end
  else
    if CurWorld and CurWorld:isGameMakerRunMode() then
      return true, true, 390
    end
    local itemDef = ItemDefCsv:get(itemId)
    if itemDef and itemDef.UnlockFlag > 0 then
      return AccountManager:getAccountData():isItemUnlock(itemDef.UnlockFlag) or false, true, 390
    end
  end
  return true, true, 390
end

function XorEncrypt(str)
  local bit = require("bit")
  local i = 0
  local encKey = {
    18,
    35,
    52,
    69
  }
  local retStr = ""
  for k = 1, #str do
    local c = string.sub(str, k, k)
    local val = string.byte(c)
    val = bit.lshift(val, 3) + bit.rshift(val, 5)
    local key = encKey[i % 4 + 1]
    val = bit.bxor(val, key)
    val = val % 256
    i = i + 1
    retStr = retStr .. string.char(val)
  end
  return retStr
end

function XorDecrypt(str)
  local bit = require("bit")
  local i = 0
  local encKey = {
    18,
    35,
    52,
    69
  }
  local retStr = ""
  for k = 1, #str do
    local c = string.sub(str, k, k)
    local val = string.byte(c)
    local key = encKey[i % 4 + 1]
    val = bit.bxor(val, key)
    val = bit.lshift(val, 5) + bit.rshift(val, 3)
    local aa = val % 256
    local bb = string.char(aa)
    i = i + 1
    retStr = retStr .. bb
  end
  return retStr
end

function canUseRoomChatConnForRoomClient()
  return true
end

function getPatchVerStr()
  if GetClientInfo():isMobile() then
    local ver = GetClientInfo():patchVersion()
    if ver ~= 0 then
      return "_" .. ver
    end
  end
  return ""
end

local Report_request_id_index = 1

function generateRequestID()
  Report_request_id_index = Report_request_id_index and Report_request_id_index + 1 or 1
  local val = GetClientInfo():getDeviceID() .. os.time() .. Report_request_id_index
  return gFunc_getmd5(val)
end

function IsNRSConnectLostModel()
  return true
end

function GetKickPlayerCountWarnCount()
  return 5
end

local _luaEventpool_ = {}
LuaGameEventTb = {
  addListener = function(event, callback)
    if event then
      _luaEventpool_[event] = callback
    else
      _luaEventpool_ = {}
    end
  end,
  event = function(event, param)
    local fun = _luaEventpool_[event]
    if fun then
      fun(event, param)
    end
  end
}
LuaGameEventTb.addListener("RookieGuide", function(eventname, data)
  if getkv(AccountManager:getUin() .. "_finishNewGuide") == 1 or IsSkipFromGuideOrFirstMap then
    return
  end
  local param = data.param
  if data.param.msgStr == "Game.Start" then
    GetInst("UIManager"):Open("RookieGuide")
    GetInst("UIManager"):GetCtrl("RookieGuide"):showType({type = 1, index = 1})
    standReportEvent("3801", "NEWPLAYER_MAP_TASKONE", "Accept", "view")
  elseif data.param.msgStr == "Player.ClickBlock" then
    if data.param.blockid == 724 then
      if CurWorld then
        local state = CurWorld:getFuncBlockTrigger(param.x, param.y, param.z)
        local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
        if ctrl and ctrl:getStep() == 1 then
          ctrl:setTaskCondition(1, state and 1 or 0)
        end
        print("state = " .. tostring(state))
      end
    elseif data.param.blockid == 801 then
    elseif data.param.blockid == 800 then
    end
  elseif param.msgStr == "finish task1" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl and ctrl:getStep() == 1 then
      ctrl:showType({
        type = 2,
        index = 1,
        finish = true
      })
      ctrl:ResetGuildTip()
      if ClientCurGame and not ClientCurGame:isOperateUI() then
        ClientCurGame:setOperateUI(true)
      end
      standReportEvent("3801", "NEWPLAYER_MAP_TASKONE", "Finished", "view")
    end
  elseif param.msgStr == "begin task2" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl and ctrl:getStep() == 1 then
      ctrl:showType({type = 2, index = 2})
      ctrl:ResetGuildTip()
      if ClientCurGame and not ClientCurGame:isOperateUI() then
        ClientCurGame:setOperateUI(true)
      end
      standReportEvent("3801", "NEWPLAYER_MAP_TASKTWO", "Accept", "view")
    end
  elseif param.msgStr == "finish task2" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl and ctrl:getStep() == 2 then
      ctrl:showType({
        type = 2,
        index = 2,
        finish = true
      })
      ctrl:ResetGuildTip()
      if ClientCurGame and not ClientCurGame:isOperateUI() then
        ClientCurGame:setOperateUI(true)
      end
      standReportEvent("3801", "NEWPLAYER_MAP_TASKTWO", "Finished", "view")
    end
  elseif param.msgStr == "begin task3" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl and ctrl:getStep() == 2 then
      ctrl:showType({type = 2, index = 3})
      ctrl:ResetGuildTip()
      standReportEvent("3801", "NEWPLAYER_MAP_TASKTREE", "Accept", "view")
      if ClientCurGame and not ClientCurGame:isOperateUI() then
        ClientCurGame:setOperateUI(true)
      end
    end
  elseif param.msgStr == "finish task3" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl and ctrl:getStep() == 3 then
      ctrl:showType({
        type = 2,
        index = 3,
        finish = true
      })
      ctrl:ResetGuildTip()
      if ClientCurGame and not ClientCurGame:isOperateUI() then
        ClientCurGame:setOperateUI(true)
      end
      standReportEvent("3801", "NEWPLAYER_MAP_TASKTREE", "Finished", "view")
    end
  elseif param.msgStr == "begin task4" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl and ctrl:getStep() == 3 then
      ctrl:showType({type = 2, index = 4})
      ctrl:ResetGuildTip()
      standReportEvent("3801", "NEWPLAYER_MAP_TASKFOUR", "Accept", "view")
      if ClientCurGame and not ClientCurGame:isOperateUI() then
        ClientCurGame:setOperateUI(true)
      end
    end
  elseif param.msgStr == "finish task4" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl and ctrl:getStep() == 4 then
      ctrl:showType({
        type = 2,
        index = 4,
        finish = true
      })
      if ClientCurGame and not ClientCurGame:isOperateUI() then
        ClientCurGame:setOperateUI(true)
      end
      standReportEvent("3801", "NEWPLAYER_MAP_TASKFOUR", "Finished", "view")
      setkv(AccountManager:getUin() .. "_finishNewGuide", 1)
    end
  elseif param.msgStr == "Item.Pickup" then
    if param.blockid == 200 then
      local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
      if ctrl and ctrl:getStep() == 2 then
        local num = ctrl:getTaskCondition(2)
        num = num or 0
        if num < 2 then
          num = num + 1
        end
        ctrl:setTaskCondition(2, num)
      end
    end
  elseif param.msgStr == "Player.DefeatActor" then
    if param.targetactorid == 3 then
      local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
      if ctrl and ctrl:getStep() == 3 then
        ctrl:setTaskCondition(3, 1)
      end
    end
  elseif param.msgStr == "guide1" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl.guideTb[1].show == true then
      ctrl.guideTb.index = 1
      ctrl:IncGuildTip()
    end
  elseif param.msgStr == "guide2" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl.guideTb[2].show == true then
      ctrl.guideTb.index = 2
      ctrl:IncGuildTip()
    end
  elseif param.msgStr == "guide3" then
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl.guideTb[3].show == true then
      ctrl.guideTb.index = 3
      ctrl:IncGuildTip(param)
    end
  end
end)
local HeadNameSignatureOpenTime = os.time({
  year = 2021,
  month = 7,
  day = 11,
  hour = 0,
  min = 0,
  sec = 0
})

function checkModifyHeadNameSignatureOpened()
  if get_game_env() == 1 then
    return true
  end
  if AccountManager:getSvrTime() >= HeadNameSignatureOpenTime then
    return true
  end
  ShowGameTips(GetS(100264))
  return false
end

local teamupRunTimes = 0

function RunTeamupFun(fromMainStageEnter)
  teamupRunTimes = teamupRunTimes + 1
  local teamupCurTimes = teamupRunTimes
  local fisrtCheckState = false
  local bRun = false
  local lastTimeInGame = fromMainStageEnter
  
  local function fun()
    bRun = true
    local cacheUin
    threadpool:work(function()
      while true do
        if teamupCurTimes ~= teamupRunTimes then
          break
        end
        local teamupSer = GetInst("TeamupService")
        
        local function showOrHide()
          if teamupSer:IsInTeam(AccountManager:getUin()) then
            if GetInst("MiniUIManager"):IsShown("TeamupMain") then
              if IsUIFrameShown("PlayerExhibitionCenter") then
                GetInst("MiniUIManager"):AddPackage({
                  "miniui/miniworld/common",
                  "miniui/miniworld/Teamup"
                })
                GetInst("MiniUIManager"):OpenUI("TeamupMin", "miniui/miniworld/Teamup", "TeamupMinAutoGen", {disableOperateUI = true})
              else
                GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
              end
            elseif IsUIFrameShown("LoadingFrame") or ClientCurGame and ClientCurGame:isInGame() and not RoomInteractiveData:IsSocialHallRoom() then
              lastTimeInGame = true
              GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
            elseif ClientCurGame and ClientCurGame:isInGame() and RoomInteractiveData:IsSocialHallRoom() then
              if IsShowTakePhotoMode() then
                GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
              else
                local actTeamInf = GetInst("ActTeamupInterface")
                if not actTeamInf or not actTeamInf:IsTeamupUIShow() then
                  GetInst("MiniUIManager"):AddPackage({
                    "miniui/miniworld/common",
                    "miniui/miniworld/Teamup"
                  })
                  GetInst("MiniUIManager"):OpenUI("TeamupMin", "miniui/miniworld/Teamup", "TeamupMinAutoGen", {disableOperateUI = true})
                end
              end
            elseif lastTimeInGame then
              lastTimeInGame = false
              local actTeamInf = GetInst("ActTeamupInterface")
              if actTeamInf and actTeamInf:IsInActTeam() then
                teamDetail = teamDetail or teamupSer:GetTeamupData()
                actTeamInf:OpenTeamupUI(teamDetail)
              else
                teamupSer:OpenTeamupFrame()
              end
            else
              local actTeamInf = GetInst("ActTeamupInterface")
              if not actTeamInf or not actTeamInf:IsTeamupUIShow() then
                GetInst("MiniUIManager"):AddPackage({
                  "miniui/miniworld/common",
                  "miniui/miniworld/Teamup"
                })
                GetInst("MiniUIManager"):OpenUI("TeamupMin", "miniui/miniworld/Teamup", "TeamupMinAutoGen", {disableOperateUI = true})
              end
            end
          else
            GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
            if GetInst("MiniUIManager"):IsShown("TeamupMain") then
              GetInst("MiniUIManager"):CloseUI("TeamupMainAutoGen")
              if not ClientCurGame or not ClientCurGame:isInGame() then
                GetInst("TeamupPreSetService"):openTeamupPreSet()
              end
            end
          end
        end
        
        if GetMyUin() > 0 then
          if not fisrtCheckState or cacheUin ~= GetMyUin() then
            fisrtCheckState = true
            cacheUin = GetMyUin()
            if teamupSer:IsInTeam(AccountManager:getUin()) then
              showOrHide()
            end
            teamupSer:reqTeamDetail(function(bOk, ret)
              showOrHide()
              teamupSer:starTeamPing()
            end, true)
          else
            showOrHide()
          end
        end
        threadpool:wait("teamup.checkMinBtn", 5)
      end
    end)
  end
  
  print(" ************* teamupRunTimes = " .. teamupRunTimes)
  if ns_version.team then
    local version_base_ = GetClientInfo():clientVersionFromStr(ns_version.team.version_min)
    local version_now_ = GetClientInfo():GetClientVersion()
    if version_base_ <= version_now_ then
      if ns_version.team.open == 1 then
        fun()
      else
        local myUin = AccountManager:getUin()
        local bFind = false
        if ns_version.team.uin_list then
          local uin_list = utils.split(ns_version.team.uin_list, ",")
          for _, uin in ipairs(uin_list) do
            if tonumber(uin) == myUin then
              fun()
              break
            end
          end
        end
      end
    end
  end
  if not bRun then
  end
end

function g_AddTeamupRunTimes()
  teamupRunTimes = teamupRunTimes + 1
end

function IsRunTeamupFun()
  if ns_version.team then
    local version_base_ = GetClientInfo():clientVersionFromStr(ns_version.team.version_min)
    local version_now_ = GetClientInfo():GetClientVersion()
    if version_base_ <= version_now_ then
      if ns_version.team.open == 1 then
        return true
      else
        local myUin = AccountManager:getUin()
        local bFind = false
        if ns_version.team.uin_list then
          local uin_list = utils.split(ns_version.team.uin_list, ",")
          for _, uin in ipairs(uin_list) do
            if tonumber(uin) == myUin then
              return true
            end
          end
        end
      end
    end
  end
end

function DoRealNameAuthWithCheck(realNameAuthFunc)
  if realNameAuthFunc then
    local last_realname_login_time = getkv("last_realname_login_time")
    local current_time = AccountManager:getSvrTime()
    if not last_realname_login_time or current_time > last_realname_login_time + 172800 then
      setkv("last_realname_login_time", current_time)
      realNameAuthFunc()
    end
  end
end

function SafeCallMethod(func, ...)
  if "function" == type(func) then
    func(...)
  end
end

function SafeCallTabMebFuncByKey(tb, key, ...)
  if "table" == type(tb) and "string" == type(key) then
    SafeCallMethod(tb[key])
  end
end

function checkRealNameAuthSwitch()
  if AccountManager.get_antiaddiction_def then
    local def = AccountManager:get_antiaddiction_def()
    if def and type(def) == "table" then
      if def.Auth then
        return def.Auth > 0
      else
        return true
      end
    end
  end
  return true
end

function SetExitReason(reason)
  exit_reason = reason
end

function OnGetSnapShot()
  if not ClientCurGame or ClientCurGame:isInGame() then
    return
  end
  if getglobal("FriendChatFrameMain"):IsShown() then
    return
  end
  GetInst("UIManager"):Open("ShareSnapShot")
end

function DynamicFrameUrlAddToken(url)
  local conn = _G.container.conn
  if conn and conn.token and conn.token ~= "" then
    url = url .. "&token=" .. conn.token
  end
  return url
end

function G_GetFromMapid()
  if WorldMgr and WorldMgr.getFromWorldID then
    return WorldMgr:getFromWorldID()
  end
  return 0
end

function G_GetWorldId()
  if WorldMgr and WorldMgr.getWorldId then
    return WorldMgr:getWorldId()
  end
  return 0
end

function G_GetStandardCidByCurrCid(currCid)
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return currCid
  end
  if WorldMgr and WorldMgr.getFromWorldID then
    local currowid = WorldMgr:getWorldId()
    local fromowid = WorldMgr:getFromWorldID()
    if currowid ~= fromowid and tostring(currCid) == tostring(currowid) then
      return tostring(fromowid)
    end
  end
  return currCid
end

function G_GetGameStandReportDataA()
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return {}
  end
  local ret = {}
  local isok = pcall(function()
    if WorldMgr then
      local cid = "0"
      local standby1 = ""
      pcall(function()
        cid = tostring(WorldMgr:getFromWorldID())
      end)
      local stanby1_1 = "0"
      local stanby1_2 = "0"
      local stanby1_3 = "0"
      pcall(function()
        stanby1_1 = WorldMgr:getRealOwnerUin() == AccountManager:getUin() and "1" or "2"
      end)
      if AccountManager:getMultiPlayer() == 0 then
        stanby1_2 = "1"
      elseif IsArchiveMapCollaborationMode() then
        stanby1_2 = "3"
      else
        stanby1_2 = "2"
      end
      pcall(function()
        stanby1_3 = tostring(WorldMgr:getGameMode())
      end)
      standby1 = stanby1_1 .. stanby1_2 .. stanby1_3
      standby3 = G_GetCurWorldRptDev()
      ret = {
        cid = cid,
        standby1 = standby1,
        standby3 = standby3
      }
    end
  end)
  if not isok then
    print("G_GetGameStandReportDataA pcall failed")
  end
  return ret
end

function IsEnableNewLogin()
  return LoginManager and LoginManager:GetSwitch()
end

function IsEnableNewBindLogin()
  return IsEnableNewLogin() and LoginSwitchCfg:GetThirdChannelBindSwitch() and LoginSwitchCfg:GetThirdChannelBindLoginSwitch()
end

function g_ASLog(...)
  if not Android then
    return
  end
  if get_game_env() == 11 then
  elseif not GetClientInfo():IsDevBuild() then
    return
  end
  local AsPrint = Android:Localize(Android.SITUATION.JAVA2LUA)
  if AsPrint then
    AsPrint(...)
  end
end

function CheckNetworkErrTipsShow()
  if IsBadNetWork() then
    ShowGameTips(GetS(146))
    return true
  end
  return false
end

function IsBadNetWork()
  return false
end

LoginForceRealNameIns = {
  CheckRealNameEvent = "CheckRealNameEvent",
  CheckRealNameShowLoading = false,
  Switch = false,
  GetSwitch = function(self)
    return self.Switch
  end,
  SetSwitch = function(self, bSwitch)
    self.Switch = bSwitch or false
  end,
  PreSetAuthInfo = function(self)
    if IsForceRealNameChannel1 and IsForceRealNameChannel1() then
      if TakeForceRealNameChannelInfoForJava then
        TakeForceRealNameChannelInfoForJava(1)
      end
    elseif IsForceRealNameChannel2 and IsForceRealNameChannel2() and TakeForceRealNameChannelInfoForJava then
      TakeForceRealNameChannelInfoForJava(2)
    end
  end,
  IsCanGetAuthinfo = function(self)
    local bCan = false
    if IsForceRealNameChannel1 and IsForceRealNameChannel1() or IsForceRealNameChannel2 and IsForceRealNameChannel2() then
      bCan = true
    end
    return bCan
  end,
  CheckRealNameSuccess = function(self, bShowLoading)
    if not self:GetSwitch() then
      return
    end
    self:PreSetAuthInfo()
    self.CheckRealNameShowLoading = bShowLoading or false
    if not self:GetChannelRealNameResult() then
      self:CheckSelfRealName()
    end
  end,
  CheckSelfRealName = function(self)
    local state = AccountManager:realname_state()
    print("CheckSelfRealName state = ", state)
    if state ~= 1 then
      if IdentityNameAuthClass and IdentityNameAuthClass.SetHangUpFlag then
        IdentityNameAuthClass:SetHangUpFlag(true)
      end
      HideNoTransparentLoadLoop()
      local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(7)
      ShowIdentityNameAuthFrame(false, nil, nil, nil, nil, adsType, true)
      self:CheckRealNameHangUp()
      if self.CheckRealNameShowLoading then
        self.CheckRealNameShowLoading = false
        ShowNoTransparentLoadLoop()
      end
    end
  end,
  CheckRealNameHangUp = function(self)
    local code, ok = threadpool:wait(self.CheckRealNameEvent)
    if code == ErrorCode.OK then
      print("CheckRealNameHangUp ok")
    else
      print("CheckRealNameHangUp fail")
    end
  end,
  NotifyCheckRealNameResult = function(self, bOk)
    threadpool:notify(self.CheckRealNameEvent, bOk and ErrorCode.OK or ErrorCode.FAILED, true)
  end,
  GetChannelRealNameResult = function(self)
    local apiId = GetClientInfo():GetAppId()
    local infos = GetChannelAuthorInfo()
    local bSure = false
    if infos and next(infos) then
      bSure = true
    end
    print("GetChannelRealNameResult apiId = ", apiId)
    print("GetChannelRealNameResult infos = ", infos)
    return bSure
  end
}
_G.authInfo = {}
_G.authInfoGetMaxNum = 5
_G.authInfoCurGetNum = 0
_G.authInfoDelaySeq = 0

function SetChannelAuthorInfo(info)
  print("SetChannelAuthorInfo infos = ", info)
  _G.authInfo.info = info
end

function GetChannelAuthorInfo()
  return _G.authInfo.info or nil
end

function GetChannelAuthorInfoLimit()
  if not LoginForceRealNameIns or not LoginForceRealNameIns:IsCanGetAuthinfo() then
    return
  end
  while not GetChannelAuthorInfo() do
    if LoginForceRealNameIns then
      LoginForceRealNameIns:PreSetAuthInfo()
    end
    if _G.authInfoCurGetNum > _G.authInfoGetMaxNum then
      break
    end
  end
  return GetChannelAuthorInfo()
end

ns_business_config = {
  gift_mall = {},
  bubble_open_status = false,
  bubble_cfg = {},
  vip_open_status = false,
  vip_cfg = {},
  broadcast = {}
}
ns_mount_mall_config = {}

function WWW_file_server_business_shop_gift_callback(ret)
  if not ret then
    return
  end
  ret.welfare_gift_to_id = {}
  for _, info in pairs(ret.welfare_gift or {}) do
    ret.welfare_gift_to_id[info.id] = info
    info.must_item = {}
    local i = 1
    while true do
      local data = info["must" .. i]
      if data then
        table.insert(info.must_item, data)
      else
        break
      end
      i = i + 1
    end
    info.random_item = {}
    i = 1
    while true do
      local data = info["random" .. i]
      if data then
        for _, v in ipairs(data) do
          table.insert(info.random_item, v)
        end
      else
        break
      end
      i = i + 1
    end
    info.lucky_item = {}
    i = 1
    while true do
      local data = info["lucky" .. i]
      if data then
        for _, v in ipairs(data) do
          table.insert(info.lucky_item, v)
        end
      else
        break
      end
      i = i + 1
    end
    for i, v in ipairs(ret.welfare_gift_mall) do
      if v.giftid == info.id then
        v.detail = info
      end
    end
  end
  ns_business_config.gift_mall = ret
  if ret and ret.welfare_mount_mall then
    ns_mount_mall_config = ret.welfare_mount_mall
  end
end

function WWW_file_business_config_callback(ret)
  if type(ret) == "table" and next(ret) then
    ret.VipCardBuy_id = {}
    for k, v in pairs(ret.VipCardBuy or {}) do
      ret.VipCardBuy_id[v.store_id] = v
    end
    ns_business_config.vip_cfg = ret
    ns_business_config.vip_open_status = true
    GetInst("MembersSysMgr"):Init()
    ns_business_config.webItems = ret.webItems
  end
end

function WWW_file_business_def_callback(ret)
  if type(ret) == "table" and next(ret) then
    ns_data.business_def = ret
  end
end

function WWW_file_ugc_config_callback(ret)
  UGCGetInst("UGCRemoteConfig"):SetConfigFromCDN(ret)
end

function WWW_file_business_vip_config_callback(ret)
  if type(ret) == "table" and next(ret) then
    ns_business_config.vip_cfg = ret
    GetInst("MembersSysMgr"):Init()
  end
end

function IsForceRealNameChannel1()
  local apiId = GetClientInfo():GetAppId()
  return apiId == 13 or apiId == 36 or apiId == 2 or apiId == 31
end

function TakeForceRealNameChannelInfoForJava(index)
  print("TakeForceRealNameChannelInfoForJava authInfoCurGetNum", _G.authInfoCurGetNum)
  print("TakeForceRealNameChannelInfoForJava authInfoGetMaxNum", _G.authInfoGetMaxNum)
  print("TakeForceRealNameChannelInfoForJava authInfoDelaySeq", _G.authInfoDelaySeq)
  if _G.authInfoDelaySeq > 0 then
    return
  end
  if _G.authInfoCurGetNum >= _G.authInfoGetMaxNum then
    ShowGameTips(GetS(120174))
    _G.authInfoDelaySeq = threadpool:delay(10, function()
      _G.authInfoDelaySeq = 0
      _G.authInfoCurGetNum = 0
    end)
    return
  end
  local info
  if GetClientInfo():isAndroid() then
    info = InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("sendRealNameData"):setSignature("()Ljava/lang/String;"):build():invokeStatic():getString()
  end
  print("TakeForceRealNameChannelInfoForJava info", info)
  _G.authInfoCurGetNum = _G.authInfoCurGetNum + 1
  if info and type(info) == "string" then
    local channelInfo = JSON:decode(info)
    if channelInfo.unifiedToken then
      _G.authInfoCurGetNum = 0
      _G.authInfoDelaySeq = 0
    end
  end
  if SetChannelAuthorInfo then
    SetChannelAuthorInfo(info)
  end
end

function IsForceRealNameChannel2()
  local apiId = GetClientInfo():GetAppId()
  return apiId == 7 or apiId == 12 or apiId == 58
end

function check_item_can_load(itemDef)
  if not itemDef then
    return false
  end
  if itemDef.ID == 780 or itemDef.CopyID == 780 then
    return if_can_use_music_block()
  end
  if itemDef.ID == 1100 or itemDef.CopyID == 1100 then
    return if_can_use_cportal_block()
  end
  return true
end

function G_PostGameEvent_Lua_Custom_Event(key, data)
  if "string" == type(key) then
    local jsonTb = {leK = key, leD = data}
    local str = JSON:encode(jsonTb)
    if 2048 <= #str then
      if GetIWorldConfig():hasGameData("isasecret") or get_game_env() == 1 then
        local dgi = string.format("G_PostGameEvent_Lua_Custom_Event\230\149\176\230\141\174JsonEncode\229\144\142\232\182\133\232\191\1352048\229\173\151\232\138\130, key = %s", key)
        print(dgi)
        ShowGameTipsWithoutFilter(dgi)
      end
      return
    end
    GameEventQue:postLuaCustomEvent(str)
  end
end

function G_GameEvent_Lua_Custom_Event_Decode(data)
  if "string" == type(data) then
    local ok, json = pcall(JSON.decode, JSON, data)
    if ok and type(json) == "table" then
      return json.leK, json.leD
    end
  end
  return nil, nil
end

function OnPlayerEnter(uin)
  local ins_ = GetInst("MembersSysMgr")
  if ins_ and ins_.SetSingleMembersInfo then
    ins_:SetSingleMembersInfo(tonumber(uin))
  end
end

function G_VipNamePreFixEntrency(widget, uin, name, color, bforceColor, frefix, isAddText)
  frefix = frefix or ""
  local bVip = false
  local vipColor = {
    r = 209,
    g = 59,
    b = 59
  }
  local widgetTypeName = tolua.type(widget)
  if widgetTypeName ~= "RichText" and widgetTypeName ~= "miniui.GRichTextField" then
    if widgetTypeName == "miniui.GBasicTextField" then
      if bVip then
        widget:setText(name)
        widget:setColor(vipColor)
      end
      return name, bVip
    else
      widget:SetText(name)
      if widget.SetTextColor and color then
        widget:SetTextColor(color.r, color.g, color.b)
      end
      return name, bVip
    end
  end
  color = not bforceColor and bVip and vipColor or color
  if string.find(widgetTypeName, "miniui") then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common"
    })
    name = bVip and "<img src='ui://c_OrderSwitch/icon'>" .. name or name
    name = frefix .. name
  else
    name = bVip and "#A401" .. name or name
    name = frefix .. name
  end
  xpcall(function()
    if string.find(widgetTypeName, "miniui") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_OrderSwitch"
      })
      widget:setText(name)
      widget:setColor(color)
    elseif not isAddText then
      widget:SetText(name, color.r, color.g, color.b)
    else
      widget:AddText(name, color.r, color.g, color.b)
    end
  end, function()
  end)
  return name, bVip
end

_G.g_callJavaChannelLoginStatusTime = 0
_G.g_callJavaChannelLoginStatusMax = 10
_G.g_callJavaChannelLoginStatusDelayId = 0

function CallJavaChannelLoginStatus()
  if _G.g_callJavaChannelLoginStatusDelayId > 0 then
    return
  end
  _G.g_callJavaChannelLoginStatusDelayId = threadpool:delay(1, function()
    _G.g_callJavaChannelLoginStatusDelayId = 0
  end)
  local isChannelLogined = true
  if GetClientInfo():isPC() or GetClientInfo():isApple() then
  else
    if GetClientInfo():isAndroid() then
      local code = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("isChannelLoginSuccess"):setSignature("()I"):build():invokeStatic():getInt()
      print("CallJavaChannelLoginStatus code", code)
      isChannelLogined = code == 1
    else
    end
  end
  if not isChannelLogined then
    _G.g_callJavaChannelLoginStatusTime = _G.g_callJavaChannelLoginStatusTime + 1
    ShowNoTransparentLoadLoop()
    threadpool:work(function()
      threadpool:wait(10)
      HideNoTransparentLoadLoop()
    end)
    if _G.g_callJavaChannelLoginStatusTime >= _G.g_callJavaChannelLoginStatusMax and MessageBox then
      MessageBox(4, GetS(120179), function(btn)
        if btn == "center" then
          GetClientApp():GameExit()
        end
      end)
    end
  else
    _G.g_callJavaChannelLoginStatusTime = 0
    _G.g_callJavaChannelLoginStatusDelayId = 0
  end
  print("CallJavaChannelLoginStatus isChannelLogined", isChannelLogined)
  return isChannelLogined
end

function SetLoginChannelInfo()
  print("SetLoginChannelInfo")
  _G.authInfoCurGetNum = 0
  _G.authInfoDelaySeq = 0
  if SetChannelAuthorInfo then
    SetChannelAuthorInfo(nil)
  end
  if LoginSwitchCfg and LoginSwitchCfg:IsPcGoChannelBind() then
    local info = {
      mac = "A8:9C:ED:AB:0F:F6",
      userId = "56916004664016896",
      model = "MI 9",
      unifiedToken = "eyJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjo1NjkxNjAwNDY2NDAxNjg5NiwibWVyZ2VfY2hhbm5lbF9pZCI6NzYwNjc1LCJ1ZGlkIjoiYWQyMmFhMDItMTRhOS0zYmQ5LTkxMDktY2M1YTlhM2E1MDM4IiwianRpIjoiODlkYjNiYTEtOTViYy00NDVlLTk0NzktYTA2YWM1ODEzMzFjIiwic3ViIjoia2V5X3N1YmplY3QiLCJpYXQiOjE2NDEzNzkyNDIsImV4cCI6MTY0NDA1NzY0Mn0.NUxRkoGsy6KMbrDH1Bti7rTwebhsN3E8CRPtF9GnNNQ",
      udid = "ad22aa02-14a9-3bd9-9109-cc5a9a3a5038",
      channel_age = "29",
      imei = "c32bfba25a934017",
      channel_isRealName = "1"
    }
    if SetChannelAuthorInfo then
      SetChannelAuthorInfo(JSON:encode(info))
    end
  elseif GetChannelAuthorInfoLimit then
    GetChannelAuthorInfoLimit()
  end
end

_G.g_channelLoginResultFlag = 0
_G.g_channelLoginResultWorking = false

function JuHeLoginEventCallback(type)
  print("JuHeLoginEventCallback type", type)
  _G.g_channelLoginResultFlag = type or 3
  if _G.g_channelLoginResultWorking then
    print("JuHeLoginEventCallback working , please waitting")
    return
  end
  _G.g_channelLoginResultWorking = threadpool:work(function()
    while not (LoginManager and LoginSwitchCfg) or not LoginSwitchCfg:GetGoLoaded() do
      threadpool:wait(0)
    end
    ShowNoTransparentLoadLoop()
    local result = _G.g_channelLoginResultFlag
    if result == 1 or result == 2 then
      if SetLoginChannelInfo then
        SetLoginChannelInfo()
      end
    elseif result == 4 then
    end
    if LoginSwitchCfg:GetThirdChannelBindSwitch() then
      LoginManager:ChannelLoginCallback(result)
      if AccountManager:isLogin() then
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_CHANNEL_BIND_UI_SHOW, {
          event = LoginChannelBindMgr.EVENT_DLG_BACK_LOGIN_VIEW
        })
      end
    else
      HideNoTransparentLoadLoop()
    end
    _G.g_channelLoginResultWorking = false
  end)
end

function if_can_use_new_comment_system()
  if ns_version and ns_version.commentConfig and ns_version.commentConfig.feedback_channel then
    return check_apiid_ver_conditions(ns_version.commentConfig.feedback_channel)
  end
  return false
end

function NewCommentSystemInputMaxLength()
  if ns_version and ns_version.commentConfig and ns_version.commentConfig.max_length then
    return ns_version.commentConfig.max_length
  end
  return 300
end

function NewCommentSystemInputMinLength()
  if ns_version and ns_version.commentConfig and ns_version.commentConfig.min_length then
    return ns_version.commentConfig.min_length
  end
  return 2
end

function GetTextByID(stringID, defaultText)
  if not stringID or type(stringID) ~= "number" then
    return defaultText or ""
  end
  local retStr = GetS(stringID)
  retStr = retStr ~= "" and retStr or defaultText
  return retStr or ""
end

function ClientStandReportEvent(sID, cID, oID, event, eventStr)
  if type(eventStr) == "string" then
    if string.find(eventStr, "'") then
      eventStr = string.gsub(eventStr, "'", "\"")
    end
    local ok, eventTb = pcall(JSON.decode, JSON, eventStr)
    print("ClientStandReportEvent ok,eventTb", ok, eventTb)
    if ok then
      standReportEvent(sID, cID, oID, event, eventTb)
    end
  end
end

luaoc = (function()
  local luaoc = {}
  if GetClientInfo():isApple() and LuaObjcBridge and LuaObjcBridge.callStaticMethod then
    function luaoc.callStaticMethod(className, methodName, args)
      local ok, ret = LuaObjcBridge.callStaticMethod(className, methodName, args)
      
      if not ok then
        local msg = string.format("luaoc.callStaticMethod(\"%s\", \"%s\", \"%s\") - error: [%s] ", className, methodName, tostring(args), tostring(ret))
        if ret == -1 then
          print(msg .. "INVALID PARAMETERS")
        elseif ret == -2 then
          print(msg .. "CLASS NOT FOUND")
        elseif ret == -3 then
          print(msg .. "METHOD NOT FOUND")
        elseif ret == -4 then
          print(msg .. "EXCEPTION OCCURRED")
        elseif ret == -5 then
          print(msg .. "INVALID METHOD SIGNATURE")
        else
          print(msg .. "UNKNOWN")
        end
      end
      return ok, ret
    end
  else
    function luaoc.callStaticMethod(className, methodName, args)
      print("warning: LuaObjcBridge.callStaticMethod not defined")
      
      return false
    end
  end
  return luaoc
end)()

function utf8filter(str)
  if not str or str == "" or type(str) ~= "string" then
    return ""
  end
  local ret
  local first = 1
  local last = first - 1
  local wbytes = 0
  for i = 1, string.len(str) do
    local c = string.byte(string.sub(str, i, i))
    if wbytes == 0 then
      if c <= 127 then
        wbytes = 1
      elseif c <= 223 and 192 <= c then
        wbytes = 2
      elseif c <= 239 and 224 <= c then
        wbytes = 3
      elseif c <= 247 and 240 <= c then
        wbytes = 4
      elseif c <= 251 and 248 <= c then
        wbytes = 5
      elseif c <= 253 and 252 <= c then
        wbytes = 6
      end
      if wbytes == 0 then
        ret = (ret or "") .. string.sub(str, first, i - 1)
        first = i + 1
        last = first - 1
      elseif wbytes == 1 then
        wbytes = 0
        last = i
      elseif 1 < wbytes then
        wbytes = wbytes - 1
        last = i - 1
      end
    elseif c <= 191 and 128 <= c then
      wbytes = wbytes - 1
      if wbytes == 0 then
        last = i
      end
    else
      ret = (ret or "") .. string.sub(str, first, last)
      first = i + 1
      last = first - 1
      wbytes = 0
    end
  end
  if ret or 0 < wbytes then
    ret = (ret or "") .. string.sub(str, first, last)
  end
  return ret or str
end

function safe_handler(obj, method)
  if obj and method then
    return function(...)
      return method(obj, ...)
    end
  else
    return function()
    end
  end
end

function BattlePassEventReportB(str)
  if str == "killsnakegod" and MiniBaseManager:isMiniBaseGame() then
    MiniBaseManager:groupRentAdventureDefeatBoss("\231\190\189\232\155\135\231\165\158")
  end
end

function converRGB2Hex(color)
  local str = ""
  if string.len(string.sub(string.format("%#x", color.r), 3)) == 1 then
    str = str .. "0" .. string.sub(string.format("%#x", color.r), 3)
  else
    str = str .. string.sub(string.format("%#x", color.r), 3)
  end
  if string.len(string.sub(string.format("%#x", color.g), 3)) == 1 then
    str = str .. "0" .. string.sub(string.format("%#x", color.g), 3)
  else
    str = str .. string.sub(string.format("%#x", color.g), 3)
  end
  if string.len(string.sub(string.format("%#x", color.b), 3)) == 1 then
    str = str .. "0" .. string.sub(string.format("%#x", color.b), 3)
  else
    str = str .. string.sub(string.format("%#x", color.b), 3)
  end
  return str
end

function if_can_use_archive_auto_upate()
  if ns_version and ns_version.archive_update then
    return check_apiid_ver_conditions(ns_version.archive_update)
  end
  return false
end

function get_archive_update_time()
  if ns_version and ns_version.archive_update then
    return ns_version.archive_update.update_time or 300
  end
  return 300
end

function EnableSetColor()
  if CurWorld and CurMainPlayer then
    local itemId = CurMainPlayer:getCurToolID()
    if itemId == ITEM_COLORED_GUN or itemId == ITEM_COLORED_EGG or itemId == ITEM_COLORED_EGG_SMALL or IsDyeableBlockLua(itemId) then
      local curOpId = 0
      local val, val2 = 0, 0
      curOpId, val = CurWorld:getRuleOptionID(33, curOpId, val)
      curOpId, val2 = CurWorld:getRuleOptionID(12, curOpId, val2)
      if not CurWorld:isGameMakerRunMode() or val == 0 or val2 == 0 then
        return true
      end
    end
  end
  return false
end

function CallJavaChannelCrashInfo()
  local session_id = get_session_id() or ""
  local scene_id = get_scene_id() or ""
  local game_session_id = ""
  local worldId = ""
  if ClientCurGame and ClientCurGame:isInGame() then
    worldId = WorldMgr and WorldMgr:getWorldId() or ""
    game_session_id = get_game_session_id() or ""
  end
  threadpool:work(function()
    if GetClientInfo():isAndroid() then
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("setGameEventData"):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):addString(tostring(session_id)):addString(tostring(game_session_id)):addString(tostring(scene_id)):addString(tostring(worldId)):build():invokeStatic()
    end
  end)
end

function VideoSetFailed()
  GetInst("UIManager"):Open("ResourceCenterUploadFailed", {})
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterUploadFailed")
  if ctrl then
    ctrl:ShowPlayVideoFailTip()
    GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.show_network_error_event)
  end
end

function GetReportOnlineTime()
  return ns_data.ReportOnlineTime or 600
end

function GetHostAntiSetting()
  return table2json(ns_data.cloud_server_cfg and ns_data.cloud_server_cfg.anti_setting or {})
end

function copyAvatarPkgFile()
  print("copyAvatarPkgFile start11111 ")
  local writeFilePath = "data/http/productions/avatarPart.zip"
  local resFilePath = "avatar/avatarPart.zip"
  local kv_copyLocalZip = "copyAvatarLocalZip"
  local kv_lastCopyLocalZip_md5 = "lastCopyLocalZip_md5"
  local kv_lastCopyLocalZip_version = "lastCopyLocalZip_version1"
  print("copyAvatarPkgFile start22222 ")
  local isCopy = getkv(kv_copyLocalZip, "copyAvatar", 1000) or 0
  local lastCopyMd5 = getkv(kv_lastCopyLocalZip_md5, "copyAvatar", 1000) or ""
  local zipFullPath = ""
  local newMd5 = ""
  if gFunc_ToPkgFullPath then
    zipFullPath = gFunc_ToPkgFullPath(resFilePath)
    newMd5 = gFunc_getBigFileMd5(zipFullPath, false)
  end
  print("copyAvatarPkgFile zipFullPath", zipFullPath)
  local newVersion = GetClientInfo():clientVersion()
  local lastCopyVersion = getkv(kv_lastCopyLocalZip_version, "copyAvatar", 1000) or 0
  lastCopyVersion = tonumber(lastCopyVersion)
  print("copyAvatarPkgFile isCopy?", isCopy, newMd5, lastCopyMd5)
  print("copyAvatarPkgFile version?", newVersion, lastCopyVersion)
  if isCopy == 0 or type(newMd5) == "string" and newMd5 ~= "" and newMd5 ~= lastCopyMd5 or newVersion > lastCopyVersion then
    local zipPath = linkSubprojectName(nil, resFilePath)
    local succeed = gFunc_copyFileFromPkgToStdio2(zipPath, writeFilePath)
    print("copyAvatarPkgFile succeed = ", succeed)
    if succeed then
      local ret = CSOWorld:unzipFile2StdioDir(writeFilePath, "data/http/productions")
      print("copyAvatarPkgFile ret = ", tostring(ret))
      if ret == 0 then
        setkv(kv_copyLocalZip, 1, "copyAvatar", 1000)
        setkv(kv_lastCopyLocalZip_md5, newMd5, "copyAvatar", 1000)
        print("copyAvatarPkgFile setkv newMd5", newMd5)
      end
    end
  end
  local unzipOK = getkv(kv_copyLocalZip, "copyAvatar", 1000)
  print("copyAvatarPkgFile unzipOK", unzipOK)
  if unzipOK == 1 then
    local localInfo = getkv("partResInfo", "customSkin") or {}
    if next(localInfo) == nil then
      print("copyAvatarPkgFile localInfo = nil")
      return
    end
    local num = CreateRoleAvatarCsv:getNum()
    for i = 1, num do
      local c_CreateRoleAvatarDef = CreateRoleAvatarCsv:get(i)
      if c_CreateRoleAvatarDef and c_CreateRoleAvatarDef.type == 1 then
        local avatarID = tonumber(c_CreateRoleAvatarDef.avatarID)
        local filePath = string.format("data/http/productions/1000_%d.zip", avatarID)
        local fileIs = gFunc_isStdioFileExist(filePath)
        if fileIs then
          local fileMD5 = gFunc_getSmallFileMd5(filePath)
          if not localInfo[avatarID] then
            localInfo[avatarID] = {}
          end
          localInfo[avatarID].MD5 = fileMD5
          localInfo[avatarID].Url = ""
        end
      end
    end
    print("copyAvatarPkgFile SetLocalPartResInfo localinfo", #localInfo)
    GetInst("ShopService"):SetLocalPartResInfo(localInfo)
    setkv(kv_copyLocalZip, 2, "copyAvatar", 1000)
  end
end

function linkSubprojectName(prefix, suffix)
  local path = ""
  if nil ~= prefix then
    path = prefix
  end
  if nil ~= suffix then
    path = path .. suffix
  end
  return path
end

function GetCloudServerAntiSetting()
  return table2json(ns_data.cloud_server_cfg and ns_data.cloud_server_cfg.anti_setting or {})
end

function GetCloudServerAntiSwitch()
  if not ns_data.cloud_server_cfg or not ns_data.cloud_server_cfg.anti_switch then
    return 0, 0, 0, 0
  end
  local fly = ns_data.cloud_server_cfg.anti_switch.fly or 0
  local speed = ns_data.cloud_server_cfg.anti_switch.speed or 0
  local cloud_fly = ns_data.cloud_server_cfg.anti_switch.cloud_fly or 0
  local cloud_speed = ns_data.cloud_server_cfg.anti_switch.cloud_speed or 0
  return fly, speed, cloud_fly, cloud_speed
end

function GetPatchUploadSetting()
  return table2json(ns_data.cloud_server_cfg and ns_data.cloud_server_cfg.patch_upload_setting or {})
end

function OnPlatformStandReportEvent(sceneId, columnId, componentId, eventCode, standby1, standby2, standby3)
  print("OnPlatformStandReportEvent", sceneId, columnId, componentId, eventCode, standby1, standby2, standby3)
  standReportEvent(sceneId, columnId, componentId, eventCode, {
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  })
end

function WWW_file_cloud_server_callback(ret)
  WWWConfigLoaded.cloud_server = true
  if type(ret) == "table" then
    if ret.anti_setting then
      ns_data.cloud_server_cfg.anti_setting = ret.anti_setting
    end
    if _G.IsServerBuild then
      ServerGMUin = ret.server_gm or {}
    elseif ret.grey_exchange then
      local apiid = LuaInterface:getApiId()
      local curVer = GetClientInfo():clientVersion()
      for i, v in ipairs(ret.grey_exchange) do
        local nv = GetClientInfo():clientVersionFromStr(v.ver)
        if apiid == v.apiid and nv == curVer then
          ns_data.grey_verison = GetClientInfo():clientVersionFromStr(v.greyver)
          break
        end
      end
    end
    ns_data.use_mod_download_cache = ret.use_mod_cache
    ns_data.ReportOnlineTime = ret.report_online_time
    if ret.patch_upload_setting then
      ns_data.cloud_server_cfg.patch_upload_setting = ret.patch_upload_setting
    end
  end
end

function WWW_file_cloud_server()
  local file_name_, download_ = getLuaConfigFileInfo("cloud_server")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.cloud_server, WWW_file_cloud_server_callback, "cdn")
end

function WWW_file_role_skill_config_callback(ret)
  if ret and type(ret) == "table" then
    ns_role_skill_config = ret
    RoleSkin_Helper:OrganizeRoleSkinData()
    Genius_Helper:OrganizeRoleSkillConfigData()
    local ok, jsonStr = pcall(JSON.encode, JSON, ns_role_skill_config.RoleSkin)
    if ok then
      setkv("RoleSkinTabJson", jsonStr)
    end
    SandboxLua.eventDispatcher:Emit(nil, "RoleSkillConfigCallback", MNSandbox.SandboxContext())
  end
end

function WWW_file_role_skill_config()
  local file_name_, download_ = getLuaConfigFileInfo("role_skill_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.role_skill_config, WWW_file_role_skill_config_callback, "cdn")
end

function GShowNewPolicyFrame()
  if not ns_version or not ns_version.new_policy then
    local url1 = ClientUrl:GetUrlString("HttpMini1", "index.php/licenseAgreement")
    local url2 = ClientUrl:GetUrlString("HttpMini1", "index.php/privacyPolicy")
    local url3 = ClientUrl:GetUrlString("HttpsMini1", "children.html")
    ns_version = ns_version or {}
    ns_version.new_policy = ns_version.new_policy or {
      apiids_no = "0",
      new_ui_tab = {
        policyText = GetS(1113001),
        policyText2 = GetS(1113007),
        urlList = {
          url1,
          url2,
          url3
        }
      },
      old_ui_tab = {
        policyText = GetS(1113002),
        urlList = {
          url1,
          url2,
          url3
        }
      }
    }
  end
  if check_apiid_ver_conditions(ns_version.new_policy, true) then
    return true
  end
  return false
end

function GetNewPolicyJumpURLOld(idx)
  if (not ns_version or not ns_version.new_policy) and GShowNewPolicyFrame then
    GShowNewPolicyFrame()
  end
  return ns_version.new_policy.old_ui_tab.urlList[idx] or ns_version.new_policy.old_ui_tab.urlList[1]
end

function GetNewPolicyJumpURL(idx)
  if (not ns_version or not ns_version.new_policy) and GShowNewPolicyFrame then
    GShowNewPolicyFrame()
  end
  if idx == 0 then
    return ""
  end
  return ns_version.new_policy.new_ui_tab.urlList[idx] or ns_version.new_policy.new_ui_tab.urlList[1]
end

function CheckPlayerNickName(nickNames)
  local tableName = CJson.decode(nickNames)
  local uins = {}
  for uin, name in pairs(tableName) do
    table.insert(uins, uin)
  end
  local uinlist = table.concat(uins, ",")
  local url = ""
  if ns_SRR and ns_SRR.cloud_mode == 1 then
    url = g_http_root_map .. "miniw/profile/?cmd=getProfileBatch&json=1&op_uin_list=" .. uinlist .. "&" .. getServerToken("getProfileBatch")
  else
    url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&json=1&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(true)
  end
  
  local function callback(ret)
    ret = CJson.decode(ret)
    if CheckHttpRpcRet(ret) == false then
      return
    end
    local errNames = {}
    for i, val in ipairs(ret) do
      local uin = tostring(val.uin)
      local profile = val.profile
      if profile and profile.RoleInfo and profile.RoleInfo.NickName ~= tableName[uin] then
        table.insert(errNames, {
          val.uin,
          profile.RoleInfo.NickName
        })
      end
    end
    if ClientCurGame then
      local strRet = CJson.encode(errNames)
      ClientCurGame:broadCorrectNickName(strRet)
    end
  end
  
  if ns_SRR and ns_SRR.cloud_mode == 1 then
    ns_http.func.rpc_string_raw(url, callback, {}, 0)
  else
    ns_http.func.rpc_string(url, callback, nil, nil, true)
  end
end

function getSkinVoiceDeltaTime()
  if ns_shop_config2 and ns_shop_config2.skinVoiceDeltaTime then
    return ns_shop_config2.skinVoiceDeltaTime
  end
  return 15
end

function VideoPlayEnd(videoType)
  if videoType == 0 then
    if GetInst("MiniUIManager"):GetCtrl("activity_douluo_subscribe") then
      GetInst("MiniUIManager"):GetCtrl("activity_douluo_subscribe"):VideoPlayFinshCallBack(videoType)
    end
    if GetInst("MiniUIManager"):GetCtrl("activity_douluo_video") then
      GetInst("MiniUIManager"):GetCtrl("activity_douluo_video"):VideoPlayFinshCallBack(videoType)
    end
    local MiniUILoginHomeMain = GetInst("MiniUIManager"):GetUI("MiniUILoginHomeMain")
    if MiniUILoginHomeMain and MiniUILoginHomeMain.ShowBtn then
      MiniUILoginHomeMain:ShowBtn()
    end
    if GetInst("MiniUIManager"):IsShown("GuidenMainAutoGen") then
      GetInst("MiniUIManager"):GetCtrl("GuidenMain"):VideoPlayFinshCallBack()
    end
  end
end

function checkSafetyCustomSkinEdit()
  local config = ns_version and ns_version.safetyCustomSkinEditRef or nil
  return check_apiid_ver_conditions(config, true)
end

function checkSafetyModifyRef()
  local config = ns_version and ns_version.safetyModifyRef or nil
  return check_apiid_ver_conditions(config, true)
end

function checkSafetyIMGroupRef()
  local config = ns_version and ns_version.safetyIMGroupRef or nil
  return check_apiid_ver_conditions(config, true)
end

function checkSafetyIMRoomRef()
  local config = ns_version and ns_version.safetyIMRoomRef or nil
  return check_apiid_ver_conditions(config, true)
end

G_globalTagInfo = nil

function saveGlobalTagInfo(tag)
  G_globalTagInfo = tag
end

function clearGlobalTagInfo()
  G_globalTagInfo = nil
end

function checkJumpTagMaps()
  if G_globalTagInfo then
    GetInst("MapBindTagsInterface"):AsyncOpenTagMapsUI(G_globalTagInfo)
  end
end

function callGlobalFuncByName(globalTbName, funcName, ...)
  if funcName then
    local tb = globalTbName == nil and _G or _G[globalTbName]
    local fn = tb and tb[funcName]
    if fn then
      return true, fn(...)
    end
  end
end

function desertGoosipIcon(groupID, numid)
  local list = LuaConstants.desertVillagerGossip
  for i, value1 in pairs(list) do
    if i == "group" .. groupID then
      return value1[numid].path, value1[numid].name
    end
  end
  return ""
end

function fishingGoosipIcon(groupID, numid)
  local list = LuaConstants.fishingVillagerGossip
  for i, value1 in pairs(list) do
    if i == "group" .. groupID then
      return value1[numid].path, value1[numid].name
    end
  end
  return ""
end

function userTaskReportedGlobal(uin, type, id1, id2, id3)
  if not CurWorld then
    return
  end
  if isAbroadEvn() then
    if uin == -1 then
      if GetInst("UserTaskTriggerManager") then
        GetInst("UserTaskTriggerManager"):TriggerUserTask(type, id1, id2, id3)
      end
    elseif ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() and not CurWorld:isRemoteMode() and AccountManager:getUin() == uin then
      if GetInst("UserTaskTriggerManager") then
        GetInst("UserTaskTriggerManager"):TriggerUserTask(type, id1, id2, id3)
      end
    else
      local content = {}
      content.type = type
      content.id1 = id1
      content.id2 = id2
      content.id3 = id3
      SandboxLuaMsg.sendToClient(uin, SANDBOX_LUAMSG_NAME.Survive.PLAYER_REPORT_TASK, content)
    end
  end
end

function userTaskReportGetWorldParam()
  if not CurWorld then
    return
  end
  local worldDesc = AccountManager:findWorldDesc(WorldMgr:getWorldId())
  local serMapInfo
  if not worldDesc then
    serMapInfo = mapservice.mapInfoCache[WorldMgr:getWorldId()]
  end
  local trueId, worldtype, realOwner, label
  local multiPlayer = false
  if AccountManager:getMultiPlayer() > 0 or ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    multiPlayer = true
  end
  if worldDesc then
    if worldDesc.fromowid and worldDesc.fromowid ~= 0 then
      trueId = worldDesc.fromowid
    else
      trueId = worldDesc.worldid
    end
    worldtype = worldDesc.worldtype
    realOwner = worldDesc.realowneruin
    label = worldDesc.gameLabel
  elseif serMapInfo then
    worldtype = serMapInfo.worldtype
    trueId = serMapInfo.owid
    realOwner = serMapInfo.author_uin
    label = serMapInfo.label
  else
    worldtype = WorldMgr:getGameMode()
    trueId = WorldMgr:getFromWorldID()
    realOwner = WorldMgr:getRealOwnerUin()
    label = 0
  end
  return trueId, realOwner, worldtype, label, multiPlayer, true
end

function userTaskReportGetWorldParam2(reportWorldParam, luaTable)
  if not CurWorld then
    return
  end
  local worldId = WorldMgr:getWorldId()
  local worldDesc = AccountManager:findWorldDesc(worldId)
  local serMapInfo
  if not worldDesc then
    serMapInfo = mapservice.mapInfoCache[worldId]
  end
  local trueId, worldtype, realOwner, label
  local multiPlayer = false
  if AccountManager:getMultiPlayer() > 0 or ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    multiPlayer = true
  end
  if worldDesc then
    if worldDesc.fromowid and worldDesc.fromowid ~= 0 then
      trueId = worldDesc.fromowid
    else
      trueId = worldDesc.worldid
    end
    worldtype = worldDesc.worldtype
    realOwner = worldDesc.realowneruin
    label = worldDesc.gameLabel
  elseif serMapInfo then
    worldtype = serMapInfo.worldtype
    trueId = serMapInfo.owid
    realOwner = serMapInfo.author_uin
    label = serMapInfo.label
  else
    worldtype = WorldMgr:getGameMode()
    trueId = WorldMgr:getFromWorldID()
    realOwner = WorldMgr:getRealOwnerUin()
    label = 0
  end
  local develop = GetInst("ReportGameDataManager"):GetCurWorldRptDev(worldId)
  local createOrJoin = GetInst("ReportGameDataManager"):GetGameLoadType()
  local netType = GetInst("ReportGameDataManager"):GetGameNetType()
  if netType == nil then
    if AccountManager:getMultiPlayer() == 0 then
      netType = "1"
    elseif IsArchiveMapCollaborationMode() then
      netType = "3"
    else
      netType = "2"
    end
  end
  local roomType = 0
  if GetInst("ReportGameDataManager"):GetRoomType() ~= nil then
    roomType = GetInst("ReportGameDataManager"):GetRoomType()
  else
    if GetClientInfo():isMobile() then
      roomType = 2
    end
    if GetClientInfo():isPC() then
      roomType = 3
    end
  end
  local mapState = GetInst("ReportGameDataManager"):GetMapState(worldId)
  local mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwn()
  if mapOwn == nil then
    mapOwn = GetInst("ReportGameDataManager"):GetGameOwn().mapOwn
  end
  local room_id = 0
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld and AccountManager:getMultiPlayer() > 0 and ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    room_id = GetGameInfo():GetCurrentRentRoomId()
  end
  local ctype = 0
  if createOrJoin == 1 then
    if 99995428585472 <= worldId and worldId <= 99999723552768 then
      ctype = 2
    else
      ctype = 1
    end
  elseif createOrJoin == 2 then
    if 99995428585472 <= worldId and worldId <= 99999723552768 then
      ctype = 2
    else
      ctype = 1
    end
  end
  if luaTable then
    luaTable.worldid = worldId
    luaTable.tureWorldId = trueId
    luaTable.ownerUin = realOwner
    luaTable.worldType = worldtype
    luaTable.label = label
    luaTable.netType = netType
    luaTable.roomType = roomType
    luaTable.mapState = mapState
    luaTable.mapOwn = mapOwn
    luaTable.createOrJoin = createOrJoin
    luaTable.room_id = room_id
    luaTable.ctype = ctype
    luaTable.develop = develop
  end
  if reportWorldParam then
    reportWorldParam.worldid = worldId
    reportWorldParam.tureWorldId = trueId
    reportWorldParam.ownerUin = realOwner
    reportWorldParam.worldType = worldtype
    reportWorldParam.label = label
    reportWorldParam.netType = netType
    reportWorldParam.roomType = roomType
    reportWorldParam.mapState = mapState
    reportWorldParam.mapOwn = mapOwn
    reportWorldParam.createOrJoin = createOrJoin
    reportWorldParam.room_id = room_id
    reportWorldParam.ctype = ctype
    reportWorldParam.develop = develop
  end
  local standby1 = develop .. "#" .. createOrJoin .. "#" .. netType .. "#" .. roomType
  local standby2 = worldtype .. "#" .. mapState .. "#" .. mapOwn
  local standby3 = room_id
  return true, standby1, standby2, standby3
end

g_overseaCreateRoomPathType = 1

function GetCreateRoomPathType()
  return g_overseaCreateRoomPathType
end

EAPIID_TYPE = {
  APPLE = 346,
  OW = 303,
  GOOGLE = 310,
  PC = 999
}

function desertGoosipIcon(groupID, numid)
  local list = LuaConstants.desertVillagerGossip
  for i, value1 in pairs(list) do
    if i == "group" .. groupID then
      return value1[numid].path, value1[numid].name
    end
  end
  return ""
end

function newStatisticToWorld(eventId, compId, event, biomeType, standByTime)
  local param = {}
  local isSuccess, s1, s2, s3 = userTaskReportGetWorldParam2(nil, param)
  if isSuccess and (param.worldType == 0 or param.worldType == 2 or param.worldType == 6) then
    local result = {
      standby1 = s1,
      standby2 = s2,
      standby3 = s3,
      standby4 = biomeType,
      game_session_id = get_game_session_id(),
      ctype = param.ctype,
      cid = param.worldid
    }
    if standByTime then
      result.standby5 = tonumber(standByTime)
    end
    standReportEvent(eventId, "MINI_MAP_LANDFORMS_CONTAINER", compId, event, result)
  end
end

function staticReportPlayerDie(biome, buffid, bufflv)
  if CurWorld and ClientCurGame:isInGame() and CurWorld:isSurviveMode() then
    local param = {}
    local isSuccesss, s1, s2, s3 = userTaskReportGetWorldParam2(nil, param)
    if isSuccesss then
      local s4, s5, s6, s7, s8, s9, s10 = -1, "", "", "", "", 0, ""
      local attackType = -1
      if CurMainPlayer then
        attackType = CurMainPlayer:getLastAttackedType()
        if buffid and 0 < buffid then
          attackType = "buff#" .. buffid .. "#" .. bufflv
        end
        local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
        x, y, z = math.floor(x / 100), math.floor(y / 100), math.floor(z / 100)
        s4 = biome
        s5 = x .. "," .. y .. "," .. z
        local hour = ClientCurGame:getGameTimeHour()
        local min = ClientCurGame:getGameTimeMinute()
        local timeStr = string.format("%02d:%02d", hour, min)
        local liveDay = CurMainPlayer:getSurviveDay(CurWorld:getCurMapID())
        s6 = liveDay .. "#" .. timeStr
        s7 = AIFunctionMgr:getNearByActorStr(CurMainPlayer, 16)
        local target = CurMainPlayer:getBeHurtTarget()
        if target and target.getDef ~= nil then
          local def = target:getDef()
          if def and def.Type and (def.Type == 6 or def.Type == 0) then
            s8 = def.ID
          end
        end
        s9 = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
        local temp = {}
        for i = 0, 5 do
          local attrib = CurMainPlayer:getAttrib()
          local gird = attrib:getEquipGrid(i)
          local item = gird:getItemID()
          if item == 0 then
            item = ""
          end
          table.insert(temp, item)
        end
        local str = ""
        for index, value in ipairs(temp) do
          if index == 1 then
            str = str .. "" .. value
          else
            str = str .. "#" .. value
          end
        end
        local gType = GetInst("GeniusMgr"):GetCurGeniusType() or ""
        s10 = str .. "#" .. gType
      end
      local result = {
        standby1 = s1,
        standby2 = s2,
        standby3 = s3,
        standby4 = s4,
        standby5 = s5,
        standby6 = s6,
        standby7 = s7,
        standby8 = s8,
        standby9 = s9,
        standby10 = s10,
        extra_id = attackType,
        extra_id_type = "die_reason",
        game_session_id = get_game_session_id(),
        ctype = param.ctype,
        cid = param.worldid
      }
      standReportEvent(1003, "SURVIVAL_MODE_INFO", "Die", "success", result)
    end
  end
end

function SurviveTaskReportInGame(content)
  if not content then
    return false
  end
  if content.key == "DriftBottleReport" then
    DriftBottleUpdateLetters(content.str)
  elseif content.key == "DriftBottleReportUse" then
    DriftBottleReportClient(AccountManager:getUin(), content.extra_id, content.author_uin, content.str, content.type, content.get_type)
  elseif content.key == "TreasureReport" then
    SurviveReport_TreasureReport(content.getType, content.type)
  end
end

local ClickItemSizeList = {}

function OnClickAnimation(actionType, nodeName, params)
  if not nodeName then
    print("OnClickAnimation nodeName is nil")
    return
  end
  local isTemplate = false
  local scale = 0.9
  local idType = 1
  local tempList = {}
  local screenY = UIFrameMgr:GetScreenScaleY()
  local screenX = UIFrameMgr:GetScreenScaleX()
  if type(nodeName) == "string" then
    table.insert(tempList, nodeName)
  elseif type(nodeName) == "table" then
    tempList = nodeName
  end
  if params then
    if params.isTemplate then
      isTemplate = params.isTemplate
    end
    if params.scale then
      scale = params.scale
    end
    if params.idType then
      idType = params.idType
    end
  end
  for index, name in pairs(tempList) do
    local realName = name
    if isTemplate then
      local tIndex = 0
      if params.realId then
        tIndex = params.realId
      elseif idType == 1 then
        tIndex = this:GetClientID()
      elseif idType == 2 then
        tIndex = this:GetParentFrame():GetClientID()
      elseif idType == 3 then
        tIndex = this:GetParentFrame():GetParentFrame():GetClientID()
      elseif idType == 4 then
        tIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
      end
      realName = string.format(name, tIndex)
    end
    local item = getglobal(realName)
    if item then
      local width = ClickItemSizeList[realName] and ClickItemSizeList[realName].width or item:GetRealWidth()
      local height = ClickItemSizeList[realName] and ClickItemSizeList[realName].height or item:GetRealHeight()
      local itemScale = 1
      if item.GetScale then
        itemScale = ClickItemSizeList[realName] and ClickItemSizeList[realName].scale or item:GetScale()
      end
      if not ClickItemSizeList[realName] then
        ClickItemSizeList[realName] = {
          width = width,
          height = height,
          scale = itemScale
        }
      end
      if actionType == "OnMouseDown" then
        if item.SetScale then
          item:SetScale(scale)
        else
          item:SetSize(math.ceil(width * scale / screenX), math.ceil(height * scale / screenY))
        end
      elseif actionType == "OnMouseUp" or actionType == "OnMouseOut" then
        if item.SetScale then
          item:SetScale(itemScale)
        else
          item:SetSize(math.ceil(width / screenX), math.ceil(height / screenY))
        end
      end
    end
  end
end

function CheckInputDisabled(switchName, disableBoxName, editBoxName)
  local totalSwitch = ns_version.Security_Input_Switch
  if check_apiid_ver_conditions(totalSwitch, false) and check_apiid_ver_conditions(totalSwitch[switchName], false) and editBoxName then
    if editBoxName ~= "" then
      for i = 1, #disableBoxName do
        local name = disableBoxName[i]
        if name == editBoxName then
          ShowGameTips(GetS(13090), 3)
          return true
        end
      end
    else
      ShowGameTips(GetS(13090), 3)
      return true
    end
  end
  return false
end

function BackpackInputDisabled(editBoxName, content)
  local disableBoxName = {
    "BlueprintFrameBottomSheetNameEdit",
    "TransferFrameMainInfoNameEdit",
    "TransferFrameMainInfoTipsEdit",
    "PackingCMCreateNameEdit",
    "PackingCMCreateDescEdit",
    "CustomModelFrameBottomSheetNameEdit",
    "CustomModelFrameBottomDescEdit",
    "FullyCustomModelEditorSaveFrameNameEdit",
    "FullyCustomModelEditorSaveFrameDescEdit",
    "FullyCustomModelEditorSaveActorFrameNameEdit",
    "FullyCustomModelEditorNewFrameNameEdit",
    "FullyCustomModelEditorCopyFrameNameEdit",
    "ActorEditFrameConfirmMakeFrameName"
  }
  local succ = CheckInputDisabled("Item_Input_Switch", disableBoxName, editBoxName)
  if succ then
    if editBoxName == "BlueprintFrameBottomSheetNameEdit" and content == "" then
      local edit = getglobal(editBoxName)
      if edit then
        edit:SetText(GetS(16103))
      end
    elseif editBoxName == "FullyCustomModelEditorNewFrameNameEdit" and content == "" then
      local edit = getglobal(editBoxName)
      if edit then
        edit:SetText(GetS(12502))
      end
    end
  end
  return succ
end

function PluginInputDisabled(editBoxName, content)
  local disableBoxName = {
    "SingleEditorFrameBaseSetCommonNameEdit",
    "SingleEditorFrameBaseSetCommonDescEdit",
    "SingleEditorInteractionDialogueEdit",
    "SingleEditorFrameBaseSetStoreNameEditEdit",
    "SingleEditorFrameBaseSetStoreDescEditEdit",
    "SingleEditorFrameBaseSetNPCPlotNameEditEdit",
    "NpcTalkAnswerSetFrameEdit",
    "SingleEditorFrameBaseSetStatusNameEdit",
    "SingleEditorFrameBaseSetStatusDescEdit"
  }
  local succ = CheckInputDisabled("Component_Input_Switch", disableBoxName, editBoxName)
  if succ and editBoxName == "SingleEditorFrameBaseSetNPCPlotNameEditEdit" and content == "" then
    local edit = getglobal(editBoxName)
    if edit then
      edit:SetText(GetS(11006))
    end
  end
  return succ
end

function DeveloperToolsInputDisabled(editBoxName, content)
  local disableBoxName = {
    "MapRuleStartSettingIntroduceEditContentBodyDescSlideEdit",
    "MapRuleTeamEditSettingPage1SlidingTeamNameEditbox",
    "DeveloperTriggerVarEditBasicVarValueNameEdit"
  }
  local totalSwitch = ns_version.Security_Input_Switch
  if check_apiid_ver_conditions(totalSwitch, false) and check_apiid_ver_conditions(totalSwitch.Trigger_Input_Switch, false) and editBoxName then
    if editBoxName ~= "" then
      for i = 1, #disableBoxName do
        local name = disableBoxName[i]
        if name == editBoxName then
          ShowGameTips(GetS(13090), 3)
          return true
        end
      end
      if string.find(editBoxName, "DeveloperTriggerVarEditInputSlideListCell") then
        ShowGameTips(GetS(13090), 3)
        return true
      end
    else
      ShowGameTips(GetS(13090), 3)
      return true
    end
  end
  return false
end

function ResourceCenterInputDisabled(editBoxName, content)
  local disableBoxName = {
    "ResourceCenterAddFolderContentNameEdit",
    "UILibRenameFrameSearchEdit"
  }
  local succ = CheckInputDisabled("Resource_Input_Switch", disableBoxName, editBoxName)
  if succ and editBoxName == "ResourceCenterAddFolderContentNameEdit" and content == "" then
    local edit = getglobal(editBoxName)
    if edit then
      edit:SetText(GetS(16175))
    end
  end
  return succ
end

function isMapOwner(mapInfo)
  local flag = 1
  local myUin = AccountManager:getUin()
  if mapInfo then
    if myUin == mapInfo.author_uin or myUin == mapInfo.realowneruin then
      flag = 1
    else
      flag = 2
    end
  end
  return flag
end

function getMapWorldType(mapInfo)
  local type = 0
  if mapInfo then
    type = mapInfo.worldtype or mapInfo.label or 0
  end
  return type
end

function getWorldType(worldtype)
  if nil == worldtype then
    return -1
  end
  local worldType = 0
  if worldtype == 0 then
    worldType = 1
  elseif worldtype == 1 then
    worldType = 2
  else
    worldType = 3
  end
  return worldType
end

function getPublicType(open, iamMapOwner)
  if open == 2 then
    return 2
  elseif open == 1 then
    return 1
  elseif iamMapOwner then
    return 0
  else
    return 1
  end
end

function IsOpenGameMapUploadFunc()
  do return false end
  local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
  if CltVersion and 69632 <= CltVersion then
    return GetInst("mainDataMgr"):CommonUinAbTestHit("exp_innermap_upload_01")
  else
    return false
  end
end

function WXGameLiveInitCallback(issupport)
  if issupport then
    local ui_goto_btn = getglobal("SiftFrameGotoBtn")
    if not ui_goto_btn then
      return
    end
    if ui_goto_btn:GetClientID() == ns_data.live_button_id and not ui_goto_btn:IsShown() then
      ui_goto_btn:Show()
    end
  end
end

function if_can_do_weekly_report()
  if ns_version and ns_version.weekly_report and ns_version.weekly_report.open == 1 then
    return check_apiid_ver_conditions2(ns_version.weekly_report)
  end
  return false
end

function ReqWeeklyReport()
  local function doWeeklyReport()
    threadpool:wait(10)
    
    SynloadDeveloperInfo()
    local ok = if_can_do_weekly_report()
    if not ok then
      return
    end
    local act = "send_weekly"
    local web = mapservice.getserver() .. "center/creator/"
    local url = string.format("%s?act=%s&from=2", web, act or "")
    local s2, s2t, s2tpure = get_login_sign()
    local uin_ = AccountManager:getUin() or get_default_uin()
    local now_ = os.time()
    local md5 = gFunc_getmd5(now_ .. s2 .. uin_)
    url = url .. "&auth=" .. md5 .. "&s2t=" .. s2tpure .. "&ct=" .. now_
    ns_http.func.rpc(url, function(ret)
      MiniLog("lwtaoP ReqWeeklyReport", ret)
    end, nil, nil, true)
  end
  
  threadpool:work(function()
    doWeeklyReport()
  end)
end

function GetComPolicy(key)
  local ComPolicyTestABkeys = GetInst("VisualCfgMgr"):GetCfg("ComPolicyTestABkeys", true)
  if "table" == type(ComPolicyTestABkeys) and "table" == type(ComPolicyTestABkeys.ComPolicyTestABkeys) then
    ComPolicyTestABkeys = ComPolicyTestABkeys.ComPolicyTestABkeys
    local value = ComPolicyTestABkeys[key]
    return value
  end
  return nil
end

function isPureNumber(content)
  local lenInByte = #tostring(content)
  local i = 1
  local numberCount = 0
  while lenInByte >= i do
    local curByte = string.byte(content, i)
    if 48 <= curByte and curByte <= 57 or curByte == 45 or curByte == 95 then
      numberCount = numberCount + 1
    end
    i = i + 1
  end
  if numberCount == lenInByte then
    return true
  else
    return false
  end
end

function Check_Safety_Platform_Switch(stype, tipsId, ignoreTips)
  if not stype then
    return false
  end
  if not (ns_version and ns_version.safety_platform_switch) or not ns_version.safety_platform_switch[stype] then
    return false
  end
  local condition = ns_version.safety_platform_switch[stype]
  if not check_apiid_ver_conditions(condition, true) then
    if not ignoreTips then
      local id = tipsId or 100264
      ShowGameTipsWithoutFilter(GetS(id))
    end
    return true
  end
  return false
end

function if_show_uploadmap_new()
  return GetInst("mainDataMgr"):AB_NewArchiveLobbyMain()
end

function isAbleUsingUnmoderated()
  return not Check_Safety_Platform_Switch("unmoderated_text")
end

function GetIsForceUseCdnDownload()
  if ns_version then
    local ver = GetClientInfo():GetClientVersionStr() or ""
    if ns_version.force_use_cdn_version then
      local verconfig = ns_version.force_use_cdn_version[ver]
      if verconfig then
        MiniLog("GetIsForceUseCdnDownload use version config", ver, verconfig)
        return verconfig
      end
    end
    if ns_version.force_use_cdn_download ~= nil then
      MiniLog("GetIsForceUseCdnDownload use common config", ver, ns_version.force_use_cdn_download)
      return ns_version.force_use_cdn_download
    end
  end
  return -1
end

function DebugMissionLog(...)
  print("MNW\228\187\187\229\138\161-", ...)
end

function CreateWorldShouldNeedGuidenBuild()
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:GetNeedForceGuide() then
    return true
  end
  return false
end

function GetRoomFriendPlayerNum()
  local friendNum = 0
  if ClientCurGame and ClientCurGame.getNumPlayerBriefInfo then
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo and IsMyFriend(briefInfo.uin) then
        friendNum = friendNum + 1
      end
    end
  end
  print("GetRoomFriendPlayerNum", friendNum)
  return friendNum
end

function AdvancedCreationPlayInputDisabled(editBoxName, content)
  local disableBoxName = {
    "WorldRuleBoxMapNameEdit",
    "createWorldTempDetailMapNameEdit"
  }
  local succ = CheckInputDisabled("Advanced_Trigger_Input", disableBoxName, editBoxName)
  if succ then
  end
  return succ
end

function ReqFriendWordMsg(callBack, target_uin)
  local friendlist_online = {}
  local _uin = AccountManager:getUin()
  if target_uin then
    table.insert(friendlist_online, target_uin)
  else
    local friendlist = GetFriendList()
    for k, v in pairs(friendlist) do
      if v.is_online == true and v.uin ~= GetMiniCaptainUin() then
        table.insert(friendlist_online, v.uin)
      end
    end
  end
  if next(friendlist_online) then
    local s2, s2t, s2tpure = get_login_sign()
    local now_ = getServerTime()
    local md5 = gFunc_getmd5(now_ .. s2 .. _uin)
    local token = gFunc_getmd5(now_ .. s2t .. _uin)
    local uin_list = table.concat(friendlist_online, ",")
    local url = GePushUrl() .. "/miniw/social_proxy?cmd=friend_label_recommend&uin_list=" .. uin_list .. "&uin=" .. _uin
    url = url .. s2t .. "&time=" .. now_ .. "&token=" .. token .. "&auth=" .. md5
    ns_http.func.rpc_string_raw_ex(url, function(ret)
      if ret then
        local retTable = json2table(ret) or {}
        if next(retTable) and retTable.code == 0 and retTable.data and retTable.data.recommend_list and callBack then
          callBack(retTable.data.recommend_list)
        end
      end
    end, nil, nil, true)
  end
end

function GetFriendWord(target_uin, data)
  local word
  local cfg = ns_version.common_invite_config
  if cfg then
    local rule = cfg.newsortrule
    local labellist
    for key, value in pairs(data) do
      if value.uin == target_uin then
        labellist = value.label_list
        break
      end
    end
    if labellist and next(labellist) and rule then
      local function getIndex(id)
        for index, value in ipairs(rule) do
          if value == id then
            return index
          end
        end
      end
      
      if 1 < #labellist then
        table.sort(labellist, function(a, b)
          if a.label_type and b.label_type and getIndex(a.label_type) and getIndex(b.label_type) then
            return getIndex(a.label_type) < getIndex(b.label_type)
          else
            return false
          end
        end)
      end
      word = labellist[1]
    end
    print("merci labellist ", labellist, target_uin)
  end
  return word
end

function OnPlayerLeave(uin)
  MiniLog("OnPlayerLeave invoke", uin)
  if reportFriendLeaveEvent then
    reportFriendLeaveEvent(uin)
  end
  if GetInst("TeamupService") then
    GetInst("TeamupService"):TeamupLeaderLeave(uin)
  end
  RoomInteractiveData:OnPlayerLeave(uin)
end

function IsUseFguiDevelopStoreItemSet()
  return true
end

function OpenDevelopStoreItemSet()
  if IsUseFguiDevelopStoreItemSet() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork"
    })
    GetInst("MiniUIManager"):OpenUI("DeveloperStoreItemSetFrame", "miniui/miniworld/NewDeveloperStore", "DeveloperStoreItemSetAutoGen")
  else
    getglobal("DeveloperStoreItemSetFrame"):Show()
  end
end

function SafeCallFunc(func, ...)
  local arg = {
    ...
  }
  local isOk, info = xpcall(function()
    return {
      func(unpack(arg))
    }
  end, debug.traceback)
  if isOk then
    return true, unpack(info)
  else
    local env_ = get_game_env()
    if env_ == 1 or env_ == 11 then
      if LuaInterface then
        LuaInterface:log("MessageBoxError:" .. info)
      else
        print("lua_pcall error" .. tostring(info))
        ShowGameTipsWithoutFilter(tostring(info))
      end
      return false, nil
    else
      return false, nil
    end
  end
end

function TipsInDevEnv(str)
  print("TipsInDevEnv:" .. tostring(str))
  local env_ = get_game_env()
  if (env_ == 1 or env_ == 11) and PlatformUtility:isDevBuild() then
    ShowGameTipsWithoutFilter("\229\188\128\229\143\145\231\142\175\229\162\131\230\143\144\231\164\186:" .. tostring(str))
  end
end

local function GetAndroidServiceTime()
  if GetClientInfo():isAndroid() then
    local svrTime = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getServiceTime"):setSignature("()I"):build():invokeStatic():getInt()
    if 0 < svrTime then
      GetClientInfo():updateSvrTime(svrTime, false)
    elseif svrTime == 0 then
      threadpool:delay(1, GetAndroidServiceTime)
    end
  end
end

function EngineInited()
  local inst = GetInst("OverseaInfoReportMgr")
  if inst then
    inst:StartScheduler()
  end
  if not GetClientInfo():isPureServer() and ABTestMgr and ABTestMgr.LoadABTestDevice then
    ABTestMgr.LoadABTestDevice(function(isOK, retData)
      DebugABTest("[LoadABTestDevice]", "\229\155\158\232\176\131\239\188\154\232\175\183\230\177\130\231\187\147\230\158\156isOK=", isOK, ",retData=", retData)
    end)
  end
  GetAndroidServiceTime()
end

local lua_scheduler_log_switch

function checkLuaSchedulerLog()
  if lua_scheduler_log_switch == nil then
    if not ns_version or not ns_version.lua_scheduler_log_cfg then
      return false
    end
    lua_scheduler_log_switch = check_apiid_ver_conditions(ns_version.lua_scheduler_log_cfg, false)
  end
end

function ActorLivingAttachUI(attachUIFrom)
  if attachUIFrom == 1 and GetInst("MiniUIManager"):IsShown("RoleFrame") then
    GetInst("MiniUIManager"):GetCtrl("RoleFrame"):RefreshAttachActorUI()
  end
end

function ActorLivingDetachUI(detachUIFrom)
  if detachUIFrom == 1 and GetInst("MiniUIManager"):IsShown("RoleFrame") then
    GetInst("MiniUIManager"):GetCtrl("RoleFrame"):DetachActorBodyUI()
  end
end

local ExitUIStatus = {flag = 0, worldId = 0}

function gSetHideExitUIFlag(flag)
  local TAG = "[universe.displayExitUI]"
  if not flag or type(flag) ~= "number" then
    print(TAG, "invalid flag=", flag)
    return
  end
  ExitUIStatus.flag = flag
  ExitUIStatus.worldId = flag == 1 and CurWorld:getOWID() or 0
  print(TAG, "set flag=", flag, ",worldId=", ExitUIStatus.worldId, gDebugTraceback())
end

function gIsHideExitUI(worldId)
  return ExitUIStatus.flag == 1
end

function gSafeDisplay(name, isShow)
  if getglobal(name) then
    if isShow then
      getglobal(name):Show()
    else
      getglobal(name):Hide()
    end
  end
end

function gDisplayGameExitPathUI()
  local TAG = "[universe.displayExitUI]showExitPathUI-"
  if not ClientCurGame:isInGame() then
    print(TAG, "not in game")
    return
  end
  if not getglobal("GongNengFrame") or not getglobal("GongNengFrame"):IsShown() then
    print(TAG, "GongNengFrame is not show")
    return
  end
  local isShowExit = true
  if IsStandAloneMode() then
    isShowExit = true
  else
    isShowExit = not gIsHideExitUI() and ifNetworkStateOK()
  end
  local isSocialMap = GetInst("SocialHallDataMgr"):IsSocialMap(CurWorld:getOWID())
  local isShowSetting = not gIsHideExitUI() and not isSocialMap
  print(TAG, "isShowExit=", isShowExit)
  print(TAG, "isShowSetting=", isShowSetting)
  print(TAG, "isSocialMap=", isSocialMap)
  print(TAG, "--")
  gSafeDisplay("GongNengFrameExitBtn", isShowExit)
  gSafeDisplay("GongNengFrameSettingBtn", isShowSetting)
end

function Universe_PlayMainFrame_OnShow()
  print("\230\181\183\229\164\150playmain\229\155\158\232\176\131-onshow")
  if CurWorld then
    GetInst("UploadMapMgr"):StartUploadMapTimer(CurWorld:getOWID())
    if GetInst("MiniUIGuideMgr"):GetEnterFromV3Maptype() then
      GetInst("MiniUIGuideMgr"):SetEnterFromV3Maptype(false)
    end
    if GetInst("MiniUIGuideMgr"):GetEnterFromV2Maptype() then
      GetInst("MiniUIGuideMgr"):SetEnterFromV2Maptype(false)
    end
    if GetInst("MiniUIGuideMgr"):GetEnterFromMapPopup() then
      GetInst("MiniUIGuideMgr"):SetEnterFromMapPopup(false)
    end
  end
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    GetInst("MiniUIGuideMgr"):CheckCurGuideFinish()
  end
  ReportSettingInfo(true)
  gDisplayGameExitPathUI()
  if SocialRoomMatchService then
    SocialRoomMatchService:ActivityEnterGame()
  end
end

function Universe_PlayMainFrame_OnHide()
  print("\230\181\183\229\164\150playmain\229\155\158\232\176\131-onhide")
  GetInst("UploadMapMgr"):StopUpdateMapTimer()
end

function gDebugTraceback(...)
  if GetClientInfo():getApiId() == 999 or get_game_env() == 11 then
  elseif not DebugMgr:IsDevBuild() then
    return ""
  end
  return debug.traceback(...)
end

function Universe_OnHookMiniCoinNotEnough()
  if GetInst("MiniUIManager"):IsShown("MisraDiscountMallAutoGen") then
    ShowGameTips(GetS(456))
    return true
  end
  return false
end

local msgCallbackList = {}

function gUnRegisterServiceListeners()
  print("\229\143\150\230\182\136\231\155\145\229\144\172\229\184\144\229\143\183\230\156\141\230\142\168\233\128\129\230\156\141\229\138\161", gDebugTraceback())
  if not AccountManager.unlistento then
    return
  end
  if msgCallbackList then
    for msg, callback in pairs(msgCallbackList) do
      AccountManager:unlistento(msg)
    end
  end
end

function gRegisterServiceListeners()
  print("\231\155\145\229\144\172\229\184\144\229\143\183\230\156\141\230\142\168\233\128\129\230\156\141\229\138\161", gDebugTraceback())
  if not friendservice.enabled then
    return
  end
  msgCallbackList = {
    ["mobileqq.notify"] = OnClientNotify,
    ["friend.msg"] = OnFriendMsg,
    ["friend.info"] = OnFriendInfo,
    ["friend.notify"] = OnFriendNotify,
    ["posting.msg"] = OnPostingMsg,
    ["ma.update"] = OnMaUpdate,
    ["achieve.msg"] = OnAchievePostingMsg,
    ["profile.type111report"] = OnCollaborationModeProfileReport,
    manor_notify = OnPrayMsg,
    manor_task_notify = NotifyTaskMsg,
    ["friend.reconnencted"] = OnReconnectMsg,
    ["roomclient.roomlocked"] = OnRoomlocked,
    ["msgcenter.publish"] = OnMsgCenterNotify
  }
  if AccountManager and type(AccountManager.service) == "table" then
    for msg, callback in pairs(msgCallbackList) do
      AccountManager:listento(msg, callback)
    end
  end
end

function OnMsgCenterNotify(data)
  if not data or type(data) ~= "table" or not data.channel_id then
    LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\230\156\141\229\138\161\229\153\168\230\142\168\233\128\129 \230\160\188\229\188\143\228\184\141\230\173\163\231\161\174")
    return
  end
  local channelId = tostring(data.channel_id)
  local msgId = tostring(data.message_id or "")
  local dataType = NewRedDotConst.E_DataType["MsgCenterC" .. channelId]
  if dataType then
    local redDotKey = msgId
    LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\230\156\141\229\138\161\229\153\168\230\142\168\233\128\129 channelId=", channelId, ",msgId=", msgId)
    NewRedDotMgr:UpdateRedDotItem(dataType, redDotKey)
    NewRedDotMgr:RefreshRedDot(dataType)
  end
end

function MiniuiGetItemIconPath(params, callback)
  local path = "items/unknown.png"
  params = params or {}
  local itemId = params.itemId
  local itemDef = MiniuiGetItemDef(itemId)
  if itemDef and itemDef.Icon and itemDef.Icon ~= "" then
    if string.find(itemDef.Icon, "#") == 1 then
      path = "ui/roleicons/" .. string.sub(itemDef.Icon, 2, -1) .. ".png"
    elseif string.find(itemDef.Icon, "@") == 1 then
      path = "ui/rideicons/" .. string.sub(itemDef.Icon, 2, -1) .. ".png"
    elseif string.find(itemDef.Icon, "\\[") == 1 then
      path = "blocks/" .. string.sub(itemDef.Icon, 2, -1) .. ".png"
    elseif string.find(itemDef.Icon, "r") == 1 then
      path = "ui/roleicons/" .. string.sub(itemDef.Icon, 2, -1) .. ".png"
    elseif string.find(itemDef.Icon, "%%l") == 1 then
      path = "items/" .. string.sub(itemDef.Icon, 3, -1) .. ".png"
    elseif string.find(itemDef.Icon, "hf") == 1 then
      path = "ui/headframes/" .. string.sub(itemDef.Icon, 3, -1) .. ".png"
    elseif string.find(itemDef.Icon, "gun") == 1 then
      local iconID = tonumber(string.sub(itemDef.Icon, 4)) or 0
      path = "ui/gunicons/" .. iconID .. ".png"
    elseif string.find(itemDef.Icon, "<") == 1 then
      path = "items/icon" .. string.sub(itemDef.Icon, 2, -1) .. ".png"
    else
      path = "items/" .. itemDef.Icon .. ".png"
    end
  end
  callback({itemPath = path})
end

function GetMyInMapCurSkinId()
  if CurMainPlayer then
    local skinId = CurMainPlayer:getSkinID()
    if isAbroadEvn() then
      return skinId
    else
      if skinId == 0 then
        local seatID = AccountManager:avatar_seat_current()
        local seatInfo = GetInst("ShopDataManager"):GetSkinSeatInfo(seatID)
        seatInfo = seatInfo or GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
        if seatInfo then
          skinId = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo.def)
        end
      end
      return skinId
    end
  end
  return 0
end

g_OverseaCusTool = {IsNeedCus = 0}

function g_OverseaCusTool:IsAreaCustom()
  local ver = self.CusVer
  if 0 ~= self.IsNeedCus then
    return self.IsNeedCus == 1
  end
  print("g_OverseaCusTool:IsAreaCustom", GetClientInfo():GetIsOverseasGrayVer())
  local needCus = GetClientInfo():GetIsOverseasGrayVer() or false
  if needCus then
    self.IsNeedCus = 1
  else
    self.IsNeedCus = 2
  end
  return needCus
end

coroutineRecommend = {}
local NoLoadLocalConfigLangs = {
  6,
  9,
  11,
  12,
  13,
  14
}
curEnteredParam = nil
gb_oversea_privacy_web_url = "https://www.miniworldgame.com/privacy-terms/"
gb_oversea_agreement_web_url = gb_oversea_privacy_web_url
gb_delayshowPopularRecommendMap_survival_map = false
gb_delayshow_AdventureGuideFrame = false
gb_currentWearSeatId = "-1"
gb_enumLang = {
  LANGUAGE_ZH = 0,
  LANGUAGE_EN = 1,
  LANGUAGE_ZHTW = 2,
  LANGUAGE_THA = 3,
  LANGUAGE_ESN = 4,
  LANGUAGE_PTB = 5,
  LANGUAGE_FRA = 6,
  LANGUAGE_JPN = 7,
  LANGUAGE_ARA = 8,
  LANGUAGE_KOR = 9,
  LANGUAGE_VIE = 10,
  LANGUAGE_RUS = 11,
  LANGUAGE_TUR = 12,
  LANGUAGE_ITA = 13,
  LANGUAGE_GER = 14,
  LANGUAGE_IND = 15,
  LANGUAGE_MSA = 16,
  LANGUAGE_MAX = 17
}
g_enumApiId = {
  TestPC = 999,
  Steam = 402,
  OWPC = 410,
  OW = 310,
  Google = 303,
  IOS = 346
}
g_enumLoginMode = {
  GUEST_LOGIN = 1,
  PASSWORD_REGISTERED_LOGIN = 2,
  PASSWORD_LOGIN = 3,
  QUESTION_LOGIN = 4,
  HISTORY_LOGIN = 5,
  FB_LOGIN = 6,
  GOOGLE_LOGIN = 7,
  EMAIL = 8,
  PHONE = 9,
  MERGE = 10
}
g_hidden_lang_list = nil
local RETENTION_KEY_NAME = "RETENTION_DAY_KEY"

function SetCurEnteredParams(id, enterFrom, location, buttonName)
  local params = {}
  params.map_id = tostring(id)
  params.enter_from = enterFrom
  params.location = location
  params.button_name = buttonName
  curEnteredParam = params
  print("SetCurEnteredParams curEnteredParam = ", curEnteredParam)
end

function WWW_file_battle_pass_config()
  local configName = "hw_battle_pass2"
  local lang = get_game_lang()
  if CheckIsLoadLocalConfig(lang) then
    configName = "hw_battle_pass2_" .. lang
  end
  local file_name_, download_ = getLuaConfigFileInfo(configName)
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s[configName], WWW_file_battle_pass_callback, "cdn")
end

function CheckIsLoadLocalConfig(lang)
  for i = 1, #NoLoadLocalConfigLangs do
    if lang == NoLoadLocalConfigLangs[i] then
      return false
    end
  end
  return true
end

g_roomFrameNormalRoomState = true

function WWW_get_cf_info()
  print("call WWW_get_cf_info2")
  if tableNotEmpty(ns_data.cf_md5s) then
    if ns_data.speed_zip_down_start then
      return
    end
    threadpool:work(function()
      threadpool:wait(0.3)
      WWW_file_server_filter()
    end)
    if ns_data.get_market_done then
      return
    end
    WWW_file_version2()
    WWW_file_version()
    local needLuaConfig = true
    if NoticeMode and NoticeMode.noticeType == NoticeType.CanViewNotice then
      local sceneID = TechRecordSceneIDs.Login
      if getglobal("MiniLobbyFrame"):IsShown() then
        sceneID = TechRecordSceneIDs.Lobby
      end
      threadpool:work(function()
        threadpool:wait(5)
        NoticeMode:ReqNoticeInfo(sceneID)
      end)
      needLuaConfig = not NoticeMode.hasSetLoadingNotice
    end
    if NoticeMode and NoticeMode.noticeType == NoticeType.LuaConfigNotice or needLuaConfig then
      WWW_file_start_announcement()
    end
    threadpool:work(function()
      threadpool:wait(0.3)
      WWW_file_tongji()
      WWW_file_getFQA()
    end)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      ns_data.get_market_done = true
      threadpool:work(function()
        threadpool:wait(5)
        ActivityMainCtrl:Init()
      end)
      WWW_file_get_qq_vip()
      threadpool:work(function()
        threadpool:wait(0.3)
        WWW_file_player_report()
      end)
      WWW_file_shop_config()
      WWW_file_shop_config2()
      WWW_file_garden()
      ReqMapConfig()
      WWW_file_gift_config()
      WWW_file_minidian_config()
      WWW_file_minidian_lottery_config()
      WWW_file_comeback_config()
      WWW_file_battle_pass_config()
      WWW_file_manor_config()
      WWW_file_cooperation()
      WWW_file_birthday_party_config()
      WWW_file_activity_concert_config()
      WWW_miniui_trigger_config()
      WWW_file_business_welfare_config()
      WWW_file_business_paint_config()
      WWW_flie_poster_announcement()
      WWW_file_map_switch()
      WWW_file_business_def()
      WWW_file_cloud_server()
      WWW_file_business_weapon_config()
      WWW_file_ugc_config()
      WWW_file_business_advert_config()
      WWW_file_game_hall_config()
      WWW_file_social_scene_config()
    else
      Log("ERROR: WWW_get_cf_info can not get uin_=" .. (uin_ or "nil"))
    end
  else
    if ns_data.try_get_cf_info then
      return
    end
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      ns_data.try_get_cf_info = true
      local cf_url_ = g_http_root .. "miniw/php_cmd?act=get_cf_info&" .. http_getS1()
      local deviceId = GetClientInfo():getDeviceID() or ""
      local deviceParam = "&device_id=" .. deviceId
      cf_url_ = cf_url_ .. deviceParam
      ns_http.func.rpc(cf_url_, WWW_get_cf_info_callback, nil, nil, true)
    else
      Log("WWW_get_cf_info can not get uin_=" .. (uin_ or "nil"))
    end
  end
end

function WWW_get_cf_info_callback(ret)
  Log("call WWW_get_cf_info_callback")
  if type(ret) == "table" then
    ns_data.cf_md5s = ret
    if ret and ret.old_ui_flag then
      setkv("abtest_old_ui_flag", tonumber(ret.old_ui_flag))
    end
    WWW_file_version2()
    WWW_file_version()
    local needLuaConfig = false
    if NoticeMode and NoticeMode.noticeType == NoticeType.CanViewNotice then
      local sceneID = TechRecordSceneIDs.Login
      if getglobal("MiniLobbyFrame"):IsShown() then
        sceneID = TechRecordSceneIDs.Lobby
      end
      threadpool:work(function()
        threadpool:wait(5)
        NoticeMode:ReqNoticeInfo(sceneID)
      end)
      needLuaConfig = not NoticeMode.hasSetLoadingNotice and not NoticeMode.hasSetStartNotice
    end
    if NoticeMode and NoticeMode.noticeType == NoticeType.LuaConfigNotice or needLuaConfig then
      WWW_file_start_announcement()
    end
    WWW_file_tongji()
    WWW_file_getFQA()
    threadpool:work(function()
      threadpool:wait(5)
      ActivityMainCtrl:Init()
    end)
    WWW_file_get_qq_vip()
    WWW_file_player_report()
    WWW_file_server_filter()
    WWW_file_garden()
    WWW_file_shop_config()
    WWW_file_shop_config2()
    WWW_file_comeback_config()
    WWW_file_battle_pass_config()
    WWW_file_manor_config()
    WWW_file_cooperation()
    WWW_file_birthday_party_config()
    WWW_file_activity_concert_config()
    WWW_miniui_trigger_config()
    WWW_file_business_welfare_config()
    WWW_file_business_paint_config()
    WWW_flie_poster_announcement()
    WWW_file_business_def()
    WWW_file_cloud_server()
    WWW_file_business_weapon_config()
    WWW_file_ugc_config()
    WWW_file_game_hall_config()
    WWW_file_business_advert_config()
    WWW_file_social_scene_config()
  else
    Log("WWW_get_cf_info_callback ret error.")
  end
end

function WWW_file_version_callback(ret, http_code, user_data)
  if type(ret) == "table" then
    if TechRecordUtils then
      TechRecordUtils.RecordResp("10000", ETechRecordType.Query_Activity_List, ETechRecordCode.OK, nil, http_code, user_data)
    end
    ns_version = ret or {}
    if ret.install then
      ret.install()
      print("hanwo>>\231\131\173\230\155\180 WWW_file_version_callback:onShow 1 ", ret)
      Log("version checked ok.")
    else
      Log("version checked no.")
    end
    if ns_version.patch then
      ns_hotfix.check_patch()
    end
    GetInst("CloudArchiveInterface"):Init()
    if ns_version.gzip then
      gFunc_setGzipFlag(ns_version.gzip)
    end
    if ns_version.shequ then
      CheckMiniLobbyCommunityShow()
    end
    local block_switch = ns_version.block_switch or {}
    if not GetIWorldConfig():hasGameData("blockshape") then
      GetIWorldConfig():setGameData("blockshape", block_switch.default or 0)
    end
    if block_switch.showBlock and block_switch.showBlock == 1 then
      GetIWorldConfig():setGameData("blockshape", 0)
    end
    if ns_version.lang_switch then
      setDefaultLang()
    end
    CheckMiniLobbySubscribeUpShow()
    if ns_version.webp == 1 then
      if gFunc_openWebp then
        gFunc_openWebp(1)
        Log("webp=1")
      else
        ns_version.webp = 0
        Log("webp=0")
      end
    else
      Log("webp=2")
    end
    if ns_version.login_btn then
      Log("have login_btn")
      if func_show_login_btn then
        func_show_login_btn(ns_version.login_btn)
      end
    else
      Log("don`t have login_btn")
    end
    if ns_version.btn and ns_version.btn.langbtn and ns_version.btn.langbtn == 1 then
      Log("have lang_btn")
      func_show_lang_btn(true)
    else
      Log("don`t have lang_btn")
      func_show_lang_btn(false)
    end
    if func_fix_switch_group_chat and type(func_fix_switch_group_chat) == "function" then
      func_fix_switch_group_chat()
    end
    LoginScreenFrame_ShowUpdateBtn()
    WWW_get_cdn_node_info()
    if ns_version.share_ma_task_max then
      ns_ma.share_ma_task_max = ns_version.share_ma_task_max
    end
    if type(ns_version.gif_enable) == "boolean" and gFunc_setGifEnable then
      gFunc_setGifEnable(ns_version.gif_enable)
    end
    getLoadingList()
    if ns_version.minilobby_activity_config then
      ns_version.minilobby_activity_config = ns_version.minilobby_activity_config
    end
    if ret.opennewauth == 1 then
      RealNameFunc:init(ret)
    end
    if ret.ma_gate_list then
      check_version_ma_gate_list(ret.ma_gate_list)
    end
    threadpool:work(function()
      while true do
        print("WWW_file_version_callback isLoadFinish", isLoadFinish)
        if isLoadFinish then
          if IsEnableNewLogin and IsEnableNewLogin() then
            if IsEnableNewAccountSystem() then
              LoginMainUIInit()
            end
            LoginManager:NotifyCustomEvent(LoginManager.EVENT_HOMEPAGE_LOGINBT_REFRESH)
            LoginManager:NotifyCustomEvent(LoginManager.EVENT_HOMEPAGE_OTHERBT_REFRESH)
            break
          end
          if ns_version.btn and ns_version.btn.langbtn and ns_version.btn.langbtn == 1 then
            Log("have lang_btn")
            func_show_lang_btn(true)
          else
            Log("don`t have lang_btn")
            func_show_lang_btn(false)
          end
          LoginScreenFrame_ShowUpdateBtn()
          break
        end
        threadpool:wait(1)
      end
    end)
    GetInst("VisualCfgMgr"):ReqCfgMd5List()
  else
    Log("WWW_file_version_callback ret error.")
    if TechRecordUtils then
      TechRecordUtils.RecordResp("10000", ETechRecordType.Query_Activity_List, ETechRecordCode.Data_Empty, nil, {http_code = http_code}, user_data)
    end
  end
end

function WWW_file_start_announcement()
  local file_name_, download_ = getLuaConfigFileInfo("start_announcement")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.start_announcement, WWW_file_start_announcement_callback, "cdn")
end

function WWW_file_start_announcement_callback(ret)
  if not ret then
    return
  end
  local file_name_, download_ = getLuaConfigFileInfo("start_announcement_" .. get_game_lang())
  if not CheckIsLoadLocalConfig(get_game_lang()) then
    WWW_file_start_notice_callback(ret.startnotice)
    WWW_file_loading_notice_callback(ret.loadingnotice)
    return
  end
  
  local function callback(localdata)
    if localdata and localdata.notice_select then
      for i = 1, #ret.startnotice do
        table.insert(localdata.startnotice, ret.startnotice[i])
      end
      local tb = TableListMerge({}, localdata.startnotice)
      tb.notice_select = TableListMerge({}, ret.startnotice)
      WWW_file_start_notice_callback(tb)
    else
      WWW_file_start_notice_callback(ret.startnotice)
    end
    if localdata and localdata.loadingnotice then
      if ret.loadingnotice then
        for i = 1, #ret.loadingnotice do
          table.insert(localdata.loadingnotice, ret.loadingnotice[i])
        end
      end
      WWW_file_loading_notice_callback(localdata.loadingnotice)
    else
      WWW_file_loading_notice_callback(ret.loadingnotice)
    end
  end
  
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s["start_announcement_" .. get_game_lang()], callback, "cdn")
end

function TableListMerge(tb1, tb2)
  for k, v in ipairs(tb2) do
    table.insert(tb1, tb2[k])
  end
  return tb1
end

function WWW_flie_poster_announcement()
  local file_name_, download_ = getLuaConfigFileInfo("poster_announcement")
  print("get poster_announcement info url is ", file_name_)
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.poster_announcement, WWW_file_poster_announcement_callback, "cdn")
end

function WWW_file_poster_announcement_callback(ret)
  if not ret then
    return
  end
  local rollingcommendSkis = {}
  for i, v in ipairs(ret.rollingCommendSkins) do
    if check_apiid_ver_conditions(v) then
      table.insert(rollingcommendSkis, v)
    end
  end
  if not CheckIsLoadLocalConfig(get_game_lang()) then
    GetInst("LocalLanguageConfig"):SetByKey("rollingCommendSkins", rollingcommendSkis)
    GetInst("LocalLanguageConfig"):SetByKey("loading_room_list", ret.loading_room_list)
    GetInst("LocalLanguageConfig"):SetByKey("StrongBullet_Pop_New", ret.StrongBullet_Pop_New)
    return
  end
  local file_name_, download_ = getLuaConfigFileInfo("poster_announcement_" .. get_game_lang())
  
  local function callback(localdata)
    if not localdata or type(localdata) ~= "table" then
      return
    end
    local localRollingSkis = {}
    for i, v in ipairs(localdata.rollingCommendSkins) do
      if check_apiid_ver_conditions(v) then
        table.insert(localRollingSkis, v)
      end
    end
    if 0 < #localRollingSkis then
      GetInst("LocalLanguageConfig"):SetByKey("rollingCommendSkins", localRollingSkis)
    else
      GetInst("LocalLanguageConfig"):SetByKey("rollingCommendSkins", rollingcommendSkis)
    end
    if localdata and localdata.loading_room_list then
      GetInst("LocalLanguageConfig"):SetByKey("loading_room_list", localdata.loading_room_list)
    else
      GetInst("LocalLanguageConfig"):SetByKey("loading_room_list", ret.loading_room_list)
    end
    getLoadingList()
    if localdata and localdata.StrongBullet_Pop_New then
      GetInst("LocalLanguageConfig"):SetByKey("StrongBullet_Pop_New", localdata.StrongBullet_Pop_New)
    else
      GetInst("LocalLanguageConfig"):SetByKey("StrongBullet_Pop_New", ret.StrongBullet_Pop_New)
    end
  end
  
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s["poster_announcement_" .. get_game_lang()], callback, "cdn")
end

function WWW_file_loading_notice()
  local file_name_, download_ = getLuaConfigFileInfo("loading_notice")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.loading_notice, WWW_file_loading_notice_callback, "cdn")
end

ns_loading_notice = nil

function WWW_file_server_treasure_chest_config_callback(ret)
  ns_treasure_chest_config = ret
  if not CheckIsLoadLocalConfig(get_game_lang()) then
    GetInst("ShopConfig"):InitPrizeDraw()
    GetInst("ShopConfig"):InitFragment()
    return
  end
  local file_name_, download_ = getLuaConfigFileInfo("treasure_chest_config_" .. get_game_lang())
  
  local function callback(localdata)
    print("WWW_file_server_treasure_chest_config_callback", localdata)
    if not localdata then
      ns_treasure_chest_config = ret
    else
      ns_treasure_chest_config = localdata
    end
    GetInst("ShopConfig"):InitPrizeDraw()
    GetInst("ShopConfig"):InitFragment()
  end
  
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s["treasure_chest_config_" .. get_game_lang()], callback, "cdn")
end

function TableToStr(t)
  if t == nil then
    return ""
  end
  local retstr = "{"
  local i = 1
  for key, value in pairs(t) do
    local signal = ","
    if i == 1 then
      signal = ""
    end
    if key == i then
      retstr = retstr .. signal .. ToStringEx(value)
    elseif type(key) == "number" or type(key) == "string" then
      retstr = retstr .. signal .. "[" .. ToStringEx(key) .. "]=" .. ToStringEx(value)
    elseif type(key) == "userdata" then
      retstr = retstr .. signal .. "*s" .. TableToStr(getmetatable(key)) .. "*e" .. "=" .. ToStringEx(value)
    else
      retstr = retstr .. signal .. key .. "=" .. ToStringEx(value)
    end
    i = i + 1
  end
  retstr = retstr .. "}"
  return retstr
end

function WWW_file_loading_notice_callback(ret)
  Log("call WWW_file_loading_notice_callback")
  if not ret then
    return
  end
  if ns_loading_notice then
    return
  end
  local sthd = TableToStr(ret)
  Log("call " .. sthd)
  if type(ret) == "table" then
    local notice_id = 0
    for key, value in ipairs(ret) do
      if type(value) == "table" and check_apiid_ver_conditions(value) and value.id and notice_id < value.id then
        notice_id = value.id
        resetLangText(value, "txt")
        ns_loading_notice = value
        break
      end
    end
  end
  if ns_loading_notice then
    LoadingNotice()
  end
end

function WWW_file_map_switch()
  local file_name_, download_ = getLuaConfigFileInfo("map_switch_config")
  
  local function callback(ret)
    ns_version.mapswitch = ret
  end
  
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.map_switch_config, callback, "cdn")
end

function WWW_file_social_scene_config_callback(ret)
  if "table" == type(ret) then
    if "table" == type(ret.map_list) and GetInst("SocialHallDataMgr") then
      ns_data.social_scene_maps = {}
      local mapIdList = {}
      for index, zoneCfg in pairs(ret.map_list) do
        if type(zoneCfg) == "table" and zoneCfg.map and next(zoneCfg.map) then
          for key, mapid in ipairs(zoneCfg.map) do
            if not mapIdList[mapid] then
              mapIdList[mapid] = true
              table.insert(ns_data.social_scene_maps, mapid)
            end
          end
        end
      end
      print("WWW_file_social_scene_config_callback RecordSocialRoom", table.tostring(mapIdList))
      for mapid, _ in pairs(mapIdList) do
        GetInst("SocialHallDataMgr"):RecordSocialRoom(mapid)
      end
    end
    if "table" == type(ret.phrase_list) then
      for index, value in ipairs(ret.phrase_list) do
        if "string" ~= type(value) or DefMgr:checkFilterString(value) or FilterMgr.GetFilterScore(value) then
          ret.phrase_list = {}
          break
        end
      end
      ns_data.social_phrase_list = ret.phrase_list
    end
    ns_data.yume_social_voice = ret.yume_social_voice
  end
end

function Check_IP(data_)
  if data_ and data_.ip then
    if AccountManager.account and AccountManager.account.svrinfo then
      local area
      if AccountManager.account.svrinfo.country then
        area = AccountManager.account.svrinfo.country
      else
        return false
      end
      local ret = string.find(data_.ip, area)
      if ret then
        return true
      end
      return false
    else
      return false
    end
  end
  return true
end

function Check_IPAndLangs(config)
  for i = 1, #config do
    if config[i].ip and Check_IP(config[i]) then
      return config[i]
    end
  end
  for i = 1, #config do
    if check_apiid_ver_conditions(config[i]) then
      return config[i]
    end
  end
  return nil
end

function Check_IPAndLangs2(config)
  for i = 1, #config do
    if config[i].ip then
      if Check_IP(config[i]) and check_apiid_ver_conditions(config[i]) then
        return config[i]
      end
    elseif check_apiid_ver_conditions(config[i]) then
      return config[i]
    end
  end
end

function IsCheck_IPAndLangs(config)
  if config.ip and config.ip ~= "" and Check_IP(config) then
    return true
  end
  if check_apiid_ver_conditions(config) then
    return true
  else
    return false
  end
end

function Check_CreateDays(config)
  if config then
    if config.lost then
      local days = AccountManager:get_time_since_online()
      local bit1 = string.find(config.lost, "[")
      local bit2 = string.find(config.lost, ",")
      local bit3 = string.find(config.lost, "]")
      local minDay = string.sub(config.lost, bit1 + 1, bit2 - 1)
      local maxDay = string.sub(config.lost, bit2 + 1, bit3 - 1)
      if days >= tonumber(minDay) and days <= tonumber(maxDay) then
      else
        return false
      end
    end
    if config.registe then
      local days = AccountManager:get_time_since_online()
      local bit1 = string.find(config.registe, "[")
      local bit2 = string.find(config.registe, ",")
      local bit3 = string.find(config.registe, "]")
      local minDay = string.sub(config.registe, bit1 + 1, bit2 - 1)
      local maxDay = string.sub(config.registe, bit2 + 1, bit3 - 1)
      if days >= tonumber(minDay) and days <= tonumber(maxDay) then
      else
        return false
      end
    end
    return true
  end
  return false
end

function showPopularRecommendMap(params)
  if params == "survival_map" then
    local hideData = getkv("PopularRecommend_today_hide_date")
    if hideData and os.date("%Y-%m-%d") == hideData then
      return false
    end
  end
  if IsNewbieWorld(getLastEnterWorldId()) then
    return false
  end
  if not GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() then
    GetInst("UIManager"):Open("PopularRecommend", {type = params})
    GetInst("UIManager"):GetCtrl("PopularRecommend"):Exit()
    return true
  end
  GetInst("UIManager"):Open("PopularRecommend", {type = params})
  return true
end

function WWW_file_cooperation()
  local file_name_, download_ = getLuaConfigFileInfo("cooperation")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.cooperation, WWW_file_server_cooperation_callback, "cdn")
end

frinds_points_activity = {}

function WWW_file_server_cooperation_callback(ret)
  if type(ret) == "table" then
    frinds_points_activity = ret
  end
  print("FrindsPointsActivity Refresh")
end

ns_garden = {}

function WWW_file_server_garden_callback(ret)
  Log("call WWW_file_server_garden_callback")
  print(ret)
  if not CheckIsLoadLocalConfig(get_game_lang()) then
    ns_garden = ret
    GoldenFruitDetailInterface:Init()
    return
  end
  local localname = "garden_" .. get_game_lang()
  local file_name_, download_ = getLuaConfigFileInfo(localname)
  
  local function callback(localdata)
    if not localdata or not next(localdata) then
      ns_garden = ret
    else
      ns_garden = localdata
    end
    GoldenFruitDetailInterface:Init()
  end
  
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s[localname], callback, "cdn")
end

function UpdateLoadingFrameMapDownload()
  local map = GetCurArchiveMapInfo("CurArchiveMap")
  print("UpdateLoadingFrameMapDownload2", map)
  if map then
    local btnState = GetMapDownloadBtnState(map)
    print("UpdateLoadingFrameMapDownload3", btnState.buttontype, btnState.progress)
    if btnState.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
      local progressbar = getglobal("LoadingFrameProgressBar")
      local value = btnState.progress / 200
      local text = getglobal("LoadingFrameText")
      text:SetText(GetS(1000010))
      value = value / 2
      progressbar:SetValue(value)
    end
  end
end

function getLoadingList()
  ns_loading_list = GetInst("LocalLanguageConfig"):GetByKey("loading_room_list") or {}
  for i = 1, #ns_loading_list do
    ns_loading_list[i].md5 = string.lower(ns_loading_list[i].md5 or "")
  end
  local loadingDir = "data/http/loading/"
  if not gFunc_isStdioDirExist(loadingDir) then
    gFunc_makeStdioDir(loadingDir)
  end
  ns_loading_state = getkv("ns_loading_state") or {}
  for k, v in pairs(ns_loading_state) do
    if gFunc_isStdioFileExist(v.path) then
      gFunc_deleteStdioFile(v.path)
      ns_loading_state[k] = nil
    end
  end
  local loadingCache = getkv("loadingCache") or {}
  if loadingCache and 0 < #loadingCache then
    local isExist, i = -1, 1
    while true do
      isExist = -1
      for j = 1, #ns_loading_list do
        if loadingCache[i].md5 == ns_loading_list[j].md5 then
          isExist = i
          break
        end
      end
      if isExist < 0 then
        if gFunc_isStdioFileExist(loadingCache[i].path) then
          gFunc_deleteStdioFile(loadingCache[i].path)
        end
        table.remove(loadingCache, i)
      elseif not gFunc_isStdioFileExist(loadingCache[i].path) then
        table.remove(loadingCache, i)
      else
        i = i + 1
      end
      if i > #loadingCache then
        break
      end
    end
  end
  setkv("loadingCache", loadingCache)
end

function Sort_Top_Bottom_Config(config)
  local server_data_ = config
  local topCount = 0
  local bottomCount = 0
  for i = 1, #server_data_ do
    if server_data_[i].top and server_data_[i].top == 1 then
      local config = server_data_[1 + topCount]
      server_data_[1 + topCount] = server_data_[i]
      server_data_[i] = config
      topCount = topCount + 1
    end
  end
  for i = #server_data_, 1, -1 do
    if server_data_[i].bottom and server_data_[i].bottom == 1 then
      local config = server_data_[#server_data_ - bottomCount]
      server_data_[#server_data_ - bottomCount] = server_data_[i]
      server_data_[i] = config
      bottomCount = bottomCount + 1
    end
  end
  return server_data_
end

function global_jump_ui(ui_id, params, string_code, params_ext)
  print("global_jump_ui", gDebugTraceback())
  if g_debug_ui == true or ui_id == nil or ui_id == "" then
    return
  end
  if 291 <= ui_id and ui_id <= 296 then
    params = string.sub(tostring(ui_id), -1)
    ui_id = 29
  end
  if g_jump_ui_switch[ui_id] then
    if ui_id == 17 then
      g_from_activity_ui_open_account_manager_ui = 1
    else
      g_from_activity_ui_open_account_manager_ui = 0
    end
    g_jump_ui_switch[ui_id](params, string_code, params_ext)
  else
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    if 100 < ui_id and ui_id <= 120 then
      OpenMarketActivityFrame()
      jump_MAFFuli_OnClick(ui_id - 100)
    elseif 200 < ui_id and ui_id <= 250 then
      ActivityMainCtrl:AntiActive()
      getglobal("MiniWorksFrame"):Show()
      MiniworksGotoLabel(4)
      JumpToTopicByIndex(ui_id - 200)
    elseif 300 < ui_id and ui_id < 310 then
      ActivityMainCtrl:AntiActive()
      ShopJumpTabView(shoptabDta.advert)
      if GetInst("UIManager"):GetCtrl("ShopAdvert") then
        GetInst("UIManager"):GetCtrl("ShopAdvert"):ChangeTab(ui_id - 300)
      end
    elseif ui_id == 393 then
      ActivityMainCtrl:AntiActive()
      MiniLobbyFrameCenterHomeChest_OnClick()
    elseif 400 < ui_id and ui_id <= 450 then
      jumpOfficialRewardByAction(ui_id)
    elseif 500 <= ui_id and ui_id < 800 then
      ActivityMainCtrl:AntiActive()
      ShopJumpTabView(shoptabDta.skinLib)
      if GetInst("UIManager"):GetCtrl("ShopSkinLib") then
        GetInst("UIManager"):GetCtrl("ShopSkinLib"):JumpToSkinDisplay(ui_id - 500)
      end
      if GetInst("UIManager"):GetCtrl("ShopSkinDisplay") then
        GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):ChangeSkinBtnClicked()
      end
    elseif 100000 <= ui_id then
      JumpToTopicBefore()
      JumpToTopicByID(ui_id)
    else
      Log("ERROR: unhandle btn_goto_type=" .. ui_id)
    end
  end
end

function JumpToTopicBefore()
  ActivityMainCtrl:AntiActive()
  MiniworksGotoLabel(4)
  getglobal("MiniWorksFrame"):Show()
end

function IsNeedShowDeepLink(callback)
  print("excute IsNeedShowDeeplink0")
  
  local function backResult(bDeeplink)
    if callback then
      callback(bDeeplink)
    end
  end
  
  local function CheckDeeplinkAbTest()
    if not ClientCurGame:isInGame() then
      if ABTestMgr.IsABHitExpAccount then
        local bTarget = ABTestMgr.IsABHitExpAccount("exp_oversea_gf_home_deeplink")
        backResult(bTarget)
      else
        backResult(false)
      end
    else
      backResult(false)
    end
  end
  
  if not t_autojump_service or not t_autojump_service.deeplink.type == "deeplink" or not t_autojump_service.deeplink.cid then
    t_autojump_service.checkScheme()
  end
  if t_autojump_service and t_autojump_service.deeplink.type == "deeplink" and t_autojump_service.deeplink.cid then
    CheckDeeplinkAbTest()
  else
    backResult(false)
  end
end

function GetIsNewMachine(endSecond, startSecond)
  endSecond = endSecond or 86400
  startSecond = startSecond or 0
  local device_time = get_device_firsttime()
  local now_time = getServerTime() or os.time()
  local dis_time = now_time - device_time
  local startTime = startSecond
  local endTime = endSecond
  if dis_time < startTime or dis_time > endTime then
    DebugGuideLog("\229\136\164\230\150\173\230\152\175\229\144\166\228\184\186\230\150\176\232\174\190\229\164\135-\230\151\167\232\174\190\229\164\135")
    return false
  end
  DebugGuideLog("\229\136\164\230\150\173\230\152\175\229\144\166\228\184\186\230\150\176\232\174\190\229\164\135-\230\150\176\232\174\190\229\164\135")
  return true
end

function uu.formatLeftTime(left_)
  local ret = ""
  if left_ then
    local left_num_ = 1
    if 86400 < left_ then
      left_num_ = math.floor(left_ / 86400)
      ret = GetS(70421, left_num_) .. " Days"
    elseif 3600 < left_ then
      left_num_ = math.floor(left_ / 3600)
      ret = GetS(70421, left_num_) .. " H"
    elseif 0 < left_ then
      left_num_ = math.ceil(left_ / 60)
      ret = GetS(70421, left_num_) .. " Min"
    else
      ret = GetS(70421, 0)
    end
  else
    ret = GetS(70421, 0)
  end
  return ret
end

standReportGameOpenMapParam = {}
standReportDetailMapParam = {}
standReportGameEnterCategoryId = ""
standReportGameEnterEventId = ""
standReportHomePageEnterGameParam = false
standReportFpsCid = nil

function reportGameJoinCall(index, roomDesc, appendTb)
  inGameReportMgr:GetInst():beginReportScheduler()
  local standReportGameJoinParam = GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eCachForGameJoinReport)
  local tb = {}
  if type(standReportGameJoinParam) == "table" then
    tb = standReportGameJoinParam
  else
    tb.sceneid = "_"
    tb.cardid = "_"
    tb.compid = "_"
  end
  local cid = "0"
  local room_id = ""
  if roomDesc then
    local rpt = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
    tb.standby1 = rpt.standby1 or tb.standby1
    tb.standby2 = rpt.standby2 or tb.standby2
    tb.standby3 = rpt.standby3 or tb.standby3
    tb.cid = tostring(rpt.cid or tb.cid or "0")
    room_id = rpt.standby2 or ""
  else
    tb.cid = "0"
  end
  if appendTb and (not room_id or room_id == "" or room_id == "0") then
    room_id = tostring(appendTb.room_id) or ""
  end
  cid = tb.cid
  tryReport_JoinByInvite_success({cid = cid})
  standReportFpsCid = tb.cid
  if index == 1 then
    if t_autojump_service and t_autojump_service.deeplink.standby1 and tonumber(cid) == tonumber(t_autojump_service.deeplink.cid) then
      local reportMsg = {
        cid = t_autojump_service.deeplink.cid,
        standby1 = t_autojump_service.deeplink.standby1,
        standby2 = ""
      }
      if getglobal("MiniContent") and getglobal("MiniContent"):IsShown() then
        standReportEvent("10001", "CHANNEL_USER_POP", "Join_button", "game_join_1", reportMsg)
      else
        standReportEvent("9999", "CHANNEL_USER_POP", "Join_button", "game_join_1", reportMsg)
      end
    elseif GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame") and GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):GetIsTransition() then
      GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):MultiplayerReport("game_join_1", reportMsg)
    elseif standReportHomePageEnterGameParam then
      local reportMsg = GetGameJoinReportEventParam(roomDesc)
      standReportEvent("10001", standReportGameEnterCategoryId, standReportGameEnterEventId, "game_join_1", reportMsg)
      standReportHomePageEnterGameParam = false
    elseif GetInst("MiniUIGuideMgr"):GetEnterFromV3Maptype() then
      local eveTable = deep_copy_table(GetInst("MiniUIGuideMgr"):GetReportTable())
      local standby1_1 = "1"
      local standby1_2 = "1"
      if roomDesc.connect_mode then
        standby1_1 = tostring(roomDesc.connect_mode + 1)
      end
      if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
        standby1_2 = 4
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra and t_extra.platform then
          if t_extra.platform == 1 then
            standby1_2 = 3
          else
            standby1_2 = 2
          end
        end
      end
      eveTable.standby1 = standby1_1 .. tostring(standby1_2)
      standReportEvent(3910, "NEW_PLAYER_CONTENT", "prefer_label", "game_join_1", eveTable)
    elseif GetInst("MiniUIGuideMgr"):GetEnterFromV2Maptype() then
      local standby1_1 = "1"
      local standby1_2 = "1"
      if roomDesc.connect_mode then
        standby1_1 = tostring(roomDesc.connect_mode + 1)
      end
      if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
        standby1_2 = 4
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra and t_extra.platform then
          if t_extra.platform == 1 then
            standby1_2 = 3
          else
            standby1_2 = 2
          end
        end
      end
      local eveTable = {}
      eveTable.standby1 = standby1_1 .. tostring(standby1_2)
      eveTable.standby2 = room_id
      eveTable.standby3 = table.concat({
        AccountManager:getSelfPing(),
        roomDesc.maxplayers,
        roomDesc.nplayers
      }, "#")
      eveTable.cid = cid
      eveTable.ctype = ""
      standReportEvent(3910, "NEW_GUIDE_CREATE_WORLD", "popup", "game_join_1", eveTable)
    elseif GetInst("MiniUIGuideMgr"):GetEnterFromMapPopup() then
      local standby1_1 = "1"
      local standby1_2 = "1"
      if roomDesc.connect_mode then
        standby1_1 = tostring(roomDesc.connect_mode + 1)
      end
      if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
        standby1_2 = 4
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra and t_extra.platform then
          if t_extra.platform == 1 then
            standby1_2 = 3
          else
            standby1_2 = 2
          end
        end
      end
      local eveTable = {}
      eveTable.standby1 = standby1_1 .. tostring(standby1_2)
      standReportEvent(3910, "NEW_PLAYER_MAP", "prefer_label", "game_join_1", eveTable)
    else
      standReportEvent(tb.sceneid, tb.cardid, tb.compid, "game_join_1", tb)
    end
    t_autojump_service.deeplink.standby1 = nil
  elseif index == 2 then
    if t_autojump_service and t_autojump_service.deeplink.standby1 and tonumber(cid) == tonumber(t_autojump_service.deeplink.cid) then
    elseif GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame") and GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):GetIsTransition() then
    elseif standReportHomePageEnterGameParam then
      standReportHomePageEnterGameParam = false
    end
    t_autojump_service.deeplink.standby1 = nil
  end
  standReportGameExitParam = {cid = cid}
  beginGameJoinInCallback = true
  if not GetInst("SocialHallDataMgr"):IsSocialMap(roomDesc and roomDesc.aid or 0) then
    GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eCachForGameJoinReport)
  end
  threadpool:work(function()
    CheckNoviceTaskIsOpenningInGame()
    threadpool:wait(5)
    GetInst("UserTaskInterface"):UserTaskEventReport("OnlineMapCount", 1)
    if GetInst("ComeBackSysConfig"):IsNeedReportEvent(4) then
      GetInst("ComeBackSysConfig"):RequestEvent(4)
    end
    local task = GetInst("UserTaskDataManager"):GetInCompleteNationalMission(25)
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc and task and task.specify_map == worldDesc.fromowid then
      local param = {}
      param.event = 25
      GetInst("UserTaskDataManager"):ReqNationalMissionEvent(param)
    end
    GetInst("UserTaskInterface"):UserTaskEventReport("MapEnter", 1)
    local fromOwid = G_GetFromMapid()
    if "number" == type(fromOwid) then
      GetInst("UserTaskInterface"):PlayerEnterGame(fromOwid)
    else
      GetInst("UserTaskInterface"):PlayerEnterGame()
    end
  end)
  g_setDatasForCrashReport(nil, cid)
end

g_check_player_with_friend_timer_id = nil
g_is_finish_task = false

function FinishPlayerWithFriendTask()
  print("hanwo>>\229\165\189\229\143\139\228\187\187\229\138\161 \230\163\128\230\181\139\228\184\142\229\165\189\229\143\139\232\129\148\230\156\186\228\187\187\229\138\161")
  
  local function check_finish_task(num)
    print("hanwo>>\229\165\189\229\143\139\228\187\187\229\138\161 aaa num=", num)
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo and IsMyFriend(briefInfo.uin) and not g_is_finish_task then
        g_is_finish_task = true
        print("hanwo>>\229\165\189\229\143\139\228\187\187\229\138\161 aaa \229\174\140\230\136\144\228\184\142\229\165\189\229\143\139\232\129\148\230\156\186\228\187\187\229\138\161")
        GetInst("UserTaskInterface"):UserTaskEventReport("OnlineMapWithFriend", 1)
        break
      end
    end
  end
  
  local num = ClientCurGame and ClientCurGame.getNumPlayerBriefInfo and ClientCurGame:getNumPlayerBriefInfo() or 0
  print("hanwo>>\229\165\189\229\143\139\228\187\187\229\138\161 num=", num)
  if num <= 0 then
    if g_check_player_with_friend_timer_id then
      GetInst("MiniUIScheduler"):unreg(g_check_player_with_friend_timer_id)
    end
    g_check_player_with_friend_timer_id = GetInst("MiniUIScheduler"):regGloabel(function()
      local num = ClientCurGame and ClientCurGame.getNumPlayerBriefInfo and ClientCurGame:getNumPlayerBriefInfo() or 0
      print("hanwo>>\229\165\189\229\143\139\228\187\187\229\138\161 bbb num=", num, ",timerId=", g_check_player_with_friend_timer_id)
      if 0 < num then
        check_finish_task(num)
        GetInst("MiniUIScheduler"):unreg(g_check_player_with_friend_timer_id)
        g_check_player_with_friend_timer_id = nil
        print("hanwo>>\229\165\189\229\143\139\228\187\187\229\138\161 bbb \229\129\156\230\173\162\229\174\154\230\151\182\229\153\168")
      end
    end, 5, 15, nil, false)
  else
    check_finish_task(num)
  end
end

function CheckNoviceTaskIsOpenningInGame()
  Is_EnGame = true
  if getglobal("NoviceTask") and getglobal("NoviceTask"):IsShown() then
    DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161 CheckNoviceTaskIsOpenningInGame \230\137\147\229\188\128\228\186\134\230\150\176\230\137\139\230\139\141\232\132\184 Is_OpenPailian:", Is_OpenPailian)
    local ctrl = GetInst("UIManager"):GetCtrl("NoviceTask")
    if ctrl then
      if ctrl.closeActivityMain then
        ctrl:closeActivityMain()
      end
      setkv("ShowNoviceTaskPanel", 1)
      Is_OpenPailian = false
    else
      DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161 CheckNoviceTaskIsOpenningInGame NoviceTaskCtrl is nil")
    end
  else
    DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161 CheckNoviceTaskIsOpenningInGame \230\178\161\230\156\137\230\137\147\229\188\128\230\150\176\230\137\139\230\139\141\232\132\184 Is_OpenPailian:", Is_OpenPailian)
  end
  if Is_OpenPailian then
    Is_OpenPailian = false
    DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161 CheckNoviceTaskIsOpenningInGame \228\184\139\230\172\161\232\191\155\229\133\165\233\166\150\233\161\181\233\135\141\230\150\176\229\136\164\230\150\173\230\152\175\229\144\166\230\139\141\232\132\184")
  end
end

function GetGameJoinReportEventParam(roomDesc)
  if not roomDesc then
    return standReportGameOpenMapParam
  end
  local roomType = GetGameJoinReportEventStandby1(roomDesc)
  local roomName = ""
  if roomDesc.owneruin then
    roomName = getShortUin(roomDesc.owneruin)
  elseif roomDesc._k_ then
    roomName = roomDesc._k_
  end
  local tb = {}
  tb.standby1 = roomType
  tb.standby2 = roomName
  print("\229\138\160\229\133\165\229\156\176\229\155\190\228\184\138\230\138\165", tb, JSON:encode(tb))
  return tb
end

function GetGameJoinReportEventStandby1(roomDesc)
  if not roomDesc then
    return
  end
  local cid = "0"
  local stanby1_1 = ""
  local stanby1_2 = "1"
  if roomDesc then
    if roomDesc.fromowid and roomDesc.fromowid > 0 then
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
  print("standby1====", stanby1_1 .. stanby1_2)
  return stanby1_1 .. stanby1_2
end

function hidden_lang_list()
  if g_hidden_lang_list then
    return g_hidden_lang_list
  end
  if not ns_version.lang_switch then
    return {}
  end
  g_hidden_lang_list = {}
  for k, v in pairs(ns_version.lang_switch) do
    if v.open == 0 then
      table.insert(g_hidden_lang_list, k)
    elseif v.open == 1 and not check_apiid_ver_conditions_shop(v) then
      table.insert(g_hidden_lang_list, k)
    end
  end
  print("hidden_lang_list g_hidden_lang_list = ", g_hidden_lang_list)
  return g_hidden_lang_list
end

function reportGameOpenNativeCall(cid)
  local tb = {}
  local standReportGameOpenParam = GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eCachForGameOpenReport)
  if type(standReportGameOpenParam) == "table" then
    tb = standReportGameOpenParam
  end
  tb.cid = cid
  if tb.standby1 == nil and AccountManager and AccountManager.findWorldDesc then
    local worldDesc = AccountManager:findWorldDesc(cid)
    if worldDesc then
      local standby1 = ""
      standby1 = standby1 .. isMapOwner(worldDesc)
      local t = AccountManager:getMultiPlayer()
      if AccountManager and AccountManager:getMultiPlayer() == 0 then
        standby1 = standby1 .. "1"
      else
        standby1 = standby1 .. "2"
      end
      standby1 = standby1 .. getMapWorldType(worldDesc)
      tb.standby1 = standby1
    end
  end
  local start_orig = 1
  if tb.sceneid == nil then
    local standReportGameJoinParam = GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eCachForGameJoinReport)
    if standReportGameJoinParam then
      start_orig = 2
      tb.sceneid = standReportGameJoinParam.sceneid
      tb.cardid = standReportGameJoinParam.cardid
      tb.compid = standReportGameJoinParam.compid
    else
      tb.sceneid = "_"
      tb.cardid = "_"
      tb.compid = "_"
    end
    GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eCachForGameJoinReport)
  end
  standReportFpsCid = cid
  if standReportHomePageEnterGameParam then
    standReportHomePageEnterGameParam = false
  else
    if IsNewbieWorld(cid) then
      if GetInst("OverseaGuideMgr"):GetReportType() == 0 then
        tb.sceneid = "4"
        tb.cardid = "MINI_MAPINFO_UPLOAD_DETAIL"
        tb.compid = "Continue"
      else
        tb.sceneid = "402"
        tb.cardid = "MINI_CREATEWORLD__NORMALMODE_1"
        tb.compid = "Startgame"
      end
      tb.standby1 = "118"
    end
    if t_autojump_service and t_autojump_service.deeplink.standby1 and tonumber(cid) == tonumber(t_autojump_service.deeplink.cid) then
      local reportMsg = {
        cid = t_autojump_service.deeplink.cid,
        standby1 = t_autojump_service.deeplink.standby1,
        standby2 = ""
      }
      standReportEvent("9999", "CHANNEL_USER_POP", "Join_button", "game_open", reportMsg)
      GetInst("ReportGameDataManager"):NewGameLoadParam("9999", "CHANNEL_USER_POP", "Join_button")
      t_autojump_service.deeplink.standby1 = nil
    else
      local sceneid = tb.sceneid
      local cardid = tb.cardid
      local compid = tb.compid
      if GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame") and GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):GetIsTransition() then
        GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):MultiplayerReport("game_open", tb)
        GetInst("ReportGameDataManager"):NewGameLoadParam(sceneid or "", cardid or "", compid or "")
      elseif GetInst("MiniUIGuideMgr"):GetEnterFromV3Maptype() then
        local standby1 = ""
        local extraDataParams = deep_copy_table(getGameRunningParams(cid))
        local mapOwner = 1
        if extraDataParams.is_map_owner == 0 then
          mapOwner = 2
        end
        local worldInfo = AccountManager:findWorldDesc(cid)
        local gameMode = worldInfo.worldtype or worldInfo.gameLabel or 0
        if IsNewbieWorld(cid) then
          gameMode = 8
        end
        local stanby1_1 = tostring(mapOwner)
        local stanby1_2 = tostring(extraDataParams.players)
        local stanby1_3 = tostring(gameMode)
        standby1 = stanby1_1 .. stanby1_2 .. stanby1_3
        local eveTable = deep_copy_table(GetInst("MiniUIGuideMgr"):GetReportTable())
        eveTable.standby1 = standby1
        standReportEvent(3910, "NEW_PLAYER_CONTENT", "prefer_label", "game_open", eveTable)
        GetInst("ReportGameDataManager"):NewGameLoadParam("3910", "NEW_PLAYER_CONTENT", "prefer_label")
      elseif GetInst("MiniUIGuideMgr"):GetEnterFromV2Maptype() then
        local extraDataParams = deep_copy_table(getGameRunningParams(cid))
        local mapOwner = 1
        if extraDataParams.is_map_owner == 0 then
          mapOwner = 2
        end
        local worldInfo = AccountManager:findWorldDesc(cid)
        local gameMode = worldInfo.worldtype or worldInfo.gameLabel or 0
        if IsNewbieWorld(cid) then
          gameMode = 8
          cid = GetOverseaGuideMapId()
        end
        local stanby1_1 = tostring(mapOwner)
        local stanby1_2 = tostring(extraDataParams.players)
        local stanby1_3 = tostring(gameMode)
        local standby1 = stanby1_1 .. stanby1_2 .. stanby1_3
        local eveTable = {}
        eveTable.standby1 = standby1
        eveTable.standby2 = extraDataParams.room_id
        eveTable.cid = cid
        eveTable.ctype = ""
        standReportEventWithLog(3910, "NEW_GUIDE_CREATE_WORLD", "popup", "game_open", eveTable)
        GetInst("ReportGameDataManager"):NewGameLoadParam("3910", "NEW_GUIDE_CREATE_WORLD", "popup")
      elseif GetInst("MiniUIGuideMgr"):GetEnterFromMapPopup() then
        local extraDataParams = deep_copy_table(getGameRunningParams(cid))
        local mapOwner = 1
        if extraDataParams.is_map_owner == 0 then
          mapOwner = 2
        end
        local worldInfo = AccountManager:findWorldDesc(cid)
        local gameMode = worldInfo.worldtype or worldInfo.gameLabel or 0
        if IsNewbieWorld(cid) then
          gameMode = 8
          cid = GetOverseaGuideMapId()
        end
        local stanby1_1 = tostring(mapOwner)
        local stanby1_2 = tostring(extraDataParams.players)
        local stanby1_3 = tostring(gameMode)
        local standby1 = stanby1_1 .. stanby1_2 .. stanby1_3
        local eveTable = {}
        eveTable.standby1 = standby1
        standReportEventWithLog(3910, "NEW_PLAYER_MAP", "prefer_label", "game_open", eveTable)
        GetInst("ReportGameDataManager"):NewGameLoadParam("3910", "NEW_PLAYER_MAP", "prefer_label")
      elseif GetInst("MiniUIGuideMgr"):GetEnterFromCreateRole() then
        tb.sceneid = "3910"
        tb.cardid = "NEW_GUIDE_ROLE_PAGE"
        tb.compid = "GuideQuestion"
        standReportEvent(3910, "NEW_GUIDE_ROLE_PAGE", "GuideQuestion", "game_open", tb)
        GetInst("ReportGameDataManager"):NewGameLoadParam("3910", "NEW_GUIDE_ROLE_PAGE", "GuideQuestion")
      elseif GetInst("OverseaGuideMgr"):IsGuideOver() then
        standReportEvent("420", "MINI_NEW_GUIDE_MODE", "Guide_Finish_Trans", "game_open", tb)
        GetInst("ReportGameDataManager"):NewGameLoadParam("402", "MINI_CREATEWORLD__NORMALMODE_1", "Startgame")
      else
        standReportEvent(sceneid or "", cardid or "", compid or "", "game_open", tb)
      end
      if tb.isReportAppsFlyer then
        ReportEventToAppsFlyer(sceneid or "", cardid or "", compid or "", "game_open")
        tb.isReportAppsFlyer = nil
      end
    end
  end
  ReportGameLoadNativeCall(cid, true)
  standReportGameExitParam = {cid = cid}
  if GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame") and GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):GetIsTransition() then
    if GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):GetIsPlaybthClick() then
      setReportParamsCache(1003, "MAP_QUICK_SWITCH", "popup", "game_active")
    else
      setReportParamsCache(1003, "MAP_QUICK_SWITCH", "panel_button", "game_active")
    end
  end
  GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eCachForGameOpenReport)
  newlobby_SaveMapHistory(cid)
  beginGameOpenInCallback = true
  threadpool:work(function()
    CheckNoviceTaskIsOpenningInGame()
    threadpool:wait(5)
    GetInst("UserTaskInterface"):UserTaskEventReport("MapEnter", 1)
    local fromOwid = G_GetFromMapid()
    if "number" == type(fromOwid) then
      GetInst("UserTaskInterface"):PlayerEnterGame(fromOwid)
    else
      GetInst("UserTaskInterface"):PlayerEnterGame()
    end
    local task = GetInst("UserTaskDataManager"):GetInCompleteNationalMission(25)
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc and task and task.specify_map == worldDesc.fromowid then
      local param = {}
      param.event = 25
      GetInst("UserTaskDataManager"):ReqNationalMissionEvent(param)
    end
  end)
  playerEnterRoomRecordFps()
  inGameReportMgr:GetInst():beginReportScheduler()
  g_setDatasForCrashReport(nil, cid)
end

function SafeSetAndGetABTestMapRoom()
  local rets = {
    false,
    false,
    false,
    false
  }
  if ABTestMgr.IsABHitExpAccount then
    if ABTestMgr.IsABHitExpAccount("exp_gf_hall_ui") then
      rets[1] = true
    end
    if ABTestMgr.IsABHitExpAccount("exp_gf_hall_ai") then
      rets[1] = true
      rets[2] = true
    end
    if ABTestMgr.IsABHitExpAccount("exp_gf_hall_ui_random") then
      rets[1] = true
      rets[3] = true
    end
    if ABTestMgr.IsABHitExpAccount("exp_gf_hall_lock_pos") then
      rets[1] = true
      rets[4] = true
    end
    if ABTestMgr.IsABHitExpAccount("exp_gf_hall_ui_ai_random") then
      rets[1] = true
      rets[2] = true
      rets[3] = true
    end
    if ABTestMgr.IsABHitExpAccount("exp_gf_hall_ai_lock_pos") then
      rets[1] = true
      rets[4] = true
    end
  end
  return rets[1], rets[2], rets[3], rets[4]
end

function SafeCheckMapRoomQuickMatchAiAb()
  local swA, _, _, swD = SafeSetAndGetABTestMapRoom()
  return swA and swD
end

function ReportFirstCreateRoleEventToAppFlyer()
  if gIsNewMachine then
    StatisticsTools:appsFlyer("character_success_click")
    print("AppFlyerEvent character_success_click report_success")
    return
  end
  print("AppFlyerEvent character_success_click isNewMachine ", isNewMachine)
  if gIsNewMachine then
    StatisticsTools:appsFlyer("character_success_click")
    print("AppFlyerEvent character_success_click report_success")
  end
end

local excludeEventTable = {
  "game_join_2",
  "game_join_failed_2"
}

local function isExcludeEvent(event)
  for key, var in ipairs(excludeEventTable) do
    if var == event then
      return true
    end
  end
  return false
end

local _last_report_info = {}

local function _SaveLastReportInfo(sID)
  local isChange = false
  sID = sID or ""
  if sID ~= "" then
    if _last_report_info.sID ~= sID then
      isChange = true
    end
    _last_report_info = {sID = sID}
  end
  return isChange
end

function standReportEvent(sID, cID, oID, event, eventTb)
  if isExcludeEvent(event) then
    return
  end
  SetIp()
  if IsStandAloneMode() and oID and not string.find(oID, "offline") then
    return
  end
  if not MiniStandInData then
    return
  end
  if event == "View" then
    event = "view"
  elseif event == "Click" then
    event = "click"
  end
  if event == "MapDownload" then
    event = map_download
  end
  local data = MiniStandInData()
  data.sceneInfo.scene_id = sID or ""
  data.sceneInfo.card_id = cID or ""
  data.eventinfo.comp_id = oID or ""
  data.eventinfo.event_code = event or ""
  data.eventinfo.event_code = string.lower(data.eventinfo.event_code)
  if type(eventTb) ~= "table" then
    eventTb = nil
  end
  eventTb = eventTb or {}
  if eventTb.cid and IsGuideMap and IsGuideMap(eventTb.cid) then
    eventTb.cid = GetOverseaGuideMapId()
  end
  for key, value in pairs(G_Report_Append_Datas) do
    if eventTb[key] == nil then
      eventTb[key] = value
    end
  end
  for key, value in pairs(eventTb) do
    if type(value) == "table" then
      value = CJson.encode(value)
    end
    data.eventinfo[key] = value
  end
  if event == "cloud_join" and data.eventinfo.lua_game_session_id == "" then
    data.eventinfo.lua_game_session_id = g_game_session_id or get_game_session_id()
  end
  if event == "cloud_join" and data.eventinfo.lua_game_session_id == nil then
    data.eventinfo.lua_game_session_id = g_game_session_id or get_game_session_id()
  end
  print("standReportEvent: ", sID, cID, oID, event, CJson.encode(eventTb))
  local log_id
  if ReportMgr and ReportMgr.standReport then
    log_id = ReportMgr:standReport(data)
  end
  if event == "map_download" and eventTb.cid then
    reportMapDownloadEvent(eventTb.cid, "download_begin", sID, cID, oID, eventTb)
  end
  set_log_id(log_id)
  set_scene_id(data.sceneInfo.scene_id)
  reportImmediatelyCheck(tonumber(sID), cID, oID, event)
  return log_id
end

function if_open_rent_server()
  return false
end

local function getNoticeCloseBtnStartShow()
  local cfg = CanViewNoticeLoadNotice.cfg[1]
  local properties = cfg.properties
  local isShow = true
  isShow = isShow and properties.popupSwitch
  if properties.closeSecond and properties.closeSecond > 0 then
    isShow = false
  end
  return isShow
end

function LoadingNotice()
  local cfg = CanViewNoticeLoadNotice.cfg[1]
  if not cfg then
    return
  end
  local properties = cfg.properties
  MiniLog("call LoadingNotice")
  if not CanViewNoticeLoadNotice.cfg or #CanViewNoticeLoadNotice.cfg > 0 then
  end
  if IsStandAloneMode() then
    print("\229\141\149\230\156\186\230\168\161\229\188\143\228\184\141\229\188\185\229\133\172\229\145\138")
    return
  else
    if GetInst("MiniUIManager"):IsShown("CreateRoleWithSkinMain") then
      print("\229\136\155\232\167\146\233\161\181\228\184\141\229\188\185\229\133\172\229\145\138")
      return
    end
    if IsUIFrameShown("MiniLobbyFrame") or IsUIFrameShown("lobbyMapArchiveList") or IsUIFrameShown("RoomFrame") then
      if not GetInst("MiniUIGuideMgr"):IsU1PrimaryGuideFinish() then
        print("\229\164\167\229\142\133\227\128\129\229\173\152\230\161\163\228\184\173\229\191\131\227\128\129\232\129\148\230\156\186\229\164\167\229\142\133\233\161\181\233\157\162-\229\188\149\229\175\188\230\156\170\229\174\140\230\136\144\228\184\141\229\188\185\229\133\172\229\145\138")
        return
      end
    elseif GetInst("MainV2Config"):isUseMainV2() and (GetInst("MiniUIManager"):IsShown("MainV2LobbyCtrl") or GetInst("MiniUIManager"):IsShown("MapArchiveListAutoGen") or GetInst("MiniUIManager"):IsShown("GameHallMainAutoGen")) and not GetInst("MiniUIGuideMgr"):IsU1PrimaryGuideFinish() then
      print("\230\150\176\233\166\150\233\161\181\229\164\167\229\142\133\227\128\129\229\173\152\230\161\163\228\184\173\229\191\131\227\128\129\232\129\148\230\156\186\229\164\167\229\142\133\233\161\181\233\157\162-\229\188\149\229\175\188\230\156\170\229\174\140\230\136\144\228\184\141\229\188\185\229\133\172\229\145\138")
      return
    end
  end
  getglobal("GameNoticeFrame"):Show()
  local btnText = getglobal("GameNoticeFrameCenterBtnText")
  local title = getglobal("GameNoticeFrameTitleFrameName")
  local content = CanViewNotice:GetContent(cfg) or ""
  Log("call LoadingNotice" .. content)
  getglobal("NoticeContentBoxContent"):SetText("", 61, 69, 70)
  if getNoticeCloseBtnStartShow() then
    getglobal("GameNoticeFrameCloseBtn"):Show()
  else
    getglobal("GameNoticeFrameTitleFrameBkgClose"):Hide()
    getglobal("GameNoticeFrameCloseBtn"):Hide()
  end
  title:SetText(GetS(228))
  LoadingNoticeBtnCountdown()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushNoMvcUIViewTemplateToHistory("GameNoticeFrame")
  end
end

function LoadingNoticeBtnCountdown()
  local cfg = CanViewNoticeLoadNotice.cfg[1]
  local properties = cfg.properties
  getglobal("GameNoticeFrameCenterBtnText"):SetText(GetS(430))
  if properties.closeSecond then
    getglobal("GameNoticeFrameCenterBtn"):Disable()
    threadpool:work(function()
      getglobal("GameNoticeFrameCenterBtnText"):SetText(GetS(430) .. "(" .. properties.closeSecond .. ")")
      while properties.closeSecond > 0 do
        properties.closeSecond = properties.closeSecond - 1
        threadpool:wait(1)
        getglobal("GameNoticeFrameCenterBtnText"):SetText(GetS(430) .. "(" .. properties.closeSecond .. ")")
      end
      if properties.loadSwitch == 1 then
        getglobal("GameNoticeFrameTitleFrameBkgClose"):Show()
        getglobal("GameNoticeFrameCloseBtn"):Show()
      end
      getglobal("GameNoticeFrameCenterBtn"):Enable()
      getglobal("GameNoticeFrameCenterBtnText"):SetText(GetS(430))
    end)
  end
end

function GameNoticeFrame_OnUpdate()
  local cfg = CanViewNoticeLoadNotice.cfg[1]
  Log("call GameUpdateFrame_OnUpdate")
  if IsNotSetUpdateContent then
    getglobal("NoticeContentBox"):resetOffsetPos()
    getglobal("NoticeContentBoxContent"):clearHistory()
    getglobal("NoticeContentBoxContent"):Clear()
    local content = CanViewNotice:GetContent(cfg)
    getglobal("NoticeContentBoxContent"):SetText(content, 61, 69, 70)
    local lines = getglobal("NoticeContentBoxContent"):GetTextLines()
    if 0 < lines then
      IsNotSetUpdateContent = false
      local lines = getglobal("NoticeContentBoxContent"):GetTextLines()
      if lines <= 14 then
        getglobal("NoticeContentBoxPlane"):SetSize(890, 561)
        getglobal("NoticeContentBoxContent"):SetSize(890, 561)
      else
        getglobal("NoticeContentBoxPlane"):SetSize(890, 561 + (lines - 14) * 27)
        getglobal("NoticeContentBoxContent"):SetSize(890, 561 + (lines - 14) * 27)
      end
    end
  end
end

function GameNoticeFrame_OnShow()
  standReportEvent(10000, "ANNOUNCE_POPUP", "", "view")
end

function GameNoticeFrameClose_OnClick()
  getglobal("GameNoticeFrame"):Hide()
  IsNotSetUpdateContent = true
end

function GameNoticeContent_OnClick()
  local cfg = CanViewNoticeLoadNotice.cfg[1]
  local properties = cfg.properties
  if properties.jump.buttonLinkUrl ~= "" then
    open_http_link(properties.jump.buttonLinkUrl)
  end
end

function GameNoticeFrameCenterBtn_OnClick()
  local cfg = CanViewNoticeLoadNotice.cfg[1]
  local properties = cfg.properties
  if properties and properties.popCount == 0 and properties.jump.imageLinkUrl ~= "" then
    open_http_link(properties.jump.imageLinkUrl)
  else
    getglobal("GameNoticeFrame"):Hide()
    IsNotSetUpdateContent = true
  end
  standReportEvent(10000, "ANNOUNCE_POPUP", "Continue", "click")
end

function OnScriptEventCall(eventType, funcName)
  if eventType == 4 then
    print("onBtnClickBase-funcName=", eventType, funcName)
    CheckEventNeedUploadAppsFlyer(funcName)
  end
end

g_jump_ui_switch[32] = nil
g_jump_ui_switch[32] = function()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.gashapon)
end

function IsUseGooglePlayGoods()
  if not GetClientInfo():isAndroid() then
    return false
  end
  return InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("isGooglePay"):setSignature("()Z"):build():invokeStatic():getBoolean()
end

function isGooglePlayIdentical()
  if not GetClientInfo():isAndroid() then
    return false
  end
  return InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("isGooglePlayIdentical"):setSignature("()Z"):build():invokeStatic():getBoolean()
end

function GooglePlayGoodsInfoUp()
  if not IsUseGooglePlayGoods() then
    return nil
  end
  if GetInst("UIManager"):GetCtrl("ShopRecharge") then
    GetInst("UIManager"):GetCtrl("ShopRecharge"):UpPayInfo()
  end
end

function setScreenBright(value)
  GetIWorldConfig():setGameData("screenbright", value)
  UpdateScreenBright()
end

local reportNames = {
  ["10000-tech_login_page---app_active_second"] = "cl_App_Active_Socond",
  ["1003-GAME_OPEN_INFO-game_heartbeat-active"] = "cl_Game_Heartbeat_Active",
  ["48-MINI_MAP_DETAIL_1-MapDownload-click"] = "cl_MapDownload_Click",
  ["22-SHOP_RECHARGE-RechargeGear-click_first"] = "cl_RechargeGear_First",
  ["22-SHOP_RECHARGE-RechargeGear-click"] = "cl_RechargeGear"
}

function ReportEventToAppsFlyer(sID, cID, oID, event, pName1, param1, pName2, param2, pName3, param3)
  pName1 = pName1 or ""
  param1 = param1 or ""
  pName2 = pName2 or ""
  param2 = param2 or ""
  pName3 = pName3 or ""
  param3 = param3 or ""
  local eventName = string.format("%s-%s-%s-%s", sID or "" or "", cID or "", oID or "", event or "")
  if reportNames[eventName] then
    eventName = reportNames[eventName]
  end
  StatisticsTools:appsFlyer(eventName, pName1, param1, pName2, param2, pName3, param3)
  print("ReportEventToAppsFlyer:", eventName, pName1, param1, pName2, param2, pName3, param3)
end

function IsStandAloneMode(str)
  if AccountManager.check_standalone and AccountManager:check_standalone() then
    str = str or GetS(25832)
    return true
  end
  return false
end

function ReportEventToAppsFlyerEx(sID, cID, oID, event, paramsTb, isNeedAppendDays)
  paramsTb = paramsTb or {}
  local pName1 = paramsTb.pName1 or ""
  local param1 = paramsTb.param1 or ""
  local pName2 = paramsTb.pName2 or ""
  local param2 = paramsTb.param2 or ""
  local pName3 = paramsTb.pName3 or ""
  local param3 = paramsTb.param3 or ""
  local eventName = ""
  local activity_day = GetActivityDay()
  print("GetActivityDay activity_day = ", activity_day)
  if isNeedAppendDays then
    local targetDay = {
      {day = 1, desc = "_first"},
      {day = 2, desc = "_second"},
      {day = 3, desc = "_third"},
      {day = 7, desc = "_seventh"}
    }
    local bResult, desc = IsRetentionDay(targetDay)
    if bResult then
      eventName = string.format("%s-%s-%s-%s%s", sID or "" or "", cID or "", oID or "", event or "", desc or "")
      if reportNames[eventName] then
        eventName = reportNames[eventName]
      end
      StatisticsTools:appsFlyer(eventName, pName1, param1, pName2, param2, "activity_day", activity_day)
      print("ReportEventToAppsFlyerEx:", eventName, pName1, param1, pName2, param2, "activity_day", activity_day)
    end
  end
  eventName = string.format("%s-%s-%s-%s", sID or "" or "", cID or "", oID or "", event or "")
  if reportNames[eventName] then
    eventName = reportNames[eventName]
  end
  StatisticsTools:appsFlyer(eventName, pName1, param1, pName2, param2, "activity_day", activity_day)
  print("ReportEventToAppsFlyerEx:", eventName, pName1, param1, pName2, param2, "activity_day", activity_day)
end

function ReportEventToAppsFlyerByCharge(sID, cID, oID, event, chargeCount)
  if not chargeCount then
    return
  end
  local isFirstPay = false
  local totalMiniCoin = getkv("AppsFlyerTotalCharge")
  if totalMiniCoin and 0 < totalMiniCoin then
    totalMiniCoin = totalMiniCoin + chargeCount
    setkv("AppsFlyerTotalCharge", totalMiniCoin)
  else
    isFirstPay = true
    totalMiniCoin = chargeCount
    setkv("AppsFlyerTotalCharge", totalMiniCoin)
  end
  local reportParam = {
    pName1 = "af_revenue",
    param1 = chargeCount,
    pName2 = "total_gear",
    param2 = totalMiniCoin or 0
  }
  if isFirstPay then
    ReportEventToAppsFlyerEx(sID, cID, oID, event .. "_first", reportParam, false)
  end
  ReportEventToAppsFlyerEx(sID, cID, oID, event, reportParam, false)
end

function GetActivityDay()
  local saveFirstLoginTime = getkv(RETENTION_KEY_NAME, "retiontion", "10000")
  if not saveFirstLoginTime then
    return 1
  end
  local firstTime = os.date("!*t", saveFirstLoginTime)
  local curTime = os.date("!*t", os.time())
  print("GetActivityDay year cur=", curTime.year)
  print("GetActivityDay year first=", firstTime.year)
  if curTime.year == firstTime.year then
    return curTime.yday - firstTime.yday + 1
  else
    return (curTime.year - firstTime.year) * 365 + (curTime.yday - firstTime.yday + 1)
  end
end

function IsRetentionDay(dayNum)
  local tmp = {}
  if type(dayNum) == "string" then
    table.insert(tmp, dayNum)
  elseif type(dayNum) == "table" then
    tmp = dayNum
  end
  if not getkv(RETENTION_KEY_NAME, "retiontion", "10000") then
    local zoneTime = os.time()
    setkv(RETENTION_KEY_NAME, zoneTime, "retiontion", "10000")
    for k, v in pairs(tmp) do
      if v.day == 1 then
        return true, v.desc
      end
    end
    return false
  end
  local saveTime = getkv(RETENTION_KEY_NAME, "retiontion", "10000")
  local firstTime = os.date("!*t", saveTime)
  local curTime = os.date("!*t", os.time())
  if firstTime.year == curTime.year then
    local daysInterval = curTime.yday - firstTime.yday
    for k, v in pairs(tmp) do
      if v.day == daysInterval + 1 then
        return true, v.desc
      end
    end
  end
  return false
end

function open_http_link(url, actname, defaultType)
  print("open_http_link(): actname = ", actname)
  print("open_http_link(): before url = ", url)
  local url = url_addParams(url)
  url = string_trim(url)
  if actname then
    url = url .. "&" .. http_getS2Act(actname)
  end
  print("open_http_link(): after url =:", url)
  print("open_http_link(): defaultType =:", defaultType)
  if ZhaiYueActivity and ZhaiYueActivity.gameOnLineTaskNumber then
    ZhaiYueActivity:TriggerGamOnLine()
  end
  defaultType = defaultType or 2
  if GetClientInfo().OpenCommunityProcess and GetClientInfo():isPC() then
    GetClientInfo():setPause(true)
    local ret_ = GetClientInfo():OpenCommunityProcess(url, 1)
    if ret_ == 1 then
      g_openBrowserUrlAuth(url, defaultType)
    end
  else
    g_openBrowserUrlAuth(url, defaultType)
  end
end

version_ma_gate_list_data = {}
version_ma_gate_speed_min = 0.1
version_ma_gate_speed_accept = 0.5
version_ma_gate_test_limit = 3
version_ma_gate_record_task = {}

local function version_ma_gate_list_log(...)
end

local function version_ma_gate_record_kv_key(key)
  local env = GetIWorldConfig():getGameData("game_env") or 10
  return env .. "_version_ma_gate_record_" .. key
end

function check_version_ma_gate_list(ma_gate_list_)
  version_ma_gate_list_log("check_version_ma_gate_list")
  if type(ma_gate_list_) ~= "table" then
    return
  end
  version_ma_gate_speed_min = ma_gate_list_.speed and ma_gate_list_.speed / 1000 or version_ma_gate_speed_min
  version_ma_gate_list_log("version_ma_gate_speed_min", version_ma_gate_speed_min, ma_gate_list_.speed)
  version_ma_gate_speed_accept = ma_gate_list_.speed_accept and ma_gate_list_.speed_accept / 1000 or version_ma_gate_speed_accept
  version_ma_gate_list_log("version_ma_gate_speed_accept", version_ma_gate_speed_accept, ma_gate_list_.speed_accept)
  for key, gate_table in pairs(ma_gate_list_) do
    check_version_ma_gate_record(key)
  end
end

function check_version_ma_gate_record(key)
  local gate_ip_ = getkv(version_ma_gate_record_kv_key(key), nil, 10000)
  if gate_ip_ then
    version_ma_gate_list_log("check_version_ma_gate_record:", gate_ip_)
    version_ma_gate_record_task[key] = {}
    local url_ = gate_ip_ .. "/miniw/ping_gate?act=ping&cc=0&last=0&cost=0"
    url_ = url_addParams(url_)
    version_ma_gate_record_task[key].task_id = ns_http.func.rpc_string_raw(url_, check_version_ma_gate_record_callback, {check_key = key, gate_ip = gate_ip_})
  else
    version_ma_gate_list_ping(key)
  end
end

function check_version_ma_gate_record_callback(ret, userdata)
  local result = tonumber(ret)
  if not result then
    version_ma_gate_list_ping(userdata.check_key)
    return
  end
  local task = version_ma_gate_record_task[userdata.check_key]
  if not task or not task.task_id then
    version_ma_gate_list_ping(userdata.check_key)
    return
  end
  local cost_time = HttpDownloader:getCostTime(task.task_id)
  if cost_time <= version_ma_gate_speed_min then
    version_ma_gate_list_data[userdata.check_key] = {}
    version_ma_gate_list_data[userdata.check_key][userdata.gate_ip] = {
      gate_ip = userdata.gate_ip,
      cc = 0,
      cost_time = cost_time,
      last = result
    }
    update_version_ma_url(userdata.check_key, version_ma_gate_list_data[userdata.check_key][userdata.gate_ip])
  else
    version_ma_gate_list_ping(userdata.check_key)
  end
end

function version_ma_gate_list_ping(key)
  version_ma_gate_list_log("version_ma_gate_list_ping:", key)
  local gate_table = ns_version.ma_gate_list[key]
  if type(gate_table) == "table" then
    version_ma_gate_list_data[key] = {}
    for _, ip_table in ipairs(gate_table) do
      for _, gate_ip_ in ipairs(ip_table) do
        print("check_version_ma_gate_list")
        local url_ = gate_ip_ .. "/miniw/ping_gate?act=ping&cc=0&last=0&cost=0"
        url_ = url_addParams(url_)
        version_ma_gate_list_data[key][gate_ip_] = {
          gate_ip = gate_ip_,
          cc = 0,
          cost_time = 30
        }
        version_ma_gate_list_data[key][gate_ip_].task_id = ns_http.func.rpc_string_raw(url_, version_ma_gate_list_ping_callback, {gate_ip = gate_ip_, check_key = key})
      end
    end
  end
end

function version_ma_gate_list_ping_callback(ret, userdata)
  version_ma_gate_list_log("----------version_ma_gate_list_ping_callback-----------", ret)
  local result = tonumber(ret)
  if not result then
    return
  end
  local gate_list = version_ma_gate_list_data[userdata.check_key]
  if not gate_list then
    return
  end
  local gate_info = gate_list[userdata.gate_ip]
  if not gate_info or not gate_info.task_id then
    return
  end
  gate_info.last = result
  gate_info.cc = gate_info.cc + 1
  local cost_time = HttpDownloader:getCostTime(gate_info.task_id)
  if cost_time < gate_info.cost_time then
    gate_info.cost_time = cost_time
  end
  local t_gate = get_version_ma_fast_gate(userdata.check_key)
  if gate_info.cc < version_ma_gate_test_limit and (not t_gate or t_gate.cost_time > version_ma_gate_speed_min) then
    print("version_ma_gate_list_ping_callback")
    local url_ = gate_info.gate_ip .. "/miniw/ping_gate?act=ping&cc=" .. gate_info.cc .. "&last=" .. result .. "&cost=" .. cost_time
    url_ = url_addParams(url_)
    gate_info.task_id = ns_http.func.rpc_string_raw(url_, version_ma_gate_list_ping_callback, userdata)
  end
  version_ma_gate_list_log(version_ma_gate_list_data)
  if t_gate then
    version_ma_gate_list_log("----------get_version_ma_fast_gate-----------", userdata.check_key, t_gate)
    update_version_ma_url(userdata.check_key, t_gate)
  end
end

function update_version_ma_url(key, t_gate)
  if key == "map" and g_http_root_map ~= t_gate.gate_ip then
    if t_gate.cost_time <= version_ma_gate_speed_min then
      version_ma_gate_list_log("--------------record get_version_ma_fast_gate map:", t_gate.gate_ip)
      setkv(version_ma_gate_record_kv_key(key), t_gate.gate_ip, nil, 10000)
    end
    g_http_root_map = t_gate.gate_ip
    local url_ = t_gate.gate_ip .. "/miniw/ping_gate?act=ping_ret&cc=" .. t_gate.cc .. "&last=" .. t_gate.last .. "&cost=" .. t_gate.cost_time
    url_ = url_addParams(url_)
    ns_http.func.rpc_string_raw(url_, function()
      version_ma_gate_list_log("--------------report get_version_ma_fast_gate result--------------")
    end)
  end
end

function get_version_ma_fast_gate(key)
  local t_gate
  local gate_list = version_ma_gate_list_data[key]
  if not gate_list then
    return t_gate
  end
  for key, gate_info in pairs(gate_list) do
    if gate_info.cost_time and gate_info.cost_time <= version_ma_gate_speed_accept then
      if not t_gate then
        t_gate = gate_info
      elseif t_gate.cost_time > gate_info.cost_time then
        t_gate = gate_info
      end
    end
  end
  return t_gate
end

function get_version_ma_map_url()
  local t_gate = get_version_ma_fast_gate("map")
  if t_gate then
    update_version_ma_url("map", t_gate)
    return t_gate.gate_ip
  else
    return ClientUrl:GetUrlString("HttpMap")
  end
end

function g_returnToLoginFrame()
  local isLoginFrameShow = getglobal("LoginScreenFrame"):IsShown()
  print("g_returnToLoginFrame, isLoginFrameShow", isLoginFrameShow)
  if isLoginFrameShow then
    return
  end
  if IsStandAloneMode() then
    return
  end
  if WorldMgr and IsNewbieWorld(WorldMgr:getWorldId()) then
    return
  end
  
  local function gotoLoginFrame()
    if AccountManager and AccountManager.logout then
      AccountManager:logout()
    end
    GetInst("UIManager"):HideAll()
    UIFrameMgr:hideAllFrame()
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):removeAllUI()
    end
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
    if not getglobal("LoginScreenFrame"):IsShown() then
      getglobal("LoginScreenFrame"):Show()
      local fScale = UIFrameMgr:GetScreenScale()
      local screenWidth = GetScreenWidth()
      local screenHeight = GetScreenHeight()
      print("g_returnToLoginFrame, fScale", fScale)
      print("g_returnToLoginFrame, screenWidth", screenWidth)
      print("g_returnToLoginFrame, screenHeight", screenHeight)
      ResetScreenSize(screenWidth, screenHeight)
    end
    LoginScreenFrameShowLoginBtn()
    isLoadFinish = true
    isEnterGame = false
  end
  
  threadpool:work(function()
    if ClientCurGame and ClientCurGame:isInGame() then
      threadpool:wait(0.5)
      GoToMainMenu()
      threadpool:delay(0.5, gotoLoginFrame)
    else
      gotoLoginFrame()
    end
  end)
end

function g_returnToLoginFrame_Logout()
  gResetFriendFirstShow()
  if IsStandAloneMode("") then
    print("\229\141\149\230\156\186\230\168\161\229\188\143\230\150\173\231\189\145\230\131\133\229\134\181\228\184\139\228\184\141\233\154\144\232\151\143UI")
    return
  end
  threadpool:work(function()
    if IsUIFrameShown("LobbyFrame") then
      getglobal("LobbyFrame"):Hide()
    end
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.ReturnToLoginFrame_Logout)
    HideMiniLobby()
    g_returnToLoginFrame()
    AccountManager:trigger("postSetAccount", 100, "")
  end)
end

function get_game_country()
  return gFunc_getCountry()
end

function get_game_country_format()
  local country = gFunc_getCountry()
  if country == nil then
    return
  end
  local countryAbbr = country
  if countryAbbr then
    local index_ = string.find(countryAbbr, "_")
    if index_ then
      countryAbbr = string.sub(countryAbbr, 1, index_ - 1)
    end
  end
  if get_game_env() == 11 then
    Android.LOG_CONFIG[Android.SITUATION.JAVA2LUA].switch = true
    g_ASLog("get country is  ", string.upper(countryAbbr))
  end
  return string.upper(countryAbbr)
end

function bind(callback, self)
  return function(...)
    if callback then
      callback(self, ...)
    end
  end
end

function logForTestServer(...)
  if get_game_env() ~= 11 then
    return
  end
  Android.LOG_CONFIG[Android.SITUATION.JAVA2LUA].switch = true
  local print = Android:Localize(Android.SITUATION.UI)
  print(...)
end

function IsOffline()
  return false
end

function IsAccountSocketOpen()
  local accountSocketIsOpen = AccountManager.conn and AccountManager.conn.isSocketOpen and AccountManager.conn:isSocketOpen()
  return accountSocketIsOpen
end

function changeAbroadRealowneruin(wdesc)
  if isAbroadEvn() and wdesc.realowneruin < 1000000000 and not IsStandAloneMode() then
    wdesc.realowneruin = 1000001002
  end
end

local ReporterContext = {}
Reporters = {
  AddFriendFrame_OnShow_report = function()
    standReportEvent("31", "ADDFRIEND_POPUP", "POPUP", "view")
  end,
  FriendFrameAddFriendFrameSearchBtn_OnClick_report = function()
    standReportEvent("31", "ADDFRIEND_POPUP", "POPUP", "click")
  end,
  SearchPlayerByUin_success_report = function()
    standReportEvent("31", "ADDFRIEND_POPUP", "POPUP", "search")
  end,
  CreateGroupChatBtn_NoneGroup_OnClick_report = function()
    standReportEvent("31", "FRIEND_TOP", "AddGroup", "click")
  end,
  GroupFriendFrame_OnShow_report = function()
    standReportEvent("31", "ADDGROUP_POPUP", "POPUP", "view")
  end,
  GroupFriendFrameInviteBtn_OnClick_report = function()
    standReportEvent("31", "ADDGROUP_POPUP", "Invite", "click")
  end,
  GroupFriendFrameConfirmNewBtn_OnClick_report = function()
    standReportEvent("31", "ADDGROUP_POPUP", "Create_group", "click")
  end,
  RespCreateChatGroup_success_report = function(group_name)
    standReportEvent("31", "ADDGROUP_POPUP", "Create_confirm", "success", {
      standby3 = tostring(group_name)
    })
  end,
  ApplyAddFrame_OnShow_report = function(hasRedTag)
    ReporterContext.canReportApplyFriendTab = true
    ReporterContext.canReportApplyGroupTab = true
    standReportEvent("3101", "FRIENDAPPLY_FRIEND", "FriendApply", "click", {
      standby1 = hasRedTag and 1 or 0
    })
  end,
  ApplyAddFrame_Upload_Players = function(friendList)
    if ReporterContext.canReportApplyFriendTab then
      ReporterContext.canReportApplyFriendTab = false
      for _, fridData in pairs(friendList or {}) do
        local uin = tonumber(fridData.uin)
        standReportEvent("3101", "FRIENDAPPLY_FRIEND", "User_id", "view", {
          standby3 = uin or 0
        })
      end
    end
  end,
  ApplyAddFrame_Upload_Groups = function(hasRedTag, groupApply)
    if ReporterContext.canReportApplyGroupTab then
      ReporterContext.canReportApplyGroupTab = false
      do return end
      standReportEvent("3101", "FRIENDAPPLY_GROUP", "page", "view", {
        standby1 = hasRedTag and 1 or 0
      })
      for _, group in pairs(groupApply or {}) do
        local groupName = group.GroupName or group.group_name
        standReportEvent("3101", "FRIENDAPPLY_GROUP", "Group_id", "view", {
          standby3 = tostring(groupName)
        })
      end
    end
  end,
  GroupChatInviteFriendFrame_OnShow_report = function()
    standReportEvent("3102", "GROUP_INVITE_POPUP", "POPUP", "view")
  end,
  GroupChat_InviteFriendTemplateBtn_OnClick_report = function(uin)
    standReportEvent("3102", "GROUP_INVITE_POPUP", "User_id", "click", {
      standby3 = uin or 0
    })
  end,
  ApplyFrame_Friend_accept_report = function(uin)
    standReportEvent("3101", "FRIENDAPPLY_FRIEND", "Accept", "click", {
      standby3 = uin or 0
    })
  end,
  ApplyFrame_Friend_reject_report = function(uin)
    standReportEvent("3101", "FRIENDAPPLY_FRIEND", "Reject", "click", {
      standby3 = uin or 0
    })
  end,
  ApplyFrame_Group_accept_report = function(group_name)
    do return end
    standReportEvent("3101", "FRIENDAPPLY_GROUP", "Accept", "click", {
      standby3 = tostring(group_name)
    })
  end,
  ApplyFrame_Group_reject_report = function(group_name)
    do return end
    standReportEvent("3101", "FRIENDAPPLY_GROUP", "Reject", "click", {
      standby3 = tostring(group_name)
    })
  end,
  BattleEndFriendListFrameAddFriendBtn_OnClick_report = function(playmateuin)
    standReportEvent("9926", "GAME_PARTNER", "AddFriend", "click", {
      standby3 = playmateuin or 0
    })
  end,
  BattleEndFriendListFramen_OnShow_report = function()
    standReportEvent("9926", "GAME_PARTNER", "popup", "view")
  end,
  ChatFramChatEditor_OnEnter_report = function()
    standReportEvent("1003", "ROOM_CHAT_CONTENT", "msg_send", "click")
  end,
  RoomUIFrameCenterChatEditor_OnEnter_report = function()
    standReportEvent("1003", "ROOM_CHAT_CONTENT", "msg_send", "click")
  end,
  RoomUIFrameInviteFriendFrameAllInviteBtn_OnClick_report = function()
    standReportEvent("1003", "ROOM_INVITE_POPUP", "All_user_invite", "click")
  end,
  RoomInviteGroupTemplateInviteBtn_OnClick_report = function(group_name)
    standReportEvent("1003", "ROOM_INVITE_POPUP", "Group_invite", "click", {
      standby3 = group_name or "nil"
    })
  end,
  RoomInviteFriendTemplateInviteBtn_OnClick_report = function(frienduin)
    standReportEvent("1003", "ROOM_INVITE_POPUP", "User_id", "click", {
      standby3 = frienduin or 0
    })
  end,
  RoomUIFrameInviteFriendFrame_OnShow_report = function()
    standReportEvent("1003", "ROOM_INVITE_POPUP", "popup", "view")
  end,
  RoomUIFramePlayerInviteFriendBtn_OnClick_report = function()
    standReportEvent("1003", "ROOM_INFORMATION", "Invite", "click")
  end,
  RoomUIPlayerHeadBtn_OnClick_report = function(uin)
    standReportEvent("1003", "ROOM_INFORMATION", "HeadPortrait", "click", {
      standby3 = uin or 0
    })
  end,
  RoomUIFrameFuncOptionFriendAddBtn_OnClick_report = function(uin)
    standReportEvent("1003", "ROOM_INFORMATION", "AddFriend", "click", {
      standby3 = uin or 0
    })
  end,
  RoomUIFramePlayerInfoFrame_OnShow_report = function()
    standReportEvent("1003", "ROOM_INFORMATION", "page", "view")
  end,
  PlayMainFrameInteractiveBtn_OnClick_report = function()
    standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "Room_info", "click")
  end,
  GongNengFrameFriendBtn_OnClick_report = function()
    standReportEvent("1003", "MORE_TELESCOPIC_BAR", "Friend", "click")
  end
}

function g_getCidByroomDesc(dest)
  local cid = 0
  if dest.fromowid and 0 < dest.fromowid then
    cid = tostring(dest.fromowid)
  elseif dest.owid and 0 < dest.owid then
    cid = tostring(dest.owid)
  elseif dest.wid and 0 < dest.wid then
    cid = tostring(dest.wid)
  elseif dest.map_type then
    cid = dest.map_type
  end
  return cid
end

local function sortedJoinParam(tb)
  local sorted = {}
  for k, v in pairs(tb) do
    if type(k) == "string" then
      table.insert(sorted, {key = k, val = v})
    end
  end
  table.sort(sorted, function(a, b)
    return a.key < b.key
  end)
  local ret = ""
  for i, v in ipairs(sorted) do
    if i ~= 1 then
      ret = ret .. "&"
    end
    ret = ret .. tostring(v.key) .. "=" .. tostring(v.val)
  end
  return ret
end

function gFunc_reportServerSingleMode(bSingleMode)
  local envDomains = {
    [10] = "http://update.miniworldgame.com:4000",
    [11] = "http://acchm.miniworldplus.com:4000"
  }
  local interface = "/log/login"
  local key = "f39aeaaa909b587ca69722399662dc74"
  local domain = envDomains[GetIWorldConfig():getGameData("game_env")]
  if domain then
    local param = {
      timestamp = tonumber(os.time()),
      Uin = tonumber(AccountManager:getUin()),
      ApiId = tonumber(GetClientInfo():getApiId()),
      CltVersion = tonumber(LuaInterface:getCltVersion()),
      Country = tostring(gFunc_getCountry()),
      DeviceID = tostring(GetClientInfo():getDeviceID()),
      is_single_mode = tonumber(bSingleMode and 1 or 0),
      CltLang = tonumber(get_game_lang())
    }
    Md5Sgin:SetUrlEncode(false)
    local strParam = sortedJoinParam(param)
    local sign = Md5Sgin:GetMd5ByTableParam(param, key)
    local url = string.format("%s%s/?%s&sign=%s", domain, interface, strParam, sign)
    print("upload server single mode url: ", url)
    ns_http.func.rpc_string_raw(url, function(...)
      print("uploaded server single mode, bSingleMode: ", bSingleMode and true or false)
    end)
  end
end

function uu.formatLeftTimeJP(left_)
  local ret = "\230\174\139\227\130\138\230\153\130\233\150\147: "
  if left_ then
    local left_num_ = 1
    if 86400 < left_ then
      left_num_ = math.floor(left_ / 86400)
      ret = ret .. left_num_ .. " \230\151\165"
    elseif 3600 < left_ then
      left_num_ = math.floor(left_ / 3600)
      ret = ret .. left_num_ .. " \230\153\130\233\150\147"
    elseif 0 < left_ then
      left_num_ = math.ceil(left_ / 60)
      ret = ret .. left_num_ .. " \229\136\134"
    else
      ret = ret .. 0
    end
  else
    ret = ret .. 0
  end
  return ret
end

function g_getFCMToken()
  g_ASLog("binks fcm g_getFCMToken 1")
  if GetClientInfo():isAndroid() then
    g_ASLog("binks fcm g_getFCMToken Android call fcmToken = ", fcmToken)
    local fcmToken = InvocationBuilder():setSignature("()Ljava/lang/String;"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getFirebaseCloudMessageToken"):build():invokeStatic():getString()
    return fcmToken
  end
  if GetClientInfo():isApple() then
    local fcmToken = ""
    if SdkManager.GetFirebaseCloudMessageToken then
      fcmToken = SdkManager:GetFirebaseCloudMessageToken()
      print("g_getFCMToken fcmToken = ", fcmToken)
    end
    return fcmToken
  end
  if GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 then
    g_ASLog("binks fcm g_getFCMToken pc TestCall")
    return ""
  end
end

function g_setDatasForCrashReport(sceneId, cId)
  if not GetClientInfo():isAndroid() then
    return
  end
  g_ASLog("binks g_setDatasForCrashReport report begin")
  local data = {
    upload_time = os.time(),
    ip_adress = getIpAdress(),
    model = "",
    hardware_os = "",
    session_id = get_session_id(),
    game_session_id = get_game_session_id(),
    scene_id = sceneId or _last_report_info.sID or "",
    event_code = "crash",
    env = get_game_env(),
    id = 70000,
    lang = get_game_lang(),
    country = get_game_country()
  }
  if ClassList.blackboardMgr and GetInst("blackboardMgr") then
    data.cid = cId or GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eCid_forCrashReport) or ""
    if cId ~= nil and cId ~= "" then
      GetInst("blackboardMgr"):write_cover(GameEnum.eBlackboardKey.eCid_forCrashReport, cId)
    end
  end
  data.device_id = GetClientInfo():getDeviceID()
  data.os_type = GetClientInfo():getPlatformStr()
  data.channel = GetClientInfo():getApiId()
  data.uin = AccountManager:getUin()
  data.app_version = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
  local infoJson = GetClientInfo():getMobilePhoneInfo()
  if infoJson ~= "" then
    local t_info = JSON:decode(infoJson)
    data.model = t_info.Model
    data.hardware_os = t_info.WindowWidth .. "*" .. t_info.WindowHeigh
  end
  local dataJson = JSON:encode(data)
  print("binks g_setDatasForCrashReport report data = ", dataJson)
  if GetClientInfo():isAndroid() then
    InvocationBuilder():setSignature("(Ljava/lang/String;)V"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("setDatasForCrashReport"):addString(dataJson):build():invokeStatic()
  end
  g_ASLog("binks g_setDatasForCrashReport report end")
end

function getIpAdress()
  if AccountManager.get_outer_ip_and_delay then
    return AccountManager:get_outer_ip_and_delay()
  end
  return null
end

function gFunc_if_open_abroadenv_translate_friend_chat()
  ns_version.abroad_translate = ns_version.abroad_translate or {}
  return check_apiid_ver_conditions(ns_version.abroad_translate.friendchat_translate)
end

function gFunc_if_open_abroadenv_translate_room(num)
  ns_version.abroad_translate = ns_version.abroad_translate or {}
  return check_apiid_ver_conditions(ns_version.abroad_translate.ingame_translate)
end

function gFunc_if_open_abroadenv_translate_map_comment()
  ns_version.abroad_translate = ns_version.abroad_translate or {}
  return check_apiid_ver_conditions(ns_version.abroad_translate.comments_translate)
end

function gFunc_if_open_socialenv_translate_map_comment()
  ns_version.abroad_translate = ns_version.abroad_translate or {}
  return check_apiid_ver_conditions(ns_version.abroad_translate.social_translate)
end

function UpdateServerLang()
  local url_ = g_http_root_map .. "miniw/profile?act=setProfile" .. "&" .. http_getS1Map()
  
  local function onUpdateServerLang_Callback(ret_)
    if ret_ and ret_.ret then
      if ret_.ret == 0 then
        print("UpdateServerLang finish")
      end
    else
      Log("ERROR: ret=nil")
    end
  end
  
  ns_http.func.rpc(url_, onUpdateServerLang_Callback, nil, nil, true)
end

function gFunc_getOnlyDeviceModel()
  local mobileModel = ""
  if GetClientInfo():getApiId() == 999 and GetClientInfo():isPC() then
    return "windows"
  end
  if GetClientInfo().getMobilePhoneInfo then
    local infoJson = GetClientInfo():getMobilePhoneInfo()
    if infoJson then
      local t_info = JSON:decode(infoJson)
      if t_info then
        mobileModel = t_info.Model
      else
        print("getOnlyDeviceModel() t_info is nil")
      end
    else
      print("getOnlyDeviceModel() infoJson is nil")
    end
  else
    print("GetClientInfo().getMobilePhoneInfo() is null")
  end
  mobileModel = string.gsub(mobileModel, "\r\n", "")
  mobileModel = string.gsub(mobileModel, "%s+", "")
  return mobileModel
end

function gFunc_str_pre_translate(str)
  if not str or str == "" then
    return ""
  end
  local filteredStr = str:gsub("\\%a", " "):gsub("[\n\r\t\\]", " "):gsub("#A%d%d?%d?", " ")
  return filteredStr
end

function gFunc_if_str_need_translate(str)
  local filteredStr = gFunc_str_pre_translate(str)
  local result = filteredStr:find("[^%d%c%s%p]")
  return result and true or false
end

function statisticsGameTerrgen(event_id, oID, event_code, biomeId, ...)
  local params = {}
  params.standby1 = ""
  params.standby2 = ""
  local day_ = get_account_register_day()
  local n = select("#", ...)
  for i = 1, n do
    local value = select(i, ...)
    if i == 1 then
      params.standby2 = params.standby2 + tostring(value) .. "_" + tostring(day_ <= 1 and 1 or 0)
    elseif i == n and value then
      params.standby3 = value
    end
  end
  local biomeIdlist = split(biomeId, "-")
  for i = 1, #biomeIdlist do
    if biomeIdlist[i] ~= "" then
      params.standby1 = biomeIdlist[i]
      standReportEvent(event_id, "MINI_MAP_LANDFORMS_CONTAINER", oID, event_code, params)
      filterReportEventToAppsFlyer(event_id, "MINI_MAP_LANDFORMS_CONTAINER", oID, event_code)
    end
  end
end

function filterReportEventToAppsFlyer(sceneID, cardID, oID, event_code)
  if oID == "LandformsBrushOut" and tonumber(sceneID) == 3201 and event_code == "exposure" or oID == "LandformsEnter" and tonumber(sceneID) == 3201 and event_code == "enter" then
    ReportEventToAppsFlyer(sceneID, cardID, oID, event_code)
  end
end

function g_generateCommonParamForServer(scene_info, exp_ids, resson, productId)
  local commonparam = {}
  commonparam.appid = GetClientInfo():getApiId()
  commonparam.uin = AccountManager:getUin() or get_default_uin()
  commonparam.game_session_id = get_game_session_id()
  commonparam.session_id = get_session_id()
  commonparam.ip_adress = getIpAdress()
  commonparam.lang = get_game_lang()
  commonparam.utc_offset = GameZoneCsv:getTimeZone(string.upper(get_game_country()))
  commonparam.country_os = gFunc_getCountryOs and type(gFunc_getCountryOs) == "function" and gFunc_getCountryOs() or 0
  commonparam.country = get_game_country()
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  commonparam.zone = zoneInfo and zoneInfo.Zone or ""
  commonparam.device_id = GetClientInfo():getDeviceID() or ""
  commonparam.app_version = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or ""
  commonparam.channel = GetClientInfo():getApiId()
  commonparam.request_id = generateRequestID()
  if scene_info then
    commonparam.scene_id = scene_info.scene_id
    commonparam.card_id = scene_info.card_id
    commonparam.comp_id = scene_info.comp_id
    commonparam.event_code = scene_info.event_code
    commonparam.cid_type = scene_info.cid_type
    commonparam.cid = scene_info.cid
  end
  commonparam.exp_ids = exp_ids
  commonparam.reason = resson
  commonparam.name = AccountManager:getNickName()
  commonparam.terminal = gFunc_getOnlyDeviceModel()
  commonparam.device_plat = GetClientInfo():getPlatform()
  commonparam.device_apn = GetClientInfo():getNetworkState()
  commonparam.device_first_time = get_device_firsttime and get_device_firsttime()
  commonparam.device_last_time = get_device_lasttime and get_device_lasttime()
  commonparam.country_ip = get_country_ip and get_country_ip()
  commonparam.device_ip = get_device_ip and get_device_ip()
  commonparam.timesamp = os.time()
  commonparam.apply_id = GetClientInfo().getApplyId and GetClientInfo():getApplyId() or 1
  return commonparam
end

function g_generatePrivateParamForServer(scene_info, exp_ids, resson)
  local commonparam = {}
  commonparam.request_id = generateRequestID()
  commonparam.game_session_id = get_game_session_id()
  if scene_info then
    commonparam.scene_id = scene_info.scene_id
    commonparam.card_id = scene_info.card_id
    commonparam.comp_id = scene_info.comp_id
    commonparam.event_code = scene_info.event_code
    commonparam.cid_type = scene_info.cid_type
    commonparam.cid = scene_info.cid
  end
  commonparam.exp_ids = exp_ids
  commonparam.reason = resson
  return commonparam
end

function g_getAppendPrivateParamsCfg()
  return {
    shopsvr = {
      avatar_skin_buy = "avatar_skin_buy",
      skin_buy = "skin_buy",
      avatar_seat_unlock = "avatar_seat_unlock",
      dev_item_buy = "dev_item_buy",
      rider_upgrade = "rider_upgrade",
      exchange_bp = "exchange_bp",
      exchange_star = "exchange_star",
      exchange_item = "exchange_item",
      exchange = "exchange",
      dev_adpoint_item_buy = "dev_adpoint_item_buy"
    },
    homesvr = {
      homesvr = "chest_lot_one",
      homesvr = "chest_lot_ten"
    },
    baseinfo = {
      change_email_verify_code = "change_email_verify_code",
      change_bind_email = "change_bind_email",
      bind_email_new = "bind_email_new",
      verify_email_code = "verify_email_code",
      auth_set = "auth_set",
      bind_facebook = "bind_facebook"
    }
  }
end

function g_appendPrivateParams(servicename, methodName, clientParams)
  local isAddFlag = false
  local appendPrivateParamsCfg = g_getAppendPrivateParamsCfg()
  if appendPrivateParamsCfg[servicename] and appendPrivateParamsCfg[servicename][methodName] then
    isAddFlag = true
  end
  if isAddFlag then
    print("\229\143\130\230\149\176\233\128\143\228\188\160\229\138\159\232\131\189-\233\128\143\228\188\160\231\167\129\229\143\130 servicename=", servicename, ",methodName=", methodName)
    clientParams = clientParams or {}
    local scene_info, exp_ids, resson
    local extraParams = clientParams[#clientParams]
    if extraParams and type(extraParams) == "table" and extraParams.scene_info then
      scene_info = extraParams.scene_info
      exp_ids = extraParams.exp_ids
      resson = extraParams.resson
      table.remove(clientParams, #clientParams)
    end
    table.insert(clientParams, g_generatePrivateParamForServer(scene_info, exp_ids, resson))
  end
  return isAddFlag, clientParams
end

function g_sendCommonParam()
  if AccountManager.sendCommonParam then
    local params = g_generateCommonParamForServer()
    print("\229\143\130\230\149\176\233\128\143\228\188\160\229\138\159\232\131\189-\233\128\143\228\188\160\229\133\172\229\143\130 params=", params)
    AccountManager:sendCommonParam(params)
  end
end

function ChangeStandAloneMode(status)
  if gFunc_reportServerSingleMode then
    local isSingleMode = status
    gFunc_reportServerSingleMode(isSingleMode)
  end
  if AccountManager.check_standalone and AccountManager:check_standalone() ~= status then
    if status and StatisticsTools and StatisticsTools.reportFirebaseAnalytic then
      StatisticsTools:reportFirebaseAnalytic("offlinemodel_click", nil)
    end
    AccountManager:change_standalone(status)
    ShowMiniLobbyStandAloneMode(status)
    if status == true then
      print("invoke stop listen")
      AccountManager:logout()
    else
      ShowNoTransparentLoadLoop()
      local code = AccountManager:requestEnterGame()
      HideNoTransparentLoadLoop()
      if code ~= ErrorCode.OK then
        AccountManager:change_standalone(true)
        ShowGameTips(GetS(771))
        return
      end
      SetRoleInfo()
      AfterSetRoleInfo()
      ShowGameTips(GetS(3114))
      SetMiniLobbyMiniCoinNum(AccountManager:getAccountData():getMiniCoin())
      SetMiniLobbyMiniBeanNum(AccountManager:getAccountData():getMiniBean())
    end
    UpdateMiniLobbyBottomBtnState()
  end
  ns_data.alone_tips_show = false
end

function UpdateMiniReporUIN()
  local uin = AccountManager:getUin()
  local nickName = AccountManager:getNickName()
  GetClientInfo():setAccount(uin, nickName)
end

function CheckHistoryAccountIsOutOfDate(code, servicename, methodname)
  if servicename == "baseinfo" and methodname == "set_guest" then
    print("\230\181\139\232\175\149\232\182\133\230\151\182 code=", code)
    if code == ErrorCode.TIMEOUT then
      return true
    end
  end
  if code == ErrorCode.UNAUTHED_MSG or code == ErrorCode.PASSWD_TOKEN_TS_ERR or code == ErrorCode.ACCOUNT_AUTHINFO_NOT_OK or code == ErrorCode.QUESTION_NOT_MATCH or code == ErrorCode.ACCOUNT_PASSWD_NOT_OK or code == ErrorCode.ACCOUNT_UIN_NOT_EXIST or code == ErrorCode.PRECHECK_ACCOUNT_IS_WRITTEN_OFF or code == ErrorCode.PRECHECK_ACCOUNT_IS_WRONGPWD_LOCK or code == ErrorCode.ACCOUNT_AUTH_PWD_FAIL or code == ErrorCode.ACCOUNT_AUTH_QUESTION_FAIL or code == ErrorCode.AUTH_TS_TIMEOUT or code == ErrorCode.AUTH_TOKEN_UNBIND or code == ErrorCode.KICK_OFF or code == ErrorCode.PASSWD_TOKEN_TS_ERR then
    return true
  else
    return false
  end
end

function ShowReLoginUI(code, bFbLogin)
  print("[ShowReLoginUI]code=", code)
  threadpool:work(function()
    threadpool:wait(0.5)
    local is_login_page = GetInst("MiniUIManager"):IsShown("MiniUIHomepageMain")
    local ui_info = LoginManager:GetLoginUIInfo(LoginManager.ELoginUIType.Pwd_Login)
    if is_login_page and not GetInst("MiniUIManager"):IsShown(ui_info.UIName) then
      if bFbLogin then
        LoginManager:OpenLoginUI(LoginManager.ELoginUIType.Channel)
      else
        local shortUin = LoginService:GetRequestUin()
        shortUin = shortUin and getShortUin(tonumber(shortUin))
        LoginManager:OpenLoginUI(LoginManager.ELoginUIType.Pwd_Login, {Uin = shortUin})
      end
    end
    if code ~= ErrorCode.ACCOUNT_AUTHINFO_NOT_OK then
      ShowLoginTips(GetS(t_ErrorCodeToString[code], code))
    end
  end)
end

function ForceSetMiniReportUIN(uin, nickName)
  if type(uin) ~= "number" then
    return
  end
  nickName = nickName or ""
  LuaInterface:setRoleInfo(0, nickName, 0, uin)
  GetClientInfo():setAccount(uin, nickName)
  ForceSetNewWeGameLoginData(uin)
end

function GetErrorString(errorcode, interfaceName)
  if errorcode == nil then
    return "errorcode is nil"
  end
  local str = ""
  local stringCode = t_ErrorCodeToString[errorcode]
  if type(stringCode) == "number" then
    str = StringDefCsv:get(stringCode)
  end
  if (str == nil or str == "") and interfaceName then
    local defaultStringCodes = GameEnum.interface_default_string
    if defaultStringCodes[interfaceName] then
      str = StringDefCsv:get(defaultStringCodes[interfaceName])
    end
  end
  if str == nil or str == "" then
    str = "\228\191\157\229\186\149\229\173\151\231\172\166\228\184\178"
  end
  str = str .. "(" .. tostring(errorcode) .. ")"
  return str
end

function _G.print(...)
  if GetClientInfo():getApiId() == 999 or get_game_env() == 11 then
  elseif not DebugMgr:IsDevBuild() then
    return
  end
  local a = {
    ...
  }
  local paramCount = select("#", ...)
  do
    local info = debug.getinfo(2)
    if info then
      table.insert(a, 1, string.format("[%s:%d]", info.short_src or "", info.currentline or 0))
    end
  end
  local m = ""
  for i = 1, paramCount do
    local v = select(i, ...)
    if type(v) == "table" then
      local ss = table.tostring and table.tostring(v) or tostring(v)
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    else
      local ss = tostring(v)
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    end
  end
  if 8192 <= #m then
    m = string.sub(m, 1, 8191)
  end
  if paramCount <= 0 then
    m = "nil"
  end
  MiniLog(m)
end

function sunpack(t, s, i)
  i = i or 1
  if t and s and 1 <= s and s <= 20 and 1 <= i and s >= i then
    return t[i], sunpack(t, s, i + 1)
  end
end

function sinsert(v, i, t, s)
  if t and s and 0 <= s and s <= 19 then
    i = i or s + 1
    if 1 <= i and i <= 20 then
      for x = s, i, -1 do
        t[x + 1] = t[x]
      end
      t[i] = v
      s = math.max(s + 1, i)
    end
  end
  return t, s
end

function threadSyncCall(nilableTimeout, nilableCallbackIdx, func, ...)
  local seq, r, s = gen_gid()
  local ok, msg = pcall(func, sunpack(sinsert(function(...)
    r, s = {
      ...
    }, select("#", ...)
    threadpool:notify(seq)
  end, nilableCallbackIdx, {
    ...
  }, select("#", ...))))
  if not ok then
    print(msg)
  end
  if r then
    return sunpack(r, s)
  end
  threadpool:wait(seq, nilableTimeout or 10)
  if r then
    return sunpack(r, s)
  end
end

function ShopRechargeTabShowChecked()
  if ns_version and ns_version.shop_recharge_show and ns_version.shop_recharge_show.conditions then
    return check_apiid_ver_conditions(ns_version.shop_recharge_show.conditions)
  end
  return true
end

function CheckShopRechargeTab(index)
  if index == 7 and ns_version and ns_version.shop_recharge_show and ns_version.shop_recharge_show.index and not ShopRechargeTabShowChecked() then
    return ns_version.shop_recharge_show.index
  end
  return index
end

function WWW_file_server_filter(forceAllLang)
  forceAllLang = forceAllLang or false
  local file_name = "server_filter"
  local fileUrl = ""
  local downloadName = ""
  local nowLang = get_game_lang()
  if forceAllLang == false and GameEnum.eUniverseOperationLangs[nowLang] then
    file_name = file_name .. "_" .. nowLang .. getDebugString()
    fileUrl = g_http_root .. "miniw/" .. getForeignDirString() .. "ma/" .. file_name .. ".lua"
    downloadName = g_download_root .. file_name .. ".lua"
  else
    file_name = file_name .. getDebugString()
    fileUrl = g_http_root .. "miniw/" .. getForeignDirString() .. "ma/" .. file_name .. ".lua"
    downloadName = g_download_root .. file_name .. ".lua"
  end
  ns_http.func.downloadLuaConfig(fileUrl, downloadName, ns_data.cf_md5s[file_name], WWW_file_server_filter_callback, "cdn", {forceAllLang = forceAllLang})
end

function WWW_file_server_filter_callback(ret, _, userData)
  Log("call WWW_file_server_filter_callback")
  if userData and type(userData) == "table" and userData.user_data and userData.user_data.forceAllLang == false and (not ret or ret == "" or ret.all == nil) then
    WWW_file_server_filter(true)
    return
  end
  ns_server_filter = ret
  FilterMgr.Init()
end

function gFunc_CallAppleMethod(methodName, params)
  return luaoc.callStaticMethod("ClientMethodCommonApi", methodName, params)
end

function statisticsEnterExitGame(event_id, cID, event_code, strBuf)
  if isAbroadEvn() and event_code == "game_exit" then
    return
  end
  local day_ = get_account_register_day()
  local params = {}
  params.standby2 = strBuf .. "-" + tostring(day_ <= 1 and 1 or 0)
  standReportEvent(event_id, cID, "", event_code, params)
end

function IsFileExist(filePath)
  if not filePath then
    return false
  end
  if not gFunc_isFileExist(filePath) then
    return false
  end
  if gFunc_getStdioFileSize(filePath) <= 0 then
    print("filePath is error size ", filePath)
    return false
  end
  return true
end

function IsNeedShowAccRideCallBtn()
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:IsGuiding() then
    return false
  end
  if ns_version and ns_version.rider_button and check_apiid_ver_conditions(ns_version.rider_button) and EmailBindingAwardCheckCondition6(ns_version.rider_button.register_day) then
    local allhorse, isnew = GetAllHorse()
    local rideNum = 0
    if isnew then
      for k, v in pairs(allhorse) do
        if not isShapeShiftHorse(v.RiderID) then
          rideNum = rideNum + 1
        end
      end
    else
      rideNum = AccountManager:getAccountData():getHorseRealNum()
    end
    local petNum = 0
    local allpet = GetInst("HomeLandDataManager"):GetAllPetData()
    for _, v in ipairs(allpet) do
      petNum = petNum + 1
    end
    if rideNum == 0 and petNum == 0 and ns_version.rider_button.open == 1 then
      return false
    end
  end
  return true
end

function CheckNameLawful(editText)
  if (GetClientInfo():getApiId() < 300 or GetClientInfo():getApiId() == 999) and string.find(editText, "%s") then
    return false, GetS(20664)
  end
  if string.find(editText, "\\n") then
    return false, GetS(20664)
  end
  if string.find(editText, "\\t") then
    return false, GetS(20664)
  end
  if CheckFilterString(editText) then
    return false, GetS(20664)
  end
  if editText == "" then
    return false, GetS(45)
  end
  if not AccountManager:requestCheckNickname(editText) then
    return false, GetS(46)
  end
  if string.find(editText, "#") then
    return false, GetS(358)
  end
  return true
end

function EmailBindingAwardCheckCondition6(v)
  if v == nil or v == "" then
    return true
  end
  v = string.sub(v, 2, #v - 1)
  local tab = utils.split(v, "-")
  local afkDay = (getServerNow() - AccountManager:get_account_create_time() or 0) / 86400
  if afkDay >= tonumber(tab[1]) and afkDay <= tonumber(tab[2]) then
    return true
  end
  return false
end

function GetMoreSurvivalABTest()
  if ABTestMgr.IsABHitExpAccount then
    return ABTestMgr.IsABHitExpAccount("work_hall_game_path")
  end
  return false
end

function GetCreateCloudRoomABTest()
  if ABTestMgr.IsABHitExpAccount then
    return ABTestMgr.IsABHitExpAccount("work_hall_user_server")
  end
  return false
end

function GetShowCloudRoomABTest()
  do return true end
  if ABTestMgr.IsABHitExpAccount then
    return ABTestMgr.IsABHitExpAccount("work_hall_cloud_room_list")
  end
  return false
end

function GetCreateRoleAgeABTest()
  return true
end

function UploadClientInfoToCloudServer(reportType)
  local data = {}
  if RoomManager.uploadClientInfoToCloudServer then
    data.type = reportType or 0
    data.device_id = type(GetClientInfo().getDeviceID) == "function" and GetClientInfo():getDeviceID() or "cantget"
    data.device_first_time = get_device_firsttime()
    data.device_last_time = get_device_lasttime()
    data.country_ip = get_country_ip()
    data.device_ip = get_device_ip()
    if GetClientInfo() and GetClientInfo().clientVersionToStr and GetClientInfo().clientVersion then
      data.app_version = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion())
    else
      data.app_version = ""
    end
    data.apn = GetClientInfo():getNetworkState()
    data.player_client_type = GetClientInfo():getPlatform()
    data.uin = AccountManager:getUin()
    data.uin_first_time = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
    if GetClientInfo() and GetClientInfo().getApiId then
      data.channel = GetClientInfo():getApiId()
    else
      data.channel = ""
    end
    data.country = get_game_country and get_game_country() or "CN"
    data.lang = get_game_lang and get_game_lang() or 0
    local zoneInfo = GameZoneCsv:countryGameZone(data.country)
    data.zone = zoneInfo and zoneInfo.Zone or ""
    local reportData = GetInst("ReportPathMgr"):GetJoinOrLeaveCloudServerData()
    data.scene_id = reportData.scene_id
    data.card_id = reportData.card_id
    data.comp_id = reportData.comp_id
    data.event_code = reportData.event_code
    data.game_session_id = get_game_session_id()
    data.session_id = get_session_id()
    data.follow_uin = GetInst("ReportPathMgr"):GetFollowUin() or ""
    data.invite_uin = GetInst("ReportPathMgr"):GetInviteUin() or ""
    GetInst("ReportPathMgr"):ClearFriendInviteInfo()
    local str = JSON:encode(data)
    RoomManager:uploadClientInfoToCloudServer(str)
  end
end

function OnRoomReset(msg)
  local ta = AccountManager:getRoomClient()
  if ta then
    ta:reqCloseRoom(AccountManager:getUin())
  end
end

function getMapSizeWithoutZip(worldId)
  local size = 0
  if OWorldUtils.getMapSizeWithoutZip then
    size = OWorldUtils:getMapSizeWithoutZip(worldId)
  else
    size = OWorldUtils:getMapSize(worldId)
  end
  print("[getMapSizeWithoutZip]worldId=", worldId, ",size=", size)
  return size
end

function GetWorldLastTime(worldInfo)
  if not worldInfo then
    return 0
  end
  local toolInst = GetInst("lobbyDataManager")
  local lastTime = toolInst:GetLastEditTime(worldInfo.worldid) or 0
  if GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo) then
    local downtime = toolInst:GetDownloadTime(worldInfo.fromowid) or 0
    lastTime = math.max(downtime, lastTime)
  end
  lastTime = math.max(worldInfo.createtime or 0, lastTime)
  lastTime = math.max(worldInfo.logintime or 0, lastTime)
  lastTime = math.max(worldInfo.nLastBlockChangeTime or 0, lastTime)
  lastTime = math.max(worldInfo.shareVersion or 0, lastTime)
  return lastTime
end

function CalcWorldSizeWithCache(worldInfo, useDescSize)
  if worldInfo then
    local worldid = worldInfo.worldid
    local sizeCache = getkv(worldid, "world_size_cache") or {time = nil, size = 0}
    if worldInfo.openpushtype < 3 then
      local newTime = GetWorldLastTime(worldInfo)
      if newTime ~= sizeCache.time then
        sizeCache.time = newTime
        sizeCache.size = getMapSizeWithoutZip(worldid)
        setkv(worldid, sizeCache, "world_size_cache", nil, true)
      end
      return sizeCache.size
    elseif useDescSize then
      return worldInfo.fileSize or 0
    end
  end
  return 0
end

function IS_NewWeGame_Client()
  if GetClientInfo():GetAppId() == 410 and type(GetClientInfo().getNewWeGameTag) == "function" and GetClientInfo():getNewWeGameTag() == 1 then
    print("\230\152\175\229\144\166PC\230\150\176\229\190\174\231\171\175 \230\152\175")
    return true
  end
  return false
end

function IS_WeGame_SaveAccount(path)
  if IS_NewWeGame_Client() and (path == "current" or path == "history") then
    return true
  end
  return false
end

function Handle_NewWeGame_RecordData(path, data)
  local Uin = g_NewWeGameCurrentLoginUin or 0
  if not getkv("account_login_rememberpwd", nil, 0) and data then
    local longUin = getLongUin(tonumber(Uin))
    if path == "current" then
      if data.Uin and longUin == tonumber(data.Uin) and data.Passwd and data.Passwd ~= GetClientInfo():getDeviceID() then
        data.wegamehistory = true
        data.Passwd = ""
      end
    else
      for k, itemData in pairs(data) do
        if itemData.Uin and longUin == tonumber(itemData.Uin) and itemData.Passwd and itemData.Passwd ~= GetClientInfo():getDeviceID() then
          itemData.wegamehistory = true
          itemData.Passwd = ""
        end
      end
    end
  end
  return data
end

function Save_NewWgame_deleteAccountRecord(uin)
  local longUin = getLongUin(uin)
  local deleteAccountRecord = getkv("newwgame_account__deleterecord", nil, 0)
  if not deleteAccountRecord then
    deleteAccountRecord = tostring(longUin)
  else
    deleteAccountRecord = string.format("%s$%s", deleteAccountRecord, longUin)
  end
  setkv("newwgame_account__deleterecord", deleteAccountRecord, nil, 0)
end

function IS_InWegame_DeleteAccountRecord(longUin)
  local deleteAccountRecord = getkv("newwgame_account__deleterecord", nil, 0)
  if deleteAccountRecord and deleteAccountRecord ~= "" then
    local recordList = split(deleteAccountRecord, "$")
    for _, v in pairs(recordList) do
      if longUin == tonumber(v) then
        return true
      end
    end
  end
  return false
end

g_NewWeGameCurrentLoginUin = 0

function ForceSetNewWeGameLoginData(uin)
  if IS_NewWeGame_Client and IS_NewWeGame_Client() then
    g_NewWeGameCurrentLoginUin = uin
  end
end

function TipsNewWeGameTokenLoginSettingPwd()
  if IS_NewWeGame_Client and IS_NewWeGame_Client() then
    threadpool:delay(2, function()
      local cacheKey = string.format("%s%s", "TipNewWeGameTokenSettingPwd", os.date("%Y-%m-%d", getServerNow()))
      local setPwdFlag = getkv(cacheKey) or 0
      local uin = AccountManager:getUin()
      if not AccountManager:isBindAccount() and _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() and setPwdFlag ~= 1 then
        if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() or GetInst("MiniUIGuideMgr"):HasGuide() then
          return
        end
        OpenActivateAccountPanel("Activate")
        setkv(cacheKey, 1)
      end
    end)
  end
end

function SetIp()
  local ip = ""
  if AccountManager.get_outer_ip_and_delay then
    ip = AccountManager:get_outer_ip_and_delay()
    if ReportMgr and ReportMgr.setIp then
      ReportMgr:setIp(tostring(ip))
    end
  end
end

function check_apiid_ver_conditions_shop(condition_configs, default_)
  if condition_configs then
    if condition_configs.super_uin_list then
      local uin = AccountManager:getUin()
      local pos_ = string.find("," .. condition_configs.super_uin_list .. ",", "," .. uin .. ",")
      if pos_ then
        Log("in super_uin_list")
        return true
      end
    end
    if condition_configs.uin_list then
      local uin = AccountManager:getUin()
      local pos_ = string.find("," .. condition_configs.uin_list .. ",", "," .. uin .. ",")
      if pos_ then
      else
        Log("not in uin_list \231\153\189\229\144\141\229\141\149")
        return false
      end
    end
    if condition_configs.creator_level then
      local level_ = getCreateLevel() or -1
      if level_ < condition_configs.creator_level then
        return false
      end
    end
    if condition_configs.apiids then
      local finder_ = "," .. GetClientInfo():GetAppId() .. ","
      local ret = string.find("," .. condition_configs.apiids .. ",", finder_)
      if ret then
      else
        Log("apiids check fail \228\184\141\229\156\168\229\136\151\232\161\168\228\184\173")
        return false
      end
    elseif condition_configs.apiids_no then
      local finder_ = "," .. GetClientInfo():GetAppId() .. ","
      local ret = string.find("," .. condition_configs.apiids_no .. ",", finder_)
      if ret then
        Log("apiids_no check fail \229\156\168\231\166\129\230\173\162\229\136\151\232\161\168\228\184\173")
        return false
      end
    end
    if condition_configs.version_min then
      local version_min_ = GetClientInfo():clientVersionFromStr(condition_configs.version_min)
      local version_now_ = GetClientInfo():GetClientVersion()
      print("version=" .. version_min_ .. "/" .. version_now_)
      if version_min_ > version_now_ then
        print("version_min check fail")
        return false
      end
    end
    if condition_configs.version_max then
      local version_max_ = GetClientInfo():clientVersionFromStr(condition_configs.version_max)
      local version_now_ = GetClientInfo():GetClientVersion()
      Log("version=" .. version_max_ .. "/" .. version_now_)
      if version_max_ < version_now_ then
        Log("version_max check fail")
        return false
      end
    end
    if condition_configs.lang then
      local lang_ = get_game_lang()
      Log("lang=" .. lang_ .. " | " .. condition_configs.lang)
      if lang_ == condition_configs.lang then
      else
        Log("lang check fail")
        return false
      end
    end
    if condition_configs.langs then
      local finder_ = "," .. get_game_lang() .. ","
      local ret = string.find("," .. condition_configs.langs .. ",", finder_)
      Log("langs=" .. finder_ .. " | " .. condition_configs.langs)
      if ret then
      else
        Log("langs check fail")
        return false
      end
    elseif condition_configs.langs_no then
      if not isAbroadEvn() then
        condition_configs.langs_no = "7,9,16"
      end
      local finder_ = "," .. get_game_lang() .. ","
      local ret = string.find("," .. condition_configs.langs_no .. ",", finder_)
      if ret then
        Log("langs_no check fail --\229\156\168\231\166\129\230\173\162\229\136\151\232\161\168\228\184\173")
        return false
      end
    end
    if condition_configs.start_time then
      local now_ = getServerNow()
      local start_time_ = uu.get_time_stamp(condition_configs.start_time)
      if now_ < start_time_ then
        Log("start_time check fail")
        return false
      end
    end
    if condition_configs.end_time then
      local now_ = getServerNow()
      local end_time_ = uu.get_time_stamp(condition_configs.end_time)
      if now_ > end_time_ then
        Log("end_time check fail")
        return false
      end
    end
    local countrys = condition_configs.countrys or condition_configs.onCountrys
    local noCountrys = condition_configs.noCountrys or condition_configs.offCountrys
    if countrys then
      local curCountry = get_game_country() or ""
      local finder_ = "," .. curCountry .. ","
      local ret = string.find("," .. countrys .. ",", finder_)
      if ret then
      else
        Log("countrys check fail \228\184\141\229\156\168\229\136\151\232\161\168\228\184\173")
        return false
      end
    elseif noCountrys then
      local curCountry = get_game_country() or ""
      local finder_ = "," .. curCountry .. ","
      local ret = string.find("," .. noCountrys .. ",", finder_)
      if ret then
        Log("countrys check fail \229\156\168\231\166\129\230\173\162\229\136\151\232\161\168\228\184\173")
        return false
      end
    end
    return true
  elseif default_ then
    return true
  else
    return false
  end
end

function Get_Application_ID()
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    return 1016
  else
    return 1002
  end
end

function ShowLobbyPage()
  if GetInst("MainV2Config"):isUseMainV2() then
    ShowMiniLobby()
    print("ShowLobbyPage: call ShowMiniLobby")
  end
end

function IsPushEnter()
  local result = false
  if GetClientInfo():isAndroid() then
    result = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("isPushEnter"):setSignature("()Z"):build():invokeStatic():getBoolean()
  elseif GetClientInfo():isApple() then
    local ok, ret = luaoc.callStaticMethod("AppCenterManager", "isPushEnter")
    if ok then
      result = ret
    end
  end
  return result
end

function IsAutoLogin()
  local autoLogin = false
  if ns_version and ns_version.push_open_experiment_config then
    local data = ns_version.push_open_experiment_config
    if data.control == 0 then
      autoLogin = false
    else
      autoLogin = check_apiid_ver_conditions(data)
    end
  end
  return autoLogin
end

function ConvertTimeToStamp(strDate)
  local _, _, y, m, d, _hour, _min, _sec = string.find(strDate, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local timestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  return timestamp or 0
end

local user_room_center_server_ip = ""

function GetRoomServerIndexFromCache()
  return user_room_center_server_ip
end

function QueryRoomServerIndexFromServer()
  if GetInst("RoomService").ReqQueryCenterRoomServer then
    threadpool:work(function()
      local result = StrToTable(GetInst("RoomService"):ReqQueryCenterRoomServer())
      if result and result.data and next(result.data) then
        user_room_center_server_ip = result.data.ip and result.data.ip or ""
      end
      print("<<<<<<<<<<<<<<<<<<<<<<<<<< ", user_room_center_server_ip)
    end)
  end
end

function GetOpenWikiConfigResult()
  local isShow = false
  if ns_version.openwiki_config then
    local configs = ns_version.openwiki_config
    if configs.open == 1 then
      if check_apiid_ver_conditions(configs) and EmailBindingAwardCheckCondition6(configs.register_day) then
        print("OpenWikiConfig config is", configs)
        isShow = true
      end
    else
      isShow = false
    end
  end
  return isShow
end

function IsOpenWikiBtnShow(curScene)
  if GetOpenWikiConfigResult() and DefMgr.getWikiConfigDef then
    local wikiConfigDef = DefMgr:getWikiConfigDef(curScene)
    if wikiConfigDef ~= nil and wikiConfigDef.isShow == 1 then
      return true
    end
  end
  return false
end

function OpenWiki(curScene)
  if DefMgr.getWikiConfigDef then
    local wikiConfigDef = DefMgr:getWikiConfigDef(curScene)
    if wikiConfigDef ~= nil then
      local type = 2
      if wikiConfigDef.openWith == 1 then
        type = 1
      end
      open_http_link(wikiConfigDef.address, nil, type)
    else
      print("Harkey wiki config is nil ", curScene)
    end
  end
end

function ReportSettingInfo(isInit)
  if not ClientCurGame:isInGame() then
    return
  end
  local eventTb = {}
  eventTb.cid = CurWorld:getOWID()
  eventTb.standby1 = 2
  if isInit then
    eventTb.standby1 = 1
  end
  local iConfig = GetIWorldConfig()
  local view = iConfig:getGameData("view")
  if view == 2 then
    view = 3
  elseif view == 3 then
    view = 2
  end
  eventTb.standby2 = view
  eventTb.standby3 = iConfig:getGameData("view_distance") + 1
  eventTb.standby4 = iConfig:getGameData("autoSetViewDistance") + 1
  eventTb.standby5 = iConfig:getGameData("shadow") + 1
  eventTb.standby6 = iConfig:getGameData("reflect") + 1
  eventTb.standby7 = iConfig:getGameData("limiteFps") + 1
  eventTb.standby8 = iConfig:getGameData("fog") + 1
  eventTb.standby9 = iConfig:getGameData("treeshape") + 1
  eventTb.standby10 = {}
  eventTb.standby10.invite_pop = iConfig:getGameData("InviteSwitch") + 1
  eventTb.standby10.follow_access = iConfig:getGameData("cantrace") + 1
  eventTb.standby10.add_friend_pop = iConfig:getGameData("IgnoreFriendAdd") + 1
  eventTb.standby10.cpu_version = nil
  eventTb.standby10.gpu_version = nil
  eventTb.standby10.ram_total = nil
  eventTb.standby10.ram_unused = nil
  eventTb.standby10.ram_mini = nil
  local deviceInfo = MINIW__GetDeviceStorageInfo()
  if deviceInfo then
    local t_info = JSON:decode(deviceInfo)
    if t_info and next(t_info) then
      g_ASLog("------------ClenCacheMgr get info success !")
      g_ASLog(deviceInfo)
      if not GetClientInfo():isPC() then
        eventTb.standby10.ram_total = tonumber(t_info.RamTotal) / 1024
        eventTb.standby10.ram_unused = tonumber(t_info.AvailableRam) / 1024
      end
    else
      g_ASLog("MINIW__GetDeviceStorageInfo to json failed " .. deviceInfo)
    end
  else
    g_ASLog("MINIW__GetDeviceStorageInfo no info")
  end
  if GetClientInfo():isAndroid() then
    eventTb.standby10.cpu_version = GetClientInfo():GetCPUModel()
  end
  standReportEvent("1003", "GAME_OPEN_INFO", "SettingInfoUpdate", "success", eventTb)
end

function lua_uploadmgr_result(_flag, _worldId, _msg)
  local worldId
  if _worldId then
    worldId = tonumber(_worldId)
  end
  DebugUploadMap("[lua_uploadmgr_result]upload flag=", _flag, ",ret=", _flag == 0 and "success" or "failed", " worldId=", worldId, ",msg=", _msg)
  local updateInfo = GetInst("UploadMapMgr"):GetUploadMapInfo(worldId)
  if not updateInfo then
    DebugUploadMap("updateInfo is nil worldId=", worldId)
    return
  end
  DebugUploadMap("updateInfo.status=", updateInfo.status)
  if _flag == 0 then
    if updateInfo.status == EUploadMapStatus.Upload then
      DebugUploadMap("\228\184\138\228\188\160\229\174\140\230\136\144 worldId=", worldId, ",worldname=", updateInfo.name)
      GetInst("UploadMapMgr"):SetUploadStatus(worldId, EUploadMapStatus.Finish)
    end
  elseif updateInfo.status == EUploadMapStatus.Upload then
    if ClientCurGame and ClientCurGame:isInGame() then
    else
      ShowGameTips(GetS(41308))
    end
    GetInst("UploadMapMgr"):SetUploadStatus(worldId, EUploadMapStatus.Upload, {process = 0})
    GetInst("UploadMapMgr"):SetUploadStatus(worldId, EUploadMapStatus.Ready)
    return
  end
end

function urlDecode(s)
  s = string.gsub(s, "%%(%x%x)", function(h)
    return string.char(tonumber(h, 16))
  end)
  return s
end

function urlEncode(s)
  s = string.gsub(s, "([^%w%.%- _])", function(c)
    return string.format("%%%02X", string.byte(c))
  end)
  return string.gsub(s, " ", "+")
end

function GetClientTypeForString()
  local default_ = "pc"
  if GetClientInfo():isAndroid() then
    default_ = "android"
  elseif GetClientInfo():isApple() then
    default_ = "apple"
  end
  return default_
end

function g_uNameLoginCommonParam()
  return {
    env = get_game_env(),
    channel = tostring(GetClientInfo():getApiId() or "nil"),
    app_version = GetClientInfo():clientVersion() or 0,
    device_id = GetClientInfo().getDeviceID and GetClientInfo():getDeviceID() or "",
    lang = get_game_lang(),
    client_type = GetClientTypeForString(),
    session_id = get_session_id()
  }
end

function g_GetSortTableParam(t, bEncodeValue)
  if not t or type(t) ~= "table" then
    return
  end
  local tmp = {}
  for k, v in pairs(t) do
    table.insert(tmp, {key = k, value = v})
  end
  table.sort(tmp, function(paramA, paramB)
    local length = math.min(string.len(paramA.key), string.len(paramB.key))
    for i = 1, length do
      local aByte = string.byte(paramA.key, i)
      local bByte = string.byte(paramB.key, i)
      if aByte ~= bByte then
        return aByte < bByte
      end
    end
    return string.len(paramA.key) < string.len(paramB.key)
  end)
  local paramStr = ""
  for i, v in ipairs(tmp) do
    local value = bEncodeValue == true and urlEncode(v.value) or v.value
    paramStr = string.format("%s&%s=%s", paramStr, v.key, value)
  end
  paramStr = string.sub(paramStr, 2)
  return paramStr
end

function ChangeLegalUserName(srcString)
  if not srcString then
    return
  end
  local rightChar = "%w@+-._/:?=#&~^!%%"
  local replaceFlag = false
  local destString = string.gsub(srcString, "[^" .. rightChar .. "]", function(str)
    local ascCode = string.byte(str)
    if not ascCode or 126 < ascCode or ascCode < 33 then
      replaceFlag = true
      MiniLog("[ChangeLegalUserName]\233\157\158\230\179\149\229\173\151\231\172\166 str=", str, ",code=", ascCode)
      return ""
    end
    return str
  end)
  if replaceFlag then
    MiniLog("[ChangeLegalUserName]convert result=", destString)
  end
  return string.lower(destString)
end

function CheckUserNameInput(uname)
  if NewLoginSystem_CheckUserNameValid then
    return NewLoginSystem_CheckUserNameValid(uname)
  else
    local code = ErrorCode.OK
    local ret = true
    if #uname < 6 or 16 < #uname then
      code = ErrorCode.REG_UNAME_LENGTH
      ret = false
    elseif string.match(uname, "^%a[%w_]*$") ~= uname then
      code = ErrorCode.REG_UNAME_INVALID
      ret = false
    end
    return ret, GetS(t_ErrorCodeToString[code]), code
  end
end

function GetFacebookEntranceConfig()
  if LoginService and LoginService:UseLoginV2() then
    if ns_version.facebook_btn then
      local appid = GetClientInfo():GetAppId()
      local channelConfig = ns_version.facebook_btn[appid]
      if channelConfig then
        if channelConfig.btn == 1 then
          return check_apiid_ver_conditions_shop(channelConfig)
        elseif channelConfig.btn == 0 then
          return false
        end
      end
    end
    return false
  else
    return check_apiid_ver_conditions(ns_version.facebook_bind_btn, false)
  end
end

function GetAppleEntranceConfig()
  if LoginService and LoginService:UseLoginV2() then
    if ns_version.apple_btn then
      local appid = GetClientInfo():GetAppId()
      local channelConfig = ns_version.apple_btn[appid]
      if channelConfig then
        if channelConfig.btn == 1 then
          return check_apiid_ver_conditions_shop(channelConfig)
        elseif channelConfig.btn == 0 then
          return false
        end
      end
    end
    return false
  else
    return false
  end
end

function GetGoogleEntranceConfig()
  if LoginService and LoginService:UseLoginV2() then
    if ns_version.google_btn then
      local appid = GetClientInfo():GetAppId()
      local channelConfig = ns_version.google_btn[appid]
      if channelConfig then
        if channelConfig.btn == 1 then
          return check_apiid_ver_conditions_shop(channelConfig)
        elseif channelConfig.btn == 0 then
          return false
        end
      end
    end
    return false
  else
    return false
  end
end

function GetTheTableSize(tb)
  local count = 0
  if type(tb) == "table" then
    for _, __ in pairs(tb) do
      count = count + 1
    end
  end
  return count
end

function g_GetMiniPayload(isEncode)
  return GetInst("MutualParamsMgr"):GetMiniPayload(isEncode)
end

function g_GetMiniAuth(isEncode)
  return GetInst("MutualParamsMgr"):GetMiniAuth(isEncode)
end

function g_SetMutualParamsWhenLogin(mini_auth, mini_token, extraInfo)
  GetInst("MutualParamsMgr"):SetMutualParamsWhenLogin(mini_auth, mini_token, extraInfo)
end

function g_GetHeaderNamePayload()
  return GetInst("MutualParamsMgr"):GetHeaderNamePayload()
end

function g_GetHeaderNameAuth()
  return GetInst("MutualParamsMgr"):GetHeaderNameAuth()
end

function g_GetHeaderNameToken()
  return GetInst("MutualParamsMgr"):GetHeaderNameToken()
end

function if_show_gender()
  return false
end

local zero_width_chars = {
  table.concat({
    string.char(226),
    string.char(128),
    string.char(139)
  }),
  table.concat({
    string.char(226),
    string.char(128),
    string.char(140)
  }),
  table.concat({
    string.char(226),
    string.char(128),
    string.char(141)
  }),
  table.concat({
    string.char(226),
    string.char(128),
    string.char(142)
  }),
  table.concat({
    string.char(226),
    string.char(128),
    string.char(143)
  }),
  table.concat({
    string.char(226),
    string.char(128),
    string.char(170)
  }),
  table.concat({
    string.char(226),
    string.char(128),
    string.char(171)
  }),
  table.concat({
    string.char(226),
    string.char(128),
    string.char(172)
  }),
  table.concat({
    string.char(226),
    string.char(128),
    string.char(173)
  }),
  table.concat({
    string.char(226),
    string.char(128),
    string.char(174)
  }),
  table.concat({
    string.char(226),
    string.char(129),
    string.char(170)
  }),
  table.concat({
    string.char(226),
    string.char(129),
    string.char(171)
  }),
  table.concat({
    string.char(226),
    string.char(129),
    string.char(172)
  }),
  table.concat({
    string.char(226),
    string.char(129),
    string.char(173)
  }),
  table.concat({
    string.char(226),
    string.char(129),
    string.char(174)
  }),
  table.concat({
    string.char(226),
    string.char(129),
    string.char(175)
  })
}

function FilterZeroWidthChar(str)
  if "string" ~= type(str) then
    return ""
  end
  local tempStr = str
  for _, value in ipairs(zero_width_chars) do
    tempStr = string.gsub(tempStr, value, "")
  end
  return tempStr
end

function deep_copy_table_and_func(obj)
  if type(obj) == "table" then
    local temp = {}
    for k, v in pairs(obj) do
      if v == nil then
        temp[k] = nil
      elseif v == false then
        temp[k] = false
      else
        temp[k] = deep_copy_table(v)
      end
    end
    return temp
  elseif type(obj) == "string" or type(obj) == "number" or type(obj) == "boolean" then
    return obj
  elseif type(obj) == "function" then
    return obj
  end
end

function InlineWebCloseCallback()
end

function OpenNewMiniUICreateWorld()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/GameHallCommon",
    "miniui/miniworld/CreateWorld"
  })
  GetInst("MiniUIManager"):OpenUI("CreateWorldRuleFrame", "miniui/miniworld/CreateWorld", "CreateWorldAutoGen", {})
end

local OnClosNewMiniUICreateWorldNeedShowLobby = flase

function SetNeedSkipOnCloseCreateWorld()
  OnClosNewMiniUICreateWorldNeedShowLobby = true
end

function CloseNewMiniUICreateWorldCallback()
  if OnClosNewMiniUICreateWorldNeedShowLobby then
    ShowLobby()
    OnClosNewMiniUICreateWorldNeedShowLobby = false
  end
end

function tryReport_JoinByInvite_success(param)
  local data = GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eJoinByFriend)
  if data then
    local cid = param.cid or GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eCid)
    local eventTb = {
      cid = cid,
      standby1 = 1,
      standby3 = data.uin,
      standby4 = data.cloudServerZone
    }
    standReportEvent(data.sID, data.cID, data.oID, data.event, eventTb)
    GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eJoinByFriend)
  end
end

function LuckSquare_ReportEvent(programID, componentID, event_code, ext)
  standReportEvent("2104", programID, componentID, event_code, ext)
end

function getBonfireCookingTime()
  return LuaConstants:get().bonfireCookingTime
end

function GetResShopUrlByCountryCode(useCountry)
  local cz = useCountry or gFunc_getCountry()
  local serverMaps = ns_version.cloud_service_map or {}
  local serCountry = ns_version.cloud_service_country or {}
  local czIdx = serCountry[cz]
  if czIdx then
    local info = serverMaps[czIdx]
    if info then
      return info.resshop
    else
      MiniLog("GetResShopUrlByCountryCode info is nil, czIdx=", tostring(czIdx))
    end
  else
    MiniLog("GetResShopUrlByCountryCode czIdx is nil, cz=", tostring(cz))
  end
  local defaultUrl
  if IsOverseasVer() or isAbroadEvn() then
    defaultUrl = "http://cs-resshop-hk.miniworldgame.com:8888"
  else
    defaultUrl = "http://cs-resshop.mini1.cn:80"
  end
  return ns_version.cloud_resshop or defaultUrl
end
