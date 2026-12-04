if not SandboxClass then
  assert(false)
  return
end
local WorldGen = SandboxClass:Class("WorldGen")
WorldGen.m_pSceneAreaMgr = nil

function WorldGen:constructor(param)
  self._mgr = WorldGen
  self._cptr = param
  setmetatable(self, {
    __index = function(t, k)
      if t._mgr[k] then
        return t._mgr[k]
      end
      local cmgr = param
      local f = cmgr and cmgr[k]
      if type(f) == "function" then
        return function(self, ...)
          return f(cmgr, ...)
        end
      end
    end,
    __newindex = function(t, k, v)
      t._mgr[k] = v
    end
  })
end

function WorldGen:getCustonGameTime()
  if WorldMgr and WorldMgr:isGameMakerRunMode() then
    local time = 0
    time = WorldMgr:getGameRuleValue(GMRULE_ENDTIME, time)
    return time * 60
  end
  return 0
end

function WorldGen:getWorldHour()
  if WorldMgr and WorldMgr.getTimeHour then
    return WorldMgr:getTimeHour()
  end
  return 0
end

function WorldGen:setCameraEditState(state)
  if WorldMgr and WorldMgr.setCameraEditState then
    return WorldMgr:setCameraEditState(state)
  end
end

function WorldGen:getCustomCameraConfig(state)
  if WorldMgr and WorldMgr.getCustomCameraConfig then
    return WorldMgr:getCustomCameraConfig()
  end
  return nil
end

function WorldGen:coordDivBlock(x)
  local n = math.floor(x / BLOCK_SIZE)
  return x - n * BLOCK_SIZE < 0 and n - 1 or n
end

function WorldGen:ignoreSave()
  return not WorldMgr:needSave(4294967295)
end

function WorldGen:gotoToolMode(nToolModeState)
  nToolModeState = nToolModeState or 1
  if WorldMgr and WorldMgr.gotoToolMode then
    return WorldMgr:gotoToolMode(self._cptr, nToolModeState)
  end
  return false
end

function WorldGen:getToolModeCurType()
  if WorldMgr and WorldMgr.getToolModeCurType then
    return WorldMgr:getToolModeCurType()
  end
  return 0
end

function WorldGen:quitToolMode()
  if WorldMgr and WorldMgr.quitToolMode then
    return WorldMgr:quitToolMode()
  end
  return 0
end

function WorldGen:getDeveloperFlag()
  if WorldMgr and WorldMgr.getDeveloperFlag then
    return WorldMgr:getDeveloperFlag()
  end
  return 0
end

function WorldGen:getCameraEditState()
  if WorldMgr then
    return WorldMgr:getCameraEditState()
  end
  return CAMERA_EDIT_STATE_NULL
end

function WorldGen:isCustomGame()
  if WorldMgr then
    return WorldMgr:isGameMakerRunMode()
  end
  return false
end

function WorldGen:isCreativeMode()
  if WorldMgr then
    return WorldMgr:isCreativeMode()
  end
  return false
end

function WorldGen:isGodMode()
  if WorldMgr then
    return WorldMgr:isGodMode()
  end
  return false
end

function WorldGen:isExtremityMode()
  if WorldMgr then
    return WorldMgr:isExtremityMode()
  end
  return false
end

function WorldGen:isFreeMode()
  if WorldMgr then
    return WorldMgr:isFreeMode()
  end
  return 0
end

function WorldGen:isSurviveMode()
  if WorldMgr then
    return WorldMgr:isSurviveMode()
  end
  return false
end

function WorldGen:isGameMakerMode()
  if WorldMgr then
    return WorldMgr:isGameMakerMode()
  end
  return false
end

function WorldGen:isGameMakerRunMode()
  if WorldMgr then
    return WorldMgr:isGameMakerRunMode()
  end
  return false
end

function WorldGen:isGameMakerToolMode()
  if WorldMgr then
    return WorldMgr:isGameMakerToolMode()
  end
  return false
end

function WorldGen:isCreateRunMode()
  if WorldMgr then
    return WorldMgr:isCreateRunMode()
  end
  return false
end

function WorldGen:isNewSandboxNodeGame()
  if WorldMgr then
    return WorldMgr:isNewSandboxNodeGame()
  end
  return false
end

function WorldGen:isNewSandboxNodeStudioEditMode()
  if WorldMgr then
    return WorldMgr:isNewSandboxNodeStudioEditMode()
  end
  return false
end

function WorldGen:isNewSandboxNodeGameRunMode()
  if WorldMgr then
    return WorldMgr:isNewSandboxNodeGameRunMode()
  end
  return false
end

function WorldGen:isNewSandboxNodeStudioRunMode()
  if WorldMgr then
    return WorldMgr:isNewSandboxNodeStudioRunMode()
  end
  return false
end

function WorldGen:setHours(hours)
  if WorldMgr then
    WorldMgr:setHours(hours)
    WorldMgr:setLockTime(hours)
  end
end

function WorldGen:getSceneAreaMgr()
  if self.m_pSceneAreaMgr == nil then
    self.m_pSceneAreaMgr = SceneAreaManager:create()
  end
  return self.m_pSceneAreaMgr
end

function WorldGen:onDestructor()
  self.m_pSceneAreaMgr = nil
end

function WorldGen:getRuleOptionVal(ruleId)
  if WorldMgr then
    local val = 0
    val = WorldMgr:getGameRuleValue(ruleId, val)
    return val
  end
  return 0
end

function WorldGen:getRuleOptionID(ruleId, opid, val)
  if WorldMgr then
    opid, val = WorldMgr:getRuleOptionID(ruleId, opid, val)
    return opid, val
  end
  return 0
end

function WorldGen:resetGameRuleOptions(iset)
  local mgr = WorldMgr:getGameMakerManager()
  if mgr then
    mgr:resetGameRuleOptions(iset)
  end
end

function WorldGen:getBGMusicMode()
  if self:isGameMakerRunMode() or WorldMgr:getSpecialType() == 1 then
    local mgr = WorldMgr:getGameMakerManager()
    if mgr then
      local val = 0
      val = mgr:getRuleOptionVal(GMRULE_BGMUSICMODE)
      if val < 0 then
        return 1, 0
      end
      if val == 0 then
        return 0, 0
      end
      return 2, val
    end
  end
  return 0
end

function WorldGen:clearGmaeMakerEventScripts()
  local mgr = WorldMgr:getGameMakerManager()
  if mgr then
    mgr:clearEventScripts()
  end
end

function WorldGen:OnBlockChangedByManual()
  return WorldArchiveMgr:OnBlockChangedByManual()
end
