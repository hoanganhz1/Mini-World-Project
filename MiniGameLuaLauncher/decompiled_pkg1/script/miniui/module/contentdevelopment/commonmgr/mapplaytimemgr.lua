local MapPlayTimeMgr = ClassEx("MapPlayTimeMgr")
local instance

function MapPlayTimeMgr:GetInst()
  if instance == nil then
    instance = ClassList.MapPlayTimeMgr.instance()
  end
  return instance
end

function MapPlayTimeMgr:Init()
  self.cache = {}
  self.def_detailKeys = {
    single = true,
    mutHost = true,
    mutClient = true
  }
  self.localTimeMode = false
end

function MapPlayTimeMgr:GetCurTime()
  return getServerTime() or os.time()
end

function MapPlayTimeMgr:GetDayZero()
  local now = self:GetCurTime()
  local t = os.date("*t", now)
  local taday0dian = os.time({
    year = t.year,
    month = t.month,
    day = t.day,
    hour = 0,
    min = 0,
    sec = 0
  })
  return taday0dian
end

function MapPlayTimeMgr:_In_InitCache()
  local uin = AccountManager:getUin()
  if not self.cache or self.cache.uin ~= uin then
    self.cache = {}
    self.cache.uin = uin
    self.cache.data = {}
    local cacheStr = getkv("MapPlayTime", "GMPT_RD") or ""
    self.cache.data = safe_string2table(cacheStr) or {}
    local taday0dian = self:GetDayZero()
    local data = self.cache.data
    for key, record in pairs(data) do
      if "number" ~= type(key) then
        data[key] = nil
      else
        if "table" ~= type(record.day) then
          record.day = {}
        end
        for zero, _ in pairs(record.day) do
          if "number" ~= type(zero) or taday0dian > zero + 2592000 then
            record.day[zero] = nil
          end
        end
        if not next(record.day) then
          data[key] = nil
        end
      end
    end
  end
  return self.cache.data
end

function MapPlayTimeMgr:TestFunc_ForwardTime(time)
  time = time or 86400
  local data = self:_In_InitCache()
  for _, mapRecord in pairs(data) do
    local temp = {}
    for dayZero, dayRecord in pairs(mapRecord.day) do
      for detailKey, value in pairs(self.def_detailKeys) do
        if value and dayRecord[detailKey] and dayRecord[detailKey].detail then
          for _, once in ipairs(dayRecord[detailKey].detail) do
            if once.tk then
              once.tk = once.tk - time
            end
          end
        end
      end
      temp[dayZero - time] = dayRecord
    end
    mapRecord.day = temp
  end
  self:_In_SaveCache()
end

function MapPlayTimeMgr:_In_SaveCache()
  if self.cache and self.cache.uin then
    local str = table_tostring(self.cache.data or {})
    setkv("MapPlayTime", str, "GMPT_RD", self.cache.uin)
  end
end

function MapPlayTimeMgr:_In_GetRecord(owid, notCreate)
  local cache = self:_In_InitCache()
  if "table" ~= type(cache[owid]) then
    cache[owid] = nil
  end
  if not notCreate then
    cache[owid] = cache[owid] or {}
  end
  if cache[owid] then
    local data = cache[owid]
    if "number" ~= type(data.total) then
      data.total = 0
    end
    for key, value in pairs(self.def_detailKeys) do
      if "number" ~= type(data[key]) then
        data[key] = 0
      end
    end
    if "table" ~= type(data.day) then
      data.day = {}
    end
  end
  return cache[owid]
end

function MapPlayTimeMgr:_In_GetDayRecord(record, zero, notCreate)
  zero = zero or self:GetDayZero()
  if "table" ~= type(record.day[zero]) then
    record.day[zero] = nil
  end
  if not notCreate then
    record.day[zero] = record.day[zero] or {}
  end
  if record.day[zero] then
    local dayRecord = record.day[zero]
    if "number" ~= type(dayRecord.total) then
      dayRecord.total = 0
    end
    if "number" ~= type(dayRecord.max) then
      dayRecord.max = 0
    end
    for key, value in pairs(self.def_detailKeys) do
      if "table" ~= type(dayRecord[key]) then
        dayRecord[key] = {}
      end
      local typeRecord = dayRecord[key]
      if "number" ~= type(typeRecord.total) then
        typeRecord.total = 0
      end
      if "table" ~= type(typeRecord.detail) then
        typeRecord.detail = {}
      end
      for key, value in pairs(typeRecord.detail) do
        local rm = true
        if "table" == type(value) and "number" == type(value.tk) and "number" == type(value.time) then
          rm = false
        end
        if rm then
          typeRecord.detail[key] = nil
        end
      end
    end
  end
  return record.day[zero]
end

function MapPlayTimeMgr:_In_ToNum(value)
  return tonumber(value) or 0
end

function MapPlayTimeMgr:AddTime(owid, statusType, time)
  owid = self:_In_ToNum(owid)
  time = self:_In_ToNum(time)
  if owid <= 0 then
    return
  end
  if not (time and 0 < time) or not (time < 86400) then
    return
  end
  if not self.def_detailKeys[statusType] then
    return
  end
  local record = self:_In_GetRecord(owid)
  record.total = record.total + time
  record[statusType] = record[statusType] + time
  local dayRecord = self:_In_GetDayRecord(record)
  dayRecord.total = dayRecord.total + time
  dayRecord.max = math.max(dayRecord.total, time)
  local typeRecord = dayRecord[statusType]
  typeRecord.total = typeRecord.total + time
  table.insert(typeRecord.detail, {
    tk = self:GetCurTime(),
    time = time
  })
  self:_In_SaveCache()
end

function MapPlayTimeMgr:GetLastPlayMap(owids, preMinDay, preMaxDay, recordTypes, minTime)
  local lastPlayRecord = {
    owid = 0,
    recordTime = 0,
    playTime = 0
  }
  preMinDay = tonumber(preMinDay)
  preMaxDay = tonumber(preMaxDay)
  if not preMinDay or not preMaxDay then
  elseif preMinDay > preMaxDay then
  else
    owids = owids or {}
    if not next(owids) then
    else
      minTime = self:_In_ToNum(minTime)
      recordTypes = recordTypes or {}
      if true then
        if not next(recordTypes) then
          else
            if true then
              else
                local temp = recordTypes
                recordTypes = {}
                for key, value in pairs(temp) do
                  recordTypes[value] = true
                end
              end
              local preMinZero = self:GetDayZero() - preMinDay * 86400
              local preMaxZero = self:GetDayZero() - preMaxDay * 86400
              for _, owid in ipairs(owids) do
                while true do
                  local record = self:_In_GetRecord(owid, true)
                  if not record then
                    break
                  end
                  local daysRecord = record.day or {}
                  for zero, dayRecord in pairs(daysRecord) do
                    if zero >= preMaxZero and zero <= preMinZero then
                      local typeRecords = {}
                      local max = dayRecord.max
                      if 0 < max and minTime <= max then
                        for key, value in pairs(self.def_detailKeys) do
                          if recordTypes[key] then
                            table.insert(typeRecords, dayRecord[key])
                          end
                        end
                      end
                      for _, typeRecord in ipairs(typeRecords) do
                        for key, value in pairs(typeRecord.detail or {}) do
                          local recordTime = self:_In_ToNum(value.tk)
                          local playTime = self:_In_ToNum(value.time)
                          if 0 < playTime and minTime <= playTime and recordTime > lastPlayRecord.recordTime then
                            lastPlayRecord.recordTime = recordTime
                            lastPlayRecord.playTime = playTime
                            lastPlayRecord.owid = owid
                          end
                        end
                      end
                    end
                  end
                  break
                end
              end
            else
            end
          end
    end
  end
  else
  end
  if lastPlayRecord.owid > 0 then
    return lastPlayRecord
  else
    return nil
  end
end
