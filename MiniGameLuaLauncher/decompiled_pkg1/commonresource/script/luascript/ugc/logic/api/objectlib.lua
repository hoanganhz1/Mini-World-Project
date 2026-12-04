if not class then
  return
end
return class.define("ApiObjectLib", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  getAreaData = function(self, uuid)
    return self.Mini.objlib.getAreaData(uuid, __modpacketid__)
  end,
  getPositionData = function(self, uuid)
    return self.Mini.objlib.getPositionData(uuid, __modpacketid__)
  end,
  getLivingData = function(self, uuid)
    return self.Mini.objlib.getLivingData(uuid, __modpacketid__)
  end,
  getItemData = function(self, uuid)
    return self.Mini.objlib.getItemData(uuid, __modpacketid__)
  end
}, class.Base)
