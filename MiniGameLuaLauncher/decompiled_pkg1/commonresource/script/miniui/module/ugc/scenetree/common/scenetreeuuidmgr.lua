local SceneTreeUUIDMgr = ClassEx("SceneTreeUUIDMgr")
local instance

function SceneTreeUUIDMgr:GetInst()
  if instance == nil then
    instance = ClassList.SceneTreeUUIDMgr.instance()
  end
  return instance
end

function SceneTreeUUIDMgr:Init(param)
  self:Reset()
  self.Logoned = false
end

function SceneTreeUUIDMgr:Reset()
  self.IndexStart = 10000
  self.Index = 0
  self.GlobalIndex = 0
  self.uin = 0
end

function SceneTreeUUIDMgr:LogOn(uin)
  if not uin then
    return false
  end
  if self.Logoned then
    return false
  end
  self:Reset()
  self.Logoned = true
  return true
end

function SceneTreeUUIDMgr:LogOff()
  self.Logoned = false
  self:Reset()
end

function SceneTreeUUIDMgr:GetIndex()
  self.Index = self.Index + 1
  return self.IndexStart + self.Index
end

function SceneTreeUUIDMgr:GetGlobalIndex()
  self.GlobalIndex = 1000 + self.GlobalIndex + 1
  return self.GlobalIndex
end

function SceneTreeUUIDMgr:GenUUIDBase()
  return UGCGetInst("UGCMapResourceMgr"):GenNewLogicId()
end

function SceneTreeUUIDMgr:GetUinFromUUID(uuid)
  return UGCGetInst("UGCMapResourceMgr"):GetUinFromLogicId(uuid)
end
