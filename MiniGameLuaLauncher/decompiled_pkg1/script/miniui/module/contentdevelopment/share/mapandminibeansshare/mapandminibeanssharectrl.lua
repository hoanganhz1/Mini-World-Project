local MapAndMiniBeansShareCtrl = Class("MapAndMiniBeansShareCtrl", ClassList.UIBaseCtrl)

function MapAndMiniBeansShareCtrl:Create(param)
  return ClassList.MapAndMiniBeansShareCtrl.new(param)
end

function MapAndMiniBeansShareCtrl:Init(param)
  self.enableEscapeClose = true
end

function MapAndMiniBeansShareCtrl:Start()
  self.model:SetCall(function(param)
    self.view:SetMapInfo(param)
  end)
end

function MapAndMiniBeansShareCtrl:Reset()
  if self.shareType == MapShareType.Map and ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(false)
  end
end

function MapAndMiniBeansShareCtrl:BackComClick(obj, context)
  self:ButtoncloseClick(obj, context)
end

function MapAndMiniBeansShareCtrl:ButtondownClick()
  self:Report("SaveButton", "click")
  self:DealShare(NewShareMainButtonType.Down)
end

function MapAndMiniBeansShareCtrl:ButtonfxWxClick()
  self:Share(NewShareMainButtonType.FxWx)
  if self.shareType == MapShareType.TangPeople then
  end
end

function MapAndMiniBeansShareCtrl:ButtonfxPyqClick()
  self:Share(NewShareMainButtonType.FxPyq)
end

function MapAndMiniBeansShareCtrl:ButtonfxQQClick()
  self:Share(NewShareMainButtonType.FxQQ)
  if self.shareType == MapShareType.TangPeople then
  end
end

function MapAndMiniBeansShareCtrl:ButtonfxQzoneClick()
  self:Share(NewShareMainButtonType.FxQzone)
end

function MapAndMiniBeansShareCtrl:ButtonfxFbClick()
  self:Share(NewShareMainButtonType.FxFb)
end

function MapAndMiniBeansShareCtrl:ButtonfxTwClick()
  self:Share(NewShareMainButtonType.FxTw)
end

function MapAndMiniBeansShareCtrl:ButtonfxZaloClick()
  self:Share(NewShareMainButtonType.FxZalo)
end

function MapAndMiniBeansShareCtrl:ButtonfxMessengerClick(obj, context)
  self:Share(NewShareMainButtonType.FxFbMsg)
end

function MapAndMiniBeansShareCtrl:ButtonfxDtClick(obj, context)
  self:Report("MoveButton", "click")
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.DYNAMIC_PUBLISH) then
    return
  end
  self:DealShare(NewShareMainButtonType.FxDt)
end

function MapAndMiniBeansShareCtrl:ButtoncloseClick(obj, context)
  if obj then
    self:Report("CloseButton", "click")
  end
  GetInst("MiniUIManager"):CloseUI("MapAndMiniBeansShareAutoGen")
end

function MapAndMiniBeansShareCtrl:OnShareMapStandReport(ShareType, msgtype)
  standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "ShareButton", "active", {
    standby1 = ShareInterface.getSocialShareStandby1(ShareType, msgtype)
  })
end

function MapAndMiniBeansShareCtrl:Report(button, type)
  standReportEvent(self.model:GetIncomingParam().reportid, self.shareType, button, type)
end

function MapAndMiniBeansShareCtrl:setQrCodeUrl(url)
  self.view:setQrCodeUrl(url)
end

function MapAndMiniBeansShareCtrl:Share(ShareType)
  print("ShareType start is ", ShareType)
  if self.shareType ~= MapShareType.Map then
    t_share_data.url = self:GetShareUrl(ShareType)
  end
  if self.shareType == MapShareType.MiniBeans then
    repeat
      do
        local qrCodeUrl = self:GetShareUrlMiniBean("Image")
        t_share_data.url = qrCodeUrl
      end
      do break end -- pseudo-goto
      if IsAndroidBlockark() and IsProtectMode() then
        ShowGameTips(GetS(20211), 3)
        return
      end
    until true
  end
  local shareClike = GetNewShareStrType(ShareType)
  if self.mapid then
    SetShareCurrentType(shareClike, self.model:GetIncomingParam().reportid, self.shareType, self.mapid)
  else
    SetShareCurrentType(shareClike, self.model:GetIncomingParam().reportid, self.shareType)
  end
  local param = self.model:GetIncomingParam()
  if param.worldDesc then
    t_share_data.imgPath = self.model:GetIncomingParam().imagePath
    if IsIosPlatform() or Android:IsAndroidChannel() then
      t_share_data.imgPath = GetClientInfo():getDataDir() .. t_share_data.imgPath
    end
  end
  
  local function callback_share()
    local shareUrl = t_share_data.url
    print("ShareType is ", ShareType)
    ShareInterface.callSdkOnlineShare(ShareType, "", shareUrl, "", "")
    print("share url is", shareUrl)
    if self.shareType == MapShareType.Map then
      self:OnShareMapStandReport(ShareType, 2)
    elseif self.shareType == MapShareType.MiniBeans then
      NotifyShareOrWatchAD(1)
    end
    CleanShareScene()
    GetInst("UserTaskInterface"):UserTaskEventReport("ShareMaps", 1)
  end
  
  if self.shareType == MapShareType.MiniBeans then
    local function callback_shortlink(tRet)
      if tRet.success and tRet.data and tRet.data.shortAddress then
        print("short link is ", tRet.data.shortAddress)
        
        t_share_data.url = tRet.data.shortAddress
      end
      callback_share()
    end
    
    local function callback_shortlink_failed(tRet)
      callback_share()
    end
    
    t_share_data.url = self:GetShareUrl(ShareType)
    ShareInterface.getShortLink(t_share_data.url, callback_shortlink, callback_shortlink_failed, true)
  elseif self.shareType ~= MapShareType.Map then
    callback_share()
  else
    local params = t_share_data.socialParams
    params.source = ShareBtnType2AppName[ShareType]
    t_share_data.url = ShareInterface.getFullShareUrl(ShareScene.MapShare, t_share_data.title, t_share_data.text, params)
    t_share_data.longurl = t_share_data.url
    
    local function callback_shortlink(tRet)
      if tRet.success and tRet.data and tRet.data.shortAddress then
        t_share_data.url = tRet.data.shortAddress
        if GetInst("MiniUIManager"):GetCtrl("MapAndMiniBeansShare") then
          GetInst("MiniUIManager"):GetCtrl("MapAndMiniBeansShare"):setQrCodeUrl(t_share_data.url)
        end
      end
      callback_share()
    end
    
    local function callback_shortlink_failed(tRet)
      callback_share()
    end
    
    ShareInterface.getShortLink(t_share_data.url, callback_shortlink, callback_shortlink_failed, true)
  end
end

function MapAndMiniBeansShareCtrl:Refresh()
  self.model:InitData()
  self.shareType = self.model:GetIncomingParam().shareType
  local param = self.model:GetIncomingParam()
  self.view:InitView(param)
  if param.showInActivityFrame then
    self.view.root:SetFrameStrata(FS_HIGH)
    self.view.root:SetFrameLevel(5003)
  end
  if self.shareType == MapShareType.Map then
    standReportEvent(self.model:GetIncomingParam().reportid, self.shareType, "", "view", {
      GetReportMapType()
    })
  elseif self.shareType == MapShareType.MiniBeans then
    standReportEvent(self.model:GetIncomingParam().reportid, self.shareType, "", "view")
  end
  if self.shareType == MapShareType.Map then
    local params = {source = "QRcode"}
    local param = self.model:GetIncomingParam()
    if param.worldDesc then
      if IsInHomeLandMap and IsInHomeLandMap() then
        params.campaign = ShareScene.Homeland
      else
        params.campaign = ShareScene.MapShare
        params.map_id = param.id
      end
    else
      params.campaign = ShareScene.MapShare
      params.map_id = param.map.owid
    end
    t_share_data.title = param.shareTitle or t_share_data.title
    t_share_data.text = param.shareContent or t_share_data.text
    t_share_data.url = ShareInterface.getFullShareUrl(ShareScene.MapShare, t_share_data.title, t_share_data.text, params)
    t_share_data.longurl = t_share_data.url
    t_share_data.socialParams = params
    t_share_data.shareScene = params.campaign
  end
  
  local function callback(tRet)
    if tRet.success and tRet.data and tRet.data.shortAddress then
      print("set qrcode url is ", tRet.data.shortAddress)
      t_share_data.url = tRet.data.shortAddress
      if GetInst("MiniUIManager"):GetCtrl("MapAndMiniBeansShare") then
        self.qrCodeUrl = t_share_data.url
        print("set qrCode url ", t_share_data.url)
        GetInst("MiniUIManager"):GetCtrl("MapAndMiniBeansShare"):setQrCodeUrl(t_share_data.url)
      end
    end
  end
  
  if self.shareType == MapShareType.Map then
    ShareInterface.getShortLink(t_share_data.url, callback)
  elseif self.shareType == MapShareType.MiniBeans then
    local qrCodeUrl = self:GetShareUrlMiniBean("Image")
    print("get short link t_share_data.url", qrCodeUrl)
    ShareInterface.getShortLink(qrCodeUrl, callback)
  end
end

function MapAndMiniBeansShareCtrl:RefreshMiniBean()
  GetInst("MiniUIManager"):GetCtrl("MapAndMiniBeansShare"):setQrCodeUrl(self:GetShareUrl("Image"))
end

function MapAndMiniBeansShareCtrl:changeSource(source)
  local changTable = {
    "new_task",
    "low_active",
    "new_user",
    "google",
    [NewShareMainButtonType.FxFb] = "Facebook",
    "Youtobe",
    [NewShareMainButtonType.FxWx] = "Wechat",
    [NewShareMainButtonType.FxZalo] = "Zalo",
    [NewShareMainButtonType.FxFbMsg] = "Messenger",
    Image = "QRcode"
  }
  return changTable[source]
end

function MapAndMiniBeansShareCtrl:GetDeepLinkInfoMiniBean(source)
  local deeplinkValueUrl = "i-miniworld-creata://homepage/benefit"
  local deeplinkValueParam = {
    content_id = "{2,2}",
    is_pop = 1,
    referrer = httpServer:GetParamStrEncode(self:getReferrerMiniBean(source))
  }
  local deeplinkValue = deeplinkValueUrl .. "?" .. httpServer:GetParamStrEncode(deeplinkValueParam)
  local deeplink_param = {
    url = "https://i-miniworld-creata.onelink.me/j3G1",
    pid = "client_feature",
    c = "minibeans_share",
    af_web_dp = "https://www.miniworldgame.com/",
    af_dp = "i-miniworld-creata://home",
    deep_link_value = deeplinkValue,
    af_force_deeplink = "true",
    onelink = GetShareOneLinkInfo()
  }
  return table2json(deeplink_param)
end

function MapAndMiniBeansShareCtrl:getReferrerMiniBean(source)
  return {
    channel = "activity",
    medium = "self_propagation",
    source = source,
    campaign = "minibeans_share"
  }
end

function MapAndMiniBeansShareCtrl:GetShareUrlMiniBean(sourceType)
  local url = ClientUrl:GetUrlString("MapShareLink")
  sourceType = self:changeSource(sourceType)
  if url then
    local extParam = {
      campaign = "minibeans_share",
      source = sourceType,
      share_uin = AccountManager:getUin() or get_default_uin(),
      referrer = self:getReferrerMiniBean(sourceType),
      onelink = GetShareOneLinkInfo()
    }
    local param = {
      lang = get_game_lang(),
      country = get_game_country_format(),
      uin = AccountManager:getUin() or get_default_uin(),
      nickname = AccountManager:getNickName(),
      param = table2json(extParam),
      deeplink_param = self:GetDeepLinkInfoMiniBean(sourceType),
      title = GetS(1000268)
    }
    print("table2json(extParam)", table2json(extParam))
    url = url .. "?" .. httpServer:GetParamStrEncode(param)
  else
    url = GetOldSahreUrl()
    url = url .. "type=open_minibeans"
  end
  print("GetShareUrlMiniBean is ", url)
  return url
end

function MapAndMiniBeansShareCtrl:GetShareUrl(sourceType)
  local url = GetOldSahreUrl()
  print("self.shareType is ", self.shareType)
  if self.shareType == MapShareType.Map then
    local param = self.model:GetIncomingParam()
    if param.worldDesc then
      if IsInHomeLandMap and IsInHomeLandMap() then
        url = url .. "type=open_homeland"
      else
        url = url .. "type=open_center"
      end
    else
      url = GetNewSahreUrl()
      url = url .. "type=open_maproom_desc"
      url = url .. "&zb_wid=" .. param.map.owid
      self.mapid = param.map.owid
    end
  elseif self.shareType == MapShareType.MiniBeans then
    url = self:GetShareUrlMiniBean(sourceType)
  elseif self.shareType == MapShareType.WeekendGift then
    url = url .. "type=weekendgift"
  elseif self.shareType == MapShareType.Treasure then
    url = url .. "type=treasure"
  end
  return url
end

function MapAndMiniBeansShareCtrl:DealShare(type)
  SetSnapshottypeValue(103)
  local para = self.model:GetIncomingParam()
  para.type = type
  para.url = self.qrCodeUrl
  GetInst("MiniUIManager"):OpenUI("FullMapAndMiniBeansShare", "miniui/miniworld/share", "FullMapAndMiniBeansShareAutoGen", para)
  GetInst("UserTaskInterface"):UserTaskEventReport("ShareMaps", 1)
end

function MapAndMiniBeansShareCtrl:ButtonWhatsAppClick()
  self:Share(NewShareMainButtonType.FxWhatsApp)
end

return MapAndMiniBeansShareCtrl
