if not class then
  return
end
class.define("TriggerCreatureGroup", {
  constructor = function(self)
  end,
  makeObjGroupEx = function(self)
    local ins = {}
    setmetatable(ins, {
      __index = function(t, key)
        local objmgr = GameVM.Trigger.Creature
        local objgroupins = GameVM.Trigger.CreatureGroupIns
        if not objmgr or not objgroupins then
          return nil
        end
        local func = objgroupins[key]
        if func then
          return function(t, ...)
            return func(objgroupins, ...)
          end
        end
        func = objmgr[key]
        if func then
          return function(t, groupid, ...)
            local arrobjs = objgroupins:getAllCreatures(groupid)
            if arrobjs then
              for _, objid in pairs(arrobjs) do
                func(objmgr, objid, ...)
              end
            end
          end
        end
      end
    })
    return ins
  end,
  createTempGroup = function(self, arr)
    arr = arr or {}
    local ret, cgroupid = GameVM.CreatureGroup:createGroupForTemp(arr)
    if ret == ErrorCode.OK then
      return cgroupid
    end
  end,
  addCreatureToGroup = function(self, cobjid, cgroupid)
    local ret = GameVM.CreatureGroup:addCreatureToGroup(cobjid, cgroupid)
    if ret == ErrorCode.OK then
      return true
    end
    return false
  end,
  removeCreatureFromGroup = function(self, cobjid, cgroupid)
    local ret = GameVM.CreatureGroup:removeCreatureFromGroup(cobjid, cgroupid)
    if ret == ErrorCode.OK then
      return true
    end
    return false
  end,
  clearCreatureGroup = function(self, cgroupid)
    local ret = GameVM.CreatureGroup:clearCreatureGroup(cgroupid)
    if ret == ErrorCode.OK then
      return true
    end
    return false
  end,
  execTriggerWithGroup = function(self, cgroupid, triggerid, toggle, data)
    local allCreatures = self:getAllCreatures(cgroupid)
    if allCreatures and 0 < #allCreatures then
      local newdata = data and copy_table(data) or {}
      newdata.curparams = newdata.curparams or {}
      for idx = 1, #allCreatures do
        local creatureid = allCreatures[idx]
        newdata.curparams.TriggerByCreature = creatureid
        GameVM.Trigger:exeTrigger(triggerid, toggle, newdata)
      end
    end
  end,
  getCreatureNum = function(self, cgroupid)
    local ret, num = GameVM.CreatureGroup:getCreatureNum(cgroupid)
    if ret == ErrorCode.OK then
      return num
    end
    return 0
  end,
  getCreatureIdx = function(self, cgroupid, cobjid)
    local ret, idx = GameVM.CreatureGroup:getCreatureIdx(cgroupid, cobjid)
    if ret == ErrorCode.OK then
      return idx
    end
    return nil
  end,
  getCreatureByIdx = function(self, cgroupid, index)
    local ret, cobjid = GameVM.CreatureGroup:getCreatureByIdx(cgroupid, index)
    if ret == ErrorCode.OK then
      return cobjid
    end
    return nil
  end,
  setCreatureByIdx = function(self, cgroupid, index, cobjid)
    local result = GameVM.CreatureGroup:setCreatureByIdx(cgroupid, index, cobjid)
    if result == ErrorCode.OK then
      return true
    end
    return false
  end,
  IsCreatureInGroup = function(self, cobjid, cgroupid)
    local ret = GameVM.CreatureGroup:isCreatureInGroup(cobjid, cgroupid)
    if ret == ErrorCode.OK then
      return true
    end
    return false
  end,
  getAllCreatures = function(self, cgroupid)
    local ret, creatures = GameVM.CreatureGroup:getAllCreatures(cgroupid)
    if ret == ErrorCode.OK then
      return creatures
    end
    return nil
  end,
  randomCreature = function(self, cgroupid)
    local ret, cobjid = GameVM.CreatureGroup:randomCreature(cgroupid)
    if ret == ErrorCode.OK then
      return cobjid
    end
    return nil
  end
}, class.Base)
class.define("TriggerCGroupVar", {
  constructor = function(self, cgroupid, no)
    self.cgroupid = cgroupid
    self.no = no
  end,
  NOCreature = {
    get = function(self)
      if self.cgroupid and self.no then
        return GameVM.Trigger.CreatureGroup:getCreatureByIdx(self.cgroupid, self.no)
      end
    end,
    set = function(self, val)
      if self.cgroupid and self.no then
        GameVM.Trigger.CreatureGroup:setCreatureByIdx(self.cgroupid, self.no, val)
      end
    end
  }
}, class.Base)
