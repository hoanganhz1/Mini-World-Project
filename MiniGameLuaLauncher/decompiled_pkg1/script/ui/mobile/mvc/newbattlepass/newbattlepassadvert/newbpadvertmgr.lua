local NewBPAdvertMgr = Class("NewBPAdvertMgr")

function LogBPAdvert(...)
  print("[BPAdv]", ...)
end

local PC999_TEST = false

function NewBPAdvertMgr:GetInst()
  if _instance == nil then
    LogBPAdvert("\229\174\158\228\190\139\229\140\150 NewBPAdvertMgr")
    _instance = ClassList.NewBPAdvertMgr.instance()
    _instance:InitMgr()
  end
  return _instance
end

function NewBPAdvertMgr:InitMgr()
  self.config = {
    isOpen = false,
    maxPlayCnt = 0,
    addExpPerPlay = 0,
    advertPos = -1,
    isUseAdvertV2 = false
  }
  self.data = {
    startTime = 0,
    requestId = 0,
    advertSource = ""
  }
end

function NewBPAdvertMgr:LoadAdvertConfig()
  if GetClientInfo():isPC() then
    if not PC999_TEST then
      return
    end
    local apiId = GetClientInfo():getApiId()
    if apiId ~= 999 then
      return
    end
  end
  if ns_shop_config2 and ns_shop_config2.battle_pass_ads then
    local _config = ns_shop_config2.battle_pass_ads
    self.config.isOpen = _config.open == 1 and check_apiid_ver_conditions(_config)
    self.config.maxPlayCnt = _config.times
    self.config.addExpPerPlay = _config.exps
    self.config.advertPos = _config.advert_pos
    local isUseAdvertV2 = IsAdUseNewLogic(self.config.advertPos) and true or false
    self.config.isUseAdvertV2 = true
    self:PreloadAdvert(self.config.advertPos)
    LogBPAdvert("\229\189\147\229\137\141\229\174\162\230\136\183\231\171\175BP\229\185\191\229\145\138\228\189\191\231\148\168\230\150\176V2\229\185\191\229\145\138\231\179\187\231\187\159=", isUseAdvertV2, ",\233\133\141\231\189\174=", self.config, ",\229\142\159\229\167\139\233\133\141\231\189\174=", _config)
  end
end

function NewBPAdvertMgr:PreloadAdvert(advertPos)
  local TAG = "\233\162\132\229\138\160\232\189\189\229\185\191\229\145\138-"
  local _advertPos = advertPos
  if not _advertPos then
    _advertPos = self.config.advertPos
    if not _advertPos then
      LogBPAdvert(TAG, "advertPos is nil")
      return
    end
  end
  local _ad_info = self:GetAdvertInfo(_advertPos)
  if not _ad_info or not _ad_info.platform_id then
    LogBPAdvert(TAG, "ad_info or platform_id is nil")
    return
  end
  LogBPAdvert(TAG, "platform_id=", _ad_info.platform_id, ",advertPos=", _advertPos)
  Advertisement:preload(_ad_info.platform_id, _advertPos)
end

function NewBPAdvertMgr:CreateAdvertUI(rootNode)
  self:LoadAdvertConfig()
  if not self.config.isOpen then
    LogBPAdvert("\229\189\147\229\137\141\229\174\162\230\136\183\231\171\175\228\184\141\230\148\175\230\140\129BP\229\185\191\229\145\138")
    return
  end
  LogBPAdvert("\231\138\182\230\128\129-\229\136\155\229\187\186\229\185\191\229\145\138UI")
  self:IsAdvertCanPlay(self.config.advertPos)
  if self.bpAdvertUI then
    NewBPAdvertMgr:DestroyAdvertUI()
  end
  local _uiName = "commonadvert"
  local _resPath = "miniui/miniworld/battlepass_advert"
  local _ctrlClass = "NewBattlePassAdvertCtrl", GetInst("MiniUIManager"):AddPackage({_resPath})
  GetInst("MiniUIManager"):OpenUI(_uiName, _resPath, _ctrlClass, {
    rootNode = rootNode,
    config = self.config
  })
  self.bpAdvertUI = GetInst("MiniUIManager"):GetUI(_ctrlClass)
  self:StartRefreshTick()
end

function NewBPAdvertMgr:ShowAdvertUI(isShow)
  if self.bpAdvertUI then
    if isShow then
      LogBPAdvert("\231\138\182\230\128\129-\230\152\190\231\164\186\229\185\191\229\145\138UI")
      GetInst("MiniUIManager"):ShowUI("NewBattlePassAdvertCtrl")
    else
      LogBPAdvert("\231\138\182\230\128\129-\233\154\144\232\151\143\229\185\191\229\145\138UI")
      GetInst("MiniUIManager"):HideUI("NewBattlePassAdvertCtrl")
    end
  end
end

function NewBPAdvertMgr:StartRefreshTick()
  LogBPAdvert("\229\144\175\229\138\168\229\136\183\230\150\176")
  self:onRefreshAdvertStatus()
  self:AddScheduler()
end

function NewBPAdvertMgr:DestroyAdvertUI()
  self:RemoveScheduler()
  GetInst("MiniUIManager"):CloseUI("NewBattlePassAdvertCtrl", false)
  if self.bpAdvertUI then
    LogBPAdvert("\231\138\182\230\128\129-\231\167\187\233\153\164\229\185\191\229\145\138UI")
    self.bpAdvertUI = nil
  end
end

function NewBPAdvertMgr:GetAdvertInfo(advertPos)
  local _advertPos = advertPos
  if self.config.isUseAdvertV2 then
    return ad_data_new.GetAdInfoByPosId(_advertPos)
  else
    local _ad_info = AccountManager:ad_position_info2(_advertPos)
    _ad_info = _ad_info or AccountManager:ad_position_info(_advertPos)
    if not _ad_info then
      local _watchType, platform_id = GetInst("AdService"):GetAdTypeByAdId(_advertPos)
      _ad_info = {type = _watchType, platform_id = _platform_id}
    end
    return _ad_info
  end
end

function NewBPAdvertMgr:IsAdvertCanPlay(advertPos)
  local _advertPos = advertPos
  local _ad_info = self:GetAdvertInfo(_advertPos)
  if not _ad_info then
    LogBPAdvert("_ad_info is nil")
    return false
  end
  local _watchType = _ad_info.type
  local _platfromId = GetAdvertPlatfromId() or _ad_info.platform_id
  if not _platfromId then
    LogBPAdvert("IsAdvertCanPlay not _platfromId advertPos=", advertPos)
    return false
  end
  if self.config.isUseAdvertV2 then
    return Advertisement:hasLoaded(_platfromId, tonumber(_advertPos))
  else
    return t_ad_data.canShow(_advertPos)
  end
end

function NewBPAdvertMgr:PlayAdvert(advertPos, callback)
  threadpool:work(function()
    if self.config.isUseAdvertV2 then
      self:PlayAdvertV2(advertPos, callback)
    else
      self:PlayAdvertV1(advertPos, callback)
    end
  end)
end

function NewBPAdvertMgr:onRefreshAdvertStatus()
  local _advertPos = self.config.advertPos
  local _curPlayCnt, _maxPlayCnt, _ad_info = self:RefreshAdvertData(_advertPos)
  if not _ad_info then
    LogBPAdvert("onRefreshAdvertStatus ad_info is nil")
    return
  end
  if self.bpAdvertUI then
    if not self.bpAdvertUI:IsIgnore() then
      local _data = {
        hasPlayNum = _curPlayCnt,
        totalNum = _maxPlayCnt,
        isCanPlay = self:IsAdvertCanPlay(_advertPos) or false
      }
      self.bpAdvertUI:refreshAdvertStatus(_data)
      if _data.isCanPlay then
        self:ResetADPlayData()
        _G.NewBPAdvertMgr:ReportBPAdvert("ADS_PREPAGE", "page", "view")
        self:RemoveScheduler()
      end
    else
      self:RemoveScheduler()
    end
  end
end

function NewBPAdvertMgr:ResetADPlayData()
  self.data.requestId = generateRequestID()
  self.data.advertSource = Ad_GetAdSourceIdByPosition(self.config.advertPos)
end

function NewBPAdvertMgr:RefreshAdvertData(advertPos)
  local curPlayCnt, maxPlayCnt = 0
  local _ad_info = ad_data_new.GetAdInfoByPosId(advertPos)
  if _ad_info and _ad_info.finish and _ad_info.finish.count and _ad_info.num_total then
    curPlayCnt = _ad_info.finish.count
    maxPlayCnt = _ad_info.num_total
  else
    LogBPAdvert("RefreshAdvertData advertPos=", advertPos, ",_ad_info is nil")
  end
  return curPlayCnt, maxPlayCnt, _ad_info
end

function NewBPAdvertMgr:RemoveScheduler()
  if self.refreshAdvertDataKey then
    LogBPAdvert("\231\167\187\233\153\164\232\142\183\229\143\150\229\185\191\229\145\138\229\138\160\232\189\189\231\138\182\230\128\129\229\174\154\230\151\182\229\153\168 key=", self.refreshAdvertDataKey)
    GetInst("MiniUIScheduler"):unreg(self.refreshAdvertDataKey)
    self.refreshAdvertDataKey = nil
  end
end

function NewBPAdvertMgr:AddScheduler()
  self:RemoveScheduler()
  self.refreshAdvertDataKey = GetInst("MiniUIScheduler"):reg(cc.handler(self, self.onRefreshAdvertStatus), 5)
  LogBPAdvert("\229\144\175\229\138\168\232\142\183\229\143\150\229\185\191\229\145\138\229\138\160\232\189\189\231\138\182\230\128\129\229\174\154\230\151\182\229\153\168 key=", self.refreshAdvertDataKey)
end

function NewBPAdvertMgr:OnAdvertPlayFinish(data)
  self:ReportBPAdvert("ADS_CONTENT", "ad_content", "success")
end

function NewBPAdvertMgr:OnAdvertPlayFailed(result)
  self:ReportBPAdvert("ADS_CONTENT", "ad_content", "failed", {
    standby3 = {
      fail_code = result and tostring(result) or ""
    }
  })
end

function NewBPAdvertMgr:PlayAdvertV2(advertPos, callback)
  local TAG = "\229\185\191\229\145\138\231\179\187\231\187\159V2-\230\146\173\230\148\190-"
  local _advertPos = advertPos
  local _ad_info = self:GetAdvertInfo(_advertPos)
  if not _ad_info then
    LogBPAdvert(TAG, "\229\164\177\232\180\165-_ad_info is nil \229\189\147\229\137\141\229\185\191\229\145\138\228\189\141=", _advertPos)
    if callback then
      callback(false)
    end
    return
  end
  local _watchType = _ad_info.type
  local _platfromId = GetAdvertPlatfromId() or _ad_info.platform_id
  LogBPAdvert(TAG, "\229\189\147\229\137\141\229\185\191\229\145\138\228\189\141=", _advertPos, ",\229\185\191\229\145\138\231\177\187\229\158\139=", _watchType, ",\229\185\179\229\143\176Id=", _ad_info.platform_id, ",\229\136\157\229\167\139\229\140\150\229\185\179\229\143\176Id=", GetAdvertPlatfromId())
  
  local function adPlayFinish(data)
    LogBPAdvert(TAG, "\230\136\144\229\138\159 data=", data)
    _G.NewBPAdvertMgr:OnAdvertPlayFinish(data)
    threadpool:wait(0)
    GetInst("AdService"):Ad_Finish(data.adPos, function(ad_info)
      AccountManager:ad_finish(data.adPos, {platform_id = _platfromId})
    end)
    if callback then
      callback(true, data)
    end
  end
  
  local function adPlayFail(result)
    LogBPAdvert(TAG, "\229\164\177\232\180\165 result=", result)
    _G.NewBPAdvertMgr:OnAdvertPlayFailed(result)
    if callback then
      callback(false, result)
    end
  end
  
  ad_data_new.curADCallBack = adPlayFinish
  ad_data_new.curADFailedCallBack = adPlayFail
  ad_data_new.curAdCallData = {adPos = _advertPos}
  GetInst("AdService"):Ad_StartPlay(_advertPos, function()
    local isSuccess = Advertisement:request(_watchType, _platfromId, _advertPos)
    _G.NewBPAdvertMgr:ReportBPAdvert("ADS_CONTENT", "ad_content", "active")
    LogBPAdvert(TAG, "\232\175\183\230\177\130\230\146\173\230\148\190\231\187\147\230\158\156 isSuccess=", isSuccess)
    if isSuccess and isSuccess == 1 then
      _G.NewBPAdvertMgr:StartRefreshTick()
      _G.NewBPAdvertMgr:ResetAdPlayTime()
      AccountManager:ad_show(_advertPos)
    end
    if PC999_TEST and GetClientInfo():isPC() then
      local apiId = GetClientInfo():getApiId()
      if apiId == 999 and callback then
        callback(true)
      end
    end
  end)
end

function NewBPAdvertMgr:PlayAdvertV1(advertPos, callback)
  local TAG = "\229\185\191\229\145\138\231\179\187\231\187\159V1-\230\146\173\230\148\190-"
  local _advertPos = advertPos
  local _watchType, _platfromId1 = t_ad_data.getWatchADIDAndType(_advertPos)
  local _platfromId = GetAdvertPlatfromId() or _platfromId1
  LogBPAdvert(TAG, "\229\189\147\229\137\141\229\185\191\229\145\138\228\189\141=", _advertPos, ",\229\185\191\229\145\138\231\177\187\229\158\139=", _watchType, ",\229\185\179\229\143\176Id=", _platfromId1, ",\229\136\157\229\167\139\229\140\150\229\185\179\229\143\176Id=", GetAdvertPlatfromId())
  
  local function adPlayFinish(data)
    LogBPAdvert(TAG, "\230\136\144\229\138\159 data=", data)
    _G.NewBPAdvertMgr:OnAdvertPlayFinish(data)
    threadpool:wait(0)
    AccountManager:ad_finish(data.adPos, {platform_id = _platfromId})
    if callback then
      callback(true, data)
    end
  end
  
  local function adPlayFail(result)
    _G.NewBPAdvertMgr:OnAdvertPlayFailed(result)
    if callback then
      callback(false, result)
    end
  end
  
  t_ad_data.curAdCallData = {adPos = _advertPos}
  t_ad_data.curADCallBack = adPlayFinish
  t_ad_data.curADFailedCallBack = adPlayFail
  local isSuccess = Advertisement:request(_watchType, id, _advertPos)
  self:ReportBPAdvert("ADS_CONTENT", "ad_content", "active")
  LogBPAdvert(TAG, "\232\175\183\230\177\130\230\146\173\230\148\190\231\187\147\230\158\156 isSuccess=", isSuccess)
  if isSuccess and isSuccess == 1 then
    AccountManager:ad_show(_advertPos)
    self:StartRefreshTick()
  end
  self:ResetAdPlayTime()
end

function NewBPAdvertMgr:ResetAdPlayTime()
  self.data.startTime = os.time()
end

function NewBPAdvertMgr:ReportBPAdvert(card_id, comp_id, event_code, input_tb)
  if self.data.advertSource == "" then
    LogBPAdvert("\233\135\141\230\150\176\232\142\183\229\143\150\229\185\191\229\145\138\230\186\144")
    self.data.advertSource = Ad_GetAdSourceIdByPosition(self.config.advertPos)
  end
  local event_tb = {}
  event_tb.standby1 = self.config.advertPos
  event_tb.standby4 = self.data.advertSource
  local _advertPos = self.config.advertPos
  local _ad_info = self:GetAdvertInfo(event_tb.standby1)
  if _ad_info then
    event_tb.standby2 = _ad_info.type
    local _platfromId = GetAdvertPlatfromId() or _ad_info.platform_id
    if event_code == "success" then
      event_tb.standby3 = {
        platform_id = _platfromId,
        channel_id = GetClientInfo():getApiId(),
        ad_paly_dur = os.time() - self.data.startTime
      }
    elseif event_code == "failed" then
      event_tb.standby3 = {
        platform_id = _platfromId,
        channel_id = GetClientInfo():getApiId(),
        ad_paly_dur = os.time() - self.data.startTime
      }
    elseif event_code == "active" then
    end
  end
  if input_tb then
    table.merge(event_tb, input_tb)
  end
  LogBPAdvert("-\229\185\191\229\145\138\230\151\165\229\191\151\228\184\138\230\138\165 card_id=", card_id, ",eventCode=", event_code, ",tb=", event_tb)
  standReportEvent("0", card_id, comp_id, event_code, event_tb)
end

_G.NewBPAdvertMgr = GetInst("NewBPAdvertMgr")
MiniLog("NewBPAdvertMgr loaded finish")
