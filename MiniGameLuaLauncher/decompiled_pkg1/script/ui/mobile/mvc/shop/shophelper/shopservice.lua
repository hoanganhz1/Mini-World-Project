local ShopService = Class("ShopService")
local instance

function ShopService:GetInst()
  if instance == nil then
    instance = ClassList.ShopService.instance()
  end
  return instance
end

function ShopService:Init()
  self.define = {}
  self.data = {}
  self.define.skinProductShopPath = "data/http/skinDetails/"
  self.define.skinProductShopPicName = "data/http/skinDetails/productShop%s.png_"
  self.define.rollingPicPath = "data/http/skins/commendRolling%s.png_"
  self.define.onceDownloadPartCount = 100
  self.define.downloadMinPartID = 6
  self.define.downloadPartPath = "data/http/productions/%d_%d.zip"
  self.define.downloadAuthorUin = 1000
  self.define.localPartResInfoFileName = "customSkin"
  self.define.localPartResInfoKey = "partResInfo"
  self.define.reqPartResInfoUrl = g_http_root_map .. "miniw/profile?act=get_production_detail_list&list=%s&" .. http_getS1Map()
  self.define.reqOwnedPartInfoUrl = "http://120.24.63.165:6000/miscquery/query_avatar_list_by_uin/?uin=%d&reqfield=%s"
  self.define.reqOwnedPartInfoUrlFormal = "https://wskacchm.mini1.cn:%d/miscquery/query_avatar_list_by_uin/?uin=%d&reqfield=%s"
  self.define.reqOwnedPartInfoUrlOverSea = "http://update.miniworldgame.com:6000/miscquery/query_avatar_list_by_uin/?uin=%d&reqfield=%s"
  self.define.reqOwnedPartInfoUrlOverTest = "http://acchm.miniworldplus.com:6000/miscquery/query_avatar_list_by_uin/?uin=%d&reqfield=%s"
  self.define.reqOwnedPartInfoField = "AuthorUin,ModelID,Part,ExpireTime,Tag,CreateTime"
  self.define.iconPath = "ui/roleicons/avatar_icon1000_%s.png"
  self.define.gashaponExchangeShopPicPath = "data/http/skins/GashaponExchangeShop%s.png_"
  self.data.curDownloadPartIndex = 0
  self.data.maxDownloadPartIndex = 0
  self.data.serverPartResInfo = {}
  self.data.localPartResInfo = getkv(self.define.localPartResInfoKey, self.define.localPartResInfoFileName) or {}
  self.data.cacheDownloadAvtPartId = {}
  self.data.textureInfo = {}
  self.data.upLoadArCount = 0
  self.data.firstUpLoadArCount = false
  self.define.downloadWeaponResUin = 2000
  self.data.downloadWeaponResTab = {}
  self.data.curDownloadWeaponResIndex = 0
  self.data.maxDownloadWeaponResIndex = 0
  self.define.onceDownloadWeaponResCount = 100
  self.define.downloadWeaponPath = "data/http/weapon/%s.zip"
  self.define.weaponIconPath = "ui/gunicons/%d.png"
  self.define.localWeaponResInfoFileName = "weaponSkin"
  self.define.localWeaponResInfoKey = "weaponResInfo"
  self.data.serverWeaponResInfo = {}
  self.data.localWeaponResInfo = getkv(self.define.localWeaponResInfoKey, self.define.localWeaponResInfoFileName) or {}
  self.define.reqWeaponResInfoUrl = g_http_root_map .. "/miniw/profile?act=get_production_detail_list&list=%s&" .. http_getS1Map()
  self.data.limitGfitIds = {}
end

function ShopService:GetDef()
  return self.define
end

function ShopService:DownloadSkinProductShopPic()
  if ns_shop_config2.skin_self_product and check_apiid_ver_conditions(ns_shop_config2.skin_self_product) then
    local loadingDir = self.define.skinProductShopPath
    if not gFunc_isStdioDirExist(loadingDir) then
      gFunc_makeStdioDir(loadingDir)
    end
    local product_config = ns_shop_config2.skin_self_product.product_config
    if product_config then
      for skinId, picConfig in pairs(product_config) do
        local aPicPath = string.format(self.define.skinProductShopPicName, skinId .. "_" .. trimUrlFile(picConfig.picUrl))
        if not gFunc_isStdioFileExist(aPicPath) then
          ns_http.func.downloadPng(picConfig.picUrl, aPicPath, nil, nil, nil)
        end
      end
    end
  end
end

function ShopService:DownloadCommendRollingPic()
  local picConfig = GetInst("ShopConfig"):GetCfgByKey("rollingCommendSkins")
  for i = 1, #picConfig do
    local aPic = picConfig[i]
    local aPicUrl = aPic.picUrl
    local aPicId = aPic.picId
    local aPicPath = string.format(self.define.rollingPicPath, aPicId .. "_" .. trimUrlFile(aPicUrl))
    ns_http.func.downloadPng(aPicUrl, aPicPath, nil, nil, nil)
  end
end

function ShopService:IsFinishDownLoadSkinPartRes()
  if self.data.curDownloadPartIndex >= self.data.maxDownloadPartIndex then
    return true
  else
    return false
  end
end

function ShopService:DownloadSkinPartRes(isFirst)
  if EnableShopSkinPartDownload then
    local beginIndex = 0
    local endIndex = 0
    local partDefs = GetInst("ShopDataManager"):GetSkinPartDefs()
    if partDefs then
      self.data.maxDownloadPartIndex = #partDefs
      local downloadPartDefs = {}
      if isFirst then
        beginIndex = 1
        endIndex = 15
      else
        beginIndex = self.data.curDownloadPartIndex
        endIndex = self.data.curDownloadPartIndex + self.define.onceDownloadPartCount - 1
        return
      end
      self.data.curDownloadPartIndex = endIndex + 1
      for i = beginIndex, endIndex do
        if partDefs[i] then
          table.insert(downloadPartDefs, partDefs[i])
        end
      end
      threadpool:work(function()
        if isFirst then
          local function callback()
            self:OnceDownloadSkinPartRes(isFirst, downloadPartDefs)
          end
          
          self:GetServerPartResInfo(callback, downloadPartDefs)
        elseif 0 < #downloadPartDefs then
          local function callback()
            self:OnceDownloadSkinPartRes(isFirst, downloadPartDefs)
          end
          
          self:GetServerPartResInfo(callback, downloadPartDefs)
        else
          local ctrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib", "uiCtrlOpenList")
          if ctrl then
            ctrl:CheckIsLoading()
          end
        end
      end)
    end
  end
end

function ShopService:OnceDownloadSkinPartRes(isFirst, downloadPartDefs, callback, callbackData)
  local curDownLoadCount = 0
  local onceDownLoadCount = 0
  
  local function downLoad(partID, realPartID)
    if partID >= self.define.downloadMinPartID then
      local partInfo = self.data.serverPartResInfo[partID]
      local filePath = string.format(self.define.downloadPartPath, self.define.downloadAuthorUin, partID)
      
      local function downLoadCallback(obj, errorCode)
        curDownLoadCount = curDownLoadCount + 1
        if isFirst then
          if curDownLoadCount == onceDownLoadCount and callback then
            callback(callbackData)
          end
        elseif curDownLoadCount == onceDownLoadCount then
          self:DownloadSkinPartRes()
        end
        local localInfo = self.data.localPartResInfo or {}
        if not localInfo[partID] then
          localInfo[partID] = {}
        end
        localInfo[partID].MD5 = partInfo.MD5
        localInfo[partID].Url = partInfo.Url
        self:SetLocalPartResInfo(localInfo)
      end
      
      ns_http.func.downloadFile(partInfo.Url, filePath, partInfo.MD5, downLoadCallback)
    else
      curDownLoadCount = curDownLoadCount + 1
      if isFirst and curDownLoadCount == onceDownLoadCount and callback then
        callback(callbackData)
      end
    end
  end
  
  local function compareServerAndLocalInfo()
    local localInfo = self.data.localPartResInfo or {}
    local serverInfo = self.data.serverPartResInfo
    local partDefs = downloadPartDefs
    for i = 1, #partDefs do
      local partID = partDefs[i].ModelID
      local realPartID = partDefs[i].Part
      local partInfo = serverInfo[partID]
      if partInfo then
        local filePath = string.format(self.define.downloadPartPath, self.define.downloadAuthorUin, partID)
        if gFunc_isStdioFileExist(filePath) then
          local localMd5 = gFunc_getSmallFileMd5(filePath)
          local serverMd5 = partInfo.MD5
          if localMd5 ~= serverMd5 then
            onceDownLoadCount = onceDownLoadCount + 1
            downLoad(partID, realPartID)
          else
            if not localInfo[partID] then
              localInfo[partID] = {}
            end
            localInfo[partID].MD5 = partInfo.MD5
            localInfo[partID].Url = partInfo.Url
            if (onceDownLoadCount == 0 or onceDownLoadCount == curDownLoadCount) and i == #partDefs and not isFirst then
              self:DownloadSkinPartRes()
            end
            if isFirst and curDownLoadCount == onceDownLoadCount and callback and i == #partDefs then
              callback(callbackData)
            end
          end
        else
          onceDownLoadCount = onceDownLoadCount + 1
          downLoad(partID)
        end
      end
    end
    self:SetLocalPartResInfo(localInfo)
  end
  
  if EnableShopSkinPartDownload then
    compareServerAndLocalInfo()
  end
end

function ShopService:GetServerPartResInfo(callback, partDefs)
  local function getMd5ByUrl(url)
    for i = #url, 1, -1 do
      if string.sub(url, i, i) == "/" then
        return string.sub(url, i + 1)
      end
    end
    return nil
  end
  
  local partResPath = ""
  local partDefs = partDefs or {}
  for i = 1, #partDefs do
    local partID = partDefs[i].ModelID
    if partID then
      if i == 1 then
        partResPath = self.define.downloadAuthorUin .. "_" .. partID
      else
        partResPath = string.format(partResPath .. "," .. self.define.downloadAuthorUin .. "_" .. partID)
      end
    end
  end
  local gid = gen_gid()
  local url = string.format(self.define.reqPartResInfoUrl, partResPath)
  
  local function getServerInfoCallback(ret)
    if ret and type(ret) == "table" then
      for k, v in pairs(ret) do
        if type(v) == "table" and v.url and v._k_ then
          local info = {}
          info.Url = v.url
          info.MD5 = getMd5ByUrl(v.url)
          self:SetServerPartResInfo(v.pos, info)
        end
      end
      if callback then
        callback()
      end
    else
      MiniLogWarning("error: GetServerPartResInfo fail, ret =", ret)
    end
  end
  
  ns_http.func.rpc(url, getServerInfoCallback, nil, nil, true)
end

function ShopService:CheckSkinPartRes(partID, body, icon, flag, user_callback, extBodyParam)
  if user_callback and type(user_callback) ~= "function" then
    print("ShopService:CheckSkinPartRes partID=", partID, ", invalid user_callback", gDebugTraceback())
  end
  local code = ErrorCode.OK
  if not EnableShopSkinPartDownload then
    return ErrorCode.OK
  elseif partID < self.define.downloadMinPartID then
    return ErrorCode.OK
  else
    local filePath = string.format(self.define.downloadPartPath, self.define.downloadAuthorUin, partID)
    local fileIs = gFunc_isStdioFileExist(filePath)
    if fileIs then
      local fileMD5 = gFunc_getSmallFileMd5(filePath)
      if self.data.localPartResInfo[partID] and self.data.localPartResInfo[partID].MD5 then
        if self.data.localPartResInfo[partID].MD5 == fileMD5 then
          code = ErrorCode.OK
        else
          code = 1
        end
      elseif self.data.serverPartResInfo[partID] and self.data.serverPartResInfo[partID].MD5 then
        if self.data.serverPartResInfo[partID].MD5 == fileMD5 then
          code = ErrorCode.OK
        else
          code = 1
        end
      else
        code = 1
      end
    else
      code = 1
    end
  end
  if code ~= ErrorCode.OK and not flag and not IsStandAloneMode() then
    local partDefs = {}
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partID)
    if not partDef then
      return 2
    end
    table.insert(partDefs, partDef)
    
    local function callback(callbackData)
      threadpool:work(function()
        local partID = callbackData.partID
        local body
        if callbackData.bodyptr then
          body = callbackData.bodyptr
        elseif callbackData.bodyId then
          body = UIActorBodyManager:getAvatarBody(callbackData.bodyId, false)
        end
        local icon = callbackData.icon
        if not body or tolua.isnull(body) then
          print("body is nil or body is wild pointer")
        else
          local bodyParam = {
            id = partID,
            body = body,
            isAsyn = false,
            isUse = true
          }
          if extBodyParam then
            for i, v in pairs(extBodyParam) do
              bodyParam[i] = v
            end
          end
          GetInst("AvatarBodyManager"):AddSkinPart(bodyParam)
        end
        if icon and not tolua.isnull(icon) then
          if icon.SetTexture then
            icon:SetTexture(string.format(self.define.iconPath, partID))
          elseif icon.setURL then
            icon:setURL(string.format(self.define.iconPath, partID))
          end
        end
        if callbackData.user_callback and type(user_callback) == "function" then
          callbackData.user_callback({partID = partID})
        end
      end)
    end
    
    if body then
      GetInst("AvatarBodyManager"):FillDefaultSkinPart(body)
    end
    local bodyId
    if body then
      bodyId = body:getAvtBodyID()
    end
    local callbackData = {
      partID = partID,
      bodyId = bodyId,
      icon = icon,
      user_callback = user_callback,
      bodyptr = body
    }
    
    local function downback()
      self:OnceDownloadSkinPartRes(true, partDefs, callback, callbackData)
    end
    
    self:GetServerPartResInfo(downback, partDefs)
  end
  return code
end

function ShopService:SetServerPartResInfo(partID, info)
  self.data.serverPartResInfo[partID] = info
end

function ShopService:SetLocalPartResInfo(info)
  self.data.localPartResInfo = info
  setkv(self.define.localPartResInfoKey, self.data.localPartResInfo, self.define.localPartResInfoFileName)
end

function ShopService:ReqOwnedPartInfo()
  local url = ""
  local env = get_game_env()
  if env == 0 then
    local randomPorts = {
      16000,
      16010,
      16020,
      16030,
      16040,
      16050
    }
    math.randomseed(os.time())
    local random = math.random(1, 6)
    local randomPort = randomPorts[random] or 16000
    url = string.format(self.define.reqOwnedPartInfoUrlFormal, randomPort, AccountManager:getUin(), self.define.reqOwnedPartInfoField)
  elseif env == 10 then
    url = string.format(self.define.reqOwnedPartInfoUrlOverSea, AccountManager:getUin(), self.define.reqOwnedPartInfoField)
  elseif env == 11 then
    url = string.format(self.define.reqOwnedPartInfoUrlOverTest, AccountManager:getUin(), self.define.reqOwnedPartInfoField)
  else
    url = string.format(self.define.reqOwnedPartInfoUrl, AccountManager:getUin(), self.define.reqOwnedPartInfoField)
  end
  ns_http.func.rpc_string_raw(url, function(ret)
    self:RspOwnedPartInfo(ret)
  end)
end

function ShopService:DownloadPartRes(modelIDs, callback, callbackdata)
  local code = ErrorCode.OK
  if not EnableShopSkinPartDownload then
    return ErrorCode.OK
  end
  local partDefs = {}
  for i = 1, #modelIDs do
    local modelid = 0
    if type(modelIDs[i]) == "number" then
      modelid = modelIDs[i]
    else
      modelid = modelIDs[i].ModelID
    end
    if not self.data.cacheDownloadAvtPartId[modelid] then
      local part_ = {ModelID = modelid}
      table.insert(partDefs, part_)
    end
  end
  if #partDefs == 0 then
    if callback then
      callback(callbackdata)
    end
    return
  end
  
  local function finish_downback()
    for i = 1, #partDefs do
      local modelid = partDefs[i].ModelID
      self.data.cacheDownloadAvtPartId[modelid] = 1
    end
    if callback then
      callback(callbackdata)
    end
  end
  
  threadpool:work(function()
    threadpool:wait(0.1)
    
    local function downback()
      self:OnceDownloadSkinPartRes(true, partDefs, finish_downback)
    end
    
    self:GetServerPartResInfo(downback, partDefs)
  end)
end

function ShopService:RspOwnedPartInfo(ret)
  local ret = JSON:decode(ret)
  if ret and ret.code == ErrorCode.OK and GetInst("ShopDataManager"):GetSkinPartDefs() then
    GetInst("ShopDataManager"):SetSkinPartOwnedFlag(ret.msg)
    GetInst("ShopDataManager"):FilterSkinPartDefs()
    GetInst("ShopDataManager"):LinkSkinPartDefs()
    GetInst("ShopDataManager"):SortSkinPartDefs()
    GetInst("ShopDataManager"):UpdatePlayerUsingSeatInfo()
    threadpool:work(function()
      GetInst("ShopDataManager"):OrganizeSkinPartDefsToSkinLibV2()
    end)
  end
end

function ShopService:GetLocalPartIsExist(partID)
  local filePath = string.format(self.define.downloadPartPath, self.define.downloadAuthorUin, partID)
  if gFunc_isStdioFileExist(filePath) then
    return true
  else
    return false
  end
end

function ShopService:GetPlayerProfile(uin)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  print("GetPlayerProfile0", seq)
  threadpool:work(function()
    print("ShopService:GetPlayerProfile0000")
    
    local function callback(ret)
      print("GetPlayerProfile3", ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end
    
    threadpool:wait(0.5)
    ns_playercenter.self_data_dirty = true
    print("GetPlayerProfile1", uin)
    ns_playercenter.func.WWW_get_player_profile(uin, callback)
  end)
  print("GetPlayerProfile2", seq)
  return threadpool:wait(seq, timeout, tick)
end

function ShopService:UpARTextureInfo(uin, seatID)
  if not uin then
    return -1
  end
  print("UpARTextureInfo1", uin, seatID)
  if seatID and self.data.textureInfo and self.data.textureInfo[uin] and self.data.textureInfo[uin][seatID] then
    return 0
  else
    print("UpARTextureInfo3", uin)
    local _, ret = self:GetPlayerProfile(uin)
    print("UpARTextureInfo4", ret)
    if ret and ret.ret == 0 then
      if ret.profile and ret.profile.custom_skin then
        if uin == AccountManager:getUin() then
          self:ResetTextureInfo(uin)
          for k, v in pairs(ret.profile.custom_skin) do
            self:SetTextureInfo(uin, k, v)
            self:CheckArStateAndCancelUse(uin, k, v)
          end
        else
          self:ResetTextureInfo(uin)
          for k, v in pairs(ret.profile.custom_skin) do
            self:SetTextureInfo(uin, k, v)
            self:CheckArStateAndCancelUse(uin, k, v)
            seatID = k
          end
        end
      else
        self.data.upLoadArCount = 0
      end
    end
  end
  if self.data.textureInfo and self.data.textureInfo[uin] and self.data.textureInfo[uin][seatID] then
    return 0, seatID
  end
end

function ShopService:ResetTextureInfo(uin, seatID)
  if self.data.textureInfo and self.data.textureInfo[uin] then
    if seatID then
      if self.data.textureInfo[uin][seatID] then
        self.data.textureInfo[uin][seatID] = nil
      end
    else
      self.data.textureInfo[uin] = nil
      self.data.textureInfo[uin] = {}
    end
  end
end

function ShopService:ReSetFirstUpLoadArCount()
  self.data.firstUpLoadArCount = false
end

function ShopService:SetTextureInfo(uin, seatID, info)
  if seatID == "cc" then
    self.data.upLoadArCount = info
  elseif seatID == "cc_time" and not self.data.firstUpLoadArCount then
    local ltime = os.difftime(os.time(), info)
    if 86400 < ltime and self.data.upLoadArCount > 4 then
      self.data.upLoadArCount = 4
    end
    self.data.firstUpLoadArCount = true
  end
  if not (uin and seatID) or not info then
    return
  end
  if not self.data.textureInfo[uin] then
    self.data.textureInfo[uin] = {}
  end
  if not self.data.textureInfo[uin][seatID] then
    self.data.textureInfo[uin][seatID] = {}
  end
  self.data.textureInfo[uin][seatID] = info
end

function ShopService:CheckArStateAndCancelUse(uin, seatID, info)
  if uin == AccountManager:getUin() then
    local curSeatID = AccountManager:avatar_seat_current()
    if seatID == curSeatID and info and info.open_svr ~= 10 then
      local code = AccountManager:avatar_seat_takeoff()
      if code == 0 then
        HeadCtrl:DefaultHead()
      end
    end
  end
end

function ShopService:GetTextureInfo(uin, seatID)
  if not uin or not seatID then
    return
  end
  if self.data.textureInfo and self.data.textureInfo[uin] and self.data.textureInfo[uin][seatID] then
    return self.data.textureInfo[uin][seatID]
  else
    return nil
  end
end

function ShopService:GetUpLoadArCount()
  return self.data.upLoadArCount or 0
end

function ShopService:SetUpLoadArCount(num, add)
  if add then
    self.data.upLoadArCount = self.data.upLoadArCount + num
  else
    self.data.upLoadArCount = num
  end
end

function ShopService:GetARTextureState(uin, seatID)
  if uin == AccountManager:getUin() then
    local seatInfo = GetInst("ShopDataManager"):GetSkinSeatInfo(seatID)
    if seatInfo and seatInfo.def then
      local seatType, texPath = self:SeatInfoGetTexture(seatInfo.def)
      if seatType == 1 and string.find(texPath, "entity/player/player12") then
        return 1
      end
    end
  end
  local info = self:GetTextureInfo(uin, seatID)
  if info and info.checked == 2 then
    return 2
  end
  if info and info.open_svr then
    if info.open_svr == 10 then
      return 1
    elseif info.open_svr == 4 then
      return 2
    else
      return 0
    end
  end
  return 0
end

function ShopService:CheckAndResetArSkinUploadState(uin, seatID)
  if uin == AccountManager:getUin() then
    local info = self:GetTextureInfo(uin, seatID)
    local uploadState = self:GetARUploadState(seatID)
    if info and info.checked ~= 2 then
      if not info.open_svr then
        self:SetARUploadState(seatID, "1")
      elseif info.open_svr and info.open_svr == 0 then
        self:SetARUploadState(seatID, "2")
      end
    elseif not info and not uploadState then
      self:SetARUploadState(seatID, "1")
    end
  end
end

function ShopService:SeatInfoGetTexture(seatInfo)
  local path = seatInfo and seatInfo.texture and seatInfo.texture.Path
  if path then
    if not string.find(path, "/") then
      path = "data/arcamera/" .. path .. ".png_"
    end
    if gFunc_isFileExist(path) then
      return 1, path
    else
      return 2, path
    end
  end
  return 3
end

function ShopService:SetARUploadState(seatID, state)
  local miniId = AccountManager:getUin()
  setkv(miniId .. "_ARUpLoadState_" .. seatID, state)
end

function ShopService:GetARUploadState(seatID)
  local miniId = AccountManager:getUin()
  return getkv(miniId .. "_ARUpLoadState_" .. seatID)
end

function ShopService:VerifyARTexture(uin, seatID, seatInfo, call_back)
  if uin and seatID then
    local seatType = GetInst("ShopDataManager"):GetSeatTypeById(seatID)
    if seatInfo and seatInfo.texture then
      local code, texPath = self:SeatInfoGetTexture(seatInfo)
      if texPath and string.find(texPath, "entity/player/player12") then
        return 1, texPath
      end
      if code == 1 then
        local ret, _seatId = self:UpARTextureInfo(uin, seatID)
        if ret == 0 then
          _seatId = _seatId or seatID
          local texInfo = self:GetTextureInfo(uin, _seatId)
          local checked = self:GetARTexCheckResult(texInfo, texPath)
          return checked, texPath
        else
          return 0, texPath
        end
      elseif code == 2 then
        threadpool:work(function()
          self:DownloadTex(uin, seatID, texPath, call_back)
        end)
      end
    elseif seatType == 2 then
      local seatInfo_ = seatInfo
      if uin == AccountManager:getUin() then
        seatInfo_ = GetInst("ShopDataManager"):GetSkinSeatInfo(seatID)
        seatInfo_ = seatInfo_ and seatInfo_.def or nil
      end
      if seatInfo_ then
        local code, texPath = self:SeatInfoGetTexture(seatInfo_)
        if texPath and string.find(texPath, "entity/player/player12") then
          return 1, texPath
        end
        if code == 1 then
          if self:UpARTextureInfo(uin, seatID) == 0 then
            local texInfo = self:GetTextureInfo(uin, seatID)
            local checked = self:GetARTexCheckResult(texInfo, texPath)
            return checked, texPath
          else
            return 0, texPath
          end
        elseif code == 2 then
          threadpool:work(function()
            self:DownloadTex(uin, seatID, texPath, call_back)
          end)
        end
      end
    end
  end
  return -1
end

function ShopService:GetARTexCheckResult(texInfo, texPath)
  print("ShopService:GetARTexCheckResult", texInfo)
  if texInfo and texInfo.md5 then
    if gFunc_getSmallFileMd5(texPath) ~= texInfo.md5 then
      gFunc_deleteStdioFile(texPath)
      return 2
    end
    if texInfo.checked == 2 then
      return texInfo.checked
    elseif texInfo.open_svr == 10 then
      return 1
    elseif texInfo.open_svr == 4 then
      return 2
    else
      return 0
    end
  else
    return -1
  end
end

function ShopService:DownloadTex(uin, seatID, texPath, call_back)
  print("ShopService:DownloadTex", uin, seatID)
  uin = uin or AccountManager:getUin()
  if seatID then
    local function cb_(ret)
      self:downloadtex_callback_pos(ret, uin, seatID, texPath, call_back)
    end
    
    local url_ = g_http_root_map .. "miniw/profile?act=get_custom_skin&seq=" .. seatID .. "&op_uin=" .. uin .. "&" .. http_getS1Map()
    ns_http.func.rpc(url_, cb_, nil, nil, true)
  end
  return false
end

function ShopService:downloadtex_callback_pos(ret_, uin, seatID, texPath, call_back)
  print("ShopService:downloadtex_callback_pos", ret_)
  if ret_ and ret_.msg == "ok" then
    self:SetTextureInfo(uin, seatID, ret_.data)
    local url_ = ret_.url
    local file_path = "data/arcamera/arskin_" .. uin .. "_" .. seatID .. ".png_"
    if texPath then
      file_path = texPath
    end
    
    local function download_file_ok(obj, errcode)
      print("download_file_ok: ", obj, errcode)
      if errcode == 0 and call_back then
        call_back()
      end
    end
    
    if gFunc_isStdioFileExist(file_path) then
      download_file_ok()
    else
      ns_http.func.downloadFile(url_, file_path, ret_.data.md5, download_file_ok)
    end
  end
end

function ShopService:DeleteServerTex(uin, seatID)
  if not uin and not seatID then
    return
  end
  
  local function call_back(ret_)
    print("DeleteServerTex cb", ret_)
    self:ResetTextureInfo(uin, seatID)
  end
  
  ns_http.func.del_user_ar_tex(seatID, call_back)
end

function ShopService:IsAllDefaultPart(skinDef, texInfo, code)
  if skinDef and skinDef.texture and skinDef.texture.Path then
    if string.find(skinDef.texture.Path, "entity/player/player12") then
      return true
    end
    if gFunc_isFileExist(skinDef.texture.Path) then
      if texInfo and (texInfo.checked or texInfo.open_svr) and code == -1 then
        return true
      end
      return false
    else
      return true
    end
  else
    return true
  end
end

function ShopService:ReqPrizeDraw(payId, nickName, callback)
  local url = g_http_root_map .. "/miniw/php_cmd?act=treasure_chest_fruit&pay_type=%s&name=%s&" .. http_getS1(true)
  local payType = ""
  if payId == 1 then
    payType = "pay_one"
  else
    payType = "pay_five"
  end
  url = string.format(url, payType, ns_http.func.url_encode(nickName))
  ns_http.func.rpc(url, function(data)
    self:RspPrizeDraw(data, callback)
  end, nil, nil, true)
end

function ShopService:RspPrizeDraw(data, callback)
  if data and data.ret == ErrorCode.OK then
    if callback then
      callback(data.rewards, true)
    end
  else
    if data == nil then
      ShowGameTips(GetS(37))
    elseif data.ret == 10004 then
      ShowGameTips(GetS(30230))
    elseif data.ret == 10003 and AccountGameModeClass:IsVisitorMode() then
      ShowGameTips(GetS(22011))
    else
      ShowGameTips(GetS(30097))
    end
    if callback then
      callback(false, false)
    end
  end
end

function ShopService:ReqFragmentExchange(itemId, callback)
  local jsonStr = ""
  if type(itemId) == "table" then
    jsonStr = JSON:encode(itemId)
  else
    jsonStr = JSON:encode({itemId})
  end
  local url = g_http_root_map .. "/miniw/php_cmd?act=treasure_chest_exchange&itemlist=" .. jsonStr .. "&" .. http_getS1(true)
  print("url=", url)
  ns_http.func.rpc(url, function(data)
    self:RspFragmentExchange(data, callback)
  end, nil, nil, true)
end

function ShopService:RspFragmentExchange(data, callback)
  print("data=", data)
  if data and data.ret == ErrorCode.OK then
    if callback then
      callback(data.rewards)
    end
  elseif data.ret == 10003 then
    ShowGameTips(GetS(30229))
  elseif data.ret == 10004 then
    ShowGameTips(GetS(30230))
  elseif data.ret == 10005 then
    ShowGameTips(GetS(30231))
  elseif data.ret == 10006 then
    ShowGameTips(GetS(30232))
  else
    ShowGameTips(GetS(37))
  end
end

function ShopService:ReqPrizeWinnerList(pos, callback)
  local url = g_http_root_map .. "/miniw/php_cmd?act=treasure_chest_get_notice&pos=%d&" .. http_getS1(true)
  url = string.format(url, pos)
  ns_http.func.rpc(url, function(data)
    self:RspPrizeWinnerList(data, callback)
  end, nil, nil, true)
end

function ShopService:RspPrizeWinnerList(data, callback)
  if data == nil then
    return
  end
  if data.ret == ErrorCode.OK then
    if callback then
      callback(data)
    end
  else
    ShowGameTips(data.msg)
  end
end

function ShopService:ReqGiftConfig(callback)
  local url = g_http_root_map .. "/miniw/mission?act=get_gift_status&" .. http_getS1(true)
  ns_http.func.rpc(url, function(data)
    self:RspGiftConfig(data, callback)
  end, nil, nil, true)
end

function ShopService:RspGiftConfig(data, callback)
  if not data then
    return
  end
  if data.ret and data.ret ~= ErrorCode.OK then
    ShowGameTips(data.msg)
  elseif callback then
    callback(data)
  end
end

function ShopService:ReqGiftBuy(giftId, callback, failCallback)
  ShowNoTransparentLoadLoop()
  local url = g_http_root_map .. "/miniw/mission?act=buy_gift&id=%d&" .. http_getS1(true)
  url = string.format(url, giftId)
  ns_http.func.rpc(url, function(data)
    self:RspGiftBuy(data, callback, failCallback)
  end, nil, nil, true)
end

function ShopService:ReqSelGiftBuy(giftId, itemId, num, callback, failCallback)
  ShowNoTransparentLoadLoop()
  local url = g_http_root_map .. "/miniw/mission?act=buy_select_gift&id=%d&propid=%d&num=%d&" .. http_getS1(true)
  url = string.format(url, giftId, itemId, num)
  ns_http.func.rpc(url, function(data)
    self:RspGiftBuy(data, callback, failCallback)
  end, nil, nil, true)
end

function ShopService:GetErrorMsg(data)
  local errStr
  if not data then
    errStr = GetS(9287)
  elseif data.ret and data.ret ~= ErrorCode.OK then
    if data.ret == 6000004 then
      errStr = GetS(3516)
    else
      errStr = GetS(t_ErrorCodeToString[data.ret])
    end
  end
  return errStr
end

function ShopService:RspGiftBuy(data, callback, failCallback)
  HideNoTransparentLoadLoop()
  local errorMsg = self:GetErrorMsg(data)
  if errorMsg then
    ShowGameTips(errorMsg)
    if failCallback then
      failCallback(errorMsg)
    end
    return
  end
  if callback then
    callback(data)
  end
end

function ShopService:ReqLotteryGiftBuy(giftId, num, callback, failCallback, userdata)
  ShowNoTransparentLoadLoop()
  local url = g_http_root_map .. "/miniw/mission?act=buy_switch_gift&id=%d&num=%d&use=0&" .. http_getS1(true)
  url = string.format(url, giftId, num)
  ns_http.func.rpc(url, function(data)
    self:RspLotteryGiftBuy(data, callback, failCallback, userdata)
  end, nil, nil, true)
end

function ShopService:RspLotteryGiftBuy(data, callback, failCallback, userdata)
  HideNoTransparentLoadLoop()
  local errorMsg = self:GetErrorMsg(data)
  if errorMsg then
    ShowGameTips(errorMsg)
    if failCallback then
      failCallback(errorMsg)
    end
    return
  end
  if callback then
    callback(data, userdata)
  end
end

function ShopService:ReqGiftPresent(giftId, presentUin, num, txt, callback)
  ShowNoTransparentLoadLoop()
  num = num or 1
  local url = g_http_root_map .. "/miniw/mission?act=present_switch_gift&id=%d&num=%d&presented_uin=%d&present_str=%s&" .. http_getS1(true)
  url = string.format(url, giftId, num, presentUin, txt)
  ns_http.func.rpc(url, function(data)
    self:RspGiftPresent(data, callback)
  end, nil, nil, true)
end

function ShopService:RspGiftPresent(data, callback)
  HideNoTransparentLoadLoop()
  if not data then
    ShowGameTips(GetS(9287))
    return
  end
  if data.ret and data.ret ~= ErrorCode.OK then
    if data.ret == 6000004 then
      ShowGameTips(GetS(3516))
    else
      ShowGameTips(GetS(t_ErrorCodeToString[data.ret]))
    end
  elseif callback then
    callback(data)
  end
end

function ShopService:SendWantGiftReq(skinid, frienduin, coin_num, title, content, opt_type, ishide, callback)
  local itemid = 0
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinid)
  if skinDef then
    itemid = skinDef.UnlockItem
  end
  url = string.format(url, frienduin, skinid, coin_num, title, content, opt_type, ishide, itemid)
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "op_demand_apply",
    friend_uin = frienduin,
    skinid = skinid,
    coin_num = coin_num,
    title = title,
    content = content,
    op_ret = opt_type,
    ishide = ishide,
    itemid = itemid
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  threadpool:work(function()
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  end)
end

function ShopService:AddWantGiftMailID(id)
  local hasMailid = false
  local demandMailID = getkv("demand_skin_mail") or {}
  if demandMailID and id and id ~= 0 then
    for k, v in pairs(demandMailID) do
      if v == id then
        hasMailid = true
        break
      end
    end
  end
  if not hasMailid and id and id ~= 0 then
    table.insert(demandMailID, id)
    setkv("demand_skin_mail", demandMailID)
  end
end

function ShopService:FindWantGiftMailID(id)
  local hasMailid = false
  local demandMailID = getkv("demand_skin_mail") or {}
  if demandMailID and id and id ~= 0 then
    for k, v in pairs(demandMailID) do
      if v == id then
        hasMailid = true
        break
      end
    end
  end
  return hasMailid
end

function ShopService:RemoveWantGiftMailID(id)
  local demandMailID = getkv("demand_skin_mail") or {}
  if demandMailID and id and id ~= 0 then
    for k, v in pairs(demandMailID) do
      if v == id then
        table.remove(demandMailID, k)
        setkv("demand_skin_mail", demandMailID)
      end
    end
  end
end

function ShopService:ReqFirstRechargeStatus(callback)
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "chargereward_statusinfo",
    platform = GetClientInfo():getPlatform()
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  threadpool:work(function()
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  end)
end

function ShopService:ReqGetrecharge_reward(rechargeType, callback)
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "getrecharge_reward",
    type = rechargeType,
    platform = GetClientInfo():getPlatform()
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ShowLoadLoopFrame2(true, "file:ShopService -- ReqGetrecharge_reward")
  threadpool:work(function()
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  end)
end

function ShopService:BuyChangeSkinRequest(param, buyType, costType, callback, failcallback)
  local function buySucCallBack()
    if callback then
      callback(param)
    end
  end
  
  local function buyFailCallBack(code)
    ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    if failcallback then
      failcallback()
    end
  end
  
  if GetInst("SkinDiscountManager"):IsSkinDiscountOpen() then
    local disCountIndex, needNum = GetInst("SkinDiscountManager"):GetSkinDiscountId()
    GetInst("ShopService"):NotifyServerBuySkin(param.skinId, buyType, costType, needNum, disCountIndex, buySucCallBack, buyFailCallBack)
  else
    local code = AccountManager:getAccountData():notifyServerBuySkin(param.skinId, param.buySkinType)
    if code == ErrorCode.OK then
      buySucCallBack()
    else
      buyFailCallBack(code)
    end
  end
end

function ShopService:UseChangeSkinHeadFrame(frameId)
  local url_ = g_http_root_map .. "miniw/profile?act=setProfile&head_frame_id=" .. frameId .. "&" .. http_getS1Map()
  Log(url_)
  ns_http.func.rpc(url_, function(ret_)
    if ret_ and ret_.ret and ret_.ret == 0 then
      t_exhibition.playerinfo.head_frame_id_select = frameId
      HeadFrameCtrl:SetHeadFrameId(frameId)
      WWW_setPlayerFrameId_cb(ret_)
    end
  end, nil, nil, true)
end

function ShopService:ReqUserLuckyVal(call)
  local url = g_http_root .. "/miniw/welfare?"
  local reqParams = {
    act = "welfare_gift_get_info"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  threadpool:work(function()
    ns_http.func.rpc(url, function(ret)
      if ret and ret.ret == ErrorCode.OK then
        GetInst("ShopDataManager"):SetUserLotteryGiftLucky(ret.data.lucky_values)
        GetInst("ShopDataManager"):SetUserLotteryGiftLimit(ret.data.limit_buy)
        if call then
          call()
        end
      else
        print("---HTTP ERROR--->>ShopService:ReqUserLuckyVal<<---reason:>>param nil<<")
      end
    end, nil, nil, false, true)
  end)
end

function ShopService:ReqPlayerSubscriptionStatus(callback)
  if if_show_shop_subscription() then
    local url = g_http_common .. "miniw/business?"
    local reqParams = {
      act = "check_subscribe_status",
      platform = GetClientInfo():getPlatform()
    }
    local paramStr, md5 = http_getParamMD5(reqParams)
    url = table.concat({
      url,
      paramStr,
      "&md5=",
      md5
    })
    threadpool:work(function()
      ns_http.func.rpc(url, callback, nil, nil, true, true)
    end)
  end
end

function ShopService:ReqCreateSubscriptionOrder(fee_id, fee_type, itemid, price, callback)
  local url = g_http_root .. "miniw/business?"
  local reqParams = {
    act = "normal_order_create",
    fee_id = fee_id,
    fee_type = fee_type,
    itemid = itemid,
    price = price,
    platform = GetClientInfo():getPlatform()
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("merci url ", url)
  threadpool:work(function()
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  end)
end

function ShopService:ReqGetSubscriptionReward(fee_id, reward_id, callback)
  local url = g_http_root .. "/miniw/business?act=user_get_subscribe_reward&fee_id=%d&reward_id=%d&platform=%s&" .. http_getS1(true)
  url = string.format(url, fee_id, reward_id, GetClientInfo():getPlatform())
  print("merci url ", url)
  threadpool:work(function()
    ns_http.func.rpc(url, callback, nil, nil, true)
  end)
end

function ShopService:ReqShopGifBuyGift(giftitem_id, buyCount, succesCall, failureCall, kickItems)
  ShowNoTransparentLoadLoop()
  
  local function urlEncode(s)
    s = string.gsub(s, "([^%w%.%- _])", function(c)
      return string.format("%%%02X", string.byte(c))
    end)
    return string.gsub(s, " ", "+")
  end
  
  local url = g_http_root .. "/miniw/welfare?"
  local reqParams = {
    act = "welfare_gift_buy_gift",
    buy_id = giftitem_id,
    buy_times = buyCount,
    kick_items = urlEncode(kickItems)
  }
  print("after urlencodexx = ", reqParams)
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  threadpool:work(function()
    ns_http.func.rpc(url, function(ret)
      HideNoTransparentLoadLoop()
      if ret and ret.ret == ErrorCode.OK then
        local data = ret.data
        if data.gift_id and data.lucky_value then
          GetInst("ShopDataManager"):UpdateUserLotteryGiftLucky(data.gift_id, data.lucky_value)
        end
        if succesCall then
          succesCall(data)
        end
      else
        if not ret then
          print("---HTTP ERROR--->>ShopService:ReqShopGifBuyGift<<---reason:>>param nil<<")
        else
          ShowGameTips(GetS(ret.ret))
        end
        if failureCall then
          failureCall(data)
        end
      end
    end, nil, nil, false, true)
  end)
end

function ShopService:ReqShopDirectBuyGiftOrder(gift_id, succCallback, failCallback)
  ShowNoTransparentLoadLoop()
  local confUrl = UrlPath:GetAddress(UrlPathConf.GiftCashPurcharseOrder)
  local url = self:GetShortPostUrl(confUrl)
  print("test ReqShopDirectBuyGiftOrder url == ", url)
  local key = "8aa7c844f44dca9a0af98edc49759b01"
  local channel = ""
  if GetClientInfo():isAndroid() then
    channel = "google"
  elseif GetClientInfo():isApple() then
    channel = "apple"
  end
  local reqParam = {}
  reqParam.actions = {
    cash = {gift_id = gift_id, ch = channel}
  }
  reqParam.common_param = httpServer:g_generateCommonParamForServer()
  if not reqParam.common_param.ip_address then
    reqParam.common_param.ip_address = ""
  end
  local ok, jsonstr = pcall(JSON.encode, JSON, reqParam)
  if not ok or not jsonstr then
    HideNoTransparentLoadLoop()
    return
  end
  
  local function callback_(ret, code)
    HideNoTransparentLoadLoop()
    MiniLog("ReqShopDirectBuyGiftOrder ret code = ", ret, code)
    local ok, ret_tb = pcall(JSON.decode, JSON, ret)
    if ok and ret_tb and ret_tb.code == 0 then
      if succCallback then
        succCallback(ret_tb.data)
      end
    elseif failCallback then
      failCallback(code, ret_tb and ret_tb.msg)
    end
  end
  
  print("ReqShopDirectBuyGiftOrder url,jsonstr = ", url, jsonstr)
  local https_header = "Content-Type:application/json"
  ns_http.func.rpc_sort_md5_do_post(url, callback_, key, jsonstr, true, nil, nil, nil, https_header)
end

function ShopService:ReqShopDirectBuySendProp(orderId, outerOderId, outerOrderInfo, succCallback, failCallback)
  ShowNoTransparentLoadLoop()
  local confUrl = UrlPath:GetAddress(UrlPathConf.GiftCashPurcharseSend)
  local url = self:GetShortPostUrl(confUrl)
  local key = "8aa7c844f44dca9a0af98edc49759b01"
  local channel = ""
  if GetClientInfo():isAndroid() then
    channel = "google"
  elseif GetClientInfo():isApple() then
    channel = "apple"
  end
  local reqParam = {}
  reqParam.actions = {
    buy = {
      ch = channel,
      type = "cash",
      order_id = tonumber(orderId),
      outer_order_id = outerOderId,
      outer_order_info = outerOrderInfo
    }
  }
  reqParam.common_param = httpServer:g_generateCommonParamForServer()
  if not reqParam.common_param.ip_address then
    reqParam.common_param.ip_address = ""
  end
  local ok, jsonstr = pcall(JSON.encode, JSON, reqParam)
  if not ok or not jsonstr then
    HideNoTransparentLoadLoop()
    return
  end
  
  local function callback_(ret, code)
    HideNoTransparentLoadLoop()
    DebugRechargePrint("ReqShopDirectBuySendProp ret code = ", ret, code)
    local ok, ret_tb = pcall(JSON.decode, JSON, ret)
    if ok and ret_tb and ret_tb.code == 0 then
      if succCallback then
        succCallback(ret_tb.data)
      end
    elseif failCallback then
      failCallback(code, ret_tb and ret_tb.msg)
    end
  end
  
  DebugRechargePrint("ReqShopDirectBuySendProp url,jsonstr = ", url, jsonstr)
  local https_header = "Content-Type:application/json"
  ns_http.func.rpc_sort_md5_do_post(url, callback_, key, jsonstr, true, nil, nil, nil, https_header)
end

function ShopService:ReqShopGiftLimitPurcharseStatus(callback)
  local uin = AccountManager:getUin()
  if self.data.limitGfitIds and self.data.limitGfitIds[uin] then
    if callback then
      callback(self.data.limitGfitIds[uin])
    end
    return
  end
  local confUrl = UrlPath:GetAddress(UrlPathConf.GiftCashPurcharseConf)
  local url = self:GetShortPostUrl(confUrl)
  local key = "8aa7c844f44dca9a0af98edc49759b01"
  local reqParam = {}
  reqParam.actions = {
    get = {}
  }
  reqParam.common_param = httpServer:g_generateCommonParamForServer()
  if not reqParam.common_param.ip_address then
    reqParam.common_param.ip_address = ""
  end
  local ok, jsonstr = pcall(JSON.encode, JSON, reqParam)
  if not ok or not jsonstr then
    return
  end
  
  local function callback_(ret, code)
    DebugRechargePrint("ReqShopGiftLimitPurcharseStatus ret code = ", ret, code)
    local ok, ret_tb = pcall(JSON.decode, JSON, ret)
    if ok and ret_tb and ret_tb.code == 0 then
      self.data.limitGfitIds[uin] = ret_tb.data
      if callback then
        callback(ret_tb.data)
      end
    end
  end
  
  DebugRechargePrint("ReqShopGiftLimitPurcharseStatus url,jsonstr = ", url, jsonstr)
  local https_header = "Content-Type:application/json"
  ns_http.func.rpc_sort_md5_do_post(url, callback_, key, jsonstr, true, nil, nil, nil, https_header)
end

function ShopService:UpdateLimigGiftIds(giftId)
  local uin = AccountManager:getUin()
  if not self.data.limitGfitIds[uin] then
    self.data.limitGfitIds[uin] = {}
  end
  table.insert(self.data.limitGfitIds[uin], giftId)
  DebugRechargePrint("UpdateLimigGiftIds - giftId = ", giftId, self.data.limitGfitIds, uin)
end

function ShopService:GetShortPostUrl(url)
  if not url then
    return
  end
  if string.find(url, "http://") and string.len(url) > 8 then
    return string.sub(url, 8, string.len(url))
  end
  if string.find(url, "https://") and string.len(url) > 9 then
    return string.sub(url, 9, string.len(url))
  end
  return url
end

function ShopService:ReqUseLotteryGift(giftId, num, call)
  ShowNoTransparentLoadLoop()
  local url = g_http_root .. "/miniw/welfare?"
  local reqParams = {
    act = "welfare_gift_use_item",
    item_id = giftId,
    times = num
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  threadpool:work(function()
    ns_http.func.rpc(url, function(ret)
      HideNoTransparentLoadLoop()
      if ret and ret.ret == ErrorCode.OK then
        local data = ret.data
        if data.gift_id and data.lucky_value then
          GetInst("ShopDataManager"):UpdateUserLotteryGiftLucky(data.gift_id, data.lucky_value)
        end
        if call then
          call(data)
        end
      elseif not ret then
        print("---HTTP ERROR--->>ShopService:ReqUseLotteryGift<<---reason:>>param nil<<")
      else
        ShowGameTips(GetS(ret.ret))
      end
    end, nil, nil, false, true)
  end)
end

function ShopService:ReqCheckGiveAwaySkin(uin, skinid, callback)
  local url = g_http_root .. "/miniw/business?act=demand_skin_check&friend=%d&skinid=%d&platform=%s&" .. http_getS1(true)
  url = string.format(url, uin, skinid, GetClientInfo():getPlatform())
  ShowNoTransparentLoadLoop()
  threadpool:work(function()
    ns_http.func.rpc(url, callback, nil, nil, true)
  end)
end

function ShopService:RecordGiveAwaySkin(uin, skinid)
  local url = g_http_root .. "/miniw/business?act=demand_skin_record&friend=%d&skinid=%d&platform=%s&" .. http_getS1(true)
  url = string.format(url, uin, skinid, GetClientInfo():getPlatform())
  threadpool:work(function()
    ns_http.func.rpc(url, function(ret)
      print("merci ret ", ret)
    end, nil, nil, true)
  end)
end

function ShopService:DownloadGashaponExchengeShopPic()
  if ns_business_config.gift_mall then
    local exchangeData = ns_business_config.gift_mall.welfare_lottery_exchange
    if exchangeData and next(exchangeData) ~= nil then
      for index, value in ipairs(exchangeData or {}) do
        local aPicUrl = value.picadd or ""
        local aPicId = value.itemid1
        local aPicPath = string.format(self.define.gashaponExchangeShopPicPath, aPicId .. "_" .. trimUrlFile(aPicUrl))
        ns_http.func.downloadPng(aPicUrl, aPicPath, nil, nil, nil)
      end
    end
  end
end

function ShopService:DownloadWeaponRes(isFirst)
  local beginIndex = 0
  local endIndex = 0
  local downloadWeaponDefs = {}
  if isFirst then
    beginIndex = 1
    endIndex = 15
  else
    beginIndex = self.data.curDownloadWeaponResIndex
    endIndex = self.data.curDownloadWeaponResIndex + self.define.onceDownloadWeaponResCount - 1
  end
  self.data.curDownloadWeaponResIndex = endIndex + 1
  for i = beginIndex, endIndex do
    if self.data.downloadWeaponResTab[i] then
      table.insert(downloadWeaponDefs, self.data.downloadWeaponResTab[i])
    end
  end
  threadpool:work(function()
    if isFirst then
      if next(downloadWeaponDefs) then
        local function callback()
          self:OnceDownloadWeaponRes(isFirst, downloadWeaponDefs)
        end
        
        self:GetServerWeaponResInfo(callback, downloadWeaponDefs)
      end
    elseif 0 < #downloadWeaponDefs then
      local function callback()
        self:OnceDownloadWeaponRes(isFirst, downloadWeaponDefs)
      end
      
      self:GetServerWeaponResInfo(callback, downloadWeaponDefs)
    elseif if_show_shop_weaponStyle() then
      local ctrl = GetInst("UIManager"):GetCtrl("ShopWeapon", "uiCtrlOpenList")
      if ctrl then
        ctrl:CheckWeaponResIsLoading()
      end
    else
      local ctrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib", "uiCtrlOpenList")
      if ctrl then
        ctrl:CheckWeaponResIsLoading()
      end
    end
  end)
end

function ShopService:DownloadArsenalResInfoList()
  local url = g_http_root_map .. "/miniw/profile?act=get_user_productions&op_uin=%d&" .. http_getS1Map()
  url = string.format(url, self.define.downloadWeaponResUin)
  
  local function getServerInfoCallback(ret)
    if ret and ret.list then
      self.data.downloadWeaponResTab = {}
      for i, v in ipairs(ret.list) do
        if v.id then
          table.insert(self.data.downloadWeaponResTab, i, v.id)
        end
      end
      if next(self.data.downloadWeaponResTab) then
        self.data.maxDownloadWeaponResIndex = #self.data.downloadWeaponResTab or 0
        self:DownloadWeaponRes(true)
      end
    end
  end
  
  ns_http.func.rpc(url, getServerInfoCallback, nil, nil, true)
end

function ShopService:IsFinishDownLoadWeaponRes()
  if self.data.curDownloadWeaponResIndex >= self.data.maxDownloadWeaponResIndex then
    return true
  else
    return false
  end
end

function ShopService:GetServerWeaponResInfo(callback, partDefs)
  local function getMd5ByUrl(url)
    for i = #url, 1, -1 do
      if string.sub(url, i, i) == "/" then
        return string.sub(url, i + 1)
      end
    end
    return nil
  end
  
  local partResPath = ""
  partResPath = table.concat(partDefs, ",")
  local url = string.format(self.define.reqWeaponResInfoUrl, partResPath)
  
  local function getServerInfoCallback(ret)
    if ret then
      for k, v in pairs(ret) do
        if v and v.url and v._k_ then
          local info = {}
          info.Url = v.url
          info.MD5 = getMd5ByUrl(v.url)
          local key = self.define.downloadWeaponResUin .. "_" .. v.pos
          self:SetServerWeaponResInfo(key, info)
        end
      end
      if callback then
        callback()
      end
    end
  end
  
  ns_http.func.rpc(url, getServerInfoCallback, nil, nil, true)
end

function ShopService:OnceDownloadWeaponRes(isFirst, downloadPartDefs, callback, callbackData)
  local curDownLoadCount = 0
  local onceDownLoadCount = 0
  
  local function downLoad(weaponID)
    local partInfo = self.data.serverWeaponResInfo[weaponID]
    local filePath = string.format(self.define.downloadWeaponPath, weaponID)
    
    local function downLoadCallback(obj, errorCode)
      curDownLoadCount = curDownLoadCount + 1
      if isFirst then
        if curDownLoadCount == onceDownLoadCount and callback then
          callback(callbackData)
        end
      elseif curDownLoadCount == onceDownLoadCount then
        self:DownloadWeaponRes()
      end
    end
    
    ns_http.func.downloadFile(partInfo.Url, filePath, partInfo.MD5, downLoadCallback)
  end
  
  local function compareServerAndLocalInfo()
    local localInfo = self.data.localWeaponResInfo or {}
    local serverInfo = self.data.serverWeaponResInfo
    for i = 1, #downloadPartDefs do
      local partID = downloadPartDefs[i]
      local partInfo = serverInfo[partID]
      if partInfo then
        local filePath = string.format(self.define.downloadWeaponPath, partID)
        if gFunc_isStdioFileExist(filePath) then
          local localMd5 = gFunc_getSmallFileMd5(filePath)
          local serverMd5 = partInfo.MD5
          if localMd5 ~= serverMd5 then
            onceDownLoadCount = onceDownLoadCount + 1
            downLoad(partID)
          else
            if not localInfo[partID] then
              localInfo[partID] = {}
            end
            localInfo[partID].MD5 = partInfo.MD5
            localInfo[partID].Url = partInfo.Url
            if (onceDownLoadCount == 0 or onceDownLoadCount == curDownLoadCount) and i == #downloadPartDefs and not isFirst then
              self:DownloadSkinPartRes()
            end
          end
        else
          onceDownLoadCount = onceDownLoadCount + 1
          downLoad(partID)
        end
      end
    end
    self:SetLocalWeaponResInfo(localInfo)
  end
  
  compareServerAndLocalInfo()
end

function ShopService:SetServerWeaponResInfo(weaponID, info)
  self.data.serverWeaponResInfo[weaponID] = info
end

function ShopService:SetLocalWeaponResInfo(info)
  self.data.localWeaponResInfo = info
  setkv(self.define.localWeaponResInfoKey, self.data.localWeaponResInfo, self.define.localWeaponResInfoFileName)
end

function ShopService:CheckSkinWeaponRes(weaponID, icon, isFgui, user_callback)
  local code = ErrorCode.OK
  local filePath = string.format(self.define.downloadWeaponPath, self.define.downloadWeaponResUin .. "_" .. weaponID)
  local fileIs = gFunc_isStdioFileExist(filePath)
  local key = self.define.downloadWeaponResUin .. "_" .. weaponID
  if fileIs then
    local fileMD5 = gFunc_getSmallFileMd5(filePath)
    if self.data.localWeaponResInfo[key] and self.data.localWeaponResInfo[key].MD5 then
      if self.data.localWeaponResInfo[key].MD5 == fileMD5 then
        code = ErrorCode.OK
      else
        code = 1
      end
    elseif self.data.serverWeaponResInfo[key] and self.data.serverWeaponResInfo[key].MD5 then
      if self.data.serverWeaponResInfo[key].MD5 == fileMD5 then
        code = ErrorCode.OK
      else
        code = 1
      end
    else
      code = 1
    end
  else
    code = 1
  end
  if code ~= ErrorCode.OK then
    local downloadWeaponDefs = {}
    table.insert(downloadWeaponDefs, key)
    
    local function callback(callbackData)
      threadpool:work(function()
        local weaponID = callbackData.weaponID
        local icon = callbackData.icon
        if icon then
          if isFgui then
            icon:setURL(string.format(self.define.weaponIconPath, weaponID))
          else
            icon:SetTexture(string.format(self.define.weaponIconPath, weaponID))
          end
        end
      end)
      if callbackData.user_callback and type(callbackData.user_callback) == "function" then
        callbackData.user_callback({
          weaponID = callbackData.weaponID
        })
      end
    end
    
    local callbackData = {
      weaponID = weaponID,
      icon = icon,
      isFgui = isFgui,
      user_callback = user_callback
    }
    if next(downloadWeaponDefs) then
      local function downback()
        self:OnceDownloadWeaponRes(true, downloadWeaponDefs, callback, callbackData)
      end
      
      self:GetServerWeaponResInfo(downback, downloadWeaponDefs)
    end
  end
  return code
end

function ShopService:ReqBuyWeaponSkin(buytype, shopID, skinID, callback)
  ShowNoTransparentLoadLoop()
  local url = g_http_root .. "/miniw/mall?"
  local act = ""
  if buytype == 1 then
    act = "purchase_weponskin"
  elseif buytype == 2 then
    act = "exchange_weponskin"
  end
  local reqParams = {act = act, id = shopID}
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  
  local function reqCallBack(ret)
    HideNoTransparentLoadLoop()
    if ret and ret.ret then
      if ret.ret == 0 then
        if ret.data and ret.data.expired then
          local expired = ret.data.expired
          GetInst("ShopDataManager"):UpdateWeaponSkin(skinID, expired)
          if callback then
            callback()
          end
        end
      else
        ShowGameTipsWithoutFilter(GetS(ret.ret))
      end
    end
  end
  
  ns_http.func.rpc(url, reqCallBack, nil, nil, true, true)
end

function ShopService:ReqUseWeaponSkin(useType, skinid, weaponType, callback)
  ShowNoTransparentLoadLoop()
  local url = g_http_root .. "/miniw/mall?"
  local act = ""
  if useType == 1 then
    act = "wear_weponskin"
  elseif useType == 2 then
    act = "unwear_weponskin"
  end
  local reqParams = {
    act = act,
    id = skinid,
    type = weaponType
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  
  local function reqCallBack(ret)
    HideNoTransparentLoadLoop()
    if ret and ret.ret then
      if ret.ret == 0 then
        if ret.data then
          GetInst("ShopDataManager"):SetUseWeaponSkinData(ret.data)
          if callback then
            callback()
          end
          if WeaponSkin_HelperModule then
            WeaponSkin_HelperModule:ReSetUserSkins(AccountManager:getUin(), ret.data, true)
          end
        end
      else
        ShowGameTipsWithoutFilter(GetS(ret.ret))
      end
    end
  end
  
  ns_http.func.rpc(url, reqCallBack, nil, nil, true, true)
end

function ShopService:ReqAllWeaponSkin(refreshCall)
  if not if_show_weapon() then
    return
  end
  local url = g_http_root .. "/miniw/mall?"
  local reqParams = {
    act = "query_all_weponskin"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  
  local function reqCallBack(ret)
    if ret and ret.ret and ret.ret == 0 and ret.data then
      local owneWeaponSkinData = ret.data.package or {}
      local userWeaponSkinData = ret.data.wear or {}
      GetInst("ShopDataManager"):SetAllWeaponSkinData(owneWeaponSkinData)
      GetInst("ShopDataManager"):SetUseWeaponSkinData(userWeaponSkinData)
      if refreshCall then
        refreshCall()
      end
    end
  end
  
  ns_http.func.rpc(url, reqCallBack, nil, nil, true, true)
end

function ShopService:ReqWarehouseUseWeaponSkin(itemid, num, callBack)
  local url = g_http_root .. "/miniw/mall?"
  local reqParams = {
    act = "use_skin_item",
    id = itemid,
    num = num
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ShowNoTransparentLoadLoop()
  ns_http.func.rpc(url, callBack, nil, nil, true, true)
end

function ShopService:ReqWarehouseRecycleWeaponSkin(itemid, num, callBack)
  local url = g_http_root .. "/miniw/mall?"
  local reqParams = {
    act = "reclaim_item",
    id = itemid,
    num = num
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ShowNoTransparentLoadLoop()
  ns_http.func.rpc(url, callBack, nil, nil, true, true)
end

function ShopService:SendWeaponGiftReq(weaponID, frienduin, coin_num, title, content, mail_type, cost_type, ctx, callback)
  local url = g_http_common .. "miniw/mall?"
  local reqParams = {
    act = "present_weponskin",
    friend_uin = frienduin,
    skin_id = weaponID,
    coin_num = coin_num,
    title = title,
    content = content,
    mail_type = mail_type,
    cost_type = cost_type,
    content_ctx = ctx
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  threadpool:work(function()
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  end)
end

function ShopService:DownloadWeaponResAsRequired(downloadWeaponDefs, loadFinishCallback)
  if downloadWeaponDefs and 0 < #downloadWeaponDefs then
    local function callback()
      self:OnceDownloadWeaponRes(true, downloadWeaponDefs, loadFinishCallback)
    end
    
    self:GetServerWeaponResInfo(callback, downloadWeaponDefs)
  end
end

function ShopService:NotifyServerBuySkin(skinId, buyType, costType, costNum, disCountIndex, sucCallBack, failCallBack)
  local url = g_http_root .. "miniw/mall?"
  local reqParams = {
    act = "mall_buy_skin",
    skin_id = skinId,
    time_type = buyType,
    discount_id = disCountIndex or 0,
    cost_type = costType,
    cost_num = costNum
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "NotifyServerBuySkin")
  threadpool:work(function()
    ns_http.func.rpc(url, function(ret)
      ShowLoadLoopFrame(false)
      print("NotifyServerBuySkin ret = ", ret)
      if ret and ret.ret == 0 then
        AccountManager:data_update()
        if sucCallBack then
          sucCallBack()
        end
        if reqParams.discount_id ~= 0 then
          self:ReqSkinDiscountData()
        end
        local aggActInterface = GetInst("AggActInterface")
        if aggActInterface then
          aggActInterface:SubmibAggSkinTask({
            skinId = skinId,
            buyType = buyType,
            costType = costType
          })
        end
      elseif ret and ret.ret and ret.ret ~= 0 and failCallBack then
        failCallBack(ret.ret)
      end
    end, nil, nil, true, true)
  end)
end

function ShopService:ReqUseSkinDiscount(itemId, itemNum, callBack)
  local url = g_http_root .. "miniw/mall?"
  local reqParams = {
    act = "conversion_discount",
    discount_id = itemId,
    discount_num = itemNum
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, function(ret)
    print("ReqUseSkinDiscount ret = ", ret)
    if ret and ret.ret == 0 then
      self:ReqSkinDiscountData(callBack)
    end
  end, nil, nil, true, true)
end

function ShopService:ReqSkinDiscountData(callBack)
  local url = g_http_root .. "miniw/mall?"
  local reqParams = {
    act = "get_discount_skins"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, function(ret)
    print("ReqSkinDiscountData ret = ", ret)
    if ret and ret.ret == 0 and ret.data then
      GetInst("SkinDiscountManager"):SetSkinDiscountData(ret.data)
      if callBack then
        callBack()
      end
    end
  end, nil, nil, true, true)
end
