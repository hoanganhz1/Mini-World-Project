local DiscountMallDataManager = ClassEx("DiscountMallDataManager")
local instance

function DiscountMallDataManager:GetInst()
  if instance == nil then
    instance = ClassList.DiscountMallDataManager.instance()
    instance:Init()
  end
  return instance
end

function DiscountMallDataManager:Init()
  self.discoutMallData = {}
  self.discountConfig = {}
  self.misraShopType = 5
end

function DiscountMallDataManager:setDiscountMallDatas(data)
  for index, value in ipairs(data) do
    self.discoutMallData[value.msl_data.shop_id] = value
  end
end

function DiscountMallDataManager:setDiscountMallData(data)
  self.discoutMallData[data.msl_data.shop_id] = data
end

function DiscountMallDataManager:getDiscountMallData(id)
  id = id or self:getMisraDiscountShopId()
  return self.discoutMallData[id] or {}
end

function DiscountMallDataManager:clearDiscountMallData(id)
  id = id or self:getMisraDiscountShopId()
  if id then
    self.discoutMallData[id] = nil
  end
end

function DiscountMallDataManager:setConfig(config)
  for key, value in pairs(config) do
    local goods = {}
    for k, v in pairs(value.discount_goods) do
      goods[v.goods_id] = v
    end
    value.discount_goods = goods
  end
  self.discountConfig = config
end

function DiscountMallDataManager:getConfig()
  return self.discountConfig
end

function DiscountMallDataManager:getDiscountConfigByShopType(shopType)
  local config = self:getConfig()
  if config and next(config) then
    for key, value in pairs(config) do
      if value.shop_type == shopType then
        local checkCondtion = self:CheckCondition(value)
        if checkCondtion then
          return value
        end
      end
    end
  end
end

function DiscountMallDataManager:CheckCondition(data)
  local isWhite = false
  if data.status == 1 then
    for key, value in pairs(data.white_list) do
      local uin = AccountManager:getUin()
      if uin == value then
        isWhite = true
        break
      end
    end
    if not isWhite then
      return false
    end
  end
  if not isWhite and data.status ~= 3 then
    return false
  end
  local condition = data.conditions
  if not condition then
    return true
  end
  local checkversion = self:CheckVersion(condition.version)
  if not checkversion then
    return false
  end
  if not isWhite then
    local checkTime = self:CheckTimeStamp(condition.local_time_switch, condition.start_timestamp, condition.end_timestamp)
    if not checkTime then
      return false
    end
  end
  local isZoneSet, isCountrySet = false
  if condition.zone_array and next(condition.zone_array) then
    isZoneSet = true
  end
  if condition.country_array and next(condition.country_array) then
    isCountrySet = true
  end
  local checkCountry = self:CheckCountry(condition.country_array)
  local checkZone = self:CheckZone(condition.zone_array)
  if isZoneSet and isCountrySet and not checkZone and not checkCountry then
    return false
  end
  if not isZoneSet and isCountrySet and not checkCountry then
    return false
  end
  if isZoneSet and not isCountrySet and not checkZone then
    return false
  end
  local checkChanel = self:CheckChanel(condition.channel_array)
  if not checkChanel then
    return false
  end
  return true
end

function DiscountMallDataManager:CheckVersion(version)
  local curVersion = GetClientInfo():clientVersion()
  if version and next(version) then
    local maxVersion, minVersion
    if version.max then
      maxVersion = GetClientInfo():clientVersionFromStr(version.max)
    end
    if version.min then
      minVersion = GetClientInfo():clientVersionFromStr(version.min)
    end
    if curVersion > maxVersion or curVersion < minVersion then
      return false
    end
  end
  return true
end

function DiscountMallDataManager:CheckTimeStamp(localTime, startTime, endTime)
  if localTime ~= 1 then
    local curTime = getServerTime() or os.time()
    if startTime > curTime or endTime < curTime then
      return false
    end
  else
    local curTime = getServerNow()
    curTime = curTime + GameZoneCsv:getTimeZone(get_game_country()) * 60
    if startTime > curTime or endTime < curTime then
      return false
    end
  end
  return true
end

function DiscountMallDataManager:CheckCountry(countrys)
  if countrys and next(countrys) then
    local countryId = gFunc_getCountry()
    local hitCountry = false
    for key, value in pairs(countrys) do
      if countryId == value then
        hitCountry = true
      end
    end
    return hitCountry
  end
  return true
end

function DiscountMallDataManager:CheckZone(zones)
  if zones and next(zones) then
    local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
    local zoneId = zoneInfo and zoneInfo.Zone or ""
    local hitZone = false
    for key, value in pairs(zones) do
      if zoneId == value then
        hitZone = true
        break
      end
    end
    return hitZone
  end
  return true
end

function DiscountMallDataManager:CheckChanel(chanels)
  if chanels and next(chanels) then
    local apiId = GetClientInfo():GetAppId()
    local hitChanel = false
    for key, value in pairs(chanels) do
      if apiId == value then
        hitChanel = true
      end
    end
    return hitChanel
  end
  return true
end

function DiscountMallDataManager:getMisraDiscountShopId()
  local config = self:getDiscountConfigByShopType(self.misraShopType)
  if config and next(config) then
    return config.id
  end
end

function DiscountMallDataManager:getMisraDiscountMallTime()
  local config = self:getDiscountConfigByShopType(self.misraShopType)
  if config and next(config) then
    return config.conditions.local_time_switch, config.conditions.start_timestamp, config.conditions.end_timestamp
  end
end

function DiscountMallDataManager:getMisraDiscountGoods()
  local config = self:getDiscountConfigByShopType(self.misraShopType)
  if config and next(config) then
    return config.discount_goods
  end
end

function DiscountMallDataManager:getMisraDiscountGoodsByGoodsId(id)
  local config = self:getMisraDiscountGoods()
  if config and next(config) then
    return config[id]
  end
end

function DiscountMallDataManager:getMisraDiscountGroupMax()
  local config = self:getDiscountConfigByShopType(self.misraShopType)
  if config and next(config) then
    return config.property.group_max
  end
end

function DiscountMallDataManager:getMisraDiscountGroupNum()
  local config = self:getDiscountConfigByShopType(self.misraShopType)
  if config and next(config) then
    return config.property.group_num
  end
end

function DiscountMallDataManager:getMisraDiscountGroupConsumeByGroupId(id)
  local config = self:getDiscountConfigByShopType(self.misraShopType)
  if config and next(config) then
    return config.property.group_consume[tostring(id)]
  end
end

function DiscountMallDataManager:getMisraDiscountCondition()
  local config = self:getDiscountConfigByShopType(self.misraShopType)
  if config and next(config) then
    return config.conditions
  end
end

function DiscountMallDataManager:getMisraDiscountCostType()
  local config = self:getDiscountConfigByShopType(self.misraShopType)
  if config and next(config) then
    return config.coin_type
  end
end

function DiscountMallDataManager:getMisraDiscountLuaguage()
  local config = self:getDiscountConfigByShopType(self.misraShopType)
  local lang_code = get_game_lang_code()
  if config and next(config) then
    return config.language[string.lower(lang_code)]
  end
end
