local NewDeveloperStoreServer = ClassEx("NewDeveloperStoreServer")
local instance

function NewDeveloperStoreServer:GetInst()
  if instance == nil then
    instance = ClassList.NewDeveloperStoreServer.instance()
  end
  return instance
end

function NewDeveloperStoreServer:Init()
  self.strUrl = ClientUrl:GetUrlString("HttpDevelopStore")
  self.haveComment = {}
end

function NewDeveloperStoreServer:getReqURL(action, params)
  print("NewDeveloperStoreServer=====>>>", "act=" .. action)
  local url = self.strUrl .. "miniw/kfz_shop?act=" .. action
  local ostime = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local uin = AccountManager:getUin() or get_default_uin()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  url = url .. "&s2t=" .. tostring(pure_s2t_) .. "&ct=" .. tostring(ostime) .. "&from=2&auth=" .. md5
  local param_s = ""
  for key, value in pairs(params) do
    if type(value) == "string" then
      value = gFunc_urlEscape(value)
    end
    local ptemp = string.format("%s=%s", key, tostring(value))
    param_s = param_s .. "&" .. ptemp
  end
  url = url .. ("&uin=" .. uin) .. param_s
  local lang_ = get_game_lang() or "nil"
  url = url .. "&language=" .. lang_
  return url
end

function NewDeveloperStoreServer:SetVipInfo(desc, info, mapid, updown, callFun)
  local params = {
    txt = desc,
    config = info,
    id = mapid,
    open = updown
  }
  local Url = self:getReqURL("set_vip_config", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    if retstr then
      local result = safe_string2table(retstr)
      if result then
        code = result.code
        msg = result.msg
      end
    end
    if callFun then
      callFun(code, msg)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:GetVipInfo(authorid, mapid, callFun)
  local params = {id = mapid, map_uin = authorid}
  local Url = self:getReqURL("get_vip_config", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    local data = {}
    if retstr then
      local ret, result = pcall(JSON.decode, JSON, retstr)
      if ret and result then
        code = result.code
        msg = result.msg
        data = result.data
      end
    end
    if callFun then
      callFun(code, msg, data)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:DelVipInfo(mapid, callFun)
  local params = {id = mapid}
  local Url = self:getReqURL("del_vip_config", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    if retstr then
      local result = safe_string2table(retstr)
      if result then
        code = result.code
        msg = result.msg
      end
    end
    if callFun then
      callFun(code, msg)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:SetOpenVipInfo(mapid, updown, callFun)
  local params = {id = mapid, open = updown}
  local Url = self:getReqURL("set_vip_open", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    if retstr then
      local result = safe_string2table(retstr)
      if result then
        code = result.code
        msg = result.msg
      end
    end
    if callFun then
      callFun(code, msg)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:SetWelfareInfo(mapid, welfaretype, setinfo, callFun)
  local params = {
    id = mapid,
    wtype = welfaretype,
    config = setinfo
  }
  local Url = self:getReqURL("set_welfare_config", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    if retstr then
      local ret, result = pcall(JSON.decode, JSON, retstr)
      if ret and result then
        code = result.code
        msg = result.msg
      end
    end
    if callFun then
      callFun(code, msg)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:GetWelfareInfo(mapid, welfaretype, authorid, callFun)
  local params = {
    id = mapid,
    wtype = welfaretype,
    map_uin = authorid
  }
  local Url = self:getReqURL("get_welfare_config", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    local data = {}
    if retstr then
      local ret, result = pcall(JSON.decode, JSON, retstr)
      if ret and result then
        code = result.code
        msg = result.msg
        data = result.data
      end
    end
    if callFun then
      callFun(code, msg, data)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:SetWelfareInfoOpen(mapid, welfaretype, itemId, updown, callFun)
  local params = {
    map_id = mapid,
    wtype = welfaretype,
    cid = itemId,
    open = updown
  }
  local Url = self:getReqURL("set_welfare_open", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    if retstr then
      local ret, result = pcall(JSON.decode, JSON, retstr)
      if ret and result then
        code = result.code
        msg = result.msg
      end
    end
    if callFun then
      callFun(code, msg)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:RepAd(mapid, authorid, callFun)
  local params = {id = mapid, map_uin = authorid}
  local Url = self:getReqURL("rep_ad", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    local data = {}
    if retstr then
      local ret, result = pcall(JSON.decode, JSON, retstr)
      if ret and result then
        code = result.code
        msg = result.msg
        data = result.data
      end
    end
    if callFun then
      callFun(code, msg, data)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:GetAdCount(mapid, callFun)
  local params = {id = mapid}
  local Url = self:getReqURL("get_ad_count", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    local data = {}
    if retstr then
      local ret, result = pcall(JSON.decode, JSON, retstr)
      if ret and result then
        code = result.code
        msg = result.msg
        data = result.data
      end
    end
    if callFun then
      callFun(code, msg, data)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:RecRewards(mapid, welfaretype, itemId, authorid, callFun)
  local params = {
    map_id = mapid,
    wtype = welfaretype,
    cid = itemId,
    map_uin = authorid
  }
  local Url = self:getReqURL("rec_rewards", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    local data = {}
    if retstr then
      local ret, result = pcall(JSON.decode, JSON, retstr)
      if ret and result then
        code = result.code
        msg = result.msg
        data = result.data
      end
    end
    if callFun then
      callFun(code, msg, data)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreServer:GetHaveCommentUrl(action, params)
  local url = self.strUrl .. "miniw/comment?act=" .. action
  local ostime = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local uin = AccountManager:getUin() or get_default_uin()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  local apiid_ = GetClientInfo():GetAppId() or "nil"
  url = url .. tostring(s2t_) .. "&time=" .. tostring(ostime) .. "&auth=" .. md5 .. "&apiid=" .. apiid_
  local param_s = ""
  for key, value in pairs(params) do
    if type(value) == "string" then
      value = gFunc_urlEscape(value)
    end
    local ptemp = string.format("%s=%s", key, tostring(value))
    param_s = param_s .. "&" .. ptemp
  end
  url = url .. ("&uin=" .. uin) .. param_s
  return url
end

function NewDeveloperStoreServer:HaveComment(mapid, callFun)
  if self.haveComment[mapid] and callFun and getServerTime() - self.haveComment[mapid].Updatime < 5 then
    callFun(self.haveComment[mapid])
    return
  end
  local params = {id1 = mapid}
  local Url = self:GetHaveCommentUrl("comment_status", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code = -1
    local msg = ""
    local data = {}
    if retstr then
      local result = safe_string2table(retstr)
      if result and result.ret == 0 and result.msg and result.msg.comment1 then
        self.haveComment[mapid] = {}
        self.haveComment[mapid].comment1 = result.msg.comment1
        self.haveComment[mapid].Updatime = getServerTime()
      end
    end
    if callFun then
      callFun(self.haveComment[mapid])
    end
  end, nil, nil, 2)
end
