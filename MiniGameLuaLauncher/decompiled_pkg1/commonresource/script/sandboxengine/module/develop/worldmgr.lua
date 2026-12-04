if not SandboxClass then
  assert(false)
  return
end
local WorldManager = SandboxClass:Class("WorldManager")

function WorldManager:constructor(param)
  self._mgr = WorldManager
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
  self.gamemode = nil
end

function WorldManager:destructor()
  self:onDestructor()
end

function WorldManager:onDestructor()
  if self.gamemode then
    self.gamemode:destructor()
  end
  self.gamemode = nil
  self._cptr = nil
end

function WorldManager:LeaveRentRoom(uin, kickertype)
  OnlineService:LeaveRentRoom(uin, kickertype)
end

function WorldManager:UpdateRentStateMsg(type)
  OnlineService:UpdateRentStateMsg(type)
end

function WorldManager:NoticeRentStatusTime(status, time)
  OnlineService:NoticeRentStatusTime(status, time)
end

function WorldManager:syncSSTaskToPlayer(uin, taskid, jsondata)
  if CurMainPlayer and CurMainPlayer:getUin() == uin then
    SSTaskReceiveForPlayer(taskid, jsondata)
  else
    return OnlineService:syncSSTaskToPlayer(uin, taskid, jsondata)
  end
  return true
end

function WorldManager:syncSSTaskToHost(taskid, jsondata)
  return OnlineService:syncSSTaskToHost(taskid, jsondata)
end

function WorldManager:setGameRuleValue(rule, val)
  if rule and val then
    local mgr = self:getGameMakerManager()
    if mgr then
      mgr:setNearestGameRule(rule, val)
    end
  end
end

function WorldManager:setScriptVar(ix, val)
  if ix and val then
    OnlineService:setScriptVar(ix, val)
  end
end

function WorldManager:getScriptVar(ix)
  if ix then
    return OnlineService:getScriptVar(ix)
  end
  return 0
end

function WorldManager:sendScriptVars2Client()
  OnlineService:sendScriptVars2Client()
end

function WorldManager:addTotemPoint(x, y, z, mapid)
  local info = WorldMgr:getWorldInfoManager()
  if info then
    info:addTotemPoint(x, y, z, mapid)
  end
end

function WorldManager:getTotemPointNum(x, y, z, mapid)
  local info = WorldMgr:getWorldInfoManager()
  if info then
    return info:getTotemPointNum()
  end
  return 0
end

function WorldManager:getTotemPoint(i)
  local info = WorldMgr:getWorldInfoManager()
  if info then
    return info:getTotemPoint(i)
  end
end

function WorldManager:getTotemPointMap(i)
  local info = WorldMgr:getWorldInfoManager()
  if info then
    return info:getTotemPointMap(i)
  end
end

function WorldManager:getGameMakerManager()
  if not self.gamemode then
    local gamemode
    if self._cptr then
      gamemode = self._cptr:getGameMakerManager()
    end
    if not gamemode then
      return nil
    end
    self.gamemode = SandboxClass.GameRule:new(gamemode)
  end
  return self.gamemode
end

function WorldManager:getBaseSettingManager()
  if not self.gamemode then
    local gamemode
    if self._cptr then
      gamemode = self._cptr:getBaseSettingManager()
    end
    if not gamemode then
      return nil
    end
    self.gamemode = SandboxClass.GameRule:new(gamemode)
  end
  return self.gamemode
end
