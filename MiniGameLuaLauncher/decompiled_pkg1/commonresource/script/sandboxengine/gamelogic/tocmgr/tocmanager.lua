if not SandboxClass then
  assert(false)
  return
end

local function onInit(context)
  local paramData = context:GetParamData()
end

local function PreTick(context)
  local paramData = context:GetParamData()
end

local function Tick(context)
  local paramData = context:GetParamData()
  for k, v in pairs(TocManager.TocFileLoadList) do
    TocManager:LoadTocFile(v)
  end
end

local tocManager = SandboxClass:Class("TocManager", "SandboxLuaObject")

function tocManager:constructor()
  self._super.constructor(self)
  self.TocFileLoadList = {}
end

function tocManager:destructor()
end

function tocManager:onTick(deltaTime)
  for k, v in pairs(TocManager.TocFileLoadList) do
    TocManager:LoadTocFile(v)
  end
end

function tocManager:AddTocToLoadList(tocFilePath)
  for i = 1, #self.TocFileLoadList do
    if self.TocFileLoadList[i] == tocFilePath then
      return false
    end
  end
  table.insert(self.TocFileLoadList, tocFilePath)
  return true
end

function tocManager:IsTocFileLoaded(tocFilePath)
  for i = 1, #self.TocFileLoadList do
    if self.TocFileLoadList[i] == tocFilePath then
      return true
    end
  end
  return false
end

function tocManager:RemoveTocFromLoadList(tocFilePath)
  for i = 1, #self.TocFileLoadList do
    if self.TocFileLoadList[i] == tocFilePath then
      table.remove(self.TocFileLoadList, i)
      break
    end
  end
end

function tocManager:ClearTocLoadList()
  self.TocFileLoadList = {}
end

function tocManager:LoadTocFile(tocFilePath)
  local res = self:AddTocToLoadList(tocFilePath)
  if not res then
    return
  end
  GetClientApp():LoadScriptTOC(tocFilePath)
end

_G.TocManager = SandboxClass.TocManager:new()
