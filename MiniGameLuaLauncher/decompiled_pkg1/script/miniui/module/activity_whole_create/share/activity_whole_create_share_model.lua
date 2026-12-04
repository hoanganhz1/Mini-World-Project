local model = Class("activityWholeCreateShareModel", ClassList.UIBaseModel)
local onGetUrlSuccess, onGetUlrFail

function model:Create(param)
  return ClassList.activityWholeCreateShareModel.new(param)
end

function model:SetIncomingParam(param)
end

function model:GetDeepLink(source)
  local deeplinkValueUrl = "i-miniworld-creata://homepage/wholeCreateActivity"
  local deeplinkValueParam = {
    content_id = "{2,2}",
    is_pop = 1,
    referrer = httpServer:GetParamStrEncode(self:getReferrer(source))
  }
  local deeplinkValue = deeplinkValueUrl .. "?" .. httpServer:GetParamStrEncode(deeplinkValueParam)
  local deeplink_param = {
    url = "https://i-miniworld-creata.onelink.me/j3G1",
    pid = "client_feature",
    c = "minibeans_share",
    af_web_dp = "https://www.miniworldgame.com/",
    af_dp = "i-miniworld-creata://home",
    deep_link_value = deeplinkValue,
    af_force_deeplink = "true"
  }
  return table2json(deeplink_param)
end

function model:getReferrer(source)
  return {
    channel = "activity",
    medium = "self_propagation",
    source = source,
    campaign = "minibeans_share"
  }
end

function model:GetShareUrl(sourceType)
  local url = ClientUrl:GetUrlString("MapShareLink")
  local extParam = {
    campaign = "minibeans_share",
    source = sourceType,
    share_uin = AccountManager:getUin() or get_default_uin(),
    referrer = self:getReferrer(sourceType)
  }
  local param = {
    lang = get_game_lang(),
    country = get_game_country_format(),
    uin = AccountManager:getUin() or get_default_uin(),
    nickname = AccountManager:getNickName(),
    param = table2json(extParam),
    deeplink_param = self:GetDeepLink(sourceType),
    title = GetS(55240)
  }
  url = url .. "?" .. httpServer:GetParamStrEncode(param)
  return url
end

function model:GetShortLinkShareUrl(sourceType, successCallback, failCallback)
  local shareParam = {}
  shareParam.mapId = -1
  shareParam.sourceType = sourceType
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  local defaultUrl = mgr:GetShareUrl(shareParam)
  self.url = defaultUrl
  onGetUrlSuccess = successCallback
  onGetUlrFail = failCallback
  ShareInterface.getShortLink(defaultUrl, function(tRet)
    self:onGetShareUrlSuccess(tRet)
  end, function()
    self:onGetShareUrlFail()
  end)
end

function model:onGetShareUrlSuccess(tRet)
  print("model:onGetShareUrlSucces", tRet)
  if tRet and tRet.success and tRet.data and tRet.data.shortAddress then
    self.url = tRet.data.shortAddress
    if onGetUrlSuccess then
      onGetUrlSuccess()
    end
  else
    self:onGetShareUrlFail()
  end
end

function model:onGetShareUrlFail()
  print("model:onGetShareUrlFail")
  if onGetUlrFail then
    onGetUlrFail()
  end
end
