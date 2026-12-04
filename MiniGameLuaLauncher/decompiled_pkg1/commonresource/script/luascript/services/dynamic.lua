if not class then
  return
end
return class.define("Dynamic", {
  constructor = function(self)
  end,
  testShowGameTips = function(self, str, time)
    if type(str) ~= "string" or type(time) ~= "number" then
      return ErrorCode.FAILED
    end
    ShowGameTips(str, time)
    return ErrorCode.OK
  end,
  apiCall = function(self, token, objId, cmd, ...)
    local tdata = {}
    tdata.token = token
    tdata.objId = objId
    tdata.cmd = cmd
    tdata.extraParams = {
      ...
    }
    ScriptSupportTask:sendTaskToPlayer(objId, SSTASKID.DYNAMIC_API, tdata)
    return ErrorCode.OK
  end
}, class.ServiceBase)
