local blackboardMgr = Class("blackboardMgr")
local instance

function blackboardMgr:GetInst()
  if instance == nil then
    instance = ClassList.blackboardMgr.instance()
  end
  return instance
end

function blackboardMgr:Init()
  self.mDataMap = {}
end

function blackboardMgr:write_cover(key, value)
  self.mDataMap[key] = value
end

function blackboardMgr:write_update(key, value)
  if type(value) == "table" then
    self.mDataMap[key] = self.mDataMap[key] or {}
    for key2, var2 in pairs(value) do
      self.mDataMap[key][key2] = var2
    end
  else
    self.mDataMap[key] = value
  end
end

function blackboardMgr:read(key)
  return self.mDataMap[key]
end

function blackboardMgr:clear(key)
  self.mDataMap[key] = nil
end

function blackboardMgr:clearAll()
  self.mDataMap = {}
end
