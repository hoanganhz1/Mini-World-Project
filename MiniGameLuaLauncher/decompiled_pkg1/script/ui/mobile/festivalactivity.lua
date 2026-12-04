FesivialActivity = {}

function FesivialActivity:InitConfig(config)
  if not config or not config.festivalActivities then
    return
  end
  self.configMidAutumn = config.festivalActivities.activities[1]
end

function FesivialActivity:GetMidAutumnConfig()
  return self.configMidAutumn
end

function FesivialActivity:MidAutumnIsOpened()
  if not (self.configMidAutumn and self.configMidAutumn.startTime) or not self.configMidAutumn.endTime then
    return false
  end
  local curTime = getServerTime()
  if curTime >= self.configMidAutumn.startTime and curTime <= self.configMidAutumn.endTime then
    return true
  end
  return false
end

local haveShownTiangouNightTip = false

function FesivialActivity:OnEnterGame()
  haveShownTiangouNightTip = false
  threadpool:work(function()
    while true do
      threadpool:wait(0.05)
      if not (ClientCurGame and ClientCurGame:isInGame() and WorldMgr and WorldMgr:getWorld(0)) or not FesivialActivity:IsSurviveMode() then
        FesivialActivity.tiangouRunningEnv = nil
        break
      end
      while true do
        if WorldMgr:getWorld(0):isRemoteMode() then
          break
        end
        local curDay = math.floor(WorldMgr:getDayNightTime() / 24000) + 1
        local config = FesivialActivity:GetMidAutumnConfig()
        if not (FesivialActivity:MidAutumnIsOpened() and config.tengo) or WorldMgr:getWorld(0):IsVacantBossExist() then
          FesivialActivity:StopTiangou()
          break
        end
        if not self.tiangouData then
          break
        end
        if self.tiangouData.start then
          if not FesivialActivity.tiangouRunningEnv then
            FesivialActivity.tiangouRunningEnv = FesivialActivity:CreateTiangouRunningEnv()
            FesivialActivity.tiangouRunningEnv:Start()
            break
          end
          FesivialActivity.tiangouRunningEnv:Update()
          break
        end
        local rdm = math.random(config.tengoConfig.range[1], config.tengoConfig.range[2])
        local lastDay = self.tiangouData.lastDay
        if lastDay == 0 then
          lastDay = rdm
          self.tiangouData.lastDay = lastDay
        end
        if lastDay ~= 0 and curDay >= lastDay and WorldMgr:getHours() >= 18 and not haveShownTiangouNightTip then
          haveShownTiangouNightTip = true
          ShowGameTips(GetS(86012))
          FestivalMgr:sendTiangouContext(-1, 86012, "sky/moon_phases01.png", false, false)
          if not (WorldMgr and WorldMgr:getWorld(0) and WorldMgr:getWorld(0):getRenderer()) or not WorldMgr:getWorld(0):getRenderer():getSky() then
          else
            WorldMgr:getWorld(0):getRenderer():getSky():setMoonPhaseRes("sky/moon_phases01.png")
            WorldMgr:getWorld(0):SetDefaultControlMoonPhase(false)
            WorldMgr:getWorld(0):getRenderer():getSky():setMoonPhase(-1)
          end
        end
        if lastDay ~= 0 and curDay >= lastDay and WorldMgr:getHours() >= self.configMidAutumn.tengoConfig.startHour then
          FesivialActivity.tiangouRunningEnv = FesivialActivity:CreateTiangouRunningEnv()
          FesivialActivity.tiangouRunningEnv:Start()
        end
        if FesivialActivity.tiangouRunningEnv and curDay >= self.tiangouData.lastDay then
          self.tiangouData.lastDay = curDay + rdm
        end
        break
      end
    end
  end)
end

local backPhaseTick = 10

function FesivialActivity:CreateTiangouRunningEnv()
  local curDay = math.floor(WorldMgr:getDayNightTime() / 24000) + 1
  if not self.tiangouData.start then
    self.tiangouData.start = true
    self.tiangouData.tiangouTime = WorldMgr:getDayNightTime()
    self.tiangouData.tiangouStatus = 0
    self.tiangouData.lastDay = curDay
  end
  GetMusicManager():PlaySound2D("sounds/ent/3407/howl.ogg")
  FestivalMgr:sendTiangouContext(0, 0, "sky/moon_phases01.png", false, true)
  local tiangouEnv = {
    Start = function(self)
      GetMusicManager():PlayMusic("sounds/music/tiangoushiyue.ogg")
      haveShownTiangouNightTip = true
    end,
    Update = function(self)
      if WorldMgr:getHours() >= 6 and WorldMgr:getHours() < 18 then
        ShowGameTips(GetS(86014))
        FesivialActivity:EndTiangou(86014)
        return
      end
      local phase = 0
      if FesivialActivity.tiangouData.tiangouStatus == 1 then
        phase = FesivialActivity.tiangouData.endphase - (WorldMgr:getDayNightTime() - FesivialActivity.tiangouData.tiangouTime) / backPhaseTick
        phase = phase + 1
        if phase <= 0 then
          phase = 0
          FestivalMgr:sendTiangouPrize()
          FesivialActivity:EndTiangou(0)
          ShowGameTips(GetS(86013))
          FestivalMgr:sendTiangouContext(phase, 86013, "", false, false)
          return
        end
        FestivalMgr:sendTiangouContext(phase, 0, "", false)
      else
        phase = (WorldMgr:getDayNightTime() - FesivialActivity.tiangouData.tiangouTime) / FesivialActivity:GetMidAutumnConfig().tengoConfig.phaseTick
        phase = phase - FesivialActivity.tiangouData.explodeTimes
        if 6 <= phase then
          phase = 6
        end
        if phase <= 0 then
          phase = 0
        end
        FestivalMgr:sendTiangouContext(phase, 0, "", false)
      end
      if not (WorldMgr and WorldMgr:getWorld(0) and WorldMgr:getWorld(0):getRenderer()) or not WorldMgr:getWorld(0):getRenderer():getSky() then
        return
      end
      WorldMgr:getWorld(0):getRenderer():getSky():setMoonPhase(phase)
      WorldMgr:getWorld(0):getEnviroment():resetRainThunder()
      WorldMgr:getWorld(0):getEnviroment():setCurWeather(0)
    end
  }
  if not (WorldMgr and WorldMgr:getWorld(0) and WorldMgr:getWorld(0):getRenderer()) or not WorldMgr:getWorld(0):getRenderer():getSky() then
    return tiangouEnv
  end
  WorldMgr:getWorld(0):getRenderer():getSky():setMoonPhaseRes("sky/moon_phases01.png")
  WorldMgr:getWorld(0):SetDefaultControlMoonPhase(false)
  WorldMgr:getWorld(0):getEnviroment():resetRainThunder()
  WorldMgr:getWorld(0):getEnviroment():setDark(true)
  WorldMgr:getWorld(0):getEnviroment():setCurWeather(0)
  return tiangouEnv
end

function FesivialActivity:StopTiangou()
  haveShownTiangouNightTip = false
  if self.tiangouData and self.tiangouData.start and self.tiangouData.tiangouStatus == 0 then
    self.tiangouData.tiangouStatus = 1
    self.tiangouData.endphase = math.floor((WorldMgr:getDayNightTime() - FesivialActivity.tiangouData.tiangouTime) / FesivialActivity:GetMidAutumnConfig().tengoConfig.phaseTick)
    self.tiangouData.tiangouTime = WorldMgr:getDayNightTime()
  end
end

function FesivialActivity:EndTiangou(strID)
  haveShownTiangouNightTip = false
  if not self.tiangouData.start then
    return
  end
  strID = strID or 0
  FesivialActivity.tiangouRunningEnv = nil
  self.tiangouData.start = false
  self.tiangouData.explodeTimes = 0
  if strID ~= -1 then
    FestivalMgr:sendTiangouContext(0, strID, "sky/moon_phases0.png", false, false)
  end
  GetMusicManager():PlaySound2D("sounds/ent/3407/howl.ogg", 1)
  if not (WorldMgr and WorldMgr:getWorld(0) and WorldMgr:getWorld(0):getRenderer()) or not WorldMgr:getWorld(0):getRenderer():getSky() then
    return
  end
  WorldMgr:getWorld(0):getRenderer():getSky():setMoonPhaseRes("sky/moon_phases0.png")
  WorldMgr:getWorld(0):SetDefaultControlMoonPhase(true)
  MusicFrequency = -1
end

function FesivialActivity:LoadTianGouData(data)
  if not data or not data.tiangouData then
    self.tiangouData = {
      start = false,
      tiangouTime = 0,
      tiangouStatus = 0,
      lastDay = 0,
      explodeTimes = 0,
      endphase = 0
    }
  else
    self.tiangouData = data.tiangouData
  end
end

function FesivialActivity:GetTiangouData()
  return self.tiangouData
end

function FesivialActivity:OnFireworkExplode()
  if self.tiangouData.start then
    self.tiangouData.explodeTimes = self.tiangouData.explodeTimes + 1
    if self.tiangouData.explodeTimes >= self.configMidAutumn.tengoConfig.exploedTimes then
      self:StopTiangou()
    end
  end
end

function FesivialActivity:IsSurviveMode()
  if not WorldMgr then
    return false
  end
  return WorldMgr:isFreeMode() or WorldMgr:isExtremityMode() or WorldMgr:isSurviveMode()
end

function ActorFirework_onExplode()
  FesivialActivity:OnFireworkExplode()
end

function TiangouPrize(player, playerAttribute, backpack)
  playerAttribute:addExp(300)
  player:gainItems(11904, 3)
  local x, y, z = player:getPosition(0, 0, 0)
  player:getWorld():getEffectMgr():playParticleEffectAsync("particles/916_experience_1.ent", x, y, z, 50, 0, 0, true)
end

function FesivialActivity:OnLeaveGame()
  FestivalMgr:sendTiangouContext(0, 0, "", false, false)
  self.tiangouData = nil
end

function FesivialActivity:TonightIsTiangou()
  return haveShownTiangouNightTip
end

function HandleTiangouUpdate(tiangouStart)
  haveShownTiangouNightTip = tiangouStart
  if tiangouStart then
    GetMusicManager():PlayMusic("sounds/music/tiangoushiyue.ogg")
  else
    GetMusicManager():PlaySound2D("sounds/ent/3407/howl.ogg", 1)
    MusicFrequency = -1
  end
end

function FesivialActivity:OnPlayerJoinGame(playerUin)
  if self.tiangouData.start then
    local phase = 0
    if self.tiangouData.tiangouStatus == 1 then
    else
      FestivalMgr:sendTiangouContext(0, 0, "sky/moon_phases01.png", false, true)
    end
  end
end

function UpdateRiddleBird()
  if FesivialActivity:MidAutumnIsOpened() and FesivialActivity:IsSurviveMode() and FesivialActivity:GetMidAutumnConfig().riddleBird then
    if CurMainPlayer and CurMainPlayer.GetPickActor and CurMainPlayer:GetPickActor() and CurMainPlayer:GetPickActor():getDefID() == 3897 and not GetInst("MiniUIManager"):GetUI("MiniUIRiddlesMain") then
      getglobal("PlayMainFrameInteractHint"):Show()
    else
      getglobal("PlayMainFrameInteractHint"):Hide()
    end
  end
end
