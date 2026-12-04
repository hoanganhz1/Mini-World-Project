if not class then
  return
end
return class.define("ApiSpawnport", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  getSpawnPoint = function(self)
    return self.Mini.spawnport.getSpawnPoint()
  end,
  setSpawnPoint = function(self, x, y, z)
    return self.Mini.spawnport.setSpawnPoint(x, y, z)
  end,
  getChunkValidSpawnPos = function(self, x, y, z)
    return self.Mini.spawnport.getChunkValidSpawnPos(x, y, z)
  end
}, class.Base)
