local dailyPageLuckySquareNodeModel = Class("dailyPageLuckySquareNodeModel", ClassList.activityMainPageNodeModel)
local instance

function dailyPageLuckySquareNodeModel:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageLuckySquareNodeModel.instance()
  end
  return instance
end

function dailyPageLuckySquareNodeModel:OnInit()
  self.data = {}
end

function dailyPageLuckySquareNodeModel:OnUpdateData(data, extra)
  local LuckySquareAdvertPos = self:GetAdvertPos()
  self.data = data
  self.data.max_energy = ns_luck_square_config.max_energy or 3
  self.data.max_watch_ad_times = ns_luck_square_config.max_watch_ad_times or 0
  self.data.energy_flush_time = ns_luck_square_config.energy_flush_time or 0
  if extra then
    self.data.layer = extra.layer or 0
    self.data.last_flush_energy_time = extra.last_flush_energy_time or 0
  end
  if IsAdUseNewLogic(LuckySquareAdvertPos) then
    self.data.curWatchADType, self.data.id = GetInst("AdService"):GetAdTypeByAdId(LuckySquareAdvertPos)
  else
    self.data.curWatchADType, self.data.id = t_ad_data.getWatchADIDAndType(LuckySquareAdvertPos)
  end
  statisticsGameEventNew(1300, self.data.id or "", LuckySquareAdvertPos, "", "", "", GetCurrentCSRoomId())
end

function dailyPageLuckySquareNodeModel:IsInGame()
  return self.data.layer and self.data.layer > 0
end

function dailyPageLuckySquareNodeModel:SetDefine(define)
  self.define = define
end

function dailyPageLuckySquareNodeModel:GetAdvertPos()
  return 32
end

function dailyPageLuckySquareNodeModel:GetCurEnergy()
  return self.data.energy
end

function dailyPageLuckySquareNodeModel:SetCurEnergy(energy)
  self.data.energy = energy
end

function dailyPageLuckySquareNodeModel:GetMaxEnergy()
  return self.data.max_energy
end

function dailyPageLuckySquareNodeModel:SetLastFlushTime(time)
  self.data.last_flush_energy_time = time
end

function dailyPageLuckySquareNodeModel:SetLayer(layer)
  self.data.layer = layer
end

function dailyPageLuckySquareNodeModel:GetData()
  return self.data
end

function dailyPageLuckySquareNodeModel:GetActivityStatus()
  local E_PlayerStatus = self.define.E_ActivityStatus
  local status = E_PlayerStatus.NotOpen
  if ns_luck_square_config.activity and next(ns_luck_square_config.activity) then
    local sortActivity = {}
    for _, value in pairs(ns_luck_square_config.activity) do
      table.insert(sortActivity, value)
    end
    table.sort(sortActivity, function(a, b)
      return a.start_time < b.start_time
    end)
    local count = #sortActivity or 0
    for index, value in ipairs(sortActivity) do
      local start_time = value.start_time
      local end_time = value.end_time
      if start_time and end_time and start_time <= AccountManager:getSvrTime() and end_time >= AccountManager:getSvrTime() then
        status = E_PlayerStatus.Open
      elseif end_time < AccountManager:getSvrTime() and index == count then
        status = E_PlayerStatus.Over
      end
    end
  end
  return status
end

function dailyPageLuckySquareNodeModel:GetCurrent()
  if ns_luck_square_config.activity and next(ns_luck_square_config.activity) then
    for key, value in pairs(ns_luck_square_config.activity) do
      local start_time = value.start_time
      local end_time = value.end_time
      if start_time and end_time and start_time <= AccountManager:getSvrTime() and end_time >= AccountManager:getSvrTime() then
        return value
      end
    end
  end
  return nil
end

function dailyPageLuckySquareNodeModel:GetLast()
  if ns_luck_square_config.activity and next(ns_luck_square_config.activity) then
    local sortActivity = {}
    for _, value in pairs(ns_luck_square_config.activity) do
      table.insert(sortActivity, value)
    end
    table.sort(sortActivity, function(a, b)
      return a.start_time < b.start_time
    end)
    local count = #sortActivity or 0
    if 0 < count then
      for index, value in ipairs(sortActivity) do
        local end_time = value.end_time
        if end_time and end_time < AccountManager:getSvrTime() then
          if index == count then
            return value
          else
            return sortActivity[index - 1]
          end
        end
      end
    end
  end
  return nil
end

function dailyPageLuckySquareNodeModel:GetBackgroundUrl(config)
  local lang = get_game_lang()
  local pictureUrl = ""
  if type(config.url) == "table" then
    pictureUrl = config.url[lang]
  elseif type(config.url) == "string" then
    pictureUrl = config.url
  end
  return pictureUrl
end

function dailyPageLuckySquareNodeModel:UpdateEnergyRecover()
  if not self.data or self.data.last_flush_energy_time <= 0 then
    return
  end
  local offsetTime = self.data.last_flush_energy_time - AccountManager:getSvrTime()
  if 0 < offsetTime then
    local hour = math.floor(offsetTime / 3600)
    local remain = offsetTime - hour * 3600
    local minute = math.floor(remain / 60)
    local seconds = remain - minute * 60
    if 0 <= minute and minute < 10 then
      minute = "0" .. minute
    end
    if 0 <= seconds and seconds < 10 then
      seconds = "0" .. seconds
    end
    local text = minute .. ":" .. seconds
    self.data.energyRecoverTime = minute .. ":" .. seconds .. GetS(70660)
  else
    self.data.energyRecoverTime = "00:00" .. GetS(70660)
    self.data.energy = math.min(self.data.energy + 1, self.data.max_energy)
    if self.data.energy == self.data.max_energy then
      self.data.last_flush_energy_time = 0
    else
      self.data.last_flush_energy_time = self.data.energy_flush_time + AccountManager:getSvrTime()
    end
  end
end

function dailyPageLuckySquareNodeModel:GetEnergyRecoverTime()
  return self.data.energyRecoverTime
end

function dailyPageLuckySquareNodeModel:UpdateActivityTime()
  if not ns_luck_square_config.activity_date_switch or ns_luck_square_config.activity_date_switch ~= 1 then
    self.data.activityTime = ""
    return
  end
  local E_PlayerStatus = self.define.E_ActivityStatus
  local status = self:GetActivityStatus()
  local leftTimeText = ""
  if status == E_PlayerStatus.NotOpen then
    leftTimeText = GetS(70791)
  elseif status == E_PlayerStatus.Open then
    local curActivity = self:GetCurrent()
    if curActivity then
      local end_time = curActivity.end_time
      local leftTime = end_time - AccountManager:getSvrTime()
      if 86400 < leftTime then
        local day = math.floor(leftTime / 86400)
        leftTimeText = GetS(70799) .. GetS(70792, day)
      elseif leftTime < 86400 and 3600 < leftTime then
        local hour = math.floor(leftTime / 3600)
        leftTimeText = GetS(70799) .. GetS(70793, hour)
      elseif leftTime < 3600 and 60 < leftTime then
        local minute = math.floor(leftTime / 60)
        leftTimeText = GetS(70799) .. GetS(70794, minute)
      else
        leftTimeText = GetS(70799) .. GetS(70795, leftTime)
      end
    end
  elseif status == E_PlayerStatus.Over then
    leftTimeText = GetS(70796)
  end
  self.data.activityTime = leftTimeText
end

function dailyPageLuckySquareNodeModel:GetActivityTime()
  return self.data.activityTime
end

function dailyPageLuckySquareNodeModel:IsMaxWatchTime()
  return self.data.watch_ad_times >= self.data.max_watch_ad_times
end

function dailyPageLuckySquareNodeModel:GetRemainWatchTime()
  return self.data.max_watch_ad_times - self.data.watch_ad_times
end

function dailyPageLuckySquareNodeModel:IsAdvertLoaded()
  local LuckySquareAdvertPos = self:GetAdvertPos()
  local isLoaded
  if IsAdUseNewLogic(LuckySquareAdvertPos) then
    isLoaded = ad_data_new.getAdLoadStatus(LuckySquareAdvertPos)
  else
    isLoaded = t_ad_data.getAdLoadStatus(LuckySquareAdvertPos)
  end
  return isLoaded
end

function dailyPageLuckySquareNodeModel:CreateDefineData()
  local define = {
    E_PlayerStatus = {NotInGame = 0, InGame = 1},
    E_ActivityStatus = {
      NotOpen = 0,
      Open = 1,
      Over = 2
    }
  }
  return define
end
