local system_apis = {}
local universe_apis = {}
local whitelist_apis = {
  ["universe.openPaymentWindow"] = {
    desc = "\230\137\147\229\188\128\229\133\133\229\128\188\231\149\140\233\157\162"
  }
}

local function OgcApiReg(apisTable, name, callfunc, desc, expiration_time)
  if type(apisTable) == "table" and type(name) == "string" and type(callfunc) == "function" then
    apisTable[name] = {
      api = callfunc,
      desc = desc,
      expiration_time = expiration_time
    }
  end
end

function OgcApiSystemReg(name, callfunc, desc, expiration_time)
  OgcApiReg(system_apis, name, callfunc, desc, expiration_time)
end

function OgcApiUniverseReg(name, callfunc, desc, expiration_time)
  OgcApiReg(universe_apis, name, callfunc, desc, expiration_time)
end

local function OGC_CALL(api_name, token, objId, apiInfo, ...)
  local isWhitelist = whitelist_apis[api_name] ~= nil
  if not OgcApiTokenMgr:GetInstancePtr():IsValidCmd(api_name, token, isWhitelist) then
    return {
      code = ErrorCode.TOKEN_ERR,
      msg = "token error!"
    }
  end
  if not objId or tonumber(objId) ~= AccountManager:getUin() then
    return {
      code = ErrorCode.FAILED,
      msg = "uin not same!"
    }
  end
  if not apiInfo then
    return {
      code = ErrorCode.NOT_EXIST,
      msg = "api not exit!"
    }
  end
  if type(apiInfo.expiration_time) == "number" and apiInfo.expiration_time > 0 and AccountManager:getSvrTime() > apiInfo.expiration_time then
    return {
      code = ErrorCode.NOT_EXIST,
      msg = "api expired!"
    }
  end
  if type(apiInfo.api) ~= "function" then
    return {
      code = ErrorCode.FAILED,
      msg = "api type error!"
    }
  end
  local data = apiInfo.api(...)
  return {
    code = ErrorCode.OK,
    data = data
  }
end

local function _OGC_CALL(api_name, token, objId, apiInfo, ...)
  local result = OGC_CALL(api_name, token, objId, apiInfo, ...)
  if nil ~= result and result.code ~= ErrorCode.OK then
    local eventTb = {
      standby1 = tostring(api_name),
      standby2 = tostring(objId),
      standby3 = tostring(token),
      standby4 = tostring(result.code)
    }
    eventTb.cid = tostring(getReportGameCid())
    standReportEvent("10000", "TECH_MARK", "OGCAPI", "failed", eventTb)
  end
  return result
end

function OGC_SYSTEM_CALL(token, objId, cmd, ...)
  return _OGC_CALL("system." .. cmd, token, objId, system_apis[cmd], ...)
end

function OGC_UNIVERSE_CALL(token, objId, cmd, ...)
  MiniLog("WorldMgr:getFromWorldID()", WorldMgr:getFromWorldID())
  return _OGC_CALL("universe." .. cmd, token, objId, universe_apis[cmd], ...)
end

local callFuns = {system = OGC_SYSTEM_CALL, universe = OGC_UNIVERSE_CALL}

function OGC_DYNAMIC_API_CALL(tdata)
  local cmds = string.split(tdata.cmd, ".")
  if not cmds or #cmds < 2 then
    return {
      code = ErrorCode.FAILED,
      msg = "cmd error."
    }
  end
  local firstCmd = cmds[1]
  local secondCmd = cmds[2]
  if type(firstCmd) == "string" and type(callFuns[firstCmd]) == "function" then
    return callFuns[firstCmd](tdata.token, tdata.objId, secondCmd, unpack(tdata.extraParams, 1, 20))
  end
  return {
    code = ErrorCode.FAILED
  }
end
