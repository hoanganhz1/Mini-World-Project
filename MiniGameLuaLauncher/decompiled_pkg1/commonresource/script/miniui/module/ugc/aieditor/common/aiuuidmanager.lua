local AIUUIDManager = ClassEx("AIUUIDManager")
local instance

function AIUUIDManager:GetInst()
  if instance == nil then
    instance = ClassList.AIUUIDManager.instance()
  end
  return instance
end

function AIUUIDManager:Init(param)
  self.Index = 10000
  self.uin = 0
  self.Logoned = false
end

function AIUUIDManager:LogOn(uin)
  self.Logoned = true
  self.uin = uin
end

function AIUUIDManager:LogOff()
  self.Logoned = false
  self.uin = 0
end

function AIUUIDManager:GetIndex()
  self.Index = self.Index + 1
  return self.Index
end

function AIUUIDManager:GenUUIDBase()
  local uuid = GenUUIDByUinAndTimestamp(self.uin, os.time())
  uuid = uuid .. "_" .. self:GetIndex()
  return uuid
end

function AIUUIDManager:GenBlackBoardUUID()
  return self:GenUUIDBase()
end

function AIUUIDManager:GetUinFromUUID(uuid)
  if not uuid then
    return nil
  end
  local pos = string.find(uuid, "_")
  if not pos then
    return nil
  end
  local temp = string.sub(uuid, 1, pos - 1)
  local uin = ParseUinFromUUID(temp)
  return uin
end

function AIUUIDManager:GenVariableUUID()
  return self:GenUUIDBase()
end

function AIUUIDManager:GenNodeUUID()
  return self:GenUUIDBase()
end
