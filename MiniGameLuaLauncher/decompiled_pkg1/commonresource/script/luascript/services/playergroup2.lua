if not class then
  return
end
if not class.SSObjGroup then
  loadwwwcache("services.objgroup")
end
return class.define("SSPlayerGroup2", {
  constructor = function(self)
  end,
  getVartype = function(self)
    return SSClassVar.VARTYPE.PLAYERGROUP
  end,
  getLibBufferGroup = function(self)
    local SSLibBufferPlayerGroup = SSMgrResource and SSMgrResource:GetBufferPlayerGroupIns()
    return SSLibBufferPlayerGroup
  end,
  getMgrGroup = function(self)
    return SSMgrPlayerGroup
  end
}, class.SSObjGroup)
