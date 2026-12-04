if not class then
  return
end
return class.define("ApiBuff", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  isCustomBuff = function(self, buffid)
    return self.Mini.buff.isCustomBuff(buffid)
  end,
  getBuffData = function(self, buff)
    local typebuff = type(buff)
    if typebuff == "number" then
      local buffid = math.floor(buff / 1000)
      local bufflv = buff % 1000
      return ErrorCode.OK, buffid, bufflv
    elseif typebuff == "table" then
      local buffid = tonumber(buff.id)
      local bufflv = tonumber(buff.lvl) or 1
      if buffid then
        return ErrorCode.OK, buffid, bufflv
      end
    end
    return ErrorCode.FAILED
  end,
  getBuffCfg = function(self, buff)
    local ret, buffid, bufflv = self:getBuffData(buff)
    if ret ~= ErrorCode.OK then
      return ret
    end
    if self:isCustomBuff(buffid) == ErrorCode.OK then
      return ErrorCode.OK, buffid
    else
      return ErrorCode.OK, buffid * 1000 + bufflv
    end
  end,
  transfomPluginOrigin2Current = function(self, buffid, bufflv)
    bufflv = bufflv or 1
    return TransfomPluginOrigin2Current(__modpacketid__, buffid, bufflv)
  end,
  transfomPluginCurrent2Origin = function(self, buffid, bufflv)
    bufflv = bufflv or 1
    return TransfomStatusCurrent2Origin(__modpacketid__, buffid, bufflv)
  end,
  addBuff = function(self, objid, buffid, bufflv, customticks)
    local ok, buffid, bufflv = self:transfomPluginOrigin2Current(buffid, bufflv)
    return self.Mini.buff.addBuff(objid, buffid, bufflv, customticks)
  end,
  removeBuff = function(self, objid, buffid)
    local ok, buffid = self:transfomPluginOrigin2Current(buffid)
    if buffid and type(buffid) == "number" then
      return self.Mini.buff.removeBuff(objid, buffid)
    end
    return ErrorCode.FAILED
  end,
  clearAllBuff = function(self, objid)
    return self.Mini.buff.clearAllBuff(objid)
  end,
  clearAllBadBuff = function(self, objid)
    return self.Mini.buff.clearAllBadBuff(objid)
  end,
  hasBuff = function(self, objid, buffid, bufflv)
    local ok, buffid, bufflv = self:transfomPluginOrigin2Current(buffid, bufflv)
    return self.Mini.buff.hasBuff(objid, buffid, bufflv)
  end,
  getBuffList = function(self, objid)
    local ret, num, arr = self.Mini.buff.getBuffList(objid)
    if ret ~= ErrorCode.OK then
      return ret
    end
    for key, buffid in ipairs(arr) do
      local ok, buffid_origin = self:transfomPluginCurrent2Origin(buffid)
      arr[key] = buffid_origin
    end
    return ErrorCode.OK, num, arr
  end,
  getBuffNumByBuffid = function(self, objid, buffid)
    local ok, buffid = self:transfomPluginOrigin2Current(buffid)
    return self.Mini.buff.getBuffNumByBuffid(objid, buffid)
  end,
  getBuffIndex = function(self, objid, buffid)
    local ok, buffid = self:transfomPluginOrigin2Current(buffid)
    return self.Mini.buff.getBuffIndex(objid, buffid)
  end,
  getBuffLeftTick = function(self, objid, buffid)
    local ok, buffid = self:transfomPluginOrigin2Current(buffid)
    return self.Mini.buff.getBuffLeftTick(objid, buffid)
  end,
  getBuffLeftTime = function(self, objid, buffid)
    local ok1, buffid = self:transfomPluginOrigin2Current(buffid)
    local ok, ticks = self:getBuffLeftTick(objid, buffid)
    if ok == ErrorCode.OK then
      local seconds = ticks / 20
      return ok, seconds
    end
    return ok
  end,
  getBuffName = function(self, objid, buffid)
    local ok, buffid = self:transfomPluginOrigin2Current(buffid)
    return self.Mini.buff.getBuffName(objid, buffid)
  end,
  GetBuffDefName = function(self, buffid)
    local ok, buffid = self:transfomPluginOrigin2Current(buffid)
    local ret, reid = self:getBuffCfg(buffid)
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED, ""
    end
    return self.Mini.buff.GetBuffDefName(reid)
  end,
  GetBuffDefDesc = function(self, buffid)
    local ok, buffid = self:transfomPluginOrigin2Current(buffid)
    local ret, reid = self:getBuffCfg(buffid)
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED, ""
    end
    return self.Mini.buff.GetBuffDefDesc(reid)
  end
}, class.Base)
