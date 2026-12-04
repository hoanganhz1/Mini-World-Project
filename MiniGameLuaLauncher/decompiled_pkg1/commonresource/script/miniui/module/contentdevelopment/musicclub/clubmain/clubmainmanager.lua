local clubMainManager = Class("clubMainManager")
local clubMainManagerinstance

function clubMainManager:GetInst()
  if clubMainManagerinstance == nil then
    clubMainManagerinstance = ClassList.clubMainManager.instance()
  end
  return clubMainManagerinstance
end

function clubMainManager:Init()
  self.fractions = {}
  self.currentActQueque = {}
  self.timeLeft = 0
  self.currentPoint = 0
  self.currentNoteindex = 0
  self.coolTimerGid = 0
  self.mainTimer = 0
  self.pointTimer = 0
  self.RemoveTimer = 0
  self.LastTimer = 0
  self.timeRight = 0
  self.headLenth = 10
  self.pointLenth = 5
  self.pointNum = 8
  self.noteLenth = 3
  self.noteInterval = 0.5
  self.noteIntervalmin = 5
  self.noteIntervalmax = 8
  self.timerlenth = 0
  self.goodLenth = 1
  self.greatLenth = 1
  self.perfectLenth = 1
  self.missLenth = 1
  self.start = false
  self.enterUins = {}
  self.thendcall = 0
  self.AllPoints = {}
  self.ExitWorld = true
  self.leavefraction = 0
end

function clubMainManager:SetLeavefraction()
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    self.leavefraction = GetInst("MiniUIManager"):GetCtrl("clubMain").model:GetFraction()
  end
end

function clubMainManager:ResetLeavefraction()
  self.leavefraction = 0
end

function clubMainManager:GetLeavefraction()
  return self.leavefraction
end

function clubMainManager:EntWorldInit()
  if self.mainTimer > 0 then
    threadpool:kick(self.mainTimer)
  end
  self.mainTimer = 0
  if 0 < self.pointTimer then
    threadpool:kick(self.pointTimer)
  end
  self.pointTimer = 0
  if 0 < self.RemoveTimer then
    threadpool:kick(self.RemoveTimer)
  end
  self.RemoveTimer = 0
  self.start = false
  self.ExitWorld = true
  self.enterUins = {}
  self.AllPoints = {}
end

function clubMainManager:AddEnertUin(uin)
  if not self:IsInArray(self.enterUins, uin) then
    table.insert(self.enterUins, uin)
  end
end

function clubMainManager:GetEnterUins()
  return table_tostring(self.enterUins)
end

function clubMainManager:RemoveEnterUin(uin)
  for k, v in ipairs(self.enterUins) do
    if v == uin then
      table.remove(self.enterUins, k)
      return true
    end
  end
  return false
end

function clubMainManager:GetRunType()
  return self.start
end

function clubMainManager:GetPointCount(lenth, interval, headleanth)
  local remainder = 0
  local pointcount = 0
  local realleanth = lenth / 1000
  local templenth = realleanth - 2 * headleanth
  remainder = templenth % interval
  pointcount = math.modf(templenth / interval)
  return pointcount, remainder, templenth
end

function clubMainManager:isRemoteMode()
  if AccountManager and AccountManager:getMultiPlayer() == 2 then
    return true
  end
  return GetRecordPkgManager():isRecordPlaying()
end

function clubMainManager:isSyncData()
  local mode = GetInst("MiniClubPlayerManager"):GetGameMode()
  if 3 == mode then
    return true
  elseif 2 == mode then
    return true
  end
  return false
end

function clubMainManager:StartPlayMusic(lenth)
  if self.start then
    return
  end
  local mode = GetInst("MiniClubPlayerManager"):GetGameMode()
  if 3 == mode then
    if GetClientInfo():isPureServer() == true then
      if 0 == #self.enterUins then
      end
    else
      return
    end
  elseif 2 == mode then
    if not IsRoomOwner() then
      return
    elseif 0 == #self.enterUins then
    end
  elseif not (1 == mode and DealMusicClubIns) or not DealMusicClubIns:isInClubArea() then
  end
  self.start = true
  self.ExitWorld = false
  self.currentAllPoint, self.currentRemainder, self.timerlenth = self:GetPointCount(lenth, self.pointLenth, self.headLenth)
  self.timeRight = self.currentRemainder + self.headLenth
  self.AllPoints = self:GetAllPointInfo(self.currentAllPoint, self.pointNum, self.noteIntervalmin, self.noteIntervalmax)
  self.currentPoint = 1
  self.currentNoteindex = 1
  self.timeLeft = self.headLenth
  self.currentPlayLenth = lenth
  self.fractions = {}
  if self:isSyncData() and MusicClubSyncIns then
    MusicClubSyncIns:HostSendStart()
  end
  if not GetClientInfo():isPureServer() and GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):SetStart()
  end
  self.coolTimerGid = threadpool:timer(self.timeLeft, 1, function()
    self.timeLeft = self.timeLeft - 1
    if self:isSyncData() and MusicClubSyncIns then
      MusicClubSyncIns:HostSendTime(self.timeLeft)
    end
    if not GetClientInfo():isPureServer() and GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
      GetInst("MiniUIManager"):GetCtrl("clubMain"):ShowTime(self.timeLeft)
    end
    if self.timeLeft <= 0 then
      if 0 < self.coolTimerGid then
        self.coolTimerGid = 0
      end
      self:StarProduce(self.currentPlayLenth)
    end
  end, nil)
end

function clubMainManager:StarProduce(lenth)
  self:PointProduce()
  
  local function tickcall()
    self.currentPoint = self.currentPoint + 1
    self:PointProduce()
  end
  
  local function endcall()
    self.mainTimer = 0
    
    local function tendCall()
      self.thendcall = 0
      self:EndCallFunction()
    end
    
    self.thendcall = threadpool:timer(self.noteLenth, self.noteLenth, nil, tendCall)
    
    local function LastTimerTick()
      if self.LastTimer == 0 or 0 < self.coolTimerGid then
        return
      end
      self.timeRight = self.timeRight - 1
      if self.timeRight <= self.headLenth then
        if self:isSyncData() and MusicClubSyncIns then
          MusicClubSyncIns:HostSendLastTime(self.timeRight)
        end
        if not GetClientInfo():isPureServer() and GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
          print("local LastTime", self.timeRight)
          MusicClubLastTime(self.timeRight)
        end
      end
    end
    
    local function LattimerEnd()
      if self.LastTimer > 0 then
        self.LastTimer = 0
      end
    end
    
    if MiniClubMusicIns and MiniClubMusicIns.GetNextMusicId then
      local nextMusicId = MiniClubMusicIns:GetNextMusicId()
      if nextMusicId and 0 < nextMusicId then
        self.LastTimer = threadpool:timer(self.timeRight, 1, LastTimerTick, LattimerEnd)
      end
    end
  end
  
  self.mainTimer = threadpool:timer(self.timerlenth, self.pointLenth, tickcall, endcall)
end

function clubMainManager:EndCallFunction()
  self.start = false
  if self:isSyncData() and MusicClubSyncIns then
    MusicClubSyncIns:HostSendStop()
  end
  
  local function tendcall()
    if #self.fractions > 1 then
      table.sort(self.fractions, function(a, b)
        return a.fraction > b.fraction
      end)
    end
    local locfraction = table_tostring(self.fractions)
    if self:isSyncData() and MusicClubSyncIns then
      MusicClubSyncIns:HostSendFractions(locfraction)
    end
    if not GetClientInfo():isPureServer() and GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
      GetInst("MiniUIManager"):GetCtrl("clubMain"):ShowFraction(locfraction, MusicClubGetDataSet())
    end
  end
  
  if not GetClientInfo():isPureServer() then
    self:ResetLeavefraction()
    if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
      GetInst("MiniUIManager"):GetCtrl("clubMain"):SetStop()
      local fraction = GetInst("MiniUIManager"):GetCtrl("clubMain").model:GetFraction()
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      if not IsIgnoreReplace(nickName, {CheckMiniAccountNick = true}) then
        nickName = ReplaceFilterString(nickName)
      end
      self:AddFraction(uin, fraction, nickName)
    end
  end
  local ttimer = threadpool:timer(3, 3, nil, tendcall)
end

function clubMainManager:AddFraction(uin, fraction, name)
  if self.fractions and #self.fractions > 0 then
    for k, v in ipairs(self.fractions) do
      if v.uin == uin then
        self.fractions[k].fraction = fraction
        return
      end
    end
  end
  local var = {}
  var.uin = uin
  var.fraction = fraction
  var.name = name
  table.insert(self.fractions, var)
end

function clubMainManager:PointProduce()
  local function workfun()
    local tempvar = {}
    
    if self.currentPoint > #self.AllPoints then
      return
    end
    local index = self.currentPoint
    for i = 1, self.pointNum do
      tempvar = self.AllPoints[index][i]
      if self:isSyncData() and MusicClubSyncIns then
        MusicClubSyncIns:HostSendPoint(tempvar.point, i, tempvar.pointindex)
      end
      if not GetClientInfo():isPureServer() and GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
        GetInst("MiniUIManager"):GetCtrl("clubMain"):PlayAction(tempvar.point, i, tempvar.pointindex)
      end
      if i < self.pointNum then
        threadpool:wait(tempvar.delay)
      end
      if self.ExitWorld then
        return
      end
    end
  end
  
  local type, errinfo = threadpool:work(workfun)
  if not type then
    print("errinfo", errinfo)
    threadpool:add_thread(10)
    type, errinfo = threadpool:work(workfun)
    if not type then
      print("errinfo2", errinfo)
    end
  end
end

function clubMainManager:GetAllPointInfo(count, countnum, delaymin, delayMax)
  local result = {}
  for i = 1, count do
    local tempvar = {}
    local count = countnum / 4
    local temp = countnum % 4
    for k = 1, count do
      local var = self:GetRandom(1, 4, 4, i + k)
      for j = 1, 4 do
        local notinfo = {}
        local delay = self:GetRandom(delaymin, delayMax, 1, k + j)
        notinfo.point = i
        notinfo.pointindex = var[j]
        notinfo.delay = delay[1] / 10
        table.insert(tempvar, notinfo)
      end
    end
    local var = {}
    if 0 < temp then
      var = self:GetRandom(1, 4, temp, i)
    end
    for k = 1, temp do
      local notinfo = {}
      local delay = self:GetRandom(delaymin, delayMax, 1, i + k)
      notinfo.point = i
      notinfo.pointindex = var[k]
      notinfo.delay = delay[1] / 10
      table.insert(tempvar, notinfo)
    end
    table.insert(result, tempvar)
  end
  return result
end

function clubMainManager:GetRandom(min, max, n, random)
  if n > max - min + 1 then
    return {}
  end
  local t = {}
  local l = {}
  for i = min, max do
    table.insert(t, i)
  end
  local count = max - min + 1
  local rand = 0
  if not random then
    rand = tostring(os.time()):reverse():sub(1, 7)
  else
    local temp = tostring(os.time()) + tostring(random)
    rand = tostring(temp):reverse():sub(1, 7)
  end
  math.randomseed(rand)
  local r = 0
  for i = 1, count do
    local temp = math.random(1, count)
    while temp == r do
      temp = math.random(1, count)
    end
    r = temp
    table.insert(l, r)
    t[i], t[r] = t[r], t[i]
  end
  local result = {}
  if n == count then
    result = t
  else
    for i = 1, n do
      table.insert(result, t[i])
    end
  end
  return result
end

function clubMainManager:IsInArray(t, val)
  if t and 0 < #t then
    for _, v in ipairs(t) do
      if v == val then
        return true
      end
    end
  end
  return false
end
