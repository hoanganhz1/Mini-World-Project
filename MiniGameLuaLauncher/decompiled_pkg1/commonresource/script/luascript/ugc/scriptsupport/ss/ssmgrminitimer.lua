if not SSDataClassPos then
  assert(false)
  return
end
if not SSDataClassTimer then
  assert(false)
  return
end
if not SSMgrClassBase then
  assert(false)
  return
end
_G.SSMgrClassMiniTimer = SSMgrClassBase:Class()
SSMgrClassMiniTimer.__index = SSMgrClassMiniTimer
SSMgrClassMiniTimer._version = "1.0"
SSMgrClassMiniTimer.ticktime = 0.05
SSMgrClassMiniTimer.datapool = nil
SSMgrClassMiniTimer.curTimerid = nil
SSMgrClassMiniTimer.timerShownPool = nil
SSMgrClassMiniTimer.RUNSTATE = {
  IDLE = 0,
  PLAYING = 1,
  PAUSE = 2,
  STOP = 3
}

function SSMgrClassMiniTimer:Instance()
  local ins = SSMgrClassBase.Instance(self, "minitimer.data")
  return ins
end

function SSMgrClassMiniTimer:InitData()
  self.datapool = {}
  self.curTimerid = 0
  self.timerShownPool = {}
  SSMgrClassBase.InitData(self)
end

function SSMgrClassMiniTimer:CalcNewTimerid()
  local newtimerid = self.curTimerid
  repeat
    newtimerid = newtimerid + 1
  until not self.datapool[newtimerid]
  return newtimerid
end

function SSMgrClassMiniTimer:NewTimer(timerinfo)
  if type(timerinfo) ~= "table" or not timerinfo.name then
    return nil
  end
  local newtimerid = self:CalcNewTimerid()
  if not self:NewTimerById(newtimerid, timerinfo.name) then
    return nil
  end
  self:SetConfig(newtimerid, timerinfo.begtime, timerinfo.isbackward, timerinfo.isrepeated)
  self:SetRundata(newtimerid, timerinfo.runtime, timerinfo.runstate)
  return newtimerid
end

function SSMgrClassMiniTimer:NewTimerById(newtimerid, timername)
  newtimerid = tonumber(newtimerid)
  if not newtimerid or type(timername) ~= "string" then
    print("SS ERROR! mgr timer, new timer, params failed!", newtimerid, timername)
    return false
  end
  if self.datapool[newtimerid] then
    print("SS ERROR! mgr timer, new timer, timerid is always existed!", newtimerid)
    return false
  end
  local timerinfo = {
    id = newtimerid,
    name = timername,
    begtime = 0,
    isbackward = false,
    isrepeated = false,
    runtime = 0,
    triggertime = 0,
    runstate = SSMgrClassMiniTimer.RUNSTATE.IDLE
  }
  self.datapool[newtimerid] = timerinfo
  self.curTimerid = newtimerid
  return true
end

function SSMgrClassMiniTimer:DelTimer(timerid)
  if not self.datapool[timerid] then
    return false
  end
  self.datapool[timerid] = nil
  self:SyncTimerFrame(timerid)
  return true
end

function SSMgrClassMiniTimer:SetConfig(timerid, begtime, isbackward, isrepeated, syncflag)
  local timerinfo = self.datapool[timerid]
  if not timerinfo then
    return false
  end
  begtime = tonumber(begtime) or 0
  begtime = 0 < begtime and begtime or 0
  isbackward = isbackward and true or false
  isrepeated = isrepeated and true or false
  timerinfo.begtime = begtime
  timerinfo.isbackward = isbackward
  timerinfo.isrepeated = isrepeated
  timerinfo.triggertime = 0
  if syncflag then
    self:SetTimerTime(timerid, begtime)
  end
  return true
end

function SSMgrClassMiniTimer:SetTimerName(timerid, timername)
  if type(timername) ~= "string" then
    return false
  end
  local timerinfo = self.datapool[timerid]
  if not timerinfo then
    return false
  end
  timerinfo.name = timername
  return true
end

function SSMgrClassMiniTimer:SetRundata(timerid, runtime, runstate)
  if not self:SetTimerTime(timerid, runtime) then
    return false
  end
  local tinfo = self:GetData(timerid)
  if tinfo then
    tinfo.runstate = runstate or SSMgrClassMiniTimer.RUNSTATE.IDLE
    return true
  end
  return false
end

function SSMgrClassMiniTimer:SetData(timerid, timerinfo)
  if timerid and timerinfo then
    self.datapool[timerid] = copy_table(timerinfo)
  end
end

function SSMgrClassMiniTimer:GetData(timerid)
  local timerinfo = self.datapool[timerid]
  if timerinfo then
    return timerinfo
  end
end

function SSMgrClassMiniTimer:IsExist(timerid)
  local timerinfo = self:GetData(timerid)
  return timerinfo and true or false
end

function SSMgrClassMiniTimer:IsAvailable(timerid)
  local timerinfo = self:GetData(timerid)
  if not timerinfo then
    return false
  end
  if timerinfo.isbackward and timerinfo.begtime <= 0 then
    return false
  end
  return true
end

function SSMgrClassMiniTimer:SetTimerTime(timerid, runtime)
  local tinfo = self:GetData(timerid)
  if tinfo then
    runtime = tonumber(runtime) or 0
    runtime = 0 < runtime and runtime or 0
    tinfo.runtime = runtime
    self:SyncTimerFrame(timerid)
    return true
  end
  return false
end

function SSMgrClassMiniTimer:SetTimerSecond(timerid, second)
  second = tonumber(second)
  if not second or second < 1 then
    return false
  end
  second = math.floor(second)
  local tinfo = self:GetData(timerid)
  if tinfo then
    local runtime
    if tinfo.isbackward then
      runtime = second
    else
      runtime = second - 0.999
    end
    return self:SetTimerTime(timerid, runtime)
  end
  return false
end

function SSMgrClassMiniTimer:getRealRunTime(timerinfo)
  if timerinfo then
    if timerinfo.isbackward then
      return math.ceil(timerinfo.runtime)
    else
      return math.floor(timerinfo.runtime)
    end
  end
end

function SSMgrClassMiniTimer:GetTimerTime(timerid)
  local timerinfo = self:GetData(timerid)
  if timerinfo then
    return self:getRealRunTime(timerinfo)
  end
end

function SSMgrClassMiniTimer:ReloadTimer(timerinfo)
  local timerid = timerinfo.id
  local timername = timerinfo.name
  if not timerid or not timername then
    return false
  end
  if not self:IsExist(timerid) and not self:NewTimerById(timerid, timername) then
    return false
  end
  if not self:SetConfig(timerid, timerinfo.begtime, timerinfo.isbackward, timerinfo.isrepeated) then
    return false
  end
  if not self:SetRundata(timerid, timerinfo.runtime, timerinfo.runstate) then
    return false
  end
  return true
end

function SSMgrClassMiniTimer:TickRunning(dtime)
  dtime = dtime / 1000
  if dtime <= 1 then
    self:TickRunningDeal(dtime)
  else
    local num = math.ceil(dtime)
    for i = 1, num do
      if 1 < dtime then
        dtime = dtime - 1
        self:TickRunningDeal(1)
      else
        self:TickRunningDeal(dtime)
      end
    end
  end
end

function SSMgrClassMiniTimer:TickRunningDeal(dtime)
  for timerid, timerinfo in pairs(self.datapool) do
    if timerinfo.runstate == SSMgrClassMiniTimer.RUNSTATE.PLAYING then
      local delta = timerinfo.isbackward and -dtime or dtime
      local prevtime = timerinfo.runtime
      local runtime = prevtime + delta
      timerinfo.runtime = 0 < runtime and runtime or 0
      if 0 < prevtime and runtime <= 0 then
        self:Trigger_TimerRunEnd(timerid)
        if timerinfo.isrepeated then
          self:Repeat(timerid, timerinfo)
        else
          self:Stop(timerid, timerinfo)
          self:Trigger_TimerRunChange(timerid)
        end
      elseif self:getRealRunTime(timerinfo) ~= timerinfo.triggertime then
        self:Trigger_TimerRunChange(timerid)
      end
    end
  end
end

function SSMgrClassMiniTimer:PlayBackward(timerid, begtime, isrepeated)
  if not self:SetConfig(timerid, begtime, true, isrepeated, true) then
    return false
  end
  return self:Play(timerid)
end

function SSMgrClassMiniTimer:PlayForward(timerid)
  if not self:SetConfig(timerid, 0, false, false, true) then
    return false
  end
  return self:Play(timerid)
end

function SSMgrClassMiniTimer:Play(timerid)
  if not self:IsAvailable(timerid) then
    return false
  end
  local timerinfo = self:GetData(timerid)
  if not timerinfo then
    return false
  end
  timerinfo.runstate = SSMgrClassMiniTimer.RUNSTATE.PLAYING
  self:SyncTimerFrame(timerid)
  return true
end

function SSMgrClassMiniTimer:Pause(timerid)
  local timerinfo = self:GetData(timerid)
  if timerinfo and timerinfo.runstate == SSMgrClassMiniTimer.RUNSTATE.PLAYING then
    timerinfo.runstate = SSMgrClassMiniTimer.RUNSTATE.PAUSE
    self:SyncTimerFrame(timerid)
    return true
  end
  return false
end

function SSMgrClassMiniTimer:Resume(timerid)
  local timerinfo = self:GetData(timerid)
  if timerinfo and timerinfo.runstate == SSMgrClassMiniTimer.RUNSTATE.PAUSE then
    timerinfo.runstate = SSMgrClassMiniTimer.RUNSTATE.PLAYING
    self:SyncTimerFrame(timerid)
    return true
  end
  return false
end

function SSMgrClassMiniTimer:Stop(timerid, timerinfo)
  timerinfo = timerinfo or self:GetData(timerid)
  if not timerinfo then
    return false
  end
  timerinfo.runstate = SSMgrClassMiniTimer.RUNSTATE.STOP
  timerinfo.runtime = 0
  self:SyncTimerFrame(timerid)
  return true
end

function SSMgrClassMiniTimer:Repeat(timerid, timerinfo)
  timerinfo = timerinfo or self:GetData(timerid)
  if not timerinfo or not timerinfo.isrepeated then
    return false
  end
  timerinfo.runtime = timerinfo.begtime
  self:SyncTimerFrame(timerid)
  self:Trigger_TimerRepeated(timerid)
  return true
end

function SSMgrClassMiniTimer:ShowTimerFrame(timerid, playerid, title)
  local timerinfo = self:GetData(timerid)
  if not timerinfo then
    return false
  end
  if self.timerShownPool.id == timerid then
    self.timerShownPool.title = title
    local players = self.timerShownPool.players or {}
    players[playerid] = true
    self.timerShownPool.players = players
  else
    self.timerShownPool = {
      id = timerid,
      title = title,
      players = {
        [playerid] = true
      }
    }
  end
  return self:SendShowTimerWnd(playerid, true, title, timerinfo)
end

function SSMgrClassMiniTimer:HideTimerFrame(timerid, playerid)
  if timerid then
    if self.timerShownPool.id == timerid then
      local players = self.timerShownPool.players or {}
      players[playerid] = nil
      if next(players) then
        self.timerShownPool.players = players
      else
        self.timerShownPool = {}
      end
    else
      return true
    end
  else
    self.timerShownPool = {}
  end
  return self:SendShowTimerWnd(playerid, false)
end

function SSMgrClassMiniTimer:SendShowTimerWnd(playerid, isshow, title, timerinfo)
  local tdata = {}
  local transtr, oldText = WorldStringTranslateMgr:splitProtoContent(title)
  if isshow and timerinfo then
    local wndrunmode = SSTIMER_RUNMODE and SSTIMER_RUNMODE.IDLE or 0
    if timerinfo.runstate == SSMgrClassMiniTimer.RUNSTATE.PLAYING then
      if timerinfo.isbackward then
        wndrunmode = SSTIMER_RUNMODE and SSTIMER_RUNMODE.DEC or 2
      else
        wndrunmode = SSTIMER_RUNMODE and SSTIMER_RUNMODE.INC or 1
      end
    end
    tdata = {
      time = timerinfo.runtime,
      title = oldText,
      wndrunmode = wndrunmode,
      translate = transtr
    }
  end
  playerid = tonumber(playerid)
  if ScriptSupportTask and playerid then
    return ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_SHOW_TIMERWND, tdata)
  end
  return false
end

function SSMgrClassMiniTimer:SyncTimerFrame(timerid)
  if self.timerShownPool.id ~= timerid then
    return
  end
  local title = self.timerShownPool.title
  local players = self.timerShownPool.players or {}
  local timerinfo = self:GetData(timerid)
  if timerinfo then
    for playerid, _ in pairs(players) do
      self:SendShowTimerWnd(playerid, true, title, timerinfo)
    end
  else
    for playerid, _ in pairs(players) do
      self:SendShowTimerWnd(playerid, false)
    end
    self.timerShownPool = {}
  end
end

function SSMgrClassMiniTimer:Trigger_TimerRunChange(timerid)
  local timerinfo = self:GetData(timerid)
  if not timerinfo then
    return
  end
  timerinfo.triggertime = self:getRealRunTime(timerinfo)
  local t_param = {
    timerid = timerid,
    timername = timerinfo.name,
    timertime = timerinfo.triggertime
  }
  local obevent = observer_event_init_timer(t_param)
  if obevent then
    scriptsupport.ss_trigger_event("minitimer.change", obevent)
  end
  self:SetAutoSave()
end

function SSMgrClassMiniTimer:Trigger_TimerRunEnd(timerid)
  local timerinfo = self:GetData(timerid)
  if not timerinfo then
    return
  end
  local t_param = {
    timerid = timerid,
    timername = timerinfo.name
  }
  local obevent = observer_event_init_timer(t_param)
  if obevent then
    scriptsupport.ss_trigger_event("minitimer.end", obevent)
  end
  self:SetAutoSave()
end

function SSMgrClassMiniTimer:Trigger_TimerRepeated(timerid)
  local timerinfo = self:GetData(timerid)
  if not timerinfo then
    return
  end
  local t_param = {
    timerid = timerid,
    timername = timerinfo.name
  }
  local obevent = observer_event_init_timer(t_param)
  if obevent then
    scriptsupport.ss_trigger_event("minitimer.repeat", obevent)
  end
  self:SetAutoSave()
end

function SSMgrClassMiniTimer:Save(owid)
  local buffer = {
    version = SSMgrClassMiniTimer._version,
    datas = self.datapool,
    wnddata = self.timerShownPool
  }
  return self:SaveData(owid, buffer)
end

function SSMgrClassMiniTimer:Load(owid, reset)
  if reset then
    return true
  end
  local buffer = self:LoadData(owid)
  if not buffer then
    return true
  end
  local ret = false
  local version = buffer.version
  local datas = buffer.datas
  local wnddata = buffer.wnddata
  if version and version == SSMgrClassMiniTimer._version then
    ret = self:LoadDatas100(datas, wnddata)
  end
  return ret
end

function SSMgrClassMiniTimer:LoadDatas100(datas, wnddata)
  if not datas or not wnddata then
    return false
  end
  local SSVarPool = SSMgrResource and SSMgrResource:GetVarPoolIns()
  if not SSVarPool then
    print("SS ERROR! mgr timer, var pool is not loaded!")
  end
  local vartype = SSClassVar.VARTYPE.TIMER
  self.datapool = {}
  for timerid, timerinfo in pairs(datas) do
    if SSVarPool:GetUnique(vartype, timerid) then
      self.datapool[timerid] = timerinfo
      self.curTimerid = math.max(self.curTimerid, timerid)
    end
  end
  local timerid = wnddata.id
  if timerid and datas[timerid] then
    self.timerShownPool = wnddata
  end
  return true
end

function SSMgrClassMiniTimer:OnPlayerEnter(playerid)
  local timerid = self.timerShownPool.id
  if not timerid then
    return
  end
  local players = self.timerShownPool.players or {}
  if not players[playerid] then
    return
  end
  local title = self.timerShownPool.title
  local timerinfo = self:GetData(timerid)
  if timerinfo then
    self:SendShowTimerWnd(playerid, true, title, timerinfo)
  end
end
