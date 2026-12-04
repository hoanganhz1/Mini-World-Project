if not class then
  return
end
return class.define("ApiGameRule", {
  constructor = function(self)
    self.wrapper = wrapper
    self.Mini = self.wrapper.stub
  end,
  get = function(self, key)
    return self.Mini.gamerule.getGameRuleValue(key)
  end,
  set = function(self, key, value)
    self.Mini.gamerule.setGameRuleValue(key, value)
  end,
  CurTime = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_CURTIME)
    end,
    set = function(self, val)
      self:set(GAMEMAKER_RULE.GMRULE_CURTIME, val)
    end
  },
  TimeLocked = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_TIMELOCKED)
    end,
    set = function(self, lock)
      self:set(GAMEMAKER_RULE.GMRULE_TIMELOCKED, lock)
    end
  },
  Weather = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_WEATHER)
    end,
    set = function(self, weather)
      self:set(GAMEMAKER_RULE.GMRULE_WEATHER, weather)
    end
  },
  MaxPlayers = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_MAXPLAYERS)
    end,
    set = function(self, setplayer)
      self:set(GAMEMAKER_RULE.GMRULE_MAXPLAYERS, setplayer)
    end
  },
  BlockDestroy = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_BLOCKDESTROY)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_BLOCKDESTROY, set)
    end
  },
  BlockPlace = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_BLOCKPLACE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_BLOCKPLACE, set)
    end
  },
  BlockUse = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_BLOCKUSE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_BLOCKUSE, set)
    end
  },
  GravityFactor = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_GRAVITYFACTOR)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_GRAVITYFACTOR, set)
    end
  },
  CameraDir = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_CAMERA)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_CAMERA, set)
    end
  },
  StartMode = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_STARTMODE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_STARTMODE, set)
    end
  },
  StartPlayers = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_STARTPLAYERS)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_STARTPLAYERS, set)
    end
  },
  TeamNum = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_TEAMNUM)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_TEAMNUM, set)
    end
  },
  AttackPlayerMode = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_ATTACKPLAYER)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_ATTACKPLAYER, set)
    end
  },
  EndTime = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_ENDTIME)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_ENDTIME, set)
    end
  },
  EndScore = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_ENDSCORE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_ENDSCORE, set)
    end
  },
  ScoreKillPlayer = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SCORE_KILLPLAYER)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SCORE_KILLPLAYER, set)
    end
  },
  ScoreKillMob = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SCORE_KILLMOB)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SCORE_KILLMOB, set)
    end
  },
  ScoreCollectStar = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SCORE_COLLECTSTAR)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SCORE_COLLECTSTAR, set)
    end
  },
  ReviveMode = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_REVIVE_MODE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_REVIVE_MODE, set)
    end
  },
  ReviveInvulnerable = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_REVIVE_INVULNERABLE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_REVIVE_INVULNERABLE, set)
    end
  },
  DisplayName = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_DISPLAY_NAME)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_DISPLAY_NAME, set)
    end
  },
  WinLoseEndTime = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_ENDTIME_WINLOSE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_ENDTIME_WINLOSE, set)
    end
  },
  SaveMode = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SAVEMODE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SAVEMODE, set)
    end
  },
  KillNotify = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_KILLNOTIFY)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_KILLNOTIFY, set)
    end
  },
  BgMusicMode = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_BGMUSICMODE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_BGMUSICMODE, set)
    end
  },
  MobGen = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_MOBGEN)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_MOBGEN, set)
    end
  },
  SpawnPtMode = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SPAWNPTMODE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SPAWNPTMODE, set)
    end
  },
  MinimapTeams = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_MINIMAP_TEAMS)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_MINIMAP_TEAMS, set)
    end
  },
  PlayerDieDrops = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_PLAYERDIE_DROPS)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_PLAYERDIE_DROPS, set)
    end
  },
  DisplayScore = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_DISPLAY_SCORE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_DISPLAY_SCORE, set)
    end
  },
  LifeNum = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_LIFE_NUM)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_LIFE_NUM, set)
    end
  },
  ShowSight = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SHOW_SIGHT)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SHOW_SIGHT, set)
    end
  },
  ScoreColorChange = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SCORE_COLORCHANGE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SCORE_COLORCHANGE, set)
    end
  },
  GPoisonSwitch = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_GPOISON_SWITCH)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_GPOISON_SWITCH, set)
    end
  },
  GPoisonSafeD0 = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_GPOISON_SAFE_D0)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_GPOISON_SAFE_D0, set)
    end
  },
  GPoisonSafeT0 = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_GPOISON_SAFE_T0)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_GPOISON_SAFE_T0, set)
    end
  },
  AllowMidwayJoin = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_ALLOW_MIDWAYJOIN)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_ALLOW_MIDWAYJOIN, set)
    end
  },
  LifeNumTeamShare = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_LIFENUM_TEAMSHARE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_LIFENUM_TEAMSHARE, set)
    end
  },
  ViewMode = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SET_VIEWMODE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SET_VIEWMODE, set)
    end
  },
  ViewType = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SET_VIEWTYPE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SET_VIEWTYPE, set)
    end
  },
  CountDown = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_COUNTDOWN)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_COUNTDOWN, set)
    end
  },
  ScoreResetRound = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_SCORERESETROUND)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_SCORERESETROUND, set)
    end
  },
  ResetScore = {
    get = function(self)
      return self:get(GAMEMAKER_RULE.GMRULE_RESETSCORE)
    end,
    set = function(self, set)
      self:set(GAMEMAKER_RULE.GMRULE_RESETSCORE, set)
    end
  }
}, class.Base)
