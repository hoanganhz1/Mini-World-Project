local codever = "-- version:<param>\n"
local codeuin = "-- mini:<param>\n"
local codeuuid = "-- uuid:<param>\n"
local codedesc = "-- description: aiscript"
local AIGenCodeManager = ClassEx("AIGenCodeManager")
local instance

function AIGenCodeManager:GetInst()
  if instance == nil then
    instance = ClassList.AIGenCodeManager.instance()
  end
  return instance
end

function AIGenCodeManager:Init(param)
  self.m_codeversion = "1.1"
end

local bt = {
  node = "BTNodeSequence",
  param = {
    {breaktype = 1}
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = BTTask_getRandPos,
        subparam = {bb_originpos = "originpos", bb_targetpos = "targetpos"}
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "targetpos",
        minDistance = 1,
        speed = 1,
        CollideHorizontallyStop = false,
        bbkey_speed_ratio = "bbkeySpeedRatio"
      }
    }
  }
}

function AIGenCodeManager:ProjectToCode(project)
  if not project then
    return nil
  end
  local RealTree = GetInst("AIProjectManager"):NewProject(0)
  RealTree:ConstructTreeFromTable(project)
  local rootnode = RealTree:GetRootNode()
  if not (rootnode and rootnode.children) or not rootnode.children[1] then
    return "local bt = {}; return bt;"
  end
  local tabcount = 0
  local tuin = project.uin
  if project:GetClass() == AIDefine.ProjectClass.Official then
    tuin = AIDefine.ProjectClass.Official
  end
  local code = self:GenCodeTitle(tuin, project.uuid) .. "local bt =\n"
  code = code .. self:NodeToCode(rootnode.children[1], tabcount)
  code = code .. "\n" .. "return bt;"
  return code
end

function AIGenCodeManager:GenCodeTitle(uin, uuid)
  local code = string.gsub(codever, "<param>", self.m_codeversion)
  code = code .. string.gsub(codeuin, "<param>", uin)
  code = code .. string.gsub(codeuuid, "<param>", uuid)
  code = code .. codedesc .. [[


]]
  return code
end

function AIGenCodeManager:NodeToCode(node, tabcount)
  if not node then
    return ""
  end
  local prefix = self:PrefixTab(tabcount)
  local code = prefix .. "{\n"
  if GetInst("AINodeInterface"):IsCompositNode(node.Type) then
    code = code .. self:CompositNodeToCode(node, tabcount + 1)
  elseif GetInst("AINodeInterface"):IsDecoratorNode(node.Type) then
    code = code .. self:DecoratorNodeToCode(node, tabcount + 1)
  elseif GetInst("AINodeInterface"):IsTaskNode(node.Type) then
    code = code .. self:TaskNodeToCode(node, tabcount + 1)
  end
  code = code .. "\n" .. prefix .. "}"
  return code
end

function AIGenCodeManager:NodeCommonToCode(node, tabcount)
  local prefix = self:PrefixTab(tabcount)
  local code = ""
  code = prefix .. "node = " .. "[=[" .. node.NodeName .. "]=]" .. ",\n"
  code = code .. prefix .. "nodeid = " .. "[=[" .. node.uuid .. "]=]" .. ",\n"
  return code
end

function AIGenCodeManager:NodeMessageToCode(node, tabcount, paramKey)
  if not node.messages or not node.messages.args then
    return ""
  end
  paramKey = paramKey or "param"
  local prefix = self:PrefixTab(tabcount)
  local code = prefix .. paramKey .. " = {" .. "\n"
  local args = node.messages.args
  local nodeproxy = AITaskProxy.AITaskMethod[node.ID]
  local methodtype = nodeproxy and nodeproxy.Type or nil
  local isSetVariable = GetInst("AINodeInterface"):IsNodeSetVariable(node.ID)
  local isCallAPI = GetInst("AINodeInterface"):IsNodeCallAPI(node.ID)
  local isEvent = GetInst("AINodeInterface"):IsLuaEventNode(node.BlockType)
  local isLastSetVariable = GetInst("AINodeInterface"):IsNodeLastParamSetVariable(node.ID)
  isEvent = false
  if isCallAPI or isEvent then
    local codefunc = "nil"
    local codevarType = AIDefine.BtreeParamType.SetValueFun
    local sub = "nil"
    if isSetVariable then
      if args[1] and args[1].innerOutputer then
        local codearg2 = args[2].innerOutputer and self:ActionToCode(args[2].innerOutputer) or self:ValueToCode(args[2].Value, args[2].ValueType)
        sub = "param.controller.bb.set(" .. "[=[" .. args[1].innerOutputer.Value .. "]=]" .. ", " .. codearg2 .. ")"
      end
    elseif isEvent then
      if args[1] and args[1].innerOutputer then
        sub = "param.controller.bb.set(" .. "[=[" .. args[1].innerOutputer.Value .. "]=]" .. ", " .. "param.val" .. ")"
      end
    else
      sub = self:ActionToCode(node)
    end
    if sub ~= "nil" then
      codefunc = "function(param) return " .. sub .. "; end"
    end
    code = code .. prefix .. "\t" .. "{\n"
    code = code .. prefix .. "\t\t" .. "func = " .. codefunc .. ",\n"
    code = code .. prefix .. "\t\t" .. "paramtype = " .. codevarType .. ",\n"
    code = code .. prefix .. "\t" .. "},\n"
  elseif isSetVariable then
    if args[1] and args[1].innerOutputer then
      local leftVar = true
      code = code .. self:ParamToCode(args[1], tabcount + 1, leftVar) .. ",\n"
    end
    for i = 2, #args do
      code = code .. self:ParamToCode(args[i], tabcount + 1) .. ",\n"
    end
  else
    for i = 1, #args do
      local leftVar = false
      if i == #args and isLastSetVariable then
        leftVar = true
      end
      code = code .. self:ParamToCode(args[i], tabcount + 1, leftVar) .. ",\n"
    end
  end
  code = code .. prefix .. "},\n"
  return code
end

function AIGenCodeManager:ParamToCode(arg, tabcount, leftVar)
  local prefix = self:PrefixTab(tabcount)
  local code = prefix .. "{" .. "\n"
  if arg.innerOutputer then
    if leftVar then
      if GetInst("AINodeInterface"):IsVariable(arg.innerOutputer.BlockType) then
        code = code .. prefix .. "\t" .. "val = " .. "[=[" .. arg.innerOutputer.Value .. "]=]" .. ",\n"
        code = code .. prefix .. "\t" .. "paramtype = " .. AIDefine.BtreeParamType.Val .. ","
      elseif GetInst("AINodeInterface"):IsMapVariable(arg.innerOutputer.BlockType) then
        if arg.innerOutputer.Value and arg.innerOutputer.Value > 0 then
          code = code .. prefix .. "\t" .. "func = function(param) return GVMAIApi.Common:setGlobalVar( " .. arg.innerOutputer.Value .. ",param); end" .. ",\n"
          code = code .. prefix .. "\t" .. "paramtype = " .. AIDefine.BtreeParamType.SetValueFun .. ",\n"
        end
      elseif arg.innerOutputer.messages and arg.innerOutputer.messages.args and arg.innerOutputer.messages.args[1] then
        local argcode = ""
        local argcount = #arg.innerOutputer.messages.args
        for i = 1, argcount do
          argcode = argcode .. self:ArgumentToCode(arg.innerOutputer.messages.args[i])
          if i ~= argcount then
            argcode = argcode .. ","
          end
        end
        code = code .. prefix .. "\t" .. "func = function(param) return GVMAIApi.Common:setGroupObjByIndex( " .. argcode .. ",param); end" .. ",\n"
        code = code .. prefix .. "\t" .. "paramtype = " .. AIDefine.BtreeParamType.SetValueFun .. ",\n"
      end
    else
      local valtype = arg.CheckId and AIDefine.VarDatacfg[arg.CheckId] and AIDefine.VarDatacfg[arg.CheckId].valtype or arg.innerOutputer.ValueType
      code = code .. prefix .. "\t" .. "func = function(param) return " .. self:ActionToCode(arg.innerOutputer) .. "; end" .. ",\n"
      code = code .. prefix .. "\t" .. "paramtype = " .. AIDefine.BtreeParamType.GetValueFun .. ",\n"
      code = code .. prefix .. "\t" .. "valtype = " .. "[=[" .. valtype .. "]=]"
    end
  elseif arg.referId and arg.InputType == 0 then
    local valtype = arg.CheckId and AIDefine.VarDatacfg[arg.CheckId] and AIDefine.VarDatacfg[arg.CheckId].valtype
    code = code .. prefix .. "\t" .. "func = function(param) return " .. self:ActionToCode(arg) .. "; end" .. ",\n"
    code = code .. prefix .. "\t" .. "paramtype = " .. AIDefine.BtreeParamType.GetValueFun .. ",\n"
    code = code .. prefix .. "\t" .. "valtype = " .. "[=[" .. valtype .. "]=]"
  elseif arg.ParamType and arg.ParamType == AIDefine.ParamType.Object then
    local valtype = arg.CheckId and AIDefine.VarDatacfg[arg.CheckId] and AIDefine.VarDatacfg[arg.CheckId].valtype
    code = code .. prefix .. "\t" .. "func = function(param) return GVMAIApi.Common:getObjWithKey(" .. arg.Value .. "); end" .. ",\n"
    code = code .. prefix .. "\t" .. "paramtype = " .. AIDefine.BtreeParamType.GetValueFun .. ",\n"
    code = code .. prefix .. "\t" .. "valtype = " .. "[=[" .. valtype .. "]=]"
  else
    local valuecode = self:ValueToCode(arg.Value, arg.ValueType)
    local paramtype = arg.ParamType and arg.ParamType == AIDefine.ParamType.Enum and AIDefine.BtreeParamType.Enum or AIDefine.BtreeParamType.Val
    code = code .. prefix .. "\t" .. "val = " .. valuecode .. ",\n"
    code = code .. prefix .. "\t" .. "paramtype = " .. paramtype .. ","
  end
  code = code .. "\n" .. prefix .. "}"
  return code
end

local extendFrontParam = {
  [601101] = "param.controller.bb,",
  [601102] = "param.controller.bb,",
  [601103] = "param.controller.bb,",
  [601104] = "param.controller.bb,",
  [601105] = "param.controller.bb,",
  [601106] = "param.controller.bb,",
  [601107] = "param.controller.bb,",
  [601108] = "param.controller.bb,"
}

function AIGenCodeManager:ActionToCode(outputer)
  local code = "nil"
  local SpecialCode = AITaskProxy.AITaskMethod[outputer.ID]
  if SpecialCode and SpecialCode.Type == AIDefine.TaskMethodType.SpecialCode then
    code = SpecialCode.Code
  elseif GetInst("AINodeInterface"):IsVariable(outputer.BlockType) then
    local vartype = GetInst("AIEditorFactory"):GetVarType(outputer.Value)
    if outputer.Value then
      if GetInst("AINodeInterface"):IsGroupVarType(vartype) then
        code = "[=[" .. outputer.Value .. "]=]"
      else
        code = "param.controller.bb.get(" .. "[=[" .. outputer.Value .. "]=]" .. ")"
      end
    end
  elseif GetInst("AINodeInterface"):IsMapVariable(outputer.BlockType) then
    local vartype = GetInst("AIEditorFactory"):GetVarType(outputer.Value)
    if outputer.Value and outputer.Value > 0 then
      if GetInst("AINodeInterface"):IsGroupVarType(vartype) then
        code = outputer.Value
      else
        code = "GVMAIApi.Common:getGlobalVar(" .. outputer.Value .. ")"
      end
    end
  else
    local api = AITaskProxy.AIApi[outputer.ID]
    api = api or AITaskProxy.AITaskMethod[outputer.ID] and AITaskProxy.AITaskMethod[outputer.ID].API or nil
    if not api then
      if outputer.referId then
        code = self:CustomArgumentToCode(outputer)
      end
      return code
    end
    code = api .. "("
    if outputer.ID and extendFrontParam[outputer.ID] then
      code = code .. extendFrontParam[outputer.ID]
    end
    if outputer.messages and outputer.messages.args and outputer.messages.args[1] then
      local argcount = #outputer.messages.args
      for i = 1, argcount do
        code = code .. self:ArgumentToCode(outputer.messages.args[i])
        if i ~= argcount then
          code = code .. ","
        end
      end
    end
    code = code .. ")"
  end
  return code
end

function AIGenCodeManager:ArgumentToCode(arg)
  local code = ""
  if arg.innerOutputer then
    code = self:ActionToCode(arg.innerOutputer)
  elseif arg.ParamType and arg.ParamType == AIDefine.ParamType.Object then
    code = "GVMAIApi.Common:getObjWithKey(" .. arg.Value .. ")"
  else
    code = self:ValueToCode(arg.Value, arg.ValueType)
  end
  return code
end

function AIGenCodeManager:ValueToCode(Value, ValueType)
  local code = "nil"
  if Value == nil then
    return code
  end
  if ValueType == AIDefine.ValueType.Table then
    if "table" ~= type(Value) then
      return code
    end
    code = "{"
    for k, v in pairs(Value) do
      code = code .. k .. " = " .. v .. ", "
    end
    code = code .. "}"
  elseif ValueType == AIDefine.ValueType.String then
    code = "[=[" .. Value .. "]=]"
  elseif ValueType == AIDefine.ValueType.Boolean then
    code = tostring(Value)
  else
    code = Value
  end
  return code
end

function AIGenCodeManager:NodeChildrenToCode(node, tabcount)
  if not node.children or not node.children[1] then
    return ""
  end
  local prefix = self:PrefixTab(tabcount)
  local code = prefix .. "children = {" .. "\n"
  for i = 1, #node.children do
    local childcode = self:NodeToCode(node.children[i], tabcount + 1)
    if childcode and childcode ~= "" then
      code = code .. childcode .. ",\n"
    end
  end
  code = code .. prefix .. "},\n"
  return code
end

function AIGenCodeManager:CompositNodeToCode(node, tabcount)
  local code = self:NodeCommonToCode(node, tabcount)
  code = code .. self:NodeMessageToCode(node, tabcount)
  code = code .. self:NodeChildrenToCode(node, tabcount)
  return code
end

function AIGenCodeManager:DecoratorNodeToCode(node, tabcount)
  local code = self:NodeCommonToCode(node, tabcount)
  code = code .. self:NodeMessageToCode(node, tabcount)
  code = code .. self:NodeChildrenToCode(node, tabcount)
  return code
end

function AIGenCodeManager:TaskNodeToCode(node, tabcount)
  local code = ""
  if GetInst("AINodeInterface"):IsCppTaskNode(node.Type) then
    code = self:CppTaskNodeToCode(node, tabcount)
  else
    code = self:LuaTaskNodeToCode(node, tabcount)
  end
  return code
end

function AIGenCodeManager:CppTaskNodeToCode(node, tabcount)
  local code = self:NodeCommonToCode(node, tabcount)
  code = code .. self:NodeMessageToCode(node, tabcount)
  return code
end

function AIGenCodeManager:LuaTaskNodeToCode(node, tabcount)
  if not node.Script or node.Script == "" then
    print("LuaTaskNodeToCode Error Script!")
    return ""
  end
  local prefix = self:PrefixTab(tabcount)
  local code = self:NodeCommonToCode(node, tabcount)
  code = code .. prefix .. "param = {\n"
  code = code .. prefix .. "\t" .. "script = " .. "[=[" .. node.Script .. "]=]" .. ",\n"
  code = code .. self:NodeMessageToCode(node, tabcount + 1, "subparam")
  code = code .. prefix .. "},"
  return code
end

function AIGenCodeManager:PrefixTab(tabcount)
  if not tabcount or tabcount <= 0 then
    return ""
  end
  local prefixTab = ""
  for i = 1, tabcount do
    prefixTab = prefixTab .. "\t"
  end
  return prefixTab
end

function AIGenCodeManager:BlackBoardToCode(blackboard)
  if not (blackboard and blackboard.data) or not next(blackboard.data) then
    return self:GenCodeTitle(blackboard.owner.uin, blackboard.owner.uuid) .. "local bb = {}; return bb;"
  end
  local tuin = blackboard.owner.uin
  if blackboard.owner:GetClass() == AIDefine.ProjectClass.Official then
    tuin = AIDefine.ProjectClass.Official
  end
  local code = self:GenCodeTitle(tuin, blackboard.owner.uuid) .. "local bb = {\n"
  local prefixTab = "\t"
  for KeyVarType, List in pairs(blackboard.data) do
    if KeyVarType and List then
      for i = 1, #List do
        local Type = List[i].Type
        local ValueType = GetInst("AIBlockCfgMgr"):ParamIdToValyeType(Type) or AIDefine.ValueType.Number
        local datatype = AIDefine.VarDatacfg[Type] and AIDefine.VarDatacfg[Type].datatype or "BTLuaDataType_Number"
        code = code .. prefixTab .. "{\n"
        code = code .. prefixTab .. prefixTab .. "key = " .. "[=[" .. List[i].uuid .. "]=]" .. ",\n"
        code = code .. prefixTab .. prefixTab .. "type = " .. datatype .. ",\n"
        local value = "nil"
        if type(List[i].defaultval) == "table" and GetInst("AINodeInterface"):IsGroupVarType(Type) then
          value = "{"
          for j = 1, #List[i].defaultval do
            value = value .. self:ValueToCode(List[i].defaultval[j], ValueType) .. ", "
          end
          value = value .. "}"
        else
          value = self:ValueToCode(List[i].defaultval, ValueType)
        end
        code = code .. prefixTab .. prefixTab .. "value = " .. value .. ",\n"
        code = code .. prefixTab .. prefixTab .. "name = " .. "[=[" .. List[i].name .. "]=]" .. ",\n"
        code = code .. prefixTab .. "},\n"
      end
    end
  end
  code = code .. [[
};

]]
  code = code .. "return bb;"
  return code
end

function AIGenCodeManager:CustomArgumentToCode(arg)
  local code = "nil"
  local tmp = utils.split(arg.referId or arg.innerOutputer.referId, "_")
  if #tmp == 3 and tmp[1] == "msg" then
    local ix = 1
    local msginfo = GetInst("VCCustomMsgMgr"):GetMsgById(tmp[2])
    if msginfo and msginfo.argList then
      for i = 1, #msginfo.argList do
        local arginfo = msginfo.argList[i]
        if arginfo and arginfo.id == tmp[3] then
          ix = i
          break
        end
      end
    end
    code = " GVMAIApi.Common:BTGetMsgValById([=[" .. tmp[2] .. "]=]," .. ix .. ")"
  end
  return code
end

function AIGenCodeManager:CheckCodeUin(code, owid)
  if not WorldMgr then
    return ""
  end
  local _, ix2 = string.find(code, codedesc)
  owid = owid or WorldMgr:getWorldId()
  if _ and ix2 and owid then
    local str = string.sub(code, 1, ix2)
    str = string.gsub(str, "\r", "")
    local tm = utils.split(str, "\n")
    if tm and 3 < #tm then
      local version = string.sub(tm[1], string.find(tm[1], ":") + 1)
      local uin = string.sub(tm[2], string.find(tm[2], ":") + 1)
      if uin == AIDefine.ProjectClass.Official or tonumber(uin) == WorldMgr:getRealOwnerUin() then
        if version == self.m_codeversion then
          return code
        else
          local uuid = string.sub(tm[3], string.find(tm[3], ":") + 1)
          local filename = string.format("data/w%s/CustomAI/%s/btree.db", owid, uuid)
          local content = GetInst("AIFileManager"):ReadFile(filename)
          local projectcfg = json2table(content)
          local content = self:ProjectToCode(projectcfg)
          return content
        end
      end
    end
  end
  return ""
end
