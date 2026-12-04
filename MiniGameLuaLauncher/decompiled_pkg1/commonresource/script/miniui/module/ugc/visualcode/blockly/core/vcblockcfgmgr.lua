local VCBlockCfgMgr = ClassEx("VCBlockCfgMgr")
local instance
local VisualCodeApiProxy = _G.VisualCodeApiProxy

function VCBlockCfgMgr:GetInst()
  if instance == nil then
    instance = ClassList.VCBlockCfgMgr.instance()
  end
  return instance
end

function VCBlockCfgMgr:Init(param)
  self.blockTemplateDB = nil
  self.blockTemplateList = nil
  self.blockToolBoxList = nil
  self.blockDataHash = {}
  self.define = {}
  self.data = {}
  self.define.blocklyTemplates = {
    {
      type = VCSpecialType.Event,
      blockType = VSBlockType.Event,
      name = VCBlockName.Event,
      eventName = "",
      preStatement = VSStatementType.Null,
      nextStatement = VSStatementType.Input
    },
    {
      type = VCSpecialType.Action,
      actionName = "",
      output = VCValueType.Boolean,
      blockType = VSBlockType.Boolean
    },
    {
      type = VCSpecialType.Action,
      name = VCBlockName.Action,
      blockType = VSBlockType.Action,
      actionName = ""
    },
    {
      type = VCSpecialType.Action,
      output = VCValueType.Boolean,
      blockType = VSBlockType.Variable,
      actionName = ""
    },
    {
      type = "repeat_forever",
      blockType = VSBlockType.Condition
    },
    {
      type = "control_repeat",
      blockType = VSBlockType.Condition
    },
    {
      type = "repeat_until",
      blockType = VSBlockType.Condition
    },
    {
      type = "repeat_exit",
      blockType = VSBlockType.Return,
      nextStatement = VSStatementType.Null
    },
    {
      type = "control_ifelse",
      blockType = VSBlockType.ConditionElse
    },
    {
      type = "wait_until",
      blockType = VSBlockType.Action
    },
    {
      name = VCBlockName.LocalVar,
      blockType = VSBlockType.CustomVar
    },
    {
      name = VCBlockName.GlobalVar,
      blockType = VSBlockType.CustomVar
    },
    {
      type = VCSpecialType.Action,
      name = VCBlockName.Script,
      blockType = VSBlockType.Action,
      actionName = ""
    },
    {
      type = VCSpecialType.ForeachGroup,
      blockType = VSBlockType.Condition
    }
  }
end

function VCBlockCfgMgr:LoadTemplateDB()
  if self.blockTemplateList then
    return
  end
  self.blockTemplateList = self:OrganizeTemplateCfg()
  self:ResetTemplateDB()
  for i = 1, #self.blockTemplateList do
    self.blockTemplateList[i] = self:SpreadTemplate(self.blockTemplateList[i])
  end
  self:ResetTemplateDB()
end

function VCBlockCfgMgr:ResetTemplateDB()
  self.blockTemplateDB = {}
  for i = 1, #self.blockTemplateList do
    self.blockTemplateDB[self.blockTemplateList[i].type] = self.blockTemplateList[i]
  end
end

function VCBlockCfgMgr:GetToolBoxList()
  self:LoadTemplateDB()
  if self.blockToolBoxList then
    return self.blockToolBoxList
  end
  self.blockToolBoxList = self:OrganizeToolBoxCfg()
  return self.blockToolBoxList
end

function VCBlockCfgMgr:GetTemplateByType(type)
  if not self.blockTemplateDB[type] then
    print("GetTemplateByType:Error: not find type = ", type)
    return nil
  end
  local blockcfg = UgcDeepCopy(self.blockTemplateDB[type])
  return blockcfg
end

function VCBlockCfgMgr:OrganizeTemplateCfg()
  local blockModule = {VCBlockCfgTemplate}
  local blocksCfg = {}
  for i = 1, #blockModule do
    local group = blockModule[i]:Init()
    local blocklist = group.blocklist
    for j = 1, #blocklist do
      table.insert(blocksCfg, blocklist[j])
    end
  end
  return blocksCfg
end

function VCBlockCfgMgr:OrganizeToolBoxCfg()
  local blockModule = {
    VCBlockCfgControl,
    VCBlockCfgMath,
    VCBlockCfgEvent,
    VCBlockCfgAction,
    VCBlockCfgFunction
  }
  local groupList = {}
  for i = 1, #blockModule do
    local group = blockModule[i]:Init()
    local blocklist = group.blocklist
    table.insert(groupList, group)
    if blocklist then
      for j = 1, #blocklist do
        blocklist[j] = self:SpreadTemplate(blocklist[j])
        local oldBlockType = blocklist[j].blockType
        blocklist[j].blockType = GetInst("VCBlockMgr"):GetBlockType(blocklist[j])
      end
    end
  end
  return groupList
end

function VCBlockCfgMgr:SpreadTemplate(blockcfg)
  if not blockcfg then
    return
  end
  if blockcfg.inherit then
    local template = self.blockTemplateDB[blockcfg.inherit]
    if template then
      template = self:SpreadTemplate(template)
      local temp = UgcDeepCopy(template)
      UgcTableMerge(blockcfg, temp)
      blockcfg = temp
      blockcfg.inherit = nil
    else
      print("SpreadTemplate:Error: Not Find Template ", blockcfg.inherit)
    end
  end
  if blockcfg.messages then
    for i = 1, #blockcfg.messages do
      local args = blockcfg.messages[i].args
      if args then
        for j = 1, #args do
          args[j] = self:SpreadTemplate(args[j])
          if args[j].innerBlock then
            args[j].innerBlock = self:SpreadTemplate(args[j].innerBlock)
          end
        end
      end
    end
  end
  if blockcfg.nextBlock then
    blockcfg.nextBlock = self:SpreadTemplate(blockcfg.nextBlock)
  end
  return blockcfg
end

function VCBlockCfgMgr:ConvertParamType(paramtype, arg)
  if paramtype < 0 or 2 < paramtype or not arg then
    return
  end
  if paramtype == 0 then
    if VCIsBooleanType(arg.check) then
      arg.type = VCInputType.InputDropDown
      arg.checktype = VCValueType.Boolean
    elseif arg.valuetype and arg.valuetype == 1 then
      arg.type = VCInputType.InputValue
    else
      arg.type = VCInputType.InputDropDown
    end
  elseif paramtype == 1 then
    if VCIsBooleanType(arg.check) then
      arg.type = VCFieldType.LabelBoolean
      arg.checktype = VCValueType.Boolean
    else
      arg.type = VCFieldType.LabelValue
    end
  elseif paramtype == 2 then
    arg.type = VCFieldType.DropDown
  end
end

function VCBlockCfgMgr:ConvertParamTab(paramtype, paramCsvDef, arg)
  local paramTypeKeys = {
    "UseInput",
    "UseLibrary",
    "UseBlock",
    "UseVariable",
    "UseEnum",
    "UseTranParam",
    "UseObject"
  }
  local paramList = {}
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
      arg.type = paramtype == 0 and VCInputType.InputColor or VCFieldType.Color
      arg.checktype = VCValueType.Color
    elseif inputType == 5 then
      convert = false
      arg.type = VCInputType.InputDropDown
      arg.checktype = VCValueType.Script
    end
    if convert then
      arg.input = 1
      self:ConvertParamType(paramtype, arg)
    end
    if arg.valuetype and arg.valuetype == 1 then
      return
    end
  end
  if arg.valuetype then
    self:ConvertParamType(paramtype, arg)
    return
  end
  for i = 2, #paramTypeKeys do
    if 3 <= #paramCsvDef[paramTypeKeys[i]] then
      self:ConvertParamType(paramtype, arg)
      return
    end
  end
end

function VCBlockCfgMgr:GetParamTemplate(param, default)
  local arg = {}
  if 2 <= #default then
    arg.valuetype = tonumber(default[1])
    if default[2] then
      if arg.valuetype == 5 then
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
          end
        end
      end
    end
    if arg.valuetype == 3 then
      local csvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockConfig", arg.value)
      if not csvDef then
        ShowGameTips("\233\133\141\231\189\174\229\135\186\233\148\153\228\186\134 id = " .. arg.value)
      end
      arg.innerBlock = self:CsvToBlocklyDef(csvDef)
      arg.value = nil
      arg.valuetype = nil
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
    if arg.paramid == 1089 then
      arg.type = VCInputType.InputStatement
      arg.name = VCBlockName.Substack
    else
      arg.leftorright = param[2]
      self:ConvertParamTab(param[3], paramCsvDef, arg)
    end
  end
  return arg
end

function VCBlockCfgMgr:CsvToBlocklyDef(csvDef)
  local tempList = self.define.blocklyTemplates
  if not csvDef or csvDef.BlockType < 1 or csvDef.BlockType > #tempList then
    return {}
  end
  local blocklyDef = {}
  blocklyDef = UgcDeepCopy(tempList[csvDef.BlockType])
  blocklyDef.ID = csvDef.ID
  blocklyDef.Type = csvDef.Type
  blocklyDef.Sort = csvDef.Sort
  blocklyDef.Display = csvDef.Display
  blocklyDef.LeftRightSign = csvDef.LeftRightSign
  blocklyDef.BlockType = csvDef.BlockType
  if csvDef.TranParam and csvDef.TranParam ~= "" then
    local params = string.split(csvDef.TranParam, "|")
    if params then
      local tb = {}
      for i = 1, #params do
        table.insert(tb, tonumber(params[i]))
      end
      blocklyDef.TranParam = tb
    end
  end
  blocklyDef.Notes = csvDef.Notes
  blocklyDef.HeightPx = csvDef.HeightPx
  blocklyDef.NotesDetailSwitch = csvDef.NotesDetailSwitch
  blocklyDef.cfgName = csvDef.Name
  if csvDef.ReturnValue > 0 then
    blocklyDef.output = csvDef.ReturnValue
  end
  if csvDef.SimpleDisplay == 1 then
    blocklyDef.BlockName = csvDef.Name
  end
  if csvDef.Type == VisualCodeDef.ShowBlockType.CONTROL then
    blocklyDef.ExtraName = csvDef.Name
  end
  if csvDef.Icon ~= "" then
    blocklyDef.Icon = csvDef.Icon
  end
  blocklyDef.SceneFilter = SplitStrWithType(csvDef.SceneFilter, ",")
  local specialType = VisualCodeApiProxy:GetGenCodeApi(blocklyDef.ID)
  local logicVar
  if not specialType then
    logicVar = VisualCodeApiProxy:GetBlockLogicVar(blocklyDef.ID)
    if not logicVar then
      blocklyDef.eventArgName = VisualCodeApiProxy:GetArgInfo(blocklyDef.ID)
    end
  end
  if specialType then
    if type(specialType) == "table" then
      blocklyDef.type, blocklyDef.actionName = unpack(specialType)
    else
      blocklyDef.type = specialType
    end
  elseif logicVar then
    blocklyDef.type = "grobal_evn_arg"
    blocklyDef.value = logicVar
  elseif blocklyDef.eventArgName then
    blocklyDef.name = VCBlockName.EventArg
  elseif blocklyDef.actionName then
    blocklyDef.actionName = VisualCodeApiProxy:GetMethodInfo(blocklyDef.ID)
  end
  local name = VisualCodeApiProxy:GetBlockName(blocklyDef.ID)
  if name then
    blocklyDef.name = name
  end
  if blocklyDef.actionName == "" then
    blocklyDef.actionName = nil
  end
  blocklyDef.messages = {}
  local desc = SplitStrWithType(csvDef.Desc, "#n")
  local paramType, paramTypeKey, paramDefaultList, paramDefaultKey, paramList, paramNum
  local paramCount = 0
  for i = 1, #desc do
    local message = {}
    message.msg = desc[i]
    paramList = SplitStrWithType(message.msg, "%") or {}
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
      if not message.args then
        message.args = {}
      end
      paramDefaultKey = "ParamDefault" .. idx
      paramDefaultList = SplitStrWithType(csvDef[paramDefaultKey] or "", "|")
      paramList = SplitStrWithType(paramType, "|", true)
      table.insert(message.args, self:GetParamTemplate(paramList, paramDefaultList))
    end
    paramCount = paramCount + paramNum
    table.insert(blocklyDef.messages, message)
  end
  if not self.blockDataHash[csvDef.ID] then
    self.blockDataHash[csvDef.ID] = blocklyDef
  end
  return blocklyDef
end

function VCBlockCfgMgr:GetBlocDataByID(ID)
  if ID then
    return self.blockDataHash[ID]
  end
end
