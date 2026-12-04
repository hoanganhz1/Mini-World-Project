if not class then
  return
end
return class.define("Spawnport", {
  getSpawnPoint = function(self)
    if WorldMgr and WorldMgr.getSpawnPoint ~= nil then
      local x, y, z = WorldMgr:getSpawnPoint(0, 0, 0)
      return ErrorCode.OK, x, y, z
    end
    return ErrorCode.FAILED
  end,
  setSpawnPoint = function(self, x, y, z)
    if isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    if WorldMgr and WorldMgr.setSpawnPoint ~= nil then
      WorldMgr:setSpawnPoint(x, y, z)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getChunkValidSpawnPos = function(self, x, y, z)
    if isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    if CurWorld and CurWorld.getChunkProperSpawnPos ~= nil then
      x, y, z = CurWorld:getChunkProperSpawnPos(x, y, z)
      if 0 <= y then
        return ErrorCode.OK, x, y, z
      end
    end
    return ErrorCode.FAILED, 0, 0, 0
  end
}, class.ServiceBase)
