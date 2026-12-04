local ConvertTokenMallCfg = Class("ConvertTokenMallCfg", ClassList.NoticeMode)
local noticeResponseCodeTab = {OK = 200}
local lastReqTime, lastGetTime, lastReqUin

function ConvertTokenMallCfg:InitUrl()
  self.noticeType = IModuleConf:getString(NoticeType.LuaConfigNotice, "Notice.noticeType")
  self.reqAddress = UrlPath:GetAddress(UrlPathConf.TokenMallConvertCfg)
end

TokenMallConvertType = {recommendMall = 3}
TokenMallGoodType = {Item = 1, Gift = 6}
E_TokenMallCoinId = {
  MiniCoin = 10002,
  MiniBean = 10000,
  MiniPoint = 10009
}
E_TokenMallItemType = {Skin = 6}

function ConvertTokenMallCfg:GetInst()
  return _G.ConvertTokenMallCfg
end

function ConvertTokenMallCfg:ReqNoticeInfo(sceneID)
  if sceneID == TechRecordSceneIDs.Login then
    return
  end
  if lastReqUin and lastReqUin == AccountManager:getUin() then
    if lastReqTime and os.time() < lastReqTime + 3 then
      return
    end
    if lastGetTime and os.time() < lastGetTime + 600 then
      return
    end
  end
  lastReqTime = os.time()
  local cfg = self:GetDynamicConfig()
  local ret = {
    code = noticeResponseCodeTab.OK,
    success = true,
    data = {list = cfg}
  }
  self:onReqNoticeCallback(ret)
end

function ConvertTokenMallCfg:GetDynamicConfig()
  local giftConfig = deep_copy_table(ConfigLoaderMgr:GetConfig(DynamicConfigName.buy_mall))
  for i = #giftConfig, 1, -1 do
    local v = giftConfig[i]
    if not CanViewNoticeService:checkCanAddWithLog(v) then
      table.remove(giftConfig, i)
    end
  end
  table.sort(giftConfig, function(configA, configB)
    return configA.id > configB.id
  end)
  for i, v in ipairs(giftConfig) do
    local buyConfig = v.goodsConfig.buyConfig
    for i = #buyConfig, 1, -1 do
      if not self:CheckBuyConfig(buyConfig[i].condition) then
        table.remove(buyConfig, i)
      elseif not buyConfig[i].onceMaxQuantity then
        buyConfig[i].onceMaxQuantity = 20
      end
    end
  end
  return giftConfig
end

function ConvertTokenMallCfg:CheckBuyConfig(condition)
  if not condition then
    return true
  end
  if not CanViewNoticeService:checkCanAdd2(condition) then
    return false
  end
  if not self:CheckCountryExcl(condition) then
    return false
  end
  if not self:CheckPurchaseLimit(condition) then
    return false
  end
  if not self:CheckRegTime(condition) then
    return false
  end
  return true
end

function ConvertTokenMallCfg:CheckRegTime(condition)
  local time = AccountManager:get_account_create_time()
  local regTime = (getServerTime() - time) / 60 / 60 / 24
  if condition.registerStart and regTime < condition.registerStart then
    return false
  end
  if condition.registerEnd and regTime > condition.registerEnd then
    return false
  end
  return true
end

function ConvertTokenMallCfg:CheckCountryExcl(condition)
  if not condition.countryExcl then
    return true
  end
  local country = get_game_country() or "nil"
  for i, v in ipairs(condition.countryExcl) do
    if v == country then
      return false
    end
  end
  return true
end

function ConvertTokenMallCfg:CheckPurchaseLimit(condition)
  if not (condition.purchaseLimitType and condition.triggerEnd) or not condition.triggerStart then
    return true
  end
  local hasNum = 0
  if tonumber(condition.purchaseLimitType) == 1 then
    hasNum = tonumber(AccountManager:getAccountData():getMiniCoin())
  end
  if tonumber(condition.purchaseLimitType) == 2 then
    hasNum = tonumber(AccountManager:getAccountData():getMiniBean())
  end
  if condition.triggerEnd and hasNum > condition.triggerEnd then
    return false
  end
  if condition.triggerStart and hasNum < condition.triggerStart then
    return false
  end
  return true
end

function ConvertTokenMallCfg:InitData()
  self.data = {}
end

function ConvertTokenMallCfg:getReqParam(ip, uid)
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  local reqParam = {
    channel = GetClientInfo():getApiId() or "nil",
    country = get_game_country() or "nil",
    languageId = get_game_lang() or "nil",
    pageNum = 1,
    version = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil",
    pageSize = 50,
    uid = uid,
    ip = ip,
    zone = zoneInfo and zoneInfo.Zone or ""
  }
  self:dealcountryAbbr(reqParam)
  return reqParam
end

function ConvertTokenMallCfg:onReqNoticeCallback(ret)
  if ret and ret.code == noticeResponseCodeTab.OK and ret.success then
    if ret.data == nil or ret.data.list == nil then
      return
    end
    self.data = ret.data.list
  end
  lastReqUin = AccountManager:getUin()
  lastGetTime = os.time()
  convertTokenMallMgr:OnReqCfgCallBack(self.data)
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.TreasureActivity_GetNoticeModeExchange, self.data)
end

if not _G.ConvertTokenMallCfg then
  _G.ConvertTokenMallCfg = ClassList.ConvertTokenMallCfg.instance()
  _G.ConvertTokenMallCfg:InitParam()
end
