local NewBattlePassAdvertService = Class("NewBattlePassAdvertService")

local function _LogBPAdvert(...)
  LogBPAdvert("Svr-", ...)
end

function NewBattlePassAdvertService:init(_params)
end

function NewBattlePassAdvertService:reqAdvertCfg()
end

local function _getReqUrl(reqAct)
  if not reqAct then
    return nil
  end
  local host = ClientUrl:GetUrlString("HttpCommon")
  local url = host .. "/miniw/battlepass?act=" .. reqAct .. "&json=1&" .. http_getS1()
  return url
end

local function _SyncRpcRaw(url, callback, timeout, showLoadLoop)
  local gid
  if userData and userData.request_id then
    gid = userData.request_id
  else
    gid = gen_gid()
  end
  local timeout = timeout or 6
  local bNeedWaiting = true
  local code = 0
  local ret
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  
  local function _callback(_ret)
    _LogBPAdvert("SyncRpcRaw:callback:")
    bNeedWaiting = false
    ret = _ret
    if callback then
      callback(ret)
    end
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:RoomService - func:SyncRpcRaw " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  ns_http.func.rpc_string(url, _callback)
  if bNeedWaiting and threadpool.running then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return ret
end

function NewBattlePassAdvertService:reqPlayAdvert()
  local TAG = "playAdv-req:"
  if not threadpool.running then
    _LogBPAdvert(TAG, "Warn-\233\156\128\232\166\129\230\148\190\229\133\165\229\141\143\231\168\139\229\134\133")
    return
  end
  local url = _getReqUrl("watch_ads")
  _LogBPAdvert(TAG, "url=", url)
  local resultStr = _SyncRpcRaw(url, nil, 10, true)
  _LogBPAdvert("\232\191\148\229\155\158\231\187\147\230\158\156 resultStr=", resultStr)
  if not resultStr or type(resultStr) ~= "string" or resultStr == "" then
    _LogBPAdvert("\233\157\158\230\179\149resultStr=", resultStr)
    return false, nil
  end
  local resultTb = JSON:decode(resultStr)
  if not resultTb then
    _LogBPAdvert("\230\151\160\230\179\149\232\189\172json resultStr=", resultStr)
    return false, nil
  end
  local respData = {
    isOK = resultTb.ret == 0,
    count = resultTb.ads and resultTb.ads.count or 0,
    lastTime = resultTb.last_time and resultTb.last_time or 0,
    isFull = resultTb.ret == -1,
    msg = resultTb.msg
  }
  if 0 > respData.count then
    respData.count = 0
    respData.isFull = true
  end
  local isOK = resultTb.ret
  local msg = ""
  return respData.isOK, respData
end

function NewBattlePassAdvertService:reqPlayAdvertStatus(callback)
  local TAG = "status-req:"
  local host = ClientUrl:GetUrlString("HttpCommon")
  local url = _getReqUrl("get_ads_status")
  _LogBPAdvert(TAG, "url=", url)
  local userData = {callback = callback}
  ns_http.func.rpc_string(url, cc.handler(self, self.respPlayAdvertStatus), userData)
end

function NewBattlePassAdvertService:respPlayAdvertStatus(resultStr, userData)
  local TAG = "status-resp:"
  _LogBPAdvert("\232\191\148\229\155\158\231\187\147\230\158\156 resultStr=", resultStr)
  
  local function _checkResult(resultStr)
    if not resultStr or type(resultStr) ~= "string" or resultStr == "" then
      _LogBPAdvert("\233\157\158\230\179\149resultStr=", resultStr)
      return false, nil
    end
    local resultTb = JSON:decode(resultStr)
    if not resultTb then
      _LogBPAdvert("\230\151\160\230\179\149\232\189\172json resultStr=", resultStr)
      return false, nil
    end
    local respData = {
      isOK = resultTb.ret == 0,
      count = resultTb.ads and resultTb.ads.count or 0,
      lastTime = resultTb.ads and resultTb.ads.last_time or 0,
      isFull = resultTb.ret == -1,
      msg = resultTb.msg
    }
    if 0 > respData.count then
      respData.count = 0
      respData.isFull = true
    end
    return respData.isOK, respData
  end
  
  if userData and userData.callback then
    userData.callback(_checkResult(resultStr))
  end
end

local BPAdvertRet = {
  OR_SUCCESS = {ret = 0, msg = "success"},
  OR_DEFAULT = {ret = -1, msg = "default"},
  OR_ACTIVITY_NOT_OPEN = {
    ret = 1,
    msg = "activity no open"
  },
  OR_RECEIVE_OVERTIME = {
    ret = 2,
    msg = "receive overtime"
  },
  OR_RECEIVE_REPEAT = {
    ret = 3,
    msg = "receive repeat"
  },
  OR_SUBSTANDARD = {
    ret = 4,
    msg = "substandard"
  },
  OR_NOCONFITEM = {
    ret = 5,
    msg = "no config item"
  },
  OR_NOENOUGHTCOIN = {
    ret = 6,
    msg = "no enought coin"
  },
  OR_FAILAUTH = {
    ret = 7,
    msg = "fail to auth"
  },
  OR_FAILAWARD = {
    ret = 8,
    msg = "fail to award"
  },
  OR_FAILCOSTCOIN = {
    ret = 9,
    msg = "fail to cost minicoin"
  },
  OR_PARAM = {
    ret = 10,
    msg = "error params"
  },
  OR_NOENOUGHTINTEGRAL = {
    ret = 11,
    msg = "no enought integral"
  },
  OR_NOLASTREWARD = {
    ret = 12,
    msg = "no last season reward"
  },
  OR_NOTLASTREWARDCONF = {
    ret = 13,
    msg = "no last season reward config"
  },
  OR_NOREWARD = {
    ret = 14,
    msg = "no season reward"
  },
  OR_NOCARDTYPE = {
    ret = 15,
    msg = "no card type"
  },
  OR_REPEATORDER = {
    ret = 16,
    msg = "repeat order"
  },
  OR_DECODE = {
    ret = 17,
    msg = "fail to decode"
  },
  OR_NOFUNC = {
    ret = 18,
    msg = "no handle action"
  },
  OR_ERRORPARAM = {
    ret = 19,
    msg = "error params"
  },
  OR_FREQUENCYLIMIT = {
    ret = 20,
    msg = "frequency limit"
  },
  OR_NOINIT = {
    ret = 21,
    msg = "no init data"
  },
  OR_NOAWARD = {ret = 22, msg = "no award"},
  OR_CTLVERSION = {
    ret = 23,
    msg = "version control"
  },
  OR_NOSEASON = {
    ret = 24,
    msg = "no in season"
  },
  OR_CHALLENGE = {
    ret = 25,
    msg = "not chanllenge task"
  },
  OR_ERRORCHANLLENGE = {
    ret = 26,
    msg = "error challenge task config"
  },
  OR_GET_USERINFO_ERROR = {
    ret = 27,
    msg = "failed to get user season cache information"
  },
  OR_BUYGOODS_CARD_ERROR = {
    ret = 28,
    msg = "you need to buy BP card to exchange current goods"
  },
  OR_BUYGOODS_DAY_LIMIT = {
    ret = 29,
    msg = "exchange current goods to daily exchange limit"
  },
  OR_BUYGOODS_SEASON_LIMIT = {
    ret = 30,
    msg = "exchange current goods to season exchange limit"
  },
  OR_PAYMENT_FAILED = {
    ret = 31,
    msg = "failed to pay for props"
  },
  OR_BPLEVEL_MAX = {
    ret = 32,
    msg = "battlepass level max already"
  },
  OR_CHANNEL_LIMIT = {
    ret = 33,
    msg = "channel enter limit"
  }
}
