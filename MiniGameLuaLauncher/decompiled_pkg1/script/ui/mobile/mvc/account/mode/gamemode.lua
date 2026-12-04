AccountGameModeEnum = {
  GameType = {
    NORMAL = 1,
    VISITOR = 2,
    ANTIADDICTION = 3
  },
  HolidayType = {WORKDAY = 1, OFFICIAL = 2},
  LimitType = {
    NONE = 0,
    INHIBITLOGIN = 1,
    INHIBITLOGINWARN = 2,
    LINEOVERTIMEWARN = 3,
    ONLINEOVERTIME = 4,
    PAY = 5
  },
  PayHintType = {
    NONE = 0,
    ONCE = 1,
    AMOUNT = 2,
    IOSDIPOSvr = 3,
    HISTORY = 4,
    UNAUTHFORBID = 5,
    UNAUTHONCE = 6,
    UNAUTHAMOUNT = 7,
    UNAUTHAHISTORY = 8,
    UNAUTH = 9,
    SPECIALFORBID = 10,
    SPECIALONCE = 11,
    SPECIALAMOUNT = 12,
    SPECIALHISTORY = 13,
    SPECIAL = 14
  },
  TimingType = {ADD = 1, MINUS = 2}
}
AccountGameModeClass = {
  mode = AccountGameModeEnum.GameType.NORMAL,
  visitorTime = 3600,
  resetCD = 1296000,
  timingType = AccountGameModeEnum.TimingType.ADD,
  timeEndIsClose = false,
  titleName = "\229\174\158\229\144\141\232\174\164\232\175\129",
  timeTickThread = false,
  realTime = 0,
  currentUin = 0,
  useMiniCoinLimit = false,
  showTimerNum = 0,
  curReportUin = 0,
  bReportOffLine = false,
  reportOffTimes = 0,
  reportLeveldbCache = {},
  AntiAddiction = {
    isBeenStart = false,
    uin = 0,
    isShowInhibitLoginTips = true,
    isShowOnLineTimeTips = true,
    SvrConfig = {},
    GetOnlineTimeLimit = function(self)
      local htype = self:GetHolidayType()
      if htype == AccountGameModeEnum.HolidayType.OFFICIAL then
        return self.SvrConfig.limitRule.onlineTimeLimit and self.SvrConfig.limitRule.onlineTimeLimit.holiday or 3
      end
      return self.SvrConfig.limitRule.onlineTimeLimit and self.SvrConfig.limitRule.onlineTimeLimit.work or 3
    end,
    GetHolidayType = function(self)
      local nowTime = AccountManager:getSvrTime()
      local holidayList = self.SvrConfig.limitRule.holidayList
      if holidayList then
        for i = 1, #holidayList do
          local _, _, miny, minm, mind, minH, minM, minS, maxy, maxm, maxd, maxH, maxM, maxS = string.find(holidayList[i], "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)%s+-%s+(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
          local minT = os.time({
            day = mind,
            month = minm,
            year = miny,
            hour = minH,
            min = minM,
            sec = minS
          })
          local maxT = os.time({
            day = maxd,
            month = maxm,
            year = maxy,
            hour = maxH,
            min = maxM,
            sec = maxS
          })
          if nowTime >= minT and nowTime <= maxT then
            return AccountGameModeEnum.HolidayType.OFFICIAL
          end
        end
      end
      return AccountGameModeEnum.HolidayType.WORKDAY
    end,
    AnaInhibitTime = function(self, time)
      local nowTime = os.date("%Y-%m-%d ") .. time .. ":00"
      local _, _, y, m, d, H, M, S = string.find(nowTime, "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
      local timestamp = os.time({
        year = y,
        month = m,
        day = d,
        hour = H,
        min = M,
        sec = S
      })
      return timestamp
    end,
    UpAntiAddictionMode = function(self)
      print("UpAntiAddictionMode=1", self.uin, self.isShowOnLineTimeTips, self.isShowInhibitLoginTips)
      if self.isBeenStart then
        if self.uin ~= AccountManager:getUin() then
          self.isShowOnLineTimeTips = true
          self.isShowInhibitLoginTips = true
          GetInst("UIManager"):Close("AccountGameMode")
          statisticsGameEvent(52101, "%d", 0, "%s", GetAccountCity(), "%d", os.time(), "%d", 0)
        end
        return
      end
      self.uin = AccountManager:getUin()
      local upTime = 60
      local onlineTimeLimit = self:GetOnlineTimeLimit() * 60 * 60 or 0
      GetInst("UIManager"):Open("AccountGameMode")
      local gmCtrl = GetInst("UIManager"):GetCtrl("AccountGameMode")
      if AccountGameModeEnum.LimitType.PAY ~= gmCtrl:GetHintType() then
        gmCtrl:SetHintType(AccountGameModeEnum.LimitType.NONE)
      end
      statisticsGameEvent(52101, "%d", gmCtrl:GetHintType(), "%s", GetAccountCity(), "%d", os.time(), "%d", 0)
      local sconfig = self.SvrConfig.limitRule
      local uiInfo = self.SvrConfig.uiInfo
      if uiInfo and sconfig then
        gmCtrl.model:SetSvrConfig("inhibitLogin", sconfig.inhibitLogin)
        gmCtrl.model:SetSvrConfig("inhibitLoginBtn1", uiInfo.inhibitLoginBtn1)
        gmCtrl.model:SetSvrConfig("inhibitLoginBtn2", uiInfo.inhibitLoginBtn2)
        gmCtrl.model:SetSvrConfig("holidayListBtn1", uiInfo.holidayListBtn1)
        gmCtrl.model:SetSvrConfig("holidayListBtn2", uiInfo.holidayListBtn2)
        gmCtrl.model:SetSvrConfig("payBtn1", uiInfo.payBtn1)
        gmCtrl.model:SetSvrConfig("payOnce", sconfig.pay and sconfig.pay.once or 0)
        gmCtrl.model:SetSvrConfig("payAmount", sconfig.pay and sconfig.pay.amount or 0)
      end
      local inbIsNoShowTips = sconfig.inhibitLogin and sconfig.inhibitLogin.isNoShowTips and sconfig.inhibitLogin.isNoShowTips == 0 or false
      local onlIsNoShowTips = sconfig.onlineTimeLimit and sconfig.onlineTimeLimit.isNoShowTips and sconfig.onlineTimeLimit.isNoShowTips == 0 or false
      threadpool:work(function()
        while true do
          if self.uin ~= AccountManager:getUin() then
            self.isShowOnLineTimeTips = true
            self.isShowInhibitLoginTips = true
            self.uin = AccountManager:getUin()
          end
          self.isBeenStart = true
          if sconfig.inhibitLogin and sconfig.inhibitLogin.min and sconfig.inhibitLogin.max then
            local inMinTime = self:AnaInhibitTime(sconfig.inhibitLogin.min)
            local inMaxTime = self:AnaInhibitTime(sconfig.inhibitLogin.max)
            local nowTime = os.time()
            if (inMaxTime < nowTime or inMinTime > nowTime) and not inbIsNoShowTips then
              GetInst("UIManager"):Open("AccountGameMode")
              gmCtrl:SetHintType(AccountGameModeEnum.LimitType.INHIBITLOGIN)
              statisticsGameEvent(52101, "%d", gmCtrl:GetHintType(), "%s", GetAccountCity(), "%d", os.time(), "%d", 0)
              gmCtrl:Refresh()
              self.isBeenStart = false
              return
            end
            local stime = inMaxTime - nowTime
            if stime <= 1800 and self.isShowInhibitLoginTips and not inbIsNoShowTips then
              GetInst("UIManager"):Open("AccountGameMode")
              self.isShowInhibitLoginTips = false
              gmCtrl.model:SetSvrConfig("inhibitLoginTimeCD", math.ceil(stime / 60))
              gmCtrl:SetHintType(AccountGameModeEnum.LimitType.INHIBITLOGINWARN)
              statisticsGameEvent(52101, "%d", gmCtrl:GetHintType(), "%s", GetAccountCity(), "%d", os.time(), "%d", 0)
              gmCtrl:Refresh()
            end
          end
          if onlineTimeLimit and 0 < onlineTimeLimit and not onlIsNoShowTips then
            local timeSinceOnline = GetTimeOnline() or 0
            gmCtrl.model:SetSvrConfig("onLineOvertime", math.ceil(onlineTimeLimit / 60))
            gmCtrl.model:SetSvrConfig("onLineTime", math.ceil(timeSinceOnline / 60))
            if timeSinceOnline >= onlineTimeLimit then
              GetInst("UIManager"):Open("AccountGameMode")
              gmCtrl:SetHintType(AccountGameModeEnum.LimitType.ONLINEOVERTIME)
              statisticsGameEvent(52101, "%d", gmCtrl:GetHintType(), "%s", GetAccountCity(), "%d", os.time(), "%d", 0)
              gmCtrl:Refresh()
              self.isBeenStart = false
              SaveAntiAddictionFile()
              return
            end
            local resTime = onlineTimeLimit - timeSinceOnline
            if self.isShowOnLineTimeTips and resTime <= 600 then
              self.isShowOnLineTimeTips = false
              GetInst("UIManager"):Open("AccountGameMode")
              gmCtrl:SetHintType(AccountGameModeEnum.LimitType.LINEOVERTIMEWARN)
              statisticsGameEvent(52101, "%d", gmCtrl:GetHintType(), "%s", GetAccountCity(), "%d", os.time(), "%d", 0)
              gmCtrl:Refresh()
              SaveAntiAddictionFile()
            end
            if resTime <= 120 then
              upTime = 5
            end
          end
          if AccountGameModeClass:GetGameMode() ~= AccountGameModeEnum.GameType.ANTIADDICTION then
            GetInst("UIManager"):Close("AccountGameMode")
            statisticsGameEvent(52101, "%d", 0, "%s", GetAccountCity(), "%d", os.time(), "%d", 1)
            self.isBeenStart = false
            return
          end
          if gmCtrl:GetHintType() == AccountGameModeEnum.LimitType.NONE and GetInst("UIManager"):GetCtrl("AccountGameMode", "uiCtrlOpenList") then
            GetInst("UIManager"):Close("AccountGameMode")
            statisticsGameEvent(52101, "%d", 0, "%s", GetAccountCity(), "%d", os.time(), "%d", 1)
          end
          threadpool:wait(upTime)
        end
      end)
    end
  }
}

function AccountGameModeClass:GetGameMode()
  return self.mode
end

function AccountGameModeClass:IsVisitorMode()
  return self.mode == AccountGameModeEnum.GameType.VISITOR
end

function AccountGameModeClass:MiniCoinUseLimit()
  if self.mode == AccountGameModeEnum.GameType.VISITOR and self.useMiniCoinLimit then
    return true
  end
  return false
end

function AccountGameModeClass:GetMiniCoinUseLimit()
  local miniCionUseLimit = AccountManager and AccountManager.account and AccountManager.account.leveldb and AccountManager.account.leveldb.guestflag or false
  return miniCionUseLimit
end

function AccountGameModeClass:SetMiniCoinUseLimit()
  if AccountManager.set_guest then
    if self.mode == AccountGameModeEnum.GameType.VISITOR and self.useMiniCoinLimit then
      AccountManager:set_guest(true)
    else
      AccountManager:set_guest(false)
    end
  end
end

function AccountGameModeClass:GetVisitorTime()
  return self.visitorTime
end

function AccountGameModeClass:GetResetCD()
  return self.resetCD
end

function AccountGameModeClass:GetTimingType()
  return self.timingType
end

function AccountGameModeClass:GetTitleName()
  return self.titleName
end

function AccountGameModeClass:isTimeTickStop()
  local showTime = 0
  if self.timingType == AccountGameModeEnum.TimingType.MINUS then
    showTime = self.visitorTime - self.realTime
    if showTime <= 0 then
      self.realTime = self.visitorTime
      return true, 0
    end
  else
    showTime = self.realTime
    if self.realTime >= self.visitorTime then
      self.realTime = self.visitorTime
      return true, showTime
    end
  end
  return false, showTime
end

function AccountGameModeClass:ResetVisitorMode()
  if self:IsOpenVisitorMode() and ns_version.tourist and type(ns_version.tourist) == "table" then
    local tempMode = self.mode
    local tourist = ns_version.tourist
    for i = 1, #tourist do
      if FunctionLimitClass:IsIncludeCity(tourist[i]) and check_apiid_ver_conditions(tourist[i]) then
        self.visitorTime = tourist[i].time or 3600
        self.resetCD = tourist[i].cd and tonumber(tourist[i].cd) * 24 * 60 * 60 or 172800
        self.titleName = tourist[i].title or "\229\174\158\229\144\141\232\174\164\232\175\129"
        self.timingType = tourist[i].timingType or AccountGameModeEnum.TimingType.ADD
        self.timeEndIsClose = tourist[i].timeEndIsClose and tourist[i].timeEndIsClose == 1 or false
        self.useMiniCoinLimit = tourist[i].buyminicoin and tourist[i].buyminicoin == 0 or false
        if tourist[i].CreateTime then
          local time = YMDToTimestamp1(tourist[i].CreateTime)
          local ctime = GetAccountCreateTime()
          if time < ctime or ctime == 1489409996 then
            tempMode = AccountGameModeEnum.GameType.VISITOR
          end
        else
          tempMode = AccountGameModeEnum.GameType.VISITOR
        end
        self.mode = tempMode
        break
      end
    end
  end
end

function AccountGameModeClass:ResetAntiaddictionMode()
  if self:IsOpenAntiAddictionMode() then
    local tempMode = self.mode
    if ns_version.anti_addiction and type(ns_version.anti_addiction) == "table" then
      local antiAddiction = ns_version.anti_addiction
      self.AntiAddiction.SvrConfig = {}
      if antiAddiction.ui_info then
        self.AntiAddiction.SvrConfig.uiInfo = antiAddiction.ui_info
      end
      if antiAddiction.limit_rule then
        for i = 1, #antiAddiction.limit_rule do
          local limCon = antiAddiction.limit_rule[i]
          if FunctionLimitClass:IsIncludeApiid(limCon) and FunctionLimitClass:IsIncludeCity(limCon) then
            if limCon.age_control then
              for j = 1, #limCon.age_control do
                local ageCon = limCon.age_control[j]
                if ageCon and ageCon.age and FunctionLimitClass:IsIncludeAge(ageCon.age.min, ageCon.age.max) then
                  tempMode = AccountGameModeEnum.GameType.ANTIADDICTION
                  self.AntiAddiction.SvrConfig.limitRule = ageCon
                  break
                end
              end
              self.mode = tempMode
            end
            if antiAddiction.special_limit_rule then
              self.AntiAddiction.SvrConfig.specialLimitRule = antiAddiction.special_limit_rule
            end
            if antiAddiction.unrealname_recharge then
              self.AntiAddiction.SvrConfig.unrealnameRecharge = antiAddiction.unrealname_recharge
            end
            break
          end
        end
      end
    end
    statisticsGameEvent(52100, "%d", tempMode, "%s", GetAccountCity(), "%d", os.time())
  end
end

function AccountGameModeClass:ResetGameMode()
  print("AccountGameModeClass:ResetGameMode1")
  FunctionLimitCtrl:Init()
  threadpool:work(function()
    local state, age = AccountSafetyCheck:MiniAutonymCheckState()
    local count = 1
    AccountGameModeClass:ResetGameModeData()
    AccountGameModeClass:ResetGameModeUI()
    if IdentityNameAuthFrameIsShow() ~= 0 then
      HideIdentityNameAuthFrame()
    end
    while true do
      count = count + 1
      if ns_version.ver then
        break
      end
      if 20 < count then
        WWW_file_version()
        AccountGameModeClass:ResetGameMode()
        return
      end
      threadpool:wait(3)
    end
    if state then
      AccountGameModeClass:ResetAntiaddictionMode()
    else
      AccountGameModeClass:ResetVisitorMode()
    end
    AccountGameModeClass:SetMiniCoinUseLimit()
    AccountGameModeClass:UpGameModeUI()
    FunctionLimitClass:RestFunctionLimit()
  end)
end

function AccountGameModeClass:ReportOffLine(bExit)
  if self.curReportUin == AccountManager:getUin() and not self.bReportOffLine then
    self.bReportOffLine = true
    if AccountManager.account and AccountManager.account.reportLoginAction then
      AccountManager.account:reportLoginAction(AccountManager.account.leveldb, false)
      if bExit then
        print("ReportOffLine onExit uin= ", self.curReportUin)
      else
        print("ReportOffLine onTime uin= ", self.curReportUin)
      end
    end
  end
end

function AccountGameModeClass:ReportOffLineOnTime()
  if self.curReportUin and self.curReportUin ~= 0 and not self.bReportOffLine then
    local state, age = AccountSafetyCheck:MiniAutonymCheckState()
    local tb = ns_version.data_unreporting_rule
    if not tb then
      return
    end
    local temp
    if state then
      local idcard_info = AccountManager:idcard_info()
      if idcard_info.serverauth or idcard_info.idcardtype and idcard_info.idcardtype > 1 then
        temp = tb.special_name
      else
        temp = tb.real_name
      end
    elseif self.mode == AccountGameModeEnum.GameType.VISITOR then
      temp = tb.tourist
    else
      temp = tb.unreal_name
    end
    if temp then
      local ctime = GetAccountCreateTime()
      local ok = true
      if temp.creatimes and (ctime > temp.creatimes[2] or ctime < temp.creatimes[1]) then
        ok = false
      end
      if (temp.city or temp.city_no) and not FunctionLimitClass:IsIncludeCity(temp) then
        ok = false
      end
      if (temp.apiids or temp.apiids_no) and not check_apiid_ver_conditions(temp) then
        ok = false
      end
      if state and temp.age and (age > temp.age[2] or age < temp.age[1]) then
        ok = false
      end
      if ok then
        self.reportOffTimes = self.reportOffTimes + 1
        local times = self.reportOffTimes
        local timeout = temp.time_report[1] + math.random(temp.time_report[2] - temp.time_report[1])
        threadpool:work(function()
          threadpool:wait(gen_gid(), timeout, {
            tick = function()
              if times == self.reportOffTimes then
                self:ReportOffLine()
              end
            end
          })
        end)
      end
    end
  end
end

function AccountGameModeClass:ResetGameModeUI()
  ShowMiniLobbyGameMode("", false)
  if HasUIFrame("PlayMainFrameGameMode") then
    getglobal("PlayMainFrameGameMode"):Hide()
  end
  if GetInst("UIManager"):GetCtrl("AccountGameMode", "uiCtrlOpenList") then
    GetInst("UIManager"):Close("AccountGameMode")
    statisticsGameEvent(52101, "%d", 0, "%s", GetAccountCity(), "%d", os.time(), "%d", 0)
  end
end

function AccountGameModeClass:ResetGameModeData()
  self.mode = AccountGameModeEnum.GameType.NORMAL
  self.AntiAddiction.isBeenStart = false
  self.useMiniCoinLimit = false
end

function AccountGameModeClass:UpGameModeUI()
  local uin = AccountManager:getUin()
  if self.mode == AccountGameModeEnum.GameType.VISITOR then
    self.currentUin = uin
    self:UpVisitorModeTime()
    self:ShowGameModeUI()
    self:timeTick()
  elseif self.mode == AccountGameModeEnum.GameType.ANTIADDICTION then
    self.AntiAddiction:UpAntiAddictionMode()
  end
end

function AccountGameModeClass:UpVisitorModeTime()
  local visitorTimeChange = false
  local visitorTime = getkv("game_visitorTime_change")
  local visitorTime1 = self.visitorTime + self.resetCD
  local nowTime = AccountManager:getSvrTime()
  if visitorTime == nil then
    setkv("game_visitorTime_change", visitorTime1)
  elseif visitorTime ~= visitorTime1 then
    setkv("game_visitorTime_change", visitorTime1)
    visitorTimeChange = true
  end
  local time = getkv("game_star_time")
  if time == nil then
    setkv("game_star_time", nowTime)
  else
    local interval = nowTime - time
    if interval > self.resetCD or visitorTimeChange then
      setkv("game_mode_time_" .. AccountManager:getUin(), 0)
      setkv("game_star_time", nowTime)
      self.realTime = 0
    end
  end
  if self.realTime == 0 then
    local time = getkv("game_mode_time_" .. AccountManager:getUin())
    if time then
      self.realTime = time
    end
  end
  if self.realTime ~= 0 and self.currentUin ~= 0 and self.currentUin ~= AccountManager:getUin() then
    setkv("game_mode_time_" .. self.currentUin, self.realTime)
    local time = getkv("game_mode_time_" .. AccountManager:getUin())
    if time then
      self.realTime = time
    end
  end
end

function AccountGameModeClass:ShowGameModeUI()
  ShowMiniLobbyGameMode(self.titleName, self.mode == AccountGameModeEnum.GameType.VISITOR)
  local playMainFrame = getglobal("PlayMainFrame")
  if playMainFrame ~= nil and playMainFrame:IsShown() then
    local gameModeUI = getglobal("PlayMainFrameGameMode")
    local gameModeText = getglobal("PlayMainFrameGameModeText")
    gameModeText:SetText(self.titleName)
    gameModeText:SetTextColor(177, 254, 255)
    if self.mode == AccountGameModeEnum.GameType.VISITOR then
      gameModeUI:Show()
    else
      gameModeUI:Hide()
    end
  end
end

function AccountGameModeClass:VisitorModeShowAuth()
  if AccountGameModeClass:GetGameMode() == AccountGameModeEnum.GameType.VISITOR and IdentityNameAuthFrameIsShow() == 0 and AccountManager:getNickName() ~= "" and (GetGuideStep() == nil or GetGuideStep() ~= 7) then
    if getglobal("PlayerExhibitionCenter"):IsShown() then
      IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.enterPEC)
    end
    local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(1)
    if adsType then
      ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType)
    else
      ShowIdentityNameAuthFrame()
    end
  end
end

function AccountGameModeClass:updateCutDownTimer(nowTime)
  local timer = getglobal("CutDownTimer")
  if timer and timer:IsShown() then
    local temp = 0
    if self.timingType == AccountGameModeEnum.TimingType.MINUS then
      temp = nowTime
    else
      temp = self.visitorTime - nowTime
    end
    local hour = math.floor(temp / 3600)
    local minute = math.floor((temp - 3600 * hour) / 60)
    local second = temp - 3600 * hour - minute * 60
    local str = (10 <= hour and hour or "0" .. hour) .. ":" .. (10 <= minute and minute or "0" .. minute) .. ":" .. (10 <= second and second or "0" .. second)
    local tex = getglobal("CutDownTimerFrameAContent2")
    tex:SetText(str)
  end
end

function AccountGameModeClass:timeTick()
  if self.mode ~= AccountGameModeEnum.GameType.VISITOR then
    return
  end
  if self.timeTickThread then
    return
  end
  self.timeTickThread = true
  local uitexure = {
    "board_tips_countdown_blue.png",
    "board_tips_countdown_green.png",
    "board_tips_countdown_orange.png",
    "board_tips_countdown_purple.png",
    "board_tips_countdown_red.png",
    "board_tips_countdown_yellow.png"
  }
  local uitexure2 = {
    "board_schedule_countdown_blue.png",
    "board_schedule_countdown_green.png",
    "board_schedule_countdown_orange.png",
    "board_schedule_countdown_purple.png",
    "board_schedule_countdown_red.png",
    "board_schedule_countdown_yellow.png"
  }
  local index = -1
  threadpool:work(function()
    while self.timeTickThread do
      local time_str, nowTime = self:UpdateTime()
      if ns_version.opennewauth == 1 then
        local temp
        if self.timingType == AccountGameModeEnum.TimingType.MINUS then
          temp = math.ceil(nowTime / self.visitorTime * 6)
        else
          temp = math.ceil((self.visitorTime - nowTime) / self.visitorTime * 6)
        end
        temp = temp > #uitexure and #uitexure or temp < 1 and 1 or temp
        if index ~= temp then
          index = temp
          local ui = getglobal("MiniLobbyFrameNewGameModeBkg")
          if ui then
            ui:SetTexUV(uitexure[index])
          end
          local uiProgress = getglobal("MiniLobbyFrameNewGameModeTimeProgress")
          if uiProgress then
            uiProgress:SetTexUV(uitexure2[index])
          end
        end
        self:updateCutDownTimer(nowTime)
        if self.timingType ~= AccountGameModeEnum.TimingType.MINUS then
          nowTime = self.visitorTime - nowTime
        end
        if self.showTimerNum < 3 then
          local state = AccountManager:realname_state()
          local noAUth = state == 0 or state == 2
          local lobbyShow = MiniLobbyFrame_FirstShow == false
          if nowTime < 180 then
            if not ClientCurGame:isInGame() and IdentityNameAuthFrameIsShow() == 0 and noAUth and lobbyShow then
              self.showTimerNum = 3
              GetInst("UIManager"):Open("CutDownTimer", {color = index})
            end
          elseif nowTime < 600 and self.showTimerNum < 2 then
            if not ClientCurGame:isInGame() and IdentityNameAuthFrameIsShow() == 0 and noAUth and lobbyShow then
              self.showTimerNum = 2
              GetInst("UIManager"):Open("CutDownTimer", {color = index})
            end
          elseif nowTime < 1800 and 1 > self.showTimerNum and not ClientCurGame:isInGame() and IdentityNameAuthFrameIsShow() == 0 and noAUth and lobbyShow then
            self.showTimerNum = 1
            GetInst("UIManager"):Open("CutDownTimer", {color = index})
          end
        end
        local uiProgress = getglobal("MiniLobbyFrameNewGameModeTimeProgress")
        if uiProgress then
          local len = math.ceil(220 * (nowTime / self.visitorTime))
          uiProgress:SetSize(len, 4)
        end
      end
      SetMiniLobbyGameModeTick(time_str)
      local playMainFrame = getglobal("PlayMainFrame")
      if playMainFrame ~= nil and playMainFrame:IsShown() then
        local time = getglobal("PlayMainFrameGameModeTime")
        time:SetText(time_str)
      end
      if self.mode ~= AccountGameModeEnum.GameType.VISITOR then
        self.timeTickThread = false
        self:ShowGameModeUI()
        break
      end
      threadpool:wait(1)
    end
  end)
end

function AccountGameModeClass:UpdateTime()
  self.realTime = self.realTime + 1
  local code, showTime = self:isTimeTickStop()
  if code then
    IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.gameModeTimeEnd)
    local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(7)
    if adsType then
      ShowIdentityNameAuthFrame(false, true, nil, nil, nil, adsType)
    else
      ShowIdentityNameAuthFrame(false, true)
    end
    self.timeTickThread = false
    setkv("game_mode_time_" .. AccountManager:getUin(), self.realTime)
  end
  if self.realTime % 20 == 0 then
    setkv("game_mode_time_" .. AccountManager:getUin(), self.realTime)
  end
  local hour = math.floor(showTime / 3600)
  local minute = math.floor((showTime - 3600 * hour) / 60)
  local second = showTime - 3600 * hour - minute * 60
  return (10 <= hour and hour or "0" .. hour) .. ":" .. (10 <= minute and minute or "0" .. minute) .. ":" .. (10 <= second and second or "0" .. second), showTime
end

function AccountGameModeClass:IsOpenVisitorMode()
  if isShouQPlatform() and isIOSShouQ() then
    return false
  end
  return true
end

function AccountGameModeClass:IsOpenAntiAddictionMode()
  return true
end

function AccountGameModeClass:IsOpenFunctionLimit()
  local apiid = GetClientInfo():GetAppId()
  return true
end

function AccountGameModeClass:CallbackJavaHolidayData()
  if self:IsOpenAntiAddictionMode() then
    local nowTime = AccountManager:getSvrTime()
    local holidayType = AccountGameModeEnum.HolidayType.WORKDAY
    if ns_version.anti_addiction and type(ns_version.anti_addiction) == "table" then
      local antiAddiction = ns_version.anti_addiction
      if antiAddiction.limit_rule then
        for i = 1, #antiAddiction.limit_rule do
          local limCon = antiAddiction.limit_rule[i]
          if limCon.age_control then
            for j = 1, #limCon.age_control do
              local ageCon = limCon.age_control[j]
              self.AntiAddiction.SvrConfig.limitRule = ageCon
              holidayType = self.AntiAddiction:GetHolidayType()
              self.AntiAddiction.SvrConfig.limitRule = {}
              break
            end
          end
        end
      end
    end
    print("CallbackJavaHolidayData holidayType", holidayType)
    if GetClientInfo():isAndroid() then
      InvocationBuilder():setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("holidayConfigLuaString"):addString(tostring(nowTime)):addString(tostring(holidayType)):build():invokeStatic()
    end
  end
end

function GameMode_OnClick()
  IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.gameModeClick)
  IdentityNameAuthClass.IsShow = true
  local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(7)
  if adsType then
    ShowIdentityNameAuthFrame(nil, nil, nil, callback, callback, adsType, true)
  else
    ShowIdentityNameAuthFrame(true, true)
  end
end

function GetAccountCity()
  local city = AccountManager.account and AccountManager.account.svrinfo and AccountManager.account.svrinfo.city or "unknown"
  if string.len(city) <= 0 then
    city = "unknown"
  end
  return city
end

function YMDToTimestamp1(ymd)
  if ymd == nil or type(ymd) ~= "string" then
    return 0
  end
  local sctime = loadstring("return " .. string.gsub(ymd, "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)", "{year = %1, month = %2, day = %3, hour = %4, min = %5, sec = %6}"))()
  local time = os.time(sctime) or 0
  return time, sctime
end

function GameModeShowPayLimitHint(limittype)
  print("GameModeShowPayLimitHint1", limittype)
  
  function openAGM(phtype)
    if not phtype then
      return
    end
    GetInst("UIManager"):Open("AccountGameMode")
    local gmCtrl = GetInst("UIManager"):GetCtrl("AccountGameMode")
    gmCtrl:SetHintType(AccountGameModeEnum.LimitType.PAY)
    gmCtrl.model:SetSvrConfig("payLimintType", phtype)
    gmCtrl:Refresh()
  end
  
  local phType = AccountGameModeEnum.PayHintType
  local switch = {
    [phType.NONE] = function()
      return
    end,
    [phType.ONCE] = function()
      openAGM(phType.ONCE)
    end,
    [phType.AMOUNT] = function()
      openAGM(phType.AMOUNT)
    end,
    [phType.HISTORY] = function()
      MessageBox(4, GetS(22035))
    end,
    [phType.IOSDIPOSvr] = function()
      openAGM(phType.IOSDIPOSvr)
    end,
    [phType.UNAUTH] = function()
      MessageBox(40, GetS(22034), function(btn)
        if btn == "left" then
          local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
          if adsType then
            ShowIdentityNameAuthFrame(true, nil, nil, nil, nil, adsType, true)
          else
            ShowIdentityNameAuthFrame(true)
          end
        end
      end)
    end,
    [phType.SPECIAL] = function()
      MessageBox(4, GetS(22040))
    end
  }
  switch[limittype]()
end
