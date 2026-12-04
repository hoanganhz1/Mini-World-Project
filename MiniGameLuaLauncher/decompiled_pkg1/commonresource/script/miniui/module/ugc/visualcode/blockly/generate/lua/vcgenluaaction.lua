local VCGenLuaAction = Class("VCGenLuaAction")
local instance

function VCGenLuaAction:GetInst()
  if instance == nil then
    instance = ClassList.VCGenLuaAction.instance()
  end
  return instance
end

function VCGenLuaAction:Init()
  self.m_SpcListenAction = {
    [150001] = {
      [1] = true,
      [2] = true,
      [3] = true
    },
    [150003] = {
      [1] = true,
      [2] = true
    },
    [3170001] = {},
    [3170002] = {},
    [3170003] = {},
    [3170004] = {},
    [3170009] = {},
    [3170010] = {},
    [3170011] = {},
    [3170012] = {}
  }
end

function VCGenLuaAction:Register()
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "test_action_SetDayTime")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenCommonActionCode")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenCommonCallCode")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenCustomFunctionDef")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenFunctionArgRefer")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GetOriginPosition")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "StatementReturn")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenScriptCode")
end

function VCGenLuaAction:test_action_SetDayTime(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = prefix
  local time = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  code = code .. "World:SetDayTime(" .. time .. ");"
  return code
end

function VCGenLuaAction:GetOriginPosition(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  code = code .. "GetOriginPos()"
  return code
end

function VCGenLuaAction:GenCommonActionCode(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = prefix .. self:GenCommonCallCode(cfg, tabCount, debug)
  return code
end

function VCGenLuaAction:GetActionName(cfg)
  local actionName = ""
  if cfg.name == VCBlockName.FunctionReturn then
    actionName = GetInst("VCFunctionMgr"):ConstructCustomFuncName(cfg.referId)
  else
    actionName = cfg.actionName or cfg.type
  end
  return actionName
end

function VCGenLuaAction:GetListenParamCfg(id)
  if not id then
    return
  end
  return self.m_SpcListenAction[id]
end

function VCGenLuaAction:ExtendParam(paramid, argument)
  local extendParam = {
    [3020001] = 1,
    [3020002] = 2,
    [3060004] = 1,
    [3080004] = 1,
    [3160001] = 1,
    [3160003] = 1,
    [3160004] = 1,
    [3160005] = 1,
    [3210007] = 1,
    [3210008] = 1,
    [3210009] = 1,
    [3210012] = 1,
    [3010005] = 1,
    [3010006] = 1,
    [60011] = 3,
    [80012] = 3
  }
  if extendParam[paramid] then
    local params = {
      {
        "{curparams = CurEventParam, param = param}"
      },
      {
        "{curparams = CurEventParam, param = param}",
        "_ins_id_"
      },
      {
        "CurEventParam"
      }
    }
    local exparam = params[extendParam[paramid]]
    if exparam then
      for s = 1, #exparam do
        table.insert(argument, exparam[s])
      end
    end
  end
  local extendParam = {
    [10039] = "'local'",
    [10040] = "'local'",
    [10044] = "'server'",
    [10046] = "'server'",
    [2040019] = "param.toobjid"
  }
  if extendParam[paramid] then
    local param = extendParam[paramid]
    table.insert(argument, 1, param)
  end
end

function VCGenLuaAction:GenCommonCallCode(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local code = ""
  local argument = {}
  local funcname = self:GetActionName(cfg)
  if not funcname or funcname == "" then
    print("GenCommonCallCode:Warning:invalid actionname")
    return ""
  end
  if cfg.messages then
    for i = 1, #cfg.messages do
      local args = cfg.messages[i].args
      if args then
        for j = 1, #args do
          if args[j].type ~= VCFieldType.Label then
            if args[j].type == VCInputType.InputVec3 then
              local vector3 = GetInst("VCGenerateCode"):input_vec3(args[j], tabCount)
              table.insert(argument, "{x=" .. vector3[1] .. ", y=" .. vector3[2] .. ", z=" .. vector3[3] .. "}")
            elseif args[j].type == VCInputType.InputBoolean then
              table.insert(argument, GetInst("VCGenerateCode"):input_boolean(args[j], tabCount))
            elseif args[j].type == VCInputType.InputDropDown then
              table.insert(argument, GetInst("VCGenerateCode"):input_dropdown(args[j], tabCount))
            elseif args[j].type == VCFieldType.DropDown then
              table.insert(argument, GetInst("VCGenerateCode"):field_dropdown(args[j], tabCount))
            else
              table.insert(argument, GetInst("VCGenerateCode"):input_value(args[j], tabCount))
            end
          end
        end
      end
    end
  end
  self:ExtendParam(cfg.ID, argument)
  local listenstr = ""
  local listens = self:GetListenParamCfg(cfg.ID)
  if listens and next(listens) then
    listenstr = "_listenfuncs_ = {}\n"
    if cfg.messages then
      for i = 1, #cfg.messages do
        local args = cfg.messages[i].args
        if args then
          for j = 1, #args do
            if listens[j] and args[j].innerBlock and next(args[j].innerBlock) and argument[j] then
              listenstr = listenstr .. "\tlocal function lfunc_<nodeid>_" .. j .. "()\n"
              listenstr = listenstr .. "\t\treturn " .. argument[j] .. "\n"
              listenstr = listenstr .. "\tend\n"
              listenstr = listenstr .. "\ttable.insert(_listenfuncs_, lfunc_<nodeid>_" .. j .. ")\n"
              listenstr = string.gsub(listenstr, "<nodeid>", cfg.id, 2)
              argument[j] = "lfunc_<nodeid>_" .. j .. "()"
              argument[j] = string.gsub(argument[j], "<nodeid>", cfg.id, 1)
            end
          end
        end
      end
    end
  end
  if debug then
    local params = ""
    local reportStr = ""
    local needlister = false
    for i = 1, #argument do
      local tmstr = argument[i]
      if listens and not next(listens) then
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
      if listenstr ~= "" then
        code = code .. listenstr .. "\n"
        listenstr = ""
        needlister = true
      end
      code = code .. "\t v" .. i .. " = " .. tmstr .. "\n"
      if i == 1 then
        params = params .. "v" .. i
      else
        params = params .. ", v" .. i
      end
      reportStr = reportStr .. "v" .. i .. " = " .. "v" .. i .. ","
    end
    if needlister then
      code = code .. "\tret_1,ret_2 = " .. funcname .. "(" .. params .. ")\n"
      code = code .. "\tif ret_1 == ErrorCode.OK then\n"
      code = code .. "\t\tTrigger.ListenPram:AddGraphicsListenParam(ret_2,_listenfuncs_,CurEventParam)\n"
      code = code .. "\tend\n"
      code = code .. "\tif logidx then\n"
      code = code .. "\t\tTrigger.Debug:SetActionDebugInfo(logidx, {vcsid = param.vcsid,paramid = " .. (cfg.ID or cfg.id) .. ",cond = ret_1," .. reportStr .. " })\n"
      code = code .. "\tend\n"
    else
      local funid = cfg.ID or 0
      if GetInst("VCBlockMgr"):IsFuncCallStatement(cfg) then
        funid = "[=[" .. cfg.referId .. "]=]"
        local extendargs = "param,logidx,CurEventParam"
        if params ~= "" then
          extendargs = extendargs .. ","
        end
        code = code .. "\tif " .. funcname .. " then\n"
        code = code .. "\t\tret_1 = " .. funcname .. "(" .. extendargs .. params .. ")\n"
        code = code .. "\t\tif logidx then\n"
        code = code .. "\t\t\tTrigger.Debug:SetActionDebugInfo(logidx, {vcsid = param.vcsid,paramid = " .. funid .. " ,cond = ret_1," .. reportStr .. " })\n"
        code = code .. "\t\tend\n"
        code = code .. "\tend\n"
      else
        code = code .. "\tret_1 = " .. funcname .. "(" .. params .. ")\n"
        code = code .. "\tif logidx then\n"
        code = code .. "\t\tTrigger.Debug:SetActionDebugInfo(logidx, {vcsid = param.vcsid,paramid = " .. funid .. " ,cond = ret_1," .. reportStr .. " })\n"
        code = code .. "\tend\n"
      end
    end
  else
    local params = ""
    for i = 1, #argument do
      local tmstr = argument[i]
      if listens and not next(listens) then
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
      if i == 1 then
        params = params .. tmstr
      else
        params = params .. ", " .. tmstr
      end
    end
    local iend = false
    if listenstr ~= "" and string.find(listenstr, "function") then
      if not cfg.output or cfg.output == 0 then
        iend = true
        code = code .. listenstr
      else
        code = code .. "<" .. listenstr .. ">"
      end
    end
    if not iend then
      if GetInst("VCBlockMgr"):IsFuncCallStatement(cfg) then
        local extendargs = "param,logidx,CurEventParam"
        if params ~= "" then
          extendargs = extendargs .. ","
        end
        code = code .. "if " .. funcname .. " then " .. funcname .. "(" .. extendargs .. params .. ") end"
      else
        code = code .. funcname .. "(" .. params .. ")"
      end
    else
      code = code .. "\tret_1 ,ret_2 = " .. funcname .. "(" .. params .. ")\n"
      code = code .. "\tif ret_1 == ErrorCode.OK then\n"
      code = code .. "\t\tTrigger.ListenPram:AddGraphicsListenParam(ret_2,_listenfuncs_,CurEventParam)\n"
      code = code .. "\tend\n"
    end
  end
  return code
end

function VCGenLuaAction:GenCustomFunctionDef(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  if not cfg.switch then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = prefix
  local args = cfg.messages[1].args
  local funcname = GetInst("VCFunctionMgr"):ConstructCustomFuncName(cfg.id)
  local argument = ""
  local paramIndex = 0
  local blockname = args[1].value or "func"
  for i = 2, #args do
    local type = args[i].type
    if type == VCFieldType.LabelValue or type == VCFieldType.LabelBoolean then
      paramIndex = paramIndex + 1
      if paramIndex ~= 1 then
        argument = argument .. ", "
      end
      local argname = GetInst("VCFunctionMgr"):ConstructFunctionArgName(args[i].id)
      argument = argument .. argname
    end
  end
  local extendargs = "param,logidx,CurEventParam"
  if argument ~= "" then
    extendargs = extendargs .. ","
  end
  code = code .. "function " .. funcname .. "(" .. extendargs .. argument .. ")\n"
  code = code .. "\tlocal v1,v2,v3,v4,v5,v6 = nil,nil,nil,nil,nil,nil\n"
  code = code .. "\tlocal ret_1,ret_2,_exeObjid_,_listenfuncs_= nil,nil,nil,{}\n"
  if debug then
    code = code .. "\tif logidx then\n"
    code = code .. "\t\tTrigger.Debug:SetCustomFuncDebugInfo(logidx, {vcsid = param.vcsid,customid = [=[" .. cfg.id .. "]=] ,args = {" .. argument .. "}})\n"
    code = code .. "\tend\n"
  end
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.nextBlock, tabCount + 1, debug)
  code = code .. "\n"
  code = code .. prefix .. "end"
  return code
end

function VCGenLuaAction:GenFunctionArgRefer(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  local argname = GetInst("VCFunctionMgr"):ConstructFunctionArgName(cfg.referId)
  code = code .. argname
  return code
end

function VCGenLuaAction:StatementReturn(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = prefix .. "return "
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.messages[1].args[1], tabCount + 1)
  return code
end

function VCGenLuaAction:GenScriptCode(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local code = ""
  local argument = {}
  if cfg.messages then
    for i = 1, #cfg.messages do
      local args = cfg.messages[i].args
      if args then
        for j = 1, #args do
          if args[j].type == VCInputType.InputDropDown then
            table.insert(argument, GetInst("VCGenerateCode"):input_dropdown(args[j], tabCount))
          end
        end
      end
    end
  end
  local params = ""
  for i = 1, #argument do
    local tmstr = argument[i]
    if i == 1 then
      params = params .. tmstr
    else
      params = params .. ", " .. tmstr
    end
  end
  code = params
  return code
end
