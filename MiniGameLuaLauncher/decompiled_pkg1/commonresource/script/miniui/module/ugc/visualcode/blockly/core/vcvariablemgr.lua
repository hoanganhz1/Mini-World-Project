local VCVariableMgr = ClassEx("VCVariableMgr")
local instance

function VCVariableMgr:GetInst()
  if instance == nil then
    instance = ClassList.VCVariableMgr.instance()
  end
  return instance
end

function VCVariableMgr:Init(param)
  self.owid = 0
  self.uin = 0
  self.createTime = 0
  self.globalVariableList = {}
  self.actorVariableDB = {}
  self.variableLibReferMap = {}
end

function VCVariableMgr:EnterWorld(owid, uin)
  self.owid = owid
  self.uin = uin
  self.bValid = false
  self.bDirty = false
  self.variableLibReferMap = {}
  if self:Load() then
    self.bValid = true
    return true
  end
  self.owid = 0
  self.uin = 0
  return false
end

function VCVariableMgr:LeaveWorld()
  self:Save()
  self.owid = 0
  self.uin = 0
  self.bValid = false
  self.bDirty = false
  self.variableLibReferMap = nil
end

function VCVariableMgr:Load()
  local file = self:GetFileName()
  if not GetInst("UgcFileSystem"):IsFileExisted(file) then
    self.createTime = os.time()
    self.bValid = true
    self:AddDefaultVarRefer()
    self.bDirty = true
    self:Save()
    return true
  end
  local json = GetInst("VCBlockMgr"):ReadFile(file)
  local cfg = GetInst("UgcFileSystem"):Json2Table(json)
  local fromid = UGCGetInst("UGCMgr"):GetCurOwid()
  local ingcheck = false
  if UGCLuaMgr then
    ingcheck = UGCLuaMgr:IsInternalUgcTest()
  end
  if not (cfg and "table" == type(cfg) and cfg.owid) or cfg.owid ~= self.owid and cfg.owid ~= fromid or (not cfg.uin or cfg.uin ~= self.uin) and not ingcheck then
    print("VCVariableMgr:Load Warning: Invalid!!!")
    local tempfile = file .. "." .. os.time()
    GetInst("VCBlockMgr"):SaveFile(tempfile, json)
    self.createTime = os.time()
    self.bValid = true
    self:AddDefaultVarRefer()
    self.bDirty = true
    self:Save()
    return true
  end
  self:InitFromTable(cfg)
  self.bValid = true
  return true
end

function VCVariableMgr:Save()
  if self.bValid and self.bDirty then
    local file = self:GetFileName()
    local json = GetInst("UgcFileSystem"):Table2Json(self:ToTable())
    GetInst("VCBlockMgr"):SaveFile(file, json)
    self.bDirty = false
  end
end

function VCVariableMgr:GetFileName()
  return "data/w" .. self.owid .. "/visualcode/variable.db"
end

function VCVariableMgr:InitFromTable(cfg)
  self:CopyMember(cfg, self)
  self:AddDefaultVarRefer()
end

function VCVariableMgr:ToTable()
  local cfg = {}
  self:CopyMember(self, cfg)
  return cfg
end

function VCVariableMgr:CopyMember(src, desc)
  desc.owid = src.owid
  desc.uin = src.uin
  desc.createTime = src.createdTime
  if src.globalVariableList then
    desc.globalVariableList = UgcDeepCopy(src.globalVariableList)
  end
  if src.actorVariableDB then
    desc.actorVariableDB = UgcDeepCopy(src.actorVariableDB)
  end
  if src.variableLibReferMap then
    desc.variableLibReferMap = UgcDeepCopy(src.variableLibReferMap)
  end
end

function VCVariableMgr:CreateGlobalVariable(varName)
  local variablecfg = self:CreateVariableCfg(varName, false)
  variablecfg.id = VCGenUUIDString()
  table.insert(self.globalVariableList, variablecfg)
end

function VCVariableMgr:CreateActorVariable(actorid, varName)
  local variablecfg = self:CreateVariableCfg(varName, true)
  self.actorVariableDB[actorid] = self.actorVariableDB[actorid] or {}
  variablecfg.id = VCGenUUIDString()
  table.insert(self.actorVariableDB[actorid], variablecfg)
end

function VCVariableMgr:CreatePlayerVarArrayItem(category, varindex)
end

function VCVariableMgr:DeletePlayerVarArrayItem(category, varindex, arrayindex)
end

function VCVariableMgr:DeleteGlobalVariable(id)
  for i = 1, #self.globalVariableList do
    if self.globalVariableList[i].id == id then
      table.remove(self.globalVariableList, i)
      break
    end
  end
end

function VCVariableMgr:DeleteActorVariable(actorid, id)
  local varList = self.actorVariableDB[actorid]
  if not varList then
    return
  end
  for i = 1, #varList do
    if varList[i].id == id then
      table.remove(self.varList, i)
      break
    end
  end
end

function VCVariableMgr:CreateVariableCfg(name, bLocal, valuetype)
  local variablecfg = {}
  variablecfg.type = VCSpecialType.Variable
  variablecfg.name = bLocal and VCBlockName.LocalVar or VCBlockName.GlobalVar
  variablecfg.blockType = VSBlockType.Variable
  variablecfg.value = 0
  variablecfg.output = VCValueType.Number
  variablecfg.messages = {
    {
      msg = "%1",
      args = {
        {
          type = VCFieldType.Label,
          value = name
        }
      }
    }
  }
  return variablecfg
end

function VCVariableMgr:GetGlobalVarById(id)
  for i = 1, #self.globalVariableList do
    if self.globalVariableList[i].id == id then
      return self.globalVariableList[i]
    end
  end
  return nil
end

function VCVariableMgr:GetActorVarById(actorid, varid)
  if not self.actorVariableDB[actorid] then
    return nil
  end
  for i = 1, #self.actorVariableDB[actorid] do
    if self.actorVariableDB[actorid].id == varid then
      return self.actorVariableDB[actorid]
    end
  end
  return nil
end

function VCVariableMgr:GetActorVarList(actorid)
  if not self.actorVariableDB[actorid] then
    return nil
  end
  return self.actorVariableDB[actorid]
end

function VCVariableMgr:SetGlobalVarName(varid, name)
  local variable = self:GetGlobalVarById(varid)
  if variable then
    variable.name = name
  end
end

function VCVariableMgr:SetActorVarName(actorid, varid, name)
  local variable = self:GetActorVarById(actorid, varid)
  if variable then
    variable.name = name
  end
end

function VCVariableMgr:GetVariableGroupCfg(actorid)
  local group = {
    name = "\229\143\152\233\135\143",
    category = "Variable",
    color = {
      r = 100,
      g = 255,
      b = 100
    }
  }
  group.blocklist = self:GetActorVarList(actorid)
  return group
end

function VCVariableMgr:ConstructVariableName(varBlockId)
  local variableName = "var_" .. varBlockId
  return variableName
end

function VCVariableMgr:GetWorkspaceVarRefers(varId, workspaceId)
  if not (self.variableLibReferMap[varId] and self.variableLibReferMap[varId].workspaces) or not self.variableLibReferMap[varId].workspaces[workspaceId] then
    return nil
  end
  return self.variableLibReferMap[varId].workspaces[workspaceId]
end

function VCVariableMgr:GetVarReferWorkspaceList(varId)
  varId = tostring(varId)
  if not self.variableLibReferMap[varId] or not self.variableLibReferMap[varId].workspaces then
    return nil
  end
  local curActor = GetInst("VCActorMgr"):GetCurActor()
  if not curActor then
    return nil
  end
  local list = {}
  for workspaceId, refers in pairs(self.variableLibReferMap[varId].workspaces) do
    if workspaceId and refers and 0 < #refers then
      local item = {}
      item.workspaceId = workspaceId
      item.name = curActor:GetWorkspaceName(workspaceId)
      item.count = #refers
      if item.name and item.count then
        table.insert(list, item)
      end
    end
  end
  return list
end

function VCVariableMgr:DeleteWorkspaceVarRefers(varId, workspaceId)
  if not (self.variableLibReferMap[varId] and self.variableLibReferMap[varId].workspaces) or not self.variableLibReferMap[varId].workspaces[workspaceId] then
    return false
  end
  self.variableLibReferMap[varId].workspaces[workspaceId] = nil
  return true
end

function VCVariableMgr:DeleteVariableBlock(varId, workspaceId, blockid)
  varId = tostring(varId)
  if not (self.variableLibReferMap[varId] and self.variableLibReferMap[varId].workspaces) or not self.variableLibReferMap[varId].workspaces[workspaceId] then
    return false
  end
  for i = 1, #self.variableLibReferMap[varId].workspaces[workspaceId] do
    if self.variableLibReferMap[varId].workspaces[workspaceId][i].id == blockid then
      table.remove(self.variableLibReferMap[varId].workspaces[workspaceId], i)
      self.bDirty = true
      self:Save()
      return true
    end
  end
  return false
end

function VCVariableMgr:IsVarDeletedFromLib(varId)
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return false
  end
  if varId then
    local uuid = self:GetCurModPacketUUID()
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(uuid)
    local def = SSLibVar and SSLibVar:GetConfigById(varId)
    if not def then
      return true
    end
  end
  return false
end

function VCVariableMgr:OnDeleteFromLib(varId)
  varId = tostring(varId)
  if not self.variableLibReferMap[varId] then
    return nil
  end
  local idList
  local main = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if main then
    local workspaceId = main:GetId()
    local referList = self:GetWorkspaceVarRefers(varId, workspaceId)
    if referList then
      idList = {}
      for i = 1, #referList do
        table.insert(idList, referList[i].id)
      end
      self:DeleteWorkspaceVarRefers(varId, workspaceId)
    end
  end
  self.variableLibReferMap[varId].state = "deleted"
  self.bDirty = true
  self:Save()
  return idList
end

function VCVariableMgr:ClearDeletedVarRefers()
  local dirty = false
  for varId, info in pairs(self.variableLibReferMap) do
    if varId and info and info.state == "deleted" then
      self.variableLibReferMap[varId] = nil
      dirty = true
    end
  end
  return dirty
end

function VCVariableMgr:OnCreateVarBlock(workspaceId, blockcfg)
  if not workspaceId or not blockcfg then
    return false
  end
  local varId = GetInst("VCBlockMgr"):GetVariableBlockVarId(blockcfg)
  if not varId then
    return false
  end
  if not self.variableLibReferMap[varId] then
    self.variableLibReferMap[varId] = {}
    self.variableLibReferMap[varId].state = "active"
    self.variableLibReferMap[varId].workspaces = {}
  end
  if not self.variableLibReferMap[varId].workspaces[workspaceId] then
    self.variableLibReferMap[varId].workspaces[workspaceId] = {}
  end
  local item = {}
  item.id = blockcfg.id
  table.insert(self.variableLibReferMap[varId].workspaces[workspaceId], item)
  self.bDirty = true
  self:Save()
  return true
end

function VCVariableMgr:OnDeleteVarBlock(workspaceId, blockcfg)
  if not workspaceId or not blockcfg then
    return false
  end
  local varId = GetInst("VCBlockMgr"):GetVariableBlockVarId(blockcfg)
  if not varId then
    return false
  end
  self:DeleteVariableBlock(varId, workspaceId, blockcfg.id)
  return true
end

function VCVariableMgr:AddDefaultVarRefer()
  local varId = "DefaultVarId"
  if not self.variableLibReferMap then
    self.variableLibReferMap = {}
  end
  if not self.variableLibReferMap[varId] then
    self.variableLibReferMap[varId] = {}
    self.variableLibReferMap[varId].state = "active"
    self.variableLibReferMap[varId].workspaces = {}
  end
end

function VCVariableMgr:OnDeleteWorkspace(workspaceId)
  local referMap = self.variableLibReferMap
  for varId, _ in pairs(self.variableLibReferMap) do
    self:DeleteWorkspaceVarRefers(varId, workspaceId)
    MiniLog("remove workspaceId varId")
  end
end

function VCVariableMgr:GetCurModPacketUUID()
  local uuid = GetInst("VisualCodeUIHelper"):GetCurUUID() or ""
  if uuid == ModMgr:getMapDefaultModUUID() or not ModMgr:getMapModByUUID(uuid) then
    uuid = ""
  end
  return uuid
end
