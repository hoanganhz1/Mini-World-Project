local print = IsIosPlatform() and _G.print or Android:Localize(Android.SITUATION.ADVERTISEMENT_101)
ADVERT_PLAYTYPE = {
  AUTOSHOW = 1,
  CLICK2SHOW = 2,
  AUTOSHOW_DIALOG = 3,
  CLICK2SHOW_DIALOG = 4
}
AdvertCommonHandle = {
  TestDialog = false,
  define = {factor = 100},
  data = {},
  config = {},
  apiidConfig = {
    [13] = {
      303,
      310,
      345,
      346,
      999,
      1
    },
    [22] = {
      303,
      310,
      345,
      346,
      999,
      1
    },
    [23] = {
      303,
      310,
      345,
      346,
      999,
      1
    },
    [24] = {
      303,
      310,
      345,
      346,
      999,
      1
    },
    [25] = {
      303,
      310,
      345,
      346,
      999,
      1
    }
  }
}

function AdvertCommonHandle:Init()
  self:PullConfig()
end

function AdvertCommonHandle:PullConfig()
end

function AdvertCommonHandle:ShowAdvert(advertID, playType)
  print("AdvertCommonHandle:ShowAdvert:advertID = ", advertID, ", playType = ", playType)
  if not advertID or not playType then
    print("error param:")
    return false
  end
  if not t_ad_data.canShow(advertID) then
    print("AdvertCommonHandle:ShowAdvert:canshow false:")
    return false
  end
  print("AdvertCommonHandle:ShowAdvert:canshow ok:")
  if playType == ADVERT_PLAYTYPE.AUTOSHOW then
    print("1.AUTOSHOW:")
    if self:ProbabilityShow(advertID) then
      self:PlayAdvert(advertID)
    end
  elseif playType == ADVERT_PLAYTYPE.CLICK2SHOW then
    print("2.CLICK2SHOW:")
    self:PlayAdvert(advertID)
  elseif playType == ADVERT_PLAYTYPE.AUTOSHOW_DIALOG then
    print("3.AUTOSHOW_DIALOG:")
    if self:ProbabilityShow(advertID) then
      GetInst("UIManager"):Open("StartGameAdPopup", {id = advertID})
    end
  elseif playType == ADVERT_PLAYTYPE.CLICK2SHOW_DIALOG then
    print("4.CLICK2SHOW_DIALOG:")
    GetInst("UIManager"):Open("StartGameAdPopup", {id = advertID})
  end
  return true
end

function AdvertCommonHandle:GetRewardID(advertID)
  local reward_id = 0
  if AccountManager.ad_position_info then
    local ad_info = AccountManager:ad_position_info(advertID)
    if ad_info and ad_info.extra and ad_info.extra.reward_id then
      reward_id = ad_info.extra.reward_id
    end
  end
  if not reward_id then
    return reward_id
  end
  if type(tonumber(reward_id)) ~= "number" then
    local idstr = tostring(reward_id)
    if not idstr then
      return reward_id
    end
    local position = string.find(idstr, ",") or 0
    idstr = string.sub(idstr, 0, position - 1)
    reward_id = tonumber(idstr)
    if type(reward_id) ~= "number" then
      return reward_id
    end
  end
  print("AdvertCommonHandle:GetRewardID:reward_id = ", reward_id)
  return reward_id
end

function AdvertCommonHandle:ProbabilityShow(advertID)
  print("AdvertCommonHandle:ProbabilityShow:advertID = ", advertID)
  local probability = self:getProbabilityByID(advertID)
  if probability <= 0 or probability >= self.define.factor then
    print("need show:1")
    return true
  end
  local randomNumber = math.random(0, self.define.factor)
  print("ProbabilityShow:randomNumber = ", randomNumber)
  if probability >= randomNumber then
    print("need show:2")
    return true
  end
  print("don`t need show")
end

function AdvertCommonHandle:PlayAdvert(advertID)
  print("AdvertCommonHandle:PlayAdvert, advertID = ", advertID)
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(advertID)
  print("curWatchADType = ", curWatchADType, ", id = ", id)
  if curWatchADType then
    print("ok:")
    
    local function _callback()
      local callbackName = "callback" .. advertID
      local callback = self[callbackName] or self.default_callback
      callback(self, advertID)
      AD_StandReportEventResult("0", advertID)
    end
    
    local function _failCallback(result)
      AD_StandReportEventResult("0", advertID, true, result)
    end
    
    StatisticsAD("onclick", advertID)
    t_ad_data.curADCallBack = _callback
    t_ad_data.curADFailedCallBack = _failCallback
    Advertisement:request(curWatchADType, id, advertID)
    AD_StandReportEventActive("0", advertID)
  else
    print("no curWatchADType")
  end
end

function AdvertCommonHandle:getProbabilityByID(advertID)
  print("getProbabilityByID:advertID = ", advertID)
  local probability = 100
  if AccountManager.ad_position_info then
    local ad_info = AccountManager:ad_position_info(advertID)
    print("getProbabilityByID:ad_info:")
    print(ad_info)
    if ad_info and ad_info.probability then
      probability = ad_info.probability
    end
  end
  print("getProbabilityByID:probability = ", probability)
  return probability
end

function AdvertCommonHandle:default_callback(advertID)
  print("default_callback:advertID = ", advertID)
  StatisticsAD("finish", advertID)
  AccountManager:ad_finish(advertID)
  if self.TestDialog then
    ShowGameTips("Test Advert Callback", 3)
  end
end

function AdvertCommonHandle:callback25(advertID)
  print("callback25:advertID = ", advertID)
  self:default_callback(advertID)
  UpdateAdvert25Btn()
end
