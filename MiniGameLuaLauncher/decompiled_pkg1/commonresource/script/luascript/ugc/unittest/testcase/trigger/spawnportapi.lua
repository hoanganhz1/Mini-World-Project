local SpawnportApi = ClassEx("SpawnportApi", ClassList.TestCaseBase)

function SpawnportApi:test()
  local center = self.CommTools:GetPlayPos()
  local ret = GameVM.Spawnport:setSpawnPoint(math.ceil(center.x), math.ceil(center.y), math.ceil(center.z))
  if ret == ErrorCode.OK then
    self:Log("setSpawnPointState true")
  else
    self:Log("setSpawnPointState false")
    self:SetIsSuccessEx(false)
  end
  local ret, x, y, z = GameVM.Spawnport:getSpawnPoint()
  if math.ceil(center.x) == x and math.ceil(center.y) == y and math.ceil(center.z) == z and ret == ErrorCode.OK then
    self:Log("getSpawnPointState true")
  else
    self:Log("getSpawnPointState false")
    self:SetIsSuccessEx(false)
  end
end

function SpawnportApi:getChunkValidSpawnPos()
  local playerid = GameVM.Trigger.Player:getHost()
  local center = GameVM.Trigger.Player:getPosition(playerid)
  local x = math.ceil(center.x / 16)
  local y = math.ceil(center.y / 16)
  local z = math.ceil(center.z / 16)
  local ret, x1, y1, z1 = GameVM.Spawnport:getChunkValidSpawnPos(x, y, z)
  if ret == ErrorCode.OK then
    self:Log("getChunkValidSpawnPosState true")
  else
    self:Log("getChunkValidSpawnPosState false")
    self:SetIsSuccessEx(false)
  end
end

function SpawnportApi:OnStart()
  self:test()
  self:getChunkValidSpawnPos()
end
