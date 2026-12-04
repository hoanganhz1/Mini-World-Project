local ActivityMoneyGodManager = Class("ActivityMoneyGodManager")
local instance

function ActivityMoneyGodManager:GetInst()
  if instance == nil then
    instance = ClassList.ActivityMoneyGodManager.instance()
  end
  return instance
end

function ActivityMoneyGodManager:Init()
  self.m_config = nil
  self.m_msg = nil
  SandboxLua.eventDispatcher:CreateEvent(nil, "ITEM_ADD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ITEM_ADD", function(context)
    local param = context:GetParamData()
    if CurWorld and self.m_config then
      local giftId = GetInst("ActivityMoneyGodManager"):getGiftId()
      local mapId = tostring(CurWorld:getOWID())
      local mid = GetInst("ActivityMoneyGodManager"):getMapId()
      if tostring(param.itemId) == giftId and mapId == tostring(mid) then
        GetInst("ActivityMoneyGodService"):ReqNotifGetCond()
      end
    end
  end)
end

function ActivityMoneyGodManager:InitUI()
end

function ActivityMoneyGodManager:InitMissionConfg(config_parse)
  if not config_parse or not config_parse[13] then
    return
  end
  if self:IsEnd() then
    return
  end
  self.config_parse = config_parse[13]
  print("MiNiMusicFestivalDataMgr:ResConfig ", self.config_parse)
  if self.config_parse and self.config_parse.taskList then
    local config = self.config_parse.taskList[3]
    self.m_config = config
    self.versionMin = self.config_parse.versionMin
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      self.schedulerKey = nil
    end
    if self.m_config then
      local now = getServerTime()
      local tabTimes = self:getTabTime()
      local versionMin = GetInst("ActivityMoneyGodManager"):getVersionMin()
      local int_curversion = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
      local int_versionMin = GetClientInfo():clientVersionFromStr(versionMin)
      if int_curversion < int_versionMin then
        return
      end
      if tabTimes and tabTimes[3] and tabTimes[3].endTime and tabTimes[1] and tabTimes[1].startTime then
        local startTime = tabTimes[1].startTime
        local endTime = tabTimes[3].endTime
        local startTimeT = self:convertTimeToStamp(startTime)
        local endTimeT = self:convertTimeToStamp(endTime)
        self.MiniLobbyFrameCenterMoneyGodBtn = getglobal("MiniLobbyFrameCenterMoneyGodBtn")
        self.MiniLobbyFrameCenterMoneyGodBtnText = getglobal("MiniLobbyFrameCenterMoneyGodBtnText")
        self.MiniLobbyFrameCenterMoneyGodBtnBkg = getglobal("MiniLobbyFrameCenterMoneyGodBtnBkg")
        if now >= startTimeT and now <= endTimeT and self.MiniLobbyFrameCenterMoneyGodBtn then
          self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
            self:UpdateTime()
          end, 1, nil, 0, false)
        end
      end
    end
  end
end

function ActivityMoneyGodManager:UpdateTime()
  self:UpdateLobbyBtnTimeShow()
end

function ActivityMoneyGodManager:SecondsToTime(ts)
  local seconds = math.mod(ts, 60)
  local min = math.floor(ts / 60)
  local hour = math.floor(min / 60)
  local day = math.floor(hour / 24)
  local str = ""
  local s = 0
  local m = 0
  local h = 0
  local d = 0
  if 0 < tonumber(seconds) and 60 > tonumber(seconds) then
    s = seconds
  end
  if 0 < tonumber(min - hour * 60) and 60 > tonumber(min - hour * 60) then
    m = min - hour * 60
  end
  if 0 < tonumber(hour - day * 24) and 24 > tonumber(hour - day * 60) then
    h = hour - day * 24
  end
  if 0 < tonumber(day) then
    d = day
  end
  return d, h, m, s
end

function ActivityMoneyGodManager:UpdateLobbyBtnTimeShow()
  if not self.m_config then
    return
  end
  local now = getServerTime()
  local tabTimes = self:getTabTime()
  if tabTimes and 0 < #tabTimes and tabTimes[1] and tabTimes[2] and tabTimes[3] then
    local bstartTime = tabTimes[1].startTime
    local bendTime = tabTimes[3].startTime
    local tstartTime = tabTimes[1].startTime
    local tendTime = tabTimes[2].startTime
    local bstartTimeT = self:convertTimeToStamp(bstartTime)
    local bendTimeT = self:convertTimeToStamp(bendTime)
    local tstartTimeT = self:convertTimeToStamp(tstartTime)
    local tendTimeT = self:convertTimeToStamp(tendTime)
    if now >= bstartTimeT and now <= bendTimeT then
      if not self.MiniLobbyFrameCenterMoneyGodBtn:IsShown() then
        self.MiniLobbyFrameCenterMoneyGodBtn:Show()
      end
    else
      if self.MiniLobbyFrameCenterMoneyGodBtn:IsShown() then
        self.MiniLobbyFrameCenterMoneyGodBtn:Hide()
      end
      if self.schedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
        self.schedulerKey = nil
      end
    end
    if now >= tstartTimeT and now <= tendTimeT then
      if not self.MiniLobbyFrameCenterMoneyGodBtnText:IsShown() then
        self.MiniLobbyFrameCenterMoneyGodBtnText:Show()
      end
      if not self.MiniLobbyFrameCenterMoneyGodBtnBkg:IsShown() then
        self.MiniLobbyFrameCenterMoneyGodBtnBkg:Show()
      end
    else
      if self.MiniLobbyFrameCenterMoneyGodBtnText:IsShown() then
        self.MiniLobbyFrameCenterMoneyGodBtnText:Hide()
      end
      if self.MiniLobbyFrameCenterMoneyGodBtnBkg:IsShown() then
        self.MiniLobbyFrameCenterMoneyGodBtnBkg:Hide()
      end
    end
    if self.MiniLobbyFrameCenterMoneyGodBtnText:IsShown() then
      local d, h, m, s = self:SecondsToTime(tendTimeT - now)
      if 0 < d then
        self.MiniLobbyFrameCenterMoneyGodBtnText:SetText(string.format(GetS(102093), d))
      elseif 0 < h then
        self.MiniLobbyFrameCenterMoneyGodBtnText:SetText(string.format(GetS(102094), h))
      elseif 0 < m then
        self.MiniLobbyFrameCenterMoneyGodBtnText:SetText(string.format(GetS(102095), m))
      elseif 0 < s then
        self.MiniLobbyFrameCenterMoneyGodBtnText:SetText(string.format(GetS(102096), s))
      else
        if self.MiniLobbyFrameCenterMoneyGodBtnText:IsShown() then
          self.MiniLobbyFrameCenterMoneyGodBtnText:Hide()
        end
        if self.MiniLobbyFrameCenterMoneyGodBtnBkg:IsShown() then
          self.MiniLobbyFrameCenterMoneyGodBtnBkg:Hide()
        end
      end
    end
  end
end

function ActivityMoneyGodManager:IsMoneyGodOpenTime()
  local now = getServerTime()
  if not self.m_config then
    return false
  end
  local versionMin = GetInst("ActivityMoneyGodManager"):getVersionMin()
  if not versionMin then
    return
  end
  local tabTimes = self:getTabTime()
  local int_curversion = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
  local int_versionMin = GetClientInfo():clientVersionFromStr(versionMin)
  if int_curversion < int_versionMin then
    return false
  end
  if tabTimes and tabTimes[2] and tabTimes[2].startTime and tabTimes[2].endTime then
    local startTime = tabTimes[2].startTime
    local endTime = tabTimes[2].endTime
    local startTimeT = self:convertTimeToStamp(startTime)
    local endTimeT = self:convertTimeToStamp(endTime)
    if now >= startTimeT and now <= endTimeT then
      return true
    end
  end
  return false
end

function ActivityMoneyGodManager:OpenActivityView(callback)
  self:ReqConfig(function(rec)
    print("ActivityMoneyGodManager:ReqConfig callback ", rec)
    ShowLoadLoopFrame(false)
    self.m_msg = rec
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/activity_chinesenewyear"
    })
    GetInst("MiniUIManager"):OpenUI("main_khbycs", "miniui/miniworld/activity_chinesenewyear", "main_khbycsAutoGen", rec)
    GetInst("MiniUIManager"):PopupUI("main_khbycsAutoGen")
    if callback then
      callback()
    end
  end)
end

function ActivityMoneyGodManager:OpenQuickActView()
  if not self.m_config then
    return
  end
  GetInst("MiniUIManager"):OpenUI("main_popup_Winagift", "miniui/miniworld/activity_Water_Carnival", "main_popup_csjlAutoGen", self.m_config)
end

function ActivityMoneyGodManager:ReqConfig(callback)
  ShowLoadLoopFrame(true, "ActivityMoneyGodManager:ReqConfig")
  self:ResConfig(callback)
end

function ActivityMoneyGodManager:ResConfig(callback)
  self.config_parse = GetInst("TangDynastyDataManager").config_parse
  self.versionMin = self.config_parse.versionMin
  if self.config_parse and self.config_parse.taskList then
    local config = self.config_parse.taskList[3]
    self.m_config = config
    local now = getServerTime()
    if self.m_config then
      local st = self:convertTimeToStamp(self.m_config.startTime)
      local et = self:convertTimeToStamp(self.m_config.endTime)
      if now >= st and now <= et then
        GetInst("ActivityMoneyGodService"):ReqActivityInfo(nil, callback)
      else
        ShowLoadLoopFrame(false)
        ShowGameTips(GetS(102025))
      end
    end
  end
end

function ActivityMoneyGodManager:getVersionMin()
  return self.versionMin
end

function ActivityMoneyGodManager:getActivityMsg()
  return self.m_msg
end

function ActivityMoneyGodManager:updateActivityMsgValue(key, value)
  self.m_msg[key] = value
  return self.m_msg
end

function ActivityMoneyGodManager:getTabTime()
  if self.m_config then
    return self.m_config.tabTime
  end
end

function ActivityMoneyGodManager:getGiftId()
  if self.m_config then
    return self.m_config.giftId
  end
end

function ActivityMoneyGodManager:getMapId()
  if self.m_config then
    return self.m_config.mapId
  end
end

function ActivityMoneyGodManager:getStartTime()
  if self.m_config then
    return self.m_config.startTime
  end
end

function ActivityMoneyGodManager:getEndTime()
  if self.m_config then
    return self.m_config.endTime
  end
end

function ActivityMoneyGodManager:getAppointList()
  if self.m_config then
    return self.m_config.appointList
  end
end

function ActivityMoneyGodManager:getRedEnvelope()
  if not self.m_config then
    return 0
  end
  return self.m_config.red_envelope
end

function ActivityMoneyGodManager:getAwardPool()
  local awardCfgs = {}
  if not self.m_config then
    return awardCfgs
  end
  local minicoins = {}
  local envelopes = {}
  for i, v in pairs(self.m_config.minicoin_award_pool) do
    table.insert(minicoins, v)
  end
  table.sort(minicoins, function(a, b)
    return a.money > b.money
  end)
  for i, v in pairs(minicoins) do
    table.insert(awardCfgs, v)
  end
  for i, v in pairs(self.m_config.red_envelope_award_pool) do
    table.insert(envelopes, v)
  end
  table.sort(envelopes, function(a, b)
    return a.envelope > b.envelope
  end)
  for i, v in pairs(envelopes) do
    table.insert(awardCfgs, v)
  end
  return awardCfgs
end

function ActivityMoneyGodManager:GetMoneyGodShareCodePrefix()
  if self.m_config then
    return self.m_config.share_copywriting
  end
end

function ActivityMoneyGodManager:convertTimeToStamp(strDate)
  local _, _, y, m, d, _hour, _min, _sec = string.find(strDate, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local timestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  return timestamp
end

function ActivityMoneyGodManager:OnPause()
end

function ActivityMoneyGodManager:OnResume()
  if self:IsEnd() then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    return
  end
  if not GetInst("ActivityMoneyGodManager") then
    return
  end
  local clipInfo = GetClientInfo():getClipBoard()
  local prefix_str = GetInst("ActivityMoneyGodManager"):GetMoneyGodShareCodePrefix()
  if prefix_str and clipInfo and clipInfo ~= "" then
    local s, q = string.find(clipInfo, prefix_str)
    if s and q then
      local clipInfos = string.split(clipInfo, prefix_str)
      if clipInfos[2] and string.len(clipInfos[2]) > 0 then
        local msgTab = GetInst("ActivityMoneyGodManager"):getActivityMsg()
        if msgTab and clipInfos[2] == msgTab.wealth_god_code then
          return
        end
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/activity_chinesenewyear"
        })
        GetInst("MiniUIManager"):OpenUI("main_popup_cs", "miniui/miniworld/activity_chinesenewyear", "main_popup_csAutoGen", {
          code = clipInfos[2]
        })
        GetInst("MiniUIManager"):PopupUI("main_popup_csAutoGen")
        GetClientInfo():clickCopy(" ")
      end
      standReportEvent("9922", "", "", "check_concertcode", {standby1 = 2})
    end
  end
end

function ActivityMoneyGodManager:IsEnd()
  return false
end
