local BTGetValueManage = ClassEx("BTGetValueManage")
local instance

function BTGetValueManage:GetInst()
  if instance == nil then
    instance = ClassList.BTGetValueManage.instance()
  end
  return instance
end

function BTGetValueManage:Init()
  self.IdToFun = {}
  self.funid = {}
end

function BTGetValueManage:Regfun(treeID, fun)
  if not self.IdToFun[treeID] then
    self.IdToFun[treeID] = {}
  end
  if not self.funid[treeID] then
    self.funid[treeID] = 1
  else
    self.funid[treeID] = self.funid[treeID] + 1
  end
  self.IdToFun[treeID][self.funid[treeID]] = fun
  return self.funid[treeID]
end

function BTGetValueManage:GetFun(treeID, funid)
  if self.IdToFun[treeID] and self.IdToFun[treeID][funid] then
    return self.IdToFun[treeID][funid]
  end
  return nil
end

function BTGetValueManage:DealReesul(valtype, result)
  local function valfun(val)
    return val
  end
  
  local function objfun(val)
    if type(val) == "table" and val.actor then
      return val
    end
    local result = {actor = val}
    return result
  end
  
  local function itemfun(val)
    if type(val) == "table" and val.itemid then
      return val
    end
    local result = {itemid = val}
    return result
  end
  
  local function playerfun(val)
    if type(val) == "table" and val.uin then
      return val
    end
    local result = {uin = val}
    return result
  end
  
  local function areafun(val)
    if type(val) == "table" and val.areaid then
      return val
    end
    local result = {areaid = val}
    return result
  end
  
  local function actortypefun(val)
    if type(val) == "table" and val.actorid then
      return val
    end
    local result = {actorid = val}
    return result
  end
  
  local function blocktypefun(val)
    if type(val) == "table" and val.blockid then
      return val
    end
    local result = {blockid = val}
    return result
  end
  
  local function itemtypefun(val)
    if type(val) == "table" and val.itemid then
      return val
    end
    local result = {itemid = val}
    return result
  end
  
  local function effecttypefun(val)
    if type(val) == "table" and val.effectid then
      return val
    end
    local result = {effectid = val}
    return result
  end
  
  local function timerfun(val)
    if type(val) == "table" and val.timerid then
      return val
    end
    local result = {timerid = val}
    return result
  end
  
  local typetofun = {
    [AIDefine.ValueType.String] = valfun,
    [AIDefine.ValueType.Number] = valfun,
    [AIDefine.ValueType.Boolean] = valfun,
    [AIDefine.ValueType.Vector3] = valfun,
    [AIDefine.ValueType.Object] = objfun,
    [AIDefine.ValueType.Item] = itemfun,
    [AIDefine.ValueType.Player] = playerfun,
    [AIDefine.ValueType.Area] = areafun,
    [AIDefine.ValueType.ActorType] = actortypefun,
    [AIDefine.ValueType.BlockType] = blocktypefun,
    [AIDefine.ValueType.ItemType] = itemtypefun,
    [AIDefine.ValueType.EffectType] = effecttypefun,
    [AIDefine.ValueType.Timer] = timerfun
  }
  if typetofun[valtype] then
    return typetofun[valtype](result)
  else
    return result
  end
end

function BTGetValueManage:ReleaseFun(treeID)
  self.IdToFun[treeID] = nil
end
