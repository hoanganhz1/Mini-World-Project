local VCGenLuaLogic = Class("VCGenLuaLogic")
local instance

function VCGenLuaLogic:GetInst()
  if instance == nil then
    instance = ClassList.VCGenLuaLogic.instance()
  end
  return instance
end

function VCGenLuaLogic:Init()
  self.exeObject = {
    [17] = true,
    [29] = true,
    [30] = true,
    [43] = true
  }
end

function VCGenLuaLogic:Register()
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_compare")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_and")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_or")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_xor")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_negate")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_anyvalue")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_param13check")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_param12check")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_param1check")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_param34check")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_returnparam")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_exeObject")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_assignment")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "logic_return")
end

local reportstr3 = [[
	if logidx then
		Trigger.Debug:setConditionDebugInfo(logidx, {vcsid = param.vcsid,paramid = <cfgID>,cond = ret_1, v1 = v1, v2 = v2, v3 = v3 })
	end]]
local reportstr2 = [[
	if logidx then
		Trigger.Debug:setConditionDebugInfo(logidx, {vcsid = param.vcsid,paramid = <cfgID>,cond = ret_1, v1 = v1, v2 = v2 })
	end]]
local reportstr1 = [[
	if logidx then
		Trigger.Debug:setConditionDebugInfo(logidx, {vcsid = param.vcsid,paramid = <cfgID>,cond = ret_1, v1 = v1})
	end]]

function VCGenLuaLogic:logic_compare(cfg, tabCount, debug)
  if not cfg then
    return "false"
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local operate = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
  if A == "nil" or B == "nil" then
    return "false"
  end
  if operate == ">" then
    code = "Trigger.VCMathLogic:compareGreater(" .. A .. "," .. B .. ")"
  elseif operate == "<" then
    code = "Trigger.VCMathLogic:compareLess(" .. A .. "," .. B .. ")"
  elseif operate == "==" then
    code = "Trigger.VCMathLogic:equal(" .. A .. "," .. B .. ")"
  elseif operate == ">=" then
    code = "Trigger.VCMathLogic:compareGreaterEqual(" .. A .. "," .. B .. ")"
  elseif operate == "<=" then
    code = "Trigger.VCMathLogic:compareLessEqual(" .. A .. "," .. B .. ")"
  elseif operate == "~=" then
    code = "Trigger.VCMathLogic:notEqual(" .. A .. "," .. B .. ")"
  end
  if debug then
    local tmpcode = "\t\tv1 = " .. A .. "\n"
    tmpcode = tmpcode .. "\t\tv2 = [=[" .. operate .. "]=]\n"
    tmpcode = tmpcode .. "\t\tv3 = " .. B .. "\n"
    tmpcode = tmpcode .. "\t\tret_1 = " .. code .. "\n"
    tmpcode = tmpcode .. reportstr3
    tmpcode = string.gsub(tmpcode, "<cfgID>", cfg.ID, 1)
    return tmpcode
  elseif code == "" then
    code = "(" .. A .. " " .. operate .. " " .. B .. ")"
  end
  return code
end

function VCGenLuaLogic:logic_and(cfg, tabCount, debug)
  if not cfg then
    return "false"
  end
  local code = ""
  if cfg.messages then
    local paramsStr = ""
    for i = 1, #cfg.messages do
      if cfg.messages[i] and cfg.messages[i].args then
        for j = 1, #cfg.messages[i].args do
          local value = GetInst("VCGenerateCode"):input_value(cfg.messages[i].args[j], tabCount)
          if i == 1 and j == 1 then
            paramsStr = value
          else
            paramsStr = paramsStr .. " and " .. value
          end
        end
      end
    end
    code = code .. "(" .. paramsStr .. ")"
  end
  return code
end

function VCGenLuaLogic:logic_or(cfg, tabCount, debug)
  if not cfg then
    return "false"
  end
  local code = ""
  if cfg.messages[1] and cfg.messages[1].args then
    local paramsStr = ""
    for i = 1, #cfg.messages[1].args do
      local value = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[i], tabCount)
      if i == 1 then
        paramsStr = value
      else
        paramsStr = paramsStr .. " or " .. value
      end
    end
    code = code .. "(" .. paramsStr .. ")"
  end
  return code
end

function VCGenLuaLogic:logic_xor(cfg, tabCount)
  if not cfg then
    return "false"
  end
  local code = ""
  return code
end

function VCGenLuaLogic:logic_negate(cfg, tabCount, debug)
  if not cfg then
    return "false"
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  if debug then
    local tmpcode = "\t\tv1 = " .. A .. "\n"
    tmpcode = tmpcode .. "\t\tret_1 = ( not v1)\n"
    tmpcode = tmpcode .. reportstr1
    tmpcode = string.gsub(tmpcode, "<cfgID>", cfg.ID, 1)
    return tmpcode
  else
    code = code .. "(" .. "not " .. A .. ")"
  end
  return code
end

function VCGenLuaLogic:logic_anyvalue(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  local arg = cfg.messages[1].args[1]
  local A = GetInst("VCGenerateCode"):input_value(arg, tabCount)
  local valuetype = arg.check
  code = code .. "{val = " .. A .. " , stype = " .. valuetype .. " }"
  return code
end

function VCGenLuaLogic:logic_param13check(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local funcname = cfg.actionName
  if not funcname or funcname == "" then
    return "nil"
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local C = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
  if debug then
    local tmpcode = "\t\tv1 = " .. funcname .. "(" .. A .. ", " .. C .. ")\n"
    tmpcode = tmpcode .. "\t\tv2 = [=[" .. B .. "]=]\n"
    tmpcode = tmpcode .. "\t\tv3 = true\n"
    tmpcode = tmpcode .. "\t\tret_1 = " .. "( v1 " .. B .. " v3 )\n"
    tmpcode = tmpcode .. "\t\tif logidx then\n"
    tmpcode = tmpcode .. "\t\t\tTrigger.Debug:setConditionDebugInfo(logidx, {vcsid = param.vcsid,paramid = <cfgID>,cond = ret_1, v1 = " .. A .. ", v2 = v2, v3 = " .. C .. " })\n"
    tmpcode = tmpcode .. "\t\tend\n"
    tmpcode = string.gsub(tmpcode, "<cfgID>", cfg.ID, 1)
    return tmpcode
  else
    code = funcname .. "(" .. A .. ", " .. C .. ") " .. B .. " true"
  end
  return code
end

function VCGenLuaLogic:logic_param12check(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local funcname = cfg.actionName
  if not funcname or funcname == "" then
    return "nil"
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local C = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
  if debug then
    local tmpcode = "\t\t v1 = " .. funcname .. "(" .. A .. ", " .. B .. ")\n"
    tmpcode = tmpcode .. "\t\t v2 = [=[==]=]\n"
    tmpcode = tmpcode .. "\t\t v3 = " .. C .. "\n"
    tmpcode = tmpcode .. "\t\t ret_1 = ( v1 ==  v3 )\n"
    tmpcode = tmpcode .. reportstr3
    tmpcode = string.gsub(tmpcode, "<cfgID>", cfg.ID, 1)
    return tmpcode
  else
    code = funcname .. "(" .. A .. ", " .. B .. ") == " .. C
  end
  return code
end

function VCGenLuaLogic:logic_param1check(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local funcname = cfg.actionName
  if not funcname or funcname == "" then
    return "nil"
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local C = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
  if debug then
    local tmpcode = "\t\t v1 = " .. funcname .. "(" .. A .. ")\n"
    tmpcode = tmpcode .. "\t\t v2 = [=[" .. B .. "]=]\n"
    tmpcode = tmpcode .. "\t\t v3 = " .. C .. "\n"
    tmpcode = tmpcode .. "\t\t ret_1 = ( v1 " .. B .. " v3 )\n"
    tmpcode = tmpcode .. reportstr3
    tmpcode = string.gsub(tmpcode, "<cfgID>", cfg.ID, 1)
    return tmpcode
  else
    code = funcname .. "(" .. A .. ") " .. B .. C
  end
  return code
end

function VCGenLuaLogic:logic_param34check(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local funcname = cfg.actionName
  if not funcname or funcname == "" then
    return "nil"
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local C = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
  local D = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[4], tabCount)
  if debug then
    local tmpcode = "\t\t v1 = " .. funcname .. "(" .. C .. ", " .. D .. ")\n"
    tmpcode = tmpcode .. "\t\t v2 = [=[" .. B .. "]=]\n"
    tmpcode = tmpcode .. "\t\t v3 = " .. A .. "\n"
    tmpcode = tmpcode .. "\t\t ret_1 = ( v1 " .. B .. " v3 )\n"
    tmpcode = tmpcode .. "\t\tif logidx then\n"
    tmpcode = tmpcode .. "\t\t\tTrigger.Debug:setConditionDebugInfo(logidx, {vcsid = param.vcsid,paramid = <cfgID>,cond = ret_1, v1 = " .. A .. ", v2 = v2, v3 = " .. C .. ",v4 = " .. D .. " })\n"
    tmpcode = tmpcode .. "\t\tend\n"
    tmpcode = string.gsub(tmpcode, "<cfgID>", cfg.ID, 1)
    return tmpcode
  else
    code = funcname .. "(" .. C .. ", " .. D .. ") " .. B .. A
  end
  return code
end

function VCGenLuaLogic:logic_returnparam(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  return code
end

function VCGenLuaLogic:logic_assignment(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  if A == "nil" then
    return code
  end
  if cfg.output == nil and debug then
    code = code .. prefix .. " v1 = " .. A .. "\n"
    code = code .. prefix .. " v2 = " .. B .. "\n"
    code = code .. prefix .. "if logidx then\n"
    code = code .. prefix .. "\tTrigger.Debug:SetActionDebugInfo(logidx, {vcsid = param.vcsid,paramid = " .. cfg.ID .. ",cond = true, v1 = v1, v2 = v2 })\n"
    code = code .. prefix .. "end\n"
    code = code .. prefix .. A .. " = " .. B
  else
    code = prefix .. A .. " = " .. B
  end
  return code
end

function VCGenLuaLogic:logic_return(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local code = ""
  if debug then
    local value = 1
    if cfg.messages[1].args[1].enumid then
      value = cfg.messages[1].args[1].enumid
      value = value - math.floor(value / 10000) * 10000
    end
    code = code .. prefix .. "if logidx then\n"
    code = code .. prefix .. "\tTrigger.Debug:SetActionDebugInfo(logidx, {vcsid = param.vcsid,paramid = " .. cfg.ID .. ",cond = true,v1 = <nodeid>})\n"
    code = code .. prefix .. "end\n"
    code = code .. prefix .. "if true then " .. A .. " end"
    code = string.gsub(code, "<nodeid>", value, 1)
  else
    code = prefix .. "if true then " .. A .. " end"
  end
  return code
end

local SpcListenAction = {
  [3170001] = {},
  [3170002] = {},
  [3170003] = {},
  [3170004] = {},
  [3170009] = {},
  [3170010] = {},
  [3170011] = {},
  [3170012] = {}
}

function VCGenLuaLogic:logic_exeObject(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local funcname = cfg.actionName
  if not funcname or funcname == "" then
    return ""
  end
  local code = ""
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local filters = {}
  filters[VCFieldType.LabelBoolean] = 1
  filters[VCFieldType.LabelValue] = 1
  local params = GetInst("VCGenerateCode"):GetBlockParams(cfg.messages, filters)
  local exeObjidx = 0
  local arg = {}
  local argNum = #params
  local listenstr = ""
  for i = 1, argNum do
    local param = params[i]
    if param.check and self.exeObject[param.check] then
      exeObjidx = i
      table.insert(arg, "_exeObjid_")
    else
      local tmstr = GetInst("VCGenerateCode"):input_value(param, tabCount)
      if cfg.ID and SpcListenAction[cfg.ID] then
        local b = string.find(tmstr, "<_listenfuncs_")
        if b and b == 1 then
          local rstr = string.reverse(tmstr)
          local e = string.find(rstr, ">")
          if e then
            e = string.len(tmstr) - e + 1
            local str = string.sub(tmstr, b + 1, e - 1)
            listenstr = listenstr .. str
            tmstr = string.sub(tmstr, e + 1)
          end
        end
      end
      table.insert(arg, tmstr)
    end
  end
  if listenstr ~= "" then
    code = prefix .. code .. listenstr
  end
  if exeObjidx == 0 then
    code = prefix .. code .. "_exeObjid_ = nil\n"
  else
    local objid = GetInst("VCGenerateCode"):input_value(params[exeObjidx], 0)
    if objid and objid == "" then
      objid = "nil"
    end
    code = prefix .. code .. "_exeObjid_ = " .. objid .. "\n"
  end
  if debug then
    local tparam = ""
    local reportStr = ""
    for i = 1, #arg do
      code = code .. "\t v" .. i .. " = " .. arg[i] .. "\n"
      if i == 1 then
        tparam = tparam .. "v" .. i
      else
        tparam = tparam .. ", v" .. i
      end
      reportStr = reportStr .. "v" .. i .. " = " .. "v" .. i .. ","
    end
    if listenstr ~= "" then
      code = code .. "\tret_1 ,ret_2 = " .. funcname .. "(" .. tparam .. ")\n"
      code = code .. "\tif ret_1 == ErrorCode.OK then\n"
      code = code .. "\t\tTrigger.ListenPram:AddGraphicsListenParam(ret_2,_listenfuncs_,CurEventParam)\n"
      code = code .. "\tend\n"
      code = code .. "\tif logidx then\n"
      code = code .. "\t\tTrigger.Debug:SetActionDebugInfo(logidx, {vcsid = param.vcsid,paramid = " .. (cfg.ID or cfg.id) .. ",cond = ret_1," .. reportStr .. " })\n"
      code = code .. "\tend\n"
    else
      code = code .. prefix .. funcname .. "(" .. tparam .. ")\n"
      code = code .. "\tif logidx then\n"
      code = code .. "\t\tTrigger.Debug:SetActionDebugInfo(logidx, {vcsid = param.vcsid,paramid = " .. (cfg.ID or cfg.id) .. ",cond = ret_1," .. reportStr .. " })\n"
      code = code .. "\tend\n"
    end
  else
    local tparam = ""
    for i = 1, #arg do
      if i == 1 then
        tparam = tparam .. arg[i]
      else
        tparam = tparam .. ", " .. arg[i]
      end
    end
    if listenstr ~= "" then
      code = code .. "\tret_1 ,ret_2 = " .. funcname .. "(" .. tparam .. ")\n"
      code = code .. "\tif ret_1 == ErrorCode.OK then\n"
      code = code .. "\t\tTrigger.ListenPram:AddGraphicsListenParam(ret_2,_listenfuncs_,CurEventParam)\n"
      code = code .. "\tend\n"
    else
      code = code .. prefix .. funcname .. "(" .. tparam .. ")\n"
    end
  end
  code = code .. prefix .. "_exeObjid_ = nil\n"
  return code
end
