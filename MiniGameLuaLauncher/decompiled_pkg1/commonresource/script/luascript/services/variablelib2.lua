if not class then
  return
end
return class.define("SSSVariableLib2", {
  constructor = function(self)
  end,
  vartypename = {
    [SSClassVar.VARTYPE.BLOCKTYPE] = "block",
    [SSClassVar.VARTYPE.ITEMTYPE] = "item",
    [SSClassVar.VARTYPE.ACTORID] = "actor"
  },
  CheckOriginPluginidInMap = function(self, modpacketid, typeid, id)
    if not modpacketid or not self.vartypename[typeid] then
      return ErrorCode.OK, id
    end
    local PluginAllocate = SSMgrResource:GetPluginAllocate()
    if PluginAllocate then
      id = PluginAllocate:CheckOriginPluginidInMap(modpacketid, self.vartypename[typeid], id)
    end
    return id ~= 0 and ErrorCode.OK or ErrorCode.FAILED, id
  end,
  getLibVar = function(self, playerid, libvarid, modpacketid)
    if type(libvarid) ~= "number" then
      return ErrorCode.FAILED
    end
    if type(playerid) ~= "number" then
      return ErrorCode.FAILED
    end
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(modpacketid)
    if SSLibVar and libvarid ~= nil then
      local var = SSLibVar:Get(playerid, libvarid)
      if var then
        local id = var:GetValue(playerid, libvarid)
        local result = ErrorCode.OK
        if modpacketid then
          result, id = self:CheckOriginPluginidInMap(modpacketid, var:GetVartype(), id)
        end
        return result, id
      end
      return ErrorCode.FAILED
    end
    return ErrorCode.FAILED
  end,
  setLibVar = function(self, playerid, libvarid, val, modpacketid)
    if type(libvarid) ~= "number" then
      return ErrorCode.FAILED
    end
    if type(playerid) ~= "number" then
      return ErrorCode.FAILED
    end
    if type(val) == "number" and (val == math.huge or val == -math.huge or tostring(val) == "-nan(ind)") then
      return ErrorCode.FAILED
    end
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(modpacketid)
    if SSLibVar and libvarid ~= nil then
      local ret = SSLibVar:SetValue(playerid, libvarid, val)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  findLibvaridByName = function(self, isglobal, vartype, libvarname, modpacketid)
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(modpacketid)
    if SSLibVar then
      local scope = isglobal and SSLibClassVar.SCOPE.GLOBAL or SSLibClassVar.SCOPE.LOCAL
      local libvarid = SSLibVar:FindLibvaridByName(scope, vartype, libvarname)
      if libvarid then
        return ErrorCode.OK, libvarid
      end
    end
    return ErrorCode.FAILED
  end,
  replaceAllLibvarCreatures = function(self, objSrc, objDes, modpacketid)
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(modpacketid)
    if SSLibVar then
      SSLibVar:ReplaceAllLibvarCreatures(objSrc, objDes)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
