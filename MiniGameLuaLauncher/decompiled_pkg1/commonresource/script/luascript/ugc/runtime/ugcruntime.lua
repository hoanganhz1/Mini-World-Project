local UGCRunTime = UGCClass("UGCRunTime")
local hostMark, instance

function UGCRunTime:GetInst()
  if not instance then
    instance = UGCClassList.UGCRunTime.instance()
  end
  return instance
end

function UGCRunTime:Load()
end

function UGCRunTime:Unload()
end

function UGCRunTime:OnComponentCreate(scriptComponet)
  if not scriptComponet then
    return
  end
  if hostMark == nil then
    hostMark = self:IsHost()
  end
  if hostMark == true then
    UGCGetInst("GameObjectMgr"):OnGameObjectCreate(scriptComponet)
  end
end

function UGCRunTime:OnGameObjectEvent(id, event, ...)
  if hostMark == nil then
    hostMark = self:IsHost()
  end
  if hostMark == true then
    local obj = UGCGetInst("GameObjectMgr"):GetGameObject(id)
    if obj then
      return obj:OnNotify(event, ...)
    end
  end
end

function UGCRunTime:IsHost()
  local gameType = -1
  if AccountManager then
    gameType = AccountManager:getMultiPlayer()
    if gameType == 0 then
      return true
    end
  end
  local info = GetGameInfo()
  if info then
    if ROOM_SERVER_RENT == info:GetRoomHostType() then
      if GetClientInfo():isPureServer() then
        return true
      end
    elseif info:IsInGame() and gameType == 1 or gameType == 3 then
      return true
    end
  end
  return false
end

function UGCRunTime:ResetHostMark()
  hostMark = nil
end

_G.UGCLuaRT = UGCGetInst("UGCRunTime")
