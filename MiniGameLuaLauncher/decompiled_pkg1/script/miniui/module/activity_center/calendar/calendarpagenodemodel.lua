local CalendarPageNodeModel = Class("CalendarPageNodeModel", ClassList.activityMainPageNodeModel)
local instance

function CalendarPageNodeModel:GetInst()
  if instance == nil then
    instance = ClassList.CalendarPageNodeModel.instance()
  end
  return instance
end

function CalendarPageNodeModel:CreateDefineData()
  local define = {}
  define.showCalendarInfo = self:FilterShowBtn()
  return define
end

function CalendarPageNodeModel:FilterShowBtn()
  local config = ConfigLoaderMgr:GetConfig(DynamicConfigName.activity_center_json)
  if not config then
    return {}
  end
  local calendar = config.calendar
  local calendarCard = config.card
  local calendarLangs
  local adapterCalendar = {}
  local showCalendar = {}
  local shitLangId = 0
  for i, v in ipairs(calendar) do
    if self:CheckCfg(v) and v.id and shitLangId < v.id and v.card_id and v.card_id.list and next(v.card_id.list) then
      shitLangId = v.id
      calendarLangs = nil
      calendarLangs = v.card_id.list
    end
  end
  
  local function isInCalendar(id)
    if not calendarLangs then
      return false
    end
    for k, cardid in pairs(calendarLangs) do
      if tonumber(cardid) == id then
        return true
      end
    end
    return false
  end
  
  local function reverseTable(data)
    local temp = {}
    for i = i, #data do
      local key = #data + 1 - i
      temp[i] = data[key]
    end
    return temp
  end
  
  local function getSame(time, param)
    local same = {}
    for k, item in pairs(param) do
      if time == item.start_time then
        table.insert(same, k)
      end
    end
    return same
  end
  
  local function removeByCardId(data, cardId)
    if data and next(data) then
      for k, item in pairs(data) do
        if cardId == item.id then
          table.remove(data, k)
        end
      end
    end
  end
  
  for k, cardItem in pairs(calendarCard) do
    if cardItem and isInCalendar(cardItem.id) and self:CheckTime(cardItem) then
      table.insert(adapterCalendar, cardItem)
    end
  end
  table.sort(adapterCalendar, function(a, b)
    if a.start_time == b.start_time then
      return a.id > b.id
    else
      return a.start_time > b.start_time
    end
  end)
  for i = #adapterCalendar, 1, -1 do
    if adapterCalendar[i] and next(adapterCalendar[i]) then
      local temp = {}
      local same = getSame(adapterCalendar[i].start_time, adapterCalendar)
      if next(same) and 1 < #same then
        for k = #same, 1, -1 do
          local sameIndex = same[k]
          table.insert(temp, adapterCalendar[sameIndex])
          removeByCardId(adapterCalendar, adapterCalendar[sameIndex].id)
        end
        table.insert(showCalendar, temp)
      else
        table.insert(showCalendar, adapterCalendar[i])
        table.remove(adapterCalendar, i)
      end
    end
  end
  return showCalendar
end

function CalendarPageNodeModel:CheckLangCalendar(cfg)
  MiniLog("check cfg is", table2json(cfg))
  if cfg.langs and cfg.langs.list then
    local gameLang = tostring(get_game_lang())
    for k, langId in pairs(cfg.langs.list) do
      if langId == gameLang then
        return true
      end
    end
  else
    return true
  end
  return false
end

function CalendarPageNodeModel:CheckTime(cfg)
  local startTime = cfg.start_time
  local endTime = cfg.finish_time
  local currentTime = getServerNow()
  local minTime = currentTime - 1209600
  local maxTime = currentTime + 1209600
  return startTime >= minTime and startTime <= maxTime
end

function CalendarPageNodeModel:CheckCfg(cfg)
  MiniLog("check cfg is", table2json(cfg))
  if not GetInst("RecommendPageNodeModel"):CheckLang(cfg) then
    MiniLog("CheckCfg false")
    return false
  end
  if not GetInst("RecommendPageNodeModel"):CheckVersion(cfg) then
    MiniLog("CheckVersion false")
    return false
  end
  if not GetInst("RecommendPageNodeModel"):CheckApiids(cfg) then
    MiniLog("Check apiids false")
    return false
  end
  if not GetInst("RecommendPageNodeModel"):CheckCountry(cfg) then
    MiniLog("Check country false")
    return false
  end
  if not GetInst("RecommendPageNodeModel"):CheckRegDay(cfg) then
    MiniLog("check reg day false")
    return false
  end
  return true
end
