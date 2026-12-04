if not SSClassVar then
  assert(false)
  return
end
if not SSClassResource then
  assert(false)
  return
end
_G.SSVarClassPool = SSClassResource:Class()
SSVarClassPool.__index = SSVarClassPool
SSVarClassPool._version = "1.0"
SSVarClassPool.maxid = nil
SSVarClassPool.buffer = nil
SSVarClassPool.unique = nil

function SSVarClassPool:Instance()
  local ins = SSClassResource.Instance(self, "varpool.data")
  return ins
end

function SSVarClassPool:InitData()
  self.maxid = 0
  self.buffer = {}
  self.unique = {
    [SSClassVar.VARTYPE.BLOCKTYPE] = {},
    [SSClassVar.VARTYPE.ITEMTYPE] = {},
    [SSClassVar.VARTYPE.ACTORID] = {},
    [SSClassVar.VARTYPE.PLAYER] = {},
    [SSClassVar.VARTYPE.PLAYERGROUP] = {},
    [SSClassVar.VARTYPE.CREATURE] = {},
    [SSClassVar.VARTYPE.CREATUREGROUP] = {},
    [SSClassVar.VARTYPE.AREAINS] = {},
    [SSClassVar.VARTYPE.TIMER] = {},
    [SSClassVar.VARTYPE.EFFECTTYPE] = {},
    [SSClassVar.VARTYPE.SITEGROUP] = {},
    [SSClassVar.VARTYPE.AREAGROUP] = {},
    [SSClassVar.VARTYPE.NUMBERGROUP] = {},
    [SSClassVar.VARTYPE.STRINGGROUP] = {},
    [SSClassVar.VARTYPE.BOOLEANGROUP] = {},
    [SSClassVar.VARTYPE.BLOCKTYPEGROUP] = {},
    [SSClassVar.VARTYPE.ITEMTYPEGROUP] = {},
    [SSClassVar.VARTYPE.CREATURETYPEGROUP] = {},
    [SSClassVar.VARTYPE.TIMERGROUP] = {},
    [SSClassVar.VARTYPE.EFFECTTYPEGROUP] = {}
  }
end

function SSVarClassPool:Clean()
  for _, ssvar in pairs(self.buffer) do
    ssvar:_Release_Data()
  end
  SSClassResource.Clean(self)
end

function SSVarClassPool:NewVar(vartype, val)
  return SSClassVar:Instance(vartype, val, self)
end

function SSVarClassPool:GetUnique(vartype, val)
  if not val then
    return nil
  end
  local dataclass = SSClassVar._get_data_class_[vartype]
  if not dataclass or not dataclass:CheckValAvailable(val) then
    return nil
  end
  local vars = self.unique[vartype]
  if vars then
    local ssvar = vars[val]
    return ssvar
  end
  return nil
end

function SSVarClassPool:Push(ssvar, poolidx)
  if not poolidx then
    poolidx = self.maxid + 1
    while self.buffer[poolidx] do
      poolidx = poolidx + 1
    end
    self.maxid = poolidx
  end
  if self.buffer[poolidx] then
    print("SS ERROR! var pool, push, poolidx is always exist!", poolidx)
    self.buffer[poolidx]:Release(self)
  end
  ssvar._poolidx = poolidx
  self.buffer[poolidx] = ssvar
  self:SyncUniquePush(poolidx)
  self:SetAutoSave()
end

function SSVarClassPool:Pop(ssvar)
  local poolidx = ssvar._poolidx
  self:SyncUniquePop(poolidx)
  self.buffer[poolidx] = nil
  ssvar._poolidx = 0
  self:SetAutoSave()
end

function SSVarClassPool:SyncUniquePush(poolidx)
  local ssvar = self.buffer[poolidx]
  if not ssvar then
    print("SS ERROR!, var pool, sync unique push, poolidx error!", poolidx)
    return
  end
  local val = ssvar:GetValue()
  if not val then
    return
  end
  local vartype = ssvar:GetVartype()
  local vars = self.unique[vartype]
  if vars then
    vars[val] = ssvar
  end
end

function SSVarClassPool:SyncUniquePop(poolidx)
  local ssvar = self.buffer[poolidx]
  if not ssvar then
    print("SS ERROR!, var pool, sync unique pop, poolidx error!", poolidx)
    return
  end
  local val = ssvar:GetValue()
  if not val then
    return
  end
  local vartype = ssvar:GetVartype()
  local vars = self.unique[vartype]
  if vars then
    vars[val] = nil
  end
end

function SSVarClassPool:GetSSVar(poolidx)
  if not poolidx then
    print("SS ERROR!, var pool, get var, poolidx is nil!")
  end
  return poolidx and self.buffer[poolidx]
end

function SSVarClassPool:CleanRefcntZero()
  local k, v = next(self.buffer)
  while k do
    local curk, curv = k, v
    k, v = next(self.buffer, k)
    if curv.refcnt <= 0 then
      curv:Release(self)
    end
  end
end

function SSVarClassPool:Save(owid)
  self:CleanRefcntZero()
  local buffer = {
    version = SSVarClassPool._version,
    datas = {},
    maxid = self.maxid
  }
  for poolidx, ssvar in pairs(self.buffer) do
    buffer.datas[poolidx] = ssvar:MakeSaveData()
  end
  return self:SaveData(owid, buffer)
end

function SSVarClassPool:Load(owid, reset)
  if reset then
    return true
  end
  local buffer = self:LoadData(owid)
  if not buffer then
    return true
  end
  local ret = false
  local version = buffer.version
  local datas = buffer.datas
  local maxid = buffer.maxid
  if version and datas and maxid and version == SSVarClassPool._version then
    self.maxid = maxid
    for poolidx, data in pairs(datas) do
      local ins = SSClassVar:InstanceByLoadData(data)
      ins._poolidx = poolidx
      self:Push(ins, poolidx)
    end
    ret = true
  end
  if ret and SSMainManager.isDevelopmentMode then
    print("SSVarPool Load OK")
    print("buffer = " .. data_to_string(self.buffer))
    print("unique = " .. data_to_string(self.unique))
  end
  if not ret then
    print("SS ERROR!, var pool, load failed!")
  end
  return ret
end

function SSVarClassPool:Tick()
  self:CleanRefcntZero()
end
