if not SSDataClassBase then
  assert(false)
  return
end
if not SSDataClassObjGroup then
  assert(false)
  return
end
_G.SSDataClassValueGroup = SSDataClassObjGroup:Class()
SSDataClassValueGroup.__index = SSDataClassValueGroup

function SSDataClassValueGroup:GetMgrObjGroup()
  return SSMgrValueGroup
end

function SSDataClassValueGroup:GetObjDesc(objid)
  return nil
end

function SSDataClassValueGroup:GetValueDesc(val, vartype)
  val = val or self.value
  vartype = vartype or self.vartype
  if val then
    local desc = ""
    local maxshowcount = 5
    local content = ""
    local Value = {}
    local groupdata = self:GetMgrObjGroup() and self:GetMgrObjGroup():GetData(val)
    if groupdata then
      Value = groupdata
    else
      Value = val or {}
    end
    local icount = 0
    for k, v in pairs(Value) do
      icount = icount + 1
      if icount <= 5 then
        if type(v) == "table" then
          content = content and content .. "[" .. k .. "]" or ""
          if type(v.val) == "table" then
            content = content .. self:GetItemName(v.val, vartype)
          else
            content = content .. self:GetItemName(v.val, vartype)
          end
        else
          content = content and content .. "[" .. k .. "]" or ""
          content = content .. self:GetItemName(v, vartype)
        end
        content = content and content .. "," or ""
      else
        content = content .. "..."
        break
      end
    end
    if content then
      desc = desc .. "#ce96415{" .. content .. "}#n"
    else
      desc = nil
    end
    return desc
  end
end

function SSDataClassValueGroup:GetItemName(value, itemtype)
  if itemtype == SSClassVar.VARTYPE.NUMBERGROUP or itemtype == SSClassVar.VARTYPE.STRINGGROUP or itemtype == SSClassVar.VARTYPE.TIMERGROUP then
    return value and tostring(value) or "nil"
  elseif itemtype == SSClassVar.VARTYPE.SITEGROUP then
    return value and "x=" .. value.x .. " y=" .. value.y .. " z=" .. value.z or "nil"
  elseif itemtype == SSClassVar.VARTYPE.AREAGROUP then
    return value and tostring(value.id) or "nil"
  elseif itemtype == SSClassVar.VARTYPE.BOOLEANGROUP then
    if value == nil then
      return "nil"
    end
    return value and "true" or "false"
  elseif itemtype == SSClassVar.VARTYPE.BLOCKTYPEGROUP or itemtype == SSClassVar.VARTYPE.ITEMTYPEGROUP then
    local def
    value = tonumber(value)
    if value then
      def = DefMgr:getItemDef(value)
    end
    return def and tostring(value) .. "(" .. def.Name .. ")" or "nil"
  elseif itemtype == SSClassVar.VARTYPE.CREATURETYPEGROUP then
    local def
    value = tonumber(value)
    if value then
      def = DefMgr:getMonsterDef(value)
    end
    return def and tostring(value) .. "(" .. def.Name .. ")" or "nil"
  elseif itemtype == SSClassVar.VARTYPE.EFFECTTYPEGROUP then
    local def
    value = tonumber(value)
    if value then
      def = DefMgr:getParticleDef(value)
    end
    return def and tostring(value) .. "(" .. def.Name .. ")" or "nil"
  end
  return "nil"
end
