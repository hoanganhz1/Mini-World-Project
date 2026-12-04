if not SSClassVar then
  assert(false)
  return
end
if not SSClassIO then
  assert(false)
  return
end
if not SSClassAutoSave then
  assert(false)
  return
end
_G.SSClassResource = {}
SSClassResource.__index = SSClassResource
SSClassResource.io = nil
SSClassResource.autosave = nil

function SSClassResource:Class()
  local class = {}
  class.__index = class
  setmetatable(class, self)
  return class
end

function SSClassResource:Instance(savefile)
  local ins = {}
  setmetatable(ins, self)
  if type(savefile) == "string" then
    ins.io = SSClassIO:Instance(savefile)
  end
  ins:InitData()
  return ins
end

function SSClassResource:InitData()
end

function SSClassResource:Clean()
  self:InitData()
  if self.autosave then
    self.autosave:CleanFlag()
  end
end

function SSClassResource:EnterWorld(owid, reset)
  self:Load(owid, reset)
end

function SSClassResource:LeaveWorld(owid, reset)
  self:Save(owid)
end

function SSClassResource:ToRunMode(owid, reset)
end

function SSClassResource:ToEditMode(owid, reset)
end

function SSClassResource:Save(owid)
  return true
end

function SSClassResource:Load(owid, reset)
  return true
end

function SSClassResource:SaveData(owid, buffer, modpacketid)
  if self.io and buffer then
    return self.io:Save(owid, buffer, modpacketid)
  end
  return false
end

function SSClassResource:LoadData(owid, modpacketid)
  if self.io then
    return self.io:Load(owid, modpacketid)
  end
  return nil
end

function SSClassResource:Tick()
end

function SSClassResource:TickRunning()
  if self.autosave then
    self.autosave:Tick()
  end
end

function SSClassResource:OpenAutoSave()
  if self.io then
    self.autosave = SSClassAutoSave:Instance(function()
      self:Save()
    end)
  end
end

function SSClassResource:SetAutoSave()
  if self.autosave then
    self.autosave:SetFlag()
  end
end
