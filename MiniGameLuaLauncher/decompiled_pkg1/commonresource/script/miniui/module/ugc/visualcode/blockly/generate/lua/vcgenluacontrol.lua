local VCGenLuaControl = Class("VCGenLuaControl")
local instance

function VCGenLuaControl:GetInst()
  if instance == nil then
    instance = ClassList.VCGenLuaControl.instance()
  end
  return instance
end

function VCGenLuaControl:Init()
end

function VCGenLuaControl:Register()
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "control_if")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "control_ifelse")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "control_repeat")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "repeat_exit")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "repeat_forever")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "repeat_until")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "control_keepwait")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "exe_trigger")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "loop_exe_trigger")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "wait_until")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "group_operate")
end

local CodeFuncStr = [[
	local function func_<nodeid>()
	<code>
		return <result>
	end
]]

function VCGenLuaControl:__findret(condstr)
  local b, e = string.find(condstr, "ret_[%d]*")
  if b and e and b ~= e then
    return string.sub(condstr, b, e)
  end
  return ""
end

function VCGenLuaControl:control_if(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local code = ""
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local conditions = ""
  if debug then
    local condition = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[1], tabCount + 1, debug)
    if condition and condition ~= "" then
      if condition == "nil" then
        condition = ""
      end
      local ret = self:__findret(condition)
      if ret == "" then
        ret = condition
        condition = ""
      end
      local tmpstr = prefix .. CodeFuncStr
      tmpstr = string.gsub(tmpstr, "<code>", condition, 1)
      tmpstr = string.gsub(tmpstr, "<result>", ret, 1)
      tmpstr = string.gsub(tmpstr, "<nodeid>", cfg.messages[1].args[1].id, 2)
      conditions = conditions .. tmpstr
      code = code .. [[

<conditions>
]] .. prefix .. "if func_<nodeid>() then\n"
      code = string.gsub(code, "<nodeid>", cfg.messages[1].args[1].id, 1)
    end
  else
    code = code .. prefix .. "if "
    code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[1], tabCount + 1, debug)
    code = code .. " then\n"
  end
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[2].args[1], tabCount + 1, debug)
  local sumcount = #cfg.messages
  if 4 <= sumcount then
    for i = 3, sumcount do
      if i % 2 == 1 then
        if i == sumcount - 1 then
          code = code .. "\n"
          code = code .. prefix .. "else\n"
        else
          code = code .. "\n"
          if debug then
            local condition = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[i].args[1], tabCount + 1, debug)
            if condition and condition ~= "" then
              if condition == "nil" then
                condition = ""
              end
              local ret = self:__findret(condition)
              if ret == "" then
                ret = condition
                condition = ""
              end
              local tmpstr = prefix .. CodeFuncStr
              tmpstr = string.gsub(tmpstr, "<code>", condition, 1)
              tmpstr = string.gsub(tmpstr, "<result>", ret, 1)
              tmpstr = string.gsub(tmpstr, "<nodeid>", cfg.messages[i].args[1].id, 2)
              conditions = conditions .. tmpstr
              code = code .. prefix .. "elseif func_<nodeid>() then\n"
              code = string.gsub(code, "<nodeid>", cfg.messages[i].args[1].id, 1)
            end
          else
            code = code .. prefix .. "elseif "
            code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[i].args[1], tabCount + 1, debug)
            code = code .. " then\n"
          end
        end
      else
        code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[i].args[1], tabCount + 1, debug)
      end
    end
  end
  code = code .. "\n" .. prefix .. "end"
  if cfg.nextBlock then
    code = code .. "\n"
  end
  if debug then
    code = string.gsub(code, "<conditions>", conditions, 1)
  end
  return code
end

function VCGenLuaControl:control_ifelse(cfg, tabCount, debug)
  return self:control_if(cfg, tabCount, debug)
end

function VCGenLuaControl:control_repeat(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local code = ""
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  code = code .. prefix .. "for i = 1, "
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[1], tabCount)
  code = code .. " do\n"
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[2].args[1], tabCount + 1, debug)
  code = code .. [[

	]] .. prefix .. "local ret = Trigger:wait(0)"
  code = code .. [[

	]] .. prefix .. "if ret == 1003 then return end"
  code = code .. "\n" .. prefix .. "end"
  if cfg.nextBlock then
    code = code .. "\n"
  end
  return code
end

function VCGenLuaControl:repeat_forever(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local code = ""
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  code = code .. prefix .. "while(true) do\n"
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[2].args[1], tabCount + 1, debug)
  code = code .. [[

	]] .. prefix .. "local ret = Trigger:wait(0)"
  code = code .. [[

	]] .. prefix .. "if ret == 1003 then return end"
  code = code .. "\n" .. prefix .. "end"
  if cfg.nextBlock then
    code = code .. "\n"
  end
  return code
end

function VCGenLuaControl:repeat_until(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local code = ""
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local condition = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[1], tabCount, debug)
  code = code .. prefix .. "repeat" .. "\n"
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[2].args[1], tabCount + 1)
  code = code .. [[

	]] .. prefix .. "local ret = Trigger:wait(0)"
  code = code .. [[

	]] .. prefix .. "if ret == 1003 then return end"
  if debug then
    if condition then
      code = code .. prefix .. CodeFuncStr
      if condition == "nil" then
        condition = ""
      end
      local ret = self:__findret(condition)
      if ret == "" then
        ret = condition
        condition = ""
      end
      code = string.gsub(code, "<code>", condition, 1)
      code = string.gsub(code, "<result>", ret, 1)
      code = string.gsub(code, "<nodeid>", cfg.id, 2)
    end
    code = code .. "\n" .. prefix .. "until(func_<nodeid>())"
    code = string.gsub(code, "<nodeid>", cfg.id, 2)
  else
    code = code .. "\n" .. prefix .. "until("
    code = code .. condition .. ")"
  end
  if cfg.nextBlock then
    code = code .. "\n"
  end
  return code
end

function VCGenLuaControl:control_keepwait(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local code = ""
  local funcname = cfg.actionName
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  code = code .. prefix .. "ret_1 = " .. funcname .. "(" .. A .. ")"
  if debug then
    code = code .. prefix .. "if logidx then"
    code = code .. prefix .. "\tTrigger.Debug:SetActionDebugInfo(logidx, {vcsid = param.vcsid,paramid = " .. cfg.ID .. ",cond = ret_1, v1 = " .. A .. "})"
    code = code .. prefix .. "end"
  end
  code = code .. "\n" .. prefix .. "if ret_1 == 1003 then return end\n"
  return code
end

function VCGenLuaControl:repeat_exit(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = prefix .. " do break end "
  return code
end

function VCGenLuaControl:wait_until(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = ""
  local condition = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[1], tabCount, debug)
  if debug then
    if condition == "nil" then
      condition = ""
    end
    local ret = self:__findret(condition)
    if ret == "" then
      ret = condition
      condition = ""
    end
    code = code .. prefix .. CodeFuncStr
    code = string.gsub(code, "<code>", condition, 1)
    code = string.gsub(code, "<result>", ret, 1)
    code = code .. "while(not (func_<nodeid>())) do\n"
    code = code .. [[

	]] .. prefix .. "local ret = Trigger:wait(0)"
    code = code .. [[

	]] .. prefix .. "if ret == 1003 then return end"
    code = code .. "\n" .. prefix .. "end\n"
    code = string.gsub(code, "<nodeid>", cfg.id, 2)
  else
    code = prefix
    code = code .. "while(not (" .. condition .. ")) do\n"
    code = code .. [[

	]] .. prefix .. "local ret = Trigger:wait(0)"
    code = code .. [[

	]] .. prefix .. "if ret == 1003 then return end"
    code = code .. "\n" .. prefix .. "end\n"
  end
  return code
end

function VCGenLuaControl:exe_trigger(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local funcname = cfg.actionName
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = prefix
  local triggerid = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[1], tabCount)
  local check = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[2], tabCount)
  local data = "{curparams = CurEventParam, param = param}"
  if debug then
    code = "\t v1 = " .. triggerid .. "\n"
    code = code .. "\t v2 = " .. check .. "\n"
    code = code .. "\t v3 = " .. data .. "\n"
    code = code .. "\t v4 = " .. funcname .. "(v1, v2, v3)\n"
    code = code .. "\tif logidx then\n"
    code = code .. "\tTrigger.Debug:setConditionDebugInfo(logidx, {vcsid = param.vcsid,cond = v4, v1 = v1, v2 = v2, v3 = v3 })\n"
    code = code .. "\tend\n"
  else
    code = code .. funcname .. "(" .. triggerid .. ", " .. check .. ", " .. data .. ")"
  end
  return code
end

function VCGenLuaControl:loop_exe_trigger(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local funcname = cfg.actionName
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = prefix
  local A = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[2], tabCount)
  local triggerid = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[3], tabCount)
  local data = "{curparams = CurEventParam, param = param}"
  if debug then
    code = "\t v1 = " .. A .. "\n"
    code = code .. "\t v2 = " .. B .. "\n"
    code = code .. "\t v3 = " .. triggerid .. "\n"
    code = code .. "\t v4 = " .. funcname .. "(v1, v2, v3, " .. data .. ")\n"
    code = code .. "\tif logidx then\n"
    code = code .. "\tTrigger.Debug:setConditionDebugInfo(logidx, {vcsid = param.vcsid,cond = v4, v1 = v1, v2 = v2, v3 = v3 })\n"
    code = code .. "\tend\n"
    return code
  else
    local code = code .. funcname .. "(" .. A .. ", " .. B .. ", " .. triggerid .. ", " .. data .. ")"
    return code
  end
end

function VCGenLuaControl:group_operate(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = prefix
  local A = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[2], tabCount)
  local C = GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[3], tabCount)
  if B == "" or C == "" then
    return ""
  end
  local parname = "group_" .. cfg.messages[1].args[1].id
  if debug then
    code = code .. prefix .. "local " .. parname .. " = Trigger.Group:getAllObjs(" .. A .. ")\n"
    code = code .. prefix .. "\tfor " .. C .. ", " .. B .. " in pairs(" .. parname .. ") do\n"
    code = code .. prefix .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[2].args[1], tabCount + 1, debug)
    code = code .. prefix .. [[

	]] .. prefix .. "local ret = Trigger:wait(0)"
    code = code .. prefix .. [[

	]] .. prefix .. "if ret == 1003 then return end\n"
    code = code .. prefix .. "\tend\n"
  else
    code = code .. prefix .. "local " .. parname .. " = Trigger.Group:getAllObjs(" .. A .. ")\n"
    code = code .. prefix .. "\tfor " .. C .. ", " .. B .. " in pairs(" .. parname .. ") do\n"
    code = code .. prefix .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[2].args[1], tabCount + 1, debug)
    code = code .. prefix .. [[

	]] .. prefix .. "local ret = Trigger:wait(0)"
    code = code .. prefix .. [[

	]] .. prefix .. "if ret == 1003 then return end\n"
    code = code .. prefix .. "\tend\n"
  end
  return code
end
