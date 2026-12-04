local _UseABTestV2 = true
local E_ABState = ABTestConst.E_ABState
local E_ABTestSource = ABTestConst.E_ABTestSource
local E_ABparamType = ABTestConst.E_ABparamType
local E_ABProject = ABTestConst.E_ABProject
local E_ABTarget = ABTestConst.E_ABTarget
local E_ABSignVer = ABTestConst.E_ABSignVer
local E_ABTestCode = ABTestConst.E_ABTestCode
local E_ABExp = ABTestConst.E_ABExp
ABTestUtils.Init()

function DebugABTest(...)
  ABTestUtils.DebugPrint("ABTestMgr:", ...)
end

local E_RELAY = {
  abOject = ABTestUtils.Bit(0),
  abList = ABTestUtils.Bit(1)
}
local _doReqABTestAccount, _onRespABTestAccount, _onSaveABTestAccount, _doReqABTestAccountV2, _onSaveABTestAccountV2, _doGetABTestDevice, _onGetABTestDevice, _onSaveAbtestDevice, _doReqABTestDeviceV2, _onSaveAbtestDeviceV2, _saveOneABData, _checkRetDataIsNew, _getABTestInfo, _isFlushABTest, _clearABFlushTimer, _startABFlushTimer, _clearTryCount, _addTryCount, _getTryCount, _isMaxTryCount, _getABExpObjectListStr, _handlerResultCode, _getReqUinfunc, _isLoginFunc, _getMd5SignFunc
local ABTestMgr = {
  ABTestDataPool = {
    Account = {
      ids = {},
      infos = {},
      nextFlushTime = -1,
      abObjectList = {},
      abIdList = {}
    },
    Device = {
      ids = {},
      infos = {},
      nextFlushTime = -1,
      abObjectList = {},
      abIdList = {}
    }
  },
  ABTestAttr = {
    Account = {
      TryCount = 0,
      MAX_TRY_COUNT = 3,
      FlushTimeKey = nil,
      IsThreadTimer = false,
      State = -1,
      UserData = nil
    },
    Device = {
      TryCount = 0,
      MAX_TRY_COUNT = 3,
      FlushTimeKey = nil,
      IsThreadTimer = false,
      State = -1,
      UserData = nil
    }
  },
  InitGetReqUinFunc = function(func)
    _getReqUinfunc = func
  end,
  InitGetIsLoginFunc = function(func)
    _isLoginFunc = func
  end,
  InitGetMd5SignFunc = function(func)
    _getMd5SignFunc = func
  end,
  LoadABTestDevice = nil,
  LoadABTestAccount = nil,
  GetABDataState = nil,
  SetABDataState = nil,
  ClearABTestAccount = nil,
  HasABTestDataDevice = nil,
  HasABTestDataAccount = nil,
  HasABTestData = nil,
  GetAccountHitIdStr = nil,
  GetABInfo = nil,
  GetABInfoAccount = nil,
  IsABHitExpAccount = nil,
  IsABHitCompAccount = nil,
  GetABInfoDevice = nil,
  IsABHitExpDevice = nil,
  IsABHitCompDevice = nil,
  SetABFlushTime = nil,
  GetABExpObjectListDeivce = nil,
  GetABExpObjectListStrDevice = nil,
  GetABExpObjectListAccount = nil,
  GetABExpObjectListStrAccount = nil,
  GetABExpIdListDeivce = nil,
  GetABExpIdListStrDevice = nil,
  GetABExpIdListAccount = nil,
  GetABExpIdListStrAccount = nil
}

function ABTestMgr.LoadABTestDevice(cb, reqConfig)
  local TAG = "[LoadABTestDevice]"
  if GetClientInfo():isPC() then
    DebugABTest(TAG, "-PC\230\151\160\232\174\190\229\164\135AB")
    return
  end
  DebugABTest(TAG, "-\232\142\183\229\143\150\232\174\190\229\164\135ABTest")
  ABTestMgr.SetABDataState(E_ABTestSource.Device, E_ABState.INIT_ATTR, reqConfig)
  ABTestMgr.SetABDataState(E_ABTestSource.Device, E_ABState.INIT_DATA)
  local userData = {callback = cb}
  ABTestMgr.ABTestAttr.Device.UserData = userData
  ABTestMgr.SetABDataState(E_ABTestSource.Device, E_ABState.WAIT, userData)
end

function ABTestMgr.LoadABTestAccount(isAsync, cb, reqConfig)
  local cost_time = os.time()
  local TAG = "[LoadABTestAccount]"
  if not _isLoginStatus() then
    DebugABTest(TAG, "\228\184\141\229\164\132\231\144\134\233\157\158\231\153\187\229\189\149\231\138\182\230\128\129\228\184\139\231\154\132ABTest\230\149\176\230\141\174")
    if cb then
      cb(true, nil)
    end
    return
  end
  isAsync = isAsync or false
  if isAsync and not threadpool.running then
    DebugABTest(TAG, "Warn-\233\156\128\232\166\129\230\148\190\229\133\165\229\141\143\231\168\139\229\134\133")
    isAsync = false
  end
  if ABTestMgr.HasABTestDataAccount() then
    DebugABTest(TAG, "\232\191\148\229\155\158\231\188\147\229\173\152\230\149\176\230\141\174")
    if cb then
      cb(true, ABTestMgr.ABTestDataPool.Account)
    end
    return
  end
  ABTestMgr.SetABDataState(E_ABTestSource.Account, E_ABState.INIT_ATTR, reqConfig)
  ABTestMgr.SetABDataState(E_ABTestSource.Account, E_ABState.INIT_DATA)
  local request_id = tostring(gen_gid())
  DebugABTest(TAG, "\229\188\128\229\167\139\232\175\183\230\177\130-\233\152\187\229\161\158\229\141\143\231\168\139 request_id=", request_id, ",reqConfig=", reqConfig)
  local userData = {
    uin = _getReqUin(),
    is_async = isAsync,
    request_id = request_id,
    callback = cb,
    reqConfig = reqConfig
  }
  ABTestMgr.ABTestAttr.Account.UserData = userData
  ABTestMgr.SetABDataState(E_ABTestSource.Account, E_ABState.WAIT, userData)
  if isAsync then
    threadpool:wait(request_id, 5)
  end
  ABTestMgr.ABTestAttr.Account.UserData.request_id = -1
  ABTestMgr.ABTestAttr.Account.UserData.is_async = false
  DebugABTest(TAG, "\232\128\151\230\151\182=" .. os.time() - cost_time .. "\231\167\146,\230\152\175\229\144\166\230\156\137\232\180\166\229\143\183AB=", ABTestMgr.HasABTestDataAccount(), ",\230\152\175\229\144\166\230\156\137\232\174\190\229\164\135AB=", ABTestMgr.HasABTestDataDevice())
end

function ABTestMgr.GetABDataState(source)
  if source ~= E_ABTestSource.Device and source ~= E_ABTestSource.Account then
    return E_ABState.INIT_DATA
  end
  return ABTestMgr.ABTestAttr[source].State
end

function ABTestMgr.SetABDataState(source, state, extraData)
  local extraData = extraData or ABTestMgr.ABTestAttr[source].UserData
  print("SetABDataState source=", source, ",state=", state, ",Start", gDebugTraceback and gDebugTraceback())
  if ABTestMgr.ABTestAttr[source].State == state then
    return
  end
  ABTestMgr.ABTestAttr[source].State = state
  if state == E_ABState.INIT_DATA then
    ABTestMgr.ABTestDataPool[source] = {
      infos = {},
      ids = {},
      nextFlushTime = -1,
      abIdList = {},
      abObjectList = {}
    }
  elseif state == E_ABState.INIT_ATTR then
    _clearABFlushTimer(source)
    ABTestMgr.ABTestAttr[source] = {
      TryCount = 0,
      MAX_TRY_COUNT = 3,
      FlushTimeKey = nil,
      IsThreadTimer = false,
      State = state,
      UserData = nil
    }
    if extraData then
      ABTestMgr.ABTestAttr[source].MAX_TRY_COUNT = extraData.MaxTryCount or 3
    end
  elseif state == E_ABState.WAIT then
    if source == E_ABTestSource.Device then
      _doGetABTestDevice(extraData)
    elseif source == ABTestConst.E_ABTestSource.Account then
      if _UseABTestV2 then
        _doReqABTestAccountV2(extraData)
      else
        _doReqABTestAccount(extraData)
      end
    end
  end
  print("SetABDataState source=", source, ",state=", ABTestMgr.ABTestAttr[source].State, ",End")
end

function ABTestMgr.ClearABTestAccount(isLogin, isFirst)
  if not isLogin then
    local _Tag = "[ClearABTestAccount]-"
    DebugABTest(_Tag, "\230\184\133\233\153\164\232\180\166\229\143\183ABTest\230\149\176\230\141\174\229\146\140\229\174\158\233\170\140\231\187\132\229\133\172\229\143\130")
  end
  ABTestMgr.SetABDataState(E_ABTestSource.Account, E_ABState.INIT_ATTR)
  ABTestMgr.SetABDataState(E_ABTestSource.Account, E_ABState.INIT_DATA)
  if not isLogin and ReportMgr and ReportMgr.setExpInfo then
    ReportMgr:setExpInfo("")
  end
end

function ABTestMgr.HasABTestDataAccount()
  return ABTestMgr.ABTestDataPool.Account and next(ABTestMgr.ABTestDataPool.Account.infos) ~= nil or false
end

function ABTestMgr.HasABTestDataDevice()
  return ABTestMgr.ABTestDataPool.Device and next(ABTestMgr.ABTestDataPool.Device.infos) ~= nil or false
end

function ABTestMgr.HasABTestData()
  return ABTestMgr.HasABTestDataAccount() or ABTestMgr.HasABTestDataDevice()
end

function ABTestMgr.GetAccountHitIdStr(source)
  if not ABTestMgr.ABTestDataPool[source] then
    return ""
  end
  return table.concat(ABTestMgr.ABTestDataPool[source].ids, ",")
end

function ABTestMgr.GetABInfo(abKey, defValue)
  local hasKey, expType, value = _getABTestInfo(abKey, E_ABTestSource.Account, defValue)
  if not hasKey then
    hasKey, expType, value = _getABTestInfo(abKey, E_ABTestSource.Device, defValue)
  end
  return hasKey, expType, value
end

function ABTestMgr.GetABInfoAccount(abKey, defValue)
  return _getABTestInfo(abKey, E_ABTestSource.Account, defValue)
end

function ABTestMgr.IsABHitExpAccount(abKey)
  local hasKey, expType, value = ABTestMgr.GetABInfoAccount(abKey)
  return hasKey and expType == E_ABExp.Exp
end

function ABTestMgr.IsABHitCompAccount(abKey)
  local hasKey, expType, value = ABTestMgr.GetABInfoAccount(abKey)
  return hasKey and expType == E_ABExp.Compare
end

function ABTestMgr.GetABInfoDevice(abKey, defValue)
  return _getABTestInfo(abKey, E_ABTestSource.Device, defValue)
end

function ABTestMgr.IsABHitExpDevice(abKey)
  local hasKey, expType, value = ABTestMgr.GetABInfoDevice(abKey)
  return hasKey and expType == E_ABExp.Exp
end

function ABTestMgr.IsABHitCompDevice(abKey)
  local hasKey, expType, value = ABTestMgr.GetABInfoDevice(abKey)
  return hasKey and expType == E_ABExp.Compare
end

function ABTestMgr.DoFlushABTest(source)
  local TAG = source == E_ABTestSource.Device and "[LoadABTestDevice]" or "[LoadABTestAccount]"
  local reason = {str = ""}
  if not _isFlushABTest(source, reason) then
    DebugABTest(TAG, "-\229\136\183\230\150\176ABTest failed reason=", reason.str)
    return
  end
  ABTestMgr.SetABDataState(source, E_ABState.WAIT)
end

function ABTestMgr.SetABFlushTime(source, flushTime)
  local TAG = "[\229\174\154\230\151\182\229\153\168]"
  ABTestMgr.ABTestDataPool[source].nextFlushTime = flushTime
end

function ABTestMgr.GetABExpObjectListDeivce()
  return ABTestMgr.ABTestDataPool.Device.abObjectList
end

function ABTestMgr.GetABExpObjectListStrDevice()
  return _getABExpObjectListStr(E_ABTestSource.Device)
end

function ABTestMgr.GetABExpObjectListAccount()
  return ABTestMgr.ABTestDataPool.Account.abObjectList
end

function ABTestMgr.GetABExpObjectListStrAccount()
  return _getABExpObjectListStr(E_ABTestSource.Account)
end

function ABTestMgr.GetABExpIdListDeivce()
  return ABTestMgr.ABTestDataPool.Device.abIdList
end

function ABTestMgr.GetABExpIdListStrDevice()
  return table.concat(ABTestMgr.ABTestDataPool.Device.abIdList, ",")
end

function ABTestMgr.GetABExpIdListAccount()
  return ABTestMgr.ABTestDataPool.Account.abIdList
end

function ABTestMgr.GetABExpIdListStrAccount()
  return table.concat(ABTestMgr.ABTestDataPool.Account.abIdList, ",")
end

function _doGetABTestDevice(userData)
  local str_data = ABTestUtils.GetABTestDevice()
  _onGetABTestDevice(str_data, userData)
end

function _onSaveAbtestDevice(_retData)
  for _, value in ipairs(ablist) do
    _saveOneABData(E_ABTestSource.Device, value)
  end
end

function _onSaveAbtestDeviceV2(_retData)
  ABTestMgr.SetABFlushTime(E_ABTestSource.Device, _retData.flush_time)
  _startABFlushTimer(E_ABTestSource.Device, 5)
  if type(_retData.targets) == "table" and #_retData.targets > 0 then
    for _, value in ipairs(_retData.targets) do
      _saveOneABData(E_ABTestSource.Device, value)
    end
  end
end

function _handlerResultCode(source, retCode, retData, userData)
  local TAG = source == E_ABTestSource.Device and "[LoadABTestDevice]" or "[LoadABTestAccount]"
  local delay = 2
  local detail = "\232\175\183\230\177\130\229\164\177\232\180\165"
  local tryCnt = ABTestMgr.ABTestAttr[source].TryCount
  if retCode == E_ABTestCode.OK then
    retCode, detail = _checkRetDataIsNew(source, retData)
    if retCode == E_ABTestCode.ABData_Old then
      delay = 5
      detail = "\232\191\148\229\155\158\230\151\167\230\149\176\230\141\174"
    end
  elseif retCode == E_ABTestCode.ABProj_NotExist then
    if tryCnt == 0 then
      delay = 600 + math.floor(math.random(0, 600))
    else
      delay = 300 + math.floor(math.random(0, 300))
    end
    detail = "\229\174\158\233\170\140\233\161\185\231\155\174\228\184\141\229\173\152\229\156\168"
  elseif retCode == E_ABTestCode.ABData_NotExist then
    if tryCnt == 0 then
      delay = 600 + math.floor(math.random(0, 600))
    else
      delay = 300 + math.floor(math.random(0, 300))
    end
    detail = "\229\174\158\233\170\140\228\184\187\228\189\147\228\184\141\229\173\152\229\156\168"
  end
  if retCode ~= E_ABTestCode.OK then
    DebugABTest(TAG, string.format("-\232\142\183\229\143\150ABTest\229\164\177\232\180\165 retCode=%d,reason=%s,%d\231\167\146\229\144\142\229\136\183\230\150\176,source=%s", retCode, detail, delay, source))
    _tryReloadABTest(source, delay, userData)
  end
  return retCode
end

function _onGetABTestDevice(str_data, userData)
  ABTestMgr.SetABDataState(E_ABTestSource.Device, E_ABState.NORMAL)
  local TAG = "[LoadABTestDevice]"
  DebugABTest("device str_data=", str_data, ",userData=", userData)
  local retCode, detail, retData = ABTestUtils.CheckResultCommon(str_data)
  retCode = _handlerResultCode(E_ABTestSource.Device, retCode, retData, userData)
  if retCode ~= E_ABTestCode.OK then
    return
  end
  if _UseABTestV2 then
    _onSaveAbtestDeviceV2(retData)
  else
    _onSaveAbtestDevice(retData)
  end
  local TAG = "[LoadABTestDevice]"
  local _detail = ABTestMgr.GetAccountHitIdStr(E_ABTestSource.Device)
  DebugABTest(TAG, "-\230\136\144\229\138\159 \229\142\159\229\167\139\230\149\176\230\141\174=", retData)
  DebugABTest(TAG, "-\230\136\144\229\138\159 id\229\173\151\231\172\166\228\184\178=", _detail)
  local inst = GetInst("eventMgr")
  if inst then
    inst:dispatch(GameEnum.eEvent.eGetABSuccess)
  end
  if userData and userData.callback then
    userData.callback(true, ABTestMgr.ABTestDataPool.Device)
  end
end

function _doReqABTestAccount(userData)
  local TAG = "[LoadABTestAccount]"
  local reason = {str = ""}
  if not _isFlushABTest(E_ABTestSource.Account, reason) then
    DebugABTest(TAG, "-REQ \232\175\183\230\177\130\230\139\166\230\136\170 reason=", reason.star)
    return
  end
  local uin = userData.uin
  local timesamp = getServerTime and getServerTime() or os.time()
  DebugABTest(TAG, "-REQ uin=", uin)
  local reqConfig = userData.reqConfig or {}
  local host = ClientUrl:GetUrlString("HttpABTestOversea")
  if not host then
    return
  end
  local token = gFunc_getmd5(uin .. "#LY1006#" .. timesamp .. "#ab_test_all#")
  local url = host .. "miniw/ab_test/?cmd=ab_test_all" .. "&" .. http_getS1() .. "&token=" .. token
  local _reqData = {
    url = url,
    uin = uin,
    timesamp = timesamp
  }
  ABTestUtils.RecordABTestReq(_reqData, {
    request_id = userData.request_id
  })
  ns_http.func.rpc_string(url, function(_retStr, _userData, _httpCode, _curlCode)
    local _networkData = {http_code = _httpCode, curl_code = _curlCode}
    local _networkData = {http_code = _httpCode, curl_code = _curlCode}
    _onRespABTestAccount(_retStr, _networkData, _userData)
  end, userData, nil, nil, nil, nil, 3)
end

function _doReqABTestAccountV2(userData)
  local TAG = "[LoadABTestAccount]"
  local reason = ""
  if not _isFlushABTest(E_ABTestSource.Account, reason) then
    DebugABTest(TAG, "-REQ \232\175\183\230\177\130\230\139\166\230\136\170 reason=", reason)
    return
  end
  local uin = userData.uin
  local timesamp = getServerTime and getServerTime() or os.time()
  local reqConfig = userData.reqConfig or {}
  local abTarget = "uin"
  local domain = reqConfig.domain
  local abProject = reqConfig.abProject
  local abObject = reqConfig.abObject or "all"
  local paramType = reqConfig.paramsType or E_ABparamType.Header
  local signKey = reqConfig.signKey
  local signVer = reqConfig.signVer or E_ABSignVer.V2
  local moduleName = "ABTestReq"
  if isAbroadEvn() then
    domain = domain or ClientUrl:GetUrlString("Https")
    abProject = abProject or E_ABProject.MiniOvs
    signKey = signKey or IModuleConf:getString("", "Common.ConvertKey")
    HttpSignMgr:initSign(moduleName, signKey, "sign", "timestamp", "request_id")
  else
  end
  local httpUtils = ns_http.func
  local uriParam = signVer
  local httpHeaderStr = ""
  local httpHeader, md5Sign, postBody
  DebugABTest(TAG, "-REQ uin=", uin)
  if paramType == E_ABparamType.Header then
    DebugABTest(TAG, "-REQ type=header")
    local mini_payload = g_GetMiniPayload()
    local mini_auth = g_GetMiniAuth()
    postBody = JSON:encode({})
    httpHeaderStr = mini_auth .. mini_payload
    httpUtils, httpHeader = ns_http.func:clearHeader():appendHeader_json():appendHeader_auth():appendHeader_payload()
  elseif paramType == E_ABparamType.Body then
    DebugABTest(TAG, "-REQ type=body")
    postBody = JSON:encode({
      uin = tostring(uin),
      deviceId = GetClientInfo():getDeviceID(),
      ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil",
      channel_id = tostring(isEducationalVersion and (GetClientInfo():getChannelId() or 0) or 0),
      production_id = tostring(isEducationalVersion and (GetClientInfo():getProductionId() or 0) or 0),
      apiid = tostring(GetClientInfo():GetAppId() or "nil"),
      lang = tostring(get_game_lang() or "nil"),
      country = tostring(get_game_country() or "nil"),
      apply_id = tostring(GetClientInfo().GetApplyId and GetClientInfo():GetApplyId() or "1")
    })
    httpHeaderStr = ""
  else
    return
  end
  if isAbroadEvn() then
    md5Sign = HttpSignMgr:pushSign(moduleName, uriParam, httpHeaderStr, postBody)
  else
    md5Sign = _getMd5SignFunc(httpHeaderStr, postBody, signKey)
  end
  local url = domain .. "abtest/v2/" .. paramType .. "/" .. abProject .. "/" .. abTarget .. "/" .. abObject
  local long_url_ = url .. "?" .. md5Sign
  DebugABTest(TAG, "req long_url_=", long_url_)
  httpUtils.rpc_http_post(long_url_, function(_httpCode, _retStr, _curlCode, _userData)
    local _networkData = {http_code = _httpCode, curl_code = _curlCode}
    _onRespABTestAccount(_retStr, _networkData, _userData)
  end, userData, postBody, httpHeader)
end

function _onRespABTestAccount(_retStr, _networkData, _userData)
  ABTestMgr.SetABDataState(E_ABTestSource.Account, E_ABState.NORMAL)
  local TAG = "[LoadABTestAccount]"
  local _httpCode = _networkData.http_code
  local _curlCode = _networkData.curl_code
  if _userData.uin ~= _getReqUin() then
    DebugABTest("\232\175\165\231\148\168\230\136\183\229\183\178\231\153\187\229\135\186\231\138\182\230\128\129 uin=", _userData.uin)
    local params = {
      detail = "not equal uin requestUin=" .. tostring(_userData.uin or "empty") .. ",respUin=" .. tostring(_getReqUin())
    }
    ABTestUtils.RecordABTestResp(E_ABTestCode.Bad_RequestUin, params, _networkData, _userData)
    DebugABTest(TAG, "\231\153\187\229\135\186\231\138\182\230\128\129-\230\148\190\229\188\128\229\141\143\231\168\139 request_id=", _userData.request_id)
    threadpool:notify(_userData.request_id)
    return
  end
  local _code, _detail, _retData = ABTestUtils.CheckResultCommon(_retStr)
  _code = _handlerResultCode(E_ABTestSource.Account, _code, _retData, _userData)
  if _code ~= E_ABTestCode.OK then
    local params = {detail = _detail}
    ABTestUtils.RecordABTestResp(_code, params, _networkData, _userData)
    DebugABTest(TAG, "-\229\164\177\232\180\165 code=", _code, ",\231\187\147\230\158\156\229\173\151\231\172\166\228\184\178=", _detail)
    return
  end
  ABTestMgr.ABTestDataPool.Account = {
    infos = {},
    ids = {},
    nextFlushTime = -1,
    abIdList = {},
    abObjectList = {}
  }
  if _UseABTestV2 then
    _onSaveABTestAccountV2(_retData)
  else
    _onSaveABTestAccount(_retData)
  end
  _detail = ABTestMgr.GetAccountHitIdStr(E_ABTestSource.Account)
  if ReportMgr and ReportMgr.setExpInfo then
    DebugABTest("\229\174\158\233\170\140\231\187\132\229\133\172\229\143\130\232\174\190\231\189\174=", _detail)
    ReportMgr:setExpInfo(_detail)
  end
  ABTestUtils.RecordABTestResp(_code, params, _networkData, _userData)
  DebugABTest(TAG, "-\230\136\144\229\138\159 \229\142\159\229\167\139\230\149\176\230\141\174=", _retStr)
  DebugABTest(TAG, "-\230\136\144\229\138\159 id\229\173\151\231\172\166\228\184\178=", _detail)
  if _userData.is_async then
    threadpool:notify(_userData.request_id)
  end
  if _userData.callback then
    _userData.callback(_code == E_ABTestCode.OK, ABTestMgr.ABTestDataPool.Account)
  end
end

function _onSaveABTestAccount(_retData)
  for _, value in ipairs(_retData) do
    if value.key then
      ABTestMgr.ABTestDataPool.Account.infos[value.key] = value
      table.insert(ABTestMgr.ABTestDataPool.Account.ids, value.id)
    end
  end
end

function _onSaveABTestAccountV2(_retData)
  ABTestMgr.SetABFlushTime(E_ABTestSource.Account, _retData.flush_time)
  _startABFlushTimer(E_ABTestSource.Account)
  if _retData.targets then
    if type(_retData.targets) == "table" and #_retData.targets > 0 then
      for _, value in ipairs(_retData.targets) do
        _saveOneABData(E_ABTestSource.Account, value)
      end
    else
      _saveOneABData(E_ABTestSource.Account, _retData.targets)
    end
  end
end

function _tryReloadABTest(source, delay, userData)
  local TAG = source == E_ABTestSource.Account and "[LoadABTestAccount]" or "[LoadABTestDevice]"
  _addTryCount(source)
  if _isMaxTryCount(source) then
    DebugABTest(TAG, "\232\190\190\229\136\176\230\156\128\229\164\167\229\176\157\232\175\149\230\172\161\230\149\176")
    if userData then
      if userData.callback then
        userData.callback(false, nil)
      end
      if userData.is_async then
        DebugABTest(TAG, "\232\175\183\230\177\130\229\164\177\232\180\165-\230\148\190\229\188\128\229\141\143\231\168\139 request_id=", userData.request_id)
        threadpool:notify(userData.request_id)
      end
    end
  else
    DebugABTest(TAG, "\232\175\183\230\177\130\229\164\177\232\180\165,\229\188\128\229\167\139\231\172\172", _getTryCount(source), "\230\172\161\229\176\157\232\175\149, delay=", delay)
    ABTestMgr.SetABFlushTime(source, getServerTime() + delay)
    _startABFlushTimer(source)
  end
end

function _saveOneABData(source, value)
  if not value.key then
    return
  end
  ABTestMgr.ABTestDataPool[source].infos[value.key] = value
  table.insert(ABTestMgr.ABTestDataPool[source].ids, value.id)
  if ABTestUtils.CheckBit(value.relay, E_RELAY.abOject) then
    table.insert(ABTestMgr.ABTestDataPool[source].abObjectList, {
      key = value.key,
      id = value.id,
      val = value.val
    })
  end
  if ABTestUtils.CheckBit(value.relay, E_RELAY.abList) then
    table.insert(ABTestMgr.ABTestDataPool[source].abIdList, value.id)
  end
end

function _checkRetDataIsNew(source, retData)
  if _UseABTestV2 then
    if not retData or type(retData) ~= "table" then
      return E_ABTestCode.Data_ERR, "retData is not table"
    end
    if not retData.flush_time then
      return E_ABTestCode.Data_ERR, "flush_time is nil"
    end
    if ABTestMgr.ABTestDataPool[source].nextFlushTime < 0 then
      return E_ABTestCode.OK, "OK"
    end
    if ABTestMgr.ABTestDataPool[source].nextFlushTime >= retData.flush_time then
      return E_ABTestCode.ABData_Old, "flush_time is old"
    end
  end
  return E_ABTestCode.OK, "OK"
end

function _getABTestInfo(abKey, source, defValue)
  if source then
    local data = ABTestMgr.ABTestDataPool[source].infos[abKey]
    if data then
      return true, data.type, data.val or defValue
    end
  end
  print("[_getABTestInfo]\229\189\147\229\137\141key\228\184\141\229\173\152\229\156\168\231\188\147\229\173\152\230\177\160 key=", abKey, ",source=", source)
  return false, nil, defValue
end

function _isFlushABTest(source, reason)
  reason = reason or {str = ""}
  if source == ABTestConst.E_ABTestSource.Account and not _isLoginStatus() then
    reason.str = source .. "\233\157\158\231\153\187\229\189\149\231\138\182\230\128\129"
    return false
  end
  return true
end

function _clearABFlushTimer(source)
  local TAG = "[\229\174\154\230\151\182\229\153\168]"
  if not ABTestMgr.ABTestAttr[source].FlushTimeKey then
    return
  end
  if ABTestMgr.ABTestAttr[source].IsThreadTimer then
    threadpool:kick(ABTestMgr.ABTestAttr[source].FlushTimeKey)
    ABTestMgr.ABTestAttr[source].IsThreadTimer = nil
    ABTestMgr.ABTestAttr[source].FlushTimeKey = nil
  else
    GetInst("MiniUIScheduler"):unreg(ABTestMgr.ABTestAttr[source].FlushTimeKey)
    ABTestMgr.ABTestAttr[source].FlushTimeKey = nil
  end
end

function _startABFlushTimer(source, extraDelay)
  local TAG = "[\229\174\154\230\151\182\229\153\168]"
  if not extraDelay or type(extraDelay) ~= "number" or extraDelay < 0 then
    extraDelay = 0
  end
  local getServerTime = getServerTime()
  local nextFlushTime = ABTestMgr.ABTestDataPool[source].nextFlushTime
  local delay = nextFlushTime - getServerTime + extraDelay
  if delay <= 0 then
    DebugABTest(TAG, "\229\136\183\230\150\176\230\151\182\233\151\180\229\176\143\228\186\142\230\156\141\229\138\161\229\153\168\230\151\182\233\151\180\228\186\134\239\188\140\231\155\180\230\142\165\229\136\183\230\150\176 source=", source)
    ABTestMgr.DoFlushABTest(source)
    return false
  end
  local repeatTimes = 0
  local interval = 0
  _clearABFlushTimer(source)
  if GetInst("MiniUIScheduler") then
    ABTestMgr.ABTestAttr[source].IsThreadTimer = false
    ABTestMgr.ABTestAttr[source].FlushTimeKey = GetInst("MiniUIScheduler"):regGloabel(function()
      DebugABTest(TAG, "\232\167\166\229\143\145 source=", source, ", key=", ABTestMgr.ABTestAttr[source].FlushTimeKey)
      _clearABFlushTimer(source)
      ABTestMgr.DoFlushABTest(source)
    end, interval, repeatTimes, delay, false)
  else
    local function finishCallback()
      DebugABTest(TAG, "\232\167\166\229\143\145 source=", source, ", key=", ABTestMgr.ABTestAttr[source].FlushTimeKey)
      
      _clearABFlushTimer(source)
      ABTestMgr.DoFlushABTest(source)
    end
    
    ABTestMgr.ABTestAttr[source].IsThreadTimer = true
    ABTestMgr.ABTestAttr[source].FlushTimeKey = threadpool:timer(delay, 1, nil, finishCallback)
  end
  DebugABTest(TAG, "\230\179\168\229\134\140 source=", source, ",key=", ABTestMgr.ABTestAttr[source].FlushTimeKey, ",delay=", delay)
  return ABTestMgr.ABTestAttr[source].FlushTimeKey ~= nil
end

function _clearTryCount(source)
  ABTestMgr.ABTestAttr[source].TryCount = 0
end

function _addTryCount(source)
  ABTestMgr.ABTestAttr[source].TryCount = ABTestMgr.ABTestAttr[source].TryCount + 1
end

function _getTryCount(source)
  return ABTestMgr.ABTestAttr[source].TryCount
end

function _isMaxTryCount(source)
  if ABTestMgr.ABTestAttr[source].MAX_TRY_COUNT == -1 then
    return false
  end
  return ABTestMgr.ABTestAttr[source].TryCount > ABTestMgr.ABTestAttr[source].MAX_TRY_COUNT
end

function _getABExpObjectListStr(source)
  local retStr = ""
  local tb = ABTestMgr.ABTestDataPool[source].abObjectList
  for k, v in ipairs(tb) do
    local valStr = ""
    local idx = 1
    for k2, v2 in pairs(v.val) do
      local kvStr = k2 .. ":" .. v2
      if idx == 1 then
        valStr = kvStr
      else
        valStr = valStr .. "," .. kvStr
      end
      idx = idx + 1
    end
    local str1 = v.id .. "|" .. v.key .. "|" .. valStr
    if k == 1 then
      retStr = str1
    else
      retStr = retStr .. ";" .. str1
    end
  end
  print("\229\174\158\233\170\140\229\175\185\232\177\161\229\136\151\232\161\168 string=", retStr)
  return retStr
end

function _getReqUin()
  if _getReqUinfunc then
    return _getReqUinfunc()
  end
  return LoginService:GetCurrentUin()
end

function _isLoginStatus()
  if _isLoginFunc then
    return _isLoginFunc()
  end
  return LoginService:IsLoginStatus()
end

_G.ABTestMgr = ABTestMgr
