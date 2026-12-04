local MiniUICommonShareModel = Class("MiniUICommonShareModel", ClassList.UIBaseModel)

function MiniUICommonShareModel:Create(param)
  return ClassList.MiniUICommonShareModel.new(param)
end

function MiniUICommonShareModel:SetIncomingParam(param)
  self.incommingParam = param
  self.curShareType = ""
  self.bgPic_url = ""
  self:SetShareData()
  GetInst("MiniUICommonShareMgr"):setReportData(param)
end

function MiniUICommonShareModel:SetShareData()
  local shareData = self.incommingParam.shareData
  local shareScene = self.incommingParam.shareScene
  if shareData then
    GetInst("MiniUICommonShareConfig"):SetShareParemInfo(shareData)
    if shareData.picture then
      local lang = get_game_lang()
      self.bgPic_url = shareData.picture[lang]
    end
    self.showPic = shareData.showPic
  else
    GetInst("MiniUICommonShareConfig"):SetDefaultShareParemInfo(shareScene)
  end
end

function MiniUICommonShareModel:GetBackgroundUrl()
  return self.bgPic_url
end

function MiniUICommonShareModel:GetShowPic()
  return self.showPic
end

function MiniUICommonShareModel:GetIsShowDynamticBtn()
  if self.incommingParam.shareData then
    return self.incommingParam.shareData.isShowDynamtic
  end
  return false
end

function MiniUICommonShareModel:GetShareTitle()
  local shareData = self.incommingParam.shareData
  if shareData and shareData.title then
    return shareData.title[get_game_lang()] or ""
  end
end

function MiniUICommonShareModel:GetShareText()
  local shareData = self.incommingParam.shareData
  if shareData and shareData.text then
    return shareData.text[get_game_lang()] or ""
  end
end

function MiniUICommonShareModel:GetLongLinkShareUrl(sourceType)
  local shareParam = {}
  shareParam.mapId = -1
  shareParam.sourceType = sourceType
  self.curShareType = sourceType
  local wholeShareUrl = self:GetWholeShareUrl(shareParam)
  return wholeShareUrl
end

function MiniUICommonShareModel:GetShortLinkShareUrl(sourceType, successCallback, failCallback)
  local shareParam = {}
  shareParam.mapId = -1
  shareParam.sourceType = sourceType
  self.curShareType = sourceType
  local wholeShareUrl = self:GetWholeShareUrl(shareParam)
  self.url = wholeShareUrl
  ShareInterface.getShortLink(wholeShareUrl, function(tRet)
    if tRet and tRet.success and tRet.data and tRet.data.shortAddress then
      self.url = tRet.data.shortAddress
      if successCallback then
        successCallback()
      end
    elseif failCallback then
      failCallback()
    end
  end, function()
    if failCallback then
      failCallback()
    end
  end)
end

function MiniUICommonShareModel:onGetShareUrlFail()
  print("MiniUICommonShareModel:onGetShareUrlFail")
  if onGetUlrFail then
    onGetUlrFail()
  end
end

function MiniUICommonShareModel:GetWholeShareUrl(shareParam)
  if shareParam == nil then
    ShowGameTips("Error: not have set share param!")
    return
  end
  local curShareScene = self.incommingParam.shareScene
  local config = GetInst("MiniUICommonShareConfig"):GetShareParemInfo()
  if not config then
    print("ERROR: MiniUICommonShareModel:GetWholeShareUrl read config is null")
    return
  end
  print("configxxxxx = ", config)
  local lang = get_game_lang()
  local campaign = config.campaign[lang]
  local title = config.title and config.title[lang] or ""
  local url = config.shareUrl[lang]
  local source = shareParam.sourceType
  local text = config.text and config.text[lang] or ""
  local image = config.image[lang] or ""
  local referrer = self:getDeeplinkReferrer(config.deeplink.deep_link_value)
  local deeplinkStr = self:getDeepLinkParam(config.deeplink)
  local extParam = {
    campaign = campaign,
    source = shareParam.sourceType,
    share_uin = AccountManager:getUin() or get_default_uin(),
    referrer = referrer
  }
  local param = {
    lang = get_game_lang(),
    country = get_game_country_format(),
    uin = AccountManager:getUin() or get_default_uin(),
    nickname = AccountManager:getNickName(),
    param = table2json(extParam),
    deeplink_param = deeplinkStr,
    title = title,
    text = text,
    image = image
  }
  print("parammm == ", param)
  url = url .. "?" .. httpServer:GetParamStrEncode(param)
  return url
end

function MiniUICommonShareModel:getDeeplinkReferrer(deep_link_value)
  local referrer = deep_link_value.referrer
  local lang = get_game_lang()
  if referrer then
    return {
      channel = referrer.channel or "",
      medium = referrer.medium or "",
      source = self.curShareType,
      campaign = referrer.campaign[lang] or ""
    }
  end
  return {source = shareType}
end

function MiniUICommonShareModel:getDeepLinkParam(deeplinkData)
  print("cofnigxxxx=", deeplinkData)
  local lang = get_game_lang()
  local deep_link_value = deeplinkData.deep_link_value
  local baseUrl = deep_link_value.prefix .. "://"
  local path = deep_link_value.paths or {}
  local jumpPath = {}
  for k, v in pairs(path) do
    if type(v) == "table" then
      if v[lang] then
        table.insert(jumpPath, v[lang])
      end
    else
      table.insert(jumpPath, v)
    end
  end
  baseUrl = baseUrl .. table.concat(jumpPath, "/")
  local param = deep_link_value.params or {}
  param.referrer = httpServer:GetParamStrEncode(self:getDeeplinkReferrer(deep_link_value))
  local deeplinkValue = baseUrl .. "?" .. httpServer:GetParamStrEncode(param)
  local deeplink_param = {
    url = deeplinkData.url,
    pid = deeplinkData.pid,
    c = deeplinkData.c[lang] or "",
    af_web_dp = deeplinkData.af_web_dp,
    af_dp = deeplinkData.af_dp,
    deep_link_value = deeplinkValue,
    af_force_deeplink = deeplinkData.af_force_deeplink
  }
  return table2json(deeplink_param)
end
