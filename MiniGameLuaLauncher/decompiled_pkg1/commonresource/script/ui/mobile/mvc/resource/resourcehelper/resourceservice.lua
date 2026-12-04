local ResourceService = Class("ResourceService")
local instance

function ResourceService:GetInst()
  if instance == nil then
    instance = ClassList.ResourceService.instance()
  end
  return instance
end

function ResourceService:Init()
  self.define = {}
  self.data = {
    shop = {},
    resource = {}
  }
  self.define.loopPicPath = "data/http/resource/shopFirstPageLoop%s.png_"
  self.define.changelessPicPath = "data/http/resource/shopFirstPageChangeless%s.png_"
  self.define.downloadThumbnailRoot = "data/http/resource/"
  self.define.thumbnailDefaultTex = "items/hand.png"
  self.define.pluginDefaultIconTex = "ui/mobile/texture0/bigtex/cjk_tydt02.png"
  self.define.zipDir = "data/http/resource/resshop"
  self.define.kindPageSkuMaxNum = 12
  self.define.kindRank = {
    "all",
    "select",
    "normal",
    "official"
  }
  self.define.download_res_success = true
  self.define.download_res_failed = false
  self.define.previewPluginDataPath = "data/preview"
  self.define.previewPluginZipDir = "data/preview/%s/iconGather"
  self.define.previewPluginTypeNameList = {
    "block",
    "actor",
    "item",
    "crafting",
    "furnace",
    "plot",
    "status"
  }
  self.data.downloadTaskList = {}
  self.data.downloadCountDown = 0
  self.data.skuDownloadTaskList = {}
  self.data.resDownloadTaskList = {}
  self.data.shop.skuInfoCache = {}
  self.data.shop.topic = {}
  self.data.shop.selfSkuList = {}
  self.data.shop.selfSkuMaxNum = 50
  self.data.shop.choiceList = {}
  self.data.shop.officialGoodsList = {}
  self.data.shop.playerGoodsList = {}
  self.data.shop.kindSkuMap = {}
  self.data.shop.collectList = {}
  self.data.shop.skuBuyList = {}
  self.data.shop.serSkuBuyList = {}
  self.data.shop.devSkinProList = {}
  self.data.shop.cancelDevSkinProList = {}
  self.data.shop.skuBuyListLoadMap = {}
  self.data.shop.skuBuyListServerMap = {}
  self.data.shop.unlockedResList = {}
  self.data.shop.down_count = 10
  self.data.resource.uploadedResList = {}
  self.data.resource.totalStorageSpace = 0
  self.data.resource.UploadedResMaxLimit = 0
  self.data.resource.uploadedPluginPackageList = {}
  self.data.resource.totalPluginPackageStorageSpace = 0
  self.data.resource.uploadPluginPackageMaxLimit = 0
  self.data.resource.serverKeepPluginPackage = {}
  self.data.resource.uploadedUIPackageList = {}
  self.data.resource.totalUIPackageStorageSpace = 0
  self.data.resource.uploadUIPackageMaxLimit = 2000
  self.data.resource.serverKeepUIPackage = {}
  self.data.resource.uploadedCustomAudioList = {}
  self.data.resource.uploadCustomAudioMaxLimit = 50
  self.data.resource.single_sound_size_limit = 10485760
  self.data.resource.totalCustomAudioStorageSpace = 1048576000
  self.data.resource.uploadedMidiList = {}
  self.data.resource.single_midi_size_limit = 1073741824
  self.data.resource.totalMidiStoreSpace = 1073741824
  self.data.resource.uploadMidiNumLimit = 50
  self.data.resource.uploadautotime = 300
  self.data.resource.uploadedCustomPicList = {}
  self.data.resource.uploadCustomPicMaxLimit = 50
  self.data.resource.single_pic_size_limit = 5242880
  self.data.resource.totalCustomPicStorageSpace = 52428800
  self.data.resource.pullState = 0
  self.data.resource.banResList = {}
  self.data.resource.previewRes = {}
  self.tempDownLoadMapId = {}
  self:InitResShopKindData()
end

function ResourceService:ClearServerData()
  self.data.shop.selfSkuList = {}
  self.data.shop.collectList = {}
  self.data.shop.skuBuyList = {}
  self.data.shop.devSkinProList = {}
  self.data.shop.serSkuBuyList = {}
  self.data.shop.skuBuyListLoadMap = {}
  self.data.shop.skuBuyListServerMap = {}
  self.data.shop.unlockedResList = {}
  self.data.resource.uploadedCustomAudioList = {}
  self.data.resource.uploadedMidiList = {}
end

function ResourceService:GetDef()
  return self.define
end

function ResourceService:GetData(tab, key)
  if not tab or not key then
    return {}
  end
  local data = self.data[tab]
  if not data then
    return {}
  end
  return data[key]
end

function ResourceService:Getserver()
  if not self.serverurl then
    self.serverurl = g_http_root_map
  end
  return self.serverurl
end

function ResourceService:InitResShopKindData()
  for k = 1, 2 do
    local kind = {}
    for i = 1, 3 do
      local order = {}
      for j = 1, 4 do
        local rank = {}
        for h = 1, 1 do
          local money = {}
          rank[h] = money
        end
        order[j] = rank
      end
      kind[i] = order
    end
    self.data.shop.kindSkuMap[k] = kind
  end
end

function ResourceService:GetResShopKindData(skutype, order, rank, money, sort)
  if skutype < 1 or 2 < skutype or order < 1 or 3 < order or rank < 1 or 4 < rank or money < 1 or 2 < money or type(sort) ~= "number" then
    return {}
  end
  local md = self.data.shop.kindSkuMap[skutype][order][rank][money]
  if not md then
    self.data.shop.kindSkuMap[skutype][order][rank][money] = {}
  end
  local data = self.data.shop.kindSkuMap[skutype][order][rank][money][sort]
  if not data then
    self.data.shop.kindSkuMap[skutype][order][rank][money][sort] = {}
  end
  return self.data.shop.kindSkuMap[skutype][order][rank][money][sort]
end

function ResourceService:SetResShopKindData(skutype, order, rank, money, sort, newdata)
  if skutype < 1 or 2 < skutype or order < 1 or 3 < order or rank < 1 or 4 < rank or money ~= 1 or type(sort) ~= "number" then
    return {}
  end
  local data = self.data.shop.kindSkuMap[skutype][order][rank][money][sort]
  if not data then
    self.data.shop.kindSkuMap[skutype][order][rank][money][sort] = {}
  else
    self.data.shop.kindSkuMap[skutype][order][rank][money][sort] = newdata
  end
end

function ResourceService:GetResUrl(node, dir, md5, extra)
  if not (node and dir) or not md5 then
    return ""
  end
  if type(mapservice.thumbnailServers) ~= "table" or not mapservice.thumbnailServers[1] then
    return ""
  end
  extra = extra or ""
  local url = ServerUrlReplaceNode(mapservice.thumbnailServers[1], node) .. tostring(node) .. "/" .. dir .. "/" .. md5 .. extra
  return url
end

function ResourceService:GetGenThumbnailPath(name)
  return self.define.zipDir .. "/" .. name
end

function ResourceService:GetSkuInfo(skuid)
  if not skuid then
    return nil
  end
  local skuinfo = self.data.shop.skuInfoCache[skuid]
  return skuinfo
end

function ResourceService:AddSku(skuinfo, islocal)
  if not (type(skuinfo) == "table" and skuinfo.uin) or not skuinfo.id then
    return ""
  end
  local skuid = "" .. skuinfo.uin .. "_" .. skuinfo.id
  self.data.shop.skuInfoCache[skuid] = skuinfo
  if not islocal and self:CheckIfInBuyList(skuid) == 0 then
    self.data.shop.skuBuyListLoadMap[skuid] = 1
  end
  skuinfo.downloadstatus = GetSkuDownloadStatus(skuid)
  skuinfo.status = GetSkuStatus(skuid)
  return skuid
end

function ResourceService:GetSkuThumbnailUrl(skuid)
  local skuinfo = self.data.shop.skuInfoCache[skuid]
  if not skuinfo or not skuinfo.thumb then
    return {}
  end
  local node, dir, md5list = skuinfo.thumb.node, skuinfo.thumb.dir, skuinfo.thumb.md5_list
  local isUpdating = GetInst("ResourceDataManager"):IsSelfPluginPackageInUpdating(skuinfo)
  if isUpdating and skuinfo.thumb_update then
    node, dir, md5list = skuinfo.thumb_update.node, skuinfo.thumb_update.dir, skuinfo.thumb_update.md5_list
  end
  if type(md5list) ~= "table" then
    return {}
  end
  local urllist = {}
  for i = 1, #md5list do
    table.insert(urllist, self:GetResUrl(node, dir, md5list[i], ".png"))
  end
  return urllist
end

function ResourceService:GetSkuUpdateThumbnailUrl(skuid)
  local skuinfo = self.data.shop.skuInfoCache[skuid]
  if not skuinfo or not skuinfo.thumb then
    return {}
  end
  local node, dir, md5list = skuinfo.thumb_update.node, skuinfo.thumb_update.dir, skuinfo.thumb_update.md5
  if type(md5list) ~= "table" then
    return {}
  end
  local urllist = {}
  for i = 1, #md5list do
    table.insert(urllist, self:GetResUrl(node, dir, md5list[i], ".png"))
  end
  return urllist
end

function ResourceService:GetSkuResourceInfo(skuid, justid)
  local skuinfo = self.data.shop.skuInfoCache[skuid]
  if not skuinfo or type(skuinfo.list_detail) ~= "table" then
    return {}
  end
  local list, reslist = {}, skuinfo.list_detail
  if not justid then
    for i = 1, #reslist do
      local obj = {
        skuid = skuid,
        id = "" .. skuinfo.uin .. "_" .. reslist[i].id,
        type = reslist[i].type,
        url = self:GetResUrl(reslist[i].node, reslist[i].dir, reslist[i].md5),
        uuid = reslist[i].uuid
      }
      table.insert(list, obj)
    end
  else
    for i = 1, #reslist do
      table.insert(list, "" .. skuinfo.uin .. "_" .. reslist[i].id)
    end
  end
  return list
end

function ResourceService:DownloadShopFirstPageLoopPic()
  local picConfig = GetInst("ResourceConfig"):GetCfgByKey("shopFirstPageLoopPics")
  for i = 1, #picConfig do
    local aPic = picConfig[i]
    local aPicUrl = aPic.picUrl
    local aPicId = aPic.picId
    local aPicPath = self:GetLoopPicFileNameByIndex(i)
    if not gFunc_isStdioDirExist("data/http/resource/") then
      gFunc_makeStdioDir("data/http/resource/")
    end
    ns_http.func.downloadPng(aPicUrl, aPicPath, nil, nil, nil)
  end
end

function ResourceService:GetLoopPicFileNameByIndex(index)
  local picId, picUrl = GetInst("ResourceConfig"):GetShopFirstPageLoopPicIdByIndex(index)
  local aPicPath = string.format(self.define.loopPicPath, picId .. "_" .. trimUrlFile(picUrl))
  return aPicPath
end

function ResourceService:GetChangelessPicFileNameByIndex(index)
  local picId, picUrl = GetInst("ResourceConfig"):GetShopFirstPageChangelessPicIdByIndex(index)
  local aPicPath = string.format(self.define.changelessPicPath, picId .. "_" .. trimUrlFile(picUrl))
  return aPicPath
end

function ResourceService:CheckTexSetErr(item)
  if item.SetPicIsErr and item:SetPicIsErr() then
    item:SetTexture(self.define.thumbnailDefaultTex)
    HandleCoverClipping(item)
  end
end

function ResourceService:GetResourceThumbnail(url, ui_obj_name, idx, callback, checkmd5)
  if ui_obj_name then
    getglobal(ui_obj_name):Hide()
  end
  if not url or url == "" then
    if callback then
      callback(idx, self.define.thumbnailDefaultTex, true)
    end
    if ui_obj_name then
      getglobal(ui_obj_name):Show()
      getglobal(ui_obj_name):SetTexture(self.define.thumbnailDefaultTex, true)
    end
    return
  end
  if not gFunc_isStdioDirExist(self.define.downloadThumbnailRoot) then
    gFunc_makeStdioDir(self.define.downloadThumbnailRoot)
  end
  
  local function resp(userdata, isexist)
    if not userdata then
      return
    end
    local path = iif(GetClientInfo():isPC(), userdata.filename, userdata.filename)
    if userdata.md5 then
      local file_md5 = gFunc_getSmallFileMd5(userdata.filename)
      if userdata.md5 ~= file_md5 then
        path = self.define.thumbnailDefaultTex
        gFunc_deleteStdioFile(userdata.filename)
      end
    end
    if userdata.callback then
      userdata.callback(userdata.idx, path, isexist)
    end
    if userdata.ui_obj_name then
      getglobal(userdata.ui_obj_name):Show()
      getglobal(userdata.ui_obj_name):SetTexture(path, true)
      self:CheckTexSetErr(getglobal(userdata.ui_obj_name))
    end
  end
  
  local filename = self.define.downloadThumbnailRoot .. trimUrlFile(url) .. "_"
  local userdata = {
    callback = callback,
    filename = filename,
    ui_obj_name = ui_obj_name,
    idx = idx
  }
  if checkmd5 then
    local tmpmd5 = trimUrlFile(url)
    local pos = string.find(tmpmd5, ".png")
    if pos then
      userdata.md5 = string.sub(tmpmd5, 1, pos - 1)
    end
  end
  local tasklist = self:CheckIfDownloading(filename)
  if gFunc_isStdioFileExist(filename) and (not tasklist or #tasklist == 0) then
    resp(userdata, true)
  else
    userdata.url = url
    table.insert(self.data.downloadTaskList, userdata)
    self:ReqNextThumbnail()
  end
end

function ResourceService:GetSkuCoverThumbnail(skuid, ui_obj_name, idx, callback)
  local function resp(userdata, isexist)
    if not userdata then
      return
    end
    local path = userdata.filename
    if userdata.md5 then
      local file_md5 = gFunc_getSmallFileMd5(userdata.filename)
      if userdata.md5 ~= file_md5 then
        path = self.define.thumbnailDefaultTex
        gFunc_deleteStdioFile(userdata.filename)
      end
    end
    if userdata.callback then
      userdata.callback(userdata.idx, path, isexist)
    end
    if userdata.ui_obj_name then
      getglobal(userdata.ui_obj_name):SetTexture(path, true)
      self:CheckTexSetErr(getglobal(userdata.ui_obj_name))
    end
  end
  
  local userdata = {
    callback = callback,
    filename = self.define.thumbnailDefaultTex,
    ui_obj_name = ui_obj_name,
    idx = idx
  }
  local skuinfo = self.data.shop.skuInfoCache[skuid]
  if not skuinfo or not skuinfo.thumb then
    resp(userdata, true)
    return
  end
  local node, dir, md5list = skuinfo.thumb.node, skuinfo.thumb.dir, skuinfo.thumb.md5_list
  if type(md5list) ~= "table" or #md5list < skuinfo.thumb_index then
    resp(userdata, true)
    return
  end
  local md5 = md5list[skuinfo.thumb_index]
  local url = self:GetResUrl(node, dir, md5, ".png")
  if not gFunc_isStdioDirExist(self.define.downloadThumbnailRoot) then
    gFunc_makeStdioDir(self.define.downloadThumbnailRoot)
  end
  local filename = self.define.downloadThumbnailRoot .. trimUrlFile(url) .. "_"
  userdata.filename = filename
  userdata.md5 = md5
  userdata.url = url
  local tasklist = self:CheckIfDownloading(filename)
  if gFunc_isStdioFileExist(filename) and (not tasklist or #tasklist == 0) then
    resp(userdata, true)
  else
    table.insert(self.data.downloadTaskList, userdata)
    self:ReqNextThumbnail()
  end
end

function ResourceService:CheckIfDownloading(filename)
  local tasklist = {}
  if not self.data.downloadTaskList or #self.data.downloadTaskList == 0 then
    return tasklist
  end
  for i = #self.data.downloadTaskList, 1, -1 do
    if self.data.downloadTaskList[i].filename == filename then
      table.insert(tasklist, i)
    end
  end
  return tasklist
end

function ResourceService:ReqNextThumbnail(load)
  if #self.data.downloadTaskList == 0 then
    return
  end
  local userdata = self.data.downloadTaskList[1]
  if not userdata.begintime or load then
    userdata.begintime = os.time()
    self.data.downloadCountDown = userdata.begintime
    ns_http.func.downloadFile(userdata.url, userdata.filename, userdata.md5, function(data, errorcode)
      self:RespNextThumbnail(data, errorcode)
    end, userdata)
  else
    local nowtime = os.time()
    if nowtime - userdata.begintime >= 10 then
      table.remove(self.data.downloadTaskList, 1)
      self:ReqNextThumbnail()
    end
  end
end

function ResourceService:RespNextThumbnail(data, errorcode)
  local tasklist = self:CheckIfDownloading(data.filename)
  if 0 < #tasklist then
    if errorcode ~= 0 or not gFunc_isStdioFileExist(data.filename) then
      data.filename = self.define.thumbnailDefaultTex
    end
    
    local function resp(userdata, isexist)
      if not userdata then
        return
      end
      local path = userdata.filename
      if gFunc_isStdioFileExist(path) then
        if userdata.md5 then
          local file_md5 = gFunc_getSmallFileMd5(path)
          if userdata.md5 ~= file_md5 then
            path = self.define.thumbnailDefaultTex
            gFunc_deleteStdioFile(userdata.filename)
          end
        end
      else
        path = self.define.thumbnailDefaultTex
      end
      if userdata.callback then
        userdata.callback(userdata.idx, path, isexist)
      end
      if userdata.ui_obj_name then
        getglobal(userdata.ui_obj_name):Show()
        getglobal(userdata.ui_obj_name):SetTexture(path, true)
      end
    end
    
    for i = 1, #tasklist do
      resp(self.data.downloadTaskList[tasklist[i]], false)
      table.remove(self.data.downloadTaskList, tasklist[i])
    end
  end
  self.data.downloadCountDown = 0
  self:ReqNextThumbnail()
end

function ResourceService:UpdateThumbnailDownload(deltatime)
  if self.data.downloadCountDown and self.data.downloadCountDown > 0 then
    self.data.downloadCountDown = self.data.downloadCountDown - deltatime
    if self.data.downloadCountDown <= 0 then
      self.data.downloadCountDown = 0
      if 0 < #self.data.downloadTaskList then
        table.remove(self.data.downloadTaskList, 1)
        self:ReqNextThumbnail(true)
      end
    end
  end
end

function ResourceService:ClearAllThumbnailTask()
  self.data.downloadTaskList = {}
end

function ResourceService:ReqPreUploadSku(skuinfo, callback)
  skuinfo = copy_table(skuinfo)
  ShowNoTransparentLoadLoop()
  
  local function zipSuccessCallBack(ret, data)
    if ret ~= 0 then
      HideNoTransparentLoadLoop()
      ShowGameTips(GetS(16313))
      return
    end
    local url = self:Getserver() .. "/miniw/map/?act=upload_pre&src_type=custom_model_thumb"
    url = UrlAddAuth(url)
    
    local function response(ret, userdata)
      if ret and string.find(ret, "ok") then
        local pos = string.find(ret, ":")
        local url = string.sub(ret, pos + 1)
        url = string.reverse(url)
        url = string.sub(url, 2)
        url = string.reverse(url)
        self:ReqUploadSkuResourcePicZip(url, userdata)
      else
        HideNoTransparentLoadLoop()
        if ret == "list_full" then
          ShowGameTips(GetS(16319))
        else
          ns_error_msg.show(ret, 3)
        end
      end
    end
    
    ns_http.func.rpc_string(url, response, {
      skuinfo = data.skuinfo,
      md5 = data.md5,
      callback = data.callback
    }, nil, true)
  end
  
  local data = {skuinfo = skuinfo, callback = callback}
  threadpool:work(function()
    if data.skuinfo.type == SkuType.plugin then
      DoPluginPreviewResZipAndUpload(data, zipSuccessCallBack)
    else
      DoResShopZipAndUpload(data, zipSuccessCallBack)
    end
  end)
end

function ResourceService:ReqUploadSkuResourcePicZip(url, userdata, forUpdate)
  local function response(ret1, ret2)
    if ret2 == "progress" then
    elseif ret1 == 200 then
      if type(ret2) == "string" and string.sub(ret2, 1, 3) == "ok:" then
        local token = string.sub(ret2, string.find(ret2, ":") + 1)
        token = string.reverse(token)
        token = string.sub(token, 2)
        token = string.reverse(token)
        if forUpdate then
          self:ReqUpdateSkuResource(userdata.skuinfo, token, userdata.md5, userdata.callback)
        else
          self:ReqCreateSku(userdata.skuinfo, token, userdata.md5, userdata.callback)
        end
      else
        HideNoTransparentLoadLoop()
      end
    else
      HideNoTransparentLoadLoop()
    end
  end
  
  ns_http.func.upload_md5_file(self.define.zipDir .. ".zip", url, response)
end

function ResourceService:ReqCreateSku(skuinfo, token, md5, callback)
  if type(skuinfo) ~= "table" then
    return -1
  end
  skuinfo.uuid = nil
  local url = self:Getserver() .. "/miniw/cm?act=addCmGoods&thumb_md5=" .. md5
  local uri = ""
  for k, v in pairs(skuinfo) do
    if k == "name" or k == "desc" or k == "pluginInfolist" and skuinfo.type == SkuType.plugin then
      uri = uri .. "&" .. k .. "=" .. gFunc_urlEscape(v)
    else
      uri = uri .. "&" .. k .. "=" .. v
    end
  end
  url = UrlAddAuth(url .. uri .. "&" .. token)
  print("enter here ResourceService:ReqCreateSku url = " .. url)
  
  local function response(ret, userdata)
    HideNoTransparentLoadLoop()
    self:RespCreateSku(ret, userdata)
  end
  
  ns_http.func.rpc(url, response, {callback = callback}, nil, true)
end

function ResourceService:RespCreateSku(ret, userdata)
  print("ResourceService:RespCreateSku(ret, userdata) ----------------")
  print(ret)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
    return
  end
  local skuid = ""
  if type(ret.data) == "table" and ret.data.id and ret.data.uin then
    skuid = self:AddSku(ret.data)
    if not self.data.shop.selfSkuList then
      self.data.shop.selfSkuList = {}
    end
    table.insert(self.data.shop.selfSkuList, skuid)
    GetInst("ResourceDataManager"):SetPublishedStatus(self:GetSkuResourceInfo(skuid))
  end
  if userdata.callback then
    userdata.callback(skuid)
  end
end

function ResourceService:ReqReUploadSku(skuid, callback)
  local url = self:Getserver() .. "/miniw/cm?act=retryGoodsJH&uin_goods_id=" .. skuid
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    self:RespReUploadSku(ret, userdata)
  end
  
  ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqReUploadSku")
  ns_http.func.rpc(url, response, {callback = callback}, nil, true)
end

function ResourceService:RespReUploadSku(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
    return
  end
  local skuid = ""
  if type(ret.data) == "table" and ret.data.id and ret.data.uin then
    skuid = self:AddSku(ret.data)
  end
  if userdata.callback then
    userdata.callback(skuid)
  end
end

function ResourceService:ReqRetryUploadSku(skuid, callback)
  local url = self:Getserver() .. "/miniw/cm?act=retryGoods_modification&uin_goods_id=" .. skuid
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    self:RespRetryUploadSku(ret, userdata)
  end
  
  ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqRetryUploadSku")
  ns_http.func.rpc(url, response, {callback = callback}, nil, true)
end

function ResourceService:RespRetryUploadSku(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
    return
  end
  local skuid = ""
  if type(ret.data) == "table" and ret.data.id and ret.data.uin then
    skuid = self:AddSku(ret.data)
  end
  if userdata.callback then
    userdata.callback(skuid)
  end
end

function ResourceService:reqEditSkuInfo(skuInfo, callback)
  if not skuInfo then
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=updateGoodsInfo"
  for k, v in pairs(skuInfo) do
    if k == "desc" then
      url = url .. "&" .. k .. "=" .. gFunc_urlEscape(v)
    else
      url = url .. "&" .. k .. "=" .. v
    end
  end
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    self:RespEditSkuInfo(ret, userdata)
  end
  
  ShowLoadLoopFrame(true, "file:ResourceService -- func:reqEditSkuInfo")
  ns_http.func.rpc(url, response, {callback = callback}, nil, true)
end

function ResourceService:RespEditSkuInfo(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
    return
  end
  if userdata.callback then
    userdata.callback()
  end
end

function ResourceService:ReqTopicList(callback)
  if not (self.data.shop.topic and self.data.shop.topic.topic) or not self.data.shop.topic.first_page then
    local file_name_, download_ = getLuaConfigFileInfo("res_shop_topic")
    
    local function resp(ret)
      self:RespTopicList(ret)
      if callback then
        callback()
      end
    end
    
    if not self.topicReq then
      self.topicReq = true
      ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.res_shop_topic, resp, "cdn")
    end
  elseif callback then
    callback()
  end
end

function ResourceService:RespTopicList(ret)
  local topic = {}
  if ret then
    local lang = get_game_lang()
    local index = ""
    if type(lang) == "number" and 0 < lang then
      index = "_" .. lang
    end
    topic.first_page = {}
    if ret.first_page and ret.first_page.loop then
      topic.first_page.loop = {}
      for i, v in ipairs(ret.first_page.loop) do
        v.name = v["name" .. index] or ""
        topic.first_page.loop[i] = v
      end
    end
    if ret.first_page and ret.first_page.static then
      topic.first_page.static = {}
      for i, v in ipairs(ret.first_page.static) do
        v.name = v["name" .. index] or ""
        topic.first_page.static[i] = v
      end
    end
    if ret.topic then
      topic.topic = {}
      for i, v in ipairs(ret.topic) do
        v.desc = v["desc" .. index] or ""
        v.title = v["title" .. index] or ""
        topic.topic[i] = v
      end
    end
  end
  self.data.shop.topic = topic
  if self.topicReq then
    self.topicReq = nil
  end
  local topicCtrl = GetInst("UIManager"):GetCtrl("ResourceShopTopic")
  if topicCtrl then
    topicCtrl:Refresh()
  end
end

function ResourceService:ReqResShopSkuInfo(skuids, callback, userdata)
  if not skuids or type(skuids) ~= "table" or #skuids == 0 then
    if callback then
      callback(skuids, userdata)
    end
    return
  end
  local reqskulist, skuid = {}, 0
  if userdata and userdata.forcereq then
    reqskulist = skuids
  else
    reqskulist = self:GetGoodsIDListOutsideCache(skuids)
  end
  if 0 < #reqskulist then
    local data = {
      skuids = skuids,
      reqskulist = reqskulist,
      callback = callback,
      userdata = userdata
    }
    ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqResShopSkuInfo")
    local list = table.concat(reqskulist, ",")
    local url = self:Getserver() .. "/miniw/cm?act=getGoodsInfoByList&list=" .. list
    url = UrlAddAuth(url)
    if userdata.isall then
      url = url .. "&select=purchase_list"
    end
    
    local function response(ret, userdata)
      ShowLoadLoopFrame(false)
      self:RespResShopSkuInfo(ret, userdata)
    end
    
    ns_http.func.rpc(url, response, data, nil, true)
  elseif callback then
    if userdata.clearemptyids then
      userdata.emptyids = {}
      userdata.validids = skuids
    end
    callback(skuids, userdata)
  end
end

function ResourceService:RespResShopSkuInfo(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  else
    local skuid, realtab = "", {}
    if type(ret.data) == "table" then
      for k, v in pairs(ret.data) do
        if type(v) == "table" and v.id and v.uin then
          skuid = self:AddSku(v)
        end
      end
    end
    if userdata.userdata and userdata.userdata.clearemptyids then
      local emptyids, validids = {}, {}
      for i = 1, #userdata.skuids do
        skuid = userdata.skuids[i]
        if not self.data.shop.skuInfoCache[skuid] then
          emptyids[skuid] = 1
        else
          if IsBreakRuleStatus(skuid) then
            local info = ret.data[i]
            if info and info.type == SkuType.model and info.list_detail and type(info.list_detail) == "table" then
              local resId = info.uin .. "_"
              for _, v in pairs(info.list_detail) do
                local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
                if ctrl and ctrl.AddToBanResList then
                  ctrl:AddToBanResList(resId .. v.id)
                end
              end
            end
          end
          table.insert(validids, skuid)
          if self:CheckIfInBuyList(skuid) == 0 then
            self.data.shop.skuBuyListLoadMap[skuid] = 1
          end
        end
      end
      userdata.userdata.emptyids = emptyids
      userdata.userdata.validids = validids
    end
    if userdata.callback then
      userdata.callback(userdata.skuids, userdata.userdata)
    end
    if GetInst("SceneEditorMsgHandler") and SceneEditorResourceDef and SceneEditorResourceDef.event and SceneEditorResourceDef.event.refresh_modpkg_state then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.refresh_modpkg_state, nil)
    end
  end
end

function ResourceService:CheckIfInBuyList(skuid)
  local status = self.data.shop.skuBuyListLoadMap[skuid]
  return status == nil and -1 or status
end

function ResourceService:CheckIfInSerBuyList(skuid)
  local status = self.data.shop.skuBuyListServerMap[skuid]
  return status == nil and -1 or status
end

function ResourceService:CheckIsInSkuBuyList(skuid)
  if self:CheckIfInBuyList(skuid) >= 0 or 0 <= self:CheckIfInSerBuyList(skuid) then
    return true
  end
  return false
end

function ResourceService:CheckSingleResIsBuy(skuid, resid)
  if skuid then
    local skuInfo = self:GetSkuInfo(skuid)
    if skuInfo and type(skuInfo.list_detail) == "table" and next(skuInfo.list_detail) then
      for i = 1, #skuInfo.list_detail do
        if not resid or skuInfo.list_detail[i].id == resid then
          local aResourceMd5 = skuInfo.list_detail[i].md5
          if self.data.shop.unlockedResList[aResourceMd5] then
            return true
          elseif resid then
            return false
          end
        end
      end
    end
  end
  return false
end

function ResourceService:GetGoodsIDListOutsideCache(skuids)
  local outside_list = {}
  local inside_list = {}
  for i = 1, #skuids do
    local skuid = skuids[i]
    if self.data.shop.skuInfoCache[skuid] then
      if self:CheckIfInBuyList(skuid) == 0 then
        table.insert(outside_list, skuid)
      else
        table.insert(inside_list, skuid)
      end
    else
      table.insert(outside_list, skuid)
    end
  end
  return outside_list, inside_list
end

function ResourceService:ReqPlayerSkuList(uin, callback)
  local url = self:Getserver() .. "/miniw/cm?act=getUinGoodsList"
  if uin ~= 0 then
    url = url .. "&op_uin=" .. uin
  end
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    self:RespPlayerSkuList(ret, userdata)
  end
  
  local data = {uin = uin, callback = callback}
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespPlayerSkuList(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  else
    if userdata.uin == 0 and type(ret.data) == "table" then
      self.data.shop.selfSkuList = ret.data or {}
      self.data.shop.selfSkuMaxNum = ret.count_limit or self.data.shop.selfSkuMaxNum
    end
    if userdata.callback then
      userdata.callback()
    end
  end
end

function ResourceService:ReqChangeSkuStatus(skuid, open, callback)
  if type(skuid) ~= "string" or type(open) ~= "number" then
    ShowGameTips(GetS(16314))
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=setGoodsOpen&uin_goods_id=" .. skuid .. "&open=" .. open
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    self:RespChangeSkuStatus(ret, userdata)
  end
  
  local data = {
    skuid = skuid,
    open = open,
    callback = callback
  }
  ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqChangeSkuStatus")
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespChangeSkuStatus(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  else
    local skuinfo = self.data.shop.skuInfoCache[userdata.skuid]
    if skuinfo then
      skuinfo.open = userdata.open
    end
    if userdata.callback then
      userdata.callback(userdata.skuid)
    end
  end
end

function ResourceService:ReqSkuPrizeStatus(skuid, callback)
  local skuinfo = self:GetSkuInfo(skuid)
  if skuinfo and skuinfo.prizeStatus ~= nil then
    callback(skuid, skuinfo.prizeStatus)
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=getPrizeStat&uin_goods_id=" .. skuid
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    self:RespSkuPrizeStatus(ret, userdata)
  end
  
  local data = {skuid = skuid, callback = callback}
  ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqSkuPrizeStatus")
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespSkuPrizeStatus(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  else
    local skuinfo = self.data.shop.skuInfoCache[userdata.skuid]
    if skuinfo then
      if ret.stat == "d" then
        skuinfo.prizeStatus = 1
      elseif ret.stat == "c" then
        skuinfo.prizeStatus = 2
      else
        skuinfo.prizeStatus = 0
      end
    end
    if userdata.callback then
      userdata.callback(userdata.skuid, skuinfo.prizeStatus or 0)
    end
  end
end

function ResourceService:ReqSetSkuPrizeStatus(skuid, status, callback)
  if not skuid or status ~= 1 and status ~= 2 then
    return
  end
  local skuinfo = self.data.shop.skuInfoCache[skuid]
  if not skuinfo or skuinfo.uin == AccountManager:getUin() then
    ShowGameTips(GetS(16304), 3)
    return
  elseif skuinfo.prizeStatus and skuinfo.prizeStatus ~= 0 then
    ShowGameTips(GetS(16305), 3)
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=prizeGoods&uin_goods_id=" .. skuid
  if status == 2 then
    url = url .. "&cai=1"
  end
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    self:RespSetSkuPrizeStatus(ret, userdata)
  end
  
  local data = {
    skuid = skuid,
    status = status,
    callback = callback
  }
  ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqSetSkuPrizeStatus")
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespSetSkuPrizeStatus(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  else
    local skuinfo = self.data.shop.skuInfoCache[userdata.skuid]
    if skuinfo then
      skuinfo.prizeStatus = userdata.status
      if skuinfo.prizeStatus == 1 then
        if not skuinfo.ding then
          skuinfo.ding = 0
        end
        skuinfo.ding = skuinfo.ding + 1
      else
        if not skuinfo.cai then
          skuinfo.cai = 0
        end
        skuinfo.cai = skuinfo.cai + 1
      end
    end
    if userdata.callback then
      userdata.callback(userdata.skuid, skuinfo.prizeStatus or 0)
    end
  end
end

function ResourceService:ReqSkuListByType(reqinfo, bshowloop, callback)
  if type(reqinfo) ~= "table" then
    ShowGameTips(GetS(16314), 3)
    return
  end
  if bshowloop then
    ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqSkuListByType")
  end
  local url = self:Getserver() .. "/miniw/cm?act=getGfGoodsList&limit=120"
  for k, v in pairs(reqinfo) do
    if k == "rank" then
      local rank = self.define.kindRank[v] or "all"
      url = url .. "&" .. k .. "=" .. rank
    elseif k == "order" then
      local order = 1
      if v == 2 or v == 3 then
        order = v == 2 and 5 or 4
      end
      url = url .. "&" .. k .. "=" .. order
    elseif k == "page" then
      if type(v) == "number" then
        local val = math.floor((v - 1) / 10) * self.define.kindPageSkuMaxNum * 10
        url = url .. "&offset=" .. val
      end
    elseif k == "bq" and v == 0 then
    elseif k == "clearall" then
    else
      url = url .. "&" .. k .. "=" .. v
    end
  end
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    if userdata.bshowloop then
      ShowLoadLoopFrame(false)
    end
    self:RespSkuListByType(ret, userdata)
  end
  
  local data = {
    bshowloop = bshowloop,
    reqinfo = reqinfo,
    callback = callback
  }
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespSkuListByType(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  else
    if type(ret.data) == "table" then
      local reqinfo = userdata.reqinfo
      local data = self:GetResShopKindData(reqinfo.type, reqinfo.order, reqinfo.rank, reqinfo.money, reqinfo.bq)
      if reqinfo.clearall or type(data) ~= "table" then
        self:SetResShopKindData(reqinfo.type, reqinfo.order, reqinfo.rank, reqinfo.money, reqinfo.bq, {})
        data = self:GetResShopKindData(reqinfo.type, reqinfo.order, reqinfo.rank, reqinfo.money, reqinfo.bq)
      end
      local pagedata = {}
      for i = 1, #ret.data do
        if 0 < #data and #data[#data] ~= self.define.kindPageSkuMaxNum then
          table.insert(data[#data], ret.data[i])
        else
          table.insert(pagedata, ret.data[i])
          if math.mod(i, self.define.kindPageSkuMaxNum) == 0 or i == #ret.data then
            table.insert(data, deep_copy_table(pagedata))
            pagedata = {}
          end
        end
      end
    end
    if userdata.callback then
      userdata.callback(userdata.reqinfo)
    end
  end
end

function ResourceService:ReqPlayerSkuBuyList(callback)
  local url = self:Getserver() .. "/miniw/cm?act=get_purchased_goodslist"
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    self:RespPlayerSkuBuyList(ret, userdata)
  end
  
  local data = {callback = callback}
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespPlayerSkuBuyList(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  else
    self.data.shop.serSkuBuyList = ret.data or {}
    local tempList = {}
    for _, v in pairs(self.data.shop.serSkuBuyList) do
      tempList[v] = 1
    end
    if self.data.shop.skuBuyList and 0 < #self.data.shop.skuBuyList then
      for _, v in pairs(self.data.shop.skuBuyList) do
        local skuInfo = self.data.shop.skuInfoCache[v]
        if skuInfo and skuInfo.type == SkuType.plugin and not tempList[v] then
          table.insert(self.data.shop.serSkuBuyList, v)
        end
      end
    end
    if userdata.callback then
      userdata.callback()
    end
  end
end

function ResourceService:ReqPlayerCollectList(callback)
  local url = self:Getserver() .. "/miniw/cm?act=getAudienceInfo"
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    self:RespPlayerCollectList(ret, userdata)
  end
  
  local data = {callback = callback}
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespPlayerCollectList(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    if ret.msg then
      ns_error_msg.show(ret.msg, 3)
    else
      MiniLogError("RespPlayerCollectList report null")
    end
  else
    self.data.shop.collectList = ret.data or {}
    self.data.shop.down_count = ret.down_count or 0
    if 0 > self.data.shop.down_count then
      self.data.shop.down_count = 0
    end
    if userdata.callback then
      userdata.callback()
    end
  end
end

function ResourceService:ReqAddCancelCollect(skuid, isdel, callback)
  if not skuid then
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=addCollect&uin_goods_id=" .. skuid
  if isdel then
    url = url .. "&del=1"
  end
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    HideNoTransparentLoadLoop()
    self:RespAddCancelCollect(ret, userdata)
  end
  
  local data = {
    skuid = skuid,
    isdel = isdel,
    callback = callback
  }
  ShowNoTransparentLoadLoop()
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:ReqSkinAddCancelCollect(itemId)
  if not itemId then
    return false
  end
  local isDel = true
  local skinCfgInfo = self.data.shop.devSkinProList[itemId]
  if not skinCfgInfo then
    skinCfgInfo = self.data.shop.cancelDevSkinProList[itemId]
    if not skinCfgInfo then
      return false
    end
    isDel = false
  end
  local map_id = skinCfgInfo.rely_map
  local product_id = skinCfgInfo.product_id
  if not map_id or not product_id then
    return false
  end
  local url = self:Getserver() .. "/miniw/kfz_shop?"
  local act = "del_collect_product"
  if not isDel then
    act = "add_collect_product"
  end
  url = url .. "act=" .. act
  url = url .. "&map_id=" .. map_id
  url = url .. "&product_id=" .. product_id
  local uin_ = AccountManager:getUin() or get_default_uin()
  local lang_ = get_game_lang() or "nil"
  local s2tpure, now_, auth_ = GetCommonReqParams()
  local param_pub = string.format("&s2t=%s&auth=%s&from=%s&language=%s&ct=%s", s2tpure, auth_, 2, lang_, now_)
  url = url .. param_pub
  
  local function response(ret, userdata)
    HideNoTransparentLoadLoop()
    if not CheckHttpRpcRet(ret) then
      return
    end
    if not ret then
      return
    end
    if ret.code ~= 0 then
      ns_error_msg.show(ret.msg, 3)
    else
      local cfg
      if userdata.isDel then
        cfg = self.data.shop.devSkinProList[userdata.itemId]
        if cfg then
          self.data.shop.cancelDevSkinProList[userdata.itemId] = cfg
          self.data.shop.devSkinProList[userdata.itemId] = nil
        end
      else
        cfg = self.data.shop.cancelDevSkinProList[userdata.itemId]
        if cfg then
          self.data.shop.devSkinProList[userdata.itemId] = cfg
          self.data.shop.cancelDevSkinProList[userdata.itemId] = nil
        end
      end
      if cfg then
        local ctrl = GetInst("UIManager"):GetCtrl("ResourceShopMine")
        if ctrl and ctrl.view and ctrl.GetListItemBySkuId then
          local item = ctrl:GetListItemBySkuId(userdata.itemId)
          if item then
            ctrl.view:ShowItemCollectBtn(item, not userdata.isDel)
          end
        end
      end
    end
  end
  
  local userdata = {itemId = itemId, isDel = isDel}
  ShowNoTransparentLoadLoop()
  ns_http.func.rpc(url, response, userdata, nil, true)
  return true
end

function ResourceService:RespAddCancelCollect(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  else
    local skuinfo = self.data.shop.skuInfoCache[userdata.skuid]
    if skuinfo then
      if not skuinfo.collect then
        skuinfo.collect = 0
      end
      skuinfo.collect = skuinfo.collect + (userdata.isdel and -1 or 1)
      if 0 > skuinfo.collect then
        skuinfo.collect = 0
      end
    end
    if not self.data.shop.collectList then
      self.data.shop.collectList = {}
    end
    if userdata.isdel then
      local ret, idx = self:GoodsIsSelfCollection(userdata.skuid)
      if ret then
        table.remove(self.data.shop.collectList, idx)
      end
    else
      table.insert(self.data.shop.collectList, userdata.skuid)
    end
    if userdata.callback then
      userdata.callback(userdata.skuid)
    end
  end
end

function ResourceService:ReqDelSku(skuid, callback)
  if not skuid then
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=delCmGoods&uin_goods_id=" .. skuid
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    self:RespDelSku(ret, userdata)
  end
  
  local data = {skuid = skuid, callback = callback}
  ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqDelSku")
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespDelSku(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  else
    threadpool:work(function()
      GetInst("ResourceDataManager"):SetDeletedPublishedResStatus(self:GetSkuResourceInfo(userdata.skuid))
    end)
    if not self.data.shop.selfSkuList then
      self.data.shop.selfSkuList = {}
    end
    for i = 1, #self.data.shop.selfSkuList do
      if userdata.skuid == self.data.shop.selfSkuList[i] then
        table.remove(self.data.shop.selfSkuList, i)
        break
      end
    end
    if userdata.callback then
      userdata.callback(userdata.skuid)
    end
  end
end

function ResourceService:StartDownload(skuid, userdata, callback)
  if not skuid then
    ShowGameTips(GetS(16314), 3)
    return
  elseif #self.data.skuDownloadTaskList >= 10 and not IsUserOuterChecker(AccountManager:getUin()) then
    ShowGameTips(GetS(16315), 3)
    return
  end
  for i = 1, #self.data.skuDownloadTaskList do
    if self.data.skuDownloadTaskList[i].skuid == skuid then
      ShowGameTips(GetS(16316), 3)
      return
    end
  end
  local reslist = GetInst("ResourceService"):GetSkuResourceInfo(skuid, true)
  if not GetInst("ResourceDataManager"):CanAddResIntoPublicRes(#reslist) then
    ShowGameTips(GetS(16153), 3)
    return
  end
  if IsUserOuterChecker(AccountManager:getUin()) then
    local skuinfo = self.data.shop.skuInfoCache[skuid]
    if not skuinfo then
      return
    end
    skuinfo.downloadstatus = SkuDownloadStatus.Downloading
    local data = {}
    data.userdata = userdata
    data.skuid = skuid
    data.callback = callback
    table.insert(self.data.skuDownloadTaskList, data)
    self:HandleSkuDownloadCallBack(skuid)
    self:ReqDownloadNextRes(true)
  else
    self:ReqStartDownload(skuid, userdata, callback)
  end
end

function ResourceService:ReqStartDownload(skuid, info, callback)
  if not skuid then
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=cm_download_request&uin_goods_id=" .. skuid
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    self:RespStartDownload(ret, userdata)
  end
  
  local data = {
    skuid = skuid,
    info = info,
    callback = callback
  }
  ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqStartDownload")
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespStartDownload(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    if ret.ret == 99 and ret.msg == "goods_no_exits" then
      ShowGameTips(GetS(33209))
    else
      ns_error_msg.show(ret.msg, 3)
    end
  else
    local skuinfo = self.data.shop.skuInfoCache[userdata.skuid]
    if not skuinfo then
      return
    end
    skuinfo.downloadstatus = SkuDownloadStatus.Downloading
    self.data.shop.down_count = ret.down_count or 0
    if 0 > self.data.shop.down_count then
      self.data.shop.down_count = 0
    end
    local data = {}
    data.userdata = userdata.info
    data.skuid = userdata.skuid
    data.callback = userdata.callback
    table.insert(self.data.skuDownloadTaskList, data)
    self:HandleSkuDownloadCallBack(userdata.skuid)
    self:ReqDownloadNextRes(true)
  end
end

function ResourceService:ReqDownloadNextRes(firststart)
  local skuid = ""
  if not self.data.resDownloadTaskList or #self.data.resDownloadTaskList == 0 then
    if #self.data.skuDownloadTaskList == 0 then
      return
    end
    skuid = self.data.skuDownloadTaskList[1].skuid
    local resinfolist = self:GetSkuResourceInfo(skuid)
    if type(resinfolist) ~= "table" or #resinfolist == 0 then
      local skuinfo = self.data.shop.skuInfoCache[skuid] or {}
      skuinfo.downloadstatus = SkuDownloadStatus.AlreadyDownload
      table.remove(self.data.skuDownloadTaskList, 1)
      self:ReqDownloadNextRes()
      return
    end
    self.data.resDownloadTaskList = resinfolist
  elseif firststart and self.data.resDownloadTaskList and #self.data.resDownloadTaskList > 0 then
    return
  end
  local resinfo = self.data.resDownloadTaskList[1]
  skuid = resinfo.skuid
  resinfo.begintime = os.time()
  local transData = {menuType = 1, skuid = skuid}
  if resinfo.type == PLUGIN_PACKAGE_TYPE then
    local function callback(errorcode, userdata, progress)
      if errorcode == PluginPackageErrorCode.OK then
        GetInst("ResourceDataManager"):DownloadResCompleteCallBack(userdata.skuid, userdata.id, self.define.download_res_success)
      elseif errorcode == PluginPackageErrorCode.DOWNING_PROGRESS then
        GetInst("ResourceDataManager"):DownloadResProgressCallBack(userdata.skuid, userdata.id, progress)
      else
        GetInst("ResourceDataManager"):DownloadResCompleteCallBack(userdata.skuid, userdata.id, self.define.download_res_failed)
      end
    end
    
    self:reqDownLoadPluginPackageRes(resinfo.url, resinfo.uuid, resinfo.type, resinfo, callback, resinfo.id)
  elseif resinfo.type == CUSTOM_MODEL_TYPE then
    self:reqDownLoadRes(resinfo.url, resinfo.id, resinfo.type, transData)
  end
end

function ResourceService:NotifySkuDownLoadRet(skuid, resid, isSuccess)
  if not skuid or not resid then
    return
  end
  if #self.data.skuDownloadTaskList == 0 or #self.data.resDownloadTaskList == 0 then
    return
  end
  local resinfo = self.data.resDownloadTaskList[1]
  if resinfo.skuid ~= skuid then
    return
  end
  local isexist = false
  for i = 1, #self.data.resDownloadTaskList do
    if self.data.resDownloadTaskList[i].id == resid then
      table.remove(self.data.resDownloadTaskList, i)
      isexist = true
      break
    end
  end
  self:HandleSkuDownloadCallBack(skuid, {
    resid = resid,
    progress = 100,
    isSuccess = isSuccess
  })
  if 0 < #self.data.resDownloadTaskList then
    self:ReqDownloadNextRes()
    return
  end
  local isNeedUpload = true
  local skuinfo = self.data.shop.skuInfoCache[skuid]
  if skuinfo then
    local reslist = GetInst("ResourceService"):GetSkuResourceInfo(skuid)
    local checktab = GetInst("ResourceDataManager"):CheckResLocalStatus(reslist)
    for i = 1, #reslist do
      if not checktab[reslist[i].id] then
        isNeedUpload = false
        break
      end
    end
    skuinfo.downloadstatus = SkuDownloadStatus.AlreadyDownload
    if self.data.shop.skuBuyListLoadMap[skuid] == nil then
      self:AddGoodsInBuyList(skuid)
    end
    self.data.shop.skuBuyListLoadMap[skuid] = 1
    self:SetMineDataToLocal("Buylist", {skuid = skuid, skuinfo = skuinfo})
  end
  self:HandleSkuDownloadCallBack(skuid, nil, true, isNeedUpload)
  if IsUserOuterChecker(AccountManager:getUin()) then
    isNeedUpload = false
  end
  if isNeedUpload then
    local url = self:Getserver() .. "/miniw/cm?act=cm_download_ret&uin_goods_id=" .. skuid
    url = UrlAddAuth(url)
    
    local function response(ret)
      if type(ret) ~= "table" or ret.ret ~= 0 then
        return
      end
      self.data.shop.down_count = ret.down_count or 0
      if 0 > self.data.shop.down_count then
        self.data.shop.down_count = 0
      end
    end
    
    ns_http.func.rpc(url, response, nil, nil, true)
  end
  if DeveloperWelfareReport then
    DeveloperWelfareReport:reportDownResource(skuid)
  end
  if #self.data.skuDownloadTaskList > 0 then
    self:ReqDownloadNextRes()
  end
end

function ResourceService:NotifySkuDownLoadProgress(skuid, resid, progress)
  self:HandleSkuDownloadCallBack(skuid, {resid = resid, progress = progress})
end

function ResourceService:HandleSkuDownloadCallBack(skuid, data, needRemove, isloadall)
  for i = 1, #self.data.skuDownloadTaskList do
    if self.data.skuDownloadTaskList[i].skuid == skuid then
      if self.data.skuDownloadTaskList[i].callback then
        self.data.skuDownloadTaskList[i].callback(skuid, data or self.data.skuDownloadTaskList[i].userdata, {needRemove = needRemove, isloadall = isloadall})
      end
      if needRemove then
        table.remove(self.data.skuDownloadTaskList, i)
      end
      break
    end
  end
end

function ResourceService:UpdateSkuDownload(deltatime)
  if #self.data.skuDownloadTaskList > 0 and 0 < #self.data.resDownloadTaskList then
    local resinfo = self.data.resDownloadTaskList[1]
    if resinfo then
      local nowtime = os.time()
      if nowtime - resinfo.begintime > 300 then
        self:ClearAllSkuDownloadTask()
      end
    end
  end
end

function ResourceService:ClearAllSkuDownloadTask()
  local skuid = ""
  for i = 1, #self.data.skuDownloadTaskList do
    if self.data.skuDownloadTaskList[i].callback then
      skuid = self.data.skuDownloadTaskList[i].skuid
      local skuinfo = self:GetSkuInfo(skuid)
      if skuinfo then
        skuinfo.downloadstatus = SkuDownloadStatus.Download
      end
      self.data.skuDownloadTaskList[i].callback(skuid, self.data.skuDownloadTaskList[i].userdata)
    end
  end
  self.data.skuDownloadTaskList = {}
  self.data.resDownloadTaskList = {}
end

function ResourceService:InitResShopMineData()
  threadpool:work(function()
    self:ReqPlayerBuyData()
  end)
  self:ReqPlayerSkuData()
  self:ReqPlayerCollectData()
  threadpool:work(function()
    self:ReqDevelopCensorData()
  end)
end

function ResourceService:ReqPlayerBuyData(forcereq)
  local function locadLocBuylist()
    self.data.shop.skuBuyList = {}
    
    local list = self:GetMineDataToLocal("Buylist")
    if list and type(list) == "table" then
      for k, v in pairs(list) do
        if GetSkuStatus(k) ~= SkuStatus.BreakRule then
          table.insert(self.data.shop.skuBuyList, k)
          self.data.shop.skuBuyListLoadMap[k] = 0
          self:AddSku(v, true)
        end
      end
    end
  end
  
  locadLocBuylist()
  self:ReqPlayerSkuBuyList(function()
    self:ReqResShopSkuInfo(self.data.shop.serSkuBuyList, function(ids, data)
      if data and data.validids and next(data.validids) then
        for i = #data.validids, 1, -1 do
          local skuid = data.validids[i]
          if self:CheckIfInBuyList(skuid) < 0 and GetSkuStatus(skuid) ~= SkuStatus.BreakRule then
            table.insert(self.data.shop.skuBuyList, skuid)
            self.data.shop.skuBuyListServerMap[skuid] = 0
            local skuInfo = self:GetSkuInfo(skuid)
            if skuInfo and type(skuInfo.list_detail) == "table" and next(skuInfo.list_detail) then
              for i = 1, #skuInfo.list_detail do
                local aResourceMd5 = skuInfo.list_detail[i].md5
                if not self.data.shop.unlockedResList[aResourceMd5] then
                  self.data.shop.unlockedResList[aResourceMd5] = 1
                end
              end
            end
          end
        end
      end
      if GetInst("UIManager"):GetCtrl("ResourceShopFirstPage") then
        GetInst("UIManager"):GetCtrl("ResourceShopFirstPage"):UpdateCurChoiceList()
      end
      if GetInst("UIManager"):GetCtrl("ResourceShopMine", "uiCtrlOpenList") then
        GetInst("UIManager"):GetCtrl("ResourceShopMine"):SelectUpdatePageView("Buy")
      end
      if GetInst("UIManager"):GetCtrl("MaterialLibFirstPage") then
        GetInst("UIManager"):GetCtrl("MaterialLibFirstPage"):UpdateCurChoiceList()
      end
      if GetInst("UIManager"):GetCtrl("MaterialLibMine", "uiCtrlOpenList") then
        GetInst("UIManager"):GetCtrl("MaterialLibMine"):SelectUpdatePageView("Buy")
      end
    end, {
      clearemptyids = true,
      forcereq = forcereq,
      isall = true
    })
  end)
end

function ResourceService:AddGoodsInBuyList(skuid)
  if self.data.shop.skuBuyList and next(self.data.shop.skuBuyList) then
    for i = 1, #self.data.shop.skuBuyList do
      local curSkuid = self.data.shop.skuBuyList[i]
      if curSkuid == skuid then
        return
      end
    end
    table.insert(self.data.shop.skuBuyList, skuid)
  end
end

function ResourceService:ReqPlayerSkuData(forcereq)
  self:ReqPlayerSkuList(0, function()
    self:ReqResShopSkuInfo(self.data.shop.selfSkuList, function(ids, data)
      if data and data.emptyids and data.emptyids ~= {} then
        for i = #self.data.shop.selfSkuList, 1, -1 do
          local skuid = self.data.shop.selfSkuList[i]
          if data.emptyids[skuid] then
            table.remove(self.data.shop.selfSkuList, i)
          end
        end
      end
      if GetInst("UIManager"):GetCtrl("ResourceShopMine", "uiCtrlOpenList") then
        GetInst("UIManager"):GetCtrl("ResourceShopMine"):SelectUpdatePageView("Sell")
      end
      if GetInst("UIManager"):GetCtrl("MaterialLibMine", "uiCtrlOpenList") then
        GetInst("UIManager"):GetCtrl("MaterialLibMine"):SelectUpdatePageView("Sell")
      end
    end, {clearemptyids = true, forcereq = forcereq})
  end)
end

function ResourceService:ReqPlayerCollectData(forcereq)
  self:ReqPlayerCollectList(function()
    self:ReqResShopSkuInfo(self.data.shop.collectList, function(ids, data)
      if data and data.emptyids and data.emptyids ~= {} then
        for i = #self.data.shop.collectList, 1, -1 do
          local skuid = self.data.shop.collectList[i]
          local finalGoodsIDList = {}
          local status = GetSkuStatus(skuid)
          if data.emptyids[skuid] or status ~= SkuStatus.ReviewPass and status ~= SkuStatus.Lock and (status ~= SkuStatus.Review and status ~= SkuStatus.Updating or not IsUserOuterChecker(AccountManager:getUin())) then
            table.remove(self.data.shop.collectList, i)
          end
        end
      end
      if GetInst("UIManager"):GetCtrl("ResourceShopMine", "uiCtrlOpenList") then
        GetInst("UIManager"):GetCtrl("ResourceShopMine"):SelectUpdatePageView("Collect")
      end
      if GetInst("UIManager"):GetCtrl("MaterialLibMine", "uiCtrlOpenList") then
        GetInst("UIManager"):GetCtrl("MaterialLibMine"):SelectUpdatePageView("Collect")
      end
    end, {clearemptyids = true, forcereq = forcereq})
  end)
end

function ResourceService:ReqDevelopCensorData(forcereq)
  if not GetInst("NewDeveloperStoreSkinDataHelper"):IsChecker() then
    return
  end
  GetInst("NewDeveloperStoreSkinDataHelper"):ReqGetCensorProduct(function(data)
    if not data or not data.skin_collect then
      return
    end
    local skinCollectList = data.skin_collect
    local len = #skinCollectList
    for i = len, 1, -1 do
      local cfg = skinCollectList[i].config
      if not (cfg and cfg.consor_data) or not cfg.consor_data.modelInfo then
        table.remove(skinCollectList, i)
      end
    end
    local authorUins = {}
    local authorNameInfo = {}
    for k, v in pairs(skinCollectList) do
      local profileData = t_exhibition.getRetFromPool(v.author_uin)
      if not profileData then
        table.insert(authorUins, v.author_uin)
      elseif profileData.profile and profileData.profile.RoleInfo then
        local authorName = profileData.profile.RoleInfo.NickName
        if authorName then
          authorNameInfo[v.author_uin] = authorName
        end
      end
    end
    if 0 < #authorUins then
      local str_uin_list = table.concat(authorUins, "-")
      local ret = self:ReqAuthorProfileBatch(str_uin_list)
      if ret and type(ret) == "table" then
        for i, value in ipairs(ret) do
          t_exhibition.setRetToPoolByUin(value, value.uin)
          if value.profile and value.profile.RoleInfo then
            local authorName = value.profile.RoleInfo.NickName
            if authorName then
              local strUin = tostring(value.uin)
              authorNameInfo[strUin] = authorName
            end
          end
        end
      end
    end
    MiniLog("---authorNameInfo--", table.tostring(authorNameInfo))
    local map_ids = {}
    for k, v in pairs(skinCollectList) do
      local map_id = v.map_id
      local ishave = false
      for _, id in ipairs(map_ids) do
        if id == map_id then
          ishave = true
        end
      end
      if not ishave then
        table.insert(map_ids, map_id)
      end
    end
    if 0 < #map_ids then
      local SearchService = GetInst("SearchPlatformService")
      if isAbroadEvn() then
        SearchService = GetInst("NSearchPlatformService")
      end
      local maps = SearchService:SyncReqMapInfo(map_ids, nil, true, false)
      if maps then
        for i, v in ipairs(skinCollectList) do
          local haveMap = false
          local mapId = tonumber(v.map_id)
          for k, map in ipairs(maps) do
            if mapId == map.owid then
              haveMap = true
              break
            end
          end
          if not haveMap then
            table.remove(skinCollectList, i)
          end
        end
        for _, map in ipairs(maps) do
          local worldDesc
          for j = 0, AccountManager:getMyWorldList():getNumWorld() - 1 do
            local wdesc = AccountManager:getMyWorldList():getWorldDesc(j)
            if wdesc then
              local fowid = 0 < wdesc.fromowid and wdesc.fromowid or wdesc.worldid
              if fowid == map.owid and wdesc.shareVersion == map.share_version then
                worldDesc = wdesc
                break
              end
            end
          end
          if not worldDesc or worldDesc.openpushtype >= 3 then
            local isHave = false
            for k, id in ipairs(self.tempDownLoadMapId) do
              if map.owid == id then
                isHave = true
                break
              end
            end
            if not isHave then
              table.insert(self.tempDownLoadMapId, map.owid)
              MiniLog([[

-ls--download--map.owid--]], map.owid)
              DownloadMap(map, {})
            end
          else
            for i, v in ipairs(skinCollectList) do
              local mapId = tonumber(v.map_id)
              if mapId == map.owid then
                v.worldid = worldDesc.worldid
              end
            end
          end
        end
        for k, v in pairs(skinCollectList) do
          local cfg = v.config
          if cfg and cfg.consor_data and cfg.consor_data.modelInfo then
            local authorUin = v.author_uin
            local mapId = v.map_id
            cfg.rely_map = mapId
            cfg.worldid = v.worldid
            cfg.authorUin = authorUin
            cfg.authorName = authorNameInfo[authorUin] or ""
            cfg.consor_data.authorName = authorNameInfo[authorUin] or ""
            cfg.consor_data.author_uin = authorUin
            local keyId = mapId .. "_" .. v.product_id
            self.data.shop.devSkinProList[keyId] = cfg
            if cfg.worldid then
              self:loadMapModelWithoutCheck(keyId)
            end
          end
        end
      end
    end
  end)
end

function ResourceService:loadMapModelWithoutCheck(keyId, reLoad)
  if not keyId then
    return
  end
  local v = self.data.shop.devSkinProList[keyId]
  local modeltype = v.consor_data.modelInfo.modeltype
  local modelfilename = v.consor_data.modelInfo.modelfilename
  local modelClass = v.consor_data.modelInfo.modelClass
  local mapId = tonumber(v.worldid)
  local authorUin = tonumber(v.authorUin)
  MiniLog([[

-ls----ResourceService:loadMapModelWithoutCheck---]], mapId, v.consor_data.modelInfo.modelID, v.rely_map)
  if modeltype and modelfilename and modelClass and mapId and authorUin then
    CustomModelMgr:loadMapCustomModelData(mapId, authorUin, "", 0, 0, true)
    FullyCustomModelMgr:loadMapFullyCustomModelData(mapId, -998)
    ImportCustomModelMgr:loadMapImportCustomModelData(mapId, authorUin)
    if not reLoad then
      self:findModelData(keyId)
    end
  end
end

function ResourceService:SetDownloadMapWithoutCheck(fromowid, owid)
  if ClientCurGame and ClientCurGame:isInGame() or getglobal("LoadingFrame"):IsShown() then
    return
  end
  MiniLog("-ls----ResourceService:SetDownloadMapWithoutCheck--0-", fromowid, owid)
  if not fromowid or not mapservice.mapInfoCache[fromowid] then
    return
  end
  local map = mapservice.mapInfoCache[fromowid]
  local state = GetMapDownloadBtnState(map)
  if state.buttontype ~= DOWNBTN_ENTERWORLD then
    return
  end
  local isIn = self:IsInDevSkinProList(map.owid)
  MiniLog("-ls----ResourceService:SetDownloadMapWithoutCheck--00-", isIn)
  if not isIn then
    if self.tempDownLoadMapId and #self.tempDownLoadMapId > 0 then
      local firstMapId = self.tempDownLoadMapId[1]
      local firstMap = mapservice.mapInfoCache[firstMapId]
      if firstMap then
        local firstMapState = GetMapDownloadBtnState(firstMap)
        if firstMapState and firstMapState.buttontype ~= DOWNBTN_ENTERWORLD then
          self.CheckIsNextDown()
        end
      end
    end
    return
  end
  local worldDesc
  for j = 0, AccountManager:getMyWorldList():getNumWorld() - 1 do
    local wdesc = AccountManager:getMyWorldList():getWorldDesc(j)
    if wdesc then
      local fowid = 0 < wdesc.fromowid and wdesc.fromowid or wdesc.worldid
      if fowid == map.owid and wdesc.shareVersion == map.share_version then
        worldDesc = wdesc
        break
      end
    end
  end
  MiniLog("-ls----ResourceService:SetDownloadMapWithoutCheck--1-", worldDesc, map.owid)
  if worldDesc then
    for k, v in pairs(self.data.shop.devSkinProList) do
      if map.owid == tonumber(v.rely_map) then
        v.worldid = worldDesc.worldid
        self:loadMapModelWithoutCheck(k)
      end
    end
  end
  self:CheckIsNextDown(map.owid)
end

function ResourceService:IsInDevSkinProList(mapId)
  local isIn = false
  for k, v in pairs(self.tempDownLoadMapId) do
    if mapId == v then
      isIn = true
      break
    end
  end
  return isIn
end

function ResourceService:findModelData(keyId)
  if not keyId or not self.data.shop.devSkinProList[keyId] then
    return
  end
  local v = self.data.shop.devSkinProList[keyId]
  local modelData
  local modeltype = v.consor_data.modelInfo.modeltype
  local modelfilename = v.consor_data.modelInfo.modelfilename
  local modelClass = v.consor_data.modelInfo.modelClass
  local newModelClass
  if modeltype and modelfilename and modelClass then
    local typeList = {
      MAP_MODEL_CLASS,
      RES_MODEL_CLASS,
      PREVIEW_MODEL_CLASS
    }
    if modeltype == ACTOR_MODEL then
      for _, modelType in ipairs(typeList) do
        modelData = CustomModelMgr:findCustomActorModelData(modelType, modelfilename)
        if modelData then
          newModelClass = modelType
          break
        end
      end
    elseif modeltype < ACTOR_MODEL then
      for _, modelType in ipairs(typeList) do
        modelData = CustomModelMgr:getCustomModel(modelType, modelfilename)
        if modelData then
          newModelClass = modelType
          break
        end
      end
    elseif modeltype >= FULLY_BLOCK_MODEL and modeltype <= FULLY_PACKING_CUSTOM_MODEL then
      for _, modelType in ipairs(typeList) do
        modelData = FullyCustomModelMgr:findFullyCustomModel(modelType, modelfilename, true)
        if modelData then
          newModelClass = modelType
          break
        end
      end
    elseif modeltype >= IMPORT_BLOCK_MODEL and modeltype <= IMPORT_MODEL_MAX then
      for _, modelType in ipairs(typeList) do
        modelData = ImportCustomModelMgr:findImportCustomModel(modelType, modelfilename)
        if modelData then
          newModelClass = modelType
          break
        end
      end
    end
    MiniLog([[

-ls----ResourceService:findModelData--]], modelData, keyId, newModelClass, modelClass)
    if newModelClass and newModelClass ~= modelClass then
      self.data.shop.devSkinProList[keyId].consor_data.modelInfo.modelClass = newModelClass
    end
  end
  return modelData
end

function ResourceService:SortDevSkinProList(goodsData)
  if not (goodsData and type(goodsData) == "table" and self.data.shop.devSkinProList) or type(self.data.shop.devSkinProList) ~= "table" then
    return
  end
  local newGoodsData = {}
  local haveModelList = {}
  local noModelList = {}
  for i, v in ipairs(goodsData) do
    local modelData = self:findModelData(v.id)
    if modelData then
      table.insert(haveModelList, v)
    else
      table.insert(noModelList, v)
    end
  end
  newGoodsData = haveModelList
  for i, v in ipairs(noModelList) do
    table.insert(newGoodsData, v)
  end
  return newGoodsData
end

function ResourceService:isHaveModelData(keyId)
  if not keyId then
    return false
  end
  local modelData = self:findModelData(keyId)
  if modelData then
    return true
  else
    return false
  end
end

function ResourceService:CheckIsNextDown(delMapId)
  if delMapId then
    local len = #self.tempDownLoadMapId
    for i = len, 1, -1 do
      local v = self.tempDownLoadMapId[i]
      if delMapId == v then
        table.remove(self.tempDownLoadMapId, i)
      end
    end
  end
  MiniLog([[

-ls----ResourceService:CheckIsNextDown--]], table.tostring(self.tempDownLoadMapId))
  if #self.tempDownLoadMapId > 0 then
    local mapId = self.tempDownLoadMapId[1]
    local map = GetMapInfoFromCache and GetMapInfoFromCache(mapId) or mapservice.mapInfoCache[mapId]
    DownloadMap(map, {})
  elseif IsUIFrameShown("ResourceShopMine") then
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceShopMine")
    if ctrl and ctrl.define.curSelectType == ctrl.define.selectType.devStore and ctrl.ShowCurPageView then
      ctrl:ShowCurPageView()
    end
  end
end

function ResourceService:IsCanShowDevStore()
  return #self.tempDownLoadMapId == 0
end

function ResourceService:SetMineDataToLocal(tag, data)
  if tag and data then
    threadpool:work(function()
      if tag == "Selllist" or tag == "Collectlist" then
        setkv(tag, data, "ResourceShopMine")
      elseif tag == "Buylist" and data.skuid and data.skuinfo then
        setkv(data.skuid, data.skuinfo, "ResourceShopMineBuy")
      end
    end)
  end
end

function ResourceService:GetMineDataToLocal(tag)
  if tag then
    if tag == "Selllist" or tag == "Collectlist" then
      return getkv(tag, "ResourceShopMine") or {}
    elseif tag == "Buylist" then
      return getallkv("ResourceShopMineBuy") or {}
    end
  end
  return {}
end

function ResourceService:GoodsIsSelfCollection(skuid)
  local list = self.data.shop.collectList
  if list and 0 < #list then
    for i = 1, #list do
      if list[i] == skuid then
        return true, i
      end
    end
    return false
  else
    return false
  end
end

function ResourceService:GoodsIsInList(skuid, type)
  local list = self:GetData("shop", type)
  if list and 0 < #list then
    for i = 1, #list do
      if list[i] == skuid then
        return true, i
      end
    end
    return false
  else
    return false
  end
end

function ResourceService:ReqFirstPageChoiceList(callback)
  if 0 == #self.data.shop.officialGoodsList and 0 == #self.data.shop.playerGoodsList then
    local url = self:Getserver() .. "/miniw/cm?" .. "act=getGfGoodsListRecommend"
    url = url .. "&type=1"
    url = url .. "&order=5"
    url = url .. "&limit=60"
    url = UrlAddAuth(url)
    
    local function resp(ret)
      print("ReqFirstPageChoiceList:resp:")
      print(ret)
      if ret and ret.ret == 0 then
        if ret.data.official then
          self.data.shop.officialGoodsList = ret.data.official
        end
        if ret.data.default then
          self.data.shop.playerGoodsList = ret.data.default
        end
      end
      if callback then
        callback(self.data.shop.officialGoodsList, self.data.shop.playerGoodsList)
      end
    end
    
    ns_http.func.rpc(url, resp, nil, nil, true)
  elseif callback then
    callback(self.data.shop.officialGoodsList, self.data.shop.playerGoodsList)
  end
end

function ResourceService:SetGoodsChosen(goodsid, ischosen)
  if CSOWorld:isGmCommandsEnabled() then
    Log("SetMapChosen: owid=" .. goodsid .. "  ischosen=" .. tostring(ischosen))
    if ischosen then
      ShowGameTips("Set Goods Chosen")
    else
      ShowGameTips("Cancel Goods Chosen")
    end
    if ResourceCenter.reqSetGoodsChosen then
      ResourceCenter:reqSetGoodsChosen(goodsid, ischosen)
    end
  end
end

function ResourceService:SetGoodsBlack(goodsid, isblack)
  if CSOWorld:isGmCommandsEnabled() then
    if isblack then
      ShowGameTips("Set Goods Black")
    else
      ShowGameTips("Cancel Goods Black")
    end
    if ResourceCenter.reqSetGoodsBlack then
      ResourceCenter:reqSetGoodsBlack(goodsid, isblack)
    end
  end
end

function ResourceService:reqBuyGoods(skuid, info, callback)
  if not skuid or not info then
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=cm_buy_goods_request&uin_goods_id=" .. skuid .. "&ads=" .. (info.ads or "") .. "&fee_type=" .. (info.fee_type or "") .. "&costNum=" .. (info.costNum or "")
  if info.adsID then
    url = url .. "&adsID=" .. info.adsID
  end
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    if ret.ret ~= 0 then
      ns_error_msg.show(ret.msg or "", 3)
    else
      ShowGameTipsWithoutFilter(GetS(627))
      table.insert(self.data.shop.serSkuBuyList, skuid)
      self.data.shop.skuBuyListServerMap[skuid] = 0
      self:AddGoodsInBuyList(skuid)
      if userdata.callback then
        userdata.callback(ret, userdata)
      end
    end
  end
  
  local data = {
    skuid = skuid,
    info = info,
    callback = callback
  }
  ShowLoadLoopFrame(true, "file:ResourceService -- func:reqBuyGoods")
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:SyncRpc(url)
  print("ResourceService:SyncRpc:enter:")
  print(url)
  local gid = gen_gid()
  local timeout = 10
  local bNeedWaiting = true
  local code = 0
  local ret
  
  local function callback(_ret)
    print("ResourceService:SyncRpc:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  ShowLoadLoopFrame(true, "file:ResourceService -- func:SyncRpc")
  ns_http.func.rpc(url, callback, nil, nil, ns_http.SecurityTypeHigh)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
  ShowLoadLoopFrame(false)
  print("ResourceService:SyncRpc:end:")
  print(code)
  print(ret)
  return ret
end

function ResourceService:ReqSearchAuthorList(author_name)
  print("ReqSearchAuthorList:")
  local escape_content = gFunc_urlEscape(author_name)
  local env = get_game_env()
  local url = self:Getserver() .. "/miniw/esproxy?act=search_zy_player" .. "&token=0"
  url = url .. "&env=" .. env
  url = url .. "&key=" .. escape_content
  url = UrlAddAuth(url)
  return self:SyncRpc(url)
end

function ResourceService:ReqAuthorProfileBatch(str_uin_list)
  print("ReqAuthorProfileByUinList:")
  print(str_uin_list)
  local url = mapservice.getserver() .. "miniw/profile/?act=getProfileBatch2&op_uin_list=" .. str_uin_list .. "&" .. http_getS1Map()
  return self:SyncRpc(url)
end

function ResourceService:ReqAuthorBriefBatch(str_uin_list)
  print("ReqAuthorProfileByUinList:")
  print(str_uin_list)
  local url = self:Getserver() .. "/miniw/cm?&act=getAuthorBrief&uin_list=" .. str_uin_list .. "&" .. http_getS1Map()
  return self:SyncRpc(url)
end

function ResourceService:ReqSearchGoodsList(goods_name_or_id)
  local matchStr = string.match(goods_name_or_id, "%d+_%d+")
  Log("ReqSearchGoodsList " .. (matchStr or " nil"))
  if matchStr == goods_name_or_id then
    return self:ReqSearchGoodsByIdList({goods_name_or_id})
  else
    local ret = self:ReqSearchGoodsByNameList(goods_name_or_id)
    if ret and ret.ret == 0 then
      local data = ret.msg.data
      if 0 < #data then
        local uin_list = {}
        for i = 1, #data do
          if data[i].id then
            table.insert(uin_list, data[i].id)
          end
        end
        return self:ReqSearchGoodsByIdList(uin_list)
      end
    end
    return {}
  end
end

function ResourceService:ReqSearchGoodsByNameList(goods_name)
  print("ReqSearchGoodsByNameList:")
  local escape_content = gFunc_urlEscape(goods_name)
  local env = get_game_env()
  local url = self:Getserver() .. "/miniw/esproxy?act=search_ziyuan"
  url = url .. "&env=" .. env
  url = url .. "&key=" .. escape_content
  url = UrlAddAuth(url)
  return self:SyncRpc(url)
end

function ResourceService:ReqSearchGoodsByIdList(goods_id_list)
  print("ReqSearchGoodsByIdList:")
  local outside_list, inside_list = self:GetGoodsIDListOutsideCache(goods_id_list)
  local valid_goodsIDList = inside_list
  if 0 < #outside_list then
    local str_id_list = table.concat(outside_list, ",")
    local url = self:Getserver() .. "/miniw/cm?&act=getGoodsInfoByList" .. "&list=" .. str_id_list .. "&" .. http_getS1Map()
    local ret = self:SyncRpc(url)
    if ret and ret.ret == 0 and ret.data and type(ret.data) == "table" then
      for k, v in pairs(ret.data) do
        if type(v) == "table" and v.id and v.uin then
          self:AddSku(v)
          local whole_id = v.uin .. "_" .. v.id
          table.insert(valid_goodsIDList, whole_id)
        end
      end
    end
  end
  local cache = self.data.shop.skuInfoCache
  if valid_goodsIDList and valid_goodsIDList[1] then
    local skuid = valid_goodsIDList[1]
    if IsBreakRuleStatus(skuid) then
      valid_goodsIDList = {}
    end
  end
  print("valid_goodsIDList:")
  print(valid_goodsIDList)
  return valid_goodsIDList
end

function ResourceService:ReqSearchGoodsByName(goods_name)
  print("ReqSearchGoodsByName:")
  local test_goodsInfo_list = {
    {goods_name = "1\229\176\143\230\160\145\232\139\151"},
    {goods_name = "2\229\176\143\230\160\145\232\139\151"},
    {goods_name = "3\229\176\143\230\160\145\232\139\151"}
  }
  return test_goodsInfo_list
end

function ResourceService:ReqGoodsIDListByUin(uin)
  print("ReqGoodsIDListByUin:")
  local url = self:Getserver() .. "/miniw/cm?act=getUinGoodsList" .. "&op_uin=" .. uin .. "&" .. http_getS1Map()
  return self:SyncRpc(url)
end

function ResourceService:ReqGoodsDetailListByUin(uin)
  print("ReqGoodsDetailListByUin:")
  local ret = self:ReqGoodsIDListByUin(uin)
  local valid_goodsIDList = {}
  if ret and ret.ret == 0 and ret.data and 0 < #ret.data then
    local goodsIDList = ret.data
    valid_goodsIDList = self:ReqSearchGoodsByIdList(goodsIDList)
  end
  local finalGoodsIDList = {}
  local curUserUin = AccountManager:getUin()
  if curUserUin ~= uin then
    for i = 1, #valid_goodsIDList do
      local status = GetSkuStatus(valid_goodsIDList[i])
      if status == SkuStatus.ReviewPass or status == SkuStatus.Lock or status == SkuStatus.Review and IsUserOuterChecker(curUserUin) then
        table.insert(finalGoodsIDList, valid_goodsIDList[i])
      end
    end
  else
    finalGoodsIDList = valid_goodsIDList
  end
  print("ReqGoodsDetailListByUin:end")
  print(finalGoodsIDList)
  return finalGoodsIDList
end

function ResourceService:ReqPreUploadCdnUrl(filedir, index)
  print("=====PreUploadRequestCdnUrl====")
  if not gFunc_isStdioDirExist(filedir) then
    GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.UPLOAD_FILEDIR_NOTEXIST)
    return 1
  end
  local url = self:Getserver() .. "/miniw/map/?act=upload_pre&src_type=custom_model"
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  
  local function callback_(ret)
    if ret and string.find(ret, "ok") then
      local pos = string.find(ret, ":")
      local url = string.sub(ret, pos + 1)
      url = string.reverse(url)
      url = string.sub(url, 2)
      url = string.reverse(url)
      self:ReqUploadingCustomModelRes(filedir, url, index)
    else
      if ret and ret.msg then
        ns_error_msg.show(ret.msg, 3)
      end
      GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.UPLOAD_PULL_CDNADDR_ERROR)
    end
  end
  
  ns_http.func.rpc_string(url, callback_, nil, nil, true)
end

function ResourceService:ReqUploadingCustomModelRes(filedir, upload_url, index)
  local dir_ = filedir
  local dest_file = filedir .. "/upload.zip"
  if CSOWorld.zipStdioDir2File then
    local ret_ = CSOWorld:zipStdioDir2File(dir_, dest_file)
    if ret_ ~= 0 then
      Log("zipStdioDir2File fail")
      GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.UPLOAD_COMPRESSFILE_FALLED)
      return ret_
    end
  else
    Log("no zipStdioDir")
    GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.UPLOAD_COMPRESSFILE_FALLED)
    return 99
  end
  if not gFunc_isStdioFileExist(dest_file) then
    Log("error zip-file not exist: " .. dest_file)
    GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.UPLOAD_COMPRESSFILE_FALLED)
    return 2
  end
  local file_size = gFunc_getStdioFileSize(dest_file)
  local curStorageSize = GetInst("UIManager"):GetCtrl("ResourceCenter"):GetCurUserStorageSpace(CUSTOM_MODEL_TYPE)
  if GetInst("ResourceDataManager"):EnableUploadMaxLimit() and self.data.resource.totalStorageSpace < curStorageSize + file_size then
    Log("storage space is too small!!!")
    GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.UPLOAD_SERVERSPACE_NOTENOUGH)
    return 3
  end
  local md5_ = gFunc_getBigFileMd5(dest_file)
  if not md5_ or not (10 < #md5_) then
    Log("uploadRentMap_setUploadRet md5 error")
    GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.UPLOAD_MD5CHECK_FAILED)
    return 1
  end
  
  local function callback_up_(ret1_, ret2_)
    print("upload_md5_file, callback_up_=", ret1_, ret2_)
    if ret2_ == "progress" then
      GetInst("UIManager"):GetCtrl("ResourceCenter"):UpdateUploadProgressBar(ret1_, index)
    elseif ret1_ == 200 then
      GetInst("UIManager"):GetCtrl("ResourceCenter"):UpdateUploadProgressBar(ret1_, index)
      if type(ret2_) == "string" and string.sub(ret2_, 1, 3) == "ok:" then
        local resName, resDesc = GetInst("ResourceDataManager"):GetResNameAndDescByFilename(index.menuType, index.fileName)
        resName = resName or ""
        resDesc = resDesc or ""
        local token_ret = string.sub(ret2_, string.find(ret2_, ":") + 1)
        token_ret = string.reverse(token_ret)
        token_ret = string.sub(token_ret, 2)
        token_ret = string.reverse(token_ret)
        local url2 = self:Getserver() .. "/miniw/cm?act=addCustomModel&md5=" .. md5_ .. "&type=" .. tostring(index.resType) .. "&" .. token_ret
        url2 = url2 .. "&name=" .. gFunc_urlEscape(resName) .. "&desc=" .. gFunc_urlEscape(resDesc)
        url2 = UrlAddAuth(url2)
        Log("  url2 = " .. url2)
        local pos = string.find(token_ret, "node")
        local nodev = self:GetCdnNode(token_ret)
        pos = string.find(token_ret, "dir")
        local dirv = string.sub(token_ret, pos + 4)
        local info = {
          node = nodev,
          dir = dirv,
          md5 = md5_,
          type = index.resType
        }
        self:AddUploadCompleteResToAuthor(url2, index, info)
      end
    else
      Log("Upload Res:" .. dest_file .. " Failed!!!")
      GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.UPLOAD_NETPROCCESS_FAILED)
    end
  end
  
  ns_http.func.upload_md5_file(dest_file, upload_url, callback_up_)
end

function ResourceService:AddUploadCompleteResToAuthor(url, index, info)
  if type(url) == "string" and url ~= "" then
    local function callback_(ret)
      if ret and ret.ret == 0 then
        info.id = tostring(AccountManager:getUin()) .. "_" .. ret.id
        
        info.size = ret.size
      else
        if ret and ret.msg then
          ns_error_msg.show(ret.msg, 3)
        end
        GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.UPLOAD_ADDAUTHOR_FAILED)
      end
      GetInst("UIManager"):GetCtrl("ResourceCenter"):UploadComplete(ret, index, info)
      if IsUIFrameShown("ResourceCenterSelectFolder") then
        GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder"):UploadComplete(ret, index, info)
      end
      if GetInst("SceneEditorMsgHandler") and ret and ret.ret == 0 then
        local param = {
          resId = tostring(AccountManager:getUin()) .. "_" .. ret.id,
          userData = index
        }
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_model_status_update, param)
      end
    end
    
    ns_http.func.rpc(url, callback_, nil, nil, true)
  end
end

function ResourceService:CancelUploadTask(resid, index)
  if not resid or resid == "" then
    Log("resid can not equal zero when canceling upload task!!!")
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=delCustomModel&uin_id=" .. resid
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  
  local function callback_(ret)
    print("CancelUploadTask ret:", ret)
    if type(ret) == "table" and ret.ret == 0 then
      GetInst("UIManager"):GetCtrl("ResourceCenter"):CancelUploadComplete(ret, index)
      if GetInst("SceneEditorMsgHandler") then
        local param = {resId = "", userData = index}
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_model_status_update, param)
      end
    else
      if ret and ret.msg then
        print("ret.msg", ret.msg)
        ns_error_msg.show(ret.msg, 3)
      end
      GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.CANCEL_UPLOAD_FAILED)
      GetInst("UIManager"):GetCtrl("ResourceCenter"):CancelUploadComplete(ret, index)
    end
  end
  
  ns_http.func.rpc(url, callback_, nil, nil, true)
end

function ResourceService:ResetUploadedData()
  self.data.resource.uploadedResList = {}
  self.data.resource.totalStorageSpace = 0
  self.data.resource.UploadedResMaxLimit = 0
  self.data.resource.uploadedPluginPackageList = {}
  self.data.resource.totalPluginPackageStorageSpace = 0
  self.data.resource.uploadPluginPackageMaxLimit = 0
  self.data.resource.serverKeepPluginPackage = {}
  self.data.resource.uploadedCustomPicList = {}
  self.data.resource.pullState = 0
end

function ResourceService:reqPullUploadedResList(forcePull)
  if not forcePull and self.data.resource.uploadedResList and next(self.data.resource.uploadedResList) then
    Log("---has already pulled ResList---")
    return
  elseif not forcePull and next(self.data.resource.uploadedCustomPicList) then
    Log("---has already pulled ResList---")
    return
  else
    local url = self:Getserver() .. "/miniw/cm?act=getCustomModelByUin"
    url = UrlAddAuth_Ex(url)
    Log("  url = " .. url)
    
    local function callback_(ret)
      if type(ret) == "table" and ret.ret == 0 then
        self.data.resource.totalStorageSpace = ret.size_limit or 0
        self.data.resource.UploadedResMaxLimit = ret.count_limit or 0
        self.data.resource.totalPluginPackageStorageSpace = ret.plugin_size_limit or 0
        self.data.resource.uploadPluginPackageMaxLimit = ret.plugin_count_limit or 0
        self.data.resource.uploadCustomAudioMaxLimit = ret.sound_count_limit
        self.data.resource.totalCustomAudioStorageSpace = ret.sound_size_limit
        self.data.resource.single_sound_size_limit = ret.single_sound_size_limit
        if not ret.single_sound_size_limit then
          self.data.resource.single_sound_size_limit = ret.upload_config[CUSTOM_SOUND_TYPE].upload_size_single
        end
        if ret.upload_config and CUSTOM_MIDI_TYPE and ret.upload_config[CUSTOM_MIDI_TYPE] then
          self.data.resource.single_midi_size_limit = ret.upload_config[CUSTOM_MIDI_TYPE].upload_size_single
          self.data.resource.totalMidiStoreSpace = ret.upload_config[CUSTOM_MIDI_TYPE].upload_size
          self.data.resource.uploadMidiNumLimit = ret.upload_config[CUSTOM_MIDI_TYPE].upload_num
        end
        self.data.resource.uploadCustomPicMaxLimit = ret.picture_count_limit
        self.data.resource.single_pic_size_limit = ret.single_picture_size_limit
        if not ret.single_picture_size_limit then
          self.data.resource.single_pic_size_limit = ret.upload_config[CUSTOM_PIC_TYPE].upload_size_single
        end
        self.data.resource.totalCustomPicStorageSpace = ret.picture_size_limit
        self.data.resource.uploadedResList = {}
        self.data.resource.uploadedPluginPackageList = {}
        self.data.resource.serverKeepPluginPackage = {}
        self.data.resource.uploadedCustomPicList = {}
        local ugcBluePrintList = {}
        local ugcCustomTriggerTemplateList = {}
        self.data.resource.pullState = 1
        for _, value in ipairs(ret.data) do
          if value.pseudo == true then
            if value.type == PLUGIN_PACKAGE_TYPE and value.uuid then
              self.data.resource.serverKeepPluginPackage[value.uuid] = value
            end
          elseif value.type == CUSTOM_MODEL_TYPE then
            table.insert(self.data.resource.uploadedResList, value)
          elseif value.type == PLUGIN_PACKAGE_TYPE and value.uuid then
            self:AddOrUpdateUploadedPluginPackageInfo(value)
            if value.ref and 0 < value.ref then
              self.data.resource.serverKeepPluginPackage[value.uuid] = value
            end
          elseif value.type == CUSTOM_SOUND_TYPE and value.id then
            self:AddOrUpdateCustomAudio(value)
          elseif value.type == CUSTOM_MIDI_TYPE and value.id then
            self:AddOrUpdateMidiFile(value)
          elseif value.type == CUSTOM_PIC_TYPE and value.id then
            value.filename = tostring(AccountManager:getUin()) .. value.id
            value.id = tostring(AccountManager:getUin()) .. "_" .. value.id
            if string.find(value.desc, "{") then
              local desc = JSON:decode(value.desc)
              value.png_md5 = desc.png_md5
              value.resType = desc.resType
            else
              value.png_md5 = value.desc
              value.resType = 1
            end
            table.insert(self.data.resource.uploadedCustomPicList, value)
          elseif value.type == CUSTOM_BLUE_PRINT and value.id then
            table.insert(ugcBluePrintList, value)
          elseif value.type == CUSTOM_TRIGGER_TYPE and value.id then
            table.insert(ugcCustomTriggerTemplateList, value)
          end
        end
        if not GetInst("UIManager"):GetCtrl("ResourceCenter") then
          GetInst("UIManager"):Open("ResourceCenter", {UpdateView = false})
          GetInst("UIManager"):Close("ResourceCenter")
        end
        if GetInst("UIManager"):GetCtrl("ResourceCenter") then
          GetInst("UIManager"):GetCtrl("ResourceCenter"):NetPulledUploadedResList(ret.count_limit, ret.size_limit, self.data.resource.uploadedResList)
        end
        if IsUIFrameShown("DeveloperSoundLib") and GetInst("UIManager"):GetCtrl("DeveloperSoundLib") then
          GetInst("UIManager"):GetCtrl("DeveloperSoundLib"):SynCustomAudioList()
        end
        if IsUIFrameShown("ResourceCenterSoundLib") and GetInst("UIManager"):GetCtrl("ResourceCenterSoundLib") then
          GetInst("UIManager"):GetCtrl("ResourceCenterSoundLib"):RefreshCustomAudioList()
        end
        if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("main_songbook") then
          GetInst("MiniUIManager"):GetCtrl("main_songbook"):RefreshAudioList()
        end
        if not GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr") and GetInst("UIManager"):GetCtrl("ResourceCenter") then
          local define = GetInst("UIManager"):GetCtrl("ResourceCenter").define
          GetInst("UIManager"):Open("ResourceCenterCustomPicMgr", {define = define})
          GetInst("UIManager"):Close("ResourceCenterCustomPicMgr")
        end
        if GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr") then
          GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):ParseNetUploadedResListData()
        end
        GetInst("UgcBluePrintService"):ParseNetUploadedResListData(ugcBluePrintList)
        GetInst("VisualCodeService"):ParseNetUploadedResListData(ugcCustomTriggerTemplateList, ret.upload_config)
        if UGCModeMgr and UGCModeMgr:IsEditing() then
          GetInst("ResourceCenterDataManager"):ToReloadFoldersData()
        end
        if 0 < #self.data.resource.uploadedCustomPicList then
          self:PrepareDownCustomPicLib()
        end
      else
        self.data.resource.pullState = 2
        if GetInst("UIManager"):GetCtrl("ResourceCenter") then
          GetInst("UIManager"):GetCtrl("ResourceCenter"):NetPulledUploadedResList()
        end
        Log("pull uploaded res failed!!!")
        if ret and type(ret) == "table" and ret.msg then
          ns_error_msg.show(ret.msg, 3)
        end
      end
    end
    
    ns_http.func.rpc(url, callback_, nil, nil, true)
  end
end

function ResourceService:reqDownLoadOneRes(download_item, userdata)
  local url = self:GetResUrl(download_item.node, download_item.dir, download_item.md5)
  self:reqDownLoadRes(url, download_item.id, download_item.type, userdata)
end

function ResourceService:reqDownloadBanRes()
  if self.data.resource.banResList and next(self.data.resource.banResList) then
    print("---has already pulled banResList---")
    return
  else
    local url = self:Getserver() .. "/miniw/cm?act=getResBanList"
    url = UrlAddAuth(url)
    Log("  url = " .. url)
    
    local function callback_(ret)
      if type(ret) == "table" and ret.ret == 0 then
        local tmp_gbanList = ret.gBanList
        local tmp_selfbanList = ret.selfBanList
        self.data.resource.banResList = ret.gBanList
        if tmp_selfbanList and next(tmp_selfbanList) then
          table.merge(self.data.resource.banResList, tmp_selfbanList)
        end
        GetInst("UIManager"):GetCtrl("ResourceCenter"):SetDownloadGoodsBanResList(self.data.resource.banResList)
      else
        Log("pull banResList Failed!!!")
        if ret and ret.msg then
          ns_error_msg.show(ret.msg, 3)
        end
        GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.PULL_BAN_RES_FAILED)
      end
    end
    
    ns_http.func.rpc(url, callback_, nil, nil, true)
  end
end

function ResourceService:reqDownLoadRes(url, resId, res_type, transdata)
  if not ifNetworkStateOK() then
    if not transdata.resStatus then
      GetInst("ResourceDataManager"):DownloadResCompleteCallBack(transdata.skuid, resId, self.define.download_res_failed)
    end
    GetInst("ResourceDataManager"):ResourceCenterNetExceptionHandle(GetInst("ResourceDataManager").define.DOWNLOAD_NETWORK_NOTOK)
    return
  end
  local outter_dir = "data/custommodel_download_tmp/"
  local dir_ = outter_dir .. resId .. "/"
  local tmp_dir = outter_dir .. resId
  local des_file = dir_ .. resId .. ".zip"
  local userdata = {
    dir_ = dir_,
    des_file_ = des_file,
    tmp_dir_ = tmp_dir,
    resId_ = resId,
    resType_ = res_type,
    userdata_ = transdata
  }
  if not gFunc_isStdioDirExist(dir_) then
    gFunc_makeStdioDir(dir_)
  end
  
  local function callback(ret, errcode)
    if errcode == 0 or ret and errcode == nil then
      threadpool:work(function()
        GetInst("UIManager"):GetCtrl("ResourceCenter"):DownLoadCompleteCallBack(ret)
        if ret and not ret.userdata_.resStatus then
          GetInst("ResourceDataManager"):DownloadResCompleteCallBack(ret.userdata_.skuid, ret.resId_, self.define.download_res_success)
        end
        if GetInst("SceneEditorMsgHandler") then
          local data = {userData = transdata}
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_model_status_update, data)
        end
      end)
    else
      GetInst("UIManager"):GetCtrl("ResourceCenter"):DownLoadCompleteCallBack(ret, transdata)
      if not transdata.resStatus then
        GetInst("ResourceDataManager"):DownloadResCompleteCallBack(transdata.skuid, resId, self.define.download_res_failed)
      end
      Log("ResourceService:reqDownLoadRes [" .. resId .. "] download finish. errcode=" .. (errcode or "nil"))
    end
  end
  
  local function progress_callback(progress)
    GetInst("UIManager"):GetCtrl("ResourceCenter"):DownLoadProgressCallBack(userdata, progress)
    if not transdata.resStatus then
      GetInst("ResourceDataManager"):DownloadResProgressCallBack(transdata.skuid, resId, progress)
    end
  end
  
  if gFunc_isStdioDirExist(dir_) then
    ns_http.func.downloadFile(url, des_file, nil, callback, userdata, progress_callback)
  end
end

function ResourceService:reqPreviewRes(url, resId, res_type, transdata, callback)
  if not ifNetworkStateOK() then
    if callback then
      callback(self.define.download_res_failed)
    end
    return
  end
  local resinfo = self:GetPreviewResById(resId)
  if resinfo and transdata and callback then
    callback(self.define.download_res_success, transdata.skuid, resId)
    return
  end
  local preview_dir = "data/custommodel_pre/"
  if not gFunc_isStdioDirExist(preview_dir) then
    gFunc_makeStdioDir(preview_dir)
  end
  local outter_dir = "data/custommodel_download_tmp/"
  local dir_ = outter_dir .. resId .. "/"
  local tmp_dir = outter_dir .. resId
  local des_file = dir_ .. resId .. ".zip"
  local userdata = {
    dir_ = dir_,
    des_file_ = des_file,
    tmp_dir_ = tmp_dir,
    resId_ = resId,
    resType_ = res_type,
    userdata_ = transdata,
    callback_ = callback
  }
  if not gFunc_isStdioDirExist(dir_) then
    gFunc_makeStdioDir(dir_)
  end
  
  local function resp(ret, errcode)
    if errcode == 0 or ret and errcode == nil then
      if ret and ret.callback_ then
        threadpool:work(function()
          GetInst("UIManager"):GetCtrl("ResourceCenter"):PreviewResCompleteCallBack(ret)
          ret.callback_(self.define.download_res_success, ret.userdata_.skuid, ret.resId_)
        end)
      end
    elseif ret and ret.callback_ then
      ret.callback_(self.define.download_res_failed)
    end
  end
  
  if gFunc_isStdioDirExist(dir_) then
    ns_http.func.downloadFile(url, des_file, nil, resp, userdata)
  end
end

function ResourceService:GetPreviewResById(resid)
  if not self.data.resource.previewRes then
    return nil
  end
  return self.data.resource.previewRes[resid]
end

function ResourceService:AddPreviewResToCache(resid, info)
  self.data.resource.previewRes[resid] = info
end

function ResourceService:GetTotalStorageSpace()
  return self.data.resource.totalStorageSpace or 0
end

function ResourceService:GetUploadedResMaxLimit()
  return self.data.resource.UploadedResMaxLimit or 0
end

function ResourceService:GetUploadedResList()
  return self.data.resource.uploadedResList or {}
end

function ResourceService:GetResUploadedSize()
  local size = 0
  for _, value in ipairs(self.data.resource.uploadedResList) do
    size = size + value.size
  end
  return size
end

function ResourceService:ReqPreUploadCdnUrlTest(filePath)
  if not gFunc_isStdioFileExist(filePath) then
    Log("ResourceService:ReqPreUploadCdnUrlTest error file not exist: " .. filePath)
    ShowGameTips("file not exist")
    return
  end
  local file_md5 = gFunc_getBigFileMd5(filePath)
  local url = "http://shequ.mini1.cn:8080/miniw/map?act=upload_pre_wx&from=game"
  url = url_addParams(url)
  url = UrlAddAuthWX(url)
  print("ReqPreUploadCdnUrlTest  url = " .. url)
  url = ns_http_sec.encodeS7Url(url)
  
  local function callback_(ret)
    print("ReqPreUploadCdnUrlTest  ret = ", ret)
    if ret and string.find(ret, "ok") then
      local pos = string.find(ret, ":")
      local url = string.sub(ret, pos + 1)
      url = string.reverse(url)
      url = string.sub(url, 2)
      url = string.reverse(url)
      url = url .. "&filename=" .. file_md5
      self:ReqUploadingTestFile(filePath, url)
    else
      print(tostring(ret))
    end
  end
  
  ns_http.func.rpc_string_raw(url, callback_, nil, nil, true)
end

function ResourceService:ReqUploadingTestFile(dest_file, upload_url)
  local file_md5 = gFunc_getBigFileMd5(dest_file)
  
  local function callback_up_(ret1_, ret2_)
    print("upload_md5_file_test, callback_up_=", ret1_, ret2_)
    if ret2_ == "progress" then
    elseif ret1_ == 200 then
      if type(ret2_) == "string" and string.sub(ret2_, 1, 3) == "ok:" then
        local token_ret = string.sub(ret2_, string.find(ret2_, ":") + 1)
        token_ret = string.reverse(token_ret)
        token_ret = string.sub(token_ret, 2)
        token_ret = string.reverse(token_ret)
        token_ret = token_ret .. "&md5=" .. file_md5
        self:BindAuthorTest(token_ret)
        gFunc_deleteStdioFile(dest_file)
      end
    else
      print("Upload Test file:" .. dest_file .. " Failed!!!")
      ShowGameTips("\228\184\138\228\188\160\229\164\177\232\180\165")
    end
  end
  
  print("ResourceService:ReqUploadingTestFile(dest_file,upload_url):", dest_file, upload_url)
  ns_http.func.upload_md5_file(dest_file, upload_url, callback_up_)
end

function ResourceService:BindAuthorTest(info)
  local url = "http://minigame-gate1.mini1.cn:7071/minigame/forward?forward=upload_product&mtype=2&type=5&wid=1106426&"
  url = url .. info
  
  local function callback_(ret)
    print(ret)
    local jret, dataTable = pcall(JSON.decode, JSON, ret)
    if jret == true and dataTable and dataTable.code == 0 then
      ShowGameTips("\228\184\138\228\188\160\230\136\144\229\138\159")
    else
      ShowGameTips("\228\184\138\228\188\160\229\164\177\232\180\165")
    end
  end
  
  print("ResourceService:BindAuthorTest(info) url:", url)
  ns_http.func.rpc_string_raw(url, callback_, nil, nil, true)
end

function ResourceService:GetCreateBoardResListUrl()
  local strUrl = ClientUrl:GetUrlString("HttpCreateBoard", "")
  return strUrl
end

function ResourceService:GetCreateBoardResourceList()
  local strUrl = self:GetCreateBoardResListUrl()
  
  local function callback_(ret)
    print(ret)
    local jret, dataTable = pcall(JSON.decode, JSON, ret)
    if jret == true then
      local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCreateBoard")
      if ctrl then
        ctrl:OnGetCreateBoardResList(dataTable)
      end
    end
  end
  
  ns_http.func.rpc_string_raw(strUrl, callback_, nil, nil)
end

function ResourceService:GetCreateBoardResourceName(data)
  local des_file = data.uin .. data.push_time .. "0"
  return des_file
end

function ResourceService:reqDownLoadCreateBoardRes(data, callback)
  local function download_callback(ret, errcode)
    if errcode == 0 or ret and errcode == nil then
      threadpool:work(function()
        callback(0, data)
      end)
    else
      callback(-1, data)
    end
  end
  
  local function download_progress(progress)
  end
  
  if data and data.url and data.cid and data.push_time then
    local filename = self:GetCreateBoardResourceName(data)
    local dir_ = "data/createboard_download_tmp/" .. filename .. "/"
    local des_file = dir_ .. filename .. ".zip"
    if not gFunc_isStdioDirExist(dir_) then
      gFunc_makeStdioDir(dir_)
    end
    if gFunc_isStdioDirExist(dir_) then
      threadpool:work(function()
        ns_http.func.downloadFile(data.url, des_file, nil, download_callback, data, download_progress)
      end)
    end
  else
    callback(-1, data)
  end
end

function ResourceService:ReqPreUploadCdnUrlForPluginPackage(filedir, transdata, callback)
  print("=====ReqPreUploadCdnUrlForPluginPackage====")
  if not gFunc_isStdioDirExist(filedir) then
    Log("error file not exist: " .. filedir)
    if callback and type(callback) == "function" then
      callback(PluginPackageErrorCode.DIR_NOT_EXIT, transdata)
    end
    return
  end
  local url = self:Getserver() .. "/miniw/map/?act=upload_pre&src_type=plugin_package"
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  
  local function callback_(ret)
    if ret and string.find(ret, "ok") then
      local pos = string.find(ret, ":")
      local url = string.sub(ret, pos + 1)
      url = string.reverse(url)
      url = string.sub(url, 2)
      url = string.reverse(url)
      self:ReqUploadingPluginPackageRes(filedir, url, transdata, callback)
    else
      if ret and ret.msg then
        ns_error_msg.show(ret.msg, 3)
      end
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.GET_UPLOAD_URL_FAIL, transdata)
      end
    end
  end
  
  ns_http.func.rpc_string(url, callback_, nil, nil, true)
end

function ResourceService:ReqUploadingPluginPackageRes(filedir, upload_url, transdata, callback)
  local dir_ = filedir
  local dest_file = filedir .. ".zip"
  if gFunc_isStdioFileExist(dest_file) then
    gFunc_deleteStdioFile(dest_file)
  end
  if ResourceZipUserPasswd then
    if CSOWorld.zipStdioDir2FileAndEncrypt then
      local zip_passwd_part3 = "755"
      local zip_pwd = GetInst("ResourceDataManager").define.zip_passwd_part1 .. zip_passwd_part2 .. zip_passwd_part3
      local ret_ = CSOWorld:zipStdioDir2FileAndEncrypt(dir_, dest_file, zip_pwd)
      if ret_ ~= 0 then
        Log("zipStdioDir2File fail")
        if callback and type(callback) == "function" then
          callback(PluginPackageErrorCode.ZIP_FILE_ERROR, transdata)
        end
        return
      end
    else
      Log("no zipStdioDir")
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.ZIP_FUNC_ERROR, transdata)
      end
      return
    end
  elseif CSOWorld.zipStdioDir2File then
    local ret_ = CSOWorld:zipStdioDir2File(dir_, dest_file)
    if ret_ ~= 0 then
      Log("zipStdioDir2File fail")
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.ZIP_FILE_ERROR, transdata)
      end
      return
    end
  else
    Log("no zipStdioDir")
    if callback and type(callback) == "function" then
      callback(PluginPackageErrorCode.ZIP_FUNC_ERROR, transdata)
    end
    return
  end
  if not gFunc_isStdioFileExist(dest_file) then
    Log("error zip-file not exist: " .. dest_file)
    if callback and type(callback) == "function" then
      callback(PluginPackageErrorCode.NO_ZIP_FILE, transdata)
    end
    return
  end
  local file_size = gFunc_getStdioFileSize(dest_file)
  local curStorageSize = self:getPluginPackageUploadedSize()
  if GetInst("ResourceDataManager"):EnableUploadMaxLimit() and self.data.resource.totalPluginPackageStorageSpace < curStorageSize + file_size then
    Log("storage space is too small!!!")
    gFunc_deleteStdioFile(dest_file)
    if callback and type(callback) == "function" then
      callback(PluginPackageErrorCode.UPLOAD_SIZE_LIMIT, transdata)
    end
    return
  end
  local md5_ = gFunc_getBigFileMd5(dest_file)
  if not md5_ or not (10 < #md5_) then
    Log("uploadRentMap_setUploadRet md5 error")
    gFunc_deleteStdioFile(dest_file)
    if callback and type(callback) == "function" then
      callback(PluginPackageErrorCode.MD5_ERROR, transdata)
    end
    return
  end
  
  local function callback_up_(ret1_, ret2_)
    print("upload_md5_file, callback_up_=", ret1_, ret2_)
    if ret2_ == "progress" then
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.UPLOADING_PROGRESS, transdata, ret1_)
      end
    elseif ret1_ == 200 then
      if type(ret2_) == "string" and string.sub(ret2_, 1, 3) == "ok:" then
        local uuid = transdata.uuid or ""
        local savetime = 0
        local resName, resDesc = "", ""
        local modPackageDesc = ModMgr:getModDescByUUID(uuid)
        if modPackageDesc then
          resName = modPackageDesc.name
          resDesc = modPackageDesc.description
          savetime = modPackageDesc.timeStamp
        end
        local token_ret = string.sub(ret2_, string.find(ret2_, ":") + 1)
        token_ret = string.reverse(token_ret)
        token_ret = string.sub(token_ret, 2)
        token_ret = string.reverse(token_ret)
        local url2 = self:Getserver() .. "/miniw/cm?act=addCustomModel&md5=" .. md5_ .. "&type=" .. tostring(transdata.resType) .. "&" .. token_ret
        url2 = url2 .. "&uuid=" .. uuid
        url2 = url2 .. "&savetime=" .. savetime
        url2 = url2 .. "&name=" .. gFunc_urlEscape(resName) .. "&desc=" .. gFunc_urlEscape(resDesc)
        url2 = UrlAddAuth_Ex(url2)
        Log("  url2 = " .. url2)
        local pos = string.find(token_ret, "node")
        local nodev = self:GetCdnNode(token_ret)
        pos = string.find(token_ret, "dir")
        local dirv = string.sub(token_ret, pos + 4)
        local info = {
          node = nodev,
          dir = dirv,
          md5 = md5_,
          type = transdata.resType,
          uuid = transdata.uuid,
          name = resName,
          desc = resDesc,
          savetime = savetime
        }
        self:AddUploadCompletePluginPackageResToAuthor(url2, transdata, info, callback)
      end
      gFunc_deleteStdioFile(dest_file)
    else
      Log("Upload Res:" .. dest_file .. " Failed!!!")
      gFunc_deleteStdioFile(dest_file)
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.UPLOADING_ERROR, transdata)
      end
    end
  end
  
  ns_http.func.upload_md5_file(dest_file, upload_url, callback_up_)
end

function ResourceService:AddUploadCompletePluginPackageResToAuthor(url, transdata, info, callback)
  if type(url) == "string" and url ~= "" then
    local function callback_(ret)
      if ret and ret.ret == 0 then
        info.id = ret.id
        
        info.size = ret.size
        self:AddOrUpdateUploadedPluginPackageInfo(info)
        local uin_id = AccountManager:getUin() .. "_" .. info.id
        ModEditorMgr:resetUserModListFile("data/modpkg", info.uuid, true, uin_id)
        ModMgr:reloadCustomMods()
        if callback and type(callback) == "function" then
          callback(PluginPackageErrorCode.OK, transdata, info)
        end
      else
        if ret and ret.msg then
          ns_error_msg.show(ret.msg, 3)
        end
        if callback and type(callback) == "function" then
          callback(PluginPackageErrorCode.ADD_UPLOAD_AUTHOR_ERROR, transdata)
        end
      end
    end
    
    ns_http.func.rpc(url, callback_, nil, nil, true)
  end
end

function ResourceService:CancelUploadPluginPackageTask(resid, transdata, callback)
  if not resid or resid == "" or resid == 0 then
    Log("resid can not equal zero when canceling upload task!!!")
    if callback and type(callback) == "function" then
      callback(PluginPackageErrorCode.CANCEL_UPLOAD_ERROR, transdata)
    end
    return
  end
  local uin_id = AccountManager:getUin() .. "_" .. resid
  local url = self:Getserver() .. "/miniw/cm?act=delCustomModel&uin_id=" .. uin_id
  url = url .. "&type=" .. PLUGIN_PACKAGE_TYPE
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  
  local function callback_(ret)
    print("CancelUploadTask ret:", ret)
    if type(ret) == "table" and ret.ret == 0 then
      for index, value in ipairs(self.data.resource.uploadedPluginPackageList) do
        if ret.id == value.id then
          table.remove(self.data.resource.uploadedPluginPackageList, index)
          break
        end
      end
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.OK, transdata)
      end
    else
      if ret and ret.msg then
        print(ret.msg)
        ns_error_msg.show(ret.msg, 3)
      end
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.CANCEL_UPLOAD_ERROR, transdata)
      end
    end
  end
  
  ns_http.func.rpc(url, callback_, nil, nil, true)
end

function ResourceService:getPluginPackageUploadedList()
  return self.data.resource.uploadedPluginPackageList or {}
end

function ResourceService:getOnePluginPackageUploadedInfo(uuid)
  local data = self.data.resource.uploadedPluginPackageList or {}
  for _, value in ipairs(data) do
    if value.uuid == uuid then
      return value
    end
  end
  return nil
end

function ResourceService:getPluginPackageUploadSizeLimit()
  return self.data.resource.totalPluginPackageStorageSpace or 0
end

function ResourceService:getPluginPackageUploadMaxLimit()
  return self.data.resource.uploadPluginPackageMaxLimit or 0
end

function ResourceService:getPluginPackageUploadedSize()
  local filesize = 0
  for _, value in ipairs(self.data.resource.uploadedPluginPackageList) do
    filesize = filesize + value.size
  end
  return filesize
end

function ResourceService:getUIPackageUploadSizeLimit()
  return self.data.resource.totalUIPackageStorageSpace or 0
end

function ResourceService:getUIPackageUploadedSize()
  local filesize = 0
  for _, value in ipairs(self.data.resource.uploadedUIPackageList) do
    filesize = filesize + value.size
  end
  return filesize
end

function ResourceService:getUIPackageUploadedList()
  return self.data.resource.uploadedUIPackageList or {}
end

function ResourceService:getUIPackageUploadMaxLimit()
  return self.data.resource.uploadUIPackageMaxLimit or 0
end

function ResourceService:reqDownLoadOnePluginPackageRes(download_item, transdata, callback)
  local url = self:GetResUrl(download_item.node, download_item.dir, download_item.md5)
  local uin_id = AccountManager:getUin() .. "_" .. download_item.id
  self:reqDownLoadPluginPackageRes(url, download_item.uuid, download_item.type, transdata, callback, uin_id)
end

function ResourceService:reqDownLoadPluginPackageRes(url, uuid, res_type, transdata, callback, uin_id)
  if not ifNetworkStateOK() then
    if callback and type(callback) == "function" then
      callback(PluginPackageErrorCode.NO_NET, transdata)
    end
    return
  end
  local dir_ = "data/modpkg_tmp/"
  local des_file = dir_ .. uuid .. ".zip"
  if gFunc_isStdioFileExist(dest_file) then
    gFunc_deleteStdioFile(dest_file)
  end
  local userdata = {
    des_file_ = des_file,
    uuid_ = uuid,
    resType_ = res_type,
    userdata_ = transdata,
    uin_id = uin_id or ""
  }
  if not gFunc_isStdioDirExist(dir_) then
    gFunc_makeStdioDir(dir_)
  end
  
  local function callback_(ret, errcode)
    if errcode == 0 or ret and errcode == nil then
      threadpool:work(function()
        local pFlag = MODS_PACKAGE_ORIGINAL
        local des_dir = string.format("data/modpkg/user_%s_%s/", tostring(pFlag), tostring(ret.uuid_))
        if gFunc_isStdioDirExist(des_dir) then
          local temp_dir = "data/modpkg/tmp"
          gFunc_renameStdioPath(des_dir, temp_dir)
          gFunc_deleteStdioDir(temp_dir)
        end
        if not gFunc_isStdioDirExist(des_dir) then
          gFunc_makeStdioDir(des_dir)
        end
        local ret_ = false
        if ResourceZipUserPasswd then
          if CSOWorld and CSOWorld.unzipFile2StdioDirAndDecrypt then
            local zip_passwd_part3 = "755"
            local zip_pwd = GetInst("ResourceDataManager").define.zip_passwd_part1 .. zip_passwd_part2 .. zip_passwd_part3
            ret_ = CSOWorld:unzipFile2StdioDirAndDecrypt(ret.des_file_, des_dir, zip_pwd)
            if not ret_ then
              Log("ResourceService:reqDownLoadRes unzipFile2StdioDirAndDecrypt [" .. ret.uuid_ .. "] error")
            end
          end
        elseif CSOWorld and CSOWorld.unzipFile2StdioDir then
          ret_ = CSOWorld:unzipFile2StdioDir(ret.des_file_, des_dir)
          if not ret_ then
            Log("ResourceService:reqDownLoadRes unzipFile2StdioDir [" .. ret.uuid_ .. "] error")
          end
        end
        if ret_ then
          local moddesc = ModMgr:getModDescByUUID(ret.uuid_)
          if moddesc then
            ModMgr:modifyModTimeStamp(moddesc.uuid, moddesc.rootDir, getServerTime())
            ModEditorMgr:resetUserModListFile("data/modpkg", ret.uuid_, true, ret.uin_id)
            ModMgr:reloadCustomMods()
          else
            local result = ModMgr:createGameModByUUID(ret.uuid_, MODS_PACKAGE_ORIGINAL)
            if result then
              local moddesc = ModMgr:getModDescByUUID(ret.uuid_)
              if moddesc then
                ModMgr:modifyModTimeStamp(moddesc.uuid, moddesc.rootDir, getServerTime())
              end
              ModEditorMgr:resetUserModListFile("data/modpkg", ret.uuid_, true, ret.uin_id)
              ModMgr:reloadCustomMods()
            end
          end
        end
        if callback and type(callback) == "function" then
          callback(PluginPackageErrorCode.OK, ret.userdata_)
        end
      end)
    else
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.DOWNLOADING_ERROR, transdata)
      end
      Log("ResourceService:reqDownLoadRes [" .. uuid .. "] download finish. errcode=" .. (errcode or "nil"))
    end
    if gFunc_isFileExist(des_file) then
      gFunc_deleteStdioFile(des_file)
    end
  end
  
  local function progress_callback(progress)
    if callback and type(callback) == "function" then
      callback(PluginPackageErrorCode.DOWNING_PROGRESS, transdata, progress)
    end
  end
  
  if not gFunc_isStdioDirExist(dir_) and callback and type(callback) == "function" then
    callback(PluginPackageErrorCode.DIR_NOT_EXIT, transdata)
  end
  ns_http.func.downloadFile(url, des_file, nil, callback_, userdata, progress_callback)
end

function ResourceService:GetPluginPreviewData(uuid)
  gFunc_deleteStdioDir("data/preview")
  ModMgr:saveModPreview(uuid, 200)
  local pluginData = {}
  for i, v in ipairs(self.define.previewPluginTypeNameList) do
    local fileName = string.format("%s/%s/%s.json", self.define.previewPluginDataPath, uuid, v)
    local ret, typeJson = ModMgr:readModJsonFileByPath(fileName, "")
    if ret then
      local result, json = pcall(JSON.decode, JSON, typeJson)
      if result and json and type(json) == "table" then
        pluginData[v] = json
      else
        pluginData[v] = {}
      end
    else
      pluginData[v] = {}
    end
  end
  local pData = {}
  local pluginResLegal = true
  local mainFile = string.format("%s/%s/main.json", self.define.previewPluginDataPath, uuid)
  local ret, mainMd5 = ModMgr:readModJsonFileByPath(mainFile, "")
  if ret then
    local iconFile = self:GetPluginItemIcon(uuid, "1")
    local fileMd5 = gFunc_getSmallFileMd5(iconFile)
    if fileMd5 ~= mainMd5 then
      pluginResLegal = false
    end
  end
  for i, v in pairs(pluginData) do
    local id = PluginPreviewType[i]
    if id then
      pData[id] = {}
      for index = 1, PluginResMaxCount + 1 do
        if v[index] then
          table.insert(pData[id], v[index])
          if pluginResLegal and v[index].icon and v[index].md5 then
            local iconFile = self:GetPluginItemIcon(uuid, v[index].icon)
            local fileMd5 = gFunc_getSmallFileMd5(iconFile)
            if fileMd5 ~= v[index].md5 then
              pluginResLegal = false
            end
          end
        else
          break
        end
      end
    end
  end
  return pData, pluginResLegal
end

function ResourceService:GetPluginItemIcon(uuid, iconName)
  if uuid and uuid ~= "" and iconName and iconName ~= "" then
    return string.format(self.define.previewPluginZipDir .. "/%s.png", uuid, iconName)
  end
  return self.define.thumbnailDefaultTex
end

function ResourceService:UpdatePluginPackagePublishedStatus(shopItemInfo)
  local shopitemid = string.sub(shopItemInfo.skuid, string.find(shopItemInfo.skuid, "_") + 1 or 1)
  local resid = string.sub(shopItemInfo.id, string.find(shopItemInfo.id, "_") + 1 or 1)
  local uuid = shopItemInfo.uuid
  for _, value in ipairs(self.data.resource.uploadedPluginPackageList) do
    if value.uuid == uuid or value.id == resid then
      value.use = shopitemid
      break
    end
  end
end

function ResourceService:ResetPluginPackagePublishedStatus(shopItemInfo)
  local resid = string.sub(shopItemInfo.id, string.find(shopItemInfo.id, "_") + 1 or 1)
  local uuid = shopItemInfo.uuid
  for _, value in ipairs(self.data.resource.uploadedPluginPackageList) do
    if value.uuid == uuid or value.id == resid then
      value.use = nil
      break
    end
  end
end

function ResourceService:AddOrUpdateUploadedPluginPackageInfo(info)
  local hasInfo = false
  for _, value in ipairs(self.data.resource.uploadedPluginPackageList) do
    if value.uuid == info.uuid then
      local shopItemId = value.use or info.use
      if value.id < info.id then
        table.remove(self.data.resource.uploadedPluginPackageList, _)
        info.use = shopItemId
        table.insert(self.data.resource.uploadedPluginPackageList, info)
      end
      hasInfo = true
      break
    end
  end
  if not hasInfo then
    table.insert(self.data.resource.uploadedPluginPackageList, info)
  end
end

function ResourceService:AddOrUpdateCustomAudio(info)
  if info == nil then
    return
  end
  info = self:ParseCustomAudio(info)
  for k, value in ipairs(self.data.resource.uploadedCustomAudioList) do
    if value.uuid == info.uuid then
      table.remove(self.data.resource.uploadedCustomAudioList, k)
      break
    end
  end
  table.insert(self.data.resource.uploadedCustomAudioList, info)
end

function ResourceService:AddOrUpdateMidiFile(info)
  if info == nil then
    return
  end
  info = self:ParseMidiAudio(info)
  for k, value in ipairs(self.data.resource.uploadedMidiList) do
    if value.uuid == info.uuid then
      table.remove(self.data.resource.uploadedMidiList, k)
      break
    end
  end
  table.insert(self.data.resource.uploadedMidiList, info)
end

function ResourceService:DeleteCustomAudioById(uuid)
  for k, value in ipairs(self.data.resource.uploadedCustomAudioList) do
    if value.uuid == uuid then
      table.remove(self.data.resource.uploadedCustomAudioList, k)
      break
    end
  end
end

function ResourceService:DeleteMidiById(uuid)
  for k, value in ipairs(self.data.resource.uploadedMidiList) do
    if value.uuid == uuid then
      table.remove(self.data.resource.uploadedMidiList, k)
      break
    end
  end
end

function ResourceService:ParseCustomAudio(info)
  info.uuid = info.id
  info.srcMd5 = info.desc or ""
  info.showName = AccountManager:getNickName() or GetS(352)
  return info
end

function ResourceService:ParseMidiAudio(info)
  info.uuid = info.id
  info.srcMd5 = info.desc or ""
  info.duration = info.duration or 0
  info.showName = ""
  if info.ori_uin then
    self:GetUserName(info, info.ori_uin)
  else
    info.showName = AccountManager:getNickName() or GetS(352)
  end
  return info
end

function ResourceService:GetUserName(info, uin)
  if uin == nil or ns_playercenter == nil then
    return
  end
  uin = getLongUin(uin)
  ns_playercenter.uin = AccountManager:getUin()
  ns_playercenter.func.WWW_get_player_profile(uin, function(ret_)
    if ret_ and ret_.ret == 0 and ret_.profile and info and ret_.profile.RoleInfo then
      info.showName = ret_.profile.RoleInfo.NickName or ""
      if IsUIFrameShown("ResourceCenterSoundLib") and GetInst("UIManager"):GetCtrl("ResourceCenterSoundLib") then
        GetInst("UIManager"):GetCtrl("ResourceCenterSoundLib"):RefreshCustomAudioList()
      end
    end
  end)
end

function ResourceService:UpdatePluginPackageShopItemResource(uuid, callback)
  ShowNoTransparentLoadLoop()
  local previewData, legal = self:GetPluginPreviewData(uuid)
  if not legal then
    HideNoTransparentLoadLoop()
    return
  end
  
  local function zipSuccessCallBack(ret, data)
    if ret ~= 0 then
      HideNoTransparentLoadLoop()
      ShowGameTips(GetS(16313))
      return
    end
    local url = self:Getserver() .. "/miniw/map/?act=upload_pre&src_type=custom_model_thumb"
    url = UrlAddAuth(url)
    
    local function response(ret, userdata)
      if ret and string.find(ret, "ok") then
        local pos = string.find(ret, ":")
        local url = string.sub(ret, pos + 1)
        url = string.reverse(url)
        url = string.sub(url, 2)
        url = string.reverse(url)
        self:ReqUploadSkuResourcePicZip(url, userdata, true)
      else
        HideNoTransparentLoadLoop()
        if ret == "list_full" then
          ShowGameTips(GetS(16319))
        else
          ns_error_msg.show(ret, 3)
        end
      end
    end
    
    ns_http.func.rpc_string(url, response, {
      skuinfo = data.skuinfo,
      md5 = data.md5,
      callback = data.callback
    }, nil, true)
  end
  
  local data = {
    skuinfo = {
      uuid = uuid,
      type = SkuType.plugin
    },
    callback = callback
  }
  local ok, jsonstr = pcall(JSON.encode, JSON, previewData)
  if ok then
    data.skuinfo.pluginInfolist = jsonstr
  end
  local uploadInfo = self:getOnePluginPackageUploadedInfo(uuid)
  if uploadInfo then
    data.skuinfo.src_list = AccountManager:getUin() .. "_" .. uploadInfo.id
  end
  local moddesc = ModMgr:getModDescByUUID(uuid)
  if moddesc then
    data.skuinfo.name = moddesc.name
  end
  threadpool:work(function()
    DoPluginPreviewResZipAndUpload(data, zipSuccessCallBack)
  end)
end

function ResourceService:ReqUpdateSkuResource(skuinfo, token, md5, callback)
  if type(skuinfo) ~= "table" then
    HideNoTransparentLoadLoop()
    return -1
  end
  local url = self:Getserver() .. "/miniw/cm?act=upCmGoods&thumb_md5=" .. md5
  local uri = ""
  for k, v in pairs(skuinfo) do
    if k == "name" or k == "desc" or k == "pluginInfolist" and skuinfo.type == SkuType.plugin then
      uri = uri .. "&" .. k .. "=" .. gFunc_urlEscape(v)
    else
      uri = uri .. "&" .. k .. "=" .. v
    end
  end
  url = UrlAddAuth(url .. uri .. "&" .. token)
  print("enter here ResourceService:ReqUpdateSkuResource url = " .. url)
  
  local function responseForUpdateSkuResource(ret, userdata)
    HideNoTransparentLoadLoop()
    self:RespUpdateSkuResource(ret, userdata)
  end
  
  ns_http.func.rpc(url, responseForUpdateSkuResource, {callback = callback}, nil, true)
end

function ResourceService:RespUpdateSkuResource(ret, userdata)
  print("ResourceService:RespUpdateSkuResource(ret, userdata) ----------------")
  print(ret)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    if userdata.callback then
      userdata.callback()
    end
    if ret.ret == 98 and (ret.msg == "error_open_svr_is_not_ok_wait" or ret.msg == "error_is_have_file_update") then
      ShowGameTips(GetS(33211), 3)
    else
      ns_error_msg.show(ret.msg, 3)
    end
    return
  end
  local skuid = ""
  if type(ret.data) == "table" and ret.data.id and ret.data.uin then
    skuid = self:AddSku(ret.data)
  end
  if userdata.callback then
    userdata.callback(skuid)
  end
  ShowGameTips(GetS(33202))
end

function ResourceService:IsPluginPackageOnSale(uuid)
  if self.data.resource.serverKeepPluginPackage[uuid] then
    return true
  end
  local info = self:getOnePluginPackageUploadedInfo(uuid)
  if info and info.use then
    return true
  end
  return false
end

function ResourceService:ReqCancelUpdateSku(skuid, callback)
  if type(skuid) ~= "string" then
    ShowGameTips(GetS(16314))
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=delupCmGoods&uin_goods_id=" .. skuid
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    ShowLoadLoopFrame(false)
    self:RespCancelUpdateSku(ret, userdata)
  end
  
  local data = {skuid = skuid, callback = callback}
  ShowLoadLoopFrame(true, "file:ResourceService -- func:ReqCancelUpdateSku")
  ns_http.func.rpc(url, response, data, nil, true)
end

function ResourceService:RespCancelUpdateSku(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  if ret.ret ~= 0 then
    ns_error_msg.show(ret.msg, 3)
  elseif userdata.callback then
    userdata.callback(userdata.skuid)
  end
end

function ResourceService:getCustomAudioUploadMaxLimit()
  return self.data.resource.uploadCustomAudioMaxLimit or 0
end

function ResourceService:getCustomAudioSingleSize()
  return self.data.resource.single_sound_size_limit or 0
end

function ResourceService:getCustomAudioUploadedList()
  return self.data.resource.uploadedCustomAudioList or {}
end

function ResourceService:getCustomAudioUploadSizeLimit()
  return self.data.resource.totalCustomAudioStorageSpace or 0
end

function ResourceService:getCustomAudioUploadedSize()
  return self:TotalCustomAudioSize()
end

function ResourceService:getMidiUploadedList()
  return self.data.resource.uploadedMidiList or {}
end

function ResourceService:getMidiSingleSize()
  return self.data.resource.single_midi_size_limit or 0
end

function ResourceService:getMidiTotalSize()
  return self.data.resource.totalMidiStoreSpace or 0
end

function ResourceService:getMidiUploadMaxLimit()
  return self.data.resource.uploadMidiNumLimit or 0
end

function ResourceService:getCustomAudioTime()
  return self.data.resource.uploadautotime or 0
end

function ResourceService:RequestCustomAudioList(callback)
  local url = self:Getserver() .. "/miniw/cm?act=getCustomModelByUin"
  url = UrlAddAuth_Ex(url)
  ns_http.func.rpc(url, function(...)
    if callback then
      callback(...)
    end
  end, nil, nil, true)
end

function ResourceService:GetDownloadMidiAudioUrl(uuid)
  local list = self:getMidiUploadedList()
  for k, v in ipairs(list) do
    if v.uuid == uuid then
      return self:GetResUrl(v.node, v.dir, v.md5)
    end
  end
  return ""
end

function ResourceService:GetDownloadCustomAudioUrl(uuid, isMidi)
  if isMidi == true then
    return self:GetDownloadMidiAudioUrl(uuid)
  end
  local list = self:getCustomAudioUploadedList()
  for k, v in ipairs(list) do
    if v.uuid == uuid then
      return self:GetResUrl(v.node, v.dir, v.md5)
    end
  end
  return ""
end

function ResourceService:DownloadCustomAudio(userData, callback, progressCallback_)
  if not userData or userData.uuid == nil then
    if callback then
      callback(userData, -1)
    end
    return
  end
  local uuid = userData.uuid
  local savePath = userData.savePath
  local url = self:GetDownloadCustomAudioUrl(uuid, userData.is_midi)
  if url == nil or url == "" then
    url = userData.url
  end
  if url == nil or url == "" then
    if callback then
      callback(userData, -2)
    end
    return
  end
  if not gFunc_isStdioDirExist(savePath) then
    gFunc_makeStdioDir(savePath)
  end
  local md5 = gFunc_getmd5(url)
  userData = userData or {}
  local filePath = userData.savePath .. userData.fileName
  ns_http.func.downloadFile(url, filePath, md5, function(ret, val)
    if val == 0 then
      if callback then
        callback(ret, val)
      end
    elseif callback then
      callback(ret, 10)
    end
  end, userData, progressCallback_)
end

function ResourceService:GetCdnNode(token_ret)
  local pos = string.find(token_ret, "node")
  local posEnd = string.find(token_ret, "&", pos, true)
  if posEnd then
    return string.sub(token_ret, pos + 5, posEnd - 1)
  else
    return string.sub(token_ret, pos + 5)
  end
end

function ResourceService:AddCustomAudioAfterUpload(user_data, token_ret, callback)
  user_data = user_data or {}
  local resName, resDesc = user_data.filename, user_data.srcMd5 or ""
  resName = resName or ""
  local md5_ = user_data.md5 or 0
  local type_str = tostring(user_data.res_type or CUSTOM_SOUND_TYPE)
  local url2 = self:Getserver() .. "/miniw/cm?act=addCustomModel&md5=" .. md5_ .. "&type=" .. type_str .. "&" .. token_ret
  url2 = url2 .. "&name=" .. gFunc_urlEscape(resName) .. "&desc=" .. gFunc_urlEscape(resDesc) .. "&uin_name=" .. gFunc_urlEscape(AccountManager:getNickName() or "_")
  if user_data.res_type == CUSTOM_MIDI_TYPE or user_data.res_type == CUSTOM_SOUND_TYPE then
    url2 = url2 .. "&duration=" .. tostring(user_data.duration)
  end
  url2 = UrlAddAuth_Ex(url2)
  Log("  url2 = " .. url2)
  local pos = string.find(token_ret, "node")
  local nodev = self:GetCdnNode(token_ret)
  pos = string.find(token_ret, "dir")
  local dirv = string.sub(token_ret, pos + 4)
  local info = {
    node = nodev,
    dir = dirv,
    md5 = md5_,
    srcMd5 = user_data.srcMd5,
    type = user_data.res_type,
    duration = user_data.duration
  }
  if type(url2) == "string" and url2 ~= "" then
    local function callback_(ret)
      print("AddCustomAudioAfterUpload act=addCustomModel cb_=", ret)
      
      local val = -1
      if ret and ret.ret == 0 then
        info.id = ret.id
        info.size = ret.size
        if ret.pseudo then
          info.pseudo = ret.pseudo
        end
        if ret.open_svr then
          info.open_svr = ret.open_svr
        end
        val = 0
      else
        if ret and ret.msg then
          ns_error_msg.show(ret.msg, 3)
        end
        if ret and ret.ret then
          val = ret.ret
        end
      end
      if callback then
        callback(val, user_data, info)
      end
    end
    
    ns_http.func.rpc(url2, callback_, nil, nil, 2)
  end
end

function ResourceService:TotalCustomAudioSize()
  local list = self:getCustomAudioUploadedList()
  local size = 0
  for k, v in ipairs(list) do
    size = size + (v.size or 0)
  end
  return size
end

function ResourceService:UploadCustomAudio(user_data, callback)
  local filepath = user_data.filepath
  self:ReqCustomAudioPreUploadCdnUrl(function(state, uploadurl, errMsg)
    print("UploadCustomAudio ReqCustomAudioPreUploadCdnUrl=", state, errMsg)
    if state == 0 then
      ns_http.func.upload_md5_file(filepath, uploadurl, callback, user_data)
    else
      if errMsg and errMsg ~= "" then
        ns_error_msg.show(errMsg, 3)
      end
      if callback then
        callback(4, "", user_data)
      end
    end
  end)
end

function ResourceService:ReqCustomAudioPreUploadCdnUrl(callback)
  local url = self:Getserver() .. "/miniw/map/?act=upload_pre&src_type=custom_model"
  if url == nil then
    if callback then
      callback(2, nil, "cdn url nil")
    end
    return
  end
  url = UrlAddAuth_Ex(url)
  
  local function callback_func(ret)
    local errMsg = ""
    local state = 0
    local uploadurl = ""
    if ret and string.find(ret, "ok") then
      local pos = string.find(ret, ":")
      local url = string.sub(ret, pos + 1)
      url = string.reverse(url)
      url = string.sub(url, 2)
      uploadurl = string.reverse(url)
      state = 0
    else
      state = 1
      if ret and ret.msg then
        errMsg = ret.msg or ""
      end
    end
    if callback then
      callback(state, uploadurl, errMsg)
    end
  end
  
  ns_http.func.rpc_string(url, callback_func, nil, nil, true)
end

function ResourceService:DelCustomAudio(resid, call_back)
  if not resid or resid == "" then
    Log("resid can not equal zero when canceling upload task!!!")
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=delCustomModel&id=" .. resid
  url = UrlAddAuth_Ex(url)
  
  local function callback_(ret)
    print("DelCustomAudio ret:", ret)
    local retVal = -1
    if type(ret) == "table" and ret.ret == 0 then
      retVal = 0
    else
      if ret and ret.msg then
        ns_error_msg.show(ret.msg, 3)
      end
      retVal = 1
    end
    if call_back then
      call_back(retVal)
    end
  end
  
  ns_http.func.rpc(url, callback_, nil, nil, true)
end

function ResourceService:ReqCustomAudioByIdSyn(id)
  local list = self:getCustomAudioUploadedList()
  if list then
    for k, v in ipairs(list) do
      if v.uuid == id then
        return self:GetResUrl(v.node, v.dir, v.md5), v.md5 or ""
      end
    end
  end
  local url = self:Getserver() .. "/miniw/cm?act=getCustomModelById&id=" .. tostring(id)
  url = UrlAddAuth_Ex(url)
  local audio_url = ""
  local md5 = ""
  local callback_end = false
  
  local function callback_(ret)
    print("GetCustomAudioById ret:", ret)
    if type(ret) == "table" and ret.ret == 0 and ret.data then
      local data = ret.data
      audio_url = self:GetResUrl(data.node, data.dir, data.md5)
      md5 = data.md5
    end
    callback_end = true
  end
  
  ns_http.func.rpc(url, callback_, nil, nil, true)
  for i = 1, 6 do
    threadpool:wait(0.3)
    if callback_end then
      break
    end
  end
  return audio_url, md5
end

function ResourceService:ReqCustomAudioById(id, callback, res_uin)
  local list = self:getCustomAudioUploadedList()
  if list then
    for k, v in ipairs(list) do
      if v.uuid == id then
        local url = self:GetResUrl(v.node, v.dir, v.md5)
        if callback then
          callback(url, {ret = 0, data = v})
        end
        break
      end
    end
  end
  local url = self:Getserver() .. "/miniw/cm?act=getCustomModelById&id=" .. tostring(id)
  if res_uin then
    url = url .. "&op_uin=" .. tostring(res_uin)
  end
  url = UrlAddAuth_Ex(url)
  
  local function callback_(ret)
    local audio_url = ""
    if type(ret) == "table" and ret.ret == 0 and ret.data then
      local data = ret.data
      audio_url = self:GetResUrl(data.node, data.dir, data.md5)
    end
    if callback then
      callback(audio_url, ret)
    end
  end
  
  ns_http.func.rpc(url, callback_, nil, nil, true)
end

function ResourceService:ReqMidiResURLById(id, callback, uin)
  self:ReqCustomAudioById(id, callback, uin)
end

function ResourceService:ReqAddOtherRes(ori_uin, ori_id, call_back)
  if ori_id == nil or ori_uin == nil then
    return
  end
  local url = self:Getserver() .. "/miniw/cm?act=add_other_res&ori_uin=" .. tostring(ori_uin) .. "&ori_id=" .. tostring(ori_id)
  url = url .. "&type=" .. tostring(CUSTOM_MIDI_TYPE)
  url = UrlAddAuth_Ex(url)
  
  local function callback_(ret)
    local data = {ret = -1, msg = ""}
    if ret then
      if ret.ret == 0 then
        self:AddOrUpdateMidiFile(ret.data)
        if ret.data then
          GetInst("ResourceDataManager"):SetMidiNewTag(ret.data.id, true)
        end
      end
      data = ret
    end
    if call_back then
      call_back(data)
    end
  end
  
  ns_http.func.rpc(url, callback_, nil, nil, true)
end

function ResourceService:getPullState()
  return self.data.resource.pullState
end

function ResourceService:getCustomPicUploadMaxLimit()
  return self.data.resource.uploadCustomPicMaxLimit or 0
end

function ResourceService:getCustomPicUploadedList()
  return self.data.resource.uploadedCustomPicList or {}
end

function ResourceService:getCustomPicUploadSizeLimit()
  return self.data.resource.totalCustomPicStorageSpace or 0
end

function ResourceService:getCustomPicUploadSingleSizeLimit()
  return self.data.resource.single_pic_size_limit or 0
end

function ResourceService:getCustomPicUploadedSize()
  local filesize = 0
  for _, value in ipairs(self.data.resource.uploadedCustomPicList) do
    filesize = filesize + value.size
  end
  return filesize
end

function ResourceService:checkFileIsUploaded(png_md5)
  for _, value in ipairs(self.data.resource.uploadedCustomPicList) do
    if value.png_md5 == png_md5 then
      return true
    end
  end
end

function ResourceService:AddUploadedCustomPic(transData, info)
  if info == nil then
    return
  end
  local resClass = transData.resClass
  local resId = info.id
  local folderData = ResourceCenter:getClassInfo(resClass, transData.folderIndex, CUSTOM_PIC_TYPE)
  if folderData then
    ResourceCenter:addOneResToClass(info.filename, true, transData.folderIndex, resClass, CUSTOM_PIC_TYPE)
    if resClass == MAP_LIB then
      local folderData = ResourceCenter:getClassInfo(PUBLIC_LIB, 0, CUSTOM_PIC_TYPE)
      if folderData then
        ResourceCenter:addOneResToClass(info.filename, true, 0, PUBLIC_LIB, CUSTOM_PIC_TYPE)
      end
    end
    GetInst("ResourceDataManager"):SetResourceStatus(transData.folderIndex, info.filename, UPLOADED_STATUS, CUSTOM_PIC_TYPE)
    GetInst("ResourceDataManager"):SetResourceID(transData.folderIndex, info.filename, resId, CUSTOM_PIC_TYPE)
    self:AddCustomPicById(info)
    local filePath = GetInst("ResourceDataManager"):picDownloadPath(string.gsub(resId, "_", ""))
    if CustomPicMgr.SetFileStatus then
      CustomPicMgr:SetFileStatus(filePath, 0)
    end
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
    if ctrl then
      ctrl.model:AddUploadedResToList(info)
      ctrl.model:AddUploadedResToFolder(info, transData.folderIndex, resClass)
      ctrl:RefreshResList()
    end
    if transData.fromPicSelector then
      GetInst("UgcMsgHandler"):GetUIEditor():dispatcher(UIEditorMsg.UIEDITOR_MSG.refresh_pic_selector)
    end
    if transData.fromVisualCodePicSelector then
      GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.AFTER_SELECTOR_UPLOAD_CUSTOMPIC)
    end
    if UGCModeMgr and UGCModeMgr:IsUGCMode() and GetInst("SceneEditorMsgHandler") then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_resource_list)
    end
  end
end

function ResourceService:DelUploadedCustomPic(id, folderIndex, resClass)
  if id == nil then
    return
  end
  resClass = resClass or PUBLIC_LIB
  local info = self:GetCustomPicInfo(id)
  if info then
    ResourceCenter:removeResource(resClass, folderIndex, info.filename, CUSTOM_PIC_TYPE)
    if resClass == PUBLIC_LIB then
      self:DeleteCustomPicById(id)
      local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
      if ctrl then
        ctrl.model:DelUploadedResToList(info)
        ctrl.model:DelUploadedResToFolder(info, folderIndex, resClass)
      end
    else
      local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
      if ctrl then
        ctrl.model:DelUploadedResToFolder(info, folderIndex, resClass)
      end
    end
  end
end

function ResourceService:UploadCustomPic(user_data, callback)
  local filepath = user_data.filepath
  self:ReqCustomAudioPreUploadCdnUrl(function(state, uploadurl, errMsg)
    print("UploadCustomPic ReqCustomAudioPreUploadCdnUrl=", state, errMsg)
    if state == 0 then
      ns_http.func.upload_md5_file(filepath, uploadurl, callback, user_data)
    else
      if errMsg and errMsg ~= "" then
        ns_error_msg.show(errMsg, 3)
      end
      if callback then
        callback(4, "", user_data)
      end
    end
  end)
end

function ResourceService:AddCustomPicAfterUpload(user_data, token_ret, callback)
  local resDescTab = {
    png_md5 = user_data.png_md5,
    resType = user_data.resType
  }
  local resDesc = JSON:encode(resDescTab)
  local resName = user_data.resname
  resName = resName or ""
  local md5_ = user_data.md5 or 0
  local url2 = self:Getserver() .. "/miniw/cm?act=addCustomModel&md5=" .. md5_ .. "&type=" .. tostring(CUSTOM_PIC_TYPE) .. "&" .. token_ret
  url2 = url2 .. "&name=" .. gFunc_urlEscape(resName) .. "&desc=" .. gFunc_urlEscape(resDesc)
  url2 = UrlAddAuth_Ex(url2)
  Log(" [AddCustomPicAfterUpload] url2 = " .. url2)
  local pos = string.find(token_ret, "node")
  local nodev = self:GetCdnNode(token_ret)
  pos = string.find(token_ret, "dir")
  local dirv = string.sub(token_ret, pos + 4)
  local info = {
    node = nodev,
    dir = dirv,
    md5 = md5_,
    type = CUSTOM_PIC_TYPE,
    name = resName,
    open_svr = 0,
    png_md5 = user_data.png_md5
  }
  if type(url2) == "string" and url2 ~= "" then
    local function callback_(ret)
      print("[AddCustomPicAfterUpload] act=addCustomModel cb_=", ret)
      
      local val = -1
      if ret and ret.ret == 0 then
        info.id = ret.id
        info.size = ret.size
        val = 0
      else
        if ret and ret.msg then
          ns_error_msg.show(ret.msg, 3)
        end
        if ret and ret.ret then
          val = ret.ret
        end
        if not ret then
          ShowGameTipsWithoutFilter(GetS(16165))
        end
      end
      if callback then
        callback(val, user_data, info)
      end
    end
    
    ns_http.func.rpc(url2, callback_, nil, nil, 2)
  end
end

function ResourceService:DownloadCustomPic(userData, callback, progressCallback_)
  if not userData or userData.id == nil then
    if callback then
      callback(userData, -1)
    end
    return
  end
  
  local function reqUrlBack(url)
    if not url then
      if callback then
        callback(userData, -1)
      end
      return
    end
    userData.url = url
    local savePath = userData.savePath
    if not gFunc_isStdioDirExist(savePath) then
      gFunc_makeStdioDir(savePath)
    end
    local md5 = gFunc_getmd5(url)
    ns_http.func.downloadFile(url, userData.filePath, md5, function(ret, val)
      print("[DownloadCustomPic]", val)
      if callback then
        callback(ret, val)
      end
    end, userData, progressCallback_)
  end
  
  if userData.url then
    reqUrlBack(userData.url)
  else
    self:ReqCustomPicById(userData.id, reqUrlBack)
  end
end

function ResourceService:DelCustomPic(resid, call_back)
  if not resid or resid == "" then
    Log("resid can not equal zero when canceling upload task!!!")
    return
  end
  local ids = utils.split(resid, "_")
  local url = self:Getserver() .. "/miniw/cm?act=delCustomModel&id=" .. ids[#ids]
  url = UrlAddAuth_Ex(url)
  
  local function callback_(ret)
    print("DelCustomPic ret:", ret)
    local retVal = -1
    if type(ret) == "table" and ret.ret == 0 then
      retVal = 0
    else
      if ret and ret.msg then
        ns_error_msg.show(ret.msg, 3)
      end
      retVal = 1
    end
    if call_back then
      call_back(retVal)
    end
  end
  
  ns_http.func.rpc(url, callback_, nil, nil, true)
end

function ResourceService:ReqCustomPicById(id, callBack)
  local list = self:getCustomPicUploadedList()
  if list then
    for k, v in ipairs(list) do
      if v.id == id then
        if callBack then
          callBack(self:GetResUrl(v.node, v.dir, v.md5))
        end
        return
      end
    end
  end
  local ids = utils.split(id, "_")
  if #ids ~= 2 then
    if callBack then
      callBack(nil)
    end
    return
  end
  
  local function func(replaceUin, isTransportMap)
    local url = self:Getserver() .. "/miniw/cm?act=getCustomModelById&id=" .. ids[2]
    url = url .. "&op_uin=" .. replaceUin
    url = UrlAddAuth_Ex(url)
    
    local function rpcCallBack(ret)
      print("GetCustomPicById ret:", ret)
      local url
      if type(ret) == "table" and ret.ret == 0 and ret.data then
        local data = ret.data
        url = self:GetResUrl(data.node, data.dir, data.md5)
      end
      if callBack then
        callBack(url)
      end
    end
    
    ns_http.func.rpc(url, rpcCallBack, nil, nil, true)
  end
  
  if not isAbroadEvn() then
    func(ids[1])
  elseif GetInst("ResourceCenterCustomPicMgrInterface").checkTransport then
    GetInst("ResourceCenterCustomPicMgrInterface"):checkTransport(tonumber(ids[1]), func)
  else
    func(ids[1])
  end
end

function ResourceService:AddCustomPicById(info)
  for k, value in ipairs(self.data.resource.uploadedCustomPicList) do
    if value.id == info.id then
      return
    end
  end
  table.insert(self.data.resource.uploadedCustomPicList, info)
end

function ResourceService:GetCustomPicInfo(id)
  for k, value in ipairs(self.data.resource.uploadedCustomPicList) do
    if value.id == id then
      return value
    end
  end
end

function ResourceService:DeleteCustomPicById(id)
  for k, value in ipairs(self.data.resource.uploadedCustomPicList) do
    if value.id == id then
      table.remove(self.data.resource.uploadedCustomPicList, k)
      break
    end
  end
end

function ResourceService:PrepareDownCustomPicLib()
  for i, v in ipairs(self.data.resource.uploadedCustomPicList) do
    GetInst("ResourceDataManager"):AddDownloadCustomPicQueue(v.id)
    local filePath = GetInst("ResourceDataManager"):picDownloadPath(string.gsub(v.id, "_", ""))
    if CustomPicMgr.SetFileStatus then
      CustomPicMgr:SetFileStatus(filePath, v.open_svr or 0)
    end
  end
end
