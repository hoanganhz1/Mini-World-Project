local VCGenUUIDMgr = ClassEx("VCGenUUIDMgr")
local instance

function VCGenUUIDMgr:GetInst()
  if instance == nil then
    instance = ClassList.VCGenUUIDMgr.instance()
  end
  return instance
end

function VCGenUUIDMgr:Init(param)
  self.uuidDB = {}
  self.curIndex = 10000
end

function VCGenUUIDMgr:ResetIndex()
end

function VCGenUUIDMgr:GetIndex()
  self.curIndex = self.curIndex + 1
  return self.curIndex
end

function VCGenUUIDMgr:GenUUIDBase()
  local uuid = ""
  uuid = uuid .. os.time()
  uuid = uuid .. self:GetIndex()
  return uuid
end
