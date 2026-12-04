if not class then
  return
end
return class.define("StandAlone", {
  OnReload = function(self, origin)
  end,
  enter = function(self, worldid)
  end
}, class.ServiceBase)
