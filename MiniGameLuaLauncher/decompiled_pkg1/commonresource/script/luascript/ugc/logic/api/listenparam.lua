if not class then
  return
end
return class.define("ApiListenParam", {
  constructor = function(self)
    self.Mini = wrapper.stub
    GameVM.ScriptSupportListenMgr:setGraphicsCheckFinshFunc(self.snycGraphicsInfo2Client)
  end,
  AddGraphicsListenParam = function(self, objid, funcs, param)
    if not objid or not funcs then
      return ErrorCode.FAILED
    end
    GameVM.ScriptSupportListenMgr:addScriptListen(objid, self.OnGraphicsParamParamChange, funcs, param)
    return ErrorCode.OK
  end,
  snycGraphicsInfo2Client = function()
    wrapper.stub.graphics.snycGraphicsInfo2Client()
  end,
  OnGraphicsParamParamChange = function(objid, data)
    if objid then
      if type(data[1]) == "string" then
        wrapper.stub.graphics.updateGraphicsTextById(objid, data[1], data[2], data[3])
      elseif type(data[1]) == "number" then
        wrapper.stub.graphics.updateGraphicsProgressById(objid, data[1], data[2])
      end
    end
  end
}, class.Base)
