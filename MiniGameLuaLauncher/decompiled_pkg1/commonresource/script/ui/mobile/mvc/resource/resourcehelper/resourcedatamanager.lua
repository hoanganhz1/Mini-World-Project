local ResourceDataManager = Class("ResourceDataManager")
local instance

function ResourceDataManager:GetInst()
  if instance == nil then
    instance = ClassList.ResourceDataManager.instance()
  end
  return instance
end

function ResourceDataManager:Init()
  self.data = {}
  self.define = {}
  self.define.itemState = {
    inReview = 0,
    onSale = 1,
    hide = 2,
    searchOnly = 3,
    reviewFailed = 4,
    realNameHide = 7
  }
  self.define.selectCostType = {
    free = 0,
    miniBean = 1,
    miniCoin = 2,
    miniPoint = 3,
    cfg = {
      [0] = {
        text = GetS(362),
        clientString = "free",
        key = "free"
      },
      [1] = {
        text = GetS(372),
        icon = "icon_bean",
        clientString = "miniBean",
        key = "miniBean"
      },
      [2] = {
        text = GetS(74),
        icon = "icon_coin",
        clientString = "miniCoin",
        key = "miniCoin"
      },
      [3] = {
        text = GetS(23042),
        icon = "icon10009",
        clientString = "miniPoint",
        key = "miniPoint"
      }
    }
  }
  self.define.creatorDef = {
    [1] = {
      goods_miniBean = {min = 5, max = 99},
      goods_miniCoin = {min = 5, max = 199},
      goods_miniPoint = {min = 5, max = 9999}
    },
    [2] = {
      goods_miniBean = {min = 5, max = 199},
      goods_miniCoin = {min = 5, max = 299},
      goods_miniPoint = {min = 5, max = 19999}
    },
    [3] = {
      goods_miniBean = {min = 5, max = 499},
      goods_miniCoin = {min = 5, max = 399},
      goods_miniPoint = {min = 5, max = 29999}
    },
    [4] = {
      goods_miniBean = {min = 5, max = 999},
      goods_miniCoin = {min = 5, max = 499},
      goods_miniPoint = {min = 5, max = 39999}
    },
    [5] = {
      goods_miniBean = {min = 5, max = 2999},
      goods_miniCoin = {min = 5, max = 699},
      goods_miniPoint = {min = 5, max = 49999}
    },
    [6] = {
      goods_miniBean = {min = 5, max = 5999},
      goods_miniCoin = {min = 5, max = 999},
      goods_miniPoint = {min = 5, max = 59999}
    },
    [7] = {
      goods_miniBean = {min = 5, max = 9999},
      goods_miniCoin = {min = 5, max = 1999},
      goods_miniPoint = {min = 5, max = 69999}
    }
  }
  self.define.publicResTotalSlot = 2000
  self.define.pluginPackageTotalSlot = 2000
  self.define.uiPackageTotalSlot = 2000
  self.define.publicAnimationResFileLimit = 200
  self.define.publicAnimationResUploadSizeLimit = 524288000
  self.define.publicAnimationResUploadCountLimit = 50
  self.define.UPLOAD_FILEDIR_NOTEXIST = 1
  self.define.UPLOAD_PULL_CDNADDR_ERROR = 2
  self.define.UPLOAD_COMPRESSFILE_FALLED = 3
  self.define.UPLOAD_SERVERSPACE_NOTENOUGH = 4
  self.define.UPLOAD_MD5CHECK_FAILED = 5
  self.define.UPLOAD_NETPROCCESS_FAILED = 6
  self.define.UPLOAD_ADDAUTHOR_FAILED = 7
  self.define.CANCEL_UPLOAD_FAILED = 8
  self.define.PULL_BAN_RES_FAILED = 9
  self.define.DOWNLOAD_NETWORK_NOTOK = 10
  self.define.zip_passwd_part1 = "minir_"
  self.data.isFromLobby = ResourceCenterOpenFrom.FromMap
  self.data.selectMap = nil
  self.data.importSelectOwid = nil
  self.data.CustomAudioInfoReq = false
  self.data.customAudioUploadQueue = {}
  self.data.customAudioDownloadQueue = {}
  self.data.customAudioDownloading = false
  self.data.customAudioUploading = false
  self.data.customAudioStateList = {}
  self.data.customPicUploadQueue = {}
  self.data.customPicDownloadQueue = {}
  self.data.customPicDownloadingCount = 0
  self.data.customPicMaxDown = 3
  self.data.customPicUploading = false
  self.data.customPicDownError = {}
  self.data.downCount = 0
  self.data.customPicReadError = {}
  self.data.customPicMiniMapError = {}
  self.data.commonDownloadQueue = {}
  self.isInMap = false
end

function ResourceDataManager:SetCustomPicMaxDown(n)
  self.data.customPicMaxDown = n
end

function ResourceDataManager:InitData()
  self:LoadLocalCommonResource()
  self:LoadLocalMapResource()
end

function ResourceDataManager:LoadLocalCommonResource()
  return self:LoadLocalResource(RES_MODEL_CLASS)
end

function ResourceDataManager:LoadLocalMapResource()
  return self:LoadLocalResource(MAP_MODEL_CLASS)
end

function ResourceDataManager:LoadLocalResource(resType)
  local resources = {}
  local num = ResourceCenter:getResClassNum(resType)
  for i = 1, num do
    local classInfo = ResourceCenter:getClassInfo(resType, i - 1)
    if classInfo then
      local t = GetOneClassAllModel(resType, classInfo, {
        [BLOCK_MODEL] = true,
        [WEAPON_MODEL] = true,
        [GUN_MODEL] = true,
        [PROJECTILE_MODEL] = true,
        [BOW_MODEL] = true,
        [ACTOR_MODEL] = true,
        fcm = true
      })
      table.insert(resources, {
        classname = classInfo.classname,
        info = t
      })
    end
  end
  return resources
end

function ResourceDataManager:CreateCustomResImage(resId, imageName)
  local type = RES_MODEL_CLASS
  local subType = CUSTOM_MODEL_TYPE
  return ResourceCenter:createResourceImage(type, resId, imageName, subType)
end

function ResourceDataManager:GetPlayerSaleItems()
  return {}
end

function ResourceDataManager:SetSelectResIcon(uiIcon, resId)
  GetInst("UIManager"):GetCtrl("ResourceCenter"):SetResDetailsInfo(uiIcon, resId)
end

function ResourceDataManager:SetPublishedStatus(resIds)
  local modelIds = {}
  for _, value in ipairs(resIds) do
    if type(value) == "table" then
      if value.type == CUSTOM_MODEL_TYPE then
        table.insert(modelIds, value.id)
      elseif value.type == PLUGIN_PACKAGE_TYPE then
        GetInst("ResourceService"):UpdatePluginPackagePublishedStatus(value)
      end
    else
      table.insert(modelIds, value)
    end
  end
  if 0 < #modelIds then
    GetInst("UIManager"):GetCtrl("ResourceCenter"):SetPublishedStatus(modelIds)
  end
end

function ResourceDataManager:SetDeletedPublishedResStatus(resIds)
  for _, value in ipairs(resIds) do
    if type(value) == "table" then
      if value.type == CUSTOM_MODEL_TYPE then
        self:SetResourceStatusEx(value.id, UPLOADED_STATUS)
      elseif value.type == PLUGIN_PACKAGE_TYPE then
        GetInst("ResourceService"):ResetPluginPackagePublishedStatus(value)
      end
    else
      self:SetResourceStatusEx(value, UPLOADED_STATUS)
    end
  end
end

function ResourceDataManager:DownloadResProgressCallBack(skuid, resid, progress)
  GetInst("ResourceService"):NotifySkuDownLoadProgress(skuid, resid, progress)
end

function ResourceDataManager:DownloadResCompleteCallBack(skuid, resid, issuccess)
  GetInst("ResourceService"):NotifySkuDownLoadRet(skuid, resid, issuccess)
end

function ResourceDataManager:GetResSize(resId)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):GetUploadedResSize(resId)
end

function ResourceDataManager:CalculateItemSize(itemInfo)
  local size = 0
  if itemInfo.list_detail then
    for i = 1, #itemInfo.list_detail do
      local aResSize = itemInfo.list_detail[i].size
      size = size + aResSize
    end
  else
    local resourceIds = utils.split(itemInfo.src_list, ",")
    for i = 1, #resourceIds do
      local aResSize = self:GetResSize(resourceIds[i])
      size = size + aResSize
    end
  end
  size = string.format("%.2f", size / 1024) .. "KB"
  return size
end

function ResourceDataManager:ItemOwnerIsSelf(itemInfo)
  local isSelf = false
  local selfUin = AccountManager:getUin()
  if selfUin == itemInfo.uin then
    isSelf = true
  end
  return isSelf
end

function ResourceDataManager:CheckResLocalStatus(resIds)
  local result_tab = {}
  for key, value in pairs(resIds) do
    if "string" == type(value) then
      local ret = ResourceCenter:checkExistResByResId(PUBLIC_LIB, value)
      if ret then
        result_tab[value] = 1
      end
    elseif "table" == type(value) then
      local ret = false
      if value.type == CUSTOM_MODEL_TYPE and value.id then
        ret = ResourceCenter:checkExistResByResId(PUBLIC_LIB, value.id)
      elseif value.type == PLUGIN_PACKAGE_TYPE and value.uuid then
        ret = ModMgr:getModDescByUUID(value.uuid) ~= nil
      end
      if ret then
        result_tab[value.id] = 1
      end
    end
  end
  return result_tab
end

function ResourceDataManager:GetCurDownloadProgress(itemInfo)
  local resDownloadStates = itemInfo.resDownloadStates
  local downloadedCount = 0
  local allCount = 0
  for k, v in pairs(resDownloadStates) do
    if v == SkuDownloadStatus.AlreadyDownload then
      downloadedCount = downloadedCount + 1
    end
    allCount = allCount + 1
  end
  local progress = downloadedCount / allCount
  return progress
end

function ResourceDataManager:SetResourceStatus(folderIndex, fileName, status, resType)
  ResourceCenter:setResourceStatusByFileName(PUBLIC_LIB, fileName, status, resType)
  ResourceCenter:setResourceStatusByFileName(MAP_LIB, fileName, status, resType)
end

function ResourceDataManager:SetResourceStatusEx(resId, resStatus)
  ResourceCenter:setResourceStatusByResId(PUBLIC_LIB, resId, resStatus)
  ResourceCenter:setResourceStatusByResId(MAP_LIB, resId, resStatus)
end

function ResourceDataManager:SetResourceID(folderIndex, filename, resid, res_type)
  ResourceCenter:setResourceId(PUBLIC_LIB, filename, resid, res_type)
  ResourceCenter:setResourceId(MAP_LIB, filename, resid, res_type)
end

function ResourceDataManager:SetDownLoadGoodsBanRes(ownerDownLoadBanResList)
  self.data.downloadGoodsBanResList = ownerDownLoadBanResList
end

function ResourceDataManager:GetDownLoadGoodsBanRes()
  return self.data.downloadGoodsBanResList
end

function ResourceDataManager:CanAddResIntoPublicRes(resNum)
  local remianSlotNum = 0
  local curUsedSlotNum = self:GetPublicCurSlotNum()
  if curUsedSlotNum < self.define.publicResTotalSlot then
    remianSlotNum = self.define.publicResTotalSlot - curUsedSlotNum
  end
  return resNum <= remianSlotNum
end

function ResourceDataManager:GetPublicCurSlotNum()
  local curUsedSlotNum = 0
  local foldersNum = ResourceCenter:getResClassNum(PUBLIC_LIB)
  for j = 1, foldersNum do
    local folderData = ResourceCenter:getClassInfo(RES_MODEL_CLASS, j - 1)
    local resourceNum = folderData:getModelNum()
    curUsedSlotNum = curUsedSlotNum + resourceNum
  end
  return curUsedSlotNum
end

function ResourceDataManager:GetPublicTotalSlotNum()
  return self.define.publicResTotalSlot
end

function ResourceDataManager:GetPluginPackageTotalSlotNum()
  return self.define.pluginPackageTotalSlot
end

function ResourceDataManager:GetUIPackageTotalSlotNum()
  return self.define.uiPackageTotalSlot
end

function ResourceDataManager:GetCustomAudioTotalSlotNum()
  return GetInst("ResourceService"):getCustomAudioUploadMaxLimit()
end

function ResourceDataManager:ClearAllUploadedStatusToCanStatus()
  self:ClearAllUploadedStatusToCanStatusByLibType(RES_MODEL_CLASS)
  self:ClearAllUploadedStatusToCanStatusByLibType(MAP_MODEL_CLASS)
end

function ResourceDataManager:ClearAllUploadedStatusToCanStatusByLibType(LibType)
  local foldersNum = ResourceCenter:getResClassNum(LibType)
  for j = 1, foldersNum do
    local folderData = ResourceCenter:getClassInfo(LibType, j - 1)
    local resourceNum = folderData:getModelNum()
    for k = 1, resourceNum do
      local status = folderData:getResourceLocalStatus(k - 1)
      local filename = folderData:getModelName(k - 1)
      if UPLOADED_STATUS == status or PUBLISHED_STATUS == status then
        ResourceCenter:setResourceStatusByFileName(LibType, filename, CAN_UPLOAD_STATUS, CUSTOM_MODEL_TYPE)
      end
    end
  end
end

function ResourceDataManager:ResourceCenterNetExceptionHandle(exception_code)
  if exception_code == self.define.UPLOAD_FILEDIR_NOTEXIST or exception_code == self.define.UPLOAD_PULL_CDNADDR_ERROR or exception_code == self.define.UPLOAD_COMPRESSFILE_FALLED or exception_code == self.define.UPLOAD_SERVERSPACE_NOTENOUGH or exception_code == self.define.UPLOAD_MD5CHECK_FAILED or exception_code == self.define.UPLOAD_NETPROCCESS_FAILED or exception_code == self.define.UPLOAD_ADDAUTHOR_FAILED or exception_code == self.define.CANCEL_UPLOAD_FAILED or exception_code == self.define.PULL_BAN_RES_FAILED or exception_code == self.define.DOWNLOAD_NETWORK_NOTKO then
    print("====ResourceCenterNetExceptionHandle===,exception_code:", exception_code)
    if GetInst("UIManager"):GetCtrl("ResourceCenter") then
      GetInst("UIManager"):GetCtrl("ResourceCenter"):ResourceCenterNetExceptionHandle(exception_code)
    end
  end
end

function ResourceDataManager:GetResNameAndDescByFilename(type, filename)
  local custoModel = CustomModelMgr:getCustomModel(type, filename)
  if custoModel then
    return custoModel:getModelName(), custoModel:getModelDesc()
  else
    local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(type, filename, true)
    if fullyCustomModel then
      return fullyCustomModel:getName(), fullyCustomModel:getDesc()
    else
      local actorModelData = CustomModelMgr:findCustomActorModelData(type, filename)
      if actorModelData then
        return actorModelData.modelname, ""
      else
        local importCustomModel = ImportCustomModelMgr:findImportCustomModel(type, filename)
        if importCustomModel then
          return importCustomModel:getName(), importCustomModel:getDesc()
        end
      end
    end
  end
end

function ResourceDataManager:GetAnimationLocalFileLimit()
  return self.define.publicAnimationResFileLimit
end

function ResourceDataManager:GetAnimationUploadSizeLimit()
  return self.define.publicAnimationResUploadSizeLimit
end

function ResourceDataManager:GetAnimationUploadCountLimit()
  return self.define.publicAnimationResUploadCountLimit
end

function ResourceDataManager:GetUIPackageListFromLibrary()
  local selfUin = AccountManager:getUin()
  self.data.LibUIPackageList = {}
  return self.data.LibUIPackageList
end

function ResourceDataManager:GetPluginPackageListForShopItem()
  local LibUIPackageListForShopItem = {}
  return LibUIPackageListForShopItem
end

function ResourceDataManager:GetUIPackageListFromMap()
  local selfUin = AccountManager:getUin()
  self.data.MapUIPackageList = {}
  return self.data.MapUIPackageList
end

function ResourceDataManager:GetPluginPackageListFromLibrary()
  local selfUin = AccountManager:getUin()
  self.data.LibPluginPackageList = {}
  local currentModCount = ModMgr:getAllModCount()
  for i = 1, currentModCount do
    local moddesc = ModMgr:getModDesc(i - 1)
    local canshow = moddesc.uuid ~= ModMgr:getUserDefaultModUUID() and moddesc.uuid ~= ModMgr:getMapDefaultModUUID() and moddesc.uuid ~= ModMgr:getSurvivalMapDefaultModUUID() and moddesc.modtype == 0
    if canshow then
      local flag = PluginPackageFlag.LOCAL
      if string.find(moddesc.rootDir, "data/mods/") then
        flag = PluginPackageFlag.OFFICIAL
      elseif moddesc.authorUin ~= selfUin then
        flag = PluginPackageFlag.DOWNLOAD
      else
        local info = GetInst("ResourceService"):getOnePluginPackageUploadedInfo(moddesc.uuid)
        if info then
          if info.use and 0 < tonumber(info.use) then
            flag = PluginPackageFlag.PUBLISHED
          else
            flag = PluginPackageFlag.UPLOADED
          end
        end
      end
      table.insert(self.data.LibPluginPackageList, {
        uuid = moddesc.uuid,
        filesize = moddesc.size,
        flag = flag,
        timestamp = moddesc.timeStamp or 1
      })
    end
  end
  local uploadlist = GetInst("ResourceService"):getPluginPackageUploadedList()
  for _, value in ipairs(uploadlist) do
    if value.uuid and not ModMgr:getModDescByUUID(value.uuid) then
      local flag = PluginPackageFlag.UPLOADED
      if value.use and 0 < tonumber(value.use) then
        flag = PluginPackageFlag.PUBLISHED
      end
      table.insert(self.data.LibPluginPackageList, {
        uuid = value.uuid,
        filesize = value.size,
        flag = flag,
        timestamp = tonumber(value.savetime) or 0
      })
    end
  end
  return self.data.LibPluginPackageList
end

function ResourceDataManager:GetPluginPackageListForShopItem()
  local LibPluginPackageListForShopItem = {}
  local uploadlist = GetInst("ResourceService"):getPluginPackageUploadedList()
  for _, value in ipairs(uploadlist) do
    local data = ModMgr:getModDescByUUID(value.uuid)
    if data and (not value.use or not (tonumber(value.use) > 0)) and not IsPluginPackageInBanResList(value.uuid) then
      local newData = {}
      newData.uuid = value.uuid
      setmetatable(newData, {
        __index = function(index, key)
          local uuid = newData.uuid
          local modData = ModMgr:getModDescByUUID(uuid)
          if modData then
            return modData[key]
          end
        end
      })
      newData.shopId = AccountManager:getUin() .. "_" .. value.id
      table.insert(LibPluginPackageListForShopItem, newData)
    end
  end
  return LibPluginPackageListForShopItem
end

function ResourceDataManager:GetPluginPackageListFromMap()
  local selfUin = AccountManager:getUin()
  self.data.MapPluginPackageList = {}
  local currentModCount = ModMgr:getMapModCount()
  for i = 1, currentModCount do
    local moddesc = ModMgr:getMapModDescByIndex(i - 1)
    local canshow = moddesc.uuid ~= "" and moddesc.uuid ~= ModMgr:getUserDefaultModUUID() and moddesc.uuid ~= ModMgr:getMapDefaultModUUID() and moddesc.uuid ~= ModMgr:getSurvivalMapDefaultModUUID() and moddesc.modtype == 0
    if canshow then
      local flag = PluginPackageFlag.LOCAL
      local LibModDesc = ModMgr:getModDescByUUID(moddesc.uuid)
      if LibModDesc then
        if string.find(LibModDesc.rootDir, "data/mods/") then
          flag = PluginPackageFlag.OFFICIAL
        elseif LibModDesc.authorUin ~= selfUin then
          flag = PluginPackageFlag.DOWNLOAD
        end
      end
      local info = GetInst("ResourceService"):getOnePluginPackageUploadedInfo(moddesc.uuid)
      if info then
        if info.use and 0 < tonumber(info.use) then
          flag = PluginPackageFlag.PUBLISHED
        else
          flag = PluginPackageFlag.UPLOADED
        end
      end
      table.insert(self.data.MapPluginPackageList, {
        uuid = moddesc.uuid,
        flag = flag,
        filesize = moddesc.size,
        timestamp = moddesc.timeStamp or 0
      })
    end
  end
  return self.data.MapPluginPackageList
end

function ResourceDataManager:IsSelfPluginPackageInUpdating(itemInfo)
  if itemInfo and itemInfo.uin and itemInfo.id and itemInfo.type and itemInfo.type == SkuType.plugin then
    local IsSelf = self:ItemOwnerIsSelf(itemInfo)
    local status = GetSkuStatus(itemInfo.uin .. "_" .. itemInfo.id)
    if IsSelf and status == SkuStatus.Updating then
      return true
    else
      return false
    end
  end
  return false
end

function ResourceDataManager:GetPluginPackageNeedUpdateState(itemInfo)
  if itemInfo and itemInfo.uin and itemInfo.id and itemInfo.list_detail and itemInfo.type == SkuType.plugin then
    local detailData = itemInfo.list_detail[1]
    local status = GetSkuStatus(itemInfo.uin .. "_" .. itemInfo.id)
    if status == SkuStatus.Updating then
      local IsSelf = self:ItemOwnerIsSelf(itemInfo)
      if IsSelf and itemInfo.list_detail_update then
        detailData = itemInfo.list_detail_update[1]
      end
    end
    local needUpdate = true
    if status == SkuStatus.ReviewFail or status == SkuStatus.Review or status == SkuStatus.Updating then
      needUpdate = false
    end
    if needUpdate and detailData and detailData.uuid and detailData.savetime then
      return IsLocalPluginPackageNew(detailData.uuid, detailData.savetime), IsLocalPluginPackageLatestUploaded(detailData.uuid)
    else
      return PluginPackageLocalStatus.same, false
    end
  end
  return PluginPackageLocalStatus.same, false
end

function ResourceDataManager:SetIsFromLobby(isFromLobby)
  self.data.isFromLobby = isFromLobby
end

function ResourceDataManager:GetIsFromLobby()
  return self.data.isFromLobby
end

function ResourceDataManager:SetSelectMapInfo(owid, realuin)
  self.data.selectMap = owid
  self.data.realuin = realuin
end

function ResourceDataManager:GetSelectMapInfo(owid, realuin)
  return self.data.selectMap, self.data.realuin
end

function ResourceDataManager:SetResourceCenterMapSelect(owid)
  self.data.importSelectOwid = owid
end

function ResourceDataManager:GetResourceCenterMapSelect()
  return self.data.importSelectOwid
end

function ResourceDataManager:ClearResourceCenterMapSelect()
  self.data.importSelectOwid = nil
end

function ResourceDataManager:GetCustomAudioList(includeMapResource)
  local list = GetInst("ResourceService"):getCustomAudioUploadedList()
  if includeMapResource and self.isInMap then
    local retList = {}
    for _, value in ipairs(list) do
      table.insert(retList, value)
    end
    local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
    if mapResource then
      local resList = mapResource:GetInfosByAssetType(UgcAssetType.AUDIO)
      for index, value in ipairs(resList) do
        if value then
          local info = {}
          info.uuid = value.id
          info.name = value.Name
          table.insert(retList, info)
        end
      end
    end
    return retList
  end
  return list
end

function ResourceDataManager:GetMidiList()
  return GetInst("ResourceService"):getMidiUploadedList()
end

function ResourceDataManager:EnterWorld()
  self.isInMap = true
end

function ResourceDataManager:QuitWorld()
  self.isInMap = false
end

function ResourceDataManager:GetOriginInfo(res_id)
  local list = self:GetMidiList()
  for k, v in ipairs(list) do
    if v.uuid == res_id then
      if v.ori_uin and v.ori_id then
        return v.ori_uin, v.ori_id
      else
        return AccountManager:getUin(), v.uuid
      end
    end
  end
  return nil
end

function ResourceDataManager:GetCustomAudioItemById(uuid)
  local includeMapResource = false
  if type(uuid) == "string" and string.sub(uuid, 1, 2) == "s_" then
    includeMapResource = true
  elseif type(uuid) == "number" then
    uuid = math.abs(uuid)
  else
    return nil
  end
  local list = self:GetCustomAudioList(includeMapResource)
  for k, v in ipairs(list) do
    if uuid == v.uuid then
      return v
    end
  end
  return nil
end

function ResourceDataManager:GetMidiItemById(uuid)
  local list = self:GetMidiList()
  for k, v in ipairs(list) do
    if uuid == v.uuid then
      return v
    end
  end
  return nil
end

function ResourceDataManager:findCustomAudioSrcMd5(src_md5)
  local list = self:GetCustomAudioList()
  for k, v in ipairs(list) do
    if v.srcMd5 == src_md5 then
      return k
    end
  end
  return nil
end

function ResourceDataManager:findMidiSrcMd5(src_md5)
  local list = self:GetMidiList()
  for k, v in ipairs(list) do
    if v.srcMd5 == src_md5 then
      return k
    end
  end
  return nil
end

function ResourceDataManager:IsFindSameFileInUploadQueue(src_md5)
  if self.data.customAudioUploadQueue then
    for k, v in ipairs(self.data.customAudioUploadQueue) do
      if v.srcMd5 == src_md5 then
        return true
      end
    end
  end
  return false
end

function ResourceDataManager:GetUploadQueueCount(res_type)
  local count = 0
  if self.data.customAudioUploadQueue then
    for k, v in ipairs(self.data.customAudioUploadQueue) do
      if v.res_type == res_type then
        count = count + 1
      end
    end
  end
  return count
end

function ResourceDataManager:GetCustomAudioPathById(filename)
  return self:GetDownloadDir() .. tostring(filename)
end

function ResourceDataManager:GetMidiPathById(filename)
  return self:GetDownloadDir() .. tostring(filename)
end

function ResourceDataManager:AddDownloadCustomAudioQueue(uuid, fileName, call_back, url, isMidi)
  local item = {
    uuid = uuid,
    fileName = fileName,
    call_back = call_back,
    time = 0,
    url = url,
    is_midi = isMidi
  }
  table.insert(self.data.customAudioDownloadQueue, item)
  self:StartDownloadCustomAudio()
end

function ResourceDataManager:IsInCustomAudioDownloadQueue(uuid)
  for k, v in ipairs(self.data.customAudioDownloadQueue) do
    if v.uuid == uuid then
      return true
    end
  end
  return false
end

function ResourceDataManager:StartDownloadCustomAudio()
  if self.data.customAudioDownloading then
    return
  end
  if #self.data.customAudioDownloadQueue > 0 then
    self.data.customAudioDownloading = true
    self:DownloadNextCustomAudio()
  end
end

function ResourceDataManager:IsAudioFileExist(filepath)
  if gFunc_isFileExist(filepath) then
    return true
  end
  return false
end

function ResourceDataManager:GetDownloadDir()
  return g_audio_root
end

function ResourceDataManager:CreateDownloadUserData(item)
  local userData = {}
  local savePath = self:GetDownloadDir()
  userData.savePath = savePath
  userData.fileName = item.fileName
  userData.uuid = item.uuid
  userData.url = item.url
  userData.is_midi = item.is_midi
  return userData
end

function ResourceDataManager:OnDownloadFinish(user_data, val, isRemove)
  if isRemove then
    local item = self.data.customAudioDownloadQueue[1]
    if item and user_data and user_data.uuid == item.uuid and item.call_back then
      pcall(item.call_back, user_data, val)
    end
    table.remove(self.data.customAudioDownloadQueue, 1)
  end
  self:DownloadNextCustomAudio()
end

function ResourceDataManager:DownloadNextCustomAudio()
  if #self.data.customAudioDownloadQueue == 0 then
    self.data.customAudioDownloading = false
    return
  end
  local item = self.data.customAudioDownloadQueue[1]
  if item == nil then
    self.data.customAudioDownloading = false
    return
  end
  local user_data = self:CreateDownloadUserData(item)
  local fpath = self:GetCustomAudioPathById(user_data.fileName)
  if self:IsAudioFileExist(fpath) then
    gFunc_deleteStdioFile(fpath)
  end
  GetInst("ResourceService"):DownloadCustomAudio(user_data, function(ret, val)
    local first = self.data.customAudioDownloadQueue[1]
    local isRemove = true
    if val == 0 then
      isRemove = true
    elseif val == 10 and first and ret and first.uuid == ret.uuid then
      if not first.time then
        first.time = 1
      else
        first.time = first.time + 1
      end
      if first.time < 3 then
        isRemove = false
      end
    end
    self:OnDownloadFinish(ret, val, isRemove)
  end)
end

function ResourceDataManager:AddUploadCustomAudioQueue(item)
  table.insert(self.data.customAudioUploadQueue, item)
  self:StartUploadCustomAudio()
end

function ResourceDataManager:StartUploadCustomAudio()
  if self.data.customAudioUploading then
    return
  end
  if #self.data.customAudioUploadQueue > 0 then
    self.data.customAudioUploading = true
    self:UploadNextCustomAudio()
  end
end

function ResourceDataManager:OnUploadFinishCallback(user_data, val, str, isRemove, ret_val, info)
  if isRemove then
    local up_item = self.data.customAudioUploadQueue[1]
    if up_item and user_data and up_item.uuid == user_data.uuid then
      up_item.call_back(val, str, user_data, ret_val, info)
    end
    table.remove(self.data.customAudioUploadQueue, 1)
  end
  self:UploadNextCustomAudio()
end

function ResourceDataManager:UploadNextCustomAudio()
  if #self.data.customAudioUploadQueue == 0 then
    self.data.customAudioUploading = false
    return
  end
  local item = self.data.customAudioUploadQueue[1]
  if item == nil then
    self.data.customAudioUploading = false
    return
  end
  GetInst("ResourceService"):UploadCustomAudio(item, function(val, str, user_data)
    if "progress" == str then
    elseif val == 200 then
      if type(str) == "string" and string.sub(str, 1, 3) == "ok:" then
        local token_ret = string.sub(str, string.find(str, ":") + 1)
        token_ret = string.reverse(token_ret)
        token_ret = string.sub(token_ret, 2)
        token_ret = string.reverse(token_ret)
        GetInst("ResourceService"):AddCustomAudioAfterUpload(user_data, token_ret, function(ret_val, user_data, info)
          if ret_val == 0 then
            self:OnUploadFinishCallback(user_data, val, str, true, ret_val, info)
          else
            self:OnUploadFinishCallback(user_data, val, str, true, ret_val)
          end
        end)
      else
        self:OnUploadFinishCallback(user_data, val, str, true)
      end
    else
      local isRemove = true
      local first = self.data.customAudioUploadQueue[1]
      if val == 4 and first and first.uuid == user_data.uuid then
        if not first.time then
          first.time = 1
        else
          first.time = first.time + 1
        end
        if 3 > first.time then
          isRemove = false
        end
      end
      self:OnUploadFinishCallback(user_data, val, str, isRemove)
    end
  end)
end

function ResourceDataManager:SelectUploadFile(call_back, audio_type)
  repeat
    audio_type = audio_type or 1
    do break end -- pseudo-goto
    if call_back then
      call_back(1)
    end
    return
  until true
  if audio_type ~= 2 and not GetClientInfo():isPC() then
    ShowGameTipsWithoutFilter(GetS(16162))
    if call_back then
      call_back(2)
    end
    return
  end
  local filename = "ca" .. tostring(os.time())
  
  local function callBack(originPath, path, audio_type)
    if originPath == nil or originPath == "" then
      if call_back then
        call_back(3)
      end
      return
    end
    local originName = self:GetPathName(originPath, audio_type == 2)
    if CUSTOM_MIDI_TYPE == nil then
      CUSTOM_MIDI_TYPE = 12
    end
    if CUSTOM_SOUND_TYPE == nil then
      CUSTOM_SOUND_TYPE = 10
    end
    local res_type = audio_type == 2 and CUSTOM_MIDI_TYPE or CUSTOM_SOUND_TYPE
    if CUSTOM_MIDI_TYPE == res_type then
      standReportEvent("3403", "MIDI_LIBRARY_MAIN", "UploadButton", "click")
    end
    self:AddUploadOneFile(path, originName, call_back, res_type)
  end
  
  self:ShowAudioSelectFileDlg(self:GetDownloadDir(), filename, callBack, audio_type)
end

function ResourceDataManager:ShowAudioSelectFileDlg(path, filename, callback, data)
  self.audioSelectFileCallInfo = {
    callback,
    path .. filename,
    data
  }
  local filepath = path .. filename
  local dataStart = string.sub(path, 6)
  if GetClientInfo():isPC() then
    local originPath = GetClientInfo():showAudioPicker(filepath, data)
    if self.audioSelectFileCallInfo and self.audioSelectFileCallInfo[1] then
      self.audioSelectFileCallInfo[1](originPath, filepath, data)
    end
  elseif GetClientInfo():isApple() and SdkManager and SdkManager.openDocumentPicker then
    SdkManager:openDocumentPicker(dataStart .. filename)
  elseif GetClientInfo():isAndroid() then
    self:OpenAndroidChooseFile(filename, dataStart)
  end
end

function ResourceDataManager:GetAudioFileName(item, isMidi)
  if item == nil then
    return "nil"
  end
  local filename = tostring(item.id)
  if isMidi and item.md5 and string.len(item.md5) > 0 then
    filename = item.md5
  end
  return filename
end

function saveDocumentSuccess(status, OriginFile)
  if status == 2 then
    status = 0
  elseif status == 0 then
    status = 2
  end
  GetInst("ResourceDataManager"):onSaveFileFinishCallback(status, OriginFile)
  if UGCGetInst("UGCMapResourceImport") then
    UGCGetInst("UGCMapResourceImport"):SelectAudioFileCallback(status, OriginFile)
  end
end

function SaveFileFinish(status, OriginFile)
  GetInst("ResourceDataManager"):onSaveFileFinishCallback(status, OriginFile)
  if UGCGetInst("UGCMapResourceImport") then
    UGCGetInst("UGCMapResourceImport"):SelectAudioFileCallback(status, OriginFile)
  end
end

function ResourceDataManager:onSaveFileFinishCallback(status, originPath)
  if status == 0 and self.audioSelectFileCallInfo and self.audioSelectFileCallInfo[1] then
    self.audioSelectFileCallInfo[1](originPath, self.audioSelectFileCallInfo[2], self.audioSelectFileCallInfo[3])
  end
end

function ResourceDataManager:OpenAndroidChooseFile(filename, dataAfterPath)
  if GetClientInfo():isAndroid() then
    InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("openFileSelector"):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):addString(filename):addString(dataAfterPath):build():invokeStatic()
  end
end

function ResourceDataManager:GetAudioFileName(item, isMidi)
  if item == nil then
    return "nil"
  end
  local filename = tostring(item.id)
  if isMidi and item.md5 and string.len(item.md5) > 0 then
    filename = item.md5
  end
  return filename
end

function ResourceDataManager:AddUploadOneFile(path, originName, callback, res_type)
  local function doErrorEnd(code)
    if gFunc_isStdioFileExist(path) then
      gFunc_deleteStdioFile(path)
    end
    if callback then
      callback(code)
    end
  end
  
  local size = gFunc_getStdioFileSize(path)
  if size <= 0 then
    ShowGameTipsWithoutFilter(GetS(759) .. GetS(20408))
    doErrorEnd(8)
    return
  end
  local singlesize = GetInst("ResourceService"):getCustomAudioSingleSize()
  if size > singlesize then
    ShowGameTipsWithoutFilter(GetS(16164, math.floor(singlesize / 1048576)))
    doErrorEnd(4)
    return 0
  end
  local md5 = gFunc_getBigFileMd5(path)
  if not md5 or not (10 < #md5) then
    ShowGameTipsWithoutFilter(GetS(16160))
    doErrorEnd(5)
    return
  end
  if res_type == CUSTOM_MIDI_TYPE then
    if self:findMidiSrcMd5(md5) then
      ShowGameTipsWithoutFilter(GetS(111808))
      doErrorEnd(10)
      return
    end
    if g_MidiFileInfo then
      local fileSize = gFunc_getStdioFileSize(path)
      if 2097152 < fileSize then
        ShowGameTipsWithoutFilter(GetS(120121, 2))
        doErrorEnd(11)
        return
      end
      if not g_MidiFileInfo:isMidiFile(path) then
        ShowGameTipsWithoutFilter(GetS(120104))
        doErrorEnd(11)
        return
      end
      if 0 >= g_MidiFileInfo:getTracks(path) then
        ShowGameTipsWithoutFilter(GetS(120104))
        doErrorEnd(11)
        return
      end
    end
  elseif res_type == CUSTOM_SOUND_TYPE and self:findCustomAudioSrcMd5(md5) then
    ShowGameTipsWithoutFilter(GetS(111808))
    doErrorEnd(10)
    return
  end
  if self:IsFindSameFileInUploadQueue(md5) then
    ShowGameTipsWithoutFilter(GetS(111808))
    doErrorEnd(10)
    return
  end
  if not ifNetworkStateOK() then
    ShowGameTipsWithoutFilter(GetS(16165))
    doErrorEnd(6)
    return
  end
  local maxLimit = 0
  local uploadedCount = 0
  local queueCount = self:GetUploadQueueCount(res_type)
  if res_type == CUSTOM_MIDI_TYPE then
    maxLimit = GetInst("ResourceService"):getCustomAudioUploadMaxLimit()
    uploadedCount = #GetInst("ResourceService"):getCustomAudioUploadedList()
  else
    maxLimit = GetInst("ResourceService"):getMidiUploadMaxLimit()
    uploadedCount = #GetInst("ResourceService"):getMidiUploadedList()
  end
  if GetInst("ResourceDataManager"):EnableUploadMaxLimit() and maxLimit <= uploadedCount + queueCount then
    ShowGameTipsWithoutFilter(GetS(120115))
    doErrorEnd(7)
    return
  end
  local isEncrpyt = self:IsEncrypt(path)
  if isEncrpyt then
    if res_type == CUSTOM_MIDI_TYPE then
      if not self:IsOwnFile(path, AccountManager:getUin()) then
        ShowGameTipsWithoutFilter(GetS(120116))
        return
      end
    else
      ShowGameTipsWithoutFilter(GetS(120116))
      return
    end
  end
  
  local function edit_callback()
    if not isEncrpyt and not self:EncryptAudioFile(path, res_type) then
      ShowGameTipsWithoutFilter(GetS(759))
      doErrorEnd(9)
      return
    end
    local md5_new = gFunc_getBigFileMd5(path)
    if not md5_new or not (10 < #md5_new) then
      ShowGameTipsWithoutFilter(GetS(16160))
      doErrorEnd(5)
      return
    end
    ShowGameTipsWithoutFilter(GetS(16167))
    local duration = 0
    if res_type == CUSTOM_MIDI_TYPE then
      if g_MidiFileInfo then
        duration = g_MidiFileInfo:getPlayTime(path)
      end
    elseif res_type == CUSTOM_SOUND_TYPE and FmodSoundSystemEX then
      duration = FmodSoundSystemEX:GetSingletonPtr():getSound2DDurationByPath(path)
    end
    local limittime = GetInst("ResourceService"):getCustomAudioTime()
    if limittime < math.floor(duration / 1000) then
      ShowGameTips(GetS(16407, limittime))
      return
    end
    local item = {
      filepath = path,
      filename = originName,
      md5 = md5_new,
      srcMd5 = md5,
      duration = duration,
      res_type = res_type,
      time = 0,
      call_back = function(val, str, user_data, ret_val, info)
        print("AddUploadCustomAudioQueue", val, str, user_data, ret_val, info)
        if val == 200 and ret_val == 0 then
          if gFunc_isStdioFileExist(path) and info and info.id then
            local destname = self:GetAudioFileName(info, info.type == CUSTOM_MIDI_TYPE)
            gFunc_renameStdioPath(path, self:GetDownloadDir() .. destname)
          end
          if info and type(info) == "table" then
            info.name = originName
            if info.type == CUSTOM_MIDI_TYPE then
              GetInst("ResourceService"):AddOrUpdateMidiFile(info)
              GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.update_audio_resource, {audioType = 2})
            elseif info.type == CUSTOM_SOUND_TYPE then
              GetInst("ResourceService"):AddOrUpdateCustomAudio(info)
              GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.update_audio_resource, {audioType = 1})
            end
            if IsUIFrameShown("DeveloperSoundLib") and GetInst("UIManager"):GetCtrl("DeveloperSoundLib") then
              GetInst("UIManager"):GetCtrl("DeveloperSoundLib"):SynCustomAudioList()
            end
          end
          if callback then
            callback(0)
          end
        else
          if gFunc_isStdioFileExist(path) then
            gFunc_deleteStdioFile(path)
          end
          if callback then
            callback(4)
          end
        end
      end
    }
    self:AddUploadCustomAudioQueue(item)
  end
  
  GetInst("UIManager"):Open("ResourceCenterAddPic", {
    opType = "add",
    fromPicSelector = true,
    fromVisualCodePicSelector = false,
    callback = function(name)
      if name and name ~= "" then
        originName = name
      end
      if res_type == CUSTOM_MIDI_TYPE then
        GetMusicManager():SetMusicPause(true)
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/MidiMusic"
        })
        GetInst("MiniUIManager"):OpenUI("MidiMusic", "miniui/miniworld/MIDIMusic", "MidiMusicAutoGen", {
          path = path,
          name = originName,
          callback = function(isOkBtn)
            GetMusicManager():SetMusicPause(false)
            if isOkBtn then
              edit_callback()
            elseif gFunc_isStdioFileExist(path) then
              gFunc_deleteStdioFile(path)
            end
          end
        })
      else
        edit_callback()
      end
    end,
    name = originName
  })
end

function ResourceDataManager:EncryptAudioFile(path, res_type)
  local infoTab = {
    uin = AccountManager:getUin() or 0,
    version = GetClientInfo():GetClientVersion(),
    res_type = res_type
  }
  local jsonStr = JSON:encode(infoTab)
  local data = xxtea.encrypt(jsonStr, string.len(jsonStr), "b64")
  if g_DevEncrypt then
    return g_DevEncrypt:EncryptFileA(path, path, 1, data)
  end
  return false
end

function ResourceDataManager:IsEncrypt(path)
  if g_DevEncrypt then
    return g_DevEncrypt:IsFileEncrypted(path)
  end
  return false
end

function ResourceDataManager:IsOwnFile(path, uin)
  if path == nil or uin == nil or g_DevEncrypt then
    return true
  end
  local data = g_DevEncrypt:DecryptExtraDataFromFile(path)
  if data then
    local str = xxtea.decrypt(data, string.len(data), "b64")
    if str then
      local ret, tab = pcall(JSON.decode, JSON, str)
      if ret and type(tab) == "table" then
        return tab.uin == uin
      end
    end
  end
  return true
end

function ResourceDataManager:GetPathName(path, isNoSuffix)
  local start = 1
  local isfind = false
  local ss = 0
  path = string.gsub(path, "/", "\\")
  repeat
    start = ss + 1
    isfind, ss = string.find(path, "\\", start, true)
  until not isfind
  local filename = string.sub(path, start)
  if isNoSuffix then
    local ee = 0
    local endp = ee
    repeat
      endp = ee + 1
      isfind, ee = string.find(filename, ".", endp, true)
    until not isfind
    if 2 < endp then
      filename = string.sub(filename, 1, endp - 2)
    end
  end
  return filename
end

function ResourceDataManager:DeleteCustomAudioList(uuidList, call_back)
  if type(uuidList) ~= "table" then
    if call_back then
      call_back(0)
    end
    return
  end
  local delOneByOne
  
  function delOneByOne(list, idx, cb, successNum)
    if idx > #list then
      if cb then
        cb(successNum)
      end
      return
    end
    GetInst("ResourceService"):DelCustomAudio(list[idx], function(ret)
      if ret == 0 then
        GetInst("ResourceService"):DeleteCustomAudioById(list[idx])
        if self.data.customAudioStateList[list[idx]] == false then
          self.data.customAudioStateList[list[idx]] = true
        end
        successNum = successNum + 1
      end
      delOneByOne(list, idx + 1, cb, successNum)
    end)
  end
  
  delOneByOne(uuidList, 1, call_back, 0)
end

function ResourceDataManager:DeleteMidiList(uuidList, call_back)
  if type(uuidList) ~= "table" then
    if call_back then
      call_back(0)
    end
    return
  end
  local delOneByOne
  
  function delOneByOne(list, idx, cb, successNum)
    if idx > #list then
      if cb then
        cb(successNum)
      end
      return
    end
    GetInst("ResourceService"):DelCustomAudio(list[idx], function(ret)
      if ret == 0 then
        GetInst("ResourceService"):DeleteMidiById(list[idx])
        successNum = successNum + 1
      end
      delOneByOne(list, idx + 1, cb, successNum)
    end)
  end
  
  delOneByOne(uuidList, 1, call_back, 0)
end

function ResourceDataManager:GetServerCheckResult(open_svr, open_svr_msg)
  local code = 0
  local str = GetS(20552)
  if "number" ~= type(open_svr) then
    open_svr = tonumber(open_svr)
  end
  if open_svr then
    if open_svr_msg and open_svr_msg == "" then
      open_svr_msg = nil
    end
    if 0 == open_svr then
      code = 0
      str = GetS(20552)
    elseif 10 == open_svr or 91 == open_svr then
      code = 1
      str = GetS(20553)
    elseif 92 <= open_svr then
      code = 2
      str = open_svr_msg or GetS(32041)
    else
      code = 3
      str = open_svr_msg or GetS(20554)
    end
  end
  return code, str
end

function ResourceDataManager:ReqAudioState(audioIdList)
  if audioIdList and 0 < #audioIdList then
    for k, info in ipairs(audioIdList) do
      local v = type(info) == "number" and info or info.audioid
      v = math.abs(v)
      if self.data.customAudioStateList[v] == nil and GetInst("ResourceService") then
        GetInst("ResourceService"):ReqCustomAudioById(v, function(url)
          if url and string.len(url) > 0 then
            self.data.customAudioStateList[v] = false
          else
            self.data.customAudioStateList[v] = true
          end
        end)
      end
    end
  end
end

function ResourceDataManager:IsShowMidiNewTag(id)
  local val = getkv("id_" .. tostring(id), "midi_cache")
  if val == true then
    self:SetMidiNewTag(id, nil)
    return true
  end
  return false
end

function ResourceDataManager:SetMidiNewTag(id, isNew)
  if id then
    setkv("id_" .. tostring(id), isNew, "midi_cache")
  end
end

function ResourceDataManager:ClearMidiNewTag()
  local tb = getallkv("midi_cache")
  for k, v in pairs(tb) do
    if type(k) == "string" and string.find(k, "id_", 1, true) then
      self:SetMidiNewTag(k, nil)
    end
  end
end

function ResourceDataManager:SetMidiCacheKey(key, value)
  if key then
    setkv(key, value, "midi_cache")
  end
end

function ResourceDataManager:GetMidiCacheKey(key)
  if key then
    return getkv(key, "midi_cache")
  end
  return nil
end

function ResourceDataManager:IsAudioDelete(audio_id)
  if audio_id then
    audio_id = math.abs(audio_id)
    return self.data.customAudioStateList[audio_id] == true
  end
  return false
end

function ResourceDataManager_IsAudioDelete(path)
  if GetInst("ResourceDataManager") == nil then
    return false
  end
  local name = GetInst("ResourceDataManager"):GetPathName(path)
  local audio_id = tonumber(name)
  return GetInst("ResourceDataManager"):IsAudioDelete(audio_id)
end

function ResourceDataManager:clearCustomPicNoFileName(resIds)
  local needResId = {}
  local myUin = AccountManager:getUin()
  local foldersNum = ResourceCenter:getResClassNum(PUBLIC_LIB, CUSTOM_PIC_TYPE)
  for i = 1, foldersNum do
    local folderData = ResourceCenter:getClassInfo(PUBLIC_LIB, i - 1, CUSTOM_PIC_TYPE)
    if folderData then
      local modelsNum = folderData:getModelNum()
      for j = 1, modelsNum do
        local id = folderData:getNetIdentifier(j - 1)
        if 0 == folderData:getDownloadUin(j - 1) and not resIds[id] then
          table.insert(needResId, {
            uin = folderData:getDownloadUin(j - 1),
            id = id,
            folderIndex = i - 1,
            filename = folderData:getModelName(j - 1)
          })
        end
      end
    end
  end
  for _, val in ipairs(needResId) do
    ResourceCenter:removeResource(PUBLIC_LIB, val.folderIndex, val.filename, CUSTOM_PIC_TYPE)
  end
  print("[clearCustomPicNoFileName] files:", needResId)
end

function ResourceDataManager:SelectUploadPicFile(call_back, transData)
  repeat
    do break end -- pseudo-goto
    if call_back then
      call_back(1)
    end
    return
  until true
  local pngName = "pic" .. tostring(os.time())
  local path = self:GetCustomPicDownloadDir() .. pngName
  local pngFilePath = path .. ".png"
  local gifFilePath = path .. ".gif"
  self.data.curPicPathInfo = {
    pngFilePath = pngFilePath,
    gifFilePath = gifFilePath,
    transData = transData,
    call_back = call_back,
    path = path
  }
  if SceneEditorShowUploadPicMask then
    SceneEditorShowUploadPicMask()
  end
  local ret = GetClientInfo():showImagePicker(pngFilePath, 1, false)
  if SceneEditorHideUploadPicMask then
    SceneEditorHideUploadPicMask()
  end
  if ret ~= 0 then
  else
    self.data.curPicPathInfo = nil
    if call_back then
      call_back(3)
    end
    print("[SelectUploadPicFile] = false ", ret)
    return
  end
end

function ResourceDataManager:pickPicOk(ret)
  if not self.data.curPicPathInfo then
    return
  end
  local pickerInfo = self.data.curPicPathInfo
  self.data.curPicPathInfo = nil
  local path = pickerInfo.path
  local call_back = pickerInfo.call_back
  local item = {
    filepath = path,
    call_back = call_back,
    transData = pickerInfo.transData,
    time = 0,
    resType = 1
  }
  if gFunc_isStdioFileExist(pickerInfo.gifFilePath) then
    pickerInfo.pngFilePath = pickerInfo.gifFilePath
    item.resType = 3
  end
  local size = gFunc_getStdioFileSize(pickerInfo.pngFilePath)
  item.pngFilesize = size
  item.png_md5 = gFunc_getBigFileMd5(pickerInfo.pngFilePath)
  if gFunc_isStdioFileExist(pickerInfo.pngFilePath) then
    gFunc_renameStdioPath(pickerInfo.pngFilePath, pickerInfo.path)
  else
    ShowGameTips("\233\128\137\230\139\169\230\150\135\228\187\182\229\164\177\232\180\165!")
    return
  end
  call_back(6, item, function(...)
    self:setPicNameOK(...)
  end)
end

function ResourceDataManager:setPicNameOK(picName, item)
  local function delFile(path)
    if gFunc_isStdioFileExist(path) then
      gFunc_deleteStdioFile(path)
    end
  end
  
  local call_back = item.call_back or function()
  end
  local path = item.filepath
  if picName and picName ~= "" then
    item.resname = picName
    local transData = item.transData
    local limitSize = GetInst("ResourceService"):getCustomPicUploadSingleSizeLimit()
    local limitSizeTxt = tostring(limitSize / 1048576)
    if item.pngFilesize > GetInst("ResourceService"):getCustomPicUploadSingleSizeLimit() then
      call_back(1)
      delFile(path)
      return 0
    end
    threadpool:work(function()
      local info = self:prepareEncryptFile(item)
      if info and info.width and info.height then
        local limitSize = ns_version and ns_version.Picture_Library_switch and ns_version.limit_size or 2073600
        if limitSize < info.width * info.height then
          call_back(8)
          delFile(path)
          return
        end
      end
      if not info then
        call_back(1)
        delFile(path)
        return
      end
      local size = gFunc_getStdioFileSize(path)
      item.size = size
      if not gFunc_isStdioFileExist(path) then
        call_back(7)
        return
      end
      local md5 = gFunc_getBigFileMd5(path)
      if not md5 or not (10 < #md5) then
        ShowGameTipsWithoutFilter("\232\142\183\229\143\150MD5\229\164\177\232\180\165|")
        call_back(2)
        delFile(path)
        return
      elseif GetInst("ResourceService"):checkFileIsUploaded(item.png_md5) then
        ShowGameTipsWithoutFilter(GetS(111808))
        call_back(2)
        delFile(path)
        return
      end
      for index, value in ipairs(self.data.customPicUploadQueue or {}) do
        if value.png_md5 == item.png_md5 then
          ShowGameTipsWithoutFilter(GetS(111808))
          call_back(2)
          delFile(path)
          return
        end
      end
      item.md5 = md5
      if not ifNetworkStateOK() then
        ShowGameTipsWithoutFilter(GetS(16165))
        call_back(3)
        delFile(path)
        return
      end
      if GetInst("ResourceDataManager"):EnableUploadMaxLimit() and GetInst("ResourceService"):getCustomPicUploadedSize() + size > GetInst("ResourceService"):getCustomPicUploadSizeLimit() then
        call_back(5)
        delFile(path)
        return
      end
      
      function item.uploadCallBack(uploadRetVal, str, user_data, addPicRetVal, info)
        print("AddUploadCustomPicQueue", uploadRetVal, str, user_data, addPicRetVal, info)
        if uploadRetVal == 200 and addPicRetVal == 0 then
          if info and type(info) == "table" then
            info.name = picName
            info.filename = tostring(AccountManager:getUin()) .. info.id
            info.id = tostring(AccountManager:getUin()) .. "_" .. info.id
            local targetFile = self:picDownloadPath(info.filename)
            if gFunc_isStdioFileExist(path) then
              gFunc_renameStdioPath(path, targetFile)
            end
            GetInst("ResourceService"):AddUploadedCustomPic(transData, info)
          end
          call_back(0, {transData = transData})
        else
          call_back(4)
          delFile(path)
        end
      end
      
      self:AddUploadCustomPicQueue(item)
      ShowGameTipsWithoutFilter(GetS(16167))
    end)
  else
    call_back(1)
    delFile(path)
  end
end

function ResourceDataManager:prepareEncryptFile(item)
  local infoTab = {
    uin = AccountManager:getUin(),
    author = AccountManager:getNickName(),
    name = item.resname,
    version = GetClientInfo():clientVersion()
  }
  local width, height = 0, 0
  local ret, width, height = CustomPicMgr:GetTextureWHFromCustomPicFile(item.filepath, width, height)
  if ret == true then
    infoTab.width = width
    infoTab.height = height
  else
    local width, height = threadpool:wait("GetTextureWHFromCustomPicFile_" .. item.filepath, 5)
    if width and height then
      infoTab.width = width
      infoTab.height = height
    end
  end
  local jsonFile = JSON:encode(infoTab)
  local data = xxtea.encrypt(jsonFile, string.len(jsonFile), "b64")
  g_DevEncrypt:EncryptFileA(item.filepath, item.filepath, 1, data)
  return infoTab
end

function GetTextureWHFromCustomPicFile_Callback(path, width, height)
  threadpool:notify("GetTextureWHFromCustomPicFile_" .. path, width, height)
end

function ResourceDataManager:readDecryptInfo(resId)
  local filePath = self:picDownloadPath(string.gsub(resId, "_", ""))
  if gFunc_isStdioFileExist(filePath) then
    local info = g_DevEncrypt:DecryptExtraDataFromFile(filePath)
    if info then
      local data = xxtea.decrypt(info, string.len(info), "b64")
      local jsonTab = JSON:decode(data)
      return jsonTab
    end
  end
  return {}
end

function ResourceDataManager:AddUploadCustomPicQueue(item)
  table.insert(self.data.customPicUploadQueue, item)
  if self.data.customPicUploading then
    return
  end
  if #self.data.customPicUploadQueue > 0 then
    self.data.customPicUploading = true
    self:UploadNextCustomPic()
  end
end

function ResourceDataManager:OnUploadPicFinishCallback(user_data, uploadRetVal, str, isRemove, addPicRetVal, info)
  if isRemove then
    for index, value in ipairs(self.data.customPicUploadQueue) do
      if value.filepath == user_data.filepath then
        value.uploadCallBack(uploadRetVal, str, user_data, addPicRetVal, info)
        table.remove(self.data.customPicUploadQueue, index)
        break
      end
    end
  end
  self:UploadNextCustomPic()
end

function ResourceDataManager:UploadNextCustomPic()
  if #self.data.customPicUploadQueue == 0 then
    self.data.customPicUploading = false
    return
  end
  local uploadItem = self.data.customPicUploadQueue[1]
  if uploadItem == nil then
    self.data.customPicUploading = false
    return
  end
  GetInst("ResourceService"):UploadCustomPic(uploadItem, function(uploadRetVal, str, user_data)
    user_data = user_data or uploadItem
    if "progress" == str then
    elseif uploadRetVal == 200 then
      if type(str) == "string" and string.sub(str, 1, 3) == "ok:" then
        local token_ret = string.sub(str, string.find(str, ":") + 1)
        token_ret = string.reverse(token_ret)
        token_ret = string.sub(token_ret, 2)
        token_ret = string.reverse(token_ret)
        GetInst("ResourceService"):AddCustomPicAfterUpload(user_data, token_ret, function(addPicRetVal, user_data, info)
          if addPicRetVal == 0 then
            self:OnUploadPicFinishCallback(user_data, uploadRetVal, str, true, addPicRetVal, info)
          else
            self:OnUploadPicFinishCallback(user_data, uploadRetVal, str, true, addPicRetVal)
          end
        end)
      else
        self:OnUploadPicFinishCallback(user_data, uploadRetVal, str, true)
      end
    else
      if not user_data.time then
        user_data.time = 1
      else
        user_data.time = user_data.time + 1
      end
      local isRemove = 3 <= user_data.time
      self:OnUploadPicFinishCallback(user_data, uploadRetVal, str, isRemove)
    end
  end)
end

function ResourceDataManager:clearUploadQueue()
  self.data.customPicUploadQueue = {}
end

function ResourceDataManager:clearDownQueue()
  self.data.customPicDownloadQueue = {}
end

function ResourceDataManager:AddDownloadCustomPicQueue(id, call_back, url)
  local item = {}
  local savePath = self:GetCustomPicDownloadDir()
  local filePath = self:picDownloadPath(string.gsub(id, "_", ""))
  local item = {
    id = id,
    savePath = savePath,
    tmpFile = filePath .. ".tmp",
    filePath = filePath,
    call_backs = {call_back},
    time = 0
  }
  if type(url) == "string" then
    item.url = url
  end
  table.insert(self.data.customPicDownloadQueue, item)
  if self:GetNextData() and self.data.customPicDownloadingCount < self.data.customPicMaxDown then
    self:DownloadNextCustomPic()
  end
end

function ResourceDataManager:OnDownloadPicFinish(user_data, val, isRemove)
  if isRemove then
    for index, value in ipairs(self.data.customPicDownloadQueue) do
      if user_data and value.id == user_data.id then
        for _, call_back in ipairs(user_data.call_backs) do
          call_back(user_data, val)
        end
        table.remove(self.data.customPicDownloadQueue, index)
        break
      end
    end
  else
    MiniLog("wangshuai1, OnDownloadPicFinish:" .. user_data.id)
    local item
    for index, value in ipairs(self.data.customPicDownloadQueue) do
      if user_data and value.id == user_data.id then
        item = value
        table.remove(self.data.customPicDownloadQueue, index)
        break
      end
    end
    if item then
      table.insert(self.data.customPicDownloadQueue, item)
    end
  end
  self:DownloadNextCustomPic()
end

function ResourceDataManager:GetNextData()
  for _, tmpData in ipairs(self.data.customPicDownloadQueue) do
    if not tmpData.isDowing then
      return tmpData
    end
  end
end

function ResourceDataManager:DownloadNextCustomPic()
  local user_data = self:GetNextData()
  if user_data == nil or self.data.customPicDownloadingCount >= self.data.customPicMaxDown then
    self.data.customPicDownloading = false
    return
  end
  if gFunc_isFileExist(user_data.filePath) then
    self:OnDownloadPicFinish(user_data, 0, true)
    return
  end
  user_data.isDowing = true
  self.data.customPicDownloadingCount = self.data.customPicDownloadingCount + 1
  GetInst("ResourceService"):DownloadCustomPic(user_data, function(ret, val)
    ret = ret or user_data
    self.data.customPicDownloadingCount = self.data.customPicDownloadingCount - 1
    local isRemove = false
    if val == 0 then
      MiniLog("[DownloadNextCustomPic] id:" .. ret.id)
      self.data.customPicDownError[ret.id] = nil
      isRemove = true
    else
      ret.isDowing = false
      self.data.customPicDownError[ret.id] = 1
      isRemove = true
      MiniLog("[DownloadNextCustomPic] failed:" .. ret.id .. ",url:" .. (ret.url or "nil"))
    end
    self:OnDownloadPicFinish(ret, val, isRemove)
  end)
end

function ResourceDataManager:GetCustomPicDownloadDir()
  return "data/http/custompic/"
end

function ResourceDataManager:picDownloadPath(fileName)
  return self:GetCustomPicDownloadDir() .. fileName .. ".png_"
end

function ResourceDataManager:DownCustomPicByStrId(resId, call_back)
  if not resId or resId == "" or not string.find(resId, "_") then
    return
  end
  local filePath = self:picDownloadPath(string.gsub(resId, "_", ""))
  if gFunc_isStdioFileExistFull(filePath) then
    call_back({filePath = filePath}, 0)
    return
  end
  for index, value in ipairs(self.data.customPicDownloadQueue) do
    if value.id == resId then
      table.insert(value.call_backs, call_back)
      return
    end
  end
  self:AddDownloadCustomPicQueue(resId, call_back)
end

function ResourceDataManager:DownCustomPicByStrIdAndUrl(resId, url, md5, call_back)
  if not resId or resId == "" or not string.find(resId, "_") then
    call_back({}, -1)
    return
  end
  if url == nil or url == "" then
    call_back({}, -1)
    return
  end
  local filePath = self:picDownloadPath(string.gsub(resId, "_", ""))
  if md5 and gFunc_isFileExist(filePath) and gFunc_getSmallFileMd5(filePath) == md5 then
    call_back({filePath = filePath}, 0)
    return
  end
  for index, value in ipairs(self.data.customPicDownloadQueue) do
    if value.id == resId then
      table.insert(value.call_backs, call_back)
      return
    end
  end
  self:AddDownloadCustomPicQueue(resId, call_back, url)
end

function ResourceDataManager:SetGloaderIconCustomPic(oldGloader, strPicId)
  local gloader = tolua.cast(oldGloader, "miniui.GLoader")
  if not gloader then
    return
  end
  gloader:setURL("miniui/miniworld/img_custompicture_loading_big.png")
  gloader:setCustomData(strPicId)
  if string.sub(strPicId, 1, 2) == "s_" then
    local tempLoader = tolua.cast(oldGloader, "fairygui::GLoader")
    if tempLoader then
      UgcAssetMgr:LoadTextureAsync(strPicId, tempLoader)
    end
    return
  end
  if self.data.customPicDownError[strPicId] then
    local width = gloader:getWidth()
    local height = gloader:getHeight()
    if width < 160 or height < 160 then
      gloader:setURL("miniui/miniworld/img_custompicture_deleteresource_small.png")
    else
      gloader:setURL("miniui/miniworld/img_custompicture_deleteresource_big.png")
    end
  end
  local exist = false
  local filePath = self:picDownloadPath(string.gsub(strPicId, "_", ""))
  if gFunc_isFileExist(filePath) then
    exist = true
  end
  self:DownCustomPicByStrId(strPicId, function(user_data, val)
    if tolua.isnull(gloader) then
      return
    end
    local infoTable = self:readDecryptInfo(strPicId)
    if infoTable and infoTable.width and infoTable.height and infoTable.width * infoTable.height > 2073600 then
      return
    end
    gloader = tolua.cast(gloader, "miniui.GLoader")
    if not gloader then
      return
    end
    local curUrl = gloader:getCustomData()
    if type(curUrl) ~= "string" then
      print("gloder is release!!")
      if val == 0 and not exist and GraphicsManager and GraphicsManager.refishGraphicsImage and strPicId and strPicId ~= "" then
        GraphicsManager:refishGraphicsImage("8_" .. strPicId)
      end
      return
    end
    if curUrl ~= "" and not string.find(curUrl, strPicId) then
      print("gloader changed icon:", strPicId, curUrl)
      if val == 0 and not exist and GraphicsManager and GraphicsManager.refishGraphicsImage and strPicId and strPicId ~= "" then
        GraphicsManager:refishGraphicsImage("8_" .. strPicId)
      end
      return
    end
    if val == 0 then
      local path = user_data.filePath
      if self.data.customPicReadError[path] then
        return
      end
      if self.data.customPicMiniMapError[path] == nil and (gloader:getName() == "miniIcon" or gloader:getName() == "icon_item") then
        local miniMapPath = self:GetCustomPicMinPic(path, true)
        if miniMapPath then
          gloader:setURL(miniMapPath)
          return
        end
      end
      local tex = CustomPicMgr:CreateSeqTextureFromCustomFile(path)
      if tex then
        gloader:setSequenceTexture(tex)
      else
        self.data.customPicReadError[path] = 1
      end
    else
      local width = gloader:getWidth()
      local height = gloader:getHeight()
      if width < 160 or height < 160 then
        gloader:setURL("miniui/miniworld/img_custompicture_deleteresource_small.png")
      else
        gloader:setURL("miniui/miniworld/img_custompicture_deleteresource_big.png")
      end
    end
  end)
end

function ResourceDataManager:SetIconCustomPic(icon, strPicId, proportion, maxSize, expansion, userMin)
  self:DownCustomPicByStrId(strPicId, function(user_data, val)
    if val == 0 then
      local path = user_data.filePath
      if self.data.customPicReadError[path] then
        return
      end
      local infoTable = self:readDecryptInfo(strPicId)
      if infoTable and infoTable.width and infoTable.height and infoTable.width * infoTable.height > 2073600 then
        return
      end
      if self.data.customPicMiniMapError[path] == nil and userMin then
        local miniMapPath = self:GetCustomPicMinPic(path)
        if miniMapPath then
          icon:SetTexture(miniMapPath, true)
          return
        end
      end
      local tex = CustomPicMgr:CreateSeqTextureFromCustomFile(path)
      if tex then
        icon:SetSequenceTexture(tex)
        if proportion and maxSize and maxSize.width and maxSize.height then
          icon:SetAutoAdaptive(maxSize.width, maxSize.height, expansion, 10)
        end
      else
        self.data.customPicReadError[path] = 1
      end
    end
  end)
end

function ResourceDataManager:GetCustomPicMinPic(path, isGloader, width, height)
  width = width or 80
  height = height or 80
  local oldFolder = self:GetCustomPicDownloadDir()
  local newFolder = oldFolder .. "mini/"
  if not gFunc_isStdioDirExist(newFolder) then
    gFunc_makeStdioDir(newFolder)
  end
  local miniMap = string.gsub(path, oldFolder, newFolder)
  miniMap = string.gsub(miniMap, ".png_", "_" .. width .. "_" .. height .. ".png_")
  local ret = CustomPicMgr:GenCustomThumbnail(path, miniMap, width, height)
  if ret == 0 and gFunc_isStdioFileExist(miniMap) then
    return miniMap
  else
    self.data.customPicMiniMapError[path] = 1
  end
  return nil
end

function ResourceDataManager:DeleteCustomPicList(resClass, idlist, folderIndex, call_back)
  if type(idlist) ~= "table" then
    if call_back then
      call_back(0)
    end
    return
  end
  folderIndex = folderIndex - 1
  local successNum = 0
  local delOneByOne
  
  function delOneByOne(list, idx, cb)
    if idx > #list then
      if cb then
        cb(successNum)
      end
      return
    end
    local id = list[idx]
    if resClass == PUBLIC_LIB then
      GetInst("ResourceService"):DelCustomPic(id, function(ret)
        if ret == 0 then
          GetInst("ResourceService"):DelUploadedCustomPic(id, folderIndex, resClass)
          local filePath = self:picDownloadPath(string.gsub(id, "_", ""))
          if gFunc_isStdioFileExist(filePath) then
            gFunc_deleteStdioFile(filePath)
          end
          successNum = successNum + 1
        end
        delOneByOne(list, idx + 1, cb)
      end)
    else
      GetInst("ResourceService"):DelUploadedCustomPic(id, folderIndex, resClass)
      successNum = successNum + 1
      delOneByOne(list, idx + 1, cb)
    end
  end
  
  delOneByOne(idlist, 1, call_back)
end

function ResourceDataManager:AddCommonDownloadQueue(path, fileName, url, force, extra, call_back)
  local data = {
    fileName = fileName,
    call_back = call_back,
    url = url,
    force = force,
    path = path,
    extra = extra,
    time = 0
  }
  table.insert(self.data.commonDownloadQueue, data)
  self:StartDownloadCommonFile()
end

function ResourceDataManager:OnDownloadCommonFileFinish(user_data, val, isRemove)
  if isRemove then
    local item = self.data.commonDownloadQueue[1]
    if item and user_data and user_data.url == item.url and item.call_back then
      pcall(item.call_back, val, item)
    end
    table.remove(self.data.commonDownloadQueue, 1)
  end
  self:DownloadNextCommonFile()
end

function ResourceDataManager:IsInCommonDownloadQueue(item)
  for k, v in ipairs(self.data.commonDownloadQueue) do
    if v.url == item.url and v.fileName == item.fileName and v.path == item.path then
      return true
    end
  end
  return false
end

function ResourceDataManager:StartDownloadCommonFile()
  if self.data.commonFileDownloading then
    return
  end
  if #self.data.commonDownloadQueue > 0 then
    self.data.commonFileDownloading = true
    self:DownloadNextCommonFile()
  end
end

function ResourceDataManager:IsCommonFileExist(filepath)
  if gFunc_isFileExist(filepath) then
    return true
  end
  return false
end

function ResourceDataManager:GetCommonFilePath(item)
  return (item.path or "") + (item.fileName or "")
end

function ResourceDataManager:Url2Md5(url)
  return gFunc_getmd5(url)
end

function ResourceDataManager:DownloadNextCommonFile()
  if #self.data.commonDownloadQueue == 0 then
    self.data.commonFileDownloading = false
    return
  end
  local item = self.data.commonDownloadQueue[1]
  if item == nil then
    self.data.commonFileDownloading = false
    return
  end
  local user_data = item
  self:DownloadCommonFile(user_data, function(val, udata)
    local first = self.data.commonDownloadQueue[1]
    local isRemove = true
    if val == 0 then
      isRemove = true
    elseif val == -1 and first and udata and first.url == udata.url then
      if not first.time then
        first.time = 1
      else
        first.time = first.time + 1
      end
      if first.time < 3 then
        isRemove = false
      end
    end
    self:OnDownloadCommonFileFinish(udata, val, isRemove)
  end)
end

function ResourceDataManager:DownloadCommonFile(userData, callback, progressCallback_)
  if not userData then
    if callback then
      callback(1, userData)
    end
    return
  end
  local url = userData.url
  if url == nil or url == "" or not self:IsValidUrl(url) then
    if callback then
      callback(2, userData)
    end
    return
  end
  local savePath = tostring(userData.path)
  if not gFunc_isStdioDirExist(savePath) then
    gFunc_makeStdioDir(savePath)
  end
  local tarFile = savePath .. tostring(userData.fileName)
  if not userData.force and self:IsCommonFileExist(tarFile) then
    if callback then
      callback(0, userData)
    end
    return
  end
  local temp = tarFile .. ".tmp"
  if self:IsCommonFileExist(temp) then
    gFunc_deleteStdioFile(temp)
  end
  local md5 = gFunc_getmd5(url)
  ns_http.func.downloadFile(url, temp, md5, function(ret, val)
    if val == 0 then
      if userData and userData.fileName then
        local fpath = self:GetCommonFilePath(userData)
        gFunc_renameStdioPath(temp, fpath)
      end
      if callback then
        callback(val, userData)
      end
    elseif callback then
      callback(-1, userData)
    end
  end, userData, progressCallback_)
end

function ResourceDataManager:IsValidUrl(url, showTip)
  return true
end

function g_download_video_by_url(boardId, url)
  MiniLog("g_download_video_by_url", boardId, url)
  
  local function callback(val, item)
    repeat
      do
        local path = ""
        if item then
          path = tostring(item.path) .. tostring(item.fileName)
        end
        if boardId < 0 then
          boardId = -boardId
          local object = GameVM.GameObject:findById(boardId)
          if object then
            local comp = object:GetComponent("LocalVideoComponent")
            if comp then
              comp:OnDownloadVideoFinish(val, path)
            end
          end
        elseif TriggerObjLibMgr and item.extra then
          local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
          if boardmgr and boardmgr.onDownloadVideoFinish then
            boardmgr:onDownloadVideoFinish(item.extra.boardId or 0, val, path)
            do break end -- pseudo-goto
            print("g_download_video_by_url not in game")
          end
        end
      end
    until true
  end
  
  local md5 = gFunc_getmd5(url)
  GetInst("ResourceDataManager"):AddCommonDownloadQueue("data/http/video/", md5, url, false, {boardId = boardId}, callback)
end

function ResourceDataManager:EnableUploadMaxLimit()
  return true
end

function ResourceDataManager:HasStateRes(state)
  local midilist = self:GetMidiList()
  for k, v in ipairs(midilist) do
    if v.open_svr == state then
      return true
    end
  end
  local audiolist = self:GetCustomAudioList()
  for k, v in ipairs(audiolist) do
    if v.open_svr == state then
      return true
    end
  end
  local piclist = GetInst("ResourceService"):getCustomPicUploadedList()
  for k, v in ipairs(piclist) do
    if v.open_svr == state then
      return true
    end
  end
  return false
end
