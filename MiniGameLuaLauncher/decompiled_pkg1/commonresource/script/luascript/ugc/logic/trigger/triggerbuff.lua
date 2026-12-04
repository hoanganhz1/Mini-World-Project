if not class then
  return
end
class.define("TriggerBuff", {
  addBuff = function(self, objid, buff, forever, seconds)
    local ok, buffid, bufflvl = GameVM.Buff:getBuffData(buff)
    if ok ~= ErrorCode.OK then
      return false
    end
    seconds = tonumber(seconds) or -1
    if forever then
      seconds = 0
    elseif 0 < seconds then
      seconds = seconds * 20
    end
    return GameVM.Buff:addBuff(objid, buffid, bufflvl, seconds) == ErrorCode.OK
  end,
  removeBuff = function(self, objid, buff)
    local ok, buffid, bufflvl = GameVM.Buff:getBuffData(buff)
    if ok ~= ErrorCode.OK then
      return false
    end
    return GameVM.Buff:removeBuff(objid, buffid) == ErrorCode.OK
  end,
  hasBuff = function(self, objid, buff)
    local ok, buffid, bufflvl = GameVM.Buff:getBuffData(buff)
    if ok ~= ErrorCode.OK then
      return false
    end
    return GameVM.Buff:hasBuff(objid, buffid, bufflvl) == ErrorCode.OK
  end,
  compareBuff = function(self, buff1, buff2)
    local ok, buffid1, bufflvl1 = GameVM.Buff:getBuffData(buff1)
    if ok ~= ErrorCode.OK then
      return false
    end
    local ok, buffid2, bufflvl2 = GameVM.Buff:getBuffData(buff2)
    if ok ~= ErrorCode.OK then
      return false
    end
    return buffid1 == buffid2 and bufflvl1 == bufflvl2
  end,
  replaceBuff = function(self, objid, buffsrc, buffdst, forever, seconds)
    local ok, buffidsrc, bufflvldsrc = GameVM.Buff:getBuffData(buffsrc)
    if ok ~= ErrorCode.OK then
      return false
    end
    local ok, buffiddst, bufflvldst = GameVM.Buff:getBuffData(buffdst)
    if ok ~= ErrorCode.OK then
      return false
    end
    if buffidsrc == buffiddst and bufflvldsrc == bufflvldst then
      return true
    end
    local ok = GameVM.Buff:hasBuff(objid, buffidsrc, bufflvldsrc)
    if ok ~= ErrorCode.OK then
      return false
    end
    local ok, num = GameVM.Buff:getBuffNumByBuffid(objid, buffidsrc)
    if ok ~= ErrorCode.OK or num == 0 then
      return false
    end
    if GameVM.Buff:removeBuff(objid, buffidsrc) ~= ErrorCode.OK then
      return false
    end
    seconds = tonumber(seconds) or -1
    if forever then
      seconds = 0
    elseif 0 < seconds then
      seconds = seconds * 20
    end
    for i = 1, num do
      if GameVM.Buff:addBuff(objid, buffiddst, bufflvldst, seconds) ~= ErrorCode.OK then
        return false
      end
    end
    return true
  end,
  GetBuffDefName = function(self, buffid)
    local ret, name = GameVM.Buff:GetBuffDefName(buffid)
    if ret == ErrorCode.OK then
      return name
    end
    return ""
  end,
  GetBuffDefDesc = function(self, buffid)
    local ret, desc = GameVM.Buff:GetBuffDefDesc(buffid)
    if ret == ErrorCode.OK then
      return desc
    end
    return ""
  end,
  clearAllBuff = function(self, objid)
    return GameVM.Buff:clearAllBuff(objid)
  end,
  clearAllBadBuff = function(self, objid)
    return GameVM.Buff:clearAllBadBuff(objid)
  end,
  getBuffLeftTime = function(self, objid, buffid)
    local ok, buffid, bufflvl = GameVM.Buff:getBuffData(buffid)
    if ok ~= ErrorCode.OK then
      return false
    end
    local ret, sec = GameVM.Buff:getBuffLeftTime(objid, buffid)
    if ret == ErrorCode.OK then
      return sec or 0
    end
    return 0
  end
}, class.Base)
