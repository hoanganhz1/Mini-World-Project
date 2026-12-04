local CreationCenterHomeService = ClassEx("CreationCenterHomeService")
local instance

function CreationCenterHomeService:GetInst()
  if instance == nil then
    instance = ClassList.CreationCenterHomeService.instance()
  end
  return instance
end

function CreationCenterHomeService:Init()
end

function CreationCenterHomeService:ReqCreatorInfo(callback)
  local function RespCb(retstr)
    if callback then
      local cbdata = safe_string2table(retstr)
      
      callback(cbdata)
    end
  end
  
  local myuin = AccountManager:getUin()
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local url = mapservice.getserver() .. "/miniw/profile/?act=get_creator_detail_info&uin=" .. myuin .. "&ver=" .. ver_
  url = UrlAddAuth(url)
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreationCenterHomeService:ReqNoticeInfo(callback)
  local function RespCb(retstr)
    if callback then
      retstr = retstr or ""
      
      local ret = JSON:decode(retstr)
      callback(ret)
    end
  end
  
  local url = self:getCreatorUrl("get_interact_notice")
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreationCenterHomeService:ReqNewWorkInfo(callback)
  local function RespCb(retstr)
    if callback then
      retstr = retstr or ""
      
      local ret = JSON:decode(retstr)
      callback(ret)
    end
  end
  
  local url = self:getCreatorUrl("get_new_map")
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreationCenterHomeService:ReqWorkInfoById(mapId, callback)
  local function RespCb(retstr)
    if callback then
      retstr = retstr or ""
      
      local ret = JSON:decode(retstr)
      callback(ret)
    end
  end
  
  local url = self:getCreatorUrl("get_new_map", mapId)
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreationCenterHomeService:ReqCreatorWorksInfo(callback)
  local function RespCb(retstr)
    if callback then
      retstr = retstr or ""
      
      local ret = JSON:decode(retstr)
      callback(ret)
    end
  end
  
  local url = self:getCreatorUrl("get_maps_ugc_total")
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreationCenterHomeService:ReqWorkListInfo(callback)
  local function RespCb(retstr)
    if callback then
      retstr = retstr or ""
      
      local ret = JSON:decode(retstr)
      callback(ret)
    end
  end
  
  local url = self:getCreatorUrl("get_maps_ugc_app")
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreationCenterHomeService:ReqRankInfo(callback)
  local function RespCb(retstr)
    if callback then
      retstr = retstr or ""
      
      local ret = JSON:decode(retstr)
      if ret and ret.code == ErrorCode.OK then
        callback(ret.data)
      end
    end
  end
  
  local url = self:getCreatorUrl("get_fans_data")
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreationCenterHomeService:ReqUpateStoreItem(op_uin, mapid, ids, callback)
  if not op_uin or not mapid then
    return
  end
  
  local function RespCb(retstr)
    local cbdata = safe_string2table(retstr)
    if cbdata and cbdata.code == 0 and cbdata.data and callback then
      callback(cbdata.data)
    end
  end
  
  local url = self:getStudioUrl_s2t("update_store_item")
  url = url .. "&op_uin=" .. op_uin .. "&mapid=" .. mapid
  if ids then
    url = url .. "&ids=" .. ids
  end
  print("--CreationCenterHomeService:ReqUpateStoreItem--url->", url)
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreationCenterHomeService:getCreatorUrl(act, mapId)
  local uin_ = AccountManager:getUin() or get_default_uin()
  local s2, s2t, s2tpure = get_login_sign()
  local createTime_ = CSMgr:getAccountCreateTime()
  local now_ = os.time()
  local auth_ = gFunc_getmd5(now_ .. s2 .. uin_)
  local lang_ = get_game_lang() or "nil"
  local param = {
    uin = uin_,
    st = s2tpure,
    auth = auth_,
    from = "2",
    language = lang_,
    ct = now_
  }
  local param_str = string.format("&uin=%s&st=%s&auth=%s&from=%s&language=%s&ct=%s", uin_, s2tpure, auth_, 2, lang_, now_)
  if mapId then
    param_str = param_str .. "&id=" .. mapId
  end
  local server = ClientUrl:GetUrlString("HttpDeveloperCenter", "/")
  local web = server .. "/center/creator/"
  local url = string.format("%s?act=%s%s", web, act, param_str)
  return url
end

function CreationCenterHomeService:getStudioUrl_s2t(act)
  local uin_ = AccountManager:getUin() or get_default_uin()
  local s2, s2t, s2tpure = get_login_sign()
  local createTime_ = CSMgr:getAccountCreateTime()
  local now_ = getServerNow()
  local auth_ = gFunc_getmd5(now_ .. s2 .. uin_)
  local lang_ = get_game_lang() or "nil"
  local param = {
    uin = uin_,
    st = s2tpure,
    auth = auth_,
    from = "2",
    language = lang_,
    ct = now_
  }
  local param_str = string.format("&uin=%s&s2t=%s&auth=%s&from=%s&language=%s&ct=%s", uin_, s2tpure, auth_, 2, lang_, now_)
  local web = mapservice.getserver() .. "/center/iap/"
  local url = string.format("%s?act=%s%s", web, act, param_str)
  return url
end
