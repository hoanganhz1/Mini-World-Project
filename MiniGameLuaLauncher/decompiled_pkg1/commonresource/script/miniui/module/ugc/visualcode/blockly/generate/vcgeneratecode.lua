local VCGenerateCode = Class("VCGenerateCode")
local instance

function VCGenerateCode:GetInst()
  if instance == nil then
    instance = ClassList.VCGenerateCode.instance()
  end
  return instance
end

function VCGenerateCode:Init()
  self.genMethodDB = {}
  self.m_debug = false
end

function VCGenerateCode:SetDebug(debug)
  self.m_debug = debug
end

function VCGenerateCode:GetDebug()
  return self.m_debug and true or false
end

function VCGenerateCode:WorkspaceToCode(workspace)
  self:LoadLuaMethod()
  return self:WorkspaceCfgToCode(workspace:ToTable(), nil, workspace:GetSSType(), workspace:GetName())
end

function VCGenerateCode:WorkspaceCfgToCode(cfg, tabCount, sstype, name)
  self.TranslateStringMap = {}
  local code = GetInst("VCTriggerGenCode"):GenCodeHeader(cfg.id, sstype, name)
  if not (cfg and cfg.topBlockDB) or not next(cfg.topBlockDB) then
    return code
  end
  if not tabCount or tabCount < 0 then
    tabCount = 0
  end
  for i = 1, #cfg.topBlockDB do
    if cfg.topBlockDB[i] and GetInst("VCBlockMgr"):CanBeTopStatement(cfg.topBlockDB[i]) then
      self:SetTranslateState(true)
      local sub = self:BlockCfgToCode(cfg.topBlockDB[i], tabCount, self.m_debug)
      if sub and 0 < string.len(sub) then
        code = code .. sub
        code = code .. [[


]]
      end
    end
  end
  code = code .. GetInst("VCTriggerGenCode"):GenCodeTail(cfg.activate)
  return code
end

function VCGenerateCode:GetTranslateStringMap()
  return self.TranslateStringMap
end

function VCGenerateCode:BlockToCode(block, tabCount)
  if not tabCount or tabCount < 0 then
    tabCount = 0
  end
  return self:BlockCfgToCode(block:ToTable(), tabCount)
end

function VCGenerateCode:BlockCfgToCode(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local code = ""
  if VCIsTriggerBlock(cfg) then
    code = self:TriggerCfgToCode(cfg, tabCount, debug)
  else
    code = self:NormalCfgToCode(cfg, tabCount, debug)
  end
  return code
end

function VCGenerateCode:NormalCfgToCode(cfg, tabCount, debug)
  if not cfg then
    return "nil"
  end
  local code = ""
  local method = self:GetMethodByType(cfg.type)
  if cfg.invalid == true then
    function method(block)
      if block.output ~= nil then
        return "nil"
      else
        return ""
      end
    end
  end
  if not self.bIsCondition then
    if cfg.blockType and cfg.blockType == VSBlockType.Boolean then
      self:SetTranslateState(false, cfg.id)
    elseif GetInst("VCBlockMgr"):IsEventType(cfg) then
      self:SetTranslateState(false, cfg.id)
    end
  end
  if not method then
    if cfg.name == VCBlockName.Event then
      method = self:GetMethodByType("GenCommonEventCode")
    elseif cfg.name == VCBlockName.ListenMsg then
      method = self:GetMethodByType("GenListenMsg")
    elseif cfg.name == VCBlockName.FunctionCall or cfg.name == VCBlockName.Action then
      method = self:GetMethodByType("GenCommonActionCode")
    elseif GetInst("VCBlockMgr"):IsRightValueCall(cfg) then
      method = self:GetMethodByType("GenCommonCallCode")
    elseif cfg.name == VCBlockName.FunctionReturn then
      method = self:GetMethodByType("GenCommonCallCode")
    elseif cfg.name == VCBlockName.Function then
      method = self:GetMethodByType("GenCustomFunctionDef")
    elseif cfg.name == VCBlockName.FunctionArg then
      method = self:GetMethodByType("GenFunctionArgRefer")
    elseif cfg.name == VCBlockName.EventArg then
      method = self:GetMethodByType("GenEventArgCode")
    elseif cfg.name == VCBlockName.CustomMsgArg then
      method = self:GetMethodByType("GenCustomEventArgRefer")
    elseif cfg.name == VCBlockName.ForeachGroupArg then
      method = self:GetMethodByType("GenForEachArgRefer")
    elseif VCIsCustomVariable(cfg) then
      method = self:GetMethodByType("GenVarRefer")
    elseif cfg.name == VCBlockName.Script then
      method = self:GetMethodByType("GenScriptCode")
    else
      print("BlockCfgToCode Error:not find method:type = ", cfg.type)
      return "nil"
    end
  end
  code = method(cfg, tabCount, debug)
  if code == nil then
    print("BlockCfgToCode Error:method return nil: type = ", cfg.type)
    code = "nil"
  end
  if self.curConditionId and self.curConditionId ~= "" and self.curConditionId == cfg.id then
    self:SetTranslateState(true)
  end
  if not cfg.nextBlock or cfg.name == VCBlockName.Event or cfg.name == VCBlockName.ListenMsg or cfg.name == VCBlockName.Function then
  else
    local debug = false
    if cfg.type ~= VCInputType.InputStatement then
      code = code .. "\n"
      if cfg.nextBlock.output == nil and (cfg.type == "ACTION" or cfg.nextBlock.name == "ACTION") and self.m_debug then
        debug = self.m_debug
      end
    else
      debug = self.m_debug
    end
    code = code .. self:BlockCfgToCode(cfg.nextBlock, tabCount, debug)
  end
  return code
end

function VCGenerateCode:SetTranslateState(isEnable, blockid)
  if isEnable then
    self.bIsCondition = false
    self.curConditionId = ""
  else
    self.bIsCondition = true
    self.curConditionId = blockid
  end
end

function VCGenerateCode:GetBlockParams(messages, filters)
  filters = filters or {}
  local params = {}
  if type(messages) == "table" then
    for i = 1, #messages do
      local args = messages[i].args
      if type(args) == "table" then
        for j = 1, #args do
          if not args[j].type or not filters[args[j].type] then
            table.insert(params, args[j])
          end
        end
      end
    end
  end
  return params
end

function VCGenerateCode:TriggerCfgToCode(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local eventList = cfg.children.event
  local actionList = cfg.children.action
  if (not eventList or #eventList == 0) and (not actionList or #actionList == 0) then
    return ""
  end
  local conditionList = cfg.children.condition
  local triggerid = cfg.id
  local toggle = cfg.switch
  local EventMain = "EventFunc.EventMain_" .. cfg.id
  local MainName = "EventFunc.Main_" .. cfg.id
  local conditionCode = ""
  local code = ""
  local funcstr = ""
  local msgArgLists = {}
  local flag = false
  if eventList then
    local msgr = GetInst("VCCustomMsgMgr")
    if msgr then
      for i = 1, #eventList do
        if eventList[i].activate and eventList[i].block.invalid ~= true and eventList[i].block and eventList[i].block.name == VCBlockName.ListenMsg then
          local block = eventList[i].block
          local msgArgList = {}
          if block.messages and block.messages[1] and block.messages[1].args and 1 < #block.messages[1].args then
            for n = 2, #block.messages[1].args do
              if block.messages[1].args[n].name == VCBlockName.CustomMsgArg and block.messages[1].args[n].referId ~= nil then
                table.insert(msgArgList, msgr:ConstructCustomEventArgName(block.messages[1].args[n].referId))
                flag = true
              end
            end
            if 0 < #msgArgList then
              table.insert(msgArgLists, msgArgList)
            end
          end
        end
      end
    end
  end
  
  local function createMsgCode()
    local strCode = [[
	local customMsgdata = {}
	if param and param.customdata then
		customMsgdata = _G.json2table(param.customdata)
		CurEventParam = customMsgdata.curparams or CurEventParam
		CurEventParam.SelectUIID = param.selectuiid
	end
]]
    for _, msgArgList in ipairs(msgArgLists) do
      for index, value in ipairs(msgArgList) do
        strCode = strCode .. "\tlocal " .. value .. " = customMsgdata.CustomEventParams and customMsgdata.CustomEventParams[" .. index .. "]\n"
      end
    end
    return strCode
  end
  
  for i = 1, #conditionList do
    if conditionList[i].activate and conditionList[i].block.invalid ~= true then
      if conditionCode ~= "" then
        conditionCode = conditionCode .. " and "
      end
      if debug then
        local condition = self:BlockCfgToCode(conditionList[i].block, 0, debug)
        if condition and condition ~= "" then
          local tmpstr = [[

local function func_<nodeid>()
	<code>
 return <result>
 end]]
          tmpstr = string.gsub(tmpstr, "<code>", condition, 1)
          local b, e = string.find(condition, "ret_[%d]*")
          if b and e and b ~= e then
            local ret = string.sub(condition, b, e)
            if not ret then
              return ""
            end
            tmpstr = string.gsub(tmpstr, "<result>", ret, 1)
            tmpstr = string.gsub(tmpstr, "<nodeid>", conditionList[i].block.id, 2)
            funcstr = funcstr .. tmpstr
            conditionCode = conditionCode .. "func_<nodeid>() "
            conditionCode = string.gsub(conditionCode, "<nodeid>", conditionList[i].block.id, 2)
          else
            conditionCode = conditionCode .. condition
          end
        end
      else
        conditionCode = conditionCode .. self:BlockCfgToCode(conditionList[i].block, 0, debug)
      end
    end
  end
  if conditionCode and 1 < string.len(conditionCode) then
    local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount + 1)
    if debug and funcstr ~= "" then
      conditionCode = prefix .. [[
<funcstr>
	local ret = reqdisable or (]] .. conditionCode .. ")\n"
      conditionCode = string.gsub(conditionCode, "<funcstr>", funcstr, 1)
    else
      conditionCode = prefix .. "local ret = reqdisable or (" .. conditionCode .. ")\n"
    end
    conditionCode = conditionCode .. prefix .. "if not ret then\n"
    conditionCode = conditionCode .. prefix .. "\treturn\n"
    conditionCode = conditionCode .. prefix .. "end"
  end
  code = code .. GetInst("VCTriggerGenCode"):GenRunMainBegin(cfg.id)
  if flag then
    code = code .. createMsgCode()
  end
  code = code .. conditionCode
  for i = 1, #actionList do
    if actionList[i].activate and actionList[i].block.invalid ~= true then
      local section = self:BlockCfgToCode(actionList[i].block, tabCount + 1, debug)
      if self:IsValidCodeSection(section) then
        code = code .. "\n"
        code = code .. section
      end
    end
  end
  code = code .. GetInst("VCTriggerGenCode"):GenRunMainEnd()
  if eventList then
    local hasGenParamFunc = false
    for i = 1, #eventList do
      if eventList[i].activate and eventList[i].block.invalid ~= true then
        local EventName, defparams = GetInst("VCTriggerGenCode"):GetEventInfo(eventList[i].block.ID or 0, eventList[i].block)
        if EventName then
          local filters = {}
          filters[VCFieldType.LabelBoolean] = 1
          filters[VCFieldType.LabelValue] = 1
          local params = self:GetBlockParams(eventList[i].block.messages, filters)
          if defparams then
            if not hasGenParamFunc then
              hasGenParamFunc = true
              code = code .. GetInst("VCTriggerGenCode"):GenCodeMain(triggerid, 0, eventList[i].block.ID)
            end
            code = code .. GetInst("VCTriggerGenCode"):GenCodeMainWithParam(triggerid, i, params, defparams, eventList[i].block.ID)
          else
            code = code .. GetInst("VCTriggerGenCode"):GenCodeMain(triggerid, i, eventList[i].block.ID)
          end
          code = code .. "ScriptSupportEvent:registerEvent(\"" .. EventName .. "\"," .. EventMain .. "_" .. tostring(i) .. ")\n"
          if eventList[i].block.name == VCBlockName.ListenMsg then
            code = code .. GetInst("VCGenLuaEvent"):SetMsgFunction(EventName, MainName, triggerid)
          end
        end
      end
    end
  end
  code = code .. GetInst("VCTriggerGenCode"):GenRegistCode(triggerid, toggle)
  return code
end

function VCGenerateCode:GenTriggerToggleAndFunc(triggerid, toggle, mainname)
  local triggerid = "[=[" .. triggerid .. "]=]"
  local code = ""
  code = code .. [[

if Trigger and Trigger.setTriggerFunc then
]]
  code = code .. "\tTrigger:setTriggerActiveAndFunc(" .. triggerid .. ", " .. toggle .. ", function(reqdisable, data, logidx)\n"
  code = code .. "\t\tlocal curparams = data and data.curparams\n"
  code = code .. "\t\t" .. mainname .. "({}, reqdisable, logidx, curparams)\n"
  code = code .. "\tend)\n"
  code = code .. "end"
  return code
end

function VCGenerateCode:PrefixTab(tabCount)
  if not tabCount or tabCount <= 0 then
    return ""
  end
  local prefixTab = ""
  for i = 1, tabCount do
    prefixTab = prefixTab .. "\t"
  end
  return prefixTab
end

function VCGenerateCode:IsValidCodeSection(code)
  if code and string.len(code) > 0 then
    return true
  end
  return false
end

function VCGenerateCode:GetMethodByType(type)
  if self.genMethodDB[type] then
    return self.genMethodDB[type]
  end
  return nil
end

function VCGenerateCode:RegisterGenMethod(subModule, methodName)
  if not methodName or not subModule then
    return
  end
  if not subModule[methodName] then
    print("RegisterGenMethod:Error: method not existed, methodname = ", methodName)
    return
  end
  self:DoRegister(methodName, function(cfg, tabCount, debug)
    return subModule[methodName](subModule, cfg, tabCount, debug)
  end)
end

function VCGenerateCode:DoRegister(methodName, method)
  if self.genMethodDB[methodName] then
    print("DoRegister:Warning: method has existed, methodname = ", methodName)
  end
  self.genMethodDB[methodName] = method
end

function VCGenerateCode:UnRegisterGenMethod()
  self.genMethodDB = nil
  self.genMethodDB = {}
end

function VCGenerateCode:LoadLuaMethod()
  self:UnRegisterGenMethod()
  self:RegisterGenMethod(self, "input_value")
  self:RegisterGenMethod(self, "input_boolean")
  self:RegisterGenMethod(self, "input_dropdown")
  self:RegisterGenMethod(self, "input_statement")
  self:RegisterGenMethod(self, "field_dropdown")
  self:RegisterGenMethod(self, "grobal_evn_arg")
  GetInst("VCGenLuaControl"):Register()
  GetInst("VCGenLuaMath"):Register()
  GetInst("VCGenLuaLogic"):Register()
  GetInst("VCGenLuaAction"):Register()
  GetInst("VCGenLuaEvent"):Register()
  GetInst("VCGenLuaVariable"):Register()
end

local tabtype = {
  [1025] = "Trigger:checkOriginIdInMap_block",
  [1028] = "Trigger:checkOriginIdInMap_item",
  [1029] = "Trigger:checkOriginIdInMap_item",
  [1032] = "Trigger:checkOriginIdInMap_actor",
  [1055] = "Trigger:checkOriginIdInMap_item",
  [1037] = "Trigger:checkOriginIdInMap_status"
}

function VCGenerateCode:input_value(cfg, tabCount, debug)
  local code = ""
  if not cfg then
    return code
  end
  if cfg.innerBlock then
    code = self:BlockCfgToCode(cfg.innerBlock, tabCount, debug)
  else
    code = cfg.value
    if code == nil then
      if cfg.checktype == VCValueType.Script then
        code = ""
      else
        print("input_value:Warning:value == nil")
        code = "nil"
      end
    elseif cfg.checktype == VCValueType.Boolean then
    elseif cfg.checktype == VCValueType.String then
      if not self.bIsCondition then
        self.TranslateStringMap[cfg.id] = cfg.value
      end
      local num
      for i = 1, 20 do
        local strFlag = "]" .. string.rep("=", i) .. "]"
        if not string.find(code, strFlag) then
          num = i
          break
        end
      end
      if num then
        code = ("[" .. string.rep("=", num) .. "[") .. code .. "]" .. string.rep("=", num) .. "]"
      end
      if isAbroadEvn() then
        code = "Trigger.World:getBuildingblockSetTxt(" .. "[=[" .. cfg.id .. "]=], " .. code .. ")"
      end
    elseif cfg.checktype == VCValueType.Color then
      code = "[=[" .. code .. "]=]"
    elseif cfg.checktype == VCValueType.Script then
      code = GetInst("VCTriggerGenCode"):GenCodeForLuaScript(cfg.id, cfg.value)
    elseif cfg.valuetype and cfg.valuetype == 2 then
      if cfg.paramid == 1080 and type(code) == "string" then
        local ret = StringSplit(code, "|")
        if ret and ret[1] then
          code = tonumber(ret[1])
        end
      end
      if type(code) == "string" then
        code = "[=[" .. code .. "]=]"
      end
    elseif cfg.check == VCValueType.Boolean then
    end
    local ret = GetInst("VCTriggerGenCode"):GenSpecialCode(code, cfg.valuetype)
    if ret then
      code = ret
    end
  end
  return code
end

function VCGenerateCode:input_boolean(cfg, tabCount, debug)
  local code = self:input_value(cfg, tabCount, debug)
  return code
end

function VCGenerateCode:input_dropdown(cfg, tabCount, debug)
  local code = self:input_value(cfg, tabCount, debug)
  return code
end

function VCGenerateCode:input_vec3(cfg, tabCount, debug)
  local code = {}
  if cfg.innerBlock then
    code = self:BlockCfgToCode(cfg.innerBlock, tabCount)
  else
    local x = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
    local y = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
    local z = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
    code = {
      x,
      y,
      z
    }
  end
  return code
end

function VCGenerateCode:input_statement(cfg, tabCount, debug)
  return ""
end

function VCGenerateCode:field_dropdown(cfg, tabCount, debug)
  local code = self:input_value(cfg, tabCount)
  return code
end

function VCGenerateCode:grobal_evn_arg(cfg, tabCount, debug)
  local arg = cfg.value
  local code = arg
  return code
end
