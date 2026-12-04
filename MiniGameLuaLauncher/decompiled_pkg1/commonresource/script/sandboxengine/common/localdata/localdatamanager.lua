REGISTER_T = {
  developer = true,
  overseas = true,
  developer_player = true,
  engine = true,
  root = true
}
local LocalDataManager = ClassEx("LocalDataManager")

local function errorLog(...)
  local lineNum = debug.getinfo(2).currentline
  print("LocalDataManager ERROR:", "line", lineNum, ...)
end

local __private = {}

function LocalDataManager:GetInst()
  if LocalDataManager.__instance == nil then
    LocalDataManager.__instance = ClassList.LocalDataManager.instance()
  end
  return LocalDataManager.__instance
end

function LocalDataManager:CreateData(pDepartmentName, pModuleName, pOwid)
  if __private.isRegisteredDepartment(self, pDepartmentName) then
    local owidDir = __private.getOwidDir(self, pOwid)
    local relativePath = __private.getDirByDepartment(self, pDepartmentName) .. owidDir .. pModuleName
    if not self.m_allLocalData[relativePath] then
      local localDataInst = ClassList.LocalData.new(relativePath)
      self.m_allLocalData[relativePath] = localDataInst
    end
    return self.m_allLocalData[relativePath]
  else
    errorLog("CreateData ", pDepartmentName)
  end
end

function LocalDataManager:CreatePlayerData(pDepartmentName, pModuleName, pOwid)
  if AccountManager and AccountManager.getUin then
    local uin = AccountManager:getUin()
    return self:CreateData(pDepartmentName, pModuleName .. "_uin" .. uin, pOwid)
  else
    errorLog("CreatePlayerData")
  end
end

function LocalDataManager:RemoveFromCache(pLocalData)
  for i, v in pairs(self.m_allLocalData) do
    if v == pLocalData then
      self.m_allLocalData[i] = nil
    end
  end
end

function LocalDataManager:RemoveFromWid(pDepartmentName, pModuleName, pOwid)
  if __private.isRegisteredDepartment(self, pDepartmentName) then
    local owidDir = __private.getOwidDir(self, pOwid)
    local relativePath = __private.getDirByDepartment(self, pDepartmentName) .. owidDir .. pModuleName
    if self.m_allLocalData[relativePath] then
      self.m_allLocalData[relativePath] = nil
    end
  else
    errorLog("CreateData ", pDepartmentName)
  end
end

function LocalDataManager:Ctor()
  self.m_allLocalData = {}
  self.onUninitCallback = SandboxLua.eventDispatcher:SubscribeEvent(nil, "Uninit", function(content)
    self:Dtor()
  end)
end

function LocalDataManager:Dtor()
  for k, v in pairs(self.m_allLocalData) do
    v:Dtor()
  end
  self.onTickCallback = nil
  self.onUninitCallback = nil
end

function LocalDataManager:Init()
  self:Ctor()
end

function LocalDataManager:OnTick()
  for k, v in pairs(self.m_allLocalData) do
    v:OnTick()
  end
end

function __private:isRegisteredDepartment(pDepartmentName)
  return REGISTER_T[pDepartmentName]
end

function __private:getDirByDepartment(pDepartmentName)
  if __private.isRegisteredDepartment(self, pDepartmentName) then
    if pDepartmentName == "root" then
      return ""
    else
      return "data/localData/" .. pDepartmentName .. "/"
    end
  else
    return nil
  end
end

function __private:getOwidDir(pOwid)
  return pOwid and "data/w" .. pOwid .. "/" or ""
end
