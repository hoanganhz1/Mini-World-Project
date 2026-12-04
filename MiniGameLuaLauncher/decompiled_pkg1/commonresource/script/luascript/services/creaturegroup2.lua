if not class then
  return
end
if not class.SSObjGroup then
  loadwwwcache("services.objgroup")
end
return class.define("SSCreatureGroup2", {
  constructor = function(self)
  end,
  getVartype = function(self)
    return SSClassVar.VARTYPE.CREATUREGROUP
  end,
  getLibBufferGroup = function(self)
    local SSLibBufferCreatureGroup = SSMgrResource and SSMgrResource:GetBufferCreatureGroupIns()
    return SSLibBufferCreatureGroup
  end,
  getMgrGroup = function(self)
    return SSMgrCreatureGroup
  end
}, class.SSObjGroup)
