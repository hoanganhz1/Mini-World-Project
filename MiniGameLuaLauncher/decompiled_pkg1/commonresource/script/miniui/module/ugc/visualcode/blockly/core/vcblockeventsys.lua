local VCBlockEventSys = ClassEx("VCBlockEventSys")
local instance
VCBlockEventDefine = {
  AfterTopBlockCreated = "AfterTopBlockCreated",
  BeforeUnPlugStack = "BeforeUnPlugStack",
  AfterPlugStack = "AfterPlugStack",
  BeforeBlockDeleted = "BeforeBlockDeleted",
  BlockSetValue = "BlockSetValue",
  BlockSetSwitch = "BlockSetSwitch",
  PlugToTrigger = "PlugToTrigger"
}

function VCBlockEventSys:GetInst()
  if instance == nil then
    instance = ClassList.VCBlockEventSys.instance()
  end
  return instance
end

function VCBlockEventSys:Init(param)
  self.EventDB = {}
end

function VCBlockEventSys:Register(event, mod, callback)
  self.EventDB[event] = self.EventDB[event] or {}
  self.EventDB[event][mod] = callback
end

function VCBlockEventSys:UnRegister(event, mod)
  if self.EventDB[event] and self.EventDB[event][mod] then
    self.EventDB[event][mod] = nil
  end
end

function VCBlockEventSys:Trigger(event, data)
  if not self.EventDB[event] then
    return false
  end
  for mod, callback in pairs(self.EventDB[event]) do
    local status, ret = pcall(callback, data)
  end
end
