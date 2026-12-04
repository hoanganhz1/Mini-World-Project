if not class then
  return
end
return class.define("ObjectLib", {
  getAreaData = function(self, libobjid, modpacketid)
    local SSLibObj = SSMgrResource and SSMgrResource:GetObjLibIns(modpacketid)
    if SSLibObj and libobjid then
      local areaid = SSLibObj:GetValue(SSClassVar.VARTYPE.AREAINS, libobjid)
      if areaid then
        return ErrorCode.OK, areaid
      end
    end
    return ErrorCode.FAILED
  end,
  getPositionData = function(self, libobjid, modpacketid)
    local SSLibObj = SSMgrResource and SSMgrResource:GetObjLibIns(modpacketid)
    if SSLibObj and libobjid then
      local pos = SSLibObj:GetValue(SSClassVar.VARTYPE.POSITION, libobjid)
      if pos then
        return ErrorCode.OK, pos
      end
    end
    return ErrorCode.FAILED
  end,
  getLivingData = function(self, libobjid, modpacketid)
    local SSLibObj = SSMgrResource and SSMgrResource:GetObjLibIns(modpacketid)
    if SSLibObj and libobjid then
      local objid = SSLibObj:GetValue(SSClassVar.VARTYPE.CREATURE, libobjid)
      if objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end,
  getItemData = function(self, libobjid, modpacketid)
    local SSLibObj = SSMgrResource and SSMgrResource:GetObjLibIns(modpacketid)
    if SSLibObj and libobjid then
      local objid = SSLibObj:GetValue("itemdata", libobjid)
      if objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
