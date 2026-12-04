local DeveloperSelectModel = Class("DeveloperSelectModel", ClassList.UIBaseModel)

function DeveloperSelectModel:Create(param)
  return ClassList.DeveloperSelectModel.new(param)
end

function DeveloperSelectModel:Init()
  self.data.enableState = {}
  self.data.openState = {}
  self.data.fucConfig = {}
  self.data.enumConfig = {}
  self.data.objConfig = {}
  self.data.varConfig = {}
end

function DeveloperSelectModel:InitOptionEnableState()
  self.data.enableState = {}
  local useInput = self:GetIncomingParam().useInput
  local useFunction = self:GetIncomingParam().useFunction
  local useEnum = self:GetIncomingParam().useEnum
  local useLibrary = self:GetIncomingParam().useLibrary
  local useVariable = self:GetIncomingParam().useVariable
  local useObject = self:GetIncomingParam().useObject
  local useTrigger = self:GetIncomingParam().useTrigger
  table.insert(self.data.enableState, useInput)
  table.insert(self.data.enableState, useFunction)
  table.insert(self.data.enableState, useEnum)
  table.insert(self.data.enableState, useLibrary)
  table.insert(self.data.enableState, useObject)
  table.insert(self.data.enableState, useVariable)
  table.insert(self.data.enableState, useTrigger)
  table.insert(self.data.enableState, 0)
  table.insert(self.data.enableState, 1)
  table.insert(self.data.enableState, 1)
end

function DeveloperSelectModel:InitOptionOpenState()
  self.data.openState = {}
  table.insert(self.data.openState, false)
  table.insert(self.data.openState, false)
  table.insert(self.data.openState, false)
  table.insert(self.data.openState, false)
  table.insert(self.data.openState, true)
  table.insert(self.data.openState, false)
  table.insert(self.data.openState, false)
end

function DeveloperSelectModel:InitFucConfig()
  self.data.fucConfig = {}
  self:LoadClickNewTriggerFuncPro()
  local id = self:GetIncomingParam() and self:GetIncomingParam().id
  local configid = self:GetIncomingParam() and self:GetIncomingParam().configId or 0
  local readOnly = self:GetIncomingParam() and self:GetIncomingParam().readOnly
  local blocaltrgger = self:isLocalTrggier()
  
  local function getfucConfig(childType)
    local childTable = {}
    local childTypeBase = childType * self.define.functionBaseID
    local startIndex = childTypeBase + 1
    local endIndex = startIndex + self.define.functionMaxCount
    for i = startIndex, endIndex do
      local triggerFunctionDef = ScriptSupportFunc:getTriggerFunctionDef(i, true)
      if not triggerFunctionDef then
      else
        local returnType = triggerFunctionDef.ReturnType
        local ctrl = self:GetIncomingParam().triggerDetailCtrl
        local returnTypeTable = StringSplit(returnType, ",")
        local returnId = returnTypeTable[1]
        local returnReadOnly = returnTypeTable[2]
        local localshow = returnTypeTable[3]
        if localshow ~= nil and (blocaltrgger ~= true or tonumber(localshow) == 0) or returnId ~= id or self:filterFunc(configid, triggerFunctionDef) then
        elseif tonumber(returnReadOnly) == 1 then
          if returnReadOnly == readOnly then
            table.insert(childTable, triggerFunctionDef)
            self:CheckAndAddNewTriggerFuncDef(triggerFunctionDef, childType)
          end
        else
          table.insert(childTable, triggerFunctionDef)
          self:CheckAndAddNewTriggerFuncDef(triggerFunctionDef, childType)
        end
      end
    end
    if #childTable ~= 0 then
      self.data.fucConfig[childType] = childTable
    end
  end
  
  for i = 1, self.define.fucConfigCount do
    getfucConfig(i)
  end
end

function DeveloperSelectModel:filterFunc(configid, triggerFunctionDef)
  if configid == 3170009 or configid == 3170010 or configid == 3170011 or configid == 3170012 then
    local id = triggerFunctionDef and triggerFunctionDef.ID or 0
    if 150004 <= id and id <= 150009 then
      return true
    end
  end
  return false
end

function DeveloperSelectModel:InitEnumConfig()
  self.data.enumConfig = {}
  local useEnum = self:GetIncomingParam() and self:GetIncomingParam().useEnum
  
  local function getEnumConfig(childType)
    local childTable = {}
    local startIndex = self.define.functionBaseID * tonumber(useEnum) + 1
    local endIndex = startIndex + self.define.functionMaxCount
    for i = startIndex, endIndex do
      local triggerEnumDef = ScriptSupportFunc:getTriggerEnumDef(i, true)
      if not triggerEnumDef then
      else
        local type = triggerEnumDef.Type
        if type == useEnum then
          table.insert(childTable, triggerEnumDef)
        end
      end
    end
    if #childTable ~= 0 then
      self.data.enumConfig[childType] = childTable
    end
  end
  
  getEnumConfig(1)
end

function DeveloperSelectModel:InitObjConfig()
  self.data.objConfig = {}
  local inparam = self:GetIncomingParam()
  local bignore = self:isLocalTrggier()
  local ignorelist = StringSplit(inparam and inparam.ObjFilter, ",")
  if bignore and ignorelist then
    ignorelist = StringSplit(ignorelist[2], "|")
  elseif inparam.sstype and inparam.sstype.name == "coustomui" then
    bignore = true
    ignorelist = StringSplit(inparam and inparam.ObjFilter, ",")
  end
  
  local function checkIgnoreEnum(id)
    if bignore == false or ignorelist == nil then
      return true
    end
    for i = 1, #ignorelist do
      if tonumber(ignorelist[i]) == id then
        return false
      end
    end
    return true
  end
  
  local useObject = inparam and inparam.useObject
  local startIndex = self.define.functionBaseID * tonumber(useObject) + 1
  local endIndex = startIndex + self.define.functionMaxCount
  for i = startIndex, endIndex do
    local triggerEnumDef = ScriptSupportFunc:getTriggerEnumDef(i)
    if not triggerEnumDef then
    else
      local type = triggerEnumDef.Type
      if type == useObject and checkIgnoreEnum(triggerEnumDef.ID) then
        table.insert(self.data.objConfig, triggerEnumDef)
      end
    end
  end
  if #self.data.objConfig == 0 then
    self.data.enableState[5] = 0
  end
end

function DeveloperSelectModel:InitVarConfig()
  self.data.varConfig = {}
  local type = self:GetVarType()
  local useVariable = self:GetIncomingParam().useVariable
  self.data.varConfig = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):GetScopeTypeVarGrop(useVariable, type)
  if not self.data.varConfig then
    self.data.varConfig = {}
  end
end

function DeveloperSelectModel:GetVarType()
  local type
  local paramId = tonumber(self:GetIncomingParam().id)
  if paramId ~= self.define.privateVarId then
    type = DeveloperVarLibClass:VarTypeToUIType(paramId)
  else
    local configId = tonumber(self:GetIncomingParam().configId)
    local triggerFunctionDef = ScriptSupportFunc:getTriggerFunctionDef(configId)
    if not triggerFunctionDef then
      return type
    end
    local returnType = triggerFunctionDef.ReturnType
    local returnTypeTable = StringSplit(returnType, ",")
    local returnId = tonumber(returnTypeTable[1])
    type = DeveloperVarLibClass:VarTypeToUIType(returnId)
  end
  return type
end

function DeveloperSelectModel:GetOptionEnableState()
  return self.data.enableState
end

function DeveloperSelectModel:GetOptionOpenState()
  return self.data.openState
end

function DeveloperSelectModel:SetOptionOpenState(state, index)
  self.data.openState[index] = state
end

function DeveloperSelectModel:GetFucConfig()
  return self.data.fucConfig
end

function DeveloperSelectModel:GetEnumConfig()
  return self.data.enumConfig
end

function DeveloperSelectModel:GetObjConfig()
  return self.data.objConfig
end

function DeveloperSelectModel:GetVarConfig()
  return self.data.varConfig
end

function DeveloperSelectModel:isLocalTrggier()
  local trggername = self:GetIncomingParam().sstype.name
  return ScriptSupportCtrl:checkLocalMainType(trggername)
end

function DeveloperSelectModel:LoadClickNewTriggerFuncPro()
  self.data.t_NewFuncVersionTag = {}
  self.data.t_ClickFuncVersionTag = {}
  self.data.t_NewFuncCount = {}
  for i = 1, self.define.fucConfigCount do
    self.data.t_NewFuncCount[i] = 0
  end
  local bit = require("bit")
  self.data.myVer = bit.band(bit.rshift(GetClientInfo():GetClientVersion(), 8), 255)
  local itemList = getkv("trigger_click_func") or {}
  if itemList ~= nil then
    self.data.t_ClickFuncVersionTag = itemList
  end
end

function DeveloperSelectModel:SaveClickNewTriggerFuncPro()
  setkv("trigger_click_func", self.data.t_ClickFuncVersionTag)
end

function DeveloperSelectModel:CheckAndAddNewTriggerFuncDef(itemDef, childType)
  if itemDef.Version == "" then
    return false
  end
  local version = tonumber(itemDef.Version) or 0
  if 0 > self.data.myVer - version or self.data.myVer - version > 2 then
    return false
  end
  if self.data.t_ClickFuncVersionTag[itemDef.ID] then
    return false
  end
  if self.data.t_NewFuncVersionTag[itemDef.ID] then
    return false
  end
  self.data.t_NewFuncVersionTag[itemDef.ID] = true
  if not self.data.t_NewFuncCount[childType] then
    self.data.t_NewFuncCount[childType] = 0
  end
  self.data.t_NewFuncCount[childType] = self.data.t_NewFuncCount[childType] + 1
end

function DeveloperSelectModel:RemoveNewTriggerFuncDef(itemDef)
  if self.data.t_NewFuncVersionTag[itemDef.ID] then
    self.data.t_NewFuncVersionTag[itemDef.ID] = nil
    self.data.t_ClickFuncVersionTag[itemDef.ID] = true
    local childType = math.floor(itemDef.ID / self.define.functionBaseID)
    if not self.data.t_NewFuncCount[childType] then
      self.data.t_NewFuncCount[childType] = 0
    end
    self.data.t_NewFuncCount[childType] = self.data.t_NewFuncCount[childType] - 1
  end
end

function DeveloperSelectModel:IsNewTriggerFuncDef(itemDef)
  return self.data.t_NewFuncVersionTag[itemDef.ID] == true
end

function DeveloperSelectModel:GetNewTriggerFuncDefCount(childType)
  if self.data.t_NewFuncCount[childType] then
    return self.data.t_NewFuncCount[childType]
  end
  return 0
end

function DeveloperSelectModel:GetAllNewTriggerFuncDefCount()
  local count = 0
  for key, count_ in pairs(self.data.t_NewFuncCount) do
    count = count + count_
  end
  return count
end
