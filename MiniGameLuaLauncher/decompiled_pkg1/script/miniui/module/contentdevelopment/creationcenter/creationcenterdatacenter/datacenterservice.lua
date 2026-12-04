local DataCenterService = Class("DataCenterService")
local instance

function DataCenterService:GetInst()
  if instance == nil then
    instance = ClassList.DataCenterService.instance()
  end
  return instance
end

function DataCenterService:Init()
end

function DataCenterService:ReqViewAllData(callback)
  local act = "get_all_map_overview"
  local gid = gen_gid()
  local loopTag = "file:DataCenterService - func:ReqViewAllData " .. gid
  print(loopTag)
  ShowLoadLoopFrame(true, loopTag)
  
  local function reqResultCallback(retstr)
    local ret = JSON:decode(retstr)
    print("file:DataCenterService - func:ReqViewAllData - reqResultCallback--", ret)
    if ret then
      if ret.code == ErrorCode.OK then
        if callback and not GetInst("CreationCenterInterface"):GetMainUIIsClose() then
          callback(ret.data)
        end
      else
        ShowGameTips(ret.msg)
      end
    elseif not retstr and not GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      callback()
    end
    HideLoadLoopFrameByTag(loopTag)
  end
  
  ns_http.func.rpc_string_raw_ex(self:getRequireUrl(act), reqResultCallback, nil, nil, false)
end

function DataCenterService:ReqWorkListData(callback, param)
  local act = "get_maps_ugc"
  local gid = gen_gid()
  local loopTag = "file:DataCenterService - func:ReqWorkListData " .. gid
  print(loopTag)
  ShowLoadLoopFrame(true, loopTag)
  
  local function reqResultCallback(retstr)
    local ret = JSON:decode(retstr)
    print("file:DataCenterService - func:ReqWorkListData - reqResultCallback--", ret)
    if ret then
      if ret.code == ErrorCode.OK then
        if callback and not GetInst("CreationCenterInterface"):GetMainUIIsClose() then
          callback(ret.data)
        end
      else
        ShowGameTips(ret.msg)
      end
    end
    HideLoadLoopFrameByTag(loopTag)
  end
  
  ns_http.func.rpc_string_raw_ex(self:getRequireUrl(act, param), reqResultCallback, nil, nil, false)
end

function DataCenterService:ReqWorkDetail(callback, param)
  local act = "get_map_overview"
  local gid = gen_gid()
  local loopTag = "file:DataCenterService - func:ReqWorkDetail " .. gid
  print(loopTag)
  ShowLoadLoopFrame(true, loopTag)
  
  local function reqResultCallback(retstr)
    local ret = JSON:decode(retstr)
    print("file:DataCenterService - func:ReqWorkDetail - reqResultCallback--", ret)
    if ret then
      if ret.code == ErrorCode.OK then
        if callback and not GetInst("CreationCenterInterface"):GetMainUIIsClose() then
          callback(ret.data)
        end
      else
        ShowGameTips(ret.msg)
      end
    end
    HideLoadLoopFrameByTag(loopTag)
  end
  
  ns_http.func.rpc_string_raw_ex(self:getRequireUrl(act, param), reqResultCallback, nil, nil, false)
end

function DataCenterService:ReqUserInfoList(uins, callback)
  if uins == nil or type(uins) ~= "table" or #uins == 0 then
    return
  end
  local uinlist = table.concat(uins, ",")
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
  ns_http.func.rpc(url, callback)
end

function DataCenterService:getRequireUrl(act, param)
  local server = ClientUrl:GetUrlString("HttpDeveloperCenter", "/")
  local web = server .. "/center/creator/"
  local url = string.format("%s?act=%s", web, act or "")
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local now_ = os.time()
  local lang_ = get_game_lang() or "nil"
  local auth_ = gFunc_getmd5(now_ .. s2 .. uin_)
  local param_pub = string.format("&uin=%s&st=%s&auth=%s&from=%s&language=%s&ct=%s", uin_, s2tpure, auth_, 2, lang_, now_)
  url = url .. param_pub
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. value
    end
  end
  print("[DataCenterService:getRequireUrl] url:", url)
  return url
end

function DataCenterService:DownloadPng(node, url)
  if tolua.isnull(node) then
    return
  end
  local customData = node:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  local key = tostring(gen_gid())
  customData.DownloadPngGenid = url
  node:setCustomData(customData)
  
  local function callback(status, errcode, filepath, userdata)
    if not tolua.isnull(node) then
      local customData = node:getCustomData()
      if "table" ~= type(customData) then
        customData = {}
      end
      userdata = userdata or {}
      if userdata.url == customData.DownloadPngGenid and status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        node:setURL(filepath)
      end
    end
  end
  
  GetInst("NewMiniWorksService"):DownloadPng(url, nil, nil, 0, {url = url}, callback)
end
