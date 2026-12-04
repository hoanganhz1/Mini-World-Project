if not class then
  return
end
return class.define("ApiDynamic", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  destroy = function(self)
  end,
  call = function(self, name, ...)
    if type(name) == "string" and type(self.Mini.dynamic[name]) == "function" then
      return self.Mini.dynamic[name](...)
    end
    return ErrorCode.FAILED
  end,
  apis = function(self, token, objId, cmd, ...)
    if type(self.Mini.dynamic.apiCall) == "function" then
      return self.Mini.dynamic.apiCall(token, objId, cmd, ...)
    end
  end
}, class.Base)
