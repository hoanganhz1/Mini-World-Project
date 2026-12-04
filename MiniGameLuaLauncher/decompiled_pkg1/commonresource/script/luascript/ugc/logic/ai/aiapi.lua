local apiList = {Common = "AICommon"}
if not class then
  return
end
return class.define("AIApi", {
  constructor = function(self, debugToggle)
    local param = {debugToggle = debugToggle}
    for apiKey, apiName in pairs(apiList) do
      self[apiKey] = class[apiName].new(param)
    end
  end,
  getApiList = function(self)
    local list = {}
    for apiKey, apiName in pairs(apiList) do
      list[apiKey] = apiName
    end
    return list
  end,
  SplitStr = function(self, str, mark, index)
    local ret, rstr = GameVM.Game:splitStr(str, mark)
    if ret == ErrorCode.OK then
      return rstr[index]
    end
    return ""
  end,
  getStringInJson = function(self, str, key)
    local ret, rstr = GameVM.Game:getStringInJson(str, key)
    return rstr
  end
}, class.Base)
