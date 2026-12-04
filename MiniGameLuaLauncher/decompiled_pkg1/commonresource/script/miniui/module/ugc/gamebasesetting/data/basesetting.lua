local utils = GameBaseSettingUtils
local ruleId = utils.RuleId
local uiType = utils.UIType
local detailView = utils.DetailView

local function setRuleValue(ruleId, optionId, value)
  value = value or 0
  optionId = optionId or 0
  CurWorld:setGameRule(ruleId, optionId, value)
end

local function getRuleValue(ruleId, optionId, value)
  value = value or 0
  optionId = optionId or 0
  optionId, value = CurWorld:getRuleOptionID(ruleId, optionId, value)
  return optionId, value
end

local function setCustomRuleValue(ruleId, bopen, teamid)
  teamid = teamid or -1
  bopen = bopen or false
  local gameRule = WorldMgr:getGameMakerManager()
  if gameRule then
    gameRule:setCustomFuncState(ruleId, bopen, teamid)
  end
end

local function getCustomRuleValue(ruleId, teamid)
  teamid = teamid or -1
  local gameRule = WorldMgr:getGameMakerManager()
  if gameRule then
    return gameRule:getCustomFuncState(ruleId, teamid)
  end
  return false
end

local function setPlayerAttr(ruleId, value, teamid)
  teamid = teamid or -1
  value = value or 0
  local gameRule = WorldMgr:getGameMakerManager()
  if gameRule then
    gameRule:setPlayerBaseAttr(ruleId, value, teamid)
  end
  return 0
end

local function getPlayerAttr(ruleId, teamid)
  teamid = teamid or -1
  local gameRule = WorldMgr:getGameMakerManager()
  if gameRule then
    return gameRule:getPlayerBaseAttr(ruleId, teamid)
  end
end

local function setPlayerPermit(ruleId, value, teamid)
  teamid = teamid or -1
  value = value or false
  local gameRule = WorldMgr:getGameMakerManager()
  gameRule:setPlayerPermit(ruleId, value, teamid)
end

local function getPlayerPermit(ruleId, teamid)
  teamid = teamid or -1
  local gameRule = WorldMgr:getGameMakerManager()
  return gameRule:getPlayerPermit(ruleId, teamid)
end

local function setLevelModelAttr(ruleId, value)
  value = value or 0
  local gameRule = WorldMgr:getGameMakerManager()
  gameRule:setLevelModelAttr(ruleId, value)
end

local function getLevelModelAttr(ruleId)
  local gameRule = WorldMgr:getGameMakerManager()
  return gameRule:getLevelModelAttr(ruleId)
end

local function ResetGamePlayerLimitType()
  if game_setting[ruleId.GamePlayerLimitType] and game_setting[ruleId.GamePlayerLimitType].getValue then
    local value = game_setting[ruleId.GamePlayerLimitType]:getValue()
    if value.ix == 2 then
      local ret = game_setting[ruleId.GamePlayerLimitType]:setValue(value)
      if ret == 1 then
        ShowGameTipsWithoutFilter(GetS(34267), 3)
      elseif ret == 2 then
        ShowGameTipsWithoutFilter(GetS(34270), 3)
      end
    end
  end
end

local function GetWDescEx(key)
  local owid = G_GetFromMapid()
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    return CSOWorldMgr:GetWDescExtValue(owid, key)
  end
  return nil
end

local function SetWDescEx(key, value)
  local owid = G_GetFromMapid()
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    CSOWorldMgr:UpdateWDescExt(owid, key, value)
    CSOWorldMgr:saveWDescExtToFile(owid)
  end
end

local StandPortID = utils.StandPortID
local GameSet = {}

local function SetOptionData(ruleid, child)
  local key = ""
  local ix = StandPortID[ruleid]
  if ix then
    key = tostring(ix)
  else
    return
  end
  if child then
    key = key .. "^" .. child
  end
  if not GameSet[ix] then
    GameSet[ix] = GameSet[ix] or {}
  end
  GameSet[ix][key] = GameSet[ix][key] and GameSet[ix][key] + 1 or 1
end

function GetOptionData()
  local str = ""
  for i = 1, 92 do
    if GameSet[i] then
      for s, j in pairs(GameSet[i]) do
        str = str .. s .. "#"
      end
    end
  end
  if str ~= "" then
    str = string.sub(str, 1, string.len(str) - 1)
  end
  GameSet = {}
  return str
end

game_setting[ruleId.GameTime] = {
  text = GetS(6134),
  uiType = uiType.SliderAndLock,
  ruleid = GMRULE_CURTIME,
  minValue = 0,
  maxValue = 23,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameTime)
  end,
  getlock = function(self)
    local ruleid = GMRULE_TIMELOCKED
    local option, value = getRuleValue(ruleid)
    return option == 1
  end,
  setlock = function(self, block)
    local ruleid = GMRULE_TIMELOCKED
    setRuleValue(ruleid, block and 1 or 2)
    SetOptionData(ruleId.GameTime, 1)
  end
}
game_setting[ruleId.GameTimePassing] = {
  text = GetS(301206),
  ruleid = ruleId.GameTimePassing,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    local value = EnvSetData:GetTimePassing()
    return {value = value}
  end,
  setValue = function(self, param)
    EnvSetData:SetTimePassing(param.value)
    UGCEnvMgr:SetTimeSpeed(param.value)
    SetOptionData(ruleId.GameTimePassing)
  end
}
game_setting[ruleId.GameWeather] = {
  text = GetS(34103),
  ruleid = GMRULE_WEATHER,
  uiType = uiType.ChooseList,
  optionIds = {
    60,
    10,
    11,
    97,
    107,
    108,
    109,
    110,
    111,
    112
  },
  optionNames = {
    GetS(6141),
    GetS(6142),
    GetS(6143),
    GetS(6378),
    GetS(6379),
    GetS(6380),
    GetS(6381),
    GetS(6382),
    GetS(6383)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameWeather)
  end
}
game_setting[ruleId.GameGravity] = {
  text = GetS(6148),
  ruleid = GMRULE_GRAVITYFACTOR,
  uiType = uiType.Slider,
  minValue = 0.1,
  maxValue = 10,
  stepValue = 0.1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameGravity)
  end
}
game_setting[ruleId.GameTemperature] = {
  text = GetS(34276),
  ruleid = GMRULE_TEMPERATURE,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameGravityHurt)
  end
}
game_setting[ruleId.GameGravityHurt] = {
  text = GetS(301006),
  ruleid = GMRULE_GRAVITY_HURT,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameGravityHurt)
  end
}
game_setting[ruleId.GameMobGen] = {
  text = GetS(301007),
  ruleid = GMRULE_MOBGEN,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameMobGen)
  end
}
game_setting[ruleId.GameVehicleHurt] = {
  text = GetS(12034),
  ruleid = GMRULE_VEHICLE_HURT,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameVehicleHurt)
  end
}
game_setting[ruleId.GameSaveMode] = {
  text = GetS(301008),
  ruleid = GMRULE_SAVEMODE,
  tip = GetS(301009),
  tip2 = GetS(301009),
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bReSet)
    local optionId = bReSet and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameSaveMode)
  end
}
game_setting[ruleId.GameBackGroundMusic] = {
  text = GetS(34634),
  ruleid = GMRULE_BGMUSICMODE,
  uiType = uiType.BackPackGrid,
  optionIds = {
    9,
    49,
    50,
    51,
    52,
    53,
    54,
    55,
    56,
    48
  },
  optionNames = {
    GetS(301071),
    GetS(301010),
    GetS(301011),
    GetS(301012),
    GetS(301013),
    GetS(301014),
    GetS(301015),
    GetS(301016),
    GetS(301017),
    GetS(301072)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.value = optionId
        param.ix = index
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameBackGroundMusic)
  end
}
game_setting[ruleId.GamePlayerStepSound] = {
  text = GetS(301294),
  ruleid = GMRULE_PLAYER_STEPSOUND,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId = getRuleValue(self.ruleid)
    if optionId <= 0 then
      return true
    else
      return optionId ~= 2
    end
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GamePlayerStepSound)
  end
}
game_setting[ruleId.GamePlayerHurtSound] = {
  text = GetS(301295),
  ruleid = GMRULE_PLAYER_HURTSOUND,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId = getRuleValue(self.ruleid)
    if optionId <= 0 then
      return true
    else
      return optionId ~= 2
    end
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GamePlayerHurtSound)
  end
}
game_setting[ruleId.GameMobSound] = {
  text = GetS(301296),
  ruleid = GMRULE_MOBSOUND,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId = getRuleValue(self.ruleid)
    if optionId <= 0 then
      return true
    else
      return optionId ~= 2
    end
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameMobSound)
  end
}
game_setting[ruleId.GameChangeDurability] = {
  text = GetS(301298),
  ruleid = GMRULE_CHANGE_DURABILITY,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId = getRuleValue(self.ruleid)
    if optionId <= 0 then
      return true
    else
      return optionId ~= 2
    end
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameChangeDurability)
  end
}
game_setting[ruleId.GameBeHurt] = {
  text = GetS(301129),
  ruleid = GMRULE_BEHURT,
  tip = GetS(301133),
  tip2 = GetS(301133),
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bReSet)
    local optionId = bReSet and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameBeHurt)
  end
}
game_setting[ruleId.GameRoleShadow] = {
  text = GetS(301130),
  ruleid = GMRULE_ROLESHADOW,
  tip = GetS(301134),
  tip2 = GetS(301134),
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bReSet)
    local optionId = bReSet and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameRoleShadow)
  end
}
game_setting[ruleId.GameSkyTemplate] = {
  text = GetS(301202),
  ruleid = ruleId.GameSkyTemplate,
  uiType = uiType.TemplateList,
  childView = detailView.SkyBoxAdvanced,
  getItemNum = function(self)
    return EnvSetData:GetSkyTemplateNum()
  end,
  getIcon = function(self, templateIdx)
    return EnvSetData:GetSkyTemplateIcon(templateIdx)
  end,
  getName = function(self, templateIdx)
    return EnvSetData:GetSkyTemplateName(templateIdx)
  end,
  getValue = function(self)
    return EnvSetData:GetSkyTemplateIdx()
  end,
  setValue = function(self, value)
    local prevIdx = EnvSetData:GetSkyTemplateIdx()
    if prevIdx ~= value then
      EnvSetData:SetSkyTemplateIdx(value)
      GetInst("UGCEnvInterface"):OnChangeSkyTemplate()
    end
    SetOptionData(ruleId.GameSkyTemplate)
  end,
  OnRestore = function(self)
    GetInst("UGCEnvInterface"):OnChangeSkyTemplate()
  end,
  setCustom = function(self)
    EnvSetData:SetCustomSky()
  end,
  getCustom = function(self, idx)
    return EnvSetData:IsCustomSky(idx)
  end
}
game_setting[ruleId.GameSkyTexShowHide] = {
  text = GetS(301203),
  tip = GetS(301261),
  ruleid = ruleId.GameSkyTexShowHide,
  uiType = uiType.SwitchButtonList,
  useShrinkBtn = true,
  child = {
    ruleId.GameSkyTex
  }
}
game_setting[ruleId.GameSkyTex] = {
  ruleid = ruleId.GameSkyTex,
  uiType = uiType.PicList,
  refreshForSkyTemplate = true,
  datas = EnvSetData:GetSkyTexTemplates(),
  getValue = function(self)
    if EnvSetData:GetSkyTex() then
      return EnvSetData:GetSkyTex()
    end
  end,
  setValue = function(self, idx, inPath, resid)
    local path = ""
    local isCubeTex = false
    if inPath then
      path = inPath
    else
      local data = EnvSetData:GetSkyTexTemplateByIndex(idx - 1)
      if data then
        isCubeTex = data.isCubeTex
        path = data.texPath
      end
    end
    UGCEnvMgr:SetSkyTexByPath(path, isCubeTex)
    path = UGCEnvMgr:GetSkyTex()
    if idx then
      EnvSetData:SetSkyTex({
        idx = idx - 1,
        path = path,
        resid = resid,
        isCubeTex = isCubeTex
      })
    else
      EnvSetData:SetSkyTex({
        path = path,
        resid = resid,
        isCubeTex = isCubeTex
      })
    end
    SetOptionData(ruleId.GameSkyTex)
  end
}
game_setting[ruleId.GameSunTexShowHide] = {
  text = GetS(301204),
  ruleid = ruleId.GameSunTexShowHide,
  uiType = uiType.SwitchButtonList,
  useShrinkBtn = true,
  child = {
    ruleId.GameSunTex
  }
}
game_setting[ruleId.GameSunTex] = {
  text = GetS(301204),
  ruleid = ruleId.GameSunTex,
  uiType = uiType.PicList,
  refreshForSkyTemplate = true,
  datas = EnvSetData:GetSunTexTemplates(),
  getValue = function(self)
    if EnvSetData:GetSunTex() then
      return EnvSetData:GetSunTex()
    end
  end,
  setValue = function(self, idx, inPath, resid)
    local path = ""
    if inPath then
      path = inPath
    else
      path = EnvSetData:GetSunTexTemplateByIndex(idx - 1)
      path = path and path.texPath
    end
    UGCEnvMgr:SetSunTexByPath(path)
    if idx then
      EnvSetData:SetSunTex({
        idx = idx - 1,
        path = path,
        resid = resid
      })
    else
      EnvSetData:SetSunTex({path = path, resid = resid})
    end
    SetOptionData(ruleId.GameSunTex)
  end
}
game_setting[ruleId.GameMoonTexShowHide] = {
  text = GetS(301205),
  ruleid = ruleId.GameMoonTexShowHide,
  uiType = uiType.SwitchButtonList,
  useShrinkBtn = true,
  child = {
    ruleId.GameMoonTex
  }
}
game_setting[ruleId.GameMoonTex] = {
  text = GetS(301205),
  ruleid = ruleId.GameMoonTex,
  uiType = uiType.PicList,
  refreshForSkyTemplate = true,
  datas = EnvSetData:GetMoonTexTemplates(),
  getValue = function(self)
    if EnvSetData:GetMoonTex() then
      return EnvSetData:GetMoonTex()
    end
  end,
  setValue = function(self, idx, inPath, resid)
    local path = ""
    if inPath then
      path = inPath
    else
      path = EnvSetData:GetMoonTexTemplateByIndex(idx - 1)
      path = path and path.texPath
    end
    UGCEnvMgr:SetMoonTexByPath(path)
    if idx then
      EnvSetData:SetMoonTex({
        idx = idx - 1,
        path = path,
        resid
      })
    else
      EnvSetData:SetMoonTex({path = path, resid})
    end
    SetOptionData(ruleId.GameMoonTex)
  end
}
game_setting[ruleId.TurnToSkyBoxAdvanced] = {
  text = "\229\164\169\231\169\186\231\155\146\233\171\152\231\186\167\232\174\190\231\189\174-\229\134\153\230\173\187",
  editText = "",
  uiType = uiType.JumpToView,
  childView = detailView.SkyBoxAdvanced
}
game_setting[ruleId.GameSkyTemplateName] = {
  text = GetS(301091),
  ruleid = ruleId.GameSkyTemplateName,
  uiType = uiType.Rename,
  refreshForSkyTemplate = true,
  getValue = function(self)
    return EnvSetData:GetSkyCurTemplateName()
  end,
  setValue = function(self, value)
    SetOptionData(ruleId.GameSkyTemplateName)
    return EnvSetData:SetSkyCurTemplateName(value)
  end
}
game_setting[ruleId.GameSkyTime] = {
  text = GetS(6134),
  ruleid = ruleId.GameSkyTime,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 8,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetCurSkyBoxIx()
    }
  end,
  setValue = function(self, param)
    EnvSetData:SetCurSkyBoxIx(param.value)
    UGCEnvMgr:ChangeTimeNode(param.value - 1)
    SetOptionData(ruleId.GameSkyTime)
  end
}
game_setting[ruleId.GameSkyShowHide] = {
  text = GetS(301207),
  ruleid = ruleId.GameSkyShowHide,
  uiType = uiType.SwitchButtonList,
  refreshForChangeTime = true,
  useShrinkBtn = true,
  timeText = true,
  child = {
    ruleId.GameSkyTopColor,
    ruleId.GameSkyMidColor,
    ruleId.GameSkyBottomColor,
    ruleId.GameSkyLightColor,
    ruleId.GameAmbientColor
  }
}
game_setting[ruleId.GameSunShowHide] = {
  text = GetS(301210),
  ruleid = ruleId.GameSunShowHide,
  uiType = uiType.SwitchButtonList,
  refreshForChangeTime = true,
  useShrinkBtn = true,
  timeText = true,
  child = {
    ruleId.GameSunColor,
    ruleId.GameSunSize
  }
}
game_setting[ruleId.GameMoonShowHide] = {
  text = GetS(301213),
  ruleid = ruleId.GameMoonShowHide,
  uiType = uiType.SwitchButtonList,
  refreshForChangeTime = true,
  useShrinkBtn = true,
  timeText = true,
  child = {
    ruleId.GameMoonColor,
    ruleId.GameMoonSize
  }
}
game_setting[ruleId.GameStarShowHide] = {
  text = GetS(301214),
  tip = GetS(301284),
  ruleid = ruleId.GameStarShowHide,
  uiType = uiType.SwitchButtonList,
  refreshForChangeTime = true,
  useShrinkBtn = true,
  timeText = true,
  child = {
    ruleId.GameStarDensity
  }
}
game_setting[ruleId.GameFogEnable] = {
  text = GetS(301220),
  ruleid = ruleId.GameFogEnable,
  uiType = uiType.SwitchButtonList,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  timeText = true,
  child = {
    ruleId.GameFogRangeMin,
    ruleId.GameFogRangeMax,
    ruleId.GameFogColor
  },
  getValue = function(self)
    return EnvSetData:GetFogEnable()
  end,
  setValue = function(self, bopen)
    EnvSetData:SetFogEnable(bopen)
    UGCEnvMgr:SetFogEnable(bopen)
    SetOptionData(ruleId.GameFogEnable)
  end
}
game_setting[ruleId.GameCloudShowHide] = {
  text = GetS(301216),
  ruleid = ruleId.GameCloudShowHide,
  uiType = uiType.SwitchButtonList,
  refreshForChangeTime = true,
  useShrinkBtn = true,
  timeText = true,
  child = {
    ruleId.GameCloundSpeed,
    ruleId.GameCloudDensity,
    ruleId.GameCloudHeight,
    ruleId.GameCloudColor
  }
}
game_setting[ruleId.GameSkyLightColor] = {
  text = GetS(301208),
  ruleid = ruleId.GameSkyLightColor,
  uiType = uiType.Color,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetSkyLightColor()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetSkyLightColor(value)
      UGCEnvMgr:SetSkyLightColor(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GameSkyLightColor)
  end
}
game_setting[ruleId.GameAmbientColor] = {
  text = GetS(301209),
  ruleid = ruleId.GameAmbientColor,
  uiType = uiType.Color,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetSkyAmbientColor()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetSkyAmbientColor(value)
      UGCEnvMgr:SetAmbientColor(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GameAmbientColor)
  end
}
game_setting[ruleId.GameSkyTopColor] = {
  text = GetS(301247),
  ruleid = ruleId.GameSkyTopColor,
  uiType = uiType.Color,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetSkyTopColor()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetSkyTopColor(value)
      UGCEnvMgr:SetTopColor(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GameSkyTopColor)
  end
}
game_setting[ruleId.GameSkyMidColor] = {
  text = GetS(301248),
  ruleid = ruleId.GameSkyMidColor,
  uiType = uiType.Color,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetSkyMidColor()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetSkyMidColor(value)
      UGCEnvMgr:SetMidColor(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GameSkyMidColor)
  end
}
game_setting[ruleId.GameSkyBottomColor] = {
  text = GetS(301249),
  ruleid = ruleId.GameSkyBottomColor,
  uiType = uiType.Color,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetSkyBottomColor()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetSkyBottomColor(value)
      UGCEnvMgr:SetBottomColor(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GameSkyMidColor)
  end
}
game_setting[ruleId.GameSunColor] = {
  text = GetS(301250),
  ruleid = ruleId.GameSunColor,
  uiType = uiType.Color,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetSkySunColor()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetSkySunColor(value)
      UGCEnvMgr:SetSunColor(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GameSunColor)
  end
}
game_setting[ruleId.GameMoonColor] = {
  text = GetS(301251),
  ruleid = ruleId.GameMoonColor,
  uiType = uiType.Color,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetSkyMoonColor()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetSkyMoonColor(value)
      UGCEnvMgr:SetMoonColor(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GameMoonColor)
  end
}
game_setting[ruleId.GameSunSize] = {
  text = GetS(301211),
  ruleid = ruleId.GameSunSize,
  uiType = uiType.Slider,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  minValue = 0,
  maxValue = 20,
  stepValue = 0.1,
  getValue = function(self)
    return {
      value = EnvSetData:GetSkySunWidth()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetSkySunWidth(param.value)
      UGCEnvMgr:SetSunWidth(param.value)
    end
    SetOptionData(ruleId.GameSunSize)
  end
}
game_setting[ruleId.GameMoonSize] = {
  text = GetS(301211),
  ruleid = ruleId.GameMoonSize,
  uiType = uiType.Slider,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  minValue = 0,
  maxValue = 20,
  stepValue = 0.1,
  getValue = function(self)
    return {
      value = EnvSetData:GetSkyMoonWidth()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetSkyMoonWidth(param.value)
      UGCEnvMgr:SetMoonWidth(param.value)
    end
    SetOptionData(ruleId.GameMoonSize)
  end
}
game_setting[ruleId.GameStarDensity] = {
  text = GetS(301215),
  ruleid = ruleId.GameStarDensity,
  uiType = uiType.Slider,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetSkyStarDensity()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetSkyStarDensity(param.value)
      UGCEnvMgr:SetStarDensity(param.value)
    end
    SetOptionData(ruleId.GameStarDensity)
  end
}
game_setting[ruleId.GameFogRangeMin] = {
  text = GetS(301221),
  ruleid = ruleId.GameFogRangeMin,
  uiType = uiType.Slider,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetFogRangeMin()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetFogRangeMin(param.value)
      UGCEnvMgr:SetFogRangeMin(param.value)
    end
    SetOptionData(ruleId.GameFogRangeMin)
  end
}
game_setting[ruleId.GameFogRangeMax] = {
  text = GetS(301222),
  ruleid = ruleId.GameFogRangeMax,
  uiType = uiType.Slider,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetFogRangeMax()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetFogRangeMax(param.value)
      UGCEnvMgr:SetFogRangeMax(param.value)
    end
    SetOptionData(ruleId.GameFogRangeMax)
  end
}
game_setting[ruleId.GameFogColor] = {
  text = GetS(301219),
  ruleid = ruleId.GameFogColor,
  uiType = uiType.Color,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetFogColor()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetFogColor(value)
      UGCEnvMgr:SetFogColor(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GameFogColor)
  end
}
game_setting[ruleId.GameCloundSpeed] = {
  text = GetS(301227),
  ruleid = ruleId.GameCloundSpeed,
  uiType = uiType.Slider,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetCloudSpeed()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetCloudSpeed(param.value)
      UGCEnvMgr:SetCloudSpeed(param.value)
    end
    SetOptionData(ruleId.GameCloundSpeed)
  end
}
game_setting[ruleId.GameCloudDensity] = {
  text = GetS(301215),
  ruleid = ruleId.GameCloudDensity,
  uiType = uiType.Slider,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetCloudDensity()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetCloudDensity(param.value)
      UGCEnvMgr:SetCloudDensity(param.value)
    end
    SetOptionData(ruleId.GameCloudDensity)
  end
}
game_setting[ruleId.GameCloudColor] = {
  text = GetS(301219),
  ruleid = ruleId.GameCloudColor,
  uiType = uiType.Color,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetCloudColor()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetCloudColor(value)
      UGCEnvMgr:SetCloudColor(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GameCloudColor)
  end
}
game_setting[ruleId.GameCloudHeight] = {
  text = GetS(301218),
  ruleid = ruleId.GameCloudHeight,
  uiType = uiType.Slider,
  refreshForChangeTime = true,
  refreshForSkyTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetCloudHeight()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetCloudHeight(param.value)
      UGCEnvMgr:SetCloudHeight(param.value)
    end
    SetOptionData(ruleId.GameCloudHeight)
  end
}
game_setting[ruleId.GameParticleTemplate] = {
  text = GetS(301202),
  ruleid = ruleId.GameParticleTemplate,
  uiType = uiType.Color,
  getValue = function(self, value)
  end,
  setValue = function(self, value)
    SetOptionData(ruleId.GameParticleTemplate)
  end
}
game_setting[ruleId.GameParticleTex] = {
  text = GetS(301203),
  ruleid = ruleId.GameParticleTex,
  uiType = uiType.Color,
  getValue = function(self, value)
  end,
  setValue = function(self, value)
    SetOptionData(ruleId.GameParticleTex)
  end
}
game_setting[ruleId.GameParticleRange] = {
  text = GetS(301225),
  ruleid = ruleId.GameParticleRange,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {value = 1}
  end,
  setValue = function(self, value)
    SetOptionData(ruleId.GameParticleRange)
  end
}
game_setting[ruleId.GameParticleDir] = {
  text = GetS(301225),
  ruleid = ruleId.GameParticleDir,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {value = 1}
  end,
  setValue = function(self, value)
    SetOptionData(ruleId.GameParticleDir)
  end
}
game_setting[ruleId.GameParticleSpeed] = {
  text = GetS(301225),
  ruleid = ruleId.GameParticleSpeed,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {value = 1}
  end,
  setValue = function(self, value)
    SetOptionData(ruleId.GameParticleSpeed)
  end
}
game_setting[ruleId.TurnToPostProcessAdvanced] = {
  text = "\229\144\142\229\164\132\231\144\134\233\171\152\231\186\167\232\174\190\231\189\174-\229\134\153\230\173\187",
  editText = "",
  uiType = uiType.JumpToView,
  childView = detailView.PostProcessAdvanced
}
game_setting[ruleId.GameColorGradingShowHide] = {
  text = GetS(301233),
  ruleid = ruleId.GameColorGradingShowHide,
  uiType = uiType.SwitchButtonList,
  useShrinkBtn = true,
  child = {
    ruleId.GamePostProcesssColor,
    ruleId.GamePostProcesssContrast,
    ruleId.GamePostProcesssSaturation,
    ruleId.GamePostProcesssLutTexShowHide
  }
}
game_setting[ruleId.GamePostProcessTemplate] = {
  text = GetS(301202),
  ruleid = ruleId.GamePostProcessTemplate,
  uiType = uiType.TemplateList,
  childView = detailView.PostProcessAdvanced,
  getItemNum = function(self)
    return EnvSetData:GetPostProcessTemplateNum()
  end,
  getIcon = function(self, templateIdx)
    return EnvSetData:GetPostProcessTemplateIcon(templateIdx)
  end,
  getName = function(self, templateIdx)
    return EnvSetData:GetPostProcessTemplateName(templateIdx)
  end,
  getValue = function(self)
    return EnvSetData:GetPostProcessTemplateIdx()
  end,
  setValue = function(self, value)
    local prevIdx = EnvSetData:GetPostProcessTemplateIdx()
    if prevIdx ~= value then
      EnvSetData:SetPostProcessTemplateIdx(value)
      GetInst("UGCEnvInterface"):OnChangePostProcessTemplate()
    end
    SetOptionData(ruleId.GamePostProcessTemplate)
  end,
  OnRestore = function(self)
    GetInst("UGCEnvInterface"):OnChangePostProcessTemplate()
  end,
  setCustom = function(self)
    EnvSetData:SetCustomPostProcess()
  end,
  getCustom = function(self, idx)
    return EnvSetData:IsCustomPostProcess(idx)
  end
}
game_setting[ruleId.GamePostProcessTemplateName] = {
  text = GetS(301091),
  ruleid = ruleId.GamePostProcessTemplateName,
  uiType = uiType.Rename,
  refreshForPostProcessTemplate = true,
  getValue = function(self)
    return EnvSetData:GetPostProcessCurTemplateName()
  end,
  setValue = function(self, value)
    SetOptionData(ruleId.GamePostProcessTemplateName)
    return EnvSetData:SetPostProcessCurTemplateName(value)
  end
}
game_setting[ruleId.GamePostProcesssColor] = {
  text = GetS(301219),
  ruleid = ruleId.GamePostProcesssColor,
  uiType = uiType.Color,
  refreshForPostProcessTemplate = true,
  getValue = function(self)
    local value = EnvSetData:GetPostProcesssGain()
    return value
  end,
  setValue = function(self, value)
    if value and value.r and value.g and value.b then
      EnvSetData:SetPostProcesssGain(value)
      UGCEnvMgr:SetColorGradingGain(value.r, value.g, value.b)
    end
    SetOptionData(ruleId.GamePostProcesssColor)
  end
}
game_setting[ruleId.GamePostProcesssContrast] = {
  text = GetS(301235),
  ruleid = ruleId.GamePostProcesssContrast,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssContrast()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssContrast(param.value)
      UGCEnvMgr:SetColorGradingContrast(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssContrast)
  end
}
game_setting[ruleId.GamePostProcesssSaturation] = {
  text = GetS(301236),
  ruleid = ruleId.GamePostProcesssSaturation,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssSaturation()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssSaturation(param.value)
      UGCEnvMgr:SetColorGradingSaturation(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssSaturation)
  end
}
game_setting[ruleId.GamePostProcesssLutTexShowHide] = {
  text = GetS(301237),
  ruleid = ruleId.GamePostProcesssLutTexShowHide,
  uiType = uiType.SwitchButtonList,
  useShrinkBtn = true,
  child = {
    ruleId.GamePostProcesssLutTex
  }
}
game_setting[ruleId.GamePostProcesssLutTex] = {
  text = GetS(301237),
  ruleid = ruleId.GamePostProcesssLutTex,
  uiType = uiType.PicList,
  refreshForPostProcessTemplate = true,
  datas = EnvSetData:GetLutTexTemplates(),
  getValue = function(self)
    if EnvSetData:GetPostProcesssLut() then
      return EnvSetData:GetPostProcesssLut()
    end
  end,
  setValue = function(self, idx)
    local path = EnvSetData:GetLutTexTemplateByIndex(idx - 1)
    if path then
      path = path.texPath
    else
      path = ""
    end
    UGCEnvMgr:SetColorGradingLut(path)
    EnvSetData:SetPostProcesssLut(idx - 1)
    SetOptionData(ruleId.GamePostProcesssLutTex)
  end
}
game_setting[ruleId.GamePostProcesssBloomIntensity] = {
  text = GetS(301238),
  ruleid = ruleId.GamePostProcesssBloomIntensity,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssBloomIntensity()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssBloomIntensity(param.value)
      UGCEnvMgr:SetBloomIntensity(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssBloomIntensity)
  end
}
game_setting[ruleId.GamePostProcesssExposureIntensity] = {
  text = GetS(301239),
  ruleid = ruleId.GamePostProcesssExposureIntensity,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssExposureIntensity()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssExposureIntensity(param.value)
      UGCEnvMgr:SetExposureIntensity(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssExposureIntensity)
  end
}
game_setting[ruleId.GamePostProcesssGodRayIntensity] = {
  text = GetS(301240),
  tip = GetS(301287),
  ruleid = ruleId.GamePostProcesssGodRayIntensity,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssGodRayIntensity()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssGodRayIntensity(param.value)
      UGCEnvMgr:SetGodRayIntensity(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssGodRayIntensity)
  end
}
game_setting[ruleId.GamePostProcesssGammaIntensity] = {
  text = GetS(301241),
  ruleid = ruleId.GamePostProcesssGammaIntensity,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssGammaIntensity()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssGammaIntensity(param.value)
      UGCEnvMgr:SetGammaIntensity(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssGammaIntensity)
  end
}
game_setting[ruleId.GamePostProcesssDofEnable] = {
  text = GetS(301242),
  ruleid = ruleId.GamePostProcesssDofEnable,
  uiType = uiType.SwitchButton,
  refreshForPostProcessTemplate = true,
  getValue = function(self)
    return EnvSetData:GetPostProcesssDofEnable()
  end,
  setValue = function(self, param)
    if param ~= nil then
      EnvSetData:SetPostProcesssDofEnable(param)
      GetInst("UGCEnvInterface"):SetDofEnable(param)
    end
    SetOptionData(ruleId.GamePostProcesssDofEnable)
  end
}
game_setting[ruleId.GamePostProcesssFilmicTonemapShowHide] = {
  text = GetS(301288),
  ruleid = ruleId.GamePostProcesssFilmicTonemapShowHide,
  uiType = uiType.SwitchButtonList,
  useShrinkBtn = true,
  child = {
    ruleId.GamePostProcesssFilmicTonemapSlope,
    ruleId.GamePostProcesssFilmicTonemapToe,
    ruleId.GamePostProcesssFilmicTonemapShoulder,
    ruleId.GamePostProcesssFilmicTonemapBlackClip
  }
}
game_setting[ruleId.GamePostProcesssFilmicTonemapSlope] = {
  text = GetS(301289),
  ruleid = ruleId.GamePostProcesssFilmicTonemapSlope,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssFilmicTonemapSlope()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssFilmicTonemapSlope(param.value)
      UGCEnvMgr:SetFilmicTonemapSlope(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssFilmicTonemapSlope)
  end
}
game_setting[ruleId.GamePostProcesssFilmicTonemapToe] = {
  text = GetS(301290),
  ruleid = ruleId.GamePostProcesssFilmicTonemapToe,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssFilmicTonemapToe()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssFilmicTonemapToe(param.value)
      UGCEnvMgr:SetFilmicTonemapToe(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssFilmicTonemapToe)
  end
}
game_setting[ruleId.GamePostProcesssFilmicTonemapShoulder] = {
  text = GetS(301291),
  ruleid = ruleId.GamePostProcesssFilmicTonemapShoulder,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssFilmicTonemapShoulder()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssFilmicTonemapShoulder(param.value)
      UGCEnvMgr:SetFilmicTonemapShoulder(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssFilmicTonemapShoulder)
  end
}
game_setting[ruleId.GamePostProcesssFilmicTonemapBlackClip] = {
  text = GetS(301292),
  ruleid = ruleId.GamePostProcesssFilmicTonemapBlackClip,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssFilmicTonemapBlackClip()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssFilmicTonemapBlackClip(param.value)
      UGCEnvMgr:SetFilmicTonemapBlackClip(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssFilmicTonemapBlackClip)
  end
}
game_setting[ruleId.GamePostProcesssFilmicTonemapWhiteClip] = {
  text = "\230\153\175\230\183\177-\231\153\189\232\137\178\232\176\131-\229\134\153\230\173\187",
  ruleid = ruleId.GamePostProcesssFilmicTonemapWhiteClip,
  uiType = uiType.Slider,
  refreshForPostProcessTemplate = true,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    return {
      value = EnvSetData:GetPostProcesssFilmicTonemapWhiteClip()
    }
  end,
  setValue = function(self, param)
    if param and param.value then
      EnvSetData:SetPostProcesssFilmicTonemapWhiteClip(param.value)
      UGCEnvMgr:SetFilmicTonemapWhiteClip(param.value)
    end
    SetOptionData(ruleId.GamePostProcesssFilmicTonemapWhiteClip)
  end
}
game_setting[ruleId.CameraAngle] = {
  text = GetS(30010),
  ruleid = GMRULE_CAMERA,
  uiType = uiType.ChooseListLock,
  optionIds = {
    24,
    25,
    26,
    95,
    105,
    106
  },
  optionNames = {
    GetS(6180),
    GetS(6181),
    GetS(6182),
    GetS(29992),
    GetS(12530),
    GetS(301019)
  },
  WatchList = {
    24,
    25,
    26,
    95,
    105,
    106,
    27,
    28,
    29,
    96,
    78,
    88
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1,
      islock = false
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.islock = false
        break
      elseif optionId == self.WatchList[index + 6] then
        param.ix = index
        param.islock = true
        break
      end
    end
    param.value = optionId
    return param
  end,
  setValue = function(self, param)
    if param.islock == nil then
      param.islock = self:getValue().islock
    end
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
      if param.islock then
        local ix = 1
        for index = 1, #self.optionIds do
          if optionId == self.optionIds[index] then
            ix = index
            break
          end
        end
        optionId = self.WatchList[ix + 6]
      end
    elseif param.ix then
      optionId = self.optionIds[param.ix]
      if param.islock then
        optionId = self.WatchList[param.ix + 6]
      end
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.CameraAngle)
  end,
  getlock = function(self)
    local param = self:getValue()
    return param.islock
  end,
  setlock = function(self, lock)
    local param = self:getValue()
    if param.islock ~= lock then
      param.islock = lock or false
      param.value = nil
      self:setValue(param)
      SetOptionData(ruleId.CameraAngle, 1)
    end
  end
}
game_setting[ruleId.PlayerAttrModelSet] = {
  text = GetS(34193),
  uiType = uiType.JumpToView,
  editText = "",
  viewId = "PlayerModelSelector",
  uiSelectedIndex = 1,
  ruleid = ruleId.PlayerAttrModelSet,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local param = {}
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      param.value = gameRule:getPlayerBaseModelID(teamid) or ""
    end
    return param
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      gameRule:setPlayerBaseModel(param.value or "", param.scale or 1, teamid)
    end
    SetOptionData(ruleId.PlayerAttrModelSet)
  end
}
game_setting[ruleId.PlayerOpenAttrModel] = {
  text = GetS(34192),
  ruleid = CUSTOM_MODEL_ENABLE,
  uiType = uiType.SwitchButtonList,
  child = {
    ruleId.PlayerAttrModelSet
  },
  getValue = function(self, teamid)
    teamid = teamid or -1
    return getCustomRuleValue(self.ruleid, teamid)
  end,
  setValue = function(self, bopen, teamid)
    teamid = teamid or -1
    setCustomRuleValue(self.ruleid, bopen, teamid)
    SetOptionData(ruleId.PlayerOpenAttrModel)
  end
}
game_setting[ruleId.PlayerAttrMaxHP] = {
  text = GetS(34177),
  uiType = uiType.Slider,
  ruleid = PATTR_HP,
  minValue = 1,
  maxValue = 2000,
  stepValue = 1,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = getPlayerAttr(self.ruleid, teamid)
    return {value = value}
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    param.value = math.floor(param.value)
    setPlayerAttr(self.ruleid, param.value, teamid)
    SetOptionData(ruleId.PlayerAttrMaxHP)
  end
}
game_setting[ruleId.PlayerAttrHunger] = {
  text = "",
  uiType = uiType.SliderPoly,
  ruleid = PATTR_HUNGER,
  minValue = 1,
  maxValue = 2000,
  stepValue = 1,
  getValue = function(self, teamid)
    teamid = teamid or -1
    self:IsStrengthMode(teamid)
    if self.ruleid < 0 then
      return {value = -1}
    end
    return {
      value = getPlayerAttr(self.ruleid, teamid)
    }
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    param.value = math.floor(param.value)
    if self.ruleid >= 0 then
      setPlayerAttr(self.ruleid, param.value, teamid)
    end
    SetOptionData(ruleId.PlayerAttrHunger)
  end,
  IsStrengthMode = function(self, teamid)
    teamid = teamid or -1
    local gameRule = WorldMgr:getGameMakerManager()
    local strengthFoodShowState = gameRule:getStrengthFoodShowState(teamid)
    if strengthFoodShowState == 2 then
      self.ruleid = PATTR_STRENGTH
      self.text = GetS(1566)
    elseif strengthFoodShowState == 0 then
      self.ruleid = -1
      self.text = GetS(301299)
    else
      self.ruleid = PATTR_HUNGER
      self.text = GetS(34178)
    end
    return strengthFoodShowState
  end,
  switchMode = function(self, teamid)
    teamid = teamid or -1
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      local ruleVal = 2
      local ruleFlag = false
      if self.ruleid == PATTR_HUNGER then
        self.ruleid = PATTR_STRENGTH
        self.text = GetS(1566)
        ruleVal = 2
        ruleFlag = true
      elseif self.ruleid == PATTR_STRENGTH then
        self.ruleid = -1
        self.text = GetS(301299)
        ruleVal = 0
        ruleFlag = false
      else
        self.ruleid = PATTR_HUNGER
        self.text = GetS(34178)
        ruleVal = 1
        ruleFlag = false
      end
      gameRule:setStrengthUsed(ruleFlag, teamid)
      gameRule:setStrengthFoodShowState(ruleVal, teamid)
      SetOptionData(ruleId.PlayerAttrHunger, 1)
      return self.text, self:getValue()
    end
  end
}
game_setting[ruleId.Introduction] = {
  text = GetS(34112),
  ruleid = ruleId.Introduction,
  uiType = uiType.Introduction,
  childView = detailView.GameDesc,
  getMaxSize = function()
    return 4
  end,
  resetMapIntro = function(self)
    local intros = self:getValue()
    local str = ""
    for index, value in ipairs(intros) do
      if index == 1 then
        str = str .. index - 1
      else
        str = str .. "-" .. index - 1
      end
    end
    local GameMakerMgr = WorldMgr:getBaseSettingManager()
    GameMakerMgr:resetMapIntro(str)
  end,
  getValue = function(self)
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      local isopen = gameRule:getMapIntroEnable()
      if not isopen then
        return {}
      end
      local param = {}
      local icount = gameRule:getMapIntroSize()
      for i = 1, icount do
        local def = gameRule:getMapIntro(i - 1)
        if def then
          table.insert(param, {
            ix = def.dataIndex,
            enableimg = def.imageState,
            imgix = def.imageIndex,
            enabletxt = def.textState,
            txt = def.textContent
          })
        end
      end
      return param
    end
    return {}
  end,
  setValue = function(self, param)
    if next(param) then
      local gameRule = WorldMgr:getGameMakerManager()
      if gameRule then
        gameRule:setMapIntroEnable(true)
        local icount = gameRule:getMapIntroSize()
        if icount > param.ix then
          gameRule:setMapIntro(param.imgix, param.enableimg, param.txt, param.enabletxt, param.ix)
          if param.ix < 0 then
            self:resetMapIntro()
          end
        end
        SetOptionData(ruleId.Introduction)
      end
    end
  end,
  removeValue = function(self, param)
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      gameRule:removeMapIntro(param.ix)
      self:resetMapIntro()
      local icount = gameRule:getMapIntroSize()
      if icount == 0 then
        gameRule:setMapIntroEnable(false)
      end
    end
  end
}
game_setting[ruleId.GameDescShow] = {
  text = GetS(6132),
  uiType = uiType.ChooseList,
  ruleid = ruleId.GameDescShow,
  optionIds = {
    1,
    2,
    3
  },
  optionNames = {
    GetS(301027),
    GetS(301028),
    GetS(301029)
  },
  getValue = function(self, intro)
    if not next(intro) then
      return
    end
    if intro.enableimg and intro.enabletxt then
      return {value = 1, ix = 1}
    elseif intro.enableimg then
      return {value = 2, ix = 2}
    elseif intro.enabletxt then
      return {value = 3, ix = 3}
    end
  end,
  setValue = function(self, param, intro)
    if not next(intro) then
      return
    end
    if next(param) then
      local optionId = self.optionIds[1]
      if param.value then
        optionId = param.value
      elseif param.ix then
        optionId = self.optionIds[param.ix]
      end
      if optionId == 1 then
        intro.enableimg = true
        intro.enabletxt = true
      elseif optionId == 2 then
        intro.enableimg = true
        intro.enabletxt = false
      elseif optionId == 3 then
        intro.enableimg = false
        intro.enabletxt = true
      else
        intro.enableimg = true
        intro.enabletxt = true
      end
      local gameRule = WorldMgr:getGameMakerManager()
      if gameRule then
        gameRule:setMapIntro(intro.imgix, intro.enableimg, intro.txt, intro.enabletxt, intro.ix)
      end
      SetOptionData(ruleId.GameDescShow)
    end
  end
}
game_setting[ruleId.GameDescPic] = {
  uiType = uiType.Picture,
  ruleid = ruleId.GameDescPic,
  getValue = function(self, intro)
    if not next(intro) then
      return
    end
    return intro.imgix
  end,
  setValue = function(self, value, intro)
    if not next(intro) then
      return
    end
    if value then
      local gameRule = WorldMgr:getGameMakerManager()
      if gameRule then
        gameRule:setMapIntro(intro.imgix, intro.enableimg, intro.txt, intro.enabletxt, intro.ix)
      end
      SetOptionData(ruleId.GameDescPic)
    end
  end
}
game_setting[ruleId.GameDescInputText] = {
  uiType = uiType.InputText,
  ruleid = ruleId.GameDescInputText,
  getValue = function(self, intro)
    if not next(intro) then
      return
    end
    return intro.txt
  end,
  setValue = function(self, value, intro)
    if not next(intro) then
      return
    end
    if value then
      intro.txt = value
      local gameRule = WorldMgr:getGameMakerManager()
      if gameRule then
        gameRule:setMapIntro(intro.imgix, intro.enableimg, intro.txt, intro.enabletxt, intro.ix)
      end
      SetOptionData(ruleId.GameDescInputText)
    end
  end
}
game_setting[ruleId.PlayerAttrAttackPhy] = {
  text = GetS(34180),
  ruleid = PATTR_ATTACKPHY,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = getPlayerAttr(self.ruleid, teamid)
    return {value = value}
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    param.value = math.floor(param.value)
    setPlayerAttr(self.ruleid, param.value, teamid)
    SetOptionData(ruleId.PlayerAttrAttackPhy)
  end
}
game_setting[ruleId.PlayerAttrAttackDef] = {
  text = GetS(34181),
  ruleid = PATTR_ATTACKELEM,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = getPlayerAttr(self.ruleid, teamid)
    return {value = value}
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    param.value = math.floor(param.value)
    setPlayerAttr(self.ruleid, param.value, teamid)
    SetOptionData(ruleId.PlayerAttrAttackDef)
  end
}
game_setting[ruleId.PlayerAttrDefPhy] = {
  text = GetS(34183),
  ruleid = PATTR_DEFPHY,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = getPlayerAttr(self.ruleid, teamid)
    return {value = value}
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    param.value = math.floor(param.value)
    setPlayerAttr(self.ruleid, param.value, teamid)
    SetOptionData(ruleId.PlayerAttrDefPhy)
  end
}
game_setting[ruleId.PlayerAttrDefElem] = {
  text = GetS(34184),
  ruleid = PATTR_DEFELEM,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = getPlayerAttr(self.ruleid, teamid)
    return {value = value}
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    param.value = math.floor(param.value)
    setPlayerAttr(self.ruleid, param.value, teamid)
    SetOptionData(ruleId.PlayerAttrDefElem)
  end
}
game_setting[ruleId.PlayerAttrSpeed] = {
  text = GetS(34186),
  ruleid = PATTR_SPEED,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 500,
  stepValue = 1,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = getPlayerAttr(self.ruleid, teamid)
    return {value = value}
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    param.value = math.floor(param.value)
    setPlayerAttr(self.ruleid, param.value, teamid)
    SetOptionData(ruleId.PlayerAttrSpeed)
  end
}
game_setting[ruleId.GameAttackInterval] = {
  text = "\230\148\187\229\135\187\233\151\180\233\154\148",
  ruleid = PATTR_ATTACKINTERVAL,
  uiType = uiType.Slider,
  minValue = 100,
  maxValue = 3000,
  stepValue = 100,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = getPlayerAttr(self.ruleid, teamid)
    return {value = value}
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    param.value = math.floor(param.value / 100) * 100
    setPlayerAttr(self.ruleid, param.value, teamid)
    SetOptionData(ruleId.GameAttackInterval)
    if MainPlayerAttrib then
      MainPlayerAttrib:SetAttackInterval(param.value)
    end
    local handler = GetInst("UgcMsgHandler"):GetGameSetting()
    if param.slider and handler then
      param.slider.widgets.slider:setValue(param.value)
      param.slider.isNumber = true
      param.slider:UpdateValueText(value)
    end
  end
}
game_setting[ruleId.PlayerBlockOperate] = {
  text = GetS(8650),
  uiType = uiType.BackPackGrid,
  ruleid = ruleId.PlayerBlockOperate,
  optionIds = {
    ENABLE_PLACEBLOCK,
    ENABLE_OPERATEBLOCK,
    ENABLE_DESTROYBLOCK
  },
  optionNames = {
    GetS(6136),
    GetS(6137),
    GetS(6138)
  },
  getValue = function(self, teamid)
    teamid = teamid or -1
    local param = {}
    for i = 1, #self.optionIds do
      param[i] = {
        option = self.optionIds[i],
        value = getPlayerPermit(self.optionIds[i], teamid)
      }
    end
    return param
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    setPlayerPermit(param.option, param.value, teamid)
    for i = 1, #self.optionIds do
      if param.option and param.option == self.optionIds[i] then
        SetOptionData(ruleId.PlayerBlockOperate, i)
        return
      end
    end
  end
}
game_setting[ruleId.PlayerBehaviorOperate] = {
  text = GetS(34121),
  ruleid = ruleId.PlayerBehaviorOperate,
  uiType = uiType.BackPackGrid,
  optionIds = {
    ENABLE_JUMPTWICE,
    ENABLE_MOVE,
    ENABLE_USEITEM,
    ENABLE_ATTACK,
    ENABLE_BEATTACKED,
    ENABLE_BEKILLED,
    ENABLE_PICKUP,
    ENABLE_DISCARDITEM,
    ENABLE_CALLRINDER,
    ENABLE_AUTOAIMING,
    ENABLE_STORAGE,
    ENABLE_BACKPACKCRAFT,
    ENABLE_SNEAK,
    ENABLE_RUN
  },
  optionNames = {
    GetS(34122),
    GetS(34123),
    GetS(301020),
    GetS(34171),
    GetS(301021),
    GetS(34173),
    GetS(301022),
    GetS(301023),
    GetS(301024),
    GetS(301131),
    GetS(301300),
    GetS(301301),
    GetS(301302),
    GetS(301303)
  },
  getValue = function(self, teamid)
    teamid = teamid or -1
    local param = {}
    for i = 1, #self.optionIds do
      param[i] = {
        option = self.optionIds[i],
        value = getPlayerPermit(self.optionIds[i], teamid)
      }
    end
    return param
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    setPlayerPermit(param.option, param.value, teamid)
    if ENABLE_AUTOAIMING == param.option then
      GetInst("UgcMsgHandler"):GetToolsBar():dispatcher(SceneEditorUIDef.common.show_autoaiming)
    end
    for i = 1, #self.optionIds do
      if param.option and param.option == self.optionIds[i] then
        SetOptionData(ruleId.PlayerBehaviorOperate, i)
        return
      end
    end
  end
}
game_setting[ruleId.PlayerWeaponSkin] = {
  text = GetS(301025),
  ruleid = "WeaponSkin",
  uiType = uiType.SwitchButton,
  teamid = -1,
  getValue = function(self)
    local value = GetWDescEx(self.ruleid)
    if value == nil then
      value = true
      self:setValue(true)
    end
    return value
  end,
  setValue = function(self, bopen)
    SetOptionData(ruleId.PlayerWeaponSkin)
    return SetWDescEx(self.ruleid, bopen or false)
  end
}
game_setting[ruleId.PlayerRoleSpecial] = {
  text = GetS(301026),
  ruleid = ENABLE_SPECIALPROP,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    return getPlayerPermit(self.ruleid)
  end,
  setValue = function(self, bopen)
    setPlayerPermit(self.ruleid, bopen)
    SetOptionData(ruleId.PlayerRoleSpecial)
  end
}
game_setting[ruleId.PlayerAttackModel] = {
  text = GetS(6175),
  ruleid = GMRULE_ATTACKPLAYER,
  uiType = uiType.ChooseList,
  optionIds = {
    59,
    58,
    57
  },
  optionNames = {
    GetS(6176),
    GetS(6177),
    GetS(6178)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.PlayerAttackModel)
  end
}
game_setting[ruleId.PlayerCollision] = {
  text = GetS(301304),
  ruleid = GMRULE_COLLISIONPLAYER,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId = getRuleValue(self.ruleid)
    if optionId <= 0 then
      return true
    else
      return optionId ~= 2
    end
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.PlayerCollision)
  end,
  checkCanSetValue = function(self, bopen)
    if not bopen and game_setting[ruleId.PlayerPhysType] and game_setting[ruleId.PlayerPhysType].getValue and game_setting[ruleId.PlayerPhysType]:getValue() then
      ShowGameTips(GetS(300633))
      return false
    end
    return true
  end
}
game_setting[ruleId.PlayerPhysType] = {
  text = GetS(300631),
  ruleid = GMRULE_PLAYERPHYSTYPE,
  uiType = uiType.SwitchButton,
  tip = GetS(300632),
  getValue = function(self)
    local optionId = getRuleValue(self.ruleid)
    if optionId == 2 then
      return true
    elseif option == 1 then
      return false
    end
    return false
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 2 or 1
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.PlayerPhysType)
    local locoMotion = CurMainPlayer:getLocoMotion()
    if locoMotion and tolua.cast(locoMotion, "PlayerLocoMotion") then
      locoMotion = tolua.cast(locoMotion, "PlayerLocoMotion")
      if optionId == 2 then
        locoMotion:switchPhysType(PHYS_RIGIDBODY)
      elseif optionId == 1 then
        locoMotion:switchPhysType(PHYS_ROLECONTROLLER)
      end
    end
  end,
  checkCanSetValue = function(self, bopen)
    if bopen and game_setting[ruleId.PlayerCollision] and game_setting[ruleId.PlayerCollision].getValue and not game_setting[ruleId.PlayerCollision]:getValue() then
      ShowGameTips(GetS(300634))
      return false
    end
    return true
  end
}
game_setting[ruleId.GameRuleStarMode] = {
  text = GetS(301030),
  ruleid = GMRULE_STARTMODE,
  uiType = uiType.ChooseListList,
  child = {
    ruleId.GameRuleMidwayJoin,
    ruleId.GameRuleStartPlayers,
    ruleId.GameRuleCountDown
  },
  optionIds = {
    30,
    31,
    70
  },
  optionNames = {
    GetS(6154),
    GetS(301080),
    GetS(301031)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    if optionId == 70 then
      local config = game_setting[ruleId.GameRuleMidwayJoin]
      if config then
        config:setValue(true)
      end
    end
    SetOptionData(ruleId.GameRuleStarMode)
  end,
  getChild = function(self)
    if self:getValue().value == 70 then
      return {
        ruleId.GameRuleMidwayJoin
      }
    else
      return {
        ruleId.GameRuleMidwayJoin,
        ruleId.GameRuleStartPlayers,
        ruleId.GameRuleCountDown
      }
    end
  end
}
game_setting[ruleId.GameRuleMidwayJoin] = {
  text = GetS(8003),
  tip = GetS(301032),
  ruleid = GMRULE_ALLOW_MIDWAYJOIN,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId == 1
  end,
  setValue = function(self, bopen)
    SetOptionData(ruleId.GameRuleMidwayJoin)
    if self:checkValue(bopen) then
      setRuleValue(self.ruleid, bopen and 1 or 2)
    else
      return 1
    end
  end,
  checkValue = function(self, bopen)
    local config = game_setting[ruleId.GameRuleStarMode]
    if config then
      local value1 = config:getValue()
      if value1 and value1.value == 70 then
        return bopen
      end
    end
    return true
  end
}
game_setting[ruleId.GameRuleCountDown] = {
  text = GetS(301033),
  ruleid = GMRULE_COUNTDOWN,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameRuleCountDown)
  end
}
game_setting[ruleId.GameRuleStartPlayers] = {
  text = GetS(6211),
  ruleid = GMRULE_STARTPLAYERS,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 40,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameRuleStartPlayers)
  end
}
game_setting[ruleId.GameEndTime] = {
  text = GetS(301036),
  ruleid = GMRULE_ENDTIME,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 60,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 37
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameEndTime)
  end
}
game_setting[ruleId.GameEndTimeWinlose] = {
  text = GetS(301037),
  ruleid = GMRULE_ENDTIME_WINLOSE,
  uiType = uiType.ChooseList,
  optionIds = {
    75,
    76,
    77
  },
  optionNames = {
    GetS(301038),
    GetS(301039),
    GetS(301040)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId, value = self.optionIds[1], 0
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId, value)
    SetOptionData(ruleId.GameEndTimeWinlose)
  end
}
game_setting[ruleId.GameOpenEndTime] = {
  text = GetS(301035),
  ruleid = GMRULE_ENDTIME,
  uiType = uiType.SwitchButtonList,
  child = {
    ruleId.GameEndTime,
    ruleId.GameEndTimeWinlose
  },
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    if optionId == 33 then
      return false
    end
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    setRuleValue(self.ruleid, bopen and 1 or 2)
    SetOptionData(ruleId.GameOpenEndTime)
  end
}
game_setting[ruleId.GameEndScore] = {
  text = GetS(301042),
  ruleid = GMRULE_ENDSCORE,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 999,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameEndScore)
  end
}
game_setting[ruleId.GameOpenEndScore] = {
  text = GetS(301041),
  ruleid = GMRULE_ENDSCORE,
  uiType = uiType.SwitchButtonList,
  child = {
    ruleId.GameEndScore
  },
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    if optionId == 61 then
      return false
    end
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    setRuleValue(self.ruleid, bopen and 1 or 2)
    SetOptionData(ruleId.GameOpenEndScore)
  end
}
game_setting[ruleId.GameSetPlayerLife] = {
  text = GetS(301044),
  ruleid = GMRULE_LIFE_NUM,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 99,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 83
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameSetPlayerLife)
  end
}
game_setting[ruleId.GamePlayerLifeTeamShare] = {
  text = GetS(8027),
  ruleid = GMRULE_LIFENUM_TEAMSHARE,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    setRuleValue(self.ruleid, bopen and 1 or 2)
    SetOptionData(ruleId.GamePlayerLifeTeamShare)
  end
}
game_setting[ruleId.GamePlayerLoseViewMode] = {
  text = GetS(9067),
  ruleid = GMRULE_SET_VIEWMODE,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    setRuleValue(self.ruleid, bopen and 1 or 2)
    SetOptionData(ruleId.GamePlayerLoseViewMode)
  end
}
game_setting[ruleId.GamePlayerLoseViewType] = {
  text = GetS(8040),
  ruleid = GMRULE_SET_VIEWTYPE,
  uiType = uiType.ChooseList,
  optionIds = {
    91,
    92,
    93,
    100
  },
  optionNames = {
    GetS(8037),
    GetS(8038),
    GetS(8039),
    GetS(301045)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local isopen = game_setting[ruleId.GamePlayerLoseViewMode]:getValue()
    if not isopen then
      param = {
        value = self.optionIds[4],
        ix = 4
      }
    else
      local optionId, _ = getRuleValue(self.ruleid)
      for index = 1, #self.optionIds do
        if optionId == self.optionIds[index] then
          param.ix = index
          param.value = optionId
          break
        end
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    if optionId == 100 then
      game_setting[ruleId.GamePlayerLoseViewMode]:setValue(false)
    else
      game_setting[ruleId.GamePlayerLoseViewMode]:setValue(true)
      setRuleValue(self.ruleid, optionId)
    end
    SetOptionData(ruleId.GamePlayerLoseViewType)
  end
}
game_setting[ruleId.GameOpenPlayerLife] = {
  text = GetS(301043),
  ruleid = GMRULE_LIFE_NUM,
  uiType = uiType.SwitchButtonList,
  child = {
    ruleId.GameSetPlayerLife,
    ruleId.GamePlayerLifeTeamShare,
    ruleId.GamePlayerLoseViewType
  },
  getValue = function(self)
    local optionId, value = getRuleValue(self.ruleid)
    if optionId == 79 then
      return false
    end
    return optionId ~= 2
  end,
  setValue = function(self, bopen)
    setRuleValue(self.ruleid, bopen and 1 or 2)
    SetOptionData(ruleId.GameOpenPlayerLife)
  end
}
game_setting[ruleId.GameResetScore] = {
  text = GetS(1347),
  ruleid = GMRULE_RESETSCORE,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameResetScore)
  end
}
game_setting[ruleId.GameResetScoreRound] = {
  text = GetS(1346),
  ruleid = GMRULE_SCORERESETROUND,
  uiType = uiType.SwitchButtonList,
  child = {
    ruleId.GameResetScore
  },
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    setRuleValue(self.ruleid, bopen and 1 or 2)
    SetOptionData(ruleId.GameResetScoreRound)
  end
}
game_setting[ruleId.GameKnockBack] = {
  text = GetS(301308),
  ruleid = GMRULE_KNOCKBACK,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId = getRuleValue(self.ruleid)
    if optionId <= 0 then
      return true
    else
      return optionId ~= 2
    end
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameKnockBack)
  end
}
game_setting[ruleId.GameComboAttack] = {
  text = GetS(301336),
  ruleid = "combo_attack",
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local value = GetWDescEx(self.ruleid)
    if not value then
      self:setValue(0)
    end
    return value and value == 1
  end,
  setValue = function(self, bopen)
    local value = bopen and 1 or 0
    SetWDescEx(self.ruleid, value)
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      if value == 1 then
        LuaInterface:get_lua_const().isOpenNewHpdecCalculate = true
      else
        LuaInterface:get_lua_const().isOpenNewHpdecCalculate = false
      end
      return gameRule:setComboAttack(value)
    end
  end
}
game_setting[ruleId.GameReviewMode] = {
  text = GetS(301047),
  ruleid = GMRULE_REVIVE_MODE,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 320,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 44
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameReviewMode)
  end
}
game_setting[ruleId.GamePlayerReviewRebirth] = {
  text = GetS(34127),
  ruleid = GMRULE_PLAYER_REBIRTH,
  uiType = uiType.ChooseList,
  optionIds = {71, 72},
  optionNames = {
    GetS(34128),
    GetS(34129)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[2],
      ix = 2
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GamePlayerReviewRebirth)
  end
}
game_setting[ruleId.GameReviewInvulnerable] = {
  text = GetS(301048),
  ruleid = GMRULE_REVIVE_INVULNERABLE,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 99,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 44
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameReviewInvulnerable)
  end
}
game_setting[ruleId.GameReviewSpawnMode] = {
  text = GetS(301049),
  ruleid = GMRULE_SPAWNPTMODE,
  uiType = uiType.ChooseList,
  optionIds = {63, 64},
  optionNames = {
    GetS(301050),
    GetS(301051)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameReviewSpawnMode)
  end
}
game_setting[ruleId.GameReviewCostMode] = {
  text = GetS(301137),
  ruleid = ruleId.GameReviewCostMode,
  uiType = uiType.ChooseList,
  optionIds = {0, 1},
  optionNames = {
    GetS(301139),
    GetS(301138)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId = GetWDescEx(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    SetWDescEx(self.ruleid, optionId)
    SetOptionData(ruleId.GameReviewCostMode)
  end
}
game_setting[ruleId.GameReviewDrops] = {
  text = GetS(6330),
  ruleid = GMRULE_PLAYERDIE_DROPS,
  uiType = uiType.ChooseList,
  optionIds = {
    67,
    68,
    69,
    94,
    112
  },
  optionNames = {
    GetS(6200),
    GetS(6201),
    GetS(6202),
    GetS(9088),
    GetS(301140)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameReviewDrops)
  end
}
game_setting[ruleId.GameScoreKillPlayer] = {
  text = GetS(6165),
  ruleid = GMRULE_SCORE_KILLPLAYER,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 99,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameScoreKillPlayer)
  end
}
game_setting[ruleId.GameScoreKillMob] = {
  text = GetS(6166),
  ruleid = GMRULE_SCORE_KILLMOB,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 99,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameScoreKillMob)
  end
}
game_setting[ruleId.GameScoreCollstar] = {
  text = GetS(6167),
  ruleid = GMRULE_SCORE_COLLECTSTAR,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 99,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameScoreCollstar)
  end
}
game_setting[ruleId.GameScoreCollHange] = {
  text = GetS(21582),
  ruleid = GMRULE_SCORE_COLORCHANGE,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 99,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameScoreCollHange)
  end
}
game_setting[ruleId.GameMaxLevel] = {
  text = GetS(34198),
  ruleid = LEVEL_MODE_MAXLEVEL,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 50,
  stepValue = 1,
  getValue = function(self)
    local value = getLevelModelAttr(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    param.value = math.floor(param.value)
    setLevelModelAttr(self.ruleid, param.value)
    SetOptionData(ruleId.GameMaxLevel)
  end
}
game_setting[ruleId.GamelevelEdit] = {
  text = GetS(34199),
  uiType = uiType.JumpToView,
  childView = detailView.ExpSet,
  minValue = 1,
  maxValue = 9999,
  stepValue = 1,
  getValue = function(self)
    local param = {}
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      local icount = getLevelModelAttr(LEVEL_MODE_MAXLEVEL)
      for i = 0, icount - 1 do
        param[i + 1] = gameRule:getLevelExp(i)
      end
    end
    return param
  end,
  setValue = function(self, param)
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      for i = 1, #param do
        param[i] = math.floor(param[i])
        gameRule:setLevelExp(i - 1, param[i])
      end
    end
    SetOptionData(ruleId.GamelevelEdit)
  end,
  recordValue = function(self)
    local param = {}
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      local icount = getLevelModelAttr(LEVEL_MODE_MAXLEVEL)
      for i = 0, icount - 1 do
        param[i + 1] = gameRule:getLevelExp(i)
      end
    end
    GetInst("GameBaseSettingUIInterface"):SetRecord(param)
  end
}
game_setting[ruleId.GameOpenLevel] = {
  text = GetS(301305),
  ruleid = LEVEL_MODE_ISOPEN,
  uiType = uiType.ChooseListList,
  child = {
    ruleId.GameMaxLevel,
    ruleId.GamelevelEdit
  },
  optionIds = {
    -1,
    0,
    1
  },
  optionNames = {
    GetS(301306),
    GetS(301309),
    GetS(301310)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getLevelModelAttr(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setLevelModelAttr(self.ruleid, optionId)
    SetOptionData(ruleId.GameOpenLevel)
  end,
  getChild = function(self)
    if self:getValue().value == 1 then
      return {
        ruleId.GameMaxLevel,
        ruleId.GamelevelEdit
      }
    else
      return {}
    end
  end
}
game_setting[ruleId.GameGpoisonSafe] = {
  text = GetS(301053),
  ruleid = GMRULE_GPOISON_SAFE_D0,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 100,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameGpoisonSafe)
  end
}
game_setting[ruleId.GameGpoisonSafeTime] = {
  text = GetS(301054),
  ruleid = GMRULE_GPOISON_SAFE_T0,
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 600,
  stepValue = 1,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return {value = value}
  end,
  setValue = function(self, param)
    local optionId = 8
    param.value = math.floor(param.value)
    setRuleValue(self.ruleid, optionId, param.value)
    SetOptionData(ruleId.GameGpoisonSafeTime)
  end
}
game_setting[ruleId.GameOpenGpoison] = {
  text = GetS(8000),
  ruleid = GMRULE_GPOISON_SWITCH,
  uiType = uiType.SwitchButtonList,
  child = {
    ruleId.GameGpoisonSafe,
    ruleId.GameGpoisonSafeTime
  },
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    setRuleValue(self.ruleid, bopen and 1 or 2)
    if not bopen and CurWorld then
      CurWorld:clearGmaeMakerEventScripts()
    end
    SetOptionData(ruleId.GameOpenGpoison)
  end
}
game_setting[ruleId.GameTeamAssign] = {
  text = GetS(301057),
  uiType = uiType.ChooseList,
  optionIds = {
    TEAM_ASSIGN_BYORDER,
    TEAM_ASSIGN_RANDOM,
    TEAM_ASSIGN_NOALLOC,
    TEAM_ASSIGN_BYFREE
  },
  optionNames = {
    GetS(34160),
    GetS(34161),
    GetS(34162),
    GetS(34163)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId = self.optionIds[1]
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      optionId = gameRule:getTeamAssignMode()
    end
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      gameRule:setTeamAssignMode(optionId)
    end
    SetOptionData(ruleId.GameTeamAssign)
  end
}
game_setting[ruleId.GamePlayerLimitType] = {
  text = GetS(301058),
  ruleid = "TeamSetType",
  uiType = uiType.ChooseListList,
  optionIds = {
    1,
    2,
    3
  },
  optionNames = {
    GetS(301059),
    GetS(34261),
    GetS(34264)
  },
  maxplayer = 40,
  child = {
    ruleId.GamePlayerLimitNum
  },
  checkValue = function(self, optionid)
    if getCreateLevel() >= 0 or optionid == 1 then
      return true
    end
    local maxplayer = getCreateLevel() >= 0 and self.maxplayer or 20
    local num = 0
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      if optionid == 2 then
        for i = 0, 6 do
          if gameRule:getTeamEnable(i) then
            if i == 0 then
              num = 0
              break
            else
              num = num + gameRule:getTeamPlayerNum(i)
            end
          end
        end
      else
        num = GetWDescEx("TeamSetMaxNum")
        if nil == num then
          num = 0
        end
      end
    end
    if maxplayer >= num then
      return true
    end
    return false
  end,
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local value = GetWDescEx(self.ruleid) or 1
    for index = 1, #self.optionIds do
      if value == self.optionIds[index] then
        param.ix = index
        param.value = value
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    local code = 0
    if not self:checkValue(optionId) then
      optionId = 1
      code = 1
      SetWDescEx(self.ruleid, 1)
    end
    if code == 0 then
      SetWDescEx(self.ruleid, optionId)
    end
    if optionId == 1 then
      SetWDescEx("TeamSetMaxNum", 0)
    elseif optionId == 2 then
      local num = 0
      local gameRule = WorldMgr:getGameMakerManager()
      local team_num = 0
      if gameRule then
        for i = 1, 6 do
          if gameRule:getTeamEnable(i) then
            num = num + gameRule:getTeamPlayerNum(i)
            team_num = team_num + 1
          end
        end
      end
      if team_num == 0 then
        num = 40
      elseif num < 2 then
        code = 2
        SetWDescEx(self.ruleid, 1)
      end
      SetWDescEx("TeamSetMaxNum", num)
    elseif optionId == 3 then
      SetWDescEx("TeamSetMaxNum", 6)
    end
    SetOptionData(ruleId.GamePlayerLimitType)
    return code
  end,
  getChild = function(self)
    if self:getValue().value == 3 then
      return {
        ruleId.GamePlayerLimitNum
      }
    else
      return {}
    end
  end
}
game_setting[ruleId.GamePlayerLimitNum] = {
  text = GetS(34264),
  ruleid = "TeamSetMaxNum",
  uiType = uiType.Slider,
  minValue = 2,
  maxValue = 40,
  stepValue = 1,
  checkValue = function(self, value)
    if getCreateLevel() >= 0 then
      return true
    elseif 20 < value then
      return false
    end
    return true
  end,
  getValue = function(self)
    local value = GetWDescEx(self.ruleid)
    if value then
      return {value = value}
    else
      return {value = 6}
    end
  end,
  setValue = function(self, param)
    if not self:checkValue(param.value) then
      return 1
    end
    param.value = math.floor(param.value)
    SetWDescEx(self.ruleid, param.value)
    SetOptionData(ruleId.GamePlayerLimitNum)
  end,
  getMaxValue = function(self)
    local maxplayer = getCreateLevel() >= 0 and self.maxValue or 20
    return maxplayer
  end
}
game_setting[ruleId.GameMiniMapTeams] = {
  text = GetS(301065),
  ruleid = GMRULE_MINIMAP_TEAMS,
  uiType = uiType.ChooseList,
  optionIds = {65, 66},
  optionNames = {
    GetS(6187),
    GetS(6188)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameMiniMapTeams)
  end
}
game_setting[ruleId.GameDisplayName] = {
  text = GetS(6189),
  ruleid = GMRULE_DISPLAY_NAME,
  uiType = uiType.ChooseList,
  optionIds = {
    71,
    72,
    73,
    74
  },
  optionNames = {
    GetS(6190),
    GetS(6191),
    GetS(6192),
    GetS(6193)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameDisplayName)
  end
}
game_setting[ruleId.GameShowSight] = {
  text = GetS(301066),
  ruleid = GMRULE_SHOW_SIGHT,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameShowSight)
  end
}
game_setting[ruleId.GameDisplayScore] = {
  text = GetS(6196),
  ruleid = GMRULE_DISPLAY_SCORE,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameDisplayScore)
  end
}
game_setting[ruleId.GameKillNotify] = {
  text = GetS(301067),
  ruleid = GMRULE_KILLNOTIFY,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local optionId, _ = getRuleValue(self.ruleid)
    return optionId ~= 2 and 0 < optionId
  end,
  setValue = function(self, bopen)
    local optionId = bopen and 1 or 2
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameKillNotify)
  end
}
game_setting[ruleId.GameShowDamage] = {
  text = GetS(34250),
  ruleid = GMRULE_SHOW_DAMAGE,
  uiType = uiType.ChooseList,
  optionIds = {
    98,
    99,
    100,
    101
  },
  optionNames = {
    GetS(34251),
    GetS(34252),
    GetS(34253),
    GetS(34254)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId, _ = getRuleValue(self.ruleid)
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    setRuleValue(self.ruleid, optionId)
    SetOptionData(ruleId.GameShowDamage)
  end
}
game_setting[ruleId.GameShowBloodBar] = {
  text = GetS(301068),
  ruleid = GMRULE_SHOW_BLOOD_BAR,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    local _, value = getRuleValue(self.ruleid)
    return value == 1
  end,
  setValue = function(self, bopen)
    local optionId = 102
    setRuleValue(self.ruleid, optionId, bopen and 1 or 2)
    SetOptionData(ruleId.GameShowBloodBar)
  end
}
game_setting[ruleId.GameShowMusic] = {
  text = GetS(37001),
  ruleid = "qplayerdef",
  uiType = uiType.SwitchButton,
  getValue = function(self)
    return GetWDescEx(self.ruleid) or false
  end,
  setValue = function(self, bshow)
    bshow = bshow or false
    SetWDescEx(self.ruleid, bshow)
    SetOptionData(ruleId.GameShowMusic)
  end
}
game_setting[ruleId.GameShowChatBubble] = {
  text = GetS(37205),
  ruleid = "chatbubbledef",
  uiType = uiType.SwitchButton,
  getValue = function(self)
    return GetWDescEx(self.ruleid) or false
  end,
  setValue = function(self, bshow)
    bshow = bshow or false
    SetWDescEx(self.ruleid, bshow)
    SetOptionData(ruleId.GameShowChatBubble)
  end
}
game_setting[ruleId.GamePlayerSaveData] = {
  uiType = uiType.BackPackGrid,
  ruleid = "GamePlayerSaveData",
  optionIds = {
    PLAYER_ATTR_BAGCONF,
    PLAYER_ATTR_SHORTCUT,
    PLAYER_ATTR_EQUIPCUT,
    PLAYER_ATTR_HP,
    PLAYER_ATTR_STRENGTH,
    PLAYER_ATTR_HUNGER,
    PLAYER_ATTR_MOVESPEED,
    PLAYER_ATTR_ATKANDDEF,
    PLAYER_ATTR_LEVELEXP,
    PLAYER_ATTR_EFFECT,
    PLAYER_ATTR_STARNUM
  },
  optionNames = {
    GetS(34608),
    GetS(301076),
    GetS(34610),
    GetS(34611),
    GetS(1566),
    GetS(34612),
    GetS(34613),
    GetS(301077),
    GetS(301078),
    GetS(301079),
    GetS(34617)
  },
  getValue = function(self)
    local param = {}
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      local bopen, _ = getRuleValue(GMRULE_PLAYERATTR_SAVE)
      if bopen ~= 2 and 0 < bopen then
        for i = 1, #self.optionIds do
          param[i] = {
            option = self.optionIds[i],
            value = gameRule:getPlayerAttrState(self.optionIds[i])
          }
        end
      else
        for i = 1, #self.optionIds do
          param[i] = {
            option = self.optionIds[i],
            value = false
          }
          gameRule:setPlayerAttrState(self.optionIds[i], false)
        end
      end
    end
    return param
  end,
  setValue = function(self, param)
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      gameRule:setPlayerAttrState(param.option, param.value)
      for i = 1, #self.optionIds do
        if param.option and param.option == self.optionIds[i] then
          SetOptionData(ruleId.GamePlayerSaveData, i)
          break
        end
      end
      if param.value then
        setRuleValue(GMRULE_PLAYERATTR_SAVE, 1)
      else
        for i = 1, #self.optionIds do
          local value = gameRule:getPlayerAttrState(self.optionIds[i])
          if value then
            setRuleValue(GMRULE_PLAYERATTR_SAVE, 1)
            return
          end
        end
        setRuleValue(GMRULE_PLAYERATTR_SAVE, 2)
      end
    end
  end
}
game_setting[ruleId.GameModeSinglePlay] = {
  text = GetS(301327),
  tip = GetS(301325),
  ruleid = "singleplay",
  uiType = uiType.SwitchButton,
  value = false,
  getValue = function(self)
    local value = GetWDescEx(self.ruleid)
    if not value then
      self:setValue(true)
      return true
    end
    return value and value == 1
  end,
  setValue = function(self, bopen)
    local value = bopen and 1 or 0
    SetWDescEx(self.ruleid, value)
  end,
  gettip = function(self)
    local value = GetWDescEx(game_setting[ruleId.GameCloudMap].ruleid) or 2
    return value == 2 and GetS(301326) or GetS(301325)
  end
}
game_setting[ruleId.GameCloudMap] = {
  text = GetS(28615),
  tip = GetS(301136),
  ruleid = "cloudMapSwitch",
  isHadOpenUpId = "cloudMapSwitch_isHadOpenUp",
  uiType = uiType.ChooseListContentText,
  child = {
    ruleId.GameModeSinglePlay
  },
  optionIds = {2, 1},
  optionNames = {
    GetS(301124),
    GetS(301123)
  },
  optionDes = {
    GetS(301126),
    GetS(301125)
  },
  optionLinkUrl = {
    [1] = "https://kfz.mini1.cn/create-center/#/official-news-details/15?openBrowser=3&portrait=2",
    [2] = "https://kfz.mini1.cn/create-center/#/official-news-details/15?openBrowser=3&portrait=2"
  },
  getValue = function(self, param)
    param.ix = 1
    local value = GetWDescEx(self.ruleid)
    for k, v in pairs(self.optionIds) do
      if v == value then
        param.ix = k
      end
    end
    return param
  end,
  setValue = function(self, param)
    if param.ix then
      SetOptionData(ruleId.GameCloudMap)
      local value = self.optionIds[param.ix]
      game_setting[ruleId.GameModeSinglePlay]:setValue(value ~= 1)
      return SetWDescEx(self.ruleid, value)
    end
  end,
  checkIsUpdate = function(self)
    local value = GetWDescEx(self.isHadOpenUpId)
    if value == 1 then
      return true
    end
    if ClientCurGame:isInGame() then
      local worldInfo = AccountManager:getCurWorldDesc()
      local owid = G_GetFromMapid()
      local isCloudInSvr = false
      local cacheSelfMap
      if mapservice and mapservice.selfMapInfoList and mapservice.selfMapInfoList[owid] then
        cacheSelfMap = mapservice.selfMapInfoList[owid]
      elseif mapservice and mapservice.selfRecreationInfoList and mapservice.selfRecreationInfoList[owid] then
        cacheSelfMap = mapservice.selfRecreationInfoList[owid]
      end
      if cacheSelfMap then
        isCloudInSvr = cacheSelfMap.cloud == 1
      end
      if worldInfo and worldInfo.open and worldInfo.open == 1 and isCloudInSvr then
        SetWDescEx(self.isHadOpenUpId, 1)
        local mapTypeValue = GetWDescEx(self.ruleid)
        if mapTypeValue and mapTypeValue == 1 then
        else
          SetWDescEx(self.ruleid, 1)
        end
        return true
      end
    end
  end,
  linkBtnCallback = function(self, idx)
    open_http_link(self.optionLinkUrl[idx], "posting")
  end,
  configData = function(self)
    self:checkIsUpdate()
  end
}
game_setting[ruleId.GameTeamEnable] = {
  text = GetS(301056),
  uiType = uiType.Team,
  childView = detailView.TeamSet,
  ruleid = ruleId.GameTeamEnable,
  defaults = {
    GetS(713),
    GetS(714),
    GetS(715),
    GetS(717),
    GetS(718),
    GetS(716)
  },
  teamColor = {
    {
      r = 229,
      g = 57,
      b = 53
    },
    {
      r = 30,
      g = 136,
      b = 229
    },
    {
      r = 67,
      g = 160,
      b = 71
    },
    {
      r = 253,
      g = 216,
      b = 53
    },
    {
      r = 251,
      g = 140,
      b = 0
    },
    {
      r = 94,
      g = 53,
      b = 177
    }
  },
  maxplayer = 40,
  nextplayer = 0,
  maxValue = 6,
  getValue = function(self)
    local values = {}
    self.nextplayer = self.maxplayer
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      if gameRule:getTeamEnable(0) then
        return {}
      end
      for i = 1, 6 do
        if gameRule:getTeamEnable(i) then
          local name = gameRule:getTeamName(i) or ""
          name = name ~= "" and name or self.defaults[i]
          local playernum = gameRule:getTeamPlayerNum(i)
          self.nextplayer = self.nextplayer - playernum
          if self.nextplayer < 0 then
            self.nextplayer = 0
          end
          table.insert(values, {
            ix = i,
            value = true,
            num = playernum,
            name = name
          })
        end
      end
    end
    return values
  end,
  addValue = function(self)
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      for i = 1, 6 do
        if false == gameRule:getTeamEnable(i) then
          self:setValue({
            {ix = i, value = true}
          })
          local name = self.defaults[i]
          gameRule:setTeamName(name, i)
          local num = self.nextplayer
          if 5 < num then
            num = 5
          end
          gameRule:setTeamPlayerNum(num, i)
          ResetGamePlayerLimitType()
          break
        end
      end
    end
  end,
  setValue = function(self, param)
    local value = false
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      SetOptionData(ruleId.GameTeamEnable)
      for ix, v in pairs(param) do
        if gameRule and v.ix then
          if v.value and v.ix ~= 0 then
            gameRule:setTeamEnable(0, false)
            value = true
          end
          gameRule:setTeamEnable(v.ix, v.value or false)
          gameRule:setTeamPlayerNum(0, v.ix)
        end
      end
      local teams = self:getValue()
      if not value and #teams == 0 then
        gameRule:setTeamEnable(0, true)
      end
      if 0 < #teams then
        local isAllZero = true
        for i = 1, 6 do
          if gameRule:getTeamEnable(i) then
            local playernum = gameRule:getTeamPlayerNum(i)
            if 0 < playernum then
              isAllZero = false
            end
          end
        end
        if isAllZero then
          for i = 1, 6 do
            if gameRule:getTeamEnable(i) then
              gameRule:setTeamPlayerNum(1, i)
              break
            end
          end
        end
      end
      local optionId = 8
      setRuleValue(GMRULE_TEAMNUM, optionId, #teams)
      ResetGamePlayerLimitType()
    end
  end
}
game_setting[ruleId.GameTeamName] = {
  text = GetS(26105),
  uiType = uiType.Rename,
  ruleid = ruleId.GameTeamName,
  defaults = {
    GetS(748),
    GetS(713),
    GetS(714),
    GetS(715),
    GetS(716),
    GetS(717),
    GetS(718)
  },
  getValue = function(self, teamid)
    teamid = teamid or 0
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      local value = gameRule:getTeamName(teamid) or ""
      return value ~= "" and value or self.defaults[teamid + 1]
    end
  end,
  setValue = function(self, value, teamid)
    SetOptionData(ruleId.GameTeamName)
    teamid = teamid or 0
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule and value ~= "" then
      return gameRule:setTeamName(value, teamid)
    end
  end
}
game_setting[ruleId.GameTeamPlayerNum] = {
  text = GetS(26106),
  ruleid = ruleId.GameTeamPlayerNum,
  uiType = uiType.Slider,
  minValue = 0,
  maxValue = 40,
  stepValue = 1,
  maxplayer = 40,
  nextplayer = 0,
  getValue = function(self, teamid)
    teamid = teamid or 0
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      self.nextplayer = self.maxplayer
      local value = 0
      for i = 1, 6 do
        if gameRule:getTeamEnable(i) then
          local playernum = gameRule:getTeamPlayerNum(i)
          if i == teamid then
            value = playernum
          end
          self.nextplayer = self.nextplayer - playernum
          if 0 > self.nextplayer then
            self.nextplayer = 0
          end
        end
      end
      return {
        value = value,
        nextplayer = self.nextplayer
      }
    end
  end,
  setValue = function(self, param, teamid)
    SetOptionData(ruleId.GameTeamPlayerNum)
    teamid = teamid or 0
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule and param.value then
      param.value = math.floor(param.value)
      local total = 0
      local teams = 0
      for i = 1, 6 do
        if gameRule:getTeamEnable(i) then
          teams = teams + 1
          local playernum = gameRule:getTeamPlayerNum(i)
          if i ~= teamid then
            total = total + playernum
          end
        end
      end
      if total + param.value > self.maxplayer then
        return 1
      end
      gameRule:setTeamPlayerNum(param.value, teamid)
      if 0 < teams then
        local isAllZero = true
        for i = 1, 6 do
          if gameRule:getTeamEnable(i) then
            local playernum = gameRule:getTeamPlayerNum(i)
            if 0 < playernum then
              isAllZero = false
            end
          end
        end
        if isAllZero then
          for i = 1, 6 do
            if gameRule:getTeamEnable(i) then
              gameRule:setTeamPlayerNum(1, i)
              break
            end
          end
        end
      end
      ResetGamePlayerLimitType()
    end
  end
}
game_setting[ruleId.GameTeamPremit] = {
  text = GetS(301060),
  uiType = uiType.SwitchButtonList,
  margins = false,
  ruleid = CUSTOM_PERMIT_ENABLE,
  child = {
    ruleId.PlayerBlockOperate,
    ruleId.PlayerBehaviorOperate
  },
  getValue = function(self, teamid)
    teamid = teamid or 0
    return getCustomRuleValue(self.ruleid, teamid)
  end,
  setValue = function(self, bopen, teamid)
    teamid = teamid or 0
    setCustomRuleValue(self.ruleid, bopen, teamid)
    SetOptionData(ruleId.GameTeamPremit)
  end
}
game_setting[ruleId.GameTeamAttrEnable] = {
  text = GetS(301061),
  uiType = uiType.SwitchButtonList,
  margins = false,
  ruleid = CUSTOM_ATTRS_ENABLE,
  child = {
    ruleId.PlayerAttrMaxHP,
    ruleId.PlayerAttrHunger,
    ruleId.PlayerAttrAttackPhy,
    ruleId.PlayerAttrAttackDef,
    ruleId.PlayerAttrDefPhy,
    ruleId.PlayerAttrDefElem,
    ruleId.PlayerAttrSpeed
  },
  getValue = function(self, teamid)
    teamid = teamid or 0
    return getCustomRuleValue(self.ruleid, teamid)
  end,
  setValue = function(self, bopen, teamid)
    teamid = teamid or 0
    setCustomRuleValue(self.ruleid, bopen, teamid)
    SetOptionData(ruleId.GameTeamAttrEnable)
  end
}
game_setting[ruleId.GameTeamShortcut] = {
  text = GetS(301062),
  ruleid = CUSTOM_ITEMS_ENABLE,
  uiType = uiType.SwitchButtonList,
  margins = false,
  child = {
    ruleId.TurnToPlayerShort,
    ruleId.TurnToPlayerBackPack
  },
  getValue = function(self, teamid)
    teamid = teamid or 0
    return getCustomRuleValue(self.ruleid, teamid)
  end,
  setValue = function(self, bopen, teamid)
    teamid = teamid or -1
    setCustomRuleValue(self.ruleid, bopen, teamid)
    SetOptionData(ruleId.GameTeamShortcut)
  end
}
game_setting[ruleId.GameTeamModel] = {
  text = GetS(301063),
  uiType = uiType.SwitchButtonList,
  margins = false,
  ruleid = CUSTOM_MODEL_ENABLE,
  child = {
    ruleId.PlayerAttrModelSet
  },
  getValue = function(self, teamid)
    teamid = teamid or -1
    return getCustomRuleValue(self.ruleid, teamid)
  end,
  setValue = function(self, bopen, teamid)
    teamid = teamid or -1
    setCustomRuleValue(self.ruleid, bopen, teamid)
    SetOptionData(ruleId.GameTeamModel)
  end
}
game_setting[ruleId.TurnToPlayerShort] = {
  text = GetS(34187),
  editText = "",
  uiType = uiType.JumpToView,
  childView = detailView.PlayerShort
}
game_setting[ruleId.TurnToPlayerBackPack] = {
  text = GetS(34188),
  editText = "",
  uiType = uiType.JumpToView,
  childView = detailView.PlayerBackPack
}
game_setting[ruleId.TurnToPlayerEquip] = {
  text = GetS(34217),
  editText = "",
  uiType = uiType.JumpToView,
  childView = detailView.PlayerEquip
}
game_setting[ruleId.PlayerShort] = {
  text = GetS(34187),
  uiType = uiType.BackPackGrid,
  ruleid = ruleId.PlayerShort,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = {}
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      for i = 0, 7 do
        local itemDef = gameRule:getPlayerBaseItem(i + SHORTCUT_START_INDEX, teamid)
        if itemDef and 0 < itemDef:getID() then
          table.insert(value, {
            itemid = itemDef:getID(),
            itemnum = itemDef:getNum()
          })
        end
      end
    end
    return value
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      for ix, v in pairs(param) do
        if 0 <= ix and ix <= 7 then
          gameRule:setPlayerBaseItem(ix - 1 + SHORTCUT_START_INDEX, v.itemid, v.itemnum, teamid)
        end
      end
    end
    SetOptionData(ruleId.PlayerShort)
  end
}
game_setting[ruleId.PlayerBackPack] = {
  text = GetS(34188),
  uiType = uiType.BackPackGrid,
  ruleid = ruleId.PlayerBackPack,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = {}
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      for i = 0, 29 do
        local itemDef = gameRule:getPlayerBaseItem(i + BACKPACK_START_INDEX, teamid)
        if itemDef and 0 < itemDef:getID() then
          table.insert(value, {
            itemid = itemDef:getID(),
            itemnum = itemDef:getNum()
          })
        end
      end
    end
    return value
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      for ix, v in pairs(param) do
        if 0 <= ix and ix <= 29 then
          gameRule:setPlayerBaseItem(ix - 1 + BACKPACK_START_INDEX, v.itemid, v.itemnum, teamid)
        end
      end
    end
    SetOptionData(ruleId.PlayerBackPack)
  end
}
game_setting[ruleId.PlayerEquip] = {
  text = GetS(34217),
  uiType = uiType.BackPackGrid,
  ruleid = ruleId.PlayerEquip,
  oper = false,
  getValue = function(self, teamid)
    teamid = teamid or -1
    local value = {}
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      for i = 0, 4 do
        local itemDef = gameRule:getPlayerBaseItem(i + EQUIP_START_INDEX, teamid)
        if itemDef then
          value[i + 1] = {
            itemid = itemDef:getID(),
            itemnum = itemDef:getNum()
          }
        else
          value[i + 1] = {itemid = 0, itemnum = 0}
        end
      end
    end
    return value
  end,
  setValue = function(self, param, teamid)
    teamid = teamid or -1
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      for ix, v in pairs(param) do
        if 0 <= ix and ix <= 4 then
          gameRule:setPlayerBaseItem(ix - 1 + EQUIP_START_INDEX, v.itemid, v.itemnum, teamid)
        end
      end
    end
    SetOptionData(ruleId.PlayerEquip)
  end,
  removeValue = function(self, param, teamid)
    teamid = teamid or -1
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      gameRule:setPlayerBaseItem(param - 1 + EQUIP_START_INDEX, 0, 0, teamid)
    end
  end
}
game_setting[ruleId.GameExpTotal] = {
  text = GetS(34200),
  uiType = uiType.FlatTitle,
  getValue = function(self)
    local param = {}
    local sum = 0
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      local icount = getLevelModelAttr(LEVEL_MODE_MAXLEVEL)
      for i = 0, icount - 1 do
        param[i + 1] = gameRule:getLevelExp(i)
        sum = sum + param[i + 1]
      end
    end
    return sum
  end,
  reSetValue = function(self)
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      local levelList = GetInst("GameBaseSettingUIInterface"):GetRecord()
      local icount = getLevelModelAttr(LEVEL_MODE_MAXLEVEL)
      for i = 0, icount - 1 do
        if levelList[i] then
          gameRule:setLevelExp(i - 1, levelList[i])
        end
      end
    end
    SetOptionData(ruleId.GameExpTotal)
  end
}
game_setting[ruleId.GameExpQuickSet] = {
  text = GetS(34201),
  uiType = uiType.ShowAndHide,
  bShrink = true,
  child = {
    ruleId.GameExpLevelZoom,
    ruleId.GameExpZoom,
    ruleId.GameExpCurve
  },
  setValue = function(self, fastsetType, nLevel1, nLevel2, nExp1, nExp2)
    local levelList = {}
    if fastsetType == 1 then
      levelList = self:FastSetData1(nLevel1, nLevel2, nExp1, nExp2)
    elseif fastsetType == 2 then
      levelList = self:FastSetData2(nLevel1, nLevel2, nExp1, nExp2)
    elseif fastsetType == 3 then
      levelList = self:FastSetData3(nLevel1, nLevel2, nExp1, nExp2)
    end
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      for i = nLevel1, nLevel2 do
        if levelList[i] then
          gameRule:setLevelExp(i - 1, levelList[i].value)
        end
      end
    end
    SetOptionData(ruleId.GameExpQuickSet)
    return levelList
  end,
  GetInitalExpData = function(self)
    local ExpData = {}
    for i = 1, 50 do
      ExpData[i] = {value = 100}
    end
    return ExpData
  end,
  FastSetData1 = function(self, nLevel1, nLevel2, nExp1, nExp2)
    local ExpData = self:GetInitalExpData()
    if nLevel1 < nLevel2 then
      local a = (nExp1 - nExp2) / (nLevel1 - nLevel2)
      local b = nExp1 - a * nLevel1
      local index = 1
      for i = nLevel1, nLevel2 do
        local exp = a * i + b
        ExpData[index] = {}
        ExpData[index].value = math.floor(exp + 0.5)
        index = index + 1
      end
    end
    return ExpData
  end,
  FastSetData2 = function(self, nLevel1, nLevel2, nExp1, nExp2)
    local ExpData = self:GetInitalExpData()
    if nLevel1 < nLevel2 then
      local a = (nExp1 - nExp2) / (nLevel1 * nLevel1 * nLevel1 - nLevel2 * nLevel2 * nLevel2)
      local b = nExp1 - a * (nLevel1 * nLevel1 * nLevel1)
      local index = 1
      for i = nLevel1, nLevel2 do
        local exp = a * (i * i * i) + b
        ExpData[index] = {}
        ExpData[index].value = math.floor(exp + 0.5)
        index = index + 1
      end
    end
    return ExpData
  end,
  FastSetData3 = function(self, nLevel1, nLevel2, nExp1, nExp2)
    local c = 0.3
    local ExpData = self:GetInitalExpData()
    if nLevel1 < nLevel2 then
      local a = (nExp1 - nExp2) / (nLevel1 ^ c - nLevel2 ^ c)
      local b = nExp1 - a * nLevel1 ^ c
      local index = 1
      for i = nLevel1, nLevel2 do
        local exp = a * i ^ c + b
        ExpData[index] = {}
        ExpData[index].value = math.floor(exp + 0.5)
        index = index + 1
      end
    end
    return ExpData
  end
}
game_setting[ruleId.GameExpLevelZoom] = {
  text = GetS(34202),
  uiType = uiType.MinAndMax,
  getValue = function(self)
    local defaultMin = 1
    local defaultMax = getLevelModelAttr(LEVEL_MODE_MAXLEVEL)
    local _min, _max = GetInst("GameBaseSettingUIInterface"):GetLevelMinMax(defaultMin, defaultMax)
    local param = {min = _min, max = _max}
    return param
  end,
  setValue = function(self, min, max)
    GetInst("GameBaseSettingUIInterface"):SetLevelMinMax(min, max)
    SetOptionData(ruleId.GameExpLevelZoom)
  end,
  getMaxSize = function(self)
    return getLevelModelAttr(LEVEL_MODE_MAXLEVEL)
  end
}
game_setting[ruleId.GameExpZoom] = {
  text = GetS(34203),
  uiType = uiType.MinAndMax,
  getValue = function(self)
    local defaultMin = 1
    local defaultMax = 9999
    local _min, _max = GetInst("GameBaseSettingUIInterface"):GetExpMinMax(defaultMin, defaultMax)
    local param = {min = _min, max = _max}
    return param
  end,
  setValue = function(self, min, max)
    GetInst("GameBaseSettingUIInterface"):SetExpMinMax(min, max)
    SetOptionData(ruleId.GameExpZoom)
  end,
  getMaxSize = function(self)
    return 9999
  end
}
game_setting[ruleId.GameExpCurve] = {
  text = GetS(34204),
  uiType = uiType.ChooseList,
  optionIds = {
    1,
    2,
    3
  },
  optionNames = {
    GetS(34205),
    GetS(34206),
    GetS(34207)
  },
  getValue = function(self)
    local param = {
      value = self.optionIds[1],
      ix = 1
    }
    local optionId = GetInst("GameBaseSettingUIInterface"):GetExpCurve()
    for index = 1, #self.optionIds do
      if optionId == self.optionIds[index] then
        param.ix = index
        param.value = optionId
        break
      end
    end
    return param
  end,
  setValue = function(self, param)
    local optionId = self.optionIds[1]
    if param.value then
      param.value = math.floor(param.value)
      optionId = param.value
    elseif param.ix then
      optionId = self.optionIds[param.ix]
    end
    GetInst("GameBaseSettingUIInterface"):SetExpCurve(optionId)
    SetOptionData(ruleId.GameExpCurve)
  end
}
game_setting[ruleId.GameExpSlider] = {
  text = GetS(934),
  uiType = uiType.Slider,
  minValue = 1,
  maxValue = 9999,
  stepValue = 1,
  getValue = function(self, levelix)
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule and levelix - 1 >= 0 then
      local value = gameRule:getLevelExp(levelix - 1)
      return {value = value}
    end
    return {value = 0}
  end,
  setValue = function(self, param, levelix)
    if not levelix then
      return
    end
    if -1 == levelix then
      return
    end
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      param.value = math.floor(param.value)
      gameRule:setLevelExp(levelix - 1, param.value)
    end
    SetOptionData(ruleId.GameExpSlider)
  end
}
game_setting[ruleId.GameRankShowEnable] = {
  text = GetS(301089),
  ruleid = ruleId.GameRankShowEnable,
  uiType = uiType.SwitchButton,
  getValue = function(self)
    if RankSetData then
      return RankSetData:GetRankEnable() == 1
    end
  end,
  setValue = function(self, bopen)
    if RankSetData then
      SetOptionData(ruleId.GameRankShowEnable)
      return RankSetData:SetRankEnable(bopen and 1 or 2)
    end
  end
}
game_setting[ruleId.GameRankName] = {
  text = GetS(301091),
  ruleid = ruleId.GameRankName,
  uiType = uiType.Rename,
  getValue = function(self, ix)
    if RankSetData then
      return RankSetData:GetRankName(ix)
    end
  end,
  setValue = function(self, value, ix)
    if RankSetData then
      SetOptionData(ruleId.GameRankName)
      return RankSetData:SetRankName(ix, value)
    end
  end
}
game_setting[ruleId.GameRankConent] = {
  text = GetS(301096),
  tip = GetS(301114),
  ruleid = ruleId.GameRankConent,
  uiType = uiType.ChooseList,
  optionIds = {
    MapRankType.Score,
    MapRankType.Kill,
    MapRankType.Die,
    MapRankType.Varlib
  },
  optionNames = {
    GetS(301097),
    GetS(301098),
    GetS(301099),
    GetS(301100)
  },
  detailViews = {
    "",
    "",
    "",
    detailView.MapRankVarlib
  },
  getValue = function(self, param)
    if RankSetData then
      local ix = param.ix or 1
      local param = {
        value = self.optionIds[1],
        ix = 1
      }
      local value = RankSetData:GetRankContent(ix)
      for index = 1, #self.optionIds do
        if value == self.optionIds[index] then
          param.ix = index
          param.value = value
          break
        end
      end
      return param
    end
  end,
  setValue = function(self, param, ordata)
    if RankSetData then
      local optionId = self.optionIds[1]
      if param.value then
        optionId = param.value
      elseif param.ix then
        optionId = self.optionIds[param.ix]
      end
      RankSetData:SetRankContent(ordata.ix, optionId)
      SetOptionData(ruleId.GameRankConent)
    end
  end,
  checkoptionIds = function(self, param)
    if param and param.ix then
      local name = ""
      local value = RankSetData:GetRankContent(param.ix)
      if value == 4 then
        local varid = RankSetData:GetRankVarID(param.ix)
        local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
        if SSLibVar then
          local def = SSLibVar:GetConfigById(varid)
          if def then
            name = def.name
          end
        end
      end
      if RankSetData:GetRankScope(param.ix) == MapRankScope.Cloud then
        self.optionIds = {
          MapRankType.Varlib
        }
        self.optionNames = {
          name == "" and GetS(301100) or name
        }
      else
        self.optionIds = {
          MapRankType.Score,
          MapRankType.Kill,
          MapRankType.Die,
          MapRankType.Varlib
        }
        self.optionNames = {
          GetS(301097),
          GetS(301098),
          GetS(301099),
          name == "" and GetS(301100) or name
        }
      end
    end
  end,
  checkSpcData = function(self, param)
    if param and param.ix then
      local value = RankSetData:GetRankContent(param.ix)
      if value == 4 then
        local varid = RankSetData:GetRankVarID(param.ix)
        local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
        if SSLibVar then
          local def = SSLibVar:GetConfigById(varid)
          if def then
            return true
          end
        end
      end
    end
    return false
  end
}
game_setting[ruleId.GameRankSort] = {
  text = GetS(301101),
  ruleid = ruleId.GameRankSort,
  uiType = uiType.ChooseList,
  optionIds = {
    MakRankSortType.Up,
    MakRankSortType.Down,
    MakRankSortType.List
  },
  optionNames = {
    GetS(301103),
    GetS(301102),
    GetS(301104)
  },
  getValue = function(self, param)
    if RankSetData then
      local ix = param.ix or 1
      local param = {
        value = self.optionIds[1],
        ix = 1
      }
      local value = RankSetData:GetRankSort(ix)
      for index = 1, #self.optionIds do
        if value == self.optionIds[index] then
          param.ix = index
          param.value = value
          break
        end
      end
      return param
    end
  end,
  setValue = function(self, param, ordata)
    if RankSetData then
      local optionId = self.optionIds[1]
      if param.value then
        optionId = param.value
      elseif param.ix then
        optionId = self.optionIds[param.ix]
      end
      if optionId == MakRankSortType.List and RankSetData:GetRankScope(ordata.ix) == MapRankScope.Cloud then
        return 1
      end
      RankSetData:SetRankSort(ordata.ix, optionId)
      SetOptionData(ruleId.GameRankScope)
    end
  end,
  checkoptionIds = function(self, param)
    if param and RankSetData:GetRankScope(param.ix) == MapRankScope.Cloud then
      self.optionIds = {
        MakRankSortType.Up,
        MakRankSortType.Down
      }
      self.optionNames = {
        GetS(301103),
        GetS(301102)
      }
    else
      self.optionIds = {
        MakRankSortType.Up,
        MakRankSortType.Down,
        MakRankSortType.List
      }
      self.optionNames = {
        GetS(301103),
        GetS(301102),
        GetS(301104)
      }
    end
  end
}
game_setting[ruleId.GameRankSelfShow] = {
  text = GetS(301120),
  ruleid = ruleId.GameRankSelfShow,
  uiType = uiType.SwitchButton,
  getValue = function(self, param)
    if RankSetData then
      local ix = param.ix or 1
      local value = RankSetData:GetShowSelf(ix)
      return value == 1
    end
  end,
  setValue = function(self, value, param)
    if RankSetData then
      SetOptionData(ruleId.GameRankSelfShow)
      return RankSetData:SetShowSelf(param.ix, value and 1 or 2)
    end
  end
}
game_setting[ruleId.GameRankClassify] = {
  text = GetS(301105),
  ruleid = ruleId.GameRankClassify,
  uiType = uiType.ChooseListList,
  child = {
    ruleId.GameRankSelfShow
  },
  getChild = function(self, param)
    local ix = param.ix or 1
    local value = RankSetData:GetRankClassify(ix)
    if value == MapRankClassify.Player then
      return {
        ruleId.GameRankSelfShow
      }
    end
    return {}
  end,
  optionIds = {
    MapRankClassify.Player,
    MapRankClassify.Team,
    MapRankClassify.All
  },
  optionNames = {
    GetS(301106),
    GetS(301107),
    GetS(301108)
  },
  getValue = function(self, param)
    if RankSetData then
      local ix = param.ix or 1
      local param = {
        value = self.optionIds[1],
        ix = 1
      }
      local value = RankSetData:GetRankClassify(ix)
      for index = 1, #self.optionIds do
        if value == self.optionIds[index] then
          param.ix = index
          param.value = value
          break
        end
      end
      return param
    end
  end,
  setValue = function(self, param, ordata)
    if RankSetData then
      local optionId = self.optionIds[1]
      if param.value then
        optionId = param.value
      elseif param.ix then
        optionId = self.optionIds[param.ix]
      end
      if optionId ~= MapRankClassify.Player and RankSetData:GetRankScope(ordata.ix) == MapRankScope.Cloud then
        return 1
      end
      RankSetData:SetRankClassify(ordata.ix, optionId)
      SetOptionData(ruleId.GameRankScope)
    end
  end,
  checkoptionIds = function(self, param)
    if param and RankSetData:GetRankScope(param.ix) == MapRankScope.Cloud then
      self.optionIds = {
        MapRankClassify.Player
      }
      self.optionNames = {
        GetS(301106)
      }
    else
      self.optionIds = {
        MapRankClassify.Player,
        MapRankClassify.Team,
        MapRankClassify.All
      }
      self.optionNames = {
        GetS(301106),
        GetS(301107),
        GetS(301108)
      }
    end
  end
}
game_setting[ruleId.GameRankScope] = {
  text = GetS(301092),
  tip = GetS(301093),
  margins = false,
  ruleid = ruleId.GameRankScope,
  uiType = uiType.ChooseListList,
  child = {
    ruleId.GameRankConent,
    ruleId.GameRankSort,
    ruleId.GameRankClassify
  },
  optionIds = {
    MapRankScope.Single,
    MapRankScope.Cloud
  },
  optionNames = {
    GetS(301094),
    GetS(301095)
  },
  getValue = function(self, param)
    if RankSetData then
      local ix = param.ix or 1
      local param = {
        value = self.optionIds[1],
        ix = 1
      }
      local value = RankSetData:GetRankScope(ix)
      for index = 1, #self.optionIds do
        if value == self.optionIds[index] then
          param.ix = index
          param.value = value
          break
        end
      end
      return param
    end
  end,
  setValue = function(self, param, ordata)
    if RankSetData then
      local optionId = self.optionIds[1]
      if param.value then
        optionId = param.value
      elseif param.ix then
        optionId = self.optionIds[param.ix]
      end
      RankSetData:SetRankScope(ordata.ix, optionId)
      SetOptionData(ruleId.GameRankScope)
    end
  end
}
game_setting[ruleId.GameRankIcon] = {
  text = GetS(301109),
  oper = false,
  uiType = uiType.BackPackGrid,
  ruleid = ruleId.GameRankIcon,
  optionIds = {
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10
  },
  optionNames = {},
  getValue = function(self, ix)
    if RankSetData then
      local param = {
        value = self.optionIds[1],
        ix = 1
      }
      local value = RankSetData:GetRankIconIx(ix)
      for index = 1, #self.optionIds do
        if value == self.optionIds[index] then
          param.ix = index
          param.value = value
          break
        end
      end
      return param
    end
  end,
  setValue = function(self, param, ordata)
    if RankSetData then
      local optionId = self.optionIds[1]
      if param.value then
        optionId = param.value
      elseif param.ix then
        optionId = self.optionIds[param.ix]
      end
      RankSetData:SetRankIconIx(ordata.ix, optionId)
      SetOptionData(ruleId.GameRankIcon)
    end
  end
}
game_setting[ruleId.GameRankEnable] = {
  text = GetS(301090),
  uiType = uiType.Team,
  childView = detailView.MapRankSet,
  ruleid = ruleId.GameRankEnable,
  maxValue = 5,
  defaults = {"", ""},
  getValue = function(self)
    if RankSetData then
      return RankSetData:GetRankInfo()
    end
    return {}
  end,
  addValue = function(self)
    if #self:getValue() < self.maxValue then
      RankSetData:AddRankInfo()
    end
  end,
  removeValue = function(self, param)
    for ix, v in pairs(param) do
      if not v.value and v.ix then
        RankSetData:RemoveRankInfo(v.ix)
      end
    end
  end,
  setValue = function(self, param)
    RankSetData:SetRankInfo(param.ix, param)
  end
}
game_setting[ruleId.GameRankVaridInfo] = {
  text = GetS(301113),
  uiType = uiType.VarListItem,
  ruleid = ruleId.GameRankVaridInfo,
  values = {},
  clear = function(self)
    self.values = {}
  end,
  initData = function(self, values)
    self.values = values
  end,
  getValue = function(self, ix)
    return self.values[ix]
  end,
  setValue = function(self, param)
    if param and param.ix and self.values[param.ix] then
      self.values[param.ix].iscloud = param.values
      local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
      if SSLibVar then
        SSLibVar:SetDataByCategory(self.values[param.ix].id, self.values[param.ix].name, self.values[param.ix].def, self.values[param.ix].iscloud)
      end
    end
  end,
  setParantValue = function(self, param)
    if RankSetData then
      if not param.iscloud and RankSetData:GetRankScope(param.ix) == MapRankScope.Cloud then
        return 1
      end
      return RankSetData:SetRankVarID(param.ix, param.value)
    end
  end
}
game_setting[ruleId.GameForDev3] = {
  text = "\228\184\187\231\149\140\233\157\162\232\174\190\231\189\174\230\140\137\233\146\174\231\137\185\230\174\138\228\189\156\231\148\168\229\188\128\229\133\179",
  ruleid = ruleId.GameForDev3,
  uiType = uiType.SwitchButton,
  value = false,
  getValue = function(self)
    return self.value
  end,
  setValue = function(self, bopen)
    self.value = bopen
  end
}
game_setting[ruleId.GameDirection] = {
  text = GetS(301228),
  ruleid = ruleId.GameDirection,
  uiType = uiType.Direction
}
