local string = _G.string
local tostring = _G.tostring
local getglobal = _G.getglobal
local check_apiid_ver_conditions = _G.check_apiid_ver_conditions
local ShowGameTips = _G.ShowGameTips
local GetS = _G.GetS
local IsAndroidBlockark = _G.IsAndroidBlockark
local IsIosPlatform = _G.IsIosPlatform
local IsProtectMode = _G.IsProtectMode
local Log = _G.Log
local print = _G.print
t_share_data = {
  platformName = {},
  imgPath = nil,
  url = nil,
  title = nil,
  text = nil,
  shareScene = nil,
  shareModelId = "",
  worldName = "",
  authorNmae = "",
  authorUin = "",
  thumb_md5 = "",
  MAX_PLATFORM_COUNT = 9,
  m_tShareParams = {},
  ShareType = {
    TEXT = 0,
    MAP = 1,
    SKIN = 2,
    RIDE = 3,
    ROLE = 4,
    AVATAR = 5,
    SCREENSHOT = 6,
    BATTLE_VICTORY = 7,
    BATTLE_FAILURE = 8,
    URL = 9,
    ACHIEVE = 10,
    CHAMELEON = 11,
    WEAPON = 12,
    GREATEWALL_GUARD = 13,
    DOULUO_TEAM = 14
  }
}

function t_share_data:GetShareTypeConstants()
  return self.SHARE_TYPE
end

function t_share_data:SetMiniShareParameters(tShareParams, RewardDisplay)
  self.m_tShareParams = tShareParams
  self.m_clsRewardDisplay = RewardDisplay
  tShareParams.nickname = AccountManager:getNickName()
end

function t_share_data:GetMiniShareParameters()
  return self.m_tShareParams
end

function t_share_data:ReshowRewardDisplay()
  local print, Log = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("ReshowRewardDisplay(): ")
  local RewardDisplay = self.m_clsRewardDisplay
  if RewardDisplay and DecoratorUtils:hasInner(RewardDisplay) then
    RewardDisplay:show()
    self.m_clsRewardDisplay = nil
  end
end

function t_share_data:ShowNextRewardDisplay()
  local print, Log = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("ShowNextRewardDisplay(): ")
  local RewardDisplay = self.m_clsRewardDisplay
  print("ShowNextRewardDisplay(): RewardDisplay = ", RewardDisplay)
  if RewardDisplay then
    RewardDisplay:onConfirm()
    self.m_clsRewardDisplay = nil
  end
end

local m_szShareType, m_nShareId

function QQShareResult(result)
  Log("QQShareResult:" .. result)
  if result == 0 and m_szShareType then
    Log("QQShareResult m_szShareType:" .. m_szShareType)
    if m_szShareType == "ride" then
      WWW_ma_qq_member_action("nil", "qq_member_share_ride", m_nShareId, ns_ma.func.download_callback_empty)
    elseif m_szShareType == "skin" then
      WWW_ma_qq_member_action("nil", "qq_member_share_skin", m_nShareId, ns_ma.func.download_callback_empty)
    elseif m_szShareType == "chameleon" then
      WWW_ma_qq_member_action("nil", "qq_member_share_skin", m_nShareId, ns_ma.func.download_callback_empty)
    elseif m_szShareType == "role" then
      WWW_ma_qq_member_action("nil", "qq_member_share_role", m_nShareId, ns_ma.func.download_callback_empty)
    elseif m_szShareType == "map" then
      WWW_ma_qq_member_action("nil", "qq_member_share_map", m_nShareId, ns_ma.func.download_callback_empty)
    elseif m_szShareType == "battle" then
      WWW_ma_qq_member_action("nil", "qq_member_share_battle", m_nShareId, ns_ma.func.download_callback_empty)
    elseif m_szShareType == "weapon" then
      WWW_ma_qq_member_action("nil", "qq_member_share_weapon", m_nShareId, ns_ma.func.download_callback_empty)
    end
  end
end

function GetSharePlatformJsonStr(bShareToMiniFriends)
  if bShareToMiniFriends == nil then
    bShareToMiniFriends = false
  end
  ns_version.qq_share = ns_version.qq_share or {}
  local t_shareEnable = {
    minifriends = bShareToMiniFriends,
    wxfriends = false,
    wx = false,
    qq = false,
    qzone = false,
    facebook = not IsProtectMode()
  }
  if check_apiid_ver_conditions(ns_version.qq_share.wxfriends) then
    t_shareEnable.wxfriends = true
  end
  if check_apiid_ver_conditions(ns_version.qq_share.wx) then
    t_shareEnable.wx = true
  end
  if check_apiid_ver_conditions(ns_version.qq_share.qq) then
    t_shareEnable.qq = true
  end
  if check_apiid_ver_conditions(ns_version.qq_share.qzone) then
    t_shareEnable.qzone = true
  end
  local jsonStr = JSON:encode(t_shareEnable)
  return jsonStr
end

function SaveShareParams()
  local str
  str = GetChannelConfig():getVersionParamStrNoCheck("shareUrlIcon", info_str or GetS(3600))
  SnapshotForShare:setParam(SHARE_SHAREURLICON, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("wechatUrlTitle", info_str or GetS(3601))
  SnapshotForShare:setParam(SHARE_WECHATURLTITLE, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("wechatUrlText", info_str or GetS(3602))
  SnapshotForShare:setParam(SHARE_WECHATURLTEXT, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("qqUrlTitle", info_str or GetS(3603))
  SnapshotForShare:setParam(SHARE_QQURLTITLE, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("qqUrlText", info_str or GetS(3604))
  SnapshotForShare:setParam(SHARE_QQURLTEXT, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("sinaUrlTitle", info_str or GetS(3605))
  SnapshotForShare:setParam(SHARE_SINAURLTITLE, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("googleplusUrlText", info_str or GetS(3602))
  SnapshotForShare:setParam(SHARE_GOOGLEPLUSURLTEXT, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("facebookUrlText", info_str or GetS(3602))
  SnapshotForShare:setParam(SHARE_FACEBOOKURLTEXT, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("twitterUrlText", info_str or GetS(3602))
  SnapshotForShare:setParam(SHARE_TWITTERURLTEXT, str)
end

function GetDefaultShareUrl()
  return (IsAndroidBlockark() or IsIosPlatform()) and GetBaseShareUrl() .. "&type=_m" or ""
end

function GetBaseShareUrl()
  return ClientUrl:GetUrlString("HttpOpenMiniWorld", "l=") .. get_game_lang_str()
end

function _G.MiniwShare(imgPath, url, title, content)
  if title == nil then
    title = ""
  end
  if content == nil then
    content = ""
  end
  SetShareData(imgPath, url, title, content)
  getglobal("ShareOnOptionMenuFrame"):Show()
end

function MiniwShareEx(filepath, callback_Failed, callback_ShareToQQ)
  local snapshotPath = GetClientInfo():getDataDir() .. filepath
  if SnapshotForShare:saveSnapshot(filepath) then
    Log("ShareOnGetItem: saveSnapshot succeed, path = " .. snapshotPath)
    ShareToDynamic:SetPicName(filepath)
    if not IsShouQChannel(GetClientInfo():GetAppId()) then
      MiniwShare(snapshotPath, t_share_data.url, t_share_data.title, t_share_data.text)
    else
      if callback_ShareToQQ then
        callback_ShareToQQ()
      end
      SdkManager:shareToQQ(snapshotPath, t_share_data.url, t_share_data.title, t_share_data.text)
    end
  else
    Log("ShareOnGetItem: saveSnapshot failed, path = " .. snapshotPath)
    if callback_Failed then
      callback_Failed()
    end
  end
end

function StartShareOnGetItem(type, id, url, title, content)
  repeat
    do break end -- pseudo-goto
    if IsAndroidBlockark() and IsProtectMode() then
      ShowGameTips(GetS(4842), 3)
      return
    end
  until true
  check_ma_share("item_" .. type)
  m_szShareType = type
  m_nShareId = id
  if IsAndroidBlockark() or IsIosPlatform() then
    t_share_data.url = url or ""
  else
    t_share_data.url = ""
  end
  t_share_data.text = content and content or GetS(1504)
  getglobal("ShareOnGetItem"):Show()
end

local m_nSnapshotType = -1

function StartShareOnScreenshot(type, id, snapshotType, url, title, content)
  repeat
    do break end -- pseudo-goto
    if IsAndroidBlockark() and IsProtectMode() then
      ShowGameTips(GetS(4842), 3)
      return
    end
  until true
  check_ma_share("screenshot_" .. type)
  m_szShareType = type
  m_nShareId = id
  t_share_data.url = (IsAndroidBlockark() or IsIosPlatform()) and url or ""
  t_share_data.title = title and title or ""
  t_share_data.text = content and content or GetS(1505)
  m_nSnapshotType = snapshotType and snapshotType or 2
  getglobal("ShareOnScreenshot"):Show()
end

function StartShareUrl(url, stringId)
  repeat
    do break end -- pseudo-goto
    if IsAndroidBlockark() and IsProtectMode() then
      ShowGameTips(GetS(4842), 3)
      return
    end
  until true
  check_ma_share("url")
  if bShareToMiniFriends == nil then
    bShareToMiniFriends = false
  end
  local str
  if stringId then
    str = GetS(stringId)
  else
    str = GetS(4767)
  end
  SaveShareParams()
  MiniwShare("", url, str)
end

local ShareActivityFrame, ShareActivityFramePic
local isShareActivityClick = false

function StartShareActivity()
  local imgpath = ""
  local url = ClientUrl:GetUrlString("HttpShareActivity", "type=open_minibeans")
  local title = "\229\136\134\228\186\171\229\141\179\233\128\129\232\191\183\228\189\160\232\177\134\239\188\140\229\191\171\230\157\165\228\184\128\232\181\183\232\150\133\231\190\138\230\175\155\229\149\138\239\188\129"
  local content = "\230\136\145\229\156\168\231\142\169\232\182\133\229\165\189\231\142\169\231\154\132\230\178\153\231\155\146\230\184\184\230\136\143\227\128\138\232\191\183\228\189\160\228\184\150\231\149\140\227\128\139\239\188\140\229\191\171\230\157\165\228\184\128\232\181\183\229\136\155\233\128\160\230\150\176\229\156\176\229\155\190\229\144\167\239\188\129"
  isShareActivityClick = false
  getglobal("ShareActivityFrameAuthorName"):SetText("@" .. GetS(1254, AccountManager:getNickName(), GetMyUin()))
  if not ShareActivityFrame or not ShareActivityFramePic then
    ShareActivityFrame = getglobal("ShareActivityFrame")
    ShareActivityFramePic = getglobal("ShareActivityFramePic")
  end
  local weekday = os.date("%w", AccountManager:getSvrTime())
  if weekday == 0 then
    weekday = 7
  end
  local picKey = "picture" .. weekday
  local picPath = "ui/mobile/texture2/bigtex/shengli.png"
  if ns_shop_config2.share_cfg[picKey] then
    local filePath = g_download_root .. "activityPic_" .. ns_advert.func.trimUrlFile(ns_shop_config2.share_cfg[picKey])
    gFunc_isStdioFileExist(filePath)
    picPath = filePath
  end
  ShareActivityFramePic:SetTexture(picPath)
  ShareActivityFrame:Show()
  SetSnapshottypeValue(0)
  SnapshotForShare:requestSaveSnapshot(1)
  local filepath = "SnapshotForShare" .. ".png"
  if gFunc_isStdioFileExist(filepath) then
    gFunc_deleteStdioFile(filepath)
  end
  local i = 1
  while i < 10 do
    if SnapshotForShare:isSnapshotFinished() then
      print("ShareIconBtnTemplate_OnClick MiniwShareEx ", filepath)
      MiniwShare(imgpath, url, title, content)
      return
    end
    i = i + 1
    threadpool:wait(0.1)
  end
  ShareActivityFrame:Hide()
end

function ShareActivityFrame_OnShow()
end

function ShareActivityFrame_OnHide()
  local filepath = g_download_root .. "activity_share_tmp.png"
  if gFunc_isStdioFileExist(filepath) then
    gFunc_deleteStdioFile(filepath)
  end
  print("NotifyShareOrWatchAD  Share", isShareActivityClick)
  if isShareActivityClick then
    isShareActivityClick = false
    NotifyShareOrWatchAD(1)
  end
end

function StartMiniworksMapShare(map)
  repeat
    do break end -- pseudo-goto
    if IsAndroidBlockark() and IsProtectMode() then
      ShowGameTips(GetS(4842), 3)
      return
    end
  until true
  local map = MiniWorksMapShare_CurrentMap
  local worldDesc = AccountManager:findWorldDesc(map.owid)
  local imgPath = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. map.download_thumb_md5 .. ".png_"
  local url = ClientUrl:GetUrlString("HttpOpenMiniWorld", "type=m&i=") .. tostring(map.owid)
  local title = ""
  local connoisseurCount = tonumber(map.push_up3)
  local content = ""
  if 0 < connoisseurCount then
    content = GetS(1501, map.name, map.download_count, map.push_up3)
  else
    content = GetS(1500, map.name, map.download_count)
  end
  connoisseurCount = nil
  MiniwShare(imgPath, url, title, content)
end

function OnSnapshotForShareFinished()
  local print = Android:Localize(Android.SITUATION.CHANNEL)
  print("OnSnapshotForShareFinished(): m_nSnapshotType = ", m_nSnapshotType)
  local getglobal = getglobal
  GetClientInfo():setClickEffectEnabled(true)
  if m_nSnapshotType == 2 then
    if not GetClientInfo():isPC() then
      getglobal("UIHideFrameExitBtn"):Show()
      getglobal("UIHideFrameScreenshotBtn"):Show()
    end
  elseif m_nSnapshotType == 3 then
    getglobal("ActivityFrameZhishuShareBtn"):Show()
    getglobal("ActivityFrameZhishuShareCloseBtn"):Show()
  elseif m_nSnapshotType == 4 then
    ARStoreFrameBottomHideBtn_OnClick()
    getglobal("ARStoreFrameBottom"):Show()
  elseif m_nSnapshotType == 100 then
    local fileName = "./data/" .. "MiniPassword" .. os.time() .. ".png"
    local snapshotPath = GetClientInfo():getDataDir() .. fileName
    print("fileName = " .. fileName)
    threadpool:work(function()
      threadpool:wait(0.1)
      if SnapshotForShare:saveSnapshot(fileName) then
        print("Password: OK, path = " .. snapshotPath)
        if IsIosPlatform() then
          GetClientInfo():scanImage(snapshotPath)
        end
        if GetClientInfo():isAndroid() then
          GetClientInfo():scanImage(snapshotPath)
        end
      else
        print("Password: Failed, path = " .. snapshotPath)
      end
      getglobal("ActivateAccountFrame"):Hide()
      local ctrl = GetInst("UIManager"):GetCtrl("ActivateAccount")
      if ctrl then
        ctrl:CloseBtn_OnClick()
      else
        print("OnSnapshotForShareFinished ActivateAccount get fail")
      end
    end)
  elseif m_nSnapshotType == 101 then
    local fileName = "screenImgCapture.png"
    print("OnSnapshotForShareFinished(): fileName = ", fileName)
    local snapshotPath = GetClientInfo():getDataDir() .. "/" .. fileName
    print("OnSnapshotForShareFinished(): snapshotPath = ", snapshotPath)
    if SnapshotForShare:saveSnapshot(fileName) then
      print("OnSnapshotForShareFinished(): saveSnapshot ")
      if GetClientInfo().ScreenCaptureCallback then
        print("OnSnapshotForShareFinished(): ScreenCaptureCallback ")
        GetClientInfo():ScreenCaptureCallback(snapshotPath)
      end
    else
      print("OnSnapshotForShareFinished(): saveSnapshot failed ")
    end
  elseif m_nSnapshotType == 102 then
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.Tool_SnapImgSuccess)
  end
end

function SetSnapshottypeValue(value)
  Log("SetSnapshottypeValue: value = " .. value)
  m_nSnapshotType = value
end

local Sharescreenshot = {
  OnGetItem = true,
  OnScreenshot = true,
  IsSaveSnapshot = false,
  Game = true,
  MiniWork = true,
  ScreenshotStyle = true
}

function GetSharescreenshot()
  return Sharescreenshot
end

local fpsbutton = true

function ShareOnGetItem_OnLoad()
  this:setUpdateTime(0)
end

function ShareOnGetItem_OnShow()
  local getglobal = getglobal
  if not check_apiid_ver_conditions(ns_version.qq_share.show_QR_code) then
    getglobal("ShareOnGetItemShareCode"):Hide()
  end
  if getglobal("ShareOnGetItemShareCode"):IsShown() then
    getglobal("ShareOnGetItemRoleInfo"):SetPoint("topright", "ShareOnGetItem", "topright", -50, 150)
  else
    getglobal("ShareOnGetItemRoleInfo"):SetPoint("topright", "ShareOnGetItem", "topright", 0, 0)
  end
  if isShouQPlatform() and iOSShouQConfig(6, true) then
    getglobal("ShareOnGetItemShareCode"):Show()
    getglobal("ShareOnGetItemShareCodeQRCode"):SetTextureHuiresXml("ui/mobile/texture0/common.xml")
    getglobal("ShareOnGetItemShareCodeQRCode"):SetTexUV("fxjm_erweima_qq")
    getglobal("ShareOnGetItemRoleInfo"):SetPoint("topright", "ShareOnGetItem", "topright", -50, 200)
    getglobal("ShareOnGetItemShareCode"):SetSize(160, 160)
    getglobal("ShareOnGetItemShareCode"):SetPoint("topright", "ShareOnScreenshot", "topright", -50, 300)
  end
  if GetIWorldConfig():getGameData("fpsbuttom") == 1 then
    fpsbutton = true
    DebugMgr:setRenderInfoFPS(true)
  end
  GetClientInfo():setClickEffectEnabled(false)
  m_nSnapshotType = 1
  local headIndex = AccountManager:getRoleModel()
  local skinModel = AccountManager:getRoleSkinModel()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      headIndex = skinDef.Head
    end
  end
  getglobal("ShareOnGetItemRoleInfoPlayerUid"):SetText("@" .. GetS(1254, AccountManager:getNickName(), GetMyUin()))
  local yearImgNames = {
    "fu.png",
    "lu.png",
    "shou.png",
    "xi.png"
  }
  local yearImgName = yearImgNames[math.random(1, #yearImgNames)]
  getglobal("ShareOnGetItemSpecImgImg"):SetTexUV(yearImgName)
  local ItemShareTitle = getglobal("ShareOnGetItemShareTitleTitle1")
  local Textwidth = ItemShareTitle:GetTextExtentWidth(ItemShareTitle:GetText())
  if Textwidth == 0 or ItemShareTitle:GetText() == "" then
    ItemShareTitle:Hide()
    getglobal("ShareOnGetItemShareTitleBkg"):Hide()
  else
    ItemShareTitle:Show()
    getglobal("ShareOnGetItemShareTitleBkg"):Show()
  end
  local nline = math.ceil(Textwidth / 600) + 1
  local titleHeight = 24 * nline + 2 * (nline - 1)
  if Textwidth < 600 then
    ItemShareTitle:SetSize(Textwidth + 50, titleHeight)
    getglobal("ShareOnGetItemShareTitleBkg"):SetSize(Textwidth + 80, titleHeight + 30)
  else
    ItemShareTitle:SetSize(600, titleHeight)
    getglobal("ShareOnGetItemShareTitleBkg"):SetSize(610, titleHeight + 30)
  end
  SnapshotForShare:requestSaveSnapshot(1)
end

function ShareOnGetItem_OnHide()
  Log("*************** ShareOnGetItem_OnHide ***************")
  Sharescreenshot.OnGetItem = true
end

function ShareOnGetItem_OnUpdate()
  if SnapshotForShare:isSnapshotFinished() and Sharescreenshot.OnGetItem then
    Sharescreenshot.OnGetItem = false
    if fpsbutton then
      DebugMgr:setRenderInfoFPS(false)
      fpsbutton = false
    end
    local svrtime = ""
    if IsAndroidBlockark() then
      svrtime = AccountManager:getSvrTime()
    end
    local filepath = "SnapshotForShare" .. svrtime .. ".png"
    MiniwShareEx(filepath)
  end
end

function ShareOnScreenshot_OnLoad()
  this:setUpdateTime(0)
end

function ShareOnScreenshot_OnShow()
  if IsStandAloneMode() then
    return
  end
  Sharescreenshot.IsSaveSnapshot = false
  local getglobal = getglobal
  Log("*************** ShareOnScreenshot_OnShow ***************")
  if not check_apiid_ver_conditions(ns_version.qq_share.show_QR_code) then
    getglobal("ShareOnScreenshotShareCode"):Hide()
  end
  if getglobal("ShareOnScreenshotShareCode"):IsShown() then
    getglobal("ShareOnScreenshotPlayerName"):SetPoint("topright", "ShareOnScreenshot", "topright", -120, 70)
  else
    getglobal("ShareOnScreenshotPlayerName"):SetPoint("topright", "ShareOnScreenshot", "topright", -7, 70)
  end
  if isShouQPlatform() and iOSShouQConfig(6, true) then
    getglobal("ShareOnScreenshotShareCode"):Show()
    getglobal("ShareOnScreenshotShareCodeQRCode"):SetTextureHuiresXml("ui/mobile/texture0/common.xml")
    getglobal("ShareOnScreenshotShareCodeQRCode"):SetTexUV("fxjm_erweima_qq")
    getglobal("ShareOnScreenshotPlayerName"):SetPoint("topright", "ShareOnScreenshot", "topright", -50, 200)
    getglobal("ShareOnScreenshotShareCode"):SetSize(160, 160)
    getglobal("ShareOnScreenshotShareCode"):SetPoint("topright", "ShareOnScreenshot", "topright", -50, 250)
  end
  getglobal("GongNengFrameScreenshotBtn"):Hide()
  getglobal("GongNengFrameOpenCameraModeBtn"):Hide()
  if GetIWorldConfig():getGameData("fpsbuttom") == 1 then
    fpsbutton = true
    DebugMgr:setRenderInfoFPS(true)
  end
  GetClientInfo():setClickEffectEnabled(false)
  if m_nSnapshotType == 2 then
    getglobal("UIHideFrameExitBtn"):Hide()
    getglobal("UIHideFrameScreenshotBtn"):Hide()
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc then
      if IsInHomeLandMap and IsInHomeLandMap() then
        getglobal("ShareOnScreenshotMapName"):SetText(GetS(42002, DefMgr:filterString(worldDesc.realNickName)))
      else
        getglobal("ShareOnScreenshotMapName"):SetText(GetS(1252, DefMgr:filterString(worldDesc.worldname)))
      end
      getglobal("ShareOnScreenshotAuthorName"):SetText(GetS(1253, DefMgr:filterString(worldDesc.realNickName), worldDesc.realowneruin))
      getglobal("ShareOnScreenshotPlayerName"):SetText("@" .. GetS(1254, DefMgr:filterString(AccountManager:getNickName()), GetMyUin()))
    else
      local roomDesc
      local roomInfo = AllRoomManager.RoomsCache[AllRoomManager.CurrentChooseRoomIdx]
      if roomInfo and roomInfo.type then
        if roomInfo.type == AllRoomManager.RoomType.Normal then
          roomDesc = AccountManager:getIthRoom(roomInfo.roomid - 1)
        elseif roomInfo.type == AllRoomManager.RoomType.CloudServer then
          roomDesc = AllRoomManager.CSRoomsList[roomInfo.roomid]
          local serverid = roomDesc._k_
          local uin, roomid = getRoomUinAndRoomID(serverid)
          local profile = PlayerProfileCtrl:GetProfileUin(uin)
          if not profile then
            local code, ret = PlayerProfileCtrl:ReqPlayerProfile(uin)
            if code == 0 then
              profile = ret[1]
            end
          end
          roomDesc.ownername = profile.profile and profile.profile.RoleInfo and profile.profile.RoleInfo.NickName or ""
          roomDesc.owneruin = uin
          roomDesc.roomname = roomDesc.room_name
        end
      end
      if roomDesc then
        getglobal("ShareOnScreenshotMapName"):SetText(GetS(1252, roomDesc.roomname))
        getglobal("ShareOnScreenshotAuthorName"):SetText(GetS(1253, roomDesc.ownername, roomDesc.owneruin))
        getglobal("ShareOnScreenshotPlayerName"):SetText("@" .. GetS(1254, AccountManager:getNickName(), GetMyUin()))
      end
      Log("ShareOnScreenshot_OnShow worldDesc is nil")
    end
  else
    getglobal("ShareOnScreenshotMapName"):SetText("")
    getglobal("ShareOnScreenshotAuthorName"):SetText("")
    getglobal("ShareOnScreenshotPlayerName"):SetText("")
  end
  Sharescreenshot.IsSaveSnapshot = true
  SnapshotForShare:requestSaveSnapshot(1)
end

function ShareOnScreenshot_OnHide()
  if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MAP) then
    getglobal("GongNengFrameScreenshotBtn"):Show()
    getglobal("GongNengFrameOpenCameraModeBtn"):Show()
  end
  if m_nSnapshotType == 2 then
  elseif m_nSnapshotType == 3 then
    getglobal("ActivityFrameZhishuShareBtn"):Show()
    getglobal("ActivityFrameZhishuShareCloseBtn"):Show()
  end
  Sharescreenshot.OnScreenshot = true
  Log("*************** ShareOnScreenshot_OnHide ***************")
end

function ShareOnScreenshot_OnUpdate()
  local getglobal = _G.getglobal
  local SetMenuFrame = getglobal("SetMenuFrame")
  if SetMenuFrame:IsShown() then
    ShareOnOptionMenuFrame_OnClick()
    return
  end
  if SnapshotForShare:isSnapshotFinished() and Sharescreenshot.OnScreenshot and Sharescreenshot.IsSaveSnapshot then
    Sharescreenshot.OnScreenshot = false
    if fpsbutton then
      DebugMgr:setRenderInfoFPS(false)
      fpsbutton = false
    end
    local svrtime = ""
    if IsAndroidBlockark() then
      svrtime = AccountManager:getSvrTime()
    end
    local filepath = "SnapshotForShare" .. svrtime .. ".png"
    MiniwShareEx(filepath, function()
      getglobal("ActivityFrameZhishuShareBtn"):Show()
      getglobal("ActivityFrameZhishuShareCloseBtn"):Show()
    end)
  end
end

function GamesharingFrame_OnLoad()
  this:setUpdateTime(0)
end

function GamesharingFrame_OnShow()
  Log("*************** GamesharingFrame_OnShow ***************")
  local Sharescreenshot = GetSharescreenshot()
  Sharescreenshot.MiniWork = true
  if GetIWorldConfig():getGameData("fpsbuttom") == 1 then
    fpsbutton = true
    DebugMgr:setRenderInfoFPS(true)
  end
  local briefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  local result = briefInfo.cgamevar[1]
  print("result:sda", result)
  getglobal("GamesharingFrameShareTitleTitle1"):SetText(GetS(1252, t_share_data.worldName))
  getglobal("GamesharingFrameShareTitleTitle2"):SetText(GetS(1253, t_share_data.authorNmae, t_share_data.authorUin))
  if result == 1 then
    getglobal("GamesharingFrameBkg"):SetTexture("ui/mobile/texture2/bigtex/shengli.png")
    getglobal("GamesharingFrameRoleInfoTitle"):SetText(GetS(1508, briefInfo.nickname, t_share_data.worldName))
  end
  if result == 2 then
    getglobal("GamesharingFrameBkg"):SetTexture("ui/mobile/texture2/bigtex/shibai.png")
    getglobal("GamesharingFrameRoleInfoTitle"):SetText(GetS(1509, briefInfo.nickname, t_share_data.worldName))
  end
  if result == 3 then
    getglobal("GamesharingFrameBkg"):SetTexture("ui/mobile/texture2/bigtex/shengli.png")
    getglobal("GamesharingFrameRoleInfoTitle"):SetText(GetS(1508, briefInfo.nickname, t_share_data.worldName))
  end
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    local huires = Snapshot:getSnapshotTexture(worldDesc.worldid)
    getglobal("GamesharingFrameSharephotoQRCode"):SetTextureHuires(huires)
  elseif g_ScreenshotShareRoomDesc and g_ScreenshotShareRoomDesc.thumbnail_url ~= "" and g_ScreenshotShareRoomDesc.thumbnail_md5 ~= "" then
    local url_list = {
      g_ScreenshotShareRoomDesc.thumbnail_url
    }
    local cache_file_path = "data/http/thumbs/" .. g_ScreenshotShareRoomDesc.thumbnail_md5 .. g_ScreenshotShareRoomDesc.thumbnail_ext
    DownloadThumbnail(url_list, cache_file_path, getglobal("GamesharingFrameSharephotoQRCode"):GetName(), g_ScreenshotShareRoomDesc.thumbnail_md5)
  end
  local index = GetHeadIconIndex()
  HeadCtrl:CurrentHeadIcon("GamesharingFrameRoleInfoIcon")
  HeadFrameCtrl:CurrentHeadFrame("GamesharingFrameRoleInfoIconFrame")
  SnapshotForShare:requestSaveSnapshot(1)
end

function GamesharingFrame_OnHide()
  Log("*************** GamesharingFrame_OnHide ***************")
  Sharescreenshot.Game = true
end

function GamesharingFrame_OnUpdate()
  if SnapshotForShare:isSnapshotFinished() and Sharescreenshot.Game then
    Sharescreenshot.Game = false
    if fpsbutton then
      DebugMgr:setRenderInfoFPS(false)
      fpsbutton = false
    end
    local svrtime = ""
    if IsAndroidBlockark() then
      svrtime = AccountManager:getSvrTime()
    end
    local filepath = "SnapshotForShare" .. svrtime .. ".png"
    MiniwShareEx(filepath, function()
      getglobal("ActivityFrameZhishuShareBtn"):Show()
      getglobal("ActivityFrameZhishuShareCloseBtn"):Show()
    end, function()
      getglobal("GamesharingFrame"):Hide()
    end)
  end
end

function MiniWorkShareFrame_OnLoad()
  this:setUpdateTime(0)
end

function SetMiniWorkShareFrame(map)
  if map == nil then
    print("\229\156\176\229\155\190\228\184\186\231\169\186")
    return
  end
  if GetIWorldConfig():getGameData("fpsbuttom") == 1 then
    fpsbutton = true
    DebugMgr:setRenderInfoFPS(true)
  end
  local pic_name = map.download_thumb_md5 .. ".png_"
  if type(map.download_thumb_url) == "string" and #map.download_thumb_url >= 10 then
    pic_name = ns_advert.func.trimUrlFile(map.download_thumb_url) .. "_"
  end
  local imgPath
  if pic_name == "" or pic_name == ".png_" then
    imgPath = "ui/snap_empty.png"
  else
    imgPath = mapservice.downloadThumbnailRoot .. pic_name
  end
  local MapName = getglobal("MiniWorkShareFrameShareDescribeMapName")
  local DownNum = getglobal("MiniWorkShareFrameShareDescribeDown")
  local LikeNum = getglobal("MiniWorkShareFrameShareDescribeLike")
  local icon = getglobal("MiniWorkShareFrameShareDescribeIcon")
  local iconFrame = getglobal("MiniWorkShareFrameShareDescribeIconFrame")
  local Name = getglobal("MiniWorkShareFrameShareDescribePlayerName")
  local MiniUin = getglobal("MiniWorkShareFrameShareDescribePlayerUin")
  getglobal("MiniWorkShareFrameSharephotoQRCode"):SetTexture(imgPath)
  getglobal("MiniWorkShareFrameRoleInfoAuthorName"):SetText("@" .. GetS(1254, AccountManager:getNickName(), GetMyUin()))
  MapName:SetText(map.name)
  local lang = get_game_lang() or 1
  if lang == 0 or lang == 2 then
    lang = 1
  end
  local fontTextPath = string.format("ui/mobile/texture2/bigtex/fx_font_%d.png", lang)
  getglobal("MiniWorkShareFrameSharephotoTextPhoto"):SetTexture(fontTextPath)
  local download_num = map.download_count or 0
  if lang_show_as_K() and 1000 < download_num then
    DownNum:SetText(string.format("%0.1f", download_num / 1000) .. "K" .. GetS(3845))
  elseif 10000 < download_num then
    DownNum:SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841) .. GetS(3845))
  else
    DownNum:SetText(tostring(download_num) .. GetS(3845))
  end
  if map and map.push_up3 and 0 < map.push_up3 then
    getglobal("MiniWorkShareFrameShareDescribeLikeIcon"):Show()
    LikeNum:Show()
    LikeNum:SetText(GetS(1336, map.push_up3))
  else
    getglobal("MiniWorkShareFrameShareDescribeLikeIcon"):Hide()
    LikeNum:Hide()
  end
  local ShortUin = 0
  HeadCtrl:SetPlayerHeadByUin(icon:GetName(), map.author_uin, map.author_icon)
  HeadFrameCtrl:SetPlayerheadFrameName(iconFrame:GetName(), map.author_frame_id)
  Name:SetText(map.author_name)
  Name:Show()
  ShortUin = getShortUin(map.author_uin)
  MiniUin:SetText(GetS(359) .. ShortUin)
  SetSnapshottypeValue(0)
  getglobal("MiniWorkShareFrame"):Show()
  
  local function loadMapImgCallback(ret, path)
    if getglobal("MiniWorkShareFrameSharephotoQRCode") then
      getglobal("MiniWorkShareFrameSharephotoQRCode"):SetTexture(imgPath)
    end
  end
  
  LoadSetMapThumbnail(map, nil, nil, nil, loadMapImgCallback)
  SnapshotForShare:requestSaveSnapshot(1)
  threadpool:wait(0.5)
end

function MiniWorkShareFrame_OnShow()
  Log("*************** GamesharingFrame_OnShow ***************")
  if not check_apiid_ver_conditions(ns_version.qq_share.show_QR_code) then
    getglobal("MiniWorkShareFrameRoleInfoQRCode"):Hide()
  end
  if getglobal("MiniWorkShareFrameRoleInfoQRCode"):IsShown() then
    getglobal("MiniWorkShareFrameRoleInfoLogo"):SetPoint("right", "MiniWorkShareFrameRoleInfoQRCode", "right", -130, -17)
  else
    getglobal("MiniWorkShareFrameRoleInfoLogo"):SetPoint("topright", "MiniWorkShareFrame", "topright", -5, 0)
  end
end

function MiniWorkShareFrame_OnHide()
  Log("*************** GamesharingFrame_OnHide ***************")
  Sharescreenshot.MiniWork = true
end

function MiniWorkShareFrame_OnUpdate()
  if SnapshotForShare:isSnapshotFinished() and Sharescreenshot.MiniWork == true then
    Sharescreenshot.MiniWork = false
    if fpsbutton then
      DebugMgr:setRenderInfoFPS(false)
      fpsbutton = false
    end
    local svrtime = ""
    if IsAndroidBlockark() then
      svrtime = AccountManager:getSvrTime()
    end
    local filepath = "SnapshotForShare" .. svrtime .. ".png"
    MiniwShareEx(filepath, function()
      getglobal("ActivityFrameZhishuShareBtn"):Show()
      getglobal("ActivityFrameZhishuShareCloseBtn"):Show()
    end)
  end
end

function ScreenshotStyleFrame_OnLoad()
  this:setUpdateTime(0)
end

function ScreenshotStyleFrame_OnShow()
  Log("*************** ScreenshotStyleFrame_OnShow ***************")
  if GetIWorldConfig():getGameData("fpsbuttom") == 1 then
    fpsbutton = true
    DebugMgr:setRenderInfoFPS(true)
  end
  if not check_apiid_ver_conditions(ns_version.qq_share.show_QR_code) then
    getglobal("ScreenshotStyleFrameRoleInfoQRCode"):Hide()
  end
  if getglobal("ARGradeFrame"):IsShown() then
    getglobal("ARGradeFrameSkip"):Hide()
    getglobal("ARGradeFrameRephotograph"):Hide()
    getglobal("ARGradeFrameShareBtn"):Hide()
  else
    if not ARControl:GetBottomBtnHideState() then
      ARStoreFrameHideView()
    end
    getglobal("ARStoreFrameBottom"):Hide()
    getglobal("ARStoreFrameHideBtn"):Hide()
  end
  getglobal("ScreenshotStyleFrameRoleInfoAuthorName"):SetText("@" .. GetS(1254, AccountManager:getNickName(), GetMyUin()))
  SnapshotForShare:requestSaveSnapshot(1)
end

function ScreenshotStyleFrame_OnHide()
  Log("*************** ScreenshotStyleFrame_OnHide ***************")
  if getglobal("ARGradeFrame"):IsShown() then
    getglobal("ARGradeFrameSkip"):Show()
    getglobal("ARGradeFrameRephotograph"):Show()
    getglobal("ARGradeFrameShareBtn"):Show()
  else
    if ARControl:GetBottomBtnHideState() then
      ARStoreFrameShowView()
    end
    getglobal("ARStoreFrameBottom"):Show()
    getglobal("ARStoreFrameHideBtn"):Show()
  end
  Sharescreenshot.ScreenshotStyle = true
end

function ScreenshotStyleFrame_OnUpdate()
  if SnapshotForShare:isSnapshotFinished() and Sharescreenshot.ScreenshotStyle == true then
    Sharescreenshot.ScreenshotStyle = false
    if fpsbutton then
      DebugMgr:setRenderInfoFPS(false)
      fpsbutton = false
    end
    local svrtime = ""
    if IsAndroidBlockark() then
      svrtime = AccountManager:getSvrTime()
    end
    local filepath = "SnapshotForShare" .. svrtime .. ".png"
    MiniwShareEx(filepath)
  end
end

g_check_ma_share_last_time = 0

function check_ma_share(msg)
  Log("call check_ma_share")
  local now_ = getServerNow()
  if now_ - g_check_ma_share_last_time > 30 then
    g_check_ma_share_last_time = now_
    WWW_ma_press_share(msg)
  else
    Log("check_ma_share no 30 " .. now_ .. " / " .. g_check_ma_share_last_time)
  end
end

function SetShareData(imgPath, url, title, text)
  t_share_data.imgPath = imgPath
  t_share_data.url = url
  t_share_data.title = title
  t_share_data.text = text
end

function GetShareDate()
  return t_share_data
end

function SetShareScene(Scene, modelId)
  if Scene == nil then
    Scene = ""
  end
  if modelId == nil then
    modelId = ""
  end
  t_share_data.shareScene = Scene
  t_share_data.shareModelId = tostring(modelId)
end

function GetShareScene()
  return t_share_data.shareScene
end

function GetShareModelId()
  return t_share_data.shareModelId
end

function SetShareMiniWorksAuthorInfo(t_authorInfo)
  t_share_data.worldName = t_authorInfo.name
  t_share_data.authorNmae = t_authorInfo.uin_name
  t_share_data.authorUin = t_authorInfo.uin
  t_share_data.thumb_md5 = t_authorInfo.thumb_md5
end

function CleanShareScene()
  t_share_data.shareScene = ""
  t_share_data.shareModelId = ""
end

local function ShareOnOptionMenuFrame_showPlatformIcon()
  if t_share_data.shareScene == "IntegralTask" then
    t_share_data.platformName = {"fx_game", "fx_group"}
  end
  for i = 1, #t_share_data.platformName do
    if isShouQPlatform() and iOSShouQConfig(6, true) then
      if t_share_data.platformName[i] == "fx_qq" then
        getglobal("ShareOnOptionMenuFrameList" .. i .. "Normal"):SetTexUV("btn_qqshare_qq")
        getglobal("ShareOnOptionMenuFrameList" .. i .. "PushedBG"):SetTexUV("btn_qqshare_qq")
      elseif t_share_data.platformName[i] == "fx_qqkj" then
        getglobal("ShareOnOptionMenuFrameList" .. i .. "Normal"):SetTexUV("btn_qqshare_qzone")
        getglobal("ShareOnOptionMenuFrameList" .. i .. "PushedBG"):SetTexUV("btn_qqshare_qzone")
      else
        getglobal("ShareOnOptionMenuFrameList" .. i .. "Normal"):SetTexUV(t_share_data.platformName[i])
        getglobal("ShareOnOptionMenuFrameList" .. i .. "PushedBG"):SetTexUV(t_share_data.platformName[i])
      end
    else
      getglobal("ShareOnOptionMenuFrameList" .. i .. "Normal"):SetTexUV(t_share_data.platformName[i])
      getglobal("ShareOnOptionMenuFrameList" .. i .. "PushedBG"):SetTexUV(t_share_data.platformName[i])
    end
    getglobal("ShareOnOptionMenuFrameList" .. i):Show()
  end
  if #t_share_data.platformName < t_share_data.MAX_PLATFORM_COUNT then
    for i = #t_share_data.platformName + 1, t_share_data.MAX_PLATFORM_COUNT do
      getglobal("ShareOnOptionMenuFrameList" .. i):Hide()
    end
  end
end

function ShareOnOptionMenuBtnStandReportEvent(btnType, eventcode)
  if t_share_data.shareScene == "RewardBean" then
    local t_oID = {
      fx_qq = "QQ",
      fx_wx = "Wechat",
      fx_wb = "SinaWeibo",
      fx_pyq = "Moments",
      fx_qqkj = "QZone"
    }
    if t_oID[btnType] then
      standReportEvent("21", "MINI_SHAREBUTTON", t_oID[btnType], eventcode)
    end
  end
end

function ShareOnOptionMenuFrame_updateShareFrame()
  local index = 1
  ns_version.qq_share = ns_version.qq_share or {}
  t_share_data.platformName = {}
  if check_apiid_ver_conditions(ns_version.qq_share.posting) and t_share_data.shareScene ~= "RewardBean" and t_share_data.shareScene ~= "MarketActivity" and t_share_data.shareScene ~= "InvitePlayers" then
    t_share_data.platformName[index] = "fx_dt"
    index = index + 1
  end
  if check_apiid_ver_conditions(ns_version.qq_share.minifriends) and t_share_data.shareScene ~= "GameScreenshot" and t_share_data.shareScene ~= "AvatarStoreFrameBottomShare" and t_share_data.shareScene ~= "RewardBean" and t_share_data.shareScene ~= "InvitePlayers" then
    t_share_data.platformName[index] = "fx_game"
    index = index + 1
  end
  if check_apiid_ver_conditions(ns_version.qq_share.minifriends) and t_share_data.shareScene ~= "GameScreenshot" and t_share_data.shareScene ~= "AvatarStoreFrameBottomShare" and t_share_data.shareScene ~= "RewardBean" and t_share_data.shareScene ~= "InvitePlayers" and friendservice.groupchat_switch then
    t_share_data.platformName[index] = "fx_group"
    index = index + 1
  end
  if not GetClientInfo():isPC() then
    repeat
      break -- pseudo-goto
    until true
    if IsAndroidBlockark() and IsProtectMode() or not ShareInterface.isSocialShareScene(t_share_data.shareScene) then
    else
      if check_apiid_ver_conditions(ns_version.qq_share.qq) then
        t_share_data.platformName[index] = "fx_qq"
        index = index + 1
        ShareOnOptionMenuBtnStandReportEvent("fx_qq", "view")
      end
      if check_apiid_ver_conditions(ns_version.qq_share.wx) then
        t_share_data.platformName[index] = "fx_wx"
        index = index + 1
        ShareOnOptionMenuBtnStandReportEvent("fx_wx", "view")
      end
      if check_apiid_ver_conditions(ns_version.qq_share.wb) then
        t_share_data.platformName[index] = "fx_wb"
        index = index + 1
        ShareOnOptionMenuBtnStandReportEvent("fx_wb", "view")
      end
      if check_apiid_ver_conditions(ns_version.qq_share.wxfriends) then
        t_share_data.platformName[index] = "fx_pyq"
        index = index + 1
        ShareOnOptionMenuBtnStandReportEvent("fx_pyq", "view")
      end
      if check_apiid_ver_conditions(ns_version.qq_share.qzone) then
        t_share_data.platformName[index] = "fx_qqkj"
        index = index + 1
        ShareOnOptionMenuBtnStandReportEvent("fx_qqkj", "view")
      end
      local btnTypes = {
        NewShareMainButtonType.FxFb,
        NewShareMainButtonType.FxTw,
        NewShareMainButtonType.FxZalo,
        NewShareMainButtonType.FxFbMsg,
        NewShareMainButtonType.FxWhatsApp
      }
      for _, btnType in ipairs(btnTypes) do
        if ShareInterface.checkShareCondition(btnType) then
          t_share_data.platformName[index] = btnType
          index = index + 1
        end
      end
      if isShouQPlatform() and isIOSShouQ() then
        t_share_data.platformName = {}
        index = 1
        if check_apiid_ver_conditions(ns_version.qq_share.posting) and t_share_data.shareScene ~= "RewardBean" and t_share_data.shareScene ~= "MarketActivity" and t_share_data.shareScene ~= "InvitePlayers" then
          t_share_data.platformName[index] = "fx_dt"
          index = index + 1
        end
        if check_apiid_ver_conditions(ns_version.qq_share.qq) then
          t_share_data.platformName[index] = "fx_qq"
          index = index + 1
          ShareOnOptionMenuBtnStandReportEvent("fx_qq", "view")
        end
        if check_apiid_ver_conditions(ns_version.qq_share.qzone) then
          t_share_data.platformName[index] = "fx_qqkj"
          index = index + 1
          ShareOnOptionMenuBtnStandReportEvent("fx_qqkj", "view")
        end
      end
      if isShouQPlatform() and iOSShouQConfig(6, true) and t_share_data.shareScene ~= "InvitePlayers" then
        t_share_data.platformName[index] = "btn_qqshare_down"
        index = index + 1
      end
    end
  end
  ShareOnOptionMenuFrame_showPlatformIcon()
end

function ShareOnOptionMenuFrame_OnShow()
  local getglobal = getglobal
  Log("ShareOnOptionMenuFrame_OnShow:")
  ShareOnOptionMenuFrame_updateShareFrame()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ShareOnOptionMenuFrame", {enableEscapeClose = true, onAccelKey_Escape = ShareOnOptionMenuFrameListCloseBtn_OnClick}, true, true)
  end
end

function ShareOnOptionMenuFrame_OnHide()
  local getglobal = getglobal
  Log("***********ShareOnOptionMenuFrame_OnHide***************")
  if getglobal("ShareOnGetItem"):IsShown() then
    getglobal("ShareOnGetItem"):SetFrameStrataInt(5)
    getglobal("ShareOnGetItem"):Hide()
  elseif getglobal("ShareOnScreenshot"):IsShown() then
    getglobal("ShareOnScreenshot"):Hide()
  elseif getglobal("GamesharingFrame"):IsShown() then
    getglobal("GamesharingFrame"):Hide()
  elseif getglobal("MiniWorkShareFrame"):IsShown() then
    getglobal("MiniWorkShareFrame"):Hide()
  elseif ShareActivityFrame and ShareActivityFrame:IsShown() then
    getglobal("ShareActivityFrame"):Hide()
  end
  if getglobal("ScreenshotStyleFrame"):IsShown() then
    getglobal("ScreenshotStyleFrame"):Hide()
  elseif getglobal("ExhibitionAchieveShareFrame"):IsShown() then
    getglobal("ExhibitionAchieveShareFrame"):Hide()
  elseif GetInst("UIManager"):GetCtrl("ShopGain") and GetInst("UIManager"):GetCtrl("ShopGain"):IsShopGainOpen() then
    GetInst("UIManager"):Close("ShopGain")
  end
  OnSnapshotForShareFinished()
  local szShareScene = GetShareScene()
  if ClientCurGame and ClientCurGame:isInGame() and szShareScene ~= "BattleWin" and szShareScene ~= "BattleFailed" and not getglobal("DynamicPublishFrame"):IsShown() then
    ClientCurGame:setOperateUI(false)
  end
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "shareView"})
end

function isUseNewShare()
  local apiId = GetClientInfo():GetAppId()
  local t_newShareId = {
    1,
    2,
    12,
    17,
    18,
    32
  }
  for i = 1, #t_newShareId do
    if apiId == t_newShareId[i] or IsMiniCps(apiId) then
      return true
    end
  end
  return false
end

function ShareIconBtnTemplate_OnClick()
  if getglobal("Shop"):IsShown() then
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
  print("ShareIconBtnTemplate_OnClick")
  repeat
    local index = this:GetClientID()
    if not t_share_data.platformName[index] then
      return
    end
    if t_share_data.platformName[index] == "fx_dt" and false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.DYNAMIC_PUBLISH) then
      print("ShareIconBtnTemplate_OnClick ShareOnOptionMenuFrame_OnClick")
      ShareOnOptionMenuFrame_OnClick()
      return
    end
    print("ShareIconBtnTemplate_OnClick(): ")
    statisticsGameEvent(1900, "%s", t_share_data.platformName[index], "%s", GetShareScene(), "%s", GetShareModelId())
    print("ShareIconBtnTemplate_OnClick index:" .. index .. ", iconName:" .. t_share_data.platformName[index])
    if t_share_data.m_tShareParams.shareType == t_share_data.ShareType.CHAMELEON then
      getglobal("ARUnlockResultFrame"):Hide()
    end
    isShareActivityClick = true
    ShareOnOptionMenuBtnStandReportEvent(t_share_data.platformName[index], "click")
    NewBattlePassEventOnTrigger("share")
    getglobal("ShareOnOptionMenuFrame"):Hide()
    if t_share_data.platformName[index] == "fx_game" then
      getglobal("MiniWorksShareMapFrame"):Show()
    elseif t_share_data.platformName[index] == "fx_group" then
      GetInst("UIManager"):Open("GroupChatShare")
    elseif t_share_data.platformName[index] == "fx_dt" then
      ShareToDynamic:Init()
      getglobal("DynamicPublishFrame"):Show()
      if t_share_data.text and t_share_data.text ~= "" then
        getglobal("DynamicPublishFrameTextEdit"):SetText(t_share_data.text)
        getglobal("DynamicPublishFrameEditDefaultTxt"):Hide()
      end
      standReportEvent("4", "MINI_MAPINFO_UPLOAD_DETAIL", "ShareButton", "click")
    elseif t_share_data.platformName[index] == "btn_qqshare_down" then
      if isAndroidShouQ() then
        local downloadPic = InvocationBuilder():setSignature("(Ljava/lang/String;)V"):setClassName("org/appplay/lib/GameBaseActivity"):setMethodName("downloadShareScreenShot"):addString(t_share_data.imgPath):build():invokeStatic()
      else
        if true then
          GetClientInfo():scanImage(t_share_data.imgPath)
          break -- pseudo-goto
        elseif IsAndroidBlockark() and IsProtectMode() then
          ShowGameTips(GetS(20211), 3)
          return
        end
        
        local function callback_share()
          local shareUrl = t_share_data.url
          ShareInterface.callSdkOnlineShare(t_share_data.platformName[index], "", shareUrl, "", "")
          print("share url is", shareUrl)
          if t_share_data.m_tShareParams.shareType == t_share_data.ShareType.SKIN then
            t_share_data:ShowNextRewardDisplay()
          elseif t_share_data.m_tShareParams.shareType == t_share_data.ShareType.CHAMELEON then
            t_share_data:ReshowRewardDisplay()
          end
          if t_share_data.shareScene == ShareScene.MapInvite then
            standReportEvent("1003", "ROOM_INFO_POPUP", "ShareButton", "active", {
              standby1 = ShareInterface.getSocialShareStandby1(t_share_data.platformName[index], 2)
            })
          elseif t_share_data.shareScene == ShareScene.MapArchive then
            standReportEvent("4", "MINI_MAPINFO_UPLOAD_DETAIL", "ShareButton", "active", {
              standby1 = ShareInterface.getSocialShareStandby1(t_share_data.platformName[index], 2)
            })
          end
          CleanShareScene()
        end
        
        local params = t_share_data.socialParams
        params.source = ShareBtnType2AppName[t_share_data.platformName[index]]
        t_share_data.url = ShareInterface.getFullShareUrl(t_share_data.shareScene, t_share_data.title, t_share_data.text, params)
        t_share_data.longurl = t_share_data.url
        
        local function callback_shortlink(tRet)
          if tRet.success and tRet.data and tRet.data.shortAddress then
            t_share_data.url = tRet.data.shortAddress
          end
          callback_share()
        end
        
        local function callback_shortlink_failed(tRet)
          callback_share()
        end
        
        ShareInterface.getShortLink(t_share_data.url, callback_shortlink, callback_shortlink_failed, true)
      end
    end
  until true
end

function ShareOnOptionMenuFrameListCloseBtn_OnClick()
  getglobal("ShareOnOptionMenuFrame"):Hide()
  t_share_data:ShowNextRewardDisplay()
end

function ShareOnOptionMenuFrameListBigCloseBtn_OnClick()
  ShareOnOptionMenuFrameListCloseBtn_OnClick()
end

function ShareOnOptionMenuFrame_OnClick()
  Log("ShareOnOptionMenuFrame_OnClick:")
  ShareOnOptionMenuFrameListCloseBtn_OnClick()
end

function CreateShareRequest()
  local _server = g_http_root .. "miniw/php_cmd"
  local builder = {
    url = _server,
    authparams = "",
    addparam = function(self, name, value, url_escape)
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
    end,
    finish = function(self)
      print("friend req = " .. self.url)
      return self.url
    end
  }
  return builder
end

function OnShareSuccess()
  local tShareParams = t_share_data.tShareParams
  local ShareType = t_share_data.ShareType
  local szGeneralShareKey = "general_share_others"
  local szGeneralShareValue = 1
  if tShareParams == nil or tShareParams.shareType == nil then
    return
  end
  if tShareParams.shareType == ShareType.MAP then
    szGeneralShareKey = "general_share_map"
  elseif tShareParams.shareType == ShareType.SKIN or tShareParams.shareType == ShareType.CHAMELEON then
    szGeneralShareKey = "general_share_skin"
    szGeneralShareValue = tShareParams.skinId
  elseif tShareParams.shareType == ShareType.RIDE then
    szGeneralShareKey = "general_share_ride"
    szGeneralShareValue = tShareParams.rideId
  elseif tShareParams.shareType == ShareType.ROLE then
    szGeneralShareKey = "general_share_role"
    szGeneralShareValue = tShareParams.roleIndex
  elseif tShareParams.shareType == ShareType.BATTLE_VICTORY then
    szGeneralShareKey = "general_share_battle"
  elseif tShareParams.shareType == ShareType.BATTLE_FAILURE then
    szGeneralShareKey = "general_share_battle"
  elseif tShareParams.shareType == ShareType.ACHIEVE then
    szGeneralShareKey = "general_share_achieve"
  elseif tShareParams.shareType == ShareType.WEAPON then
    szGeneralShareKey = "general_share_weapon"
    szGeneralShareValue = tShareParams.skinId
  else
    return
  end
  local url = CreateShareRequest():addparam("act", "set_ma_task"):addparam("user_action", "general_share"):addparam(szGeneralShareKey, szGeneralShareValue):finish()
  url = url .. "&" .. http_getS1()
  ns_http.func.rpc(url)
end

local function IsWeiboShareEnable()
  local apiId = GetClientInfo():GetAppId()
  return IsIosPlatform() or apiId == 35 or apiId == 89 or apiId == 1 or apiId == 76 or apiId == 88 or apiId == 99 or apiId == 62 or apiId == 78 or apiId == 64 or apiId == 81 or apiId == 65 or apiId == 66 or apiId == 80 or apiId == 92 or apiId == 67 or apiId == 82 or apiId == 75 or apiId == 91 or apiId == 69 or apiId == 83 or apiId == 84 or apiId == 79 or apiId == 74 or apiId == 93 or apiId == 70 or apiId == 73 or apiId == 71 or apiId == 13 or apiId == 54 or apiId == 49 or apiId == 21 or apiId == 47 or apiId == 36 or apiId == 15
end

function getAvatarShareIds(seatInfo)
  if not seatInfo then
    return ""
  end
  local idx, ids = 1, ""
  if seatInfo and seatInfo.skin then
    for k, v in pairs(seatInfo.skin) do
      if v and v.cfg and v.cfg.ModelID then
        if idx == 1 then
          ids = v.cfg.ModelID
        else
          ids = ids .. "," .. v.cfg.ModelID
        end
      end
    end
  end
  return ids
end
