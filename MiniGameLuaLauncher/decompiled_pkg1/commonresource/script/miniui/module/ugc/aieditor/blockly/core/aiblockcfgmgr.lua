local AIBlockCfgMgr = ClassEx("AIBlockCfgMgr")
local instance

function AIBlockCfgMgr:GetInst()
  if instance == nil then
    instance = ClassList.AIBlockCfgMgr.instance()
  end
  return instance
end

function AIBlockCfgMgr:Init(param)
  self.blockDataHash = {}
  self.define = {}
  self.define.AIBlockTemplates = {
    {
      type = AIDefine.AIBlockType.Event
    },
    {
      type = AIDefine.AIBlockType.Decorator
    },
    {
      type = AIDefine.AIBlockType.Combine
    },
    {
      type = AIDefine.AIBlockType.Condition
    },
    {
      type = AIDefine.AIBlockType.Action
    },
    {
      type = AIDefine.AIBlockType.Value
    },
    {
      type = AIDefine.AIBlockType.Variable
    }
  }
  self.define.AIBlockTemplates[0] = {
    type = AIDefine.AIBlockType.Action
  }
  self.blockfuncRef = {}
end

function AIBlockCfgMgr:ConvertToValueType(checkType)
  local ret = AIDefine.ValueType.Number
  if checkType == VCValueType.Boolean then
    ret = AIDefine.ValueType.Boolean
  elseif checkType == VCValueType.Number then
    ret = AIDefine.ValueType.Number
  elseif checkType == VCValueType.String then
    ret = AIDefine.ValueType.String
  elseif checkType == VCValueType.Color then
    ret = AIDefine.ValueType.Table
  elseif checkType == VCValueType.Vector3 then
    ret = AIDefine.ValueType.Vector3
  end
  return ret
end

function AIBlockCfgMgr:ConvertParamType(paramType, arg)
  if paramType < 0 or 2 < paramType or not arg then
    return
  end
  if paramType == 0 then
    if VCIsBooleanType(arg.check) then
      arg.checktype = VCValueType.Boolean
      arg.InputType = AIDefine.InputType.Dropdown
    elseif arg.valuetype and arg.valuetype == 1 then
      arg.InputType = AIDefine.InputType.Value
    else
      arg.InputType = AIDefine.InputType.Dropdown
    end
  elseif paramType == 1 then
    if VCIsBooleanType(arg.check) then
      arg.checktype = VCValueType.Boolean
      arg.InputType = AIDefine.InputType.LabelBoolean
    else
      arg.InputType = AIDefine.InputType.LabelVaule
    end
  elseif paramType == 2 then
    arg.InputType = AIDefine.InputType.LabelDropdown
  end
end

function AIBlockCfgMgr:ConvertParamTab(paramType, paramCsvDef, arg)
  local paramTypeKeys = {
    "UseInput",
    "UseLibrary",
    "UseBlock",
    "UseVariable",
    "UseEnum",
    "UseTranParam",
    "UseObject"
  }
  for i = 1, #paramTypeKeys do
    local paramDef = paramCsvDef[paramTypeKeys[i]]
    if type(paramDef) == "string" and paramDef ~= "" then
      paramCsvDef[paramTypeKeys[i]] = SplitStrWithType(paramDef, "|", true)
    end
  end
  if #paramCsvDef.UseInput >= 3 then
    local inputType = paramCsvDef.UseInput[1]
    local convert = true
    if inputType == 1 or inputType == 3 then
      arg.checktype = VCValueType.Number
    elseif inputType == 2 then
      arg.checktype = VCValueType.String
    elseif inputType == 4 then
      convert = false
      arg.checktype = VCValueType.Color
      arg.InputType = AIDefine.InputType.Color
    elseif inputType == 5 then
      convert = false
      arg.checktype = VCValueType.Script
      arg.InputType = AIDefine.InputType.Dropdown
    end
    if convert then
      arg.input = 1
      self:ConvertParamType(paramType, arg)
    end
    if arg.valuetype and arg.valuetype == 1 then
      return
    end
  end
  if arg.valuetype then
    self:ConvertParamType(paramType, arg)
    return
  end
  for i = 2, #paramTypeKeys do
    if 3 <= #paramCsvDef[paramTypeKeys[i]] then
      self:ConvertParamType(paramType, arg)
      return
    end
  end
end

function AIBlockCfgMgr:GetParamTemplate(param, default)
  local arg = {}
  if 2 <= #default then
    arg.valuetype = tonumber(default[1])
    if default[2] then
      if arg.valuetype == AIDefine.ParamType.Enum then
        arg.enumid = tonumber(default[2])
      else
        arg.value = tonumber(default[2])
        if param and 3 <= #param then
          if param[1] == 1010 then
            arg.value = GetS(tonumber(default[2]))
          elseif param[1] == 1060 then
            local def = ModEditorMgr:getModModelDef(tonumber(default[2]))
            if def then
              arg.value = "mob_" .. tostring(def.RelevantID)
            end
            arg.checktype = VCValueType.String
          end
        end
      end
    end
    if arg.valuetype == AIDefine.ParamType.Block then
      local csvDef = GetInst("CsvConfig"):GetOneLineById("AIAbilityConfig", arg.value)
      if not csvDef then
        ShowGameTips("\233\133\141\231\189\174\229\135\186\233\148\153\228\186\134 id = " .. arg.value)
      else
        arg.innerOutputer = self:CsvToBlockDef(csvDef)
        arg.value = nil
        arg.valuetype = nil
      end
    end
  end
  if 3 <= #param then
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", param[1])
    if not paramCsvDef then
      return arg
    end
    arg.check = paramCsvDef.CheckType
    local paramtype = param[3]
    if paramtype == 1 then
      arg.name = VCBlockName.EventArg
      arg.eventArgName = VisualCodeApiProxy:GetArgInfo(arg.value)
      arg.output = arg.check
      arg.valuetype = nil
    end
    arg.paramid = param[1]
    if arg.paramid == 1090 then
      arg.checktype = VCValueType.String
    end
    arg.leftorright = param[2]
    self:ConvertParamTab(param[3], paramCsvDef, arg)
    arg.CheckId = tonumber(param[1])
    arg.LeftOrRight = param[2]
  end
  arg.ParamType = arg.valuetype
  arg.Value = arg.enumid or arg.value
  arg.ValueType = self:ConvertToValueType(arg.checktype)
  arg.Type = AIDefine.NodeType.Argument
  return arg
end

function AIBlockCfgMgr:CsvToBlockDef(csvDef)
  local tempList = self.define.AIBlockTemplates
  if not csvDef or csvDef.Type < 0 or csvDef.Type > #tempList then
    return {}
  end
  local blockDef = {}
  blockDef = UgcDeepCopy(tempList[csvDef.Type])
  blockDef.ID = csvDef.ID
  blockDef.NodeName = AITaskProxy.AINodeName[csvDef.ID] or AIDefine.NodeName.UnDefine
  blockDef.Type = AIDefine.NodeType.TaskLua
  if blockDef.ID == 200001 or blockDef.ID == 200002 or blockDef.ID == 200003 or blockDef.ID == 200004 or blockDef.ID == 200005 then
    blockDef.Type = AIDefine.NodeType.Decorator
  elseif blockDef.ID == 300001 then
    blockDef.Type = AIDefine.NodeType.Sequence
  elseif blockDef.ID == 300002 then
    blockDef.Type = AIDefine.NodeType.Selector
  elseif blockDef.ID == 300003 then
    blockDef.Type = AIDefine.NodeType.Parallel
  elseif csvDef.BlockType == AIDefine.AIBlockType.Event or csvDef.BlockType == AIDefine.AIBlockType.Condition then
    if csvDef.GenerateType and csvDef.GenerateType == 1 then
      blockDef.Type = AIDefine.NodeType.TaskCpp
    else
      blockDef.Type = AIDefine.NodeType.TaskLua
      blockDef.Script = blockDef.NodeName
      blockDef.NodeName = AIDefine.NodeName.ConditionLua
    end
  elseif csvDef.BlockType == AIDefine.AIBlockType.Action then
    if csvDef.GenerateType and csvDef.GenerateType == 1 then
      blockDef.Type = AIDefine.NodeType.TaskCpp
    else
      blockDef.Type = AIDefine.NodeType.TaskLua
      blockDef.Script = blockDef.NodeName
      blockDef.NodeName = AIDefine.NodeName.TaskLua
    end
  elseif csvDef.BlockType >= AIDefine.AIBlockType.Value then
    blockDef.Type = AIDefine.NodeType.Outputer
  end
  blockDef.Sort = csvDef.Sort
  blockDef.Display = csvDef.Display
  blockDef.LeftRightSign = csvDef.LeftRightSign
  blockDef.LeftOrRight = csvDef.LeftRightSign
  blockDef.BlockType = csvDef.BlockType
  if csvDef.TranParam and csvDef.TranParam ~= "" then
    local params = string.split(csvDef.TranParam, "|")
    if params then
      local tb = {}
      for i = 1, #params do
        table.insert(tb, tonumber(params[i]))
      end
      blockDef.TranParam = tb
    end
  end
  blockDef.Notes = csvDef.Notes
  blockDef.HeightPx = csvDef.HeightPx
  if 0 < csvDef.ReturnValue then
    blockDef.output = csvDef.ReturnValue
  end
  blockDef.SimpleDisplay = csvDef.SimpleDisplay
  blockDef.defName = csvDef.Name
  if csvDef.Icon ~= "" then
    blockDef.Icon = csvDef.Icon
  end
  blockDef.SceneFilter = SplitStrWithType(csvDef.SceneFilter, ",")
  local specialType = VisualCodeApiProxy:GetGenCodeApi(blockDef.ID)
  local logicVar
  if not specialType then
    logicVar = VisualCodeApiProxy:GetBlockLogicVar(blockDef.ID)
    if not logicVar then
      blockDef.eventArgName = VisualCodeApiProxy:GetArgInfo(blockDef.ID)
    end
  end
  if specialType then
    if type(specialType) == "table" then
      blockDef.type, blockDef.actionName = unpack(specialType)
    else
      blockDef.type = specialType
    end
  elseif logicVar then
    blockDef.type = "grobal_evn_arg"
    blockDef.value = logicVar
  elseif blockDef.eventArgName then
    blockDef.name = VCBlockName.EventArg
  elseif blockDef.actionName then
    blockDef.actionName = VisualCodeApiProxy:GetMethodInfo(blockDef.ID)
  end
  local name = VisualCodeApiProxy:GetBlockName(blockDef.ID)
  if name then
    blockDef.name = name
  end
  if blockDef.actionName == "" then
    blockDef.actionName = nil
  end
  blockDef.messages = {}
  local desc = SplitStrWithType(csvDef.Desc, "#n")
  local paramType, paramTypeKey, paramDefaultList, paramDefaultKey, paramList, paramNum
  local paramCount = 0
  blockDef.messages.msg = csvDef.Desc
  blockDef.messages.args = {}
  for i = 1, #desc do
    paramList = SplitStrWithType(desc[i], "%") or {}
    if 1 < #paramList then
      paramNum = #paramList - 1
    else
      paramNum = 0
    end
    for index = 1, paramNum do
      local idx = index + paramCount
      paramTypeKey = "ParamType" .. idx
      paramType = csvDef[paramTypeKey]
      if not paramType or paramType == "" then
        break
      end
      paramDefaultKey = "ParamDefault" .. idx
      paramDefaultList = SplitStrWithType(csvDef[paramDefaultKey] or "", "|")
      paramList = SplitStrWithType(paramType, "|", true)
      table.insert(blockDef.messages.args, self:GetParamTemplate(paramList, paramDefaultList))
    end
    paramCount = paramCount + paramNum
  end
  if not self.blockDataHash[csvDef.ID] then
    self.blockDataHash[csvDef.ID] = blockDef
  end
  if blockDef.output and 0 < blockDef.output then
    self.blockfuncRef[blockDef.output] = self.blockfuncRef[blockDef.output] or {}
    table.insert(self.blockfuncRef[blockDef.output], blockDef.ID)
  end
  return blockDef
end

function AIBlockCfgMgr:GetBlocDataByID(ID)
  if ID then
    return self.blockDataHash[ID]
  end
end

function AIBlockCfgMgr:GetTemplateCfg(returnval)
  return self.blockfuncRef[returnval]
end

function AIBlockCfgMgr:GetCheckTypeByCheckID(paramid)
  local row = self:GetBlockParamDef(paramid)
  return row and row.CheckType or 1
end

function AIBlockCfgMgr:GetOutputByCheckID(ID)
  local row = self:GetBlockDef(ID)
  return row and row.ReturnValue
end

function AIBlockCfgMgr:GetBlockParamDef(paramid)
  return GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
end

function AIBlockCfgMgr:GetBlockDef(ID)
  return GetInst("CsvConfig"):GetOneLineById("AIAbilityConfig", ID)
end

function AIBlockCfgMgr:ParamIdToValyeType(paramid)
  local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
  if type(paramCsvDef.UseInput) == "string" and paramCsvDef.UseInput ~= "" then
    paramCsvDef.UseInput = SplitStrWithType(paramCsvDef.UseInput, "|", true)
  end
  local inputType = paramCsvDef.UseInput[1] or 1
  local mapping = {}
  mapping[1] = AIDefine.ValueType.Number
  mapping[2] = AIDefine.ValueType.String
  if paramid == 1014 or paramid == 1066 then
    return AIDefine.ValueType.Boolean
  end
  return mapping[inputType]
end

function AIBlockCfgMgr:IsNecessaryParam(id)
  if id == 1203 or id == 1204 or id == 1205 then
    return true
  end
  return false
end
