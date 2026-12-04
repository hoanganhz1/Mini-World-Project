if not class then
  return
end
return class.define("GameRule", {
  getGameRuleValue = function(self, ruleId)
    if type(ruleId) ~= "number" then
      return 0
    end
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return 0
    end
    local val = 0
    if WorldMgr and WorldMgr.getGameRuleValue ~= nil then
      val = WorldMgr:getGameRuleValue(ruleId, val)
    end
    return val
  end,
  setGameRuleValue = function(self, ruleId, val)
    if type(ruleId) ~= "number" then
      return
    end
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return
    end
    if WorldMgr and WorldMgr.setGameRuleValue ~= nil then
      WorldMgr:setGameRuleValue(ruleId, val)
    end
  end,
  setCurTime = function(self, curtime)
    self:setGameRuleValue(GMRULE_CURTIME, curtime)
  end,
  getCurTime = function(self)
    return self:getGameRuleValue(GMRULE_CURTIME)
  end,
  setTimLocked = function(self, lock)
    self:setGameRuleValue(GMRULE_TIMELOCKED, lock)
  end,
  getTimLocked = function(self)
    return self:getGameRuleValue(GMRULE_TIMELOCKED)
  end,
  setWeather = function(self, weather)
    self:setGameRuleValue(GMRULE_WEATHER, weather)
  end,
  getWeather = function(self)
    return self:getGameRuleValue(GMRULE_WEATHER)
  end,
  setMaxPlayers = function(self, maxplayer)
    self:setGameRuleValue(GMRULE_MAXPLAYERS, maxplayer)
  end,
  getMaxPlayers = function(self)
    return self:getGameRuleValue(GMRULE_MAXPLAYERS)
  end,
  setBlockDestroy = function(self, enableflag)
    self:setGameRuleValue(GMRULE_BLOCKDESTROY, enableflag)
  end,
  getBlockDestroy = function(self)
    return self:getGameRuleValue(GMRULE_BLOCKDESTROY)
  end,
  setBlockPlace = function(self, enableflag)
    self:setGameRuleValue(GMRULE_BLOCKPLACE, enableflag)
  end,
  getBlockPlace = function(self)
    return self:getGameRuleValue(GMRULE_BLOCKPLACE)
  end,
  setBlockUse = function(self, enableflag)
    self:setGameRuleValue(GMRULE_BLOCKUSE, enableflag)
  end,
  getBlockUse = function(self)
    return self:getGameRuleValue(GMRULE_BLOCKUSE)
  end,
  setGravityFactor = function(self, enableflag)
    self:setGameRuleValue(GMRULE_GRAVITYFACTOR, enableflag)
  end,
  getGravityFactor = function(self)
    return self:getGameRuleValue(GMRULE_GRAVITYFACTOR)
  end,
  setCamera = function(self, set)
    self:setGameRuleValue(GMRULE_CAMERA, set)
  end,
  getCamera = function(self)
    return self:getGameRuleValue(GMRULE_CAMERA)
  end,
  setStartMode = function(self, set)
    self:setGameRuleValue(GMRULE_STARTMODE, set)
  end,
  getStartMode = function(self)
    return self:getGameRuleValue(GMRULE_STARTMODE)
  end,
  setStartPlayers = function(self, num)
    self:setGameRuleValue(GMRULE_STARTPLAYERS, num)
  end,
  getStartPlayers = function(self)
    return self:getGameRuleValue(GMRULE_STARTPLAYERS)
  end,
  setTeamNum = function(self, num)
    self:setGameRuleValue(GMRULE_TEAMNUM, num)
  end,
  getTeamNum = function(self)
    return self:getGameRuleValue(GMRULE_TEAMNUM)
  end,
  setAttackPlayerMode = function(self, mode)
    self:setGameRuleValue(GMRULE_ATTACKPLAYER, mode)
  end,
  getAttackPlayerMode = function(self)
    return self:getGameRuleValue(GMRULE_ATTACKPLAYER)
  end,
  setEndTime = function(self, endtime)
    self:setGameRuleValue(GMRULE_ENDTIME, endtime)
  end,
  getEndTime = function(self)
    return self:getGameRuleValue(GMRULE_ENDTIME)
  end,
  setEndScore = function(self, endscore)
    self:setGameRuleValue(GMRULE_ENDSCORE, endscore)
  end,
  getEndScore = function(self)
    return self:getGameRuleValue(GMRULE_ENDSCORE)
  end,
  setScoreKillPlayer = function(self, score)
    self:setGameRuleValue(GMRULE_SCORE_KILLPLAYER, score)
  end,
  getScoreKillPlayer = function(self)
    return self:getGameRuleValue(GMRULE_SCORE_KILLPLAYER)
  end,
  setScoreKillMob = function(self, score)
    self:setGameRuleValue(GMRULE_SCORE_KILLMOB, score)
  end,
  getScoreKillMob = function(self)
    return self:getGameRuleValue(GMRULE_SCORE_KILLMOB)
  end,
  setScoreCollectStar = function(self, score)
    self:setGameRuleValue(GMRULE_SCORE_COLLECTSTAR, score)
  end,
  getScoreCollectStar = function(self)
    return self:getGameRuleValue(GMRULE_SCORE_COLLECTSTAR)
  end,
  setReviveMode = function(self, mode)
    self:setGameRuleValue(GMRULE_REVIVE_MODE, mode)
  end,
  getReviveMode = function(self)
    return self:getGameRuleValue(GMRULE_REVIVE_MODE)
  end,
  setReviveInvulnerable = function(self, set)
    self:setGameRuleValue(GMRULE_REVIVE_INVULNERABLE, set)
  end,
  getReviveInvulnerable = function(self)
    return self:getGameRuleValue(GMRULE_REVIVE_INVULNERABLE)
  end,
  setDisplayName = function(self, mode)
    self:setGameRuleValue(GMRULE_DISPLAY_NAME, mode)
  end,
  getDisplayName = function(self)
    return self:getGameRuleValue(GMRULE_DISPLAY_NAME)
  end,
  setWinLoseEndTime = function(self, mode)
    self:setGameRuleValue(GMRULE_ENDTIME_WINLOSE, mode)
  end,
  getWinLoseEndTime = function(self)
    return self:getGameRuleValue(GMRULE_ENDTIME_WINLOSE)
  end,
  setSaveMode = function(self, mode)
    self:setGameRuleValue(GMRULE_SAVEMODE, mode)
  end,
  getSaveMode = function(self)
    return self:getGameRuleValue(GMRULE_SAVEMODE)
  end,
  setKillNotify = function(self, set)
    self:setGameRuleValue(GMRULE_KILLNOTIFY, set)
  end,
  getKillNotify = function(self)
    return self:getGameRuleValue(GMRULE_KILLNOTIFY)
  end,
  setBgMusicMode = function(self, set)
    self:setGameRuleValue(GMRULE_BGMUSICMODE, set)
  end,
  getBgMusicMode = function(self)
    return self:getGameRuleValue(GMRULE_BGMUSICMODE)
  end,
  setMobGen = function(self, set)
    self:setGameRuleValue(GMRULE_MOBGEN, set)
  end,
  getMobGen = function(self)
    return self:getGameRuleValue(GMRULE_MOBGEN)
  end,
  setSpawnPtMode = function(self, set)
    self:setGameRuleValue(GMRULE_SPAWNPTMODE, set)
  end,
  getSpawnPtMode = function(self)
    return self:getGameRuleValue(GMRULE_SPAWNPTMODE)
  end,
  setMinimapTeams = function(self, set)
    self:setGameRuleValue(GMRULE_MINIMAP_TEAMS, set)
  end,
  getMinimapTeams = function(self)
    return self:getGameRuleValue(GMRULE_MINIMAP_TEAMS)
  end,
  setPlayerDieDrops = function(self, set)
    self:setGameRuleValue(GMRULE_PLAYERDIE_DROPS, set)
  end,
  getPlayerDieDrops = function(self)
    return self:getGameRuleValue(GMRULE_PLAYERDIE_DROPS)
  end,
  setDisplayScore = function(self, set)
    self:setGameRuleValue(GMRULE_DISPLAY_SCORE, set)
  end,
  getDisplayScore = function(self)
    return self:getGameRuleValue(GMRULE_DISPLAY_SCORE)
  end,
  setLifeNum = function(self, lifenum)
    self:setGameRuleValue(GMRULE_LIFE_NUM, lifenum)
  end,
  getLifeNum = function(self)
    return self:getGameRuleValue(GMRULE_LIFE_NUM)
  end,
  setShowSight = function(self, show)
    self:setGameRuleValue(GMRULE_SHOW_SIGHT, show)
  end,
  getShowSight = function(self)
    return self:getGameRuleValue(GMRULE_SHOW_SIGHT)
  end,
  setScoreColorChange = function(self, score)
    self:setGameRuleValue(GMRULE_SCORE_COLORCHANGE, score)
  end,
  getScoreColorChange = function(self)
    return self:getGameRuleValue(GMRULE_SCORE_COLORCHANGE)
  end,
  setGPoisonSwitch = function(self, set)
    self:setGameRuleValue(GMRULE_GPOISON_SWITCH, set)
  end,
  getGPoisonSwitch = function(self)
    return self:getGameRuleValue(GMRULE_GPOISON_SWITCH)
  end,
  setGPoisonSafeD0 = function(self, val)
    self:setGameRuleValue(GMRULE_GPOISON_SAFE_D0, val)
  end,
  getGPoisonSafeD0 = function(self)
    return self:getGameRuleValue(GMRULE_GPOISON_SAFE_D0)
  end,
  setGPoisonSafeT0 = function(self, val)
    self:setGameRuleValue(GMRULE_GPOISON_SAFE_T0, val)
  end,
  getGPoisonSafeT0 = function(self)
    return self:getGameRuleValue(GMRULE_GPOISON_SAFE_T0)
  end,
  setAllowMidwayJoin = function(self, set)
    self:setGameRuleValue(GMRULE_ALLOW_MIDWAYJOIN, set)
  end,
  getAllowMidwayJoin = function(self)
    return self:getGameRuleValue(GMRULE_ALLOW_MIDWAYJOIN)
  end,
  setLifeNumTeamShare = function(self, set)
    self:setGameRuleValue(GMRULE_LIFENUM_TEAMSHARE, set)
  end,
  getLifeNumTeamShare = function(self)
    return self:getGameRuleValue(GMRULE_LIFENUM_TEAMSHARE)
  end,
  setViewMode = function(self, set)
    self:setGameRuleValue(GMRULE_SET_VIEWMODE, set)
  end,
  getViewMode = function(self)
    return self:getGameRuleValue(GMRULE_SET_VIEWMODE)
  end,
  setViewType = function(self, set)
    self:setGameRuleValue(GMRULE_SET_VIEWTYPE, set)
  end,
  getViewType = function(self)
    return self:getGameRuleValue(GMRULE_SET_VIEWTYPE)
  end,
  setCountDown = function(self, val)
    self:setGameRuleValue(GMRULE_COUNTDOWN, val)
  end,
  getCountDown = function(self)
    return self:getGameRuleValue(GMRULE_COUNTDOWN)
  end,
  setScoreResetRound = function(self, set)
    self:setGameRuleValue(GMRULE_SCORERESETROUND, set)
  end,
  getScoreResetRound = function(self)
    return self:getGameRuleValue(GMRULE_SCORERESETROUND)
  end,
  setResetScore = function(self, score)
    self:setGameRuleValue(GMRULE_RESETSCORE, score)
  end,
  getResetScore = function(self)
    return self:getGameRuleValue(GMRULE_RESETSCORE)
  end
}, class.ServiceBase)
