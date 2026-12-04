local BTService = ClassEx("BTService")

function BTService:Init()
  local ss_list = {
    Actor = "SSActor",
    Area = "Area",
    Buff = "SSBuff",
    Block = "Block",
    Item = "Item",
    Game = "Game",
    Mob = "Mob",
    Buff = "SSBuff",
    World = "World",
    Player = "Player",
    Backpack = "Backpack",
    ObjectLib = "ObjectLib",
    MiniTimer = "SSMiniTimer2",
    ValueGroup = "SSValueGroup",
    VarLib2 = "SSSVariableLib2"
  }
  self.ssobjs = {}
  for key, service in pairs(ss_list) do
    self.ssobjs[key] = class[service].new()
  end
  self.enumValues = {}
end

function BTService:Release()
  for key, __ in pairs(self.ssobjs) do
    self.ssobjs[key] = nil
  end
end

function BTService:GetSSObj(ssname)
  if not ssname then
    return nil
  end
  return self.ssobjs[ssname]
end

function BTService:GetEnumValue(enumId)
  if not enumId then
    return
  end
  local enumStr = VisualCodeApiProxy:GetEnumInfo(enumId)
  if not enumStr then
    return
  end
  local enumValue = self.enumValues[enumStr]
  if enumValue == nil then
    local l = utils.split(enumStr, ".")
    if l then
      enumValue = _G[l[1]][l[2]]
    end
    self.enumValues[enumStr] = enumValue
  end
  return enumValue
end

function BTService:GetBoolVal(boolVal)
  if type(boolVal) == "boolean" then
    return boolVal
  elseif type(boolVal) == "string" then
    if boolVal == "==" or boolVal == "true" then
      return true
    elseif boolVal == "~=" or boolVal == "false" then
      return false
    end
  end
  return nil
end

function BTService:ChangeObjAttr(targetObj, attrType, attrValue, changetType)
  local ret = ErrorCode.FAILED
  if not targetObj then
    return ret
  end
  if not attrType or not changetType then
    return ret
  end
  local ss_obj = self:GetSSObj(targetObj.objType)
  if not ss_obj then
    return ret
  end
  
  local function getAttrType(attrType_)
    if type(attrType_) ~= "string" then
      return
    end
    local attr = utils.split(attrType_, ".")
    if attr then
      return _G[attr[1]][attr[2]]
    end
  end
  
  local newAttrType = getAttrType(attrType)
  if not newAttrType then
    return ret
  end
  if changetType == "3" then
    ret = ss_obj:setAtt(targetObj.actor, attrValue, newAttrType)
  else
    local ret_, cur_attr = ss_obj:getAtt(targetObj.actor, newAttrType)
    if ret_ == ErrorCode.OK then
      if changetType == "1" then
        attrValue = cur_attr + attrValue
      elseif changetType == "2" then
        attrValue = cur_attr - attrValue
      end
      ret = ss_obj:setAtt(targetObj.actor, attrValue, newAttrType)
    end
  end
  return ret
end

function BTService:GetFactorType(enumType)
  local str = enumType
  if type(enumType) == "number" then
    if enumType < 50000 then
      return enumType
    end
    str = VisualCodeApiProxy.VCFactorToEnum[enumType]
  end
  if not str then
    return
  end
  local l = utils.split(str, ".")
  if l then
    return _G[l[1]][l[2]]
  end
end

function BTService:getBuffData(buff)
  local typebuff = type(buff)
  if typebuff == "number" then
    local buffid = math.floor(buff / 1000)
    local bufflv = buff % 1000
    return buffid, bufflv
  elseif typebuff == "table" then
    local buffid = tonumber(buff.id)
    local bufflv = tonumber(buff.lvl) or 1
    if buffid then
      return buffid, bufflv
    end
  end
end

function BTService:getAttackDef(fileName)
  if not self.ComboAttackDefs then
    self.ComboAttackDefs = {}
  end
  if self.ComboAttackDefs[fileName] then
    return self.ComboAttackDefs[fileName]
  end
  if type(fileName) == "string" and fileName ~= "" then
    local jsonStr = AIFunctionMgr:loadFileToStr(string.format("json/AttackCfg/%s.json", fileName))
    if type(jsonStr) == "string" and jsonStr ~= "" then
      local luaTable = json2table(jsonStr)
      if type(luaTable) == "table" and next(luaTable) then
        self.ComboAttackDefs[fileName] = luaTable
        return luaTable
      end
    end
  end
end

function BTService:mathAdd(v1, v2)
  if v1 == nil or v2 == nil then
    return nil
  end
  return v1 + v2
end

function BTService:mathSub(v1, v2)
  if v1 == nil or v2 == nil then
    return nil
  end
  return v1 - v2
end

function BTService:mathMultiply(v1, v2)
  if v1 == nil or v2 == nil then
    return nil
  end
  return v1 * v2
end

function BTService:mathDivide(v1, v2)
  if v1 == nil or v2 == nil or v2 == 0 then
    return nil
  end
  return v1 / v2
end

function BTService:dotShort(num, dot)
  if type(num) == "number" then
    dot = dot or 1
    local fmt = "%." .. dot .. "f"
    local str_num = string.format(fmt, num)
    return tonumber(str_num)
  end
end

local resulttypetokey = {
  [AIDefine.ValueType.Item] = "itemid",
  [AIDefine.ValueType.Player] = "uin",
  [AIDefine.ValueType.Area] = "areaid",
  [AIDefine.ValueType.ActorType] = "actorid",
  [AIDefine.ValueType.BlockType] = "blockid",
  [AIDefine.ValueType.ItemType] = "itemid",
  [AIDefine.ValueType.EffectType] = "effectid",
  [AIDefine.ValueType.Timer] = "timerid"
}

function btget_result(valtype, result)
  if type(result) ~= "table" then
    return result
  end
  if valtype == AIDefine.ValueType.Object then
    local data = result.actor or result.objid or result.uin or result
    return data
  end
  local valkey = resulttypetokey[valtype]
  if valkey and result[valkey] then
    return result[valkey]
  end
  return result
end

local function paramValfun(controller, cparam)
  local enumValue = VisualCodeApiProxy:GetEnumInfo(cparam.val)
  if enumValue ~= nil then
    return enumValue
  end
  return cparam.val
end

local function paramEumfun(controller, cparam)
  local enumValue = VisualCodeApiProxy:GetEnumInfo(cparam.val)
  return enumValue
end

local function parameGetValueFun(controller, cparam)
  local result = cparam.func({controller = controller})
  result = btget_result(cparam.valtype, result)
  return result
end

local function parameSetValueFun(controller, cparam)
  return cparam
end

local paramsTypesFun = {
  [AIDefine.BtreeParamType.Val] = paramValfun,
  [AIDefine.BtreeParamType.Enum] = paramEumfun,
  [AIDefine.BtreeParamType.GetValueFun] = parameGetValueFun,
  [AIDefine.BtreeParamType.SetValueFun] = parameSetValueFun
}

local function get_param_value(controller, cparam)
  if type(cparam) ~= "table" then
    if type(cparam) == "string" then
      return controller.bb.get(cparam)
    end
    return cparam
  end
  local fun = paramsTypesFun[cparam.paramtype]
  if fun then
    return fun(controller, cparam)
  end
end

local function valGetVale(controller, subparam, ckeys)
  local param = subparam[ckeys]
  return get_param_value(controller, param)
end

local function TableGetVale(controller, subparam, ckeys)
  ckeys = ckeys or {}
  local result = {}
  if not next(ckeys) then
    for ii = 1, #subparam do
      table.insert(ckeys, ii)
    end
  end
  for index, ckey in ipairs(ckeys) do
    local param = subparam[ckey]
    local value = get_param_value(controller, param)
    table.insert(result, value)
  end
  return unpack(result)
end

local getfuntable = {
  number = valGetVale,
  string = valGetVale,
  table = TableGetVale,
  ["nil"] = TableGetVale
}

function btget_subparam(controller, ckeys)
  local ktype = type(ckeys)
  local subparam = controller.subparam
  local fun = getfuntable[ktype]
  if fun then
    return fun(controller, subparam, ckeys)
  end
end

function get_AI_OBJTYPE(objtype)
  local ai_objtype = GameActorTypeToObjType[objtype]
  if ai_objtype == nil then
    ai_objtype = 0
  end
  return ai_objtype
end

function btget_path_range()
  return BLOCK_SIZE * 70
end

function btget_MovPos_Threshold()
  return 1
end

function btget_Pos_Dist(x1, y1, z1, x2, y2, z2)
  local vx = x2 - x1
  local vz = z2 - z1
  local vy = y2 - y1
  local dist = math.sqrt(vx * vx + vz * vz + vy * vy)
  return dist
end
