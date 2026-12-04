if not SSDataClassBase then
  assert(false)
  return
end
if not SSDataClassNumber then
  assert(false)
  return
end
if not SSDataClassString then
  assert(false)
  return
end
if not SSDataClassBoolean then
  assert(false)
  return
end
if not SSDataClassBlockType then
  assert(false)
  return
end
if not SSDataClassItemType then
  assert(false)
  return
end
if not SSDataClassActorid then
  assert(false)
  return
end
if not SSDataClassPlayer then
  assert(false)
  return
end
if not SSDataClassPlayerGroup then
  assert(false)
  return
end
if not SSDataClassCreature then
  assert(false)
  return
end
if not SSDataClassCreatureGroup then
  assert(false)
  return
end
if not SSDataClassPos then
  assert(false)
  return
end
if not SSDataClassAreaIns then
  assert(false)
  return
end
if not SSDataClassTimer then
  assert(false)
  return
end
if not SSDataClassEffectType then
  assert(false)
  return
end
if not SSDataClassValueGroup then
  assert(false)
  return
end
_G.SSClassVar = {}
SSClassVar.__index = SSClassVar
SSClassVar.VARTYPE = {
  NUMBER = 3,
  STRING = 4,
  BOOLEAN = 5,
  BLOCKTYPE = 8,
  ITEMTYPE = 9,
  ACTORID = 11,
  PLAYER = 6,
  PLAYERGROUP = 7,
  CREATURE = 10,
  CREATUREGROUP = 12,
  POSITION = 1,
  AREAINS = 2,
  TIMER = 13,
  EFFECTTYPE = 14,
  SITEGROUP = 15,
  AREAGROUP = 16,
  NUMBERGROUP = 17,
  STRINGGROUP = 18,
  BOOLEANGROUP = 19,
  BLOCKTYPEGROUP = 20,
  ITEMTYPEGROUP = 21,
  CREATURETYPEGROUP = 22,
  TIMERGROUP = 23,
  EFFECTTYPEGROUP = 24,
  SORTDATA = 25,
  LISTDATA = 26
}
SSClassVar._vartypeAvailable = delegate(function()
  local varType = SSClassVar.VARTYPE
  local varTypeVal = {}
  for _, v in pairs(varType) do
    varTypeVal[v] = true
  end
  return varTypeVal
end)

function SSClassVar:CheckVarTypeAvailable(vartype)
  return vartype and self._vartypeAvailable[vartype]
end

SSClassVar._get_data_class_ = nil
SSClassVar._poolidx = nil
SSClassVar.vartype = nil
SSClassVar.data = nil

function SSClassVar:Init()
  SSClassVar._get_data_class_ = delegate(function()
    return {
      [SSClassVar.VARTYPE.NUMBER] = SSDataClassNumber:Class(),
      [SSClassVar.VARTYPE.STRING] = SSDataClassString:Class(),
      [SSClassVar.VARTYPE.BOOLEAN] = SSDataClassBoolean:Class(),
      [SSClassVar.VARTYPE.BLOCKTYPE] = SSDataClassBlockType:Class(),
      [SSClassVar.VARTYPE.ITEMTYPE] = SSDataClassItemType:Class(),
      [SSClassVar.VARTYPE.ACTORID] = SSDataClassActorid:Class(),
      [SSClassVar.VARTYPE.PLAYER] = SSDataClassPlayer:Class(),
      [SSClassVar.VARTYPE.PLAYERGROUP] = SSDataClassPlayerGroup:Class(),
      [SSClassVar.VARTYPE.CREATURE] = SSDataClassCreature:Class(),
      [SSClassVar.VARTYPE.CREATUREGROUP] = SSDataClassCreatureGroup:Class(),
      [SSClassVar.VARTYPE.POSITION] = SSDataClassPos:Class(),
      [SSClassVar.VARTYPE.AREAINS] = SSDataClassAreaIns:Class(),
      [SSClassVar.VARTYPE.TIMER] = SSDataClassTimer:Class(),
      [SSClassVar.VARTYPE.EFFECTTYPE] = SSDataClassEffectType:Class(),
      [SSClassVar.VARTYPE.SITEGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.AREAGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.NUMBERGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.STRINGGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.BOOLEANGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.BLOCKTYPEGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.ITEMTYPEGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.CREATURETYPEGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.TIMERGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.EFFECTTYPEGROUP] = SSDataClassValueGroup:Class(),
      [SSClassVar.VARTYPE.SORTDATA] = SSDataList:Class(),
      [SSClassVar.VARTYPE.LISTDATA] = SSDataList:Class()
    }
  end)
end

function SSClassVar:Instance(vartype, val, ssvarPool)
  if not ssvarPool then
    print("SS ERROR! SSClassVar instance failed!")
    return nil
  end
  if not vartype or not self:CheckVarTypeAvailable(vartype) then
    return nil
  end
  if val then
    local oldssvar = ssvarPool:GetUnique(vartype, val)
    if oldssvar then
      return oldssvar
    end
  end
  local data = self:_create_data(vartype, val)
  local ins = {}
  setmetatable(ins, self)
  ins.vartype = vartype
  ins.data = data
  ins.refcnt = 0
  ssvarPool:Push(ins)
  return ins
end

function SSClassVar:_create_data(vartype, val)
  local dataclass = self._get_data_class_[vartype]
  if not dataclass then
    print("SS ERROR! var, vartype overflow!", vartype)
    return nil
  end
  local data = val and dataclass:Instance(val, vartype)
  if val and not data then
    print("SS ERROR! var, data ins falied!", vartype, val)
    return nil
  end
  return data
end

function SSClassVar:Increment()
  self.refcnt = self.refcnt + 1
end

function SSClassVar:Decrement()
  self.refcnt = self.refcnt - 1
end

function SSClassVar:GetVartype()
  return self.vartype
end

function SSClassVar:GetValue()
  return self.data and self.data:GetValue()
end

function SSClassVar:GetValueDesc()
  if self.data then
    return self.data:GetValueDesc()
  end
end

function SSClassVar:GetValueDescByVal(vartype, val)
  local dataclass = self._get_data_class_[vartype]
  if dataclass then
    return dataclass:GetValueDesc(val, vartype)
  end
end

function SSClassVar:SyncData(val)
  if self.data then
    self.data:SyncData(val)
  end
end

function SSClassVar:Release(ssvarPool)
  if not ssvarPool then
    print("SS ERROR! SSClassVar release failed!")
    return nil
  end
  if self.refcnt ~= 0 then
    print("SS ERROR! var, release, refcnt is not zero!", self.refcnt)
  end
  self.refcnt = 0
  ssvarPool:Pop(self)
  self:_Release_Data()
end

function SSClassVar:_Release_Data()
  if self.data then
    self.data:Release()
    self.data = nil
  end
end

function SSClassVar:GetPoolIdx()
  return self._poolidx
end

function SSClassVar:MakeSaveData()
  local data = self:_fill_save_data()
  return {
    type = self:GetVartype(),
    val = data
  }
end

function SSClassVar:LoadData(savedata)
  local vartype = savedata.type
  local val = savedata.val
  if not vartype then
    print("SS ERROR! var, load data, data is error!", savedata)
  end
  local vardata = self:_fill_load_data(vartype, val)
  self.vartype = vartype
  self.data = vardata
  self.refcnt = 0
end

function SSClassVar:InstanceByLoadData(savedata)
  local ins = {}
  setmetatable(ins, self)
  ins:LoadData(savedata)
  return ins
end

function SSClassVar:_fill_save_data()
  if self.data then
    return self.data:FillSaveData()
  end
  return nil
end

function SSClassVar:_fill_load_data(vartype, val)
  local dataclass = vartype and self._get_data_class_[vartype]
  if not dataclass then
    print("SS ERROR! var, fill load data, vartype is invalid!", vartype)
    return nil
  end
  local vardata = val and dataclass:FillLoadData(val, vartype)
  if val and not vardata then
    print("SS ERROR! var, fill load data, vardata is nil!", val)
    return nil
  end
  return vardata
end
