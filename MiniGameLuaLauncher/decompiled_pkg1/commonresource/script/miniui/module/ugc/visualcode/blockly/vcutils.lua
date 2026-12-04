VCInputType = {
  InputStatement = "input_statement",
  InputValue = "input_value",
  InputBoolean = "input_boolean",
  InputVec3 = "input_vec3",
  InputColor = "input_color",
  InputAlpha = "input_alpha",
  InputDropDown = "input_dropdown"
}
VCFieldType = {
  Label = "field_label",
  LabelValue = "field_labelvalue",
  LabelBoolean = "field_labelboolean",
  DropDown = "field_dropdown",
  Checkbox = "field_checkbox",
  Color = "field_color",
  Angle = "field_angle",
  Variable = "field_variable",
  Script = "field_script"
}
VCSpecialType = {
  Event = "EVENT",
  Condition = "CONDITION",
  Action = "ACTION",
  MSGEVENT = "MsgEvent",
  MSGACTION = "MsgAction",
  CustomMsgArg = "custommsgarg",
  StringValue = "string_value",
  StringBoolean = "string_boolean",
  InputNumber = "input_number",
  InputString = "input_string",
  InputBoolean = "input_boolean",
  FunctionArg = "function_arg",
  Function = "function_def",
  FunctionCall = "function_call",
  FunctionReturn = "function_return",
  Variable = "variable",
  CustomVar = "custom_var",
  TriggerBlock = "trigger_block",
  ExeTrigger = "exe_trigger",
  LoopExeTrigger = "loop_exe_trigger",
  ControlIf = "control_if",
  ControlIfElse = "control_ifelse",
  ControlRepeat = "control_repeat",
  RepeatExit = "repeat_exit",
  RepeatForever = "repeat_forever",
  RepeatUntil = "repeat_until",
  WaitUntil = "wait_until",
  StatementReturn = "StatementReturn",
  LogicCompare = "logic_compare",
  LogicAnd = "logic_and",
  LogicOr = "logic_or",
  LogicNegate = "logic_negate",
  LogicXOR = "logic_xor",
  MathArithMetic = "math_arithmetic",
  MathSingle = "math_single",
  MathDouble = "math_double",
  MathMaxMin = "math_maxmin",
  GrobalEvnArg = "grobal_evn_arg",
  ForeachGroup = "for_each_group",
  ForeachGroupArg = "for_each_group_arg"
}
VCValueType = {
  Boolean = "Boolean",
  Number = "Number",
  String = "String",
  Vector3 = "Vector3",
  Color = "Color",
  Script = "Script"
}
VSBlockType = {
  Event = 1,
  Action = 2,
  Variable = 3,
  Boolean = 4,
  Condition = 5,
  ConditionElse = 6,
  Function = 7,
  TriggerBlock = 8,
  Return = 9,
  CustomVar = 10
}
VCBlockTypeConditionDef = {
  VCSpecialType.ControlIf,
  VCSpecialType.ControlRepeat,
  VCSpecialType.RepeatForever,
  VCSpecialType.RepeatUntil
}
VCBlockTypeConditionElseDef = {
  "control_ifelse"
}
VCBlockName = {
  Event = "EVENT",
  Condition = "CONDITION",
  Action = "ACTION",
  Function = "FUNCTION",
  FunctionCall = "FUNC_CALL",
  FunctionReturn = "FUNC_RETURN",
  FunctionArg = "FUNCTIONARG",
  EventArg = "EVENTARG",
  CustomMsgArg = "CUSTOMMSGARG",
  Return = "RETURN",
  LocalVar = "LOCAL_VAR",
  GlobalVar = "GLOBAL_VAR",
  Substack = "SUBSTACK",
  Vector3 = "VECTOR3",
  Script = "SCRIPT",
  Trigger = "TRIGGER",
  ListenMsg = "LISTENMSG",
  ForeachGroupArg = "ForeachGroupArg"
}
VSStatementType = {Null = "Null", Input = "Input"}
VCBlockToTableType = {Copy = 1, Save = 2}

function VCIsInputStatement(blockType)
  for k, v in pairs(VCInputType) do
    if blockType == v then
      return true
    end
  end
  return false
end

function VCIsFieldStatement(blockType)
  for k, v in pairs(VCFieldType) do
    if blockType == v then
      return true
    end
  end
  return false
end

function VCIsCustomVariable(blockcfg)
  if blockcfg.name == VCBlockName.LocalVar or blockcfg.name == VCBlockName.GlobalVar then
    return true
  end
  return false
end

function VCIsTriggerBlock(blockcfg)
  return blockcfg.type == VCSpecialType.TriggerBlock
end

function VCIsTriggerReferBlock(blockcfg)
  return blockcfg.type == VCSpecialType.TriggerRefer
end

function VCIsTriggerArgBlock(blockcfg)
  if blockcfg and blockcfg.check and blockcfg.check == VisualCodeDef.blockUIDef.TRIGGER_TYPE then
    return true
  end
  return false
end

function VCIsCustomMsgArgBlock(blockcfg)
  if blockcfg and blockcfg.check and blockcfg.check == VisualCodeDef.blockUIDef.BROADCAST_TYPE then
    return true
  end
  return false
end

function VCIsCustomMsgContainerBlock(blockcfg)
  if blockcfg and blockcfg.messages and blockcfg.messages[1] and blockcfg.messages[1].args then
    return VCIsCustomMsgArgBlock(blockcfg.messages[1].args[1])
  end
  return false
end

function VCIsCustomMsgEventBlock(blockcfg)
  if not blockcfg or not blockcfg.type then
    return false
  end
  if blockcfg.type == VCSpecialType.MSGEVENT then
    return true
  elseif GetInst("VCBlockMgr"):IsEventType(blockcfg) and VCIsCustomMsgContainerBlock(blockcfg) then
    return true
  end
  return false
end

function VCIsCustomMsgActionBlock(blockcfg)
  if not blockcfg or not blockcfg.type then
    return false
  end
  if blockcfg.type == VCSpecialType.MSGACTION then
    return true
  elseif GetInst("VCBlockMgr"):IsActionType(blockcfg) and VCIsCustomMsgContainerBlock(blockcfg) then
    return true
  end
  return false
end

function VCParseMsgToken(msg)
  local length = msg and string.len(msg) or 0
  if length <= 0 then
    return nil
  end
  local token = {}
  local begin = 1
  while true do
    local b, e, s = string.find(msg, "(%%%d+)", begin)
    if s then
      if begin < b then
        table.insert(token, string.sub(msg, begin, b - 1))
      end
      table.insert(token, tonumber(string.sub(s, 2, -1)))
      begin = e + 1
    else
      if length > begin then
        table.insert(token, string.sub(msg, begin, -1))
      end
      break
    end
  end
  return token
end

function VCGenUUIDNumber()
  local uuid = math.random(100000000, 999999990)
  return uuid
end

function VCGenUUIDBase()
  local uuid = GetInst("VCGenUUIDMgr"):GenUUIDBase()
  return uuid
end

function VCGenUUIDString()
  local uuid = "v" .. VCGenUUIDBase()
  return uuid
end

function VCGenUUIDWorkspace()
  local uuid = "c" .. VCGenUUIDBase()
  return uuid
end

function VCGenUUIDActor()
  local uuid = "a" .. VCGenUUIDBase()
  return uuid
end

function VCGenUUIDStringCommon()
  local dictionary = "0123456789abcdefghijklmnopqrstuvwxyz"
  local length = string.len(dictionary)
  local len = 8
  local uuid = ""
  for i = 1, len do
    local s = math.random(1, length)
    uuid = uuid .. string.sub(dictionary, s, s)
  end
  return uuid
end

function VCIsBooleanType(check)
  if type(check) ~= "number" then
    return false
  end
  return check == 13
end
