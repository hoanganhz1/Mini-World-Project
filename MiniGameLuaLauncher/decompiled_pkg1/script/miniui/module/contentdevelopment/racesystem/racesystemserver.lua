local RaceSystemServer = Class("RaceSystemServer")
local RaceSystemServerinstance

function RaceSystemServer:GetInst()
  if RaceSystemServerinstance == nil then
    RaceSystemServerinstance = ClassList.RaceSystemServer.instance()
  end
  return RaceSystemServerinstance
end

HallType = {
  maxbanner = 1,
  banner = 2,
  context = 3,
  works = 4,
  user = 5
}

function RaceSystemServer:Init()
  self:ResetData()
  self.dirpath = "data/http/thumbs/RaceSystem/"
  if not gFunc_isStdioDirExist(self.dirpath) then
    gFunc_makeStdioDir(self.dirpath)
  end
end

function RaceSystemServer:ResetData()
  self.upPaths = {}
  self.urls = {}
  self.pre = nil
  self.imagecall = nil
  self.index = 1
  self.tabs = {}
  self.Pagedate = {}
  self.isShowNotice = false
end

function RaceSystemServer:GetShowNotice()
  return self.isShowNotice
end

function RaceSystemServer:GetLefeTable()
  return self.tabs
end

function RaceSystemServer:GetConfig(callback)
  self:ResetData()
  if not callback then
    return
  end
  
  local function onGetCfgResp(ret)
    if ret then
      result = json2table(ret)
      if result and result.code == 0 and result.data and result.data.isUseNative then
        self.isShowNotice = result.data.isShowNotice == 1
        if result.data.isUseNative == 1 then
          self.tabs = result.data.list
          callback(true)
          return
        end
      end
    end
    callback(false)
  end
  
  local s2_, s2t_, pure_s2t_, time, uin, md5, lang = self:GetPublicPtrame()
  local url = self:UrlAddBaseInfo("pu/v1/native/pageConfig")
  print("GetConfig url", url)
  ns_http.func.rpc_string(url, onGetCfgResp)
end

function RaceSystemServer:GetHallInfo(pageid, callfun, myself)
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local url = self:UrlAddBaseInfo("pu/v1/native/pageModuleList")
  url = url .. "&verison=" .. ver_ .. "&id=" .. pageid
  self:Req(url, callfun, myself)
end

function RaceSystemServer:GetUserInfo(pageid, callfun, myself)
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local url = self:UrlAddBaseInfo("pu/v1/native/userHallInfo")
  url = url .. "&id=" .. pageid
  self:Req(url, callfun, myself)
end

function RaceSystemServer:GetPublicPtrame()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local now_ = getServerNow()
  local time = now_
  local uin = AccountManager:getUin() or get_default_uin()
  local md5 = gFunc_getmd5(time .. s2_ .. uin)
  local lang = get_game_lang() or "nil"
  return s2_, s2t_, pure_s2t_, time, uin, md5, lang
end

function RaceSystemServer:DownIcoSet(obj, url)
  local cachepath = self.dirpath .. "/" .. self:UrlToName(url)
  print("RaceSystemServer:DownIcoSet cachepath :", cachepath)
  if gFunc_isStdioFileExist(cachepath) then
    obj:setIcon(cachepath)
    return
  end
  local cachetemppath = cachepath .. "_"
  
  local function downend()
    if gFunc_isStdioFileExist(cachetemppath) then
      gFunc_renameStdioPath(cachetemppath, cachepath)
      if gFunc_isStdioFileExist(cachepath) then
        if obj then
          obj:setIcon(cachepath)
        end
        return
      end
    end
    if obj then
      obj:setIcon("ui://c_miniwork/miniwork0/img_noroom")
    end
  end
  
  ns_http.func.downloadPng(url, cachetemppath, nil, nil, downend)
end

function RaceSystemServer:DownloadImg(url, callback)
  local cachepath = self.dirpath .. "/" .. self:UrlToName(url)
  print("RaceSystemServer:DownIcoSet cachepath :", cachepath)
  if gFunc_isStdioFileExist(cachepath) then
    if callback then
      callback(cachepath)
    end
    return
  end
  local cachetemppath = cachepath .. "_"
  
  local function downend()
    if gFunc_isStdioFileExist(cachetemppath) then
      gFunc_renameStdioPath(cachetemppath, cachepath)
      if gFunc_isStdioFileExist(cachepath) then
        if callback then
          callback(cachepath)
        end
        return
      end
    end
    if callback then
      callback(nil)
    end
  end
  
  ns_http.func.downloadPng(url, cachetemppath, nil, nil, downend)
end

function RaceSystemServer:UrlToName(url)
  local ret = url
  local index, pos = string.find(ret, "//", 1, true)
  if index and pos then
    ret = string.sub(ret, pos + 1, -1)
  end
  index, pos = string.find(ret, "/", 1, true)
  if index and pos then
    ret = string.sub(ret, pos + 1, -1)
  end
  ret = string.gsub(ret, "/", "_")
  ret = string.gsub(ret, "/", "_")
  return ret
end

function RaceSystemServer:GetUrl()
  local url = ""
  if ns_version.raceSystemCfg and ns_version.raceSystemCfg.url then
    url = ns_version.raceSystemCfg.url
    return url
  end
  local envid = get_game_env()
  local url = ""
  if envid == 0 or envid == 2 then
    url = "https://wss.mini1.cn/"
  elseif envid == 1 then
    url = "http://wss.mini.me/"
  end
  return url
end

function RaceSystemServer:UrlAddBaseInfo(urlsub)
  local url = self:GetUrl() .. urlsub
  local s2_, s2t_, pure_s2t_, time, uin, md5, lang = self:GetPublicPtrame()
  url = url .. "?auth=" .. md5 .. "&time=" .. time .. s2t_ .. "&langId=" .. lang .. "&uid=" .. uin
  return url
end

function RaceSystemServer:GetEventMap(eventId, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/works/map")
  url = url .. "&eventId=" .. eventId
  self:Req(url, call, myself)
end

function RaceSystemServer:GetEventResouce(eventId, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/works/goods")
  url = url .. "&eventId=" .. eventId
  self:Req(url, call, myself)
end

function RaceSystemServer:GetContributeMap(eventId, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/works/map")
  url = url .. "&eventId=" .. eventId
  self:Req(url, call, myself)
end

function RaceSystemServer:GetWorks(uid, eventId, wid, call, myself)
  local url = self:GetUrl() .. "pub/v1/works"
  local lang = get_game_lang() or "nil"
  url = url .. "?uid=" .. uid .. "&eventId=" .. eventId .. "&wid=" .. wid .. "&langId=" .. lang
  self:Req(url, call, myself)
end

function RaceSystemServer:GetArticleContent(cid, eventId, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/chapter/content")
  url = url .. "&eventId=" .. eventId .. "&cid=" .. cid
  self:Req(url, call, myself)
end

function RaceSystemServer:GetMyWorks(wid, eventId, call, myself)
  local url = self:UrlAddBaseInfo("pu/v2/works")
  if wid then
    url = url .. "&eventId=" .. eventId .. "&wid=" .. wid
  else
    url = url .. "&eventId=" .. eventId .. "&wid="
  end
  self:Req(url, call, myself)
end

function RaceSystemServer:GetRankWorks(eventId, rankingType, page, perPage, state, call, myself)
  local url = self:UrlAddBaseInfo("pub/v1/works/ranking")
  url = url .. "&eventId=" .. eventId .. "&origin=1" .. "&rankingType=" .. rankingType .. "&page=" .. page .. "&perPage=" .. perPage .. "&state=" .. state
  print("GetRankWorks url", url)
  self:Req(url, call, myself)
end

function RaceSystemServer:GetHonor(eventId, call, myself)
  local url = self:UrlAddBaseInfo("pub/v1/honor")
  url = url .. "&eventId=" .. eventId
  self:Req(url, call, myself)
end

function RaceSystemServer:GetEvent(categoryId, status1, typeId, page, perPage, call, myself)
  local channel_id = isEducationalVersion and (GetClientInfo():getChannelId() or 0) or 0
  local lang = get_game_lang() or "nil"
  local url = self:GetUrl() .. "pub/v1/event"
  local s2_, s2t_, pure_s2t_, time, uin, md5, lang = self:GetPublicPtrame()
  url = url .. "?categoryId=" .. categoryId
  if status1 then
    url = url .. "&status=" .. status1
  else
    url = url .. "&status="
  end
  url = url .. "&typeId=" .. typeId .. "&page=" .. page .. "&perPage=" .. perPage .. "&mark=channel" .. "&channelId=" .. channel_id .. "&langId=" .. lang .. "&uid=" .. uin
  self:Req(url, call, myself)
end

function RaceSystemServer:GetEventlist(resourceType, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/events")
  local channel_id = isEducationalVersion and (GetClientInfo():getChannelId() or 0) or 0
  url = url .. "&resourceType=" .. resourceType .. "&mark=channel" .. "&channelId=" .. channel_id
  print("GetEventlist url", url)
  self:Req(url, call, myself)
end

function RaceSystemServer:GetReserve(eventId, call, myself)
  local url = self:UrlAddBaseInfo("pub/v1/works/apply")
  url = url .. "&eventId=" .. eventId
  self:Req(url, call, myself)
end

function RaceSystemServer:GetEventConfig(eventId, call, myself)
  local terminal = 0
  if not GetClientInfo():isPC() then
    terminal = 1
  end
  local languageId = get_game_lang() or "nil"
  local url = self:GetUrl() .. "pub/v1/config"
  url = url .. "?eventId=" .. eventId .. "&languageId=" .. languageId .. "&terminal=" .. terminal
  self:Req(url, call, myself)
end

function RaceSystemServer:GetMapAwardInfo(mapid, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/native/mapAwardInfo")
  local channel_id = isEducationalVersion and (GetClientInfo():getChannelId() or 0) or 0
  url = url .. "&channelid=" .. channel_id .. "&id=" .. mapid
  self:Req(url, call, myself)
end

function RaceSystemServer:GetGoodsAwardInfo(resourceid, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/native/goodsAwardInfo")
  local channel_id = isEducationalVersion and (GetClientInfo():getChannelId() or 0) or 0
  url = url .. "&mapId=" .. resourceid
  self:Req(url, call, myself)
end

function RaceSystemServer:GetUserCanEdit(mapId, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/resource/canEdit")
  url = url .. "&mapId=" .. mapId
  self:Req(url, call, myself)
end

function RaceSystemServer:GetEventStates(mapids, call, myself)
  local smapids = ""
  for k, v in ipairs(mapids) do
    if k == 1 then
      smapids = smapids .. v
    else
      smapids = smapids .. "," .. v
    end
  end
  local url = self:UrlAddBaseInfo("pu/v1/resource/eventStates")
  url = url .. "&mapIds=" .. smapids
  self:Req(url, call, myself)
end

function RaceSystemServer:Req(url, call, myself)
  local function endcall(ret)
    if ret then
      local reslt = json2table(ret)
      
      if reslt.code == ErrorCode.OK then
        if reslt and reslt.data then
          if myself then
            call(myself, reslt.data)
          else
            call(reslt.data)
          end
          return
        end
      elseif reslt.msg then
        ShowGameTips(reslt.msg)
      else
        print("req err", url)
      end
    else
      print("req err", url)
    end
    if myself then
      call(myself, nil)
    else
      call(nil)
    end
  end
  
  ns_http.func.rpc_string(url, endcall, nil, nil)
end

function RaceSystemServer:Like(wid, eventid, call, myself)
  local header = "Content-Type:application/x-www-form-urlencoded"
  local url = self:UrlAddBaseInfo("pu/v1/works/map")
  local tb = {}
  tb.wid = wid
  tb.eventid = eventid
  local postdata = self:GetBodyStr(tb)
  
  local function endcall(ret)
    self:DealPostCall(ret, call, myself)
  end
  
  ns_http.func.rpc_do_http_post(url, endcall, nil, postdata, header)
end

function RaceSystemServer:Contribute(eventid, param, call, myself)
  local url = self:UrlAddBaseInfo("pu/v2/works")
  url = url .. "&eventId=" .. eventid
  local header = "Content-Type:application/x-www-form-urlencoded"
  
  local function endcall(ret)
    self:DealPostCall(ret, call, myself)
  end
  
  local sendjson = "submittedWorksJson=" .. table2json(param)
  ns_http.func.rpc_do_http_post(url, endcall, nil, sendjson, header)
end

function RaceSystemServer:Reserve(eventid, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/works/apply")
  url = url .. "&eventId=" .. eventid
  local header = "Content-Type:application/x-www-form-urlencoded"
  
  local function endcall(ret)
    self:DealPostCall(ret, call, myself)
  end
  
  ns_http.func.rpc_do_http_post(url, endcall, nil, nil, header)
end

function RaceSystemServer:Undo(wid, eventid, call, myself)
  local url = self:UrlAddBaseInfo("pu/v1/works/cancel")
  local header = "Content-Type:application/x-www-form-urlencoded"
  local tb = {}
  tb.wid = wid
  tb.eventid = eventid
  local postdata = self:GetBodyStr(tb)
  
  local function endcall(ret)
    self:DealPostCall(ret, call, myself)
  end
  
  ns_http.func.rpc_do_http_post(url, endcall, nil, postdata, header)
end

function RaceSystemServer:DealPostCall(ret, call, myself)
  if ret then
    local reslt = json2table(ret)
    if reslt.code == ErrorCode.OK then
      if myself then
        call(myself, reslt)
      elseif call then
        call(reslt)
      end
      return
    elseif reslt.msg then
      ShowGameTips(reslt.msg)
    else
      print("pos err")
    end
  end
  if myself then
    call(myself, nil)
  elseif call then
    call(nil)
  end
end

function RaceSystemServer:UploadImages(paths, endcall, myself)
  self.upPaths = paths
  self.urls = {}
  self.pre = myself
  self.imagecall = endcall
  self.index = 1
  self:UploadImage(self.upPaths[self.index], self.UploadDown, self)
end

function RaceSystemServer:UploadDown(url)
  if url then
    table.insert(self.urls, url)
  end
  self.index = self.index + 1
  if self.index > #self.upPaths then
    self.imagecall(self.pre, self.urls)
    print("UploadDown", self.urls)
    return
  end
  self:UploadImage(self.upPaths[self.index], self.UploadDown, self)
end

function RaceSystemServer:UploadImage(path, endcall, myself)
  if not path then
    return
  end
  local mapserver = CClientUrl:GetUrlString("HttpMap")
  local url = mapserver .. "/miniw/map/?act=upload_pre&src_type=raceystem_ico"
  url = UrlAddAuth(url)
  local md5 = gFunc_getBigFileMd5(path)
  local reverpath = string.reverse(path)
  reverpath = string_trim(reverpath)
  local tempos, endpos = string.find(reverpath, ".", 1, true)
  reverpath = string.sub(reverpath, 1, tempos - 1)
  local ext = string.reverse(reverpath)
  
  local function callback_up_(ret1_, ret2_)
    if ret2_ == "progress" then
    elseif ret1_ == 200 then
      if type(ret2_) == "string" and string.sub(ret2_, 1, 3) == "ok:" then
        local token_ret = string.sub(ret2_, string.find(ret2_, ":") + 1)
        token_ret = string.reverse(token_ret)
        token_ret = string.sub(token_ret, 2)
        token_ret = string.reverse(token_ret)
        local pos = string.find(token_ret, "token")
        local pos2 = string.find(token_ret, "&")
        local tokenv = string.sub(token_ret, pos + 6, pos2 - pos)
        pos = string.find(token_ret, "node")
        pos2 = string.find(token_ret, "dir")
        local nodev = string.sub(token_ret, pos + 5, pos2 - 2)
        pos = string.find(token_ret, "dir")
        local dirv = string.sub(token_ret, pos + 4)
        local url = self:GetImageUrl(nodev, dirv, md5, ext)
        if myself then
          endcall(myself, url)
        else
          endcall(url)
        end
      end
    else
      Log("Upload Res:" .. path .. " Failed!!!")
      if myself then
        endcall(myself, nil)
      else
        endcall(nil)
      end
    end
  end
  
  local function callback_(ret)
    if ret and string.find(ret, "ok") then
      local pos = string.find(ret, ":")
      local upload_url = string.sub(ret, pos + 1)
      upload_url = string.reverse(upload_url)
      upload_url = string.sub(upload_url, 2)
      upload_url = string.reverse(upload_url)
      ns_http.func.upload_md5_file(path, upload_url, callback_up_)
    elseif myself then
      endcall(myself, nil)
    else
      endcall(nil)
    end
  end
  
  ns_http.func.rpc_string(url, callback_, nil, nil)
end

function RaceSystemServer:ReqResShopSkuInfo(resourceids, callback, myself)
  local function endcall(ids, data)
    if myself then
      callback(myself, ids, data)
    else
      callback(ids, data)
    end
  end
  
  GetInst("ResourceService"):ReqResShopSkuInfo(skuids, endcall, {
    clearemptyids = true,
    forcereq = true,
    isall = true
  })
end

function RaceSystemServer:GetImageUrl(node, dir, md5, extra)
  if not (node and dir) or not md5 then
    return ""
  end
  if type(mapservice.thumbnailServers) ~= "table" or not mapservice.thumbnailServers[1] then
    return ""
  end
  extra = extra or ""
  local url = ServerUrlReplaceNode(mapservice.thumbnailServers[1], node) .. tostring(node) .. "/" .. dir .. "/" .. md5 .. "." .. extra
  return url
end

function RaceSystemServer:GetBodyStr(tb, str)
  local isFirst = true
  if str then
    isFirst = #str == 0
  end
  local postStr = str or ""
  for key, value in pairs(tb) do
    postStr = postStr .. (isFirst and "" or "&") .. key .. "=" .. value
    isFirst = false
  end
  return postStr
end

function RaceSystemServer:ReqAddCancelCollect(resourceid, isCollect, call, myself)
  local function endcall()
    if myself then
      call(myself)
    else
      call()
    end
  end
  
  GetInst("ResourceService"):ReqAddCancelCollect(resourceid, isCollect, endcall)
end

function RaceSystemServer:DownloadResource(resourceid, call, myself)
  local function endcall(rspItemId, resData, isFinish)
    if myself then
      call(myself, rspItemId, resData, isFinish)
    else
      call(rspItemId, resData, isFinish)
    end
  end
  
  GetInst("ResourceService"):StartDownload(resourceid, nill, endcall)
end
