local VCGenLuaVariable = Class("VCGenLuaVariable")
local instance

function VCGenLuaVariable:GetInst()
  if instance == nil then
    instance = ClassList.VCGenLuaVariable.instance()
  end
  return instance
end

function VCGenLuaVariable:Init()
end

function VCGenLuaVariable:Register()
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenVarDefine")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenVarRefer")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_groupValue")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_valueGroupNo")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_privateValue")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_valueLib")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_groupValueLib")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_playerPos")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_dropItemPos")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_playerAttr")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_teamAttr")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_creatureAttr")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_playerGroupNo")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "var_creatureGroupNo")
end

function VCGenLuaVariable:GenVarDefine(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local code = prefix
  local varName = GetInst("VCVariableMgr"):ConstructVariableName(cfg.id)
  if cfg.name == VCBlockName.LocalVar then
    code = code .. "local "
  end
  code = code .. varName
  return code
end

function VCGenLuaVariable:GenVarRefer(cfg, tabCount)
  if not cfg then
    return ""
  end
  return cfg.value or ""
end

function VCGenLuaVariable:GetVarTab(cfg, tabCount)
  local code
  if not cfg then
    return code
  end
  if cfg.name == VCBlockName.GlobalVar then
    code = {
      param = cfg.value,
      name = cfg.name
    }
  elseif cfg.name == VCBlockName.LocalVar then
    local param1 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
    local param2 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
    code = {
      param = {},
      name = cfg.name
    }
    table.insert(code.param, param1)
    if param2 then
      table.insert(code.param, param2)
    end
  else
    code = GetInst("VCGenerateCode"):BlockCfgToCode(cfg, tabCount)
  end
  return code
end

function VCGenLuaVariable:var_groupValue(cfg, tabCount)
  if not cfg then
    return ""
  end
  local arg = cfg.messages[1].args[1] or {}
  local param1 = self:GetVarTab(arg.innerBlock or arg, tabCount)
  if type(param1) ~= "table" then
    local cfgID
    if arg.innerBlock then
      cfgID = arg.innerBlock.ID
    else
      cfgID = arg.paramid
    end
    if cfgID and (cfgID == ScriptSupportTrigger.varFactorID or TriggerFactorToMethod[cfgID]) and param1 then
      param1 = "{" .. param1 .. "}"
    end
    return param1 or ""
  end
  local code = ""
  if param1.name == VCBlockName.GlobalVar then
    return "{" .. param1.param .. "}"
  elseif param1.name == VCBlockName.LocalVar then
    local v1 = param1.param[1]
    local v2 = param1.param[2]
    if v1 and v2 then
      return "{" .. v2 .. ", " .. v1 .. "}"
    end
  end
  return code
end

function VCGenLuaVariable:var_valueGroupNo(cfg, tabCount)
  if not cfg then
    return ""
  end
  local arg = cfg.messages[1].args[1] or {}
  local param1 = self:GetVarTab(arg.innerBlock or arg)
  local param2 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local code = ""
  if param1.name == VCBlockName.GlobalVar then
    local pgroupid = param1.param
    local no = param2
    if not pgroupid or not no then
      return code
    end
    code = "class.TriggerValueGroupVar.new(" .. pgroupid .. ", " .. no .. ").NO"
  elseif param1.name == VCBlockName.LocalVar then
    local v1 = param1.param[1]
    local v2 = param1.param[2]
    local no = param2
    if not (v1 and v2) or not no then
      return code
    end
    code = "class.TriggerValuePrivateGroupVar.new(" .. v1 .. ", " .. v2 .. ", " .. no .. ").NO"
  end
  return code
end

function VCGenLuaVariable:var_privateValue(cfg, tabCount)
  if not cfg then
    return ""
  end
  return cfg.value
end

function VCGenLuaVariable:var_valueLib(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  if cfg.name == VCBlockName.GlobalVar then
    code = "class.TriggerVarLibVar2.new(" .. cfg.value .. ").Data"
  elseif cfg.name == VCBlockName.LocalVar then
    local param1 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
    local param2 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
    if not param1 or not param2 then
      return ""
    end
    code = "class.TriggerVarLibVar2.new(" .. param2 .. ", " .. param1 .. ").PrivateData"
  end
  return code
end

function VCGenLuaVariable:var_groupValueLib(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  if cfg.name == VCBlockName.GlobalVar then
    code = "class.TriggerVarLibVar2.new(" .. cfg.value .. ").Data"
  elseif cfg.name == VCBlockName.LocalVar then
    local param1 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
    local param2 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
    if not param1 or not param2 then
      return ""
    end
    code = "class.TriggerValuePrivateGroupVar.new(" .. param1 .. ", " .. param2 .. ").libID"
  end
  return code
end

function VCGenLuaVariable:var_playerPos(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local param = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local code = prefix .. "class.TriggerPlayerVar.new(" .. param .. ").Position"
  return code
end

function VCGenLuaVariable:var_dropItemPos(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local param = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local code = prefix .. "class.TriggerItemVar.new(" .. param .. ").Position"
  return code
end

function VCGenLuaVariable:var_playerAttr(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local param1 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local param2 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local code = prefix .. "class.TriggerPlayerVar.new(" .. param1 .. ", " .. param2 .. ").AttrData"
  return code
end

function VCGenLuaVariable:var_teamAttr(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local param1 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local param2 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local code = prefix .. "class.TriggerTeamVar.new(" .. param1 .. ", " .. param2 .. ").AttrData"
  return code
end

function VCGenLuaVariable:var_creatureAttr(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local param1 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local param2 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local code = prefix .. "class.TriggerCreatureVar.new(" .. param1 .. ", " .. param2 .. ").AttrData"
  return code
end

function VCGenLuaVariable:var_playerGroupNo(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local param1 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local param2 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local code = prefix .. "class.TriggerPGroupVar.new(" .. param1 .. ", " .. param2 .. ").NOPlayer"
  return code
end

function VCGenLuaVariable:var_creatureGroupNo(cfg, tabCount)
  if not cfg then
    return ""
  end
  local prefix = GetInst("VCGenerateCode"):PrefixTab(tabCount)
  local param1 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local param2 = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local code = prefix .. "class.TriggerCGroupVar.new(" .. param1 .. ", " .. param2 .. ").NOCreature"
  return code
end
