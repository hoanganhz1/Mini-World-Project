activity_home_patDataMgr = Class("activity_home_patDataMgr")
local instance

function activity_home_patDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.activity_home_patDataMgr.instance()
  end
  return instance
end

function activity_home_patDataMgr:Init()
end

function activity_home_patDataMgr:InitSignData(msg)
  local signList = self:GetSignInList()
  for i, v in ipairs(msg.signRecord) do
    signList[i].sign_flag = v ~= 0 and 1 or 0
  end
  self.signInList = signList
  if msg.signCount then
    self:SetCardNum(msg.signCount)
  end
end

function activity_home_patDataMgr:setMapRecommendConf(conf)
  self.mapRecommendConf = conf
end

function activity_home_patDataMgr:GetMapRecommendConf()
  return self.mapRecommendConf
end

function activity_home_patDataMgr:SetMaxNum(num)
  self.maxNum = num
end

function activity_home_patDataMgr:GetMaxNum()
  return self.maxNum or 0
end

function activity_home_patDataMgr:GetCardNum()
  return self.cardNum or 0
end

function activity_home_patDataMgr:SetCardNum(data)
  self.cardNum = data
end

function activity_home_patDataMgr:GetSignCost()
  return self.costTable
end

function activity_home_patDataMgr:SetSignCost(costTable)
  self.costTable = costTable
end

function activity_home_patDataMgr:GetSignInList()
  if not self.signInList then
    self.signInList = {
      {sign_flag = 0},
      {sign_flag = 0},
      {sign_flag = 0},
      {sign_flag = 0},
      {sign_flag = 0},
      {sign_flag = 0},
      {sign_flag = 0}
    }
  end
  return self.signInList
end

function activity_home_patDataMgr:GetBottom_maps()
  return self.bottom_maps
end

function activity_home_patDataMgr:RefreshWeeksign(week_sign)
  local signList = self:GetSignInList()
  for i, v in ipairs(week_sign) do
    signList[i].sign_flag = v
  end
end

function activity_home_patDataMgr:SetConfig(config)
  self.daily_sign = config.sign_info
  self:setMapRecommendConf(config.sign_mapRecom)
end

function activity_home_patDataMgr:SetOldConfig(oldConfig)
  self.old_daily_sign = oldConfig
end

function activity_home_patDataMgr:setConfigDataByIndex(useIndex)
  local useConfig = self.daily_sign
  if not useConfig then
    return
  end
  local config
  for i, v in pairs(useConfig) do
    print("v.id is", v.id)
    if tonumber(v.id) == tonumber(useIndex) then
      config = v
    end
  end
  if not config then
    print("not have config")
    return false
  end
  local signList = activity_home_patDataMgr:GetSignInList()
  for i, v in ipairs(signList) do
    local sign_award = config.sign_award_show[i]
    for awardKey, awardInfo in pairs(sign_award) do
      v[awardKey] = awardInfo
    end
  end
  for i, v in pairs(config.sign_award[7]) do
    signList[7][i] = v
  end
  self:SetMaxNum(config.max_add_sign)
  self:SetSignCost(deep_copy_table(config.reSign_cost))
  self.timeInterval = {
    starTime = config.start_time,
    endTime = config.end_time
  }
  if tonumber(config.max_add_sign) and tonumber(config.max_add_sign) > 6 then
    config.max_add_sign = 6
  end
  self:SetMaxNum(config.max_add_sign)
  if config.version_min then
    local version_min_ = GetClientInfo():clientVersionFromStr(config.version_min)
    local version_now_ = GetClientInfo():clientVersion()
    if version_min_ > version_now_ then
      print("check apid min limt")
      return false
    end
  end
  if config.version_max then
    local version_max_ = GetClientInfo():clientVersionFromStr(config.version_max)
    local version_now_ = GetClientInfo():clientVersion()
    if version_max_ < version_now_ then
      print("check apid max limt")
      return false
    end
  end
  return true
end

function activity_home_patDataMgr:getRedTagShow()
  if activity_home_patService:getMsgComplete() then
    local iWeekDay = os.date("*t", GetInst("activity_home_patDataMgr"):getServerTime()).wday - 1
    if iWeekDay == 0 then
      iWeekDay = 7
    end
    for i = 1, iWeekDay do
      local signList = self:GetSignInList()
      local listData = signList[i]
      if listData.sign_flag ~= 1 then
        print("not ok info is", i)
        return true
      end
    end
  end
  return false
end

function activity_home_patDataMgr:getServerTime()
  return self.ServerTime or getServerTime()
end

function activity_home_patDataMgr:setServerTime(serverTime)
  self.ServerTime = serverTime
end

function activity_home_patDataMgr:GetTimeIntervalStr()
  local iWeekDay = os.date("*t", self:getServerTime()).wday - 2
  if iWeekDay == -1 then
    iWeekDay = 6
  end
  local beginDay = TimerApi.getLocalTime("%Y.%m.%d", self:getServerTime() - iWeekDay * 86400)
  local endDay = TimerApi.getLocalTime("%Y.%m.%d", self:getServerTime() + (6 - iWeekDay) * 86400)
  return string.format("%s-%s", beginDay, endDay)
end

function activity_home_patDataMgr:SetMaps(maps)
  local mapTable = {}
  for i, v in pairs(maps) do
    if v.map_type then
      table.insert(mapTable, v.map_type)
    end
  end
  self.maps = mapTable
end

function activity_home_patDataMgr:GetMaps()
  return self.maps
end

if not _G.activity_home_patDataMgr then
  _G.activity_home_patDataMgr = activity_home_patDataMgr:GetInst()
end
