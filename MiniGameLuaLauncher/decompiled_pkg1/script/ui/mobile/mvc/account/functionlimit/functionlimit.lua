FunctionType = {
  RSET_NICKNAME = 1,
  COMMUNITY = 2,
  PL_HOMEPAGE_DYNAMIC = 3,
  PL_HOMEPAGE_COMMENT = 4,
  FRIEND_CHAT_MSG = 5,
  GCHAT_CHAT_MSG = 6,
  INMAP_CHAT_MSG = 7,
  RSET_MAPNAME = 8,
  VOICE_ROOM = 9,
  PAY = 10,
  USE_MINICOIN = 11
}
FuncSvrConfig = {
  change_name = "RSET_NICKNAME",
  community = "COMMUNITY",
  posting = "PL_HOMEPAGE_DYNAMIC",
  comment = "PL_HOMEPAGE_COMMENT",
  chat = "FRIEND_CHAT_MSG",
  g_chat = "GCHAT_CHAT_MSG",
  map_chat = "INMAP_CHAT_MSG",
  change_mapname = "RSET_MAPNAME",
  voice_room = "VOICE_ROOM",
  pay = "PAY",
  use_minicoin = "USE_MINICOIN"
}
FunctionLimitType = {
  PASS = 1,
  DISABLE = 2,
  HINT_AUTO = 3,
  COERCE_AUTO = 4
}
FunctionLimitClass = {
  limtType = {}
}

function FunctionLimitClass:GetFuncLimitType(ftype)
  if self.limtType[ftype] then
    return self.limtType[ftype]
  end
  return FunctionLimitType.PASS
end

function FunctionLimitClass:GetModeFuncLimitType(ftype)
  if AccountSafetyCheck:MiniAutonymCheckState() then
    if self.limtType[ftype] then
      return self.limtType[ftype]
    end
    return FunctionLimitType.PASS
  else
    if self.limtType[ftype] and self.limtType[ftype] ~= 1 then
      return FunctionLimitType.HINT_AUTO
    end
    return FunctionLimitType.PASS
  end
end

function FunctionLimitClass:RestFunctionLimit()
  if not AccountGameModeClass:IsOpenFunctionLimit() then
    return
  end
  if ns_version.func_close and type(ns_version.func_close) == "table" then
    local sCtrConfig = ns_version.func_close
    self.limtType = nil
    self.limtType = {}
    if AccountSafetyCheck:MiniAutonymCheckState() then
      local cfg = sCtrConfig.realname
      if cfg and type(cfg) == "table" then
        for k, v in pairs(cfg) do
          if self:IsIncludeApiid(v) and self:IsIncludeAge(v.agemin, v.agemax) and self:IsIncludeVer(v.vermin, v.vermax) and self:IsIncludeCreateTime(v.statime, v.endtime) and self:IsIncludeCity(v) and v.close and type(v.close) == "table" and v.close[1] then
            for p, q in pairs(FuncSvrConfig) do
              if string.find("," .. v.close[1] .. ",", "," .. p .. ",") then
                self.limtType[FunctionType[q]] = FunctionLimitType.DISABLE
              end
            end
          end
        end
      end
    elseif AccountGameModeClass:GetGameMode() == AccountGameModeEnum.GameType.VISITOR then
      local cfg = sCtrConfig.tourist
      if cfg and type(cfg) == "table" then
        for k, v in pairs(cfg) do
          if self:IsIncludeApiid(v) and self:IsIncludeVer(v.vermin, v.vermax) and self:IsIncludeCreateTime(v.statime, v.endtime) and self:IsIncludeCity(v) and v.close and type(v.close) == "table" and v.close[1] then
            for p, q in pairs(FuncSvrConfig) do
              if string.find("," .. v.close[1] .. ",", "," .. p .. ",") then
                self.limtType[FunctionType[q]] = FunctionLimitType.DISABLE
              end
            end
          end
        end
      end
    else
      local cfg = sCtrConfig.tourist_no
      if cfg and type(cfg) == "table" then
        for k, v in pairs(cfg) do
          if self:IsIncludeApiid(v) and self:IsIncludeVer(v.vermin, v.vermax) and self:IsIncludeCreateTime(v.statime, v.endtime) and self:IsIncludeCity(v) and v.close and type(v.close) == "table" and v.close[1] then
            for p, q in pairs(FuncSvrConfig) do
              if string.find("," .. v.close[1] .. ",", "," .. p .. ",") then
                self.limtType[FunctionType[q]] = FunctionLimitType.DISABLE
              end
            end
          end
        end
      end
    end
    local cfg = sCtrConfig.close
    if cfg and type(cfg) == "table" then
      for k, v in pairs(cfg) do
        if self:IsIncludeApiid(v) and self:IsIncludeVer(v.vermin, v.vermax) and self:IsIncludeCreateTime(v.statime, v.endtime) and self:IsIncludeCity(v) and v.close and type(v.close) == "table" and v.close[1] then
          for p, q in pairs(FuncSvrConfig) do
            if string.find("," .. v.close[1] .. ",", "," .. p .. ",") then
              self.limtType[FunctionType[q]] = FunctionLimitType.DISABLE
            end
          end
        end
      end
    end
    return
  end
end

function FunctionLimitClass:IsIncludeApiid(cfg)
  if not cfg then
    return false
  end
  local appid = "," .. GetClientInfo():GetAppId() .. ","
  if cfg.apiids then
    if cfg.apiids == "*" then
      return true
    end
    local ret = string.find(string.lower("," .. cfg.apiids .. ","), string.lower(appid))
    if ret then
      return true
    else
      return false
    end
  elseif cfg.apiids_no then
    if cfg.apiids_no == "*" then
      return false
    end
    local ret = string.find(string.lower("," .. cfg.apiids_no .. ","), string.lower(appid))
    if ret then
      return false
    else
      return true
    end
  end
  return true
end

function FunctionLimitClass:IsIncludeCity(cfg)
  if not cfg then
    return false
  end
  local city = "," .. GetAccountCity() .. ","
  if cfg.city then
    if cfg.city == "*" then
      return true
    end
    local ret = string.find(string.lower("," .. cfg.city .. ","), string.lower(city))
    if ret then
      return true
    else
      return false
    end
  elseif cfg.no_city then
    if cfg.no_city == "*" then
      return false
    end
    local ret = string.find(string.lower("," .. cfg.no_city .. ","), string.lower(city))
    if ret then
      return false
    else
      return true
    end
  elseif cfg.city_no then
    if cfg.city_no == "*" then
      return false
    end
    local ret = string.find(string.lower("," .. cfg.city_no .. ","), string.lower(city))
    if ret then
      return false
    else
      return true
    end
  elseif cfg.ex_city then
    if cfg.ex_city == "*" then
      return false
    end
    local ret = string.find(string.lower("," .. cfg.ex_city .. ","), string.lower(city))
    if ret then
      return false
    else
      return true
    end
  end
  return true
end

function FunctionLimitClass:IsIncludeAge(ageMin, ageMax)
  local idcardInfo = AccountManager:idcard_info()
  local age = idcardInfo and idcardInfo.age or 0
  if ageMin and ageMin > age then
    return false
  end
  if ageMax and ageMax < age then
    return false
  end
  return true
end

function FunctionLimitClass:IsIncludeVer(versionMin, versionMax)
  if versionMin then
    local versionMin_ = GetClientInfo():clientVersionFromStr(versionMin)
    local versionNow_ = GetClientInfo():GetClientVersion()
    if versionMin_ > versionNow_ then
      return false
    end
  end
  if versionMax then
    local versionMax_ = GetClientInfo():clientVersionFromStr(versionMax)
    local versionNow_ = GetClientInfo():GetClientVersion()
    if versionMax_ < versionNow_ then
      return false
    end
  end
  return true
end

function FunctionLimitClass:IsIncludeCreateTime(sTiem, eTime)
  local sTiemS = YMDToTimestamp1(sTiem) or 0
  local eTimeS = YMDToTimestamp1(eTime) or 0
  if eTimeS <= 0 then
    eTimeS = getServerNow()
  end
  local createTime = GetAccountCreateTime()
  if sTiemS < createTime and eTimeS > createTime then
    return true
  end
  return false
end

function GetAccountCreateTime()
  local createTime = AccountManager.account and AccountManager.account.Account and AccountManager.account.Account.AccountCreateTime or 0
  local uin = AccountManager:getUin()
  if uin == 1 or createTime == 0 then
    createTime = AccountManager:getSvrTime() or os.time()
  end
  return createTime
end
