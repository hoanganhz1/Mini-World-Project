local AIBlackBoard = ClassEx("AIBlackBoard")

function AIBlackBoard:Init(param)
  self.SerializeMembers = {
    "uin",
    "uuid",
    "owneruuid",
    "data"
  }
  self.uin = param.uin
  self.uuid = nil
  self.owner = nil
  self.data = {}
  self.gmaxsize = 200
end

function AIBlackBoard:LoadFromTable(tableCfg)
  if not tableCfg then
    return
  end
  UgcTableMerge(tableCfg, self)
end

function AIBlackBoard:SetOwner(project)
  if self.owner then
    self.owner:SetBlackBoard(nil)
  end
  self.owner = project
end

function AIBlackBoard:CreateVariable(varType, varName, DefaultVal, uuid)
  local VarTypeKey = self:VarTypeToKey(varType)
  local variable = {
    Type = varType,
    uuid = uuid or GetInst("AIUUIDManager"):GenBlackBoardUUID(),
    name = varName,
    defaultval = DefaultVal
  }
  variable.defaultval = DefaultVal
  if varType == 1000 then
    variable.defaultval = 0
  end
  if not self.data[VarTypeKey] then
    self.data[VarTypeKey] = {}
  end
  table.insert(self.data[VarTypeKey], variable)
  return variable.uuid
end

function AIBlackBoard:DeleteVariable(varType, uuid)
  local VarTypeKey = self:VarTypeToKey(varType)
  if not self.data[VarTypeKey] then
    return false
  end
  local varList = self.data[VarTypeKey]
  for i = 1, #varList do
    if varList[i].uuid == uuid then
      table.remove(varList, i)
      return true
    end
  end
end

function AIBlackBoard:SetVariableInfo(varType, uuid, varName, DefaultVal)
  local VarTypeKey = self:VarTypeToKey(varType)
  if not self.data[VarTypeKey] then
    return false
  end
  local varList = self.data[VarTypeKey]
  for i = 1, #varList do
    if varList[i].uuid == uuid then
      varList[i].name = varName
      varList[i].defaultval = DefaultVal
      return true
    end
  end
  return false
end

function AIBlackBoard:GetVariable(varType, uuid)
  local VarTypeKey = self:VarTypeToKey(varType)
  if not self.data[VarTypeKey] then
    return
  end
  local varList = self.data[VarTypeKey]
  if not uuid then
    return varList
  end
  for i = 1, #varList do
    if varList[i].uuid == uuid then
      return varList[i]
    end
  end
end

function AIBlackBoard:GetVariableByUUid(uuid)
  for ktype, vals in pairs(self.data) do
    for i = 1, #vals do
      if vals[i].uuid == uuid then
        return vals[i]
      end
    end
  end
end

function AIBlackBoard:VarTypeToKey(varType)
  return "var_" .. varType
end

function AIBlackBoard:KeyToVarType(key)
  return string.gsub(key, "var_", "")
end

function AIBlackBoard:CanNewVarlib(varType)
  local newindex = -1
  if varType then
    local VarTypeKey = self:VarTypeToKey(varType)
    if not self.data[VarTypeKey] then
      newindex = 1
    else
      newindex = #self.data[VarTypeKey] + 1
    end
    local icount = 0
    for k, v in pairs(self.data) do
      icount = icount + #v
    end
    if icount > self.gmaxsize then
      newindex = -1
    end
  end
  return newindex
end
