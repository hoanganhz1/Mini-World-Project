local MobileCallResultType = {CALL_SUCCESS = 0, CALL_FAIL = -1}
local MiniGameInfoCallbackType = {
  CALL_SUCCESS = 0,
  CALL_FAIL_METHOD_NON_FIND = -1,
  CALL_FAIL_ENCODE_FAIL = -2
}
local ActionScopeTable = {}

function RegisterBirdgeActionScope(tableName, registerTable)
  ActionScopeTable[tableName] = registerTable
end

function RegisterBirdgeFunction(func)
  table.insert(ActionScopeTable, func)
end

function GetLuaMiniGameInfoWithCallback(cmd, sessionId, params)
  local decodeOK, requestData = pcall(JSON.decode, JSON, params)
  if not decodeOK then
    local responseData = {
      sessionId = sessionId,
      code = MiniGameInfoCallbackType.CALL_FAIL_ENCODE_FAIL,
      data = {
        msg = "params decode fail."
      }
    }
    local _, jsonstr = pcall(JSON.encode, JSON, responseData)
    LuaInterface:responseLuaWithCallback(cmd, sessionId, jsonstr)
    return
  end
  
  local function callBack(resultData)
    print("GetLuaMiniGameInfoWithCallback result=", resultData)
    local responseData = {
      sessionId = sessionId,
      code = MiniGameInfoCallbackType.CALL_SUCCESS,
      data = resultData
    }
    local encodeOK, jsonstr = pcall(JSON.encode, JSON, responseData)
    print("GetLuaMiniGameInfoWithCallback jsonstr=", jsonstr)
    if not encodeOK or not jsonstr then
      print("GetLuaMiniGameInfoWithCallback error -> json encode failure")
      local responseData = {
        sessionId = sessionId,
        code = MiniGameInfoCallbackType.CALL_FAIL_ENCODE_FAIL,
        data = {
          msg = "json encode failure"
        }
      }
      local _
      _, jsonstr = pcall(JSON.encode, JSON, responseData)
    end
    LuaInterface:responseLuaWithCallback(cmd, sessionId, jsonstr)
  end
  
  if string.find(cmd, ":") then
    local actionScope, fucName = cmd:match("([^:]+):([^:]+)")
    local currentTable = ActionScopeTable[actionScope]
    if currentTable and currentTable[fucName] and type(currentTable[fucName]) == "function" then
      local result = currentTable[fucName](currentTable, requestData, callBack)
      print("GetLuaMiniGameInfoWithCallback result:", result)
      return
    end
  end
  local callFunc
  if type(_G[cmd]) == "function" then
    callFunc = _G[cmd]
  end
  if ActionScopeTable[cmd] and type(ActionScopeTable[cmd]) == "function" then
    callFunc = ActionScopeTable[cmd]
  end
  if callFunc then
    local result = callFunc(requestData, callBack)
    print("GetLuaMiniGameInfoWithCallback result:", result)
  else
    print("GetLuaMiniGameInfoWithCallback \230\150\185\230\179\149\228\184\141\229\173\152\229\156\168:", cmd)
    local responseData = {
      sessionId = sessionId,
      code = MiniGameInfoCallbackType.CALL_FAIL_METHOD_NON_FIND,
      data = {
        msg = "method not find"
      }
    }
    local _, jsonstr = pcall(JSON.encode, JSON, responseData)
    LuaInterface:responseLuaWithCallback(cmd, sessionId, jsonstr)
  end
end

function CallMobileMethod(methodName, params)
  local encodeOK, jsonstr = pcall(JSON.encode, JSON, params)
  print("CallMobileMethod jsonstr=", jsonstr)
  if encodeOK and jsonstr then
    local resultJson, isOK
    if GetClientInfo():isAndroid() then
      resultJson = gFunc_CallJavaMethod(methodName, jsonstr)
    elseif GetClientInfo():isApple() then
      isOK, resultJson = gFunc_CallAppleMethod(methodName, params)
    end
    local decodeOK, resultData = pcall(JSON.decode, JSON, resultJson)
    if decodeOK and resultData and resultData.result == MobileCallResultType.CALL_SUCCESS then
      return resultData.result, resultData.resultValue
    end
  end
  print("error -> callJavaMethod failure", resultJson)
  return MobileCallResultType.CALL_FAIL, nil
end
