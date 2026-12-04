if not class then
  return
end
class.define("TriggerListenPram", {
  constructor = function(self)
  end,
  AddGraphicsListenParam = function(self, objid, funcs, param)
    GameVM.ListenParam:AddGraphicsListenParam(objid, funcs, param)
  end
}, class.Base)
