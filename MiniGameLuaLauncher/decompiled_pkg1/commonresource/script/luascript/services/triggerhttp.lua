if not class then
  return
end
return class.define("SSTriggerHttp", {
  urlEncode = function(self, s)
    s = string.gsub(s, "([^%w%.%- _])", function(c)
      return string.format("%%%02X", string.byte(c))
    end)
    return string.gsub(s, " ", "+")
  end,
  BuiltinRank_SetRankData = function(self, rankName, order, values, callback)
    local owid
    if WorldMgr and WorldMgr.getFromWorldID then
      owid = WorldMgr:getFromWorldID()
    end
    if not (owid and rankName and order) or not values then
      return callback(ErrorCode.FAILED, rankName)
    end
    if not next(values) then
      return callback(ErrorCode.FAILED, rankName)
    end
    local env_ = GetIWorldConfig():getGameData("game_env") or 1
    local base_url = GetCloudServerByCountryCode("apiUrl")
    if env_ == 1 then
      base_url = base_url .. "/api/v2/rank/setRankData?"
    else
      base_url = base_url .. "/api/v2/rank/setRankData?"
    end
    local curtime = os.time()
    local postdata = {}
    postdata.aid = tostring(owid)
    local roomid = ""
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      if GetClientInfo():isRentServerMode() then
        roomid = tostring(ns_SRR.uin) .. "_" .. ns_SRR.room_id
      else
        roomid = ""
      end
    else
      roomid = ""
    end
    if roomid and roomid ~= "" then
      postdata.roomid = roomid
    end
    postdata.rankName = rankName
    postdata.order = order
    postdata.data = values
    if CurMainPlayer then
      postdata.uin = CurMainPlayer:getUin()
    else
      postdata.uin = 1000
    end
    postdata.platform = GetClientInfo():getPlatformStr() or ""
    if AccountManager and AccountManager:getMultiPlayer() == 0 then
      postdata.from = "stand-alone"
    elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      postdata.from = "gs"
    elseif IsRoomOwner() then
      postdata.from = "online"
    end
    print(" SSTriggerHttp Set", postdata)
    local poststr = table2json(postdata)
    local country = gFunc_getCountry() or ""
    if country == "" then
      country = "-"
    end
    local params = {}
    local signcontent = ""
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      local appid = 0
      local appkey = ""
      if zmqMgr_ then
        appid, appkey = zmqMgr_:GetApiConfig(appid, appkey)
      end
      table.insert(params, "appid=" .. appid)
      table.insert(params, "appkey=" .. appkey)
      table.insert(params, "country=" .. country)
      table.insert(params, "language=" .. (get_game_lang() or "nil"))
      table.insert(params, "md5=" .. gFunc_getmd5(poststr))
      table.insert(params, "signType=md5")
      table.insert(params, "ts=" .. curtime)
      signcontent = table.concat(params, "&")
      table.remove(params, 2)
    else
      table.insert(params, "channel=" .. (GetClientInfo():getApiId() or 0))
      table.insert(params, "country=" .. country)
      table.insert(params, "language=" .. (get_game_lang() or "nil"))
      table.insert(params, "md5=" .. gFunc_getmd5(poststr))
      local s2, _, s2t = get_login_sign()
      table.insert(params, "s2=" .. s2)
      table.insert(params, "s2t=" .. s2t)
      table.insert(params, "signType=client_ext")
      table.insert(params, "ts=" .. curtime)
      table.insert(params, "uin=" .. postdata.uin)
      signcontent = table.concat(params, "&")
      table.remove(params, 5)
    end
    local t2 = table.concat(params, "&")
    local t3 = gFunc_getmd5(signcontent)
    local url_ = base_url .. t2 .. "&sign=" .. t3
    local https_header = "Content-Type: application/json"
    
    local function resultCallback(ret)
      ret = json2table(ret)
      if ret and ret.code == 0 then
        callback(ErrorCode.OK, rankName)
        return
      end
      callback(ErrorCode.FAILED, rankName)
    end
    
    ns_http.func.rpc_do_http_post(url_, resultCallback, nil, poststr, https_header)
  end,
  BuiltinRank_GetRankData = function(self, rankName, order, ixb, ixe, callback)
    local owid
    if WorldMgr and WorldMgr.getFromWorldID then
      owid = WorldMgr:getFromWorldID()
    end
    if not owid then
      if callback then
        callback(ErrorCode.FAILED)
      end
      return
    end
    local env_ = GetIWorldConfig():getGameData("game_env") or 1
    local base_url = GetCloudServerByCountryCode("apiUrl")
    if env_ == 1 then
      base_url = base_url .. "/api/v2/rank/getRankData?"
    else
      base_url = base_url .. "/api/v2/rank/getRankData?"
    end
    local curtime = os.time()
    local postdata = {}
    postdata.aid = tostring(owid)
    local roomid = ""
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      if GetClientInfo():isRentServerMode() then
        roomid = tostring(ns_SRR.uin) .. "_" .. ns_SRR.room_id
      else
        roomid = ""
      end
    else
      roomid = ""
    end
    if roomid and roomid ~= "" then
      postdata.roomid = roomid
    end
    postdata.order = order
    postdata.rankName = rankName
    postdata.indexStart = ixb
    postdata.indexEnd = ixe
    if CurMainPlayer then
      postdata.uin = CurMainPlayer:getUin()
    else
      postdata.uin = 1000
    end
    postdata.platform = GetClientInfo():getPlatformStr() or ""
    if AccountManager and AccountManager:getMultiPlayer() == 0 then
      postdata.from = "stand-alone"
    elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      postdata.from = "gs"
    elseif IsRoomOwner() then
      postdata.from = "online"
    end
    local poststr = table2json(postdata)
    local country = gFunc_getCountry() or ""
    if country == "" then
      country = "-"
    end
    local params = {}
    local signcontent = ""
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      local appid = 0
      local appkey = ""
      if zmqMgr_ then
        appid, appkey = zmqMgr_:GetApiConfig(appid, appkey)
      end
      table.insert(params, "appid=" .. appid)
      table.insert(params, "appkey=" .. appkey)
      table.insert(params, "country=" .. country)
      table.insert(params, "language=" .. (get_game_lang() or "nil"))
      table.insert(params, "md5=" .. gFunc_getmd5(poststr))
      table.insert(params, "signType=md5")
      table.insert(params, "ts=" .. curtime)
      signcontent = table.concat(params, "&")
      table.remove(params, 2)
    else
      table.insert(params, "channel=" .. (GetClientInfo():getApiId() or 0))
      table.insert(params, "country=" .. country)
      table.insert(params, "language=" .. (get_game_lang() or "nil"))
      table.insert(params, "md5=" .. gFunc_getmd5(poststr))
      local s2, _, s2t = get_login_sign()
      table.insert(params, "s2=" .. s2)
      table.insert(params, "s2t=" .. s2t)
      table.insert(params, "signType=client_ext")
      table.insert(params, "ts=" .. curtime)
      table.insert(params, "uin=" .. postdata.uin)
      signcontent = table.concat(params, "&")
      table.remove(params, 5)
    end
    local t2 = table.concat(params, "&")
    local t3 = gFunc_getmd5(signcontent)
    local url_ = base_url .. t2 .. "&sign=" .. t3
    local https_header = "Content-Type: application/json"
    
    local function resultCallback(ret)
      ret = json2table(ret)
      if ret and ret.code == 0 then
        callback(ErrorCode.OK, ret)
        return
      end
      callback(ErrorCode.FAILED, ret)
    end
    
    ns_http.func.rpc_do_http_post(url_, resultCallback, nil, poststr, https_header)
  end,
  ReqPlayersSeat = function(self, tdata, callback)
    local ok, curroomid = GameVmSeversList.CloudSever:GetRoomID()
    if tdata.roomid and curroomid == tdata.roomid then
      return
    end
    local isdebug = false
    if zmqMgr_ and zmqMgr_.IsDevelopRoom and zmqMgr_:IsDevelopRoom() then
      isdebug = true
    end
    local url = ""
    local poststr = ""
    local https_header = ""
    local params = {}
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      params.aid = tostring(tdata.mapid or WorldMgr:getFromWorldID())
      params.appid = 1011
      params.uin = tostring(tdata.teammate[1])
      table.remove(tdata.teammate, 1)
      if next(tdata.teammate) then
        local memberStr = table.concat(tdata.teammate, ",")
        params.teammate = memberStr
      end
      local ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
      params.version = ver
      if tdata.roomid then
        if tdata.roomid == "" or tdata.roomid == "other" then
          params.last_room_id = curroomid
        else
          params.room_id = tdata.roomid
        end
      end
      local country = gFunc_getCountry() or ""
      if country == "" then
        country = "-"
      end
      params.country = country
      params.language = tostring(get_game_lang() or "nil")
      params.channel = tostring(GetClientInfo():getApiId() or 0)
      params.game_session_id = get_game_session_id()
      params.session_id = get_session_id()
      params.log_id = tostring(get_log_id())
      if tdata.roomtype and tdata.roomtype ~= "" then
        params.tag = self:urlEncode(tdata.roomtype)
      end
      poststr = table2json(params)
      local appid = 0
      local appkey = ""
      if zmqMgr_ then
        appid, appkey = zmqMgr_:GetApiConfig(appid, appkey)
      end
      local tmp = {}
      table.insert(tmp, "appid=" .. appid)
      table.insert(tmp, "appkey=" .. appkey)
      table.insert(tmp, "md5=" .. gFunc_getmd5(poststr))
      table.insert(tmp, "signType=md5")
      local curtime = os.time()
      table.insert(tmp, "ts=" .. curtime)
      local baseUrl = GetInst("RoomService"):GetQuickupRentBaseUrl(isdebug)
      local signcontent = table.concat(tmp, "&")
      table.remove(tmp, 2)
      local t3 = gFunc_getmd5(signcontent)
      url = baseUrl .. "v2/server/room/get?" .. table.concat(tmp, "&") .. "&sign=" .. t3
      https_header = "Content-Type:application/json"
    else
      local uin = AccountManager:getUin()
      table.insert(params, "uin=" .. uin)
      table.insert(params, "aid=" .. (tdata.mapid or WorldMgr:getFromWorldID()))
      if tdata.teammate and next(tdata.teammate) then
        local memberStr = table.concat(tdata.teammate, ",")
        table.insert(params, "teammate=" .. memberStr)
      end
      local s2, _, s2t = get_login_sign()
      table.insert(params, "s2t=" .. s2t)
      local curtime = os.time()
      table.insert(params, "ts=" .. curtime)
      local auth = gFunc_getmd5(s2 .. curtime)
      table.insert(params, "auth=" .. auth)
      local ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
      table.insert(params, "version=" .. ver)
      table.insert(params, "appid=1000")
      local country = gFunc_getCountry() or ""
      if country == "" then
        country = "-"
      end
      table.insert(params, "country=" .. country)
      table.insert(params, "language=" .. (get_game_lang() or "nil"))
      table.insert(params, "channel=" .. (GetClientInfo():getApiId() or 0))
      if tdata.roomid then
        if tdata.roomid == "other" then
          table.insert(params, "last_room_id=" .. curroomid)
        else
          table.insert(params, "room_id=" .. tdata.roomid)
        end
      end
      if tdata.roomtype and tdata.roomtype ~= "" then
        table.insert(params, "tag=" .. self:urlEncode(tdata.roomtype))
      end
      poststr = table.concat(params, "&")
      local baseUrl = GetInst("RoomService"):GetQuickupRentBaseUrl(isdebug)
      url = baseUrl .. "v2/room/get"
      https_header = "Content-Type:application/x-www-form-urlencoded"
    end
    print(url, poststr)
    
    local function resultCallback(ret)
      ret = json2table(ret)
      if callback then
        callback(ret)
      end
    end
    
    ns_http.func.rpc_do_http_post(url, resultCallback, nil, poststr, https_header)
  end
}, class.ServiceBase)
