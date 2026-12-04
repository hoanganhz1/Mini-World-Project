g_sharedata = {}
g_sharedata.mapLabelText = {
  418,
  418,
  419,
  420,
  421,
  422,
  423,
  3027
}

function SetShareCurrentType(sharetype, reportid, viewid, mapid)
  g_sharedata.sharetype = sharetype
  g_sharedata.reportid = reportid
  g_sharedata.viewid = viewid
  g_sharedata.mapid = mapid
  standReportEvent(g_sharedata.reportid, viewid, sharetype, "click")
end

function ShareCallFuncation(code)
  local mcode = ""
  if code == 0 then
    mcode = "1"
    if GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx") then
      GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx"):ShareSuccess()
    end
    if GetInst("MiniUIManager"):GetCtrl("ExitGameMenu") then
      GetInst("MiniUIManager"):GetCtrl("ExitGameMenu"):ShareSuccess()
    end
  elseif code == 1 or code == 2 then
    mcode = "0"
  end
  if g_sharedata.mapid then
    standReportEvent(g_sharedata.reportid, viewid, sharetype, "click", {
      mcode,
      g_sharedata.mapid
    })
  else
    standReportEvent(g_sharedata.reportid, viewid, sharetype, "click", {mcode})
  end
end

function GetNewSahreUrl()
  local envid = get_game_env()
  local url = ""
  if envid == 0 or envid == 2 then
    url = "https://h5.mini1.cn/activity/shareH5Map/mapDetails/index.html?"
  elseif envid == 1 then
    url = "https://h5.mini1.cn/activity/shareH5Map/mapDetails-test/index.html?"
  end
  return url
end

function GetOldSahreUrl()
  local envid = get_game_env()
  local url = ""
  if envid == 0 or envid == 2 then
    url = "https://wx.mini1.cn/game-share/?"
  elseif envid == 1 then
    url = "https://wx.mini1.cn/game-share/t/?"
  elseif envid == 10 or envid == 11 or envid == 12 then
    url = "https://wx.mini1.cn/game-share/?"
  end
  return url
end

function GetSnapshotShareUrl()
  local envid = get_game_env()
  local url = ""
  if envid == 0 or envid == 2 then
    url = "https://h5.mini1.cn/act/c5m/photo-share/?"
  elseif envid == 1 then
    url = "http://activities-test.mini.me/fe/photo-share/?"
  end
  return url
end

function GetRedBagSahreUrl()
  local envid = get_game_env()
  local url = ""
  if envid == 0 or envid == 2 then
    url = "https://h5.mini1.cn/act/c5m/zz_xcld2022001/"
  elseif envid == 1 then
    url = "http://activities-test.mini.me/fe/redpacket/"
  end
  return url
end

function GetNewShareStrType(sharetype)
  local shareClike = ""
  if sharetype == NewShareMainButtonType.FxWx then
    shareClike = "WechatButton"
  elseif sharetype == NewShareMainButtonType.FxPyq then
    shareClike = "MomentsButton"
  elseif sharetype == NewShareMainButtonType.FxQQ then
    shareClike = "QQButton"
  elseif sharetype == NewShareMainButtonType.FxQzone then
    shareClike = "ZoneButton"
  end
  return shareClike
end

function StartNewMapScreenshotShare(id, shareUrl, shareTitle, shareContent)
  if IsInHomeLandMap() then
    getglobal("HomeChatContentFrame"):Hide()
  else
    getglobal("ChatContentFrame"):Hide()
  end
  if not GetClientInfo():isPC() then
    getglobal("UIHideFrameScreenshotBtn"):Hide()
    getglobal("UIHideFrameExitBtn"):Hide()
  end
  if getglobal("RewardTipsFrameTip1") and getglobal("RewardTipsFrameTip1"):IsShown() then
    getglobal("RewardTipsFrameTip1"):Hide()
  end
  SnapshotForShare:requestSaveSnapshot()
  local i = 1
  while i < 10 do
    if SnapshotForShare:isSnapshotFinished() then
      UnhideAllUI()
      local dir = "data/snapshot_tmp/"
      if not gFunc_isStdioDirExist(dir) then
        gFunc_makeStdioDir(dir)
      end
      local snapshotPath = dir .. "_screenShot_share.png"
      if gFunc_isStdioFileExist(snapshotPath) then
        gFunc_deleteStdioFile(snapshotPath)
        snapshotPath = dir .. "_screenShot_share1.png"
        if gFunc_isStdioFileExist(snapshotPath) then
          gFunc_deleteStdioFile(snapshotPath)
        end
      end
      if SnapshotForShare:saveSnapshot(snapshotPath) then
        do
          local para = {}
          para.shareType = MapShareType.Map
          para.id = id
          if shareUrl then
            para.shareUrl = shareUrl
            para.shareTitle = shareTitle
            para.shareContent = shareContent
          else
            para.shareUrl = GetDefaultShareUrl()
            para.shareTitle = ""
            para.shareContent = GetS(1505)
          end
          para.imagePath = snapshotPath
          para.keep = true
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/common",
            "miniui/miniworld/c_miniwork",
            "miniui/miniworld/c_minilobby"
          })
          GetInst("MiniUIManager"):OpenUI("MapAndMiniBeansShare", "miniui/miniworld/share", "MapAndMiniBeansShareAutoGen", para)
        end
        break
      end
      print("GongNengFrameScreenshotBtn_OnClick saveSnapshot failed!")
      break
    end
    i = i + 1
    threadpool:wait(0.1)
  end
end

function StartCameraModeScreenshotShare(id, shareUrl, shareTitlem, shareContent)
  if IsInHomeLandMap() then
    getglobal("HomeChatContentFrame"):Hide()
  else
    getglobal("ChatContentFrame"):Hide()
  end
  if not GetClientInfo():isPC() then
    getglobal("UIHideFrameScreenshotBtn"):Hide()
    getglobal("UIHideFrameExitBtn"):Hide()
  end
  if getglobal("RewardTipsFrameTip1") and getglobal("RewardTipsFrameTip1"):IsShown() then
    getglobal("RewardTipsFrameTip1"):Hide()
  end
  SnapshotForShare:requestSaveSnapshot()
  local i = 1
  while i < 10 do
    if SnapshotForShare:isSnapshotFinished() then
      UnhideAllUI()
      local filepath = "SnapshotForShare" .. ".png"
      repeat
        break -- pseudo-goto
      until true
      if IsAndroidBlockark() then
        local svrtime = AccountManager:getSvrTime()
        filepath = "SnapshotForShare" .. svrtime .. ".png"
      end
      if not GetClientInfo():isPC() or Android:IsAndroidChannel() then
        filepath = "./data/" .. filepath
      end
      if gFunc_isStdioFileExist(filepath) then
        gFunc_deleteStdioFile(filepath)
      end
      if SnapshotForShare:saveSnapshot(filepath) then
        do
          local para = {}
          para.shareType = MapShareType.Map
          para.id = id
          if shareUrl then
            para.shareUrl = shareUrl
            para.shareTitle = shareTitle
            para.shareContent = shareContent
          else
            para.shareUrl = GetDefaultShareUrl()
            para.shareTitle = ""
            para.shareContent = GetS(1505)
          end
          para.imagePath = filepath
          t_share_data.imgPath = filepath
          ShareToDynamic:SetPicName(filepath)
          GetInst("MiniUIManager"):CloseUI("main_cameraAutoGen")
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/common",
            "miniui/miniworld/c_share_upgrade",
            "miniui/miniworld/share"
          })
          GetInst("MiniUIManager"):OpenUI("main_share", "miniui/miniworld/share_upgrade", "main_shareAutoGen", para)
        end
        break
      end
      print("GongNengFrameScreenshotBtn_OnClick saveSnapshot failed!")
      break
    end
    i = i + 1
    threadpool:wait(0.1)
  end
end

function MapSetIcoAndFrame(ico, icoFrame, author_icon, author_uin, author_avt, author_frame_id)
  local rolemodel = author_icon
  if rolemodel < 0 then
    rolemodel = rolemodel + 256
  end
  HeadCtrl:DefaultHeadTex(ico)
  if t_exhibition:CheckOtherProfileBlackStat(author_uin) then
    ico:setIcon("ui/snap_jubao.png")
  elseif AccountManager:getUin() == author_uin then
    HeadFrameCtrl:CurrentHeadFramePic(icoFrame)
    HeadCtrl:CurrentIconHead(ico)
  else
    if author_avt ~= nil and author_avt ~= "" then
      local avt = JSON:decode(author_avt)
      HeadCtrl:SetPlayerHeadTex(ico, 3, avt)
    else
      local realowneruin = author_uin
      
      local function callBack(ret)
        if ret and ret.ret then
          if ret.ret == 1 then
            return
          elseif ret.ret == 404 then
          end
          t_exhibition.setRetToPoolByUin(ret, realowneruin)
          local profile = ret.profile
          if profile then
            local playerInfo = {}
            if profile.RoleInfo then
              playerInfo.NickName = profile.RoleInfo.NickName or ""
              playerInfo.SkinID = profile.RoleInfo.SkinID or 0
              playerInfo.Model = profile.RoleInfo.Model or 0
              if 0 >= playerInfo.Model then
                playerInfo.Model = 2
              end
            end
            pcall(function()
              if not tolua.isnull(ico) then
                HeadCtrl:SetPlayerHeadIcoByUin(ico, realowneruin, playerInfo.Model, playerInfo.SkinID)
              end
            end)
          end
        end
      end
      
      t_exhibition:GetPlayerProfileByUin(author_uin, callBack, nil)
    end
    setUIObjectHeadPic(icoFrame, author_frame_id)
  end
end

function MapDescShareSetIcoAndFrame(ico, icoFrame, map)
  MapSetIcoAndFrame(ico, icoFrame, map.author_icon, map.author_uin, map.author_avt, map.author_frame_id)
end

function MapShareSetIcoAndFrame(ico, icoFrame, ArchiveWorldDesc)
  MapSetIcoAndFrame(ico, icoFrame, ArchiveWorldDesc.realModel, ArchiveWorldDesc.realowneruin, ArchiveWorldDesc.realAVT, ArchiveWorldDesc.ownerIconFrame)
end

function GetReportMapType()
  local type = ""
  if AccountManager:getMultiPlayer() > 0 then
    type = "0"
  elseif IsInHomeLandMap and IsInHomeLandMap() then
    type = "1"
  else
    type = "2"
  end
  return type
end

function GetSharePercentage(douwnNum)
  local Percentage = 500
  math.randomseed(tostring(os.time()):reverse():sub(1, 7))
  if douwnNum < 10000 then
    Percentage = math.random(500, 550)
  elseif 10000 <= douwnNum and douwnNum < 50000 then
    Percentage = math.random(551, 600)
  elseif 50000 <= douwnNum and douwnNum < 100000 then
    Percentage = math.random(601, 650)
  elseif 100000 <= douwnNum and douwnNum < 500000 then
    Percentage = math.random(651, 700)
  elseif 500000 <= douwnNum then
    Percentage = math.random(701, 800)
  end
  Percentage = Percentage / 10
  return Percentage
end

function GetDescShareType(douwnNum)
  local type = 0
  if douwnNum <= 10000 then
    type = 0
  elseif 10000 < douwnNum then
    type = 1
  end
  return type
end

local shareCode = {
  success = 0,
  fail = 1,
  cancel = 2
}

function ShareCallFunction_universe(jsonParam)
  local shareInfo = json2table(jsonParam)
  local code = tonumber(shareInfo.code)
  g_ASLog("ShareCallFunction_universe code is " .. code)
  g_ASLog("ShareCallFunction_universe jsonParam is " .. jsonParam)
  g_ASLog("ShareCallFunction_universe code == shareCode.success", code == shareCode.success)
  g_ASLog("ShareCallFunction_universe code == shareCode.fail", code == shareCode.fail)
  g_ASLog("ShareCallFunction_universe code == shareCode.cancel", code == shareCode.cancel)
  if code == shareCode.success then
    shareCallback_universe:onShareSuccess(shareInfo)
  end
  if code == shareCode.fail then
    shareCallback_universe:onShareFail(shareInfo)
  end
  if code == shareCode.cancel then
    shareCallback_universe:onShareCancel(shareInfo)
  end
end

shareCallback_universe = Class("shareCallback_universe")

function shareCallback_universe:GetInst()
  if not _G.shareCallback_universe then
    _G.shareCallback_universe = ClassList.shareCallback_universe.instance()
  end
  return _G.shareCallback_universe
end

function shareCallback_universe:Init()
  self.shareSuccessFunc = {}
  self.shareCancelFunc = {}
  self.shareFailFunc = {}
end

function shareCallback_universe:onShareSuccess(shareInfo)
  for i, v in pairs(self.shareSuccessFunc) do
    v(shareInfo)
  end
end

function shareCallback_universe:onShareFail(shareInfo)
  for i, v in pairs(self.shareFailFunc) do
    v(shareInfo)
  end
end

function shareCallback_universe:onShareCancel(shareInfo)
  for i, v in pairs(self.shareCancelFunc) do
    v(shareInfo)
  end
end

function shareCallback_universe:setShareSuccessFunction(func)
  table.insert(self.shareSuccessFunc, func)
end

function shareCallback_universe:setShareFailFunction(func)
  table.insert(self.shareFailFunc, func)
end

function shareCallback_universe:setShareCancelFunction(func)
  table.insert(self.shareCancelFunc, func)
end

function shareCallback_universe:removeShareFailFunction(func)
  self:removeFuncAtTable(self.shareFailFunc, func)
end

function shareCallback_universe:removeShareCancelFunction(func)
  self:removeFuncAtTable(self.shareCancelFunc, func)
end

function shareCallback_universe:removeSuccessFunction(func)
  self:removeFuncAtTable(self.shareSuccessFunc, func)
end

function shareCallback_universe:removeFuncAtTable(tab, func)
  for i = #tab, 1, -1 do
    if tab[i] == func then
      table.remove(tab, i)
    end
  end
end

shareCallback_universe:GetInst()
shareCallback_universe:Init()
ShareInterface = {}
NewShareMainButtonType = {
  Down = "fx_down",
  FxDt = "fx_dt",
  FxGame = "fx_game",
  FxGroup = "fx_group",
  FxWx = "fx_wx",
  FxPyq = "fx_pyq",
  FxQQ = "fx_qq",
  FxQzone = "fx_qqkj",
  FxWb = "fx_wb",
  FxFb = "fx_fb",
  FxTw = "fx_tw",
  FxZalo = "fx_zalo",
  FxFbMsg = "fx_msg",
  FxSaveLinke = "FxSaveLink",
  FxWhatsApp = "fx_whatsapp"
}
local btnType2ConfigKey = {
  [NewShareMainButtonType.FxFb] = "facebook",
  [NewShareMainButtonType.FxTw] = "twitter",
  [NewShareMainButtonType.FxZalo] = "zalo",
  [NewShareMainButtonType.FxFbMsg] = "messenger",
  [NewShareMainButtonType.FxWx] = "wechat",
  [NewShareMainButtonType.FxQQ] = "qq",
  [NewShareMainButtonType.FxWhatsApp] = "whatsapp"
}

function ShareInterface.checkShareCondition(btnType)
  if not ns_version or not ns_version.qq_share then
    return false
  end
  local configKey = btnType2ConfigKey[btnType]
  if check_apiid_ver_conditions(ns_version.qq_share[configKey]) and GetClientInfo():CheckAppInstall(btnType) then
    return true
  end
  return false
end

ShareScene = {
  MapShare = "map_share",
  MapDesc = "map_detail_share",
  MapInvite = "map_invite",
  MapArchive = "start_game_share",
  ScreenShot = "screenshoot_share",
  Homeland = "homeland_share"
}
ShareScene2UrlPath = {
  [ShareScene.MapShare] = "game-share?",
  [ShareScene.MapDesc] = "game-share?",
  [ShareScene.MapArchive] = "game-share?",
  [ShareScene.MapInvite] = "join-room?"
}
ShareBtnType2AppName = {
  [NewShareMainButtonType.FxFb] = "Facebook",
  [NewShareMainButtonType.FxTw] = "Twitter",
  [NewShareMainButtonType.FxZalo] = "Zalo",
  [NewShareMainButtonType.FxWhatsApp] = "whatsapp",
  [NewShareMainButtonType.FxFbMsg] = "Messenger",
  [NewShareMainButtonType.FxWx] = "Wechat",
  [NewShareMainButtonType.FxQQ] = "QQ",
  [NewShareMainButtonType.FxGame] = "Friend",
  [NewShareMainButtonType.FxDt] = "Moment",
  [NewShareMainButtonType.Down] = "Screenshot"
}

function decodeURI(s)
  s = string.gsub(s, "%%(%x%x)", function(h)
    return string.char(tonumber(h, 16))
  end)
  return s
end

function encodeURI(s)
  s = string.gsub(s, "([^%w%.%- ])", function(c)
    return string.format("%%%02X", string.byte(c))
  end)
  return string.gsub(s, " ", "+")
end

local function ShowTipsInEnv11(...)
  do return end
  if get_game_env() == 11 then
    ShowGameTips(...)
  end
end

function ShareInterface.getBaseShareUrl(curShareScene)
  local url = ClientUrl:GetUrlString("HttpShareView")
  local urlPath = ShareScene2UrlPath[curShareScene]
  if urlPath then
    url = url .. urlPath
  end
  return url
end

function ShareInterface.getEncryptionKey()
  local env_ = get_game_env()
  if env_ == 11 then
    return "&sdfsd3989"
  elseif env_ == 10 then
    return "&7VMyLVUW4bLxyRH5tD75"
  end
  return ""
end

function ShareInterface.getReferrer(source, curShareScene)
  return {
    campaign = curShareScene,
    medium = "social_share",
    source = source,
    channel = "client_feature"
  }
end

function ShareInterface.getNormalParam(source, curShareScene)
  local param = {
    source = source,
    campaign = curShareScene,
    referrer = ShareInterface.getReferrer(source, curShareScene),
    onelink = GetShareOneLinkInfo()
  }
  MiniLog("ShareInterface.getNormalParam get param", table2json(param))
  return table2json(param)
end

function ShareInterface.getShareDeeplinkParam(mapId, source, curShareScene, useDeeplinkValue)
  local deeplinkValueUrl = "i-miniworld-creata://homepage/fast_join_pop"
  if useDeeplinkValue then
    deeplinkValueUrl = useDeeplinkValue
  end
  local referrer = ShareInterface.getReferrer(source, curShareScene)
  local deeplinkValueParam = {
    content_id = mapId,
    is_pop = 1,
    referrer = httpServer:GetParamStrEncode(referrer)
  }
  local deeplinkValue = deeplinkValueUrl .. "?" .. httpServer:GetParamStrEncode(deeplinkValueParam)
  local deeplink_param = {
    url = "https://i-miniworld-creata.onelink.me/j3G1",
    c = curShareScene,
    pid = "client_feature",
    af_web_dp = "https://www.miniworldgame.com/",
    af_dp = "i-miniworld-creata://home",
    deep_link_value = deeplinkValue,
    af_force_deeplink = "true",
    onelink = GetShareOneLinkInfo()
  }
  return table2json(deeplink_param)
end

function ShareInterface.getFullShareUrl(curShareScene, title, text, params, deepLinkValue)
  local url = ShareInterface.getBaseShareUrl(curShareScene)
  local param = {
    pid = "client_feature",
    lang = get_game_lang() or "nil",
    zone = gFunc_getCountry(),
    country = gFunc_getCountry(),
    uin = AccountManager:getUin() or get_default_uin(),
    nickname = AccountManager:getNickName(),
    text = text or "",
    title = title or "",
    param = ShareInterface.getNormalParam(params.source, curShareScene),
    deeplink_param = ShareInterface.getShareDeeplinkParam(params.map_id, params.source, curShareScene, deepLinkValue)
  }
  url = url .. "?" .. httpServer:GetParamStrEncode(param)
  return url
end

local callingShare_flag = false
local lastCallingShareTime = 0
local xid = 0

function ShareInterface.getShortLink(srcUrl, callback, callback_failed, callshare_flag)
  xid = xid + 1
  if callshare_flag and callingShare_flag and os.time() >= lastCallingShareTime and os.time() - lastCallingShareTime < 10 then
    ShowTipsInEnv11("calling, ignore " .. xid)
    return
  end
  if callshare_flag then
    callingShare_flag = true
    lastCallingShareTime = os.time()
  end
  local postBody = {
    sourceAddress = srcUrl or "",
    timeStamp = os.time()
  }
  local postData = JSON:encode(postBody)
  local sign = "data=" .. postData .. ShareInterface.getEncryptionKey()
  local sign = gFunc_getmd5(sign)
  local user_data = {
    callback = callback,
    callback_failed = callback_failed,
    callshare_flag = callshare_flag,
    xid = xid
  }
  local shortLinkUrl = ClientUrl:GetUrlString("HttpShareShortLink")
  shortLinkUrl = shortLinkUrl .. "sign=" .. sign
  ns_http.func.rpc_do_http_post(shortLinkUrl, function(ret)
    ShareInterface.onRespShortLink(ret, user_data)
  end, nil, postData, "Content-Type: application/json", true)
end

function ShareInterface.onRespShortLink(ret, data)
  if data.callshare_flag then
    callingShare_flag = false
    ShowTipsInEnv11("callshare " .. data.xid)
  end
  if not ret then
    if data and data.callback_failed then
      data.callback_failed({})
    end
    return
  end
  local tRet = JSON:decode(ret)
  if not tRet then
    if data and data.callback_failed then
      data.callback_failed({})
    end
    return
  end
  if not tRet.code or tRet.code ~= 200 then
    print("ShareInterface.onRespShortLink failed " .. tRet.code)
  end
  if not tRet.success then
    print(tRet.message)
    ShowTipsInEnv11("\232\189\172\231\159\173\233\147\190\229\164\177\232\180\165 " .. (tRet.message or ""), 4)
    if data and data.callback_failed then
      data.callback_failed(tRet)
    end
    return
  end
  if data and data.callback then
    data.callback(tRet)
  end
end

function ShareInterface.getSocialShareStandby1(shareBtnType, msginfo, notsocial)
  local standby1 = {
    is_social = notsocial and 0 or 1,
    msg_info = msginfo,
    op_type = ShareBtnType2AppName[shareBtnType] or ""
  }
  return standby1
end

local SocialShareScene = {
  ShareScene.MapShare,
  ShareScene.MapDesc,
  ShareScene.MapInvite,
  ShareScene.MapArchive,
  ShareScene.ScreenShot,
  "InvitePlayers"
}

function ShareInterface.isSocialShareScene(curScene)
  if not curScene then
    return false
  end
  for _, socialScene in ipairs(SocialShareScene) do
    if curScene == socialScene then
      return true
    end
  end
  return false
end

local realCallSdkShareLastTime = 0

function ShareInterface.callSdkOnlineShare(fxType, imgPath, shareUrl, title, content)
  local curTime = os.time()
  if curTime >= realCallSdkShareLastTime and curTime - realCallSdkShareLastTime < 3 then
    return
  end
  realCallSdkShareLastTime = curTime
  SdkManager:startOnlineShare(fxType, imgPath, shareUrl, title, content)
  ShowTipsInEnv11("realcall")
end

function GetShareOneLinkInfo()
  local result = InvocationBuilder():setSignature("()Ljava/lang/String;"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getOneLink"):build():invokeStatic():getString()
  MiniLog("ShareInterface get share one linke info is" .. result)
  return result
end
