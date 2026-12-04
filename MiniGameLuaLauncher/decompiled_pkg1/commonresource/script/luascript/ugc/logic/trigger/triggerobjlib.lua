if not class then
  return
end
return class.define("TriggerObjLib", {
  getObjWithKey = function(self, uuid)
    local ret, val = GameVM.ObjectLib:getAreaData(uuid)
    if ret == ErrorCode.OK then
      return val
    end
    local ret, val = GameVM.ObjectLib:getPositionData(uuid)
    if ret == ErrorCode.OK then
      return val
    end
    local ret, val = GameVM.ObjectLib:getLivingData(uuid)
    if ret == ErrorCode.OK then
      return val
    end
    if math.floor(uuid / 10000000) == 5 then
      local ret, val = GameVM.ObjectLib:getItemData(uuid)
      if ret == ErrorCode.OK then
        return val
      end
    end
    if math.floor(uuid / 10000000) == 4 then
      return uuid
    end
  end
}, class.Base)
