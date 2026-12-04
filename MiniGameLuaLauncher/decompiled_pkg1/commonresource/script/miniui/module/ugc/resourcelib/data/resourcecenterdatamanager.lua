local ResourceCenterDataManager = Class("ResourceCenterDataManager")
local instance
UGC_OBJECT = 20

function ResourceCenterDataManager:GetInst()
  if instance == nil then
    instance = ClassList.ResourceCenterDataManager.instance()
  end
  return instance
end

function ResourceCenterDataManager:Init()
  self.define = {}
  self.m_data = {}
  self.m_hasLoadConfig = false
  self.define.libraryTypes = {MAP_MODEL_CLASS, RES_MODEL_CLASS}
  if not PLUGIN_PACKAGE_TYPE then
    PLUGIN_PACKAGE_TYPE = 8
  end
  self.define.resourceTypes = {
    CUSTOM_MODEL_TYPE,
    ANIMATION_TYPE,
    CUSTOM_SOUND_TYPE,
    CUSTOM_PIC_TYPE,
    CUSTOM_MIDI_TYPE
  }
  self.define.dataConfig = {
    [CUSTOM_MODEL_TYPE] = {
      sourceId = 15,
      sourceValue = 0,
      firstClassifyID = 11,
      resType = CUSTOM_MODEL_TYPE
    },
    [PLUGIN_PACKAGE_TYPE] = {
      sourceId = 14,
      sourceValue = 0,
      firstClassifyID = 10,
      resType = PLUGIN_PACKAGE_TYPE
    },
    [ANIMATION_TYPE] = {
      sourceId = 16,
      sourceValue = 0,
      firstClassifyID = 12,
      resType = ANIMATION_TYPE
    },
    [CUSTOM_UI_TYPE] = {
      sourceId = 5,
      sourceValue = 0,
      firstClassifyID = 5,
      resType = CUSTOM_UI_TYPE
    },
    [CUSTOM_PIC_TYPE] = {
      sourceId = 17,
      sourceValue = 0,
      firstClassifyID = 13,
      resType = CUSTOM_PIC_TYPE
    },
    [CUSTOM_SOUND_TYPE] = {
      sourceId = 18,
      sourceValue = 0,
      firstClassifyID = 14,
      resType = CUSTOM_SOUND_TYPE
    },
    [CUSTOM_MIDI_TYPE] = {
      sourceId = 19,
      sourceValue = 0,
      firstClassifyID = 14,
      resType = CUSTOM_MIDI_TYPE
    },
    [UGC_OBJECT] = {
      sourceId = 21,
      sourceValue = 0,
      firstClassifyID = 16,
      resType = UGC_OBJECT
    }
  }
  self.define.secondClassifyConfig = {}
  self.define.NetState = {
    failed = 1,
    sucess = 2,
    doing = 3
  }
  self.pluginPkgData = {
    InQueue = {},
    uploadQueue = {},
    downloadQueue = {},
    currentUpload = false,
    currentDownload = false
  }
end

function ResourceCenterDataManager:LoadData()
  local bforce = GetInst("ResourceDataManager"):HasStateRes(0)
  threadpool:work(function()
    GetInst("ResourceService"):reqDownloadBanRes()
    GetInst("ResourceService"):reqPullUploadedResList(bforce)
  end)
  self.m_hasLoadConfig = false
  self:LoadDataConfig()
  self:LoadCustomPicData()
  self:ReloadFoldersData()
  self:LoadCustomAudioData()
  self:LoadMidiData()
end

function ResourceCenterDataManager:ClearData()
  self:Init()
end

function ResourceCenterDataManager:ReloadData()
  self:ClearFirstClassifyData()
  self:LoadData()
  self:SortData()
end

function ResourceCenterDataManager:ToReloadFoldersData()
  self:ReloadFoldersData()
  self:SortData()
end

function ResourceCenterDataManager:ClearFirstClassifyData()
  for _, libType in ipairs(self.define.libraryTypes) do
    self.define.secondClassifyConfig[libType] = {}
    for _, resType in ipairs(self.define.resourceTypes) do
      local dConfig = self.define.dataConfig[resType]
      GetInst("ResourceLibDataManager"):ClearFirstClassifyDataBySourceId(libType + 1, dConfig.sourceId, dConfig.sourceValue)
    end
  end
end

function ResourceCenterDataManager:SortData()
  for _, libType in ipairs(self.define.libraryTypes) do
    for _, resType in ipairs(self.define.resourceTypes) do
      local dConfig = self.define.dataConfig[resType]
      local configDef = GetInst("ResourceLibDataManager"):GetDataConfigDef(libType + 1, dConfig.sourceId, dConfig.sourceValue or 0)
      if configDef then
        GetInst("ResourceLibDataManager"):sortDataByFirstClassifyID(libType + 1, configDef.Page, configDef.FirstClassifyID)
      end
    end
  end
end

function ResourceCenterDataManager:LoadSecondClassifyConfig(libType, resType)
  self.define.secondClassifyConfig[libType][resType] = {}
  local dConfig = self.define.dataConfig[resType]
  local configDef = GetInst("ResourceLibDataManager"):GetDataConfigDef(libType + 1, dConfig.sourceId, dConfig.sourceValue or 0)
  if not configDef then
    return
  end
  local config = {}
  local index = 0
  local firstClassifyID = configDef.FirstClassifyID
  local libraryId = configDef.Library
  local foldersNum = ResourceCenter:getResClassNum(libType, resType)
  local folderNameList = {}
  local hasCloudFolderInfo = false
  local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
  if mapResource and GetInst("ResourceLibDataManager"):NeedOperateNewProcess(libraryId, firstClassifyID) then
    local resFolder = mapResource:GetResFolderInfo(firstClassifyID)
    if resFolder and 0 < #resFolder:GetFolderList() then
      local sortID = 0
      local list = resFolder:GetFolderList()
      for i = 0, #list - 1 do
        sortID = index
        local secondConfig = {
          classifyID = index,
          classifyString = list[i + 1],
          sortID = sortID,
          addButton = configDef.AddButton
        }
        self.define.secondClassifyConfig[libType][resType][i] = secondConfig
        self.define.secondClassifyConfig[libType][resType][i].libraryId = libraryId
        self.define.secondClassifyConfig[libType][resType][i].page = configDef.Page
        self.define.secondClassifyConfig[libType][resType][i].firstClassifyID = firstClassifyID
        table.insert(config, secondConfig)
        table.insert(folderNameList, list[i + 1])
        index = index + 1
      end
      local numNew = #config
      if foldersNum > numNew then
        for i = numNew, foldersNum - 1 do
          local data = ResourceCenter:getClassInfo(libType, i, resType)
          local secondClassifyString = GetS(300007)
          local secondClassifyID = 0
          local sortID = 0
          if data.classname ~= "default" then
            secondClassifyString = DefMgr:filterString(data.classname, false)
            index = index + 1
            secondClassifyID = index
            sortID = index
          end
          local secondConfig = {
            classifyID = secondClassifyID,
            classifyString = secondClassifyString,
            sortID = sortID,
            addButton = configDef.AddButton
          }
          self.define.secondClassifyConfig[libType][resType][i] = secondConfig
          self.define.secondClassifyConfig[libType][resType][i].libraryId = libraryId
          self.define.secondClassifyConfig[libType][resType][i].page = configDef.Page
          self.define.secondClassifyConfig[libType][resType][i].firstClassifyID = firstClassifyID
          table.insert(config, secondConfig)
          table.insert(folderNameList, secondClassifyString)
        end
      end
      if foldersNum < numNew then
        folderNameList = {}
        for i = foldersNum + 1, numNew do
          ResourceCenter:addClass(libType, list[i], resType)
        end
      end
      hasCloudFolderInfo = true
    end
  end
  if not hasCloudFolderInfo then
    for i = 0, foldersNum - 1 do
      local data = ResourceCenter:getClassInfo(libType, i, resType)
      local secondClassifyString = GetS(300007)
      local secondClassifyID = 0
      local sortID = 0
      if data.classname ~= "default" then
        secondClassifyString = DefMgr:filterString(data.classname, false)
        index = index + 1
        secondClassifyID = index
        sortID = index
      end
      local secondConfig = {
        classifyID = secondClassifyID,
        classifyString = secondClassifyString,
        sortID = sortID,
        addButton = configDef.AddButton
      }
      self.define.secondClassifyConfig[libType][resType][i] = secondConfig
      self.define.secondClassifyConfig[libType][resType][i].libraryId = libraryId
      self.define.secondClassifyConfig[libType][resType][i].page = configDef.Page
      self.define.secondClassifyConfig[libType][resType][i].firstClassifyID = firstClassifyID
      table.insert(config, secondConfig)
      if libType == MAP_MODEL_CLASS then
        table.insert(folderNameList, secondClassifyString)
      end
    end
  end
  if mapResource and 0 < #folderNameList then
    mapResource:SetResFolderInfo(firstClassifyID, folderNameList)
    mapResource:Save()
  end
  if 0 < #config and configDef then
    table.sort(config, function(a, b)
      return a.sortID < b.sortID
    end)
    GetInst("ResourceLibDataManager"):SetSecondClassifyConfig(libraryId, configDef.Page, firstClassifyID, config)
  end
  return config
end

function ResourceCenterDataManager:AddSecondClassifyConfig(libType, resType, classifyString)
  if not (self.define.secondClassifyConfig and self.define.secondClassifyConfig[libType]) or not self.define.secondClassifyConfig[libType][resType] then
    return
  end
  local dConfig = self.define.dataConfig[resType]
  local configDef = GetInst("ResourceLibDataManager"):GetDataConfigDef(libType + 1, dConfig.sourceId, dConfig.sourceValue or 0)
  if not configDef then
    return
  end
  local firstClassifyID = configDef.FirstClassifyID
  local libraryId = configDef.Library
  local count = 0
  if self.define.secondClassifyConfig[libType][resType] then
    count = table.num_pairs(self.define.secondClassifyConfig[libType][resType])
  end
  if 0 < count then
    local index = count + 1
    local secondConfig = {
      classifyID = count,
      classifyString = classifyString,
      sortID = index,
      addButton = configDef.AddButton
    }
    self.define.secondClassifyConfig[libType][resType][count] = secondConfig
    self.define.secondClassifyConfig[libType][resType][count].libraryId = libraryId
    self.define.secondClassifyConfig[libType][resType][count].page = configDef.Page
    self.define.secondClassifyConfig[libType][resType][count].firstClassifyID = firstClassifyID
    GetInst("ResourceLibDataManager"):AddSecondClassifyConfig(libraryId, configDef.Page, firstClassifyID, secondConfig)
  else
    self:LoadSecondClassifyConfig(libType, resType)
  end
end

function ResourceCenterDataManager:LoadDataConfig()
  for _, libType in ipairs(self.define.libraryTypes) do
    if not self.define.secondClassifyConfig[libType] then
      self.define.secondClassifyConfig[libType] = {}
    end
    for _, resType in ipairs(self.define.resourceTypes) do
      self:LoadSecondClassifyConfig(libType, resType)
    end
  end
  self.m_hasLoadConfig = true
end

function ResourceCenterDataManager:GetFolderClassIndex(libraryId, pageID, firstClassifyID, secondClassifyID)
  local libType = libraryId - 1
  local resType = self:GetResTypeByFirstClassifyID(firstClassifyID)
  if self.define.secondClassifyConfig[libType][resType] then
    for i, v in ipairs(self.define.secondClassifyConfig[libType][resType]) do
      if v.libraryId == libraryId and v.page == pageID and v.firstClassifyID == firstClassifyID and v.classifyID == secondClassifyID then
        return {
          libType = libType,
          resType = resType,
          classIndex = i
        }
      end
    end
  end
  return nil
end

function ResourceCenterDataManager:GetFolderClassData(libraryId, pageID, firstClassifyID, secondClassifyID)
  if not (libraryId and pageID and firstClassifyID) or not secondClassifyID then
    return nil
  end
  local libType = libraryId - 1
  local resType = self:GetResTypeByFirstClassifyID(firstClassifyID)
  if self.define.secondClassifyConfig[libType][resType] then
    for i, v in ipairs(self.define.secondClassifyConfig[libType][resType]) do
      if v.libraryId == libraryId and v.page == pageID and v.firstClassifyID == firstClassifyID and v.classifyID == secondClassifyID then
        return ResourceCenter:getClassInfo(libType, i, resType)
      end
    end
  end
  return nil
end

function ResourceCenterDataManager:GetData()
  return self.m_data
end

function ResourceCenterDataManager:ReloadFoldersData()
  if not self.m_hasLoadConfig then
    return
  end
  self.m_data.foldersData = {}
  for _, libType in ipairs(self.define.libraryTypes) do
    if not self.m_data.foldersData[libType] then
      self.m_data.foldersData[libType] = {}
    end
    for _, resType in ipairs(self.define.resourceTypes) do
      self:LoadResDataByResType(libType, resType)
    end
  end
end

function ResourceCenterDataManager:ReloadResDataByResType(libType, resType)
  self:LoadSecondClassifyConfig(libType, resType)
  self:LoadCustomPicData()
  self:LoadResDataByResType(libType, resType)
end

function ResourceCenterDataManager:LoadResDataByResType(libType, resType)
  self.m_data.foldersData[libType][resType] = {}
  local foldersNum = ResourceCenter:getResClassNum(libType, resType)
  for i = 0, foldersNum - 1 do
    local data = ResourceCenter:getClassInfo(libType, i, resType)
    table.insert(self.m_data.foldersData[libType][resType], data)
    local resNum = data:getModelNum()
    for j = 0, resNum - 1 do
      local fileName = data:getModelName(j)
      local status = data:getResourceLocalStatus(j)
      local resId = data:getNetIdentifier(j)
      local fileType = ResourceCenterGetModelType(libType, fileName)
      local itemId = self:GetResourceItemId(fileName, resType, resId)
      local itemDef
      if 0 < itemId then
        itemDef = ItemDefCsv:get(itemId)
      end
      local itemName = ""
      local itemDesc = ""
      if itemDef then
        itemName = itemDef.Name or ""
        itemDesc = itemDef.Desc or ""
      end
      local needDownload = false
      local canUpload = false
      local canCancelUpload = false
      local canMove = false
      if resType == ANIMATION_TYPE then
        local motionData = ARMotionCapture:GetSingleMotionData(fileName)
        if motionData then
          needDownload = GetInst("UIManager"):GetCtrl("ResourceCenter"):canDownloadAnimation(fileName, libType)
          canUpload = GetInst("UIManager"):GetCtrl("ResourceCenter"):canUploadAnimation(fileName, libType)
          canCancelUpload = GetInst("UIManager"):GetCtrl("ResourceCenter"):canCancelUploadAnimation(fileName, libType)
          canMove = GetInst("UIManager"):GetCtrl("ResourceCenter"):canMoveAnimation(fileName, libType)
          if motionData.DataType == MotionDataType.SINGLE then
            for _, value in pairs(motionData.Motion) do
              itemName = DefMgr:filterString(value.Name)
            end
          elseif motionData.DataType == MotionDataType.GROUP then
          end
        end
      end
      if resType == CUSTOM_MODEL_TYPE then
        itemName, itemDesc = GetInst("ResourceDataManager"):GetResNameAndDescByFilename(libType, fileName)
      end
      if (status == UPLOADED_STATUS or status == PUBLISHED_STATUS) and (fileName == "" or not ResourceCenter:checkUploadedResLocalStatus(libType, fileName, resType)) then
        needDownload = true
      end
      local colorId = 3
      if status == DOWNLOAD_STATUS then
        colorId = 4
      end
      if itemId == 0 then
        itemId = fileName
        if itemId == "" and resId ~= "" then
          local tab = string.split(resId, "_") or {}
          itemId = #tab == 0 and "0" or tab[1] .. tab[2]
        end
      end
      local dConfig = self.define.dataConfig[resType]
      if dConfig and self.define.secondClassifyConfig[libType][resType] and self.define.secondClassifyConfig[libType][resType][i] then
        local SCConfig = self.define.secondClassifyConfig[libType][resType][i]
        local size = 0
        local nulPic = false
        if resType == CUSTOM_PIC_TYPE then
          local dataInfo = self:GetCustomPicDataByResId(resId)
          if dataInfo then
            itemName = dataInfo.name or ""
            size = dataInfo.size or 0
          else
            nulPic = true
          end
          colorId = 3
          local sizeStr = GetS(33117) .. GetInst("SceneEditorResourceUIHelp"):GetFileSizeString(size)
          local DPIStr = GetS(25754) .. "\239\188\154" .. self:GetPicDPIStr(resId, resType)
          itemDesc = sizeStr .. "\n" .. DPIStr
        elseif needDownload and itemName == "" then
          if itemName == "" then
            itemName = GetS(300049)
          end
          itemDesc = ""
        end
        if not resId or resId == "" then
          resId = fileName
        end
        local def = {
          ID = itemId,
          Name = itemName,
          Desc = itemDesc,
          Status = status,
          fileType = fileType,
          fileName = fileName,
          resType = resType,
          resId = resId,
          size = size,
          colorId = colorId,
          needDownload = needDownload,
          canUpload = canUpload,
          canCancelUpload = canCancelUpload,
          canMove = canMove
        }
        if not nulPic then
          GetInst("ResourceLibDataManager"):AddData("ResourceCenterDataManager", j, def, libType + 1, dConfig.sourceId, {
            secondClassifyId = SCConfig.classifyID
          })
        end
      end
    end
  end
end

function ResourceCenterDataManager:LoadCustomPicData()
  local listData = GetInst("ResourceService"):getCustomPicUploadedList()
  self.m_data.customPicData = listData
end

function ResourceCenterDataManager:LoadCustomAudioData()
  local dConfig = self.define.dataConfig[CUSTOM_SOUND_TYPE]
  if not dConfig then
    return
  end
  local configDef = GetInst("ResourceLibDataManager"):GetDataConfigDef(2, dConfig.sourceId, 0)
  local item_data = GetInst("ResourceDataManager"):GetCustomAudioList()
  for i = #item_data, 1, -1 do
    local colorId = 3
    local data = item_data[i]
    local playTime = self:GetAudioPlayTimeById(data.id, CUSTOM_SOUND_TYPE)
    local desc = GetS(25417) .. ": " .. playTime .. GetS(25425)
    if configDef then
      desc = GetS(15212) .. ": " .. GetS(tonumber(configDef.SecondClassifyString)) .. "\n" .. desc
    end
    local audioPath = GetInst("ResourceDataManager"):GetCustomAudioPathById(data.id)
    local isAudioFileExist = gFunc_isFileExist(audioPath)
    local needDownload = not isAudioFileExist
    local def = {
      ID = data.id,
      Name = data.name,
      Desc = desc,
      fileName = data.desc,
      resType = data.type,
      resId = data.new_res_id,
      size = data.size,
      colorId = colorId,
      needDownload = needDownload
    }
    GetInst("ResourceLibDataManager"):AddData("ResourceCenterDataManager", i, def, 2, dConfig.sourceId)
  end
end

function ResourceCenterDataManager:LoadMidiData()
  local dConfig = self.define.dataConfig[CUSTOM_MIDI_TYPE]
  if not dConfig then
    return
  end
  local configDef = GetInst("ResourceLibDataManager"):GetDataConfigDef(2, dConfig.sourceId, 0)
  local item_data = GetInst("ResourceDataManager"):GetMidiList()
  for i = #item_data, 1, -1 do
    local colorId = 3
    local data = item_data[i]
    local playTime = self:GetAudioPlayTimeById(data.id, CUSTOM_MIDI_TYPE)
    local desc = GetS(25417) .. ": " .. playTime .. GetS(25425)
    if configDef then
      desc = GetS(15212) .. ": " .. GetS(tonumber(configDef.SecondClassifyString)) .. "\n" .. desc
    end
    local midiFileName = data.id
    if data.md5 and 0 < string.len(data.md5) then
      midiFileName = data.md5
    end
    local audioPath = GetInst("ResourceDataManager"):GetMidiPathById(midiFileName)
    local isAudioFileExist = gFunc_isFileExist(audioPath)
    local needDownload = not isAudioFileExist
    local miniNumber = data.ori_uin
    miniNumber = miniNumber or CurMainPlayer:getUin()
    local def = {
      ID = data.id,
      Name = data.name,
      Desc = desc,
      fileName = data.desc,
      resType = data.type,
      resId = data.new_res_id,
      size = data.size,
      colorId = colorId,
      needDownload = needDownload,
      resourceAuthor = miniNumber
    }
    GetInst("ResourceLibDataManager"):AddData("ResourceCenterDataManager", i, def, 2, dConfig.sourceId)
  end
end

function ResourceCenterDataManager:LoadMapResData()
  local resTypeList = {
    SceneEditorResourceDef.firstClassType.model,
    SceneEditorResourceDef.firstClassType.motion,
    SceneEditorResourceDef.firstClassType.object
  }
  for _, resType in pairs(resTypeList) do
    self:LoadMapResDataByResType(resType)
  end
end

function ResourceCenterDataManager:LoadMapResDataByResType(firstClassifyID)
  if not firstClassifyID then
    return
  end
  local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
  local data = mapResource:GetInfosByResType(firstClassifyID)
  if #data == 0 then
    return
  end
  local config = self.define.dataConfig[CUSTOM_MODEL_TYPE]
  if firstClassifyID == SceneEditorResourceDef.firstClassType.motion then
    config = self.define.dataConfig[ANIMATION_TYPE]
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.pic then
    config = self.define.dataConfig[CUSTOM_PIC_TYPE]
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.music then
    config = self.define.dataConfig[CUSTOM_SOUND_TYPE]
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.object then
    config = self.define.dataConfig[UGC_OBJECT]
  end
  local needSave = false
  local tmpConfig
  local libType = MAP_MODEL_CLASS
  local count = 0
  if self.define.secondClassifyConfig and self.define.secondClassifyConfig[libType] and self.define.secondClassifyConfig[libType][config.resType] then
    count = table.num_pairs(self.define.secondClassifyConfig[libType][config.resType] or {})
  end
  for i = 1, #data do
    local mapResData = data[i]
    if 0 < count and count <= mapResData:GetFolderIdx() then
      mapResData:SetFolderIdx(0)
      needSave = true
    end
    tmpConfig = config
    mapResData.sourceId = tmpConfig.sourceId
    mapResData.sourceValue = tmpConfig.sourceValue
    GetInst("ResourceLibDataManager"):AddMapResData("ResourceCenterDataManager", mapResData)
  end
  if needSave then
    mapResource:DelaySave()
  end
end

function ResourceCenterDataManager:FindFolderIndexByType(resClass, resType, fileName)
  local index = -1
  local foldersNum = ResourceCenter:getResClassNum(resClass, resType)
  for i = 1, foldersNum do
    local folderData = ResourceCenter:getClassInfo(resClass, i - 1, resType)
    for j = 1, folderData:getModelNum() do
      if fileName == folderData:getModelName(j - 1) then
        return i - 1, j - 1
      end
    end
  end
  return index
end

function ResourceCenterDataManager:GetResourceItemId(fileName, resType, resId, folderIndex, isCopy)
  local isInBanResList = self:IsResourceInBanResList(resId)
  local id = 0
  local canOperate = true
  if AccountManager:getMultiPlayer() ~= 0 or isInBanResList then
    canOperate = false
  end
  local needLoad = false
  local libType = GetInst("ResourceLibDataManager"):GetLibrary() - 1
  if canOperate and libType == RES_MODEL_CLASS and folderIndex and isCopy and fileName ~= "" and ResourceCenter:checkUploadedResLocalStatus(RES_MODEL_CLASS, fileName, resType) and 0 > self:FindFolderIndexByType(MAP_MODEL_CLASS, resType, fileName) then
    needLoad = true
    ResourceCenter:moveResToClass(RES_MODEL_CLASS, MAP_MODEL_CLASS, folderIndex, 0, fileName, resType)
    local curCustomItemNum = CustomModelMgr:getCustomItemNum()
    local curCostomActorNum = CustomModelMgr:getCustomActorModelNum(MAP_MODEL_CLASS)
    if IsRoomOwner() then
      CustomModelMgr:checkSyncCustomModelData(curCustomItemNum, curCostomActorNum)
      ResourceCenter:syncClassInfoToClient(0)
    end
  end
  if isInBanResList then
  elseif resType == CUSTOM_MODEL_TYPE then
    local customModel
    local customItem = CustomModelMgr:getCustomItem(fileName)
    if customItem then
      if customItem.type >= FULLY_BLOCK_MODEL then
        if customItem.type == FULLY_ACTOR_MODEL then
          id = customItem.involvedid
        else
          id = customItem.itemid
        end
      elseif customItem.type <= IMPORT_MODEL_MAX and customItem.type >= IMPORT_BLOCK_MODEL then
        if customItem.type == IMPORT_ACTOR_MODEL then
          id = customItem.involvedid
        else
          id = customItem.itemid
        end
      elseif customItem.type == ACTOR_MODEL then
        local actorModelData = CustomModelMgr:findCustomActorModelData(MAP_MODEL_CLASS, fileName)
        if IsRoomClient() or actorModelData then
          id = customItem.involvedid
        end
      else
        customModel = CustomModelMgr:getCustomModel(MAP_MODEL_CLASS, fileName)
        if IsRoomClient() then
          id = customItem.itemid
        elseif customModel and 0 < customModel:getItemID() then
          id = customItem.itemid
        end
      end
    end
  end
  if needLoad then
    local param = {
      libType = MAP_MODEL_CLASS,
      resType = CUSTOM_MODEL_TYPE,
      notfresh = true
    }
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_center_data, param)
  end
  return id
end

function ResourceCenterDataManager:GetCustomPicDataByResId(resId)
  for _, v in pairs(self.m_data.customPicData) do
    if v.id == resId then
      return v
    end
  end
  return nil
end

function ResourceCenterDataManager:GetAudioPlayTimeById(audioId, audioType)
  if not audioId then
    return 0
  end
  if audioType ~= CUSTOM_SOUND_TYPE and audioType ~= CUSTOM_MIDI_TYPE then
    return 0
  end
  if audioType == CUSTOM_SOUND_TYPE then
    local audioInfo = GetInst("ResourceDataManager"):GetCustomAudioItemById(audioId)
    if not audioInfo or not audioInfo.id then
      return 0
    end
    local audioPath = GetInst("ResourceDataManager"):GetCustomAudioPathById(audioInfo.id)
    if audioPath then
      local duration = FmodSoundSystemEX:GetSingletonPtr():getSound2DDurationByPath(audioPath)
      return duration / 1000
    end
  elseif audioType == CUSTOM_MIDI_TYPE then
    local midiAudioInfo = GetInst("ResourceDataManager"):GetMidiItemById(audioId)
    if midiAudioInfo and midiAudioInfo.duration then
      return midiAudioInfo.duration / 1000
    end
  end
end

function ResourceCenterDataManager:GetPicDPIStr(resId, resType)
  if not resId or not resType then
    return ""
  end
  if resType == CUSTOM_PIC_TYPE then
    local picInfo = GetInst("ResourceDataManager"):readDecryptInfo(resId)
    if not (picInfo and picInfo.width) or not picInfo.height then
      return ""
    end
    return picInfo.width .. "x" .. picInfo.height
  end
  return ""
end

function ResourceCenterDataManager:GetResTypeByFirstClassifyID(firstClassifyID)
  for resType, v in pairs(self.define.dataConfig) do
    if v.firstClassifyID == firstClassifyID then
      return resType
    end
  end
  return -1
end

function ResourceCenterDataManager:GetCurUserStorageSpace(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return GetInst("ResourceService"):GetResUploadedSize()
  elseif resType == ANIMATION_TYPE then
    return ARMotionCapture:GetMotionFileSizeCount()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return GetInst("ResourceService"):getPluginPackageUploadedSize()
  elseif resType == CUSTOM_UI_TYPE then
    return GetInst("ResourceService"):getUIPackageUploadedSize()
  elseif resType == CUSTOM_SOUND_TYPE then
    return GetInst("ResourceService"):getCustomAudioUploadedSize()
  end
  return 0
end

function ResourceCenterDataManager:GetTotalStorageSpace(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return GetInst("ResourceService"):GetTotalStorageSpace()
  elseif resType == ANIMATION_TYPE then
    return GetInst("ResourceDataManager"):GetAnimationUploadSizeLimit()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return GetInst("ResourceService"):getPluginPackageUploadSizeLimit()
  elseif resType == CUSTOM_UI_TYPE then
    return GetInst("ResourceService"):getUIPackageUploadSizeLimit()
  elseif resType == CUSTOM_SOUND_TYPE then
    return GetInst("ResourceService"):getCustomAudioUploadSizeLimit()
  end
  return 0
end

function ResourceCenterDataManager:GetCurUploadResourceCount(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return #GetInst("ResourceService"):GetUploadedResList()
  elseif resType == ANIMATION_TYPE then
    return ARMotionCapture:GetMotionFileUploadCount()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return #GetInst("ResourceService"):getPluginPackageUploadedList()
  elseif resType == CUSTOM_UI_TYPE then
    return #GetInst("ResourceService"):getUIPackageUploadedList()
  elseif resType == CUSTOM_SOUND_TYPE then
    return #GetInst("ResourceService"):getCustomAudioUploadedList()
  end
  return 0
end

function ResourceCenterDataManager:GetUploadResourceLimitCount(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return GetInst("ResourceService"):GetUploadedResMaxLimit()
  elseif resType == ANIMATION_TYPE then
    return GetInst("ResourceDataManager"):GetAnimationUploadCountLimit()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return GetInst("ResourceService"):getPluginPackageUploadMaxLimit()
  elseif resType == CUSTOM_UI_TYPE then
    return GetInst("ResourceService"):getUIPackageUploadMaxLimit()
  elseif resType == CUSTOM_SOUND_TYPE then
    return GetInst("ResourceService"):getCustomAudioUploadMaxLimit()
  end
  return 0
end

function ResourceCenterDataManager:GetCurUseSlotNum(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return GetInst("ResourceDataManager"):GetPublicCurSlotNum()
  elseif resType == ANIMATION_TYPE then
    return ARMotionCapture:GetMotionFileCount()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return #GetInst("ResourceDataManager"):GetPluginPackageListFromLibrary()
  elseif resType == CUSTOM_UI_TYPE then
    return #GetInst("ResourceDataManager"):GetUIPackageListFromLibrary()
  elseif resType == CUSTOM_SOUND_TYPE then
    return #GetInst("ResourceDataManager"):GetCustomAudioList()
  end
  return 0
end

function ResourceCenterDataManager:GetTotalSlotNum(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return GetInst("ResourceDataManager"):GetPublicTotalSlotNum()
  elseif resType == ANIMATION_TYPE then
    return GetInst("ResourceDataManager"):GetAnimationLocalFileLimit()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return GetInst("ResourceDataManager"):GetPluginPackageTotalSlotNum()
  elseif resType == CUSTOM_UI_TYPE then
    return GetInst("ResourceDataManager"):GetUIPackageTotalSlotNum()
  elseif resType == CUSTOM_SOUND_TYPE then
    return GetInst("ResourceDataManager"):GetCustomAudioTotalSlotNum()
  end
  return 0
end

function ResourceCenterDataManager:GetUploadResourceTips(firstClassifyID)
  if firstClassifyID ~= 5 and firstClassifyID ~= 10 and firstClassifyID ~= 11 and firstClassifyID ~= 12 and firstClassifyID ~= 13 then
    return ""
  end
  local resType = self:GetResTypeByFirstClassifyID(firstClassifyID)
  if resType < 0 then
    return ""
  end
  local curUseSpace, totalSpace, curResources, totalResources, curSlot, totalSlot = self:GetCurUserStorageSpace(resType), self:GetTotalStorageSpace(resType), self:GetCurUploadResourceCount(resType), self:GetUploadResourceLimitCount(resType), self:GetCurUseSlotNum(resType), self:GetTotalSlotNum(resType)
  if resType == CUSTOM_PIC_TYPE then
    curUseSpace, totalSpace, curResources, totalResources, curSlot, totalSlot = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):PublicGetUploadTipsData()
  end
  local str_color1 = "[color=#01C210]"
  if curUseSpace >= totalSpace and GetInst("ResourceDataManager"):EnableUploadMaxLimit() then
    str_color1 = "[color=#ff0000]"
  end
  local str_color2 = "[color=#01C210]"
  if curResources >= totalResources and GetInst("ResourceDataManager"):EnableUploadMaxLimit() then
    str_color2 = "[color=#ff0000]"
  end
  local str_color = "[color=#3D4546]"
  local str1 = string.format("%s%s%s", str_color1, self:bytesToSpace(curUseSpace), "[/color]")
  local str3 = string.format("%s%s%s", str_color, self:bytesToSpace(totalSpace), "[/color]")
  local str2 = string.format("%s%d%s", str_color2, curResources, "[/color]")
  local str4 = string.format("%s%d%s", str_color, totalResources, "[/color]")
  local str_color3 = "[color=#01C210]"
  if curSlot >= totalSlot and GetInst("ResourceDataManager"):EnableUploadMaxLimit() then
    str_color3 = "[color=#ff0000]"
  end
  local str5 = string.format("%s%d%s", str_color3, curSlot, "[/color]")
  local str6 = string.format("%s%d%s", str_color, totalSlot, "[/color]")
  return str_color .. GetS(16152, str5, str6) .. GetS(16146, str1, str2, str3, str4)
end

function ResourceCenterDataManager:IsResourceInBanResList(resId)
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
  if ctrl then
    return ctrl:IsInBanResList(resId)
  end
  return false
end

function ResourceCenterDataManager:MoveResList(param)
  local resType = param.resType
  local fromLib = param.fromLib
  local toLib = param.toLib
  local toFolderIdx = param.toFolderIdx
  local resourceData = param.resourceData
  local resNum = #resourceData
  if resNum == 0 then
    return
  end
  if toLib == RES_MODEL_CLASS and fromLib == MAP_MODEL_CLASS then
    if resType == CUSTOM_MODEL_TYPE and not GetInst("ResourceDataManager"):CanAddResIntoPublicRes(resNum) then
      ShowGameTips(GetS(16153), 3)
      return
    elseif resType == ANIMATION_TYPE then
      local currentCount, totalCount = ARMotionCapture:GetMotionFileCount(), GetInst("ResourceDataManager"):GetAnimationLocalFileLimit()
      if totalCount < currentCount + resNum then
        ShowGameTips(GetS(16153), 3)
        return
      end
    end
  end
  for i, v in ipairs(resourceData) do
    if v.isMapResData then
      if fromLib == MAP_MODEL_CLASS and fromLib == toLib then
        local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
        local info = mapResource:GetResourceInfo(v.resourceID)
        info:SetFolderIdx(toFolderIdx)
      end
    else
      ResourceCenter:moveResToClass(v.fromResLib or fromLib, toLib, v.secondClassify, toFolderIdx, v.fileName, resType)
      if resType == ANIMATION_TYPE then
        self:MoveAnimationFolder(v.fromResLib or fromLib, toLib, v.fileName)
      end
    end
    v.fromResLib = nil
  end
  if resType == CUSTOM_PIC_TYPE then
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
    if ctrl then
      ctrl:RefreshForUGCResourceLibMove(toLib)
    end
  end
  local curCustomItemNum = CustomModelMgr:getCustomItemNum()
  local curCostomActorNum = CustomModelMgr:getCustomActorModelNum(MAP_MODEL_CLASS)
  CustomModelMgr:checkSyncCustomModelData(curCustomItemNum, curCostomActorNum)
  if IsRoomOwner() then
    ResourceCenter:syncClassInfoToClient(0)
  end
  return true
end

function ResourceCenterDataManager:MoveAnimationFolder(fromLib, toLib, animId)
  if fromLib == toLib then
    return
  end
  if toLib == MAP_MODEL_CLASS then
    ARMotionCapture:MoveGeneraMotionToMapMoton(animId)
  elseif toLib == RES_MODEL_CLASS then
    ARMotionCapture:MoveMapMotionToGeneraMotion(animId)
  end
  local motionData = ARMotionCapture:GetSingleMotionData(animId)
  local motionID = 0
  local motionType = 0
  if motionData then
    for _, motion in pairs(motionData.Motion) do
      if motion.FileName and motion.FileName ~= "" then
        local fromPath = ResourceCenterGetAnimationFolderByClass(fromLib) .. motion.FileName .. ".cmt"
        local targetPath = ResourceCenterGetAnimationFolderByClass(toLib) .. motion.FileName .. ".cmt"
        if gFunc_isFileExist(fromPath) and not gFunc_isFileExist(targetPath) then
          local ret = ResourceCenter:copyNeededUploadFileToTempFolder(fromPath, targetPath)
          if ResourceCenterAnimationTest then
          end
        end
        motionID = motion.MotionID
        motionType = motion.MotionType
      end
    end
    local worldType = 0
    local owid = 0
    if ClientCurGame:isInGame() then
      local desc = AccountManager:getCurWorldDesc()
      if desc then
        worldType = desc.worldtype
      end
      owid = CurWorld and CurWorld:getOWID() or 0
    end
  end
end

function ResourceCenterDataManager:DownModelAndMotions(datas)
  local transData = {}
  local resType = SceneEditorResourceDef:FirstClassToResType(GetInst("SceneEditorResourceUIHelp"):GetFirstClassify())
  local fromType = SceneEditorResourceDef:NewLibToOldLib(GetInst("ResourceLibDataManager"):GetLibrary())
  local ResourceCenterCtrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
  for _, value in pairs(datas or {}) do
    local formatData = {}
    formatData.menuType = fromType
    formatData.folderIndex = value.secondClassify
    formatData.fileIndex = value.resourceKey
    formatData.fileName = value.fileName
    formatData.resType = resType
    formatData.resStatus = value.resourceStatus
    formatData.resId = value.resId
    formatData.itemData = value
    formatData.manageType = SceneEditorResourceDef.manage.download
    if ANIMATION_TYPE == resType then
      if value.needDownload then
        table.insert(transData, formatData)
      end
    elseif value.needDownload and not ResourceCenterCtrl:IsResourceInDownloadQueue(value.resId) then
      table.insert(transData, formatData)
    end
  end
  if 0 < #transData then
    if resType == ANIMATION_TYPE then
      ResourceCenterCtrl:DownloadAnimations(transData)
    else
      ResourceCenterCtrl:DownloadCloudResources(transData)
    end
    return true
  end
end

function ResourceCenterDataManager:ModelUpdateData(param)
  if not param or not param.userData.itemData then
    return
  end
  local data = param.userData.itemData
  local fileIndex = data.resourceKey
  local fileName = data.fileName
  local resType = data.resType
  local folderIndex = data.secondClassify
  local resId = param.resId
  local library = param.userData.menuType
  local manageType = param.userData.manageType
  local foldersData = self.m_data.foldersData
  local folderData = foldersData[library] and foldersData[library][resType] and foldersData[library][resType][folderIndex + 1]
  if folderData then
    if manageType == SceneEditorResourceDef.manage.upload then
      data.resId = resId
      data.resourceStatus = folderData:getResourceLocalStatus(fileIndex)
      ShowGameTips(GetS(33208))
    elseif manageType == SceneEditorResourceDef.manage.cancelUpload then
      data.resId = resId
      data.resourceStatus = folderData:getResourceLocalStatus(fileIndex)
    elseif manageType == SceneEditorResourceDef.manage.download then
      data.needDownload = false
      data.fileName = folderData:getModelName(fileIndex)
      data.resourceName, data.resourceDesc = GetInst("ResourceDataManager"):GetResNameAndDescByFilename(library, data.fileName)
      ShowGameTips(GetS(300026))
      GetInst("ResourceLibDataManager"):UpdateResCustomModelType(data.fileName)
    end
    data.manage = SceneEditorResourceDef:GetManage(data)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.refish_single_itemview, data)
end

function ResourceCenterDataManager:AnimiationUpdateData(param)
  if not param or not param.itemData then
    return
  end
  local data = param.itemData
  local fileName = data.fileName
  local library = param.menuType
  if data then
    data.needDownload = GetInst("UIManager"):GetCtrl("ResourceCenter"):canDownloadAnimation(fileName, library)
    data.canUpload = GetInst("UIManager"):GetCtrl("ResourceCenter"):canUploadAnimation(fileName, library)
    data.canCancelUpload = GetInst("UIManager"):GetCtrl("ResourceCenter"):canCancelUploadAnimation(fileName, library)
    data.canMove = GetInst("UIManager"):GetCtrl("ResourceCenter"):canMoveAnimation(fileName, library)
    data.manage = SceneEditorResourceDef:GetManage(data)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.refish_single_itemview, data)
end

function ResourceCenterDataManager:DownPluginDatas(datas)
  local downInfo = self.pluginPkgData
  local flg = false
  for _, value in pairs(datas) do
    if value.needDownload then
      local uuid = value.resourceKey
      if uuid and downInfo.InQueue[uuid] ~= true then
        local transData = {
          uuid = uuid,
          itemData = value,
          manageType = SceneEditorResourceDef.manage.download
        }
        table.insert(downInfo.downloadQueue, transData)
        downInfo.InQueue[uuid] = true
        flg = true
      end
    end
  end
  if flg then
    self:StartDownLoadPlugPkg()
  end
end

function ResourceCenterDataManager:StartDownLoadPlugPkg()
  if self.pluginPkgData.currentDownload == false then
    self:StartOneDownloadPluginpkgTask()
  end
end

function ResourceCenterDataManager:StartOneDownloadPluginpkgTask()
  local downInfo = self.pluginPkgData
  local data = downInfo.downloadQueue[1]
  downInfo.currentDownload = true
  if data == nil then
    downInfo.currentDownload = false
    return
  end
  local message = GetInst("ResourceService"):getOnePluginPackageUploadedInfo(data.uuid)
  if message then
    GetInst("ResourceService"):reqDownLoadOnePluginPackageRes(message, data, function(error, userData, progress)
      self:DownloadPluginPkgCompleteCallBack(error, userData, progress)
    end)
    data.itemData.isDowing = true
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.down_upload_doing_refresh, data.itemData)
  else
    self:StartNextPluginPkgTask(data.uuid)
  end
end

function ResourceCenterDataManager:DownloadPluginPkgCompleteCallBack(error, data, progress)
  local state = 0
  if error == 0 then
    state = self.define.NetState.sucess
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_pluginpkg_status_update, data)
  elseif error == PluginPackageErrorCode.UPLOADING_PROGRESS then
    state = self.define.NetState.doing
  else
    state = self.define.NetState.failed
  end
  if state ~= self.define.NetState.doing then
    self:StartNextPluginPkgTask(data.uuid)
  end
end

function ResourceCenterDataManager:StartNextPluginPkgTask(id)
  local downInfo = self.pluginPkgData
  table.remove(downInfo.downloadQueue, 1)
  downInfo.InQueue[id] = false
  self:StartOneDownloadPluginpkgTask()
end

function ResourceCenterDataManager:PluginPkgUpdata(param)
  if not param or not param.itemData then
    return
  end
  local data = param.itemData
  local manageType = param.manageType
  if data then
    if manageType == SceneEditorResourceDef.manage.upload then
      data.isUploading = false
      data.resourceStatus = PluginPackageFlag.UPLOADED
    elseif manageType == SceneEditorResourceDef.manage.cancelUpload then
      data.resourceStatus = PluginPackageFlag.LOCAL
    elseif manageType == SceneEditorResourceDef.manage.download then
      data.isDowing = false
      data.needDownload = false
      data.manage = SceneEditorResourceDef:GetManage(data)
      local def = GetInst("PluginDataManager"):GetModPkgDef(param.uuid)
      if def then
        data.resourceName = def.Name
        data.resourceIcon = def.Icon
      end
    end
    data.manage = SceneEditorResourceDef:GetManage(data)
    GetInst("ResourceLibDataManager"):UpdateMapPluginPkgStatus(data)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.refish_single_itemview, data)
end

function ResourceCenterDataManager:uploadPluginPkg(datas)
  local uploadPkgData = self.pluginPkgData
  if datas and type(datas) == "table" and 0 < #datas then
    for index, value in ipairs(datas) do
      value = {
        uuid = value.resourceKey,
        itemData = value,
        state = value.resourceStatus,
        manageType = SceneEditorResourceDef.manage.upload,
        resType = PLUGIN_PACKAGE_TYPE
      }
      if value.uuid and uploadPkgData.InQueue[value.uuid] ~= true then
        table.insert(uploadPkgData.uploadQueue, value)
        uploadPkgData.InQueue[value.uuid] = true
        value.itemData.isUploading = true
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.down_upload_doing_refresh, value.itemData)
      end
    end
    self:StartUpLoadPluginPkg()
  end
end

function ResourceCenterDataManager:StartUpLoadPluginPkg()
  local uploadPkgData = self.pluginPkgData
  if uploadPkgData.currentUpload == false then
    self:StartOnePluginPkgUploadTask()
  end
end

function ResourceCenterDataManager:StartOnePluginPkgUploadTask()
  local uploadPkgData = self.pluginPkgData
  local data = uploadPkgData.uploadQueue[1]
  if data == nil then
    uploadPkgData.currentUpload = false
    return
  end
  uploadPkgData.currentUpload = true
  local modData = ModMgr:findModFromLibrary(data.uuid)
  local fileName = modData:getModDirTolua()
  GetInst("ResourceService"):ReqPreUploadCdnUrlForPluginPackage(fileName, data, function(error, userData, progress)
    self:UploadPluginPkgCompleteCallBack(error, userData, progress)
  end)
end

function ResourceCenterDataManager:UploadPluginPkgCompleteCallBack(error, transdata, progress)
  local uploadPkgData = self.pluginPkgData
  local state = 0
  local id = transdata.uuid
  if error == 0 then
    state = self.define.NetState.sucess
    ShowGameTips(GetS(33208), 3)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_pluginpkg_status_update, transdata)
  elseif error == UIPackageErrorCode.UPLOADING_PROGRESS then
    state = self.define.NetState.doing
  else
    state = self.define.NetState.failed
    ShowGameTips(GetS(16123), 3)
  end
  if state ~= self.define.NetState.doing then
    table.remove(uploadPkgData.uploadQueue, 1)
    uploadPkgData.InQueue[id] = false
    self:StartOnePluginPkgUploadTask()
  end
end

function ResourceCenterDataManager:bytesToSpace(bitSize)
  local k_n = bitSize / 1024
  local m_n = k_n / 1024
  local g_n = m_n / 1024
  if 1 <= g_n then
    return string.format("%dGB", math.ceil(g_n))
  elseif 1 <= m_n then
    return string.format("%dMB", math.ceil(m_n))
  else
    return string.format("%dKB", math.ceil(k_n))
  end
end

function ResourceCenterDataManager:clearTriggerandScript(name, id, owid, libraryId)
  if not owid or owid == 0 or libraryId == 2 then
    return
  end
  local curType1 = PluginDeveloperGetHandleType(id, 1)
  if name == "actor" or name == "block" then
    ScriptSupportCtrl:delScriptConfig(curType1, owid)
  end
  if curType1.name then
    curType1.name = curType1.name .. "local"
  end
  ScriptSupportCtrl:delScriptConfig(curType1, owid)
  local curType2 = PluginDeveloperGetHandleType(id, 2)
  if name == "actor" or name == "block" then
    ScriptSupportCtrl:delScriptConfig(curType2, owid)
  end
  if curType2.name then
    curType2.name = curType2.name .. "local"
  end
  ScriptSupportCtrl:delScriptConfig(curType2, owid)
end

function ResourceCenterDataManager:AddSelTaskBySelPlot(plotId, filestab)
  local plotDef = ModEditorMgr:getNpcPlotDefById(plotId)
  if not plotDef then
    return
  end
  local num = plotDef:getCreateTaskIDNum()
  for i = 1, num do
    local taskid = plotDef:getCreateTaskID(i - 1)
    local taskDef = ModEditorMgr:getNpcTaskDefById(taskid)
    if taskDef then
      filestab[taskDef.EnglishName] = taskid
    end
  end
  local num = plotDef:getDialogueNum()
  for i = 1, num do
    local dialoguesDef = plotDef:getDialogueDef(i - 1)
    if dialoguesDef then
      for j = 1, 4 do
        local answerDef = dialoguesDef:getAnswerDef(j - 1)
        if answerDef and answerDef.FuncType == 3 and answerDef.Val > 0 then
          local taskDef = ModEditorMgr:getNpcTaskDefById(answerDef.Val)
          if taskDef then
            filestab[taskDef.EnglishName] = answerDef.Val
          end
        end
      end
    end
  end
end

function ResourceCenterDataManager:AddSelStoreBySelActor(id, filestab)
  local num = 0
  if id < 1000 then
    local sum = DefMgr:getNpcShopDefNum()
    for i = 0, sum - 1 do
      local def = DefMgr:getNpcShopDefByIndex(i)
      if def and DefMgr:getNpcShopNpcInnerId(def.sInnerKey, def.iShopID / 100, def.iShopID / 100) == id then
        filestab[def.EnglishName] = def.iShopID
        num = num + 1
      end
    end
  else
    local keys = ModEditorMgr:getNpcShopKeys(id)
    local keylist = split(keys, "|")
    if 0 < string.len(keys) then
      for k, v in ipairs(keylist) do
        num = num + 1
      end
    else
      num = 0
    end
    for i = 1, num do
      local NpcShopDef = ModEditorMgr:getNpcShopDefById(keylist[i])
      if NpcShopDef then
        filestab[NpcShopDef.EnglishName] = NpcShopDef.iShopID
      end
    end
  end
end

function ResourceCenterDataManager:SyncPluginPkg(curlibary, syncDatas, uploadDatas)
  local curwid = WorldMgr:getWorldId()
  local serverTime = getServerTime()
  if curwid and syncDatas and 0 < #syncDatas then
    for index, value in ipairs(syncDatas) do
      if value and value.uuid then
        ModMgr:modifyModTimeStamp(value.uuid, value.rootDir, serverTime)
        ModMgr:copyModFromWroldToLibrary(value.uuid, curwid)
        local uuid = value.uuid
        local modData = ModMgr:findModFromLibrary(uuid)
        local modDesc = ModMgr:getModDescByUUID(uuid)
        if modData and modDesc then
          ModEditorMgr:requestEditMod(modDesc, modData)
          if SSMainManager then
            SSMainManager:SyncToGlobal(value.uuid)
          end
          ModEditorMgr:onleaveEditCurrentMod()
        end
      end
    end
    ShowGameTips(GetS(300025))
    self:uploadPluginPkg(uploadDatas)
    ModMgr:updateModList(true)
    if curlibary == 1 then
      GetInst("PluginDataManager"):SnycModPkgData(curlibary, syncDatas)
    end
  end
end

function ResourceCenterDataManager:DeletePlginPkg(curlibary, data)
  local successful = false
  for k, v in pairs(data) do
    local uuid = v.uuid
    local desc
    if curlibary == 1 then
      desc = ModMgr:getMapModDescByUUID(uuid)
    else
      desc = ModMgr:getModDescByUUID(uuid)
    end
    if desc then
      ModMgr:requestDeleteModByPath(desc.rootDir)
      if curlibary == 1 then
        ModMgr:deleteCurrMapModByUUID(uuid)
        desc = nil
        successful = true
      end
    end
  end
  ModMgr:updateModList(true)
  if successful and curlibary == 1 then
    MessageBox(MessageBoxType.pluginForce, GetS(33186), function()
      if ClientCurGame:isInGame() then
        EnterMainMenuInfo.ReLoadGame = {}
        EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
        HideUI2GoMainMenu()
        GetClientGameManagerPtr():gotoGame("MainMenuStage")
      end
    end)
  else
    GetInst("PluginDataManager"):RemoveModPkgData(curlibary, data)
  end
end

function ResourceCenterDataManager:SyncPlugin2Map(data)
  local srcmod = ModEditorMgr:getCurrentEditMod()
  local srcmoddesc = ModEditorMgr:getCurrentEditModDesc()
  local dstmoddesc = ModMgr:getMapModDescByUUID(ModMgr:getMapDefaultModUUID())
  local mapowid = 0
  local taskfiles = {}
  local shopfiles = {}
  local reentergame = false
  if CurWorld then
    mapowid = CurWorld:getOWID()
  end
  for k, v in pairs(data) do
    if 0 < v.copyid then
      reentergame = true
    end
    if v.type == BLOCK_MOD then
      ModEditorMgr:copyBlock(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
      if v.modelfilename and mapowid ~= 0 then
        if v.modeltype and v.modeltype == FULLY_BLOCK_MODEL then
          FullyCustomModelMgr:copyModelFileByMod(mapowid, v.modelfilename)
        elseif v.modeltype and v.modeltype == IMPORT_BLOCK_MODEL then
          ImportCustomModelMgr:copyModelFileByMod(mapowid, v.modelfilename)
        else
          CustomModelMgr:copyModelFileByMod(mapowid, v.modelfilename)
        end
      end
    elseif v.type == ACTOR_MOD then
      self:AddSelStoreBySelActor(v.ID, shopfiles)
      ModEditorMgr:copyActor(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
      if v.modelfilename and mapowid then
        if v.modeltype and v.modeltype == MONSTER_FULLY_CUSTOM_MODEL then
          FullyCustomModelMgr:copyModelFileByMod(mapowid, v.modelfilename)
        elseif v.modeltype and v.modeltype == MONSTER_IMPORT_MODEL then
          ImportCustomModelMgr:copyModelFileByMod(mapowid, v.modelfilename)
        else
          CustomModelMgr:copyModelFileByMod(mapowid, v.modelfilename, true)
        end
      end
    elseif v.type == ITEM_MOD then
      ModEditorMgr:copyItem(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
      if 0 < v.ID then
        local PhysicsActorDef = PhysicsActorCsv:get(v.ID)
        if PhysicsActorDef then
          ModEditorMgr:copyPhyMaterial(PhysicsActorDef.MaterialID, srcmoddesc, srcmod, dstmoddesc)
        end
      end
      if v.modelfilename and mapowid then
        if v.modeltype and v.modeltype == FULLY_ITEM_MODEL then
          FullyCustomModelMgr:copyModelFileByMod(mapowid, v.modelfilename)
        elseif v.modeltype and v.modeltype == IMPORT_ITEM_MODEL then
          ImportCustomModelMgr:copyModelFileByMod(mapowid, v.modelfilename)
        else
          CustomModelMgr:copyModelFileByMod(mapowid, v.modelfilename)
        end
      end
      if 0 < v.ID then
        GetInst("ModsLibEditorItemPartMgr"):CopyModelFile2Map(mapowid, v.ID)
      end
    elseif v.type == CRAFT_MOD then
      ModEditorMgr:copyCrafting(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
    elseif v.type == FURNACE_MOD then
      ModEditorMgr:copyFurnace(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
    elseif v.type == PLOT_MOD then
      self:AddSelTaskBySelPlot(v.ID, taskfiles)
      ModEditorMgr:copyPlot(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
    elseif v.type == STATUS_MOD then
      ModEditorMgr:copyStatus(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
    end
  end
  for fileName, _ in pairs(taskfiles) do
    ModEditorMgr:copyTask(fileName, srcmoddesc, srcmod, dstmoddesc)
  end
  for fileName, _ in pairs(shopfiles) do
    ModEditorMgr:copyShop(fileName, srcmoddesc, srcmod, dstmoddesc)
  end
  if 0 < #data then
    GetInst("PluginDataManager"):SnycPluginData(data)
  end
end

function ResourceCenterDataManager:DeleteSlotPlgin(data, curlibary)
  local mapowid = 0
  local taskfiles = {}
  local shopfiles = {}
  local reentergame = false
  if CurWorld then
    mapowid = CurWorld:getOWID()
  end
  for k, v in pairs(data) do
    if v.type == BLOCK_MOD then
      ModEditorMgr:delModSlotFileById(BLOCK_MOD, v.ID, mapowid)
      self:clearTriggerandScript("block", v.ID, mapowid, curlibary)
    elseif v.type == ACTOR_MOD then
      self:AddSelStoreBySelActor(v.ID, shopfiles)
      ModEditorMgr:delModSlotFileById(ACTOR_MOD, v.ID, mapowid)
      self:clearTriggerandScript("actor", v.ID, mapowid, curlibary)
    elseif v.type == ITEM_MOD then
      ModEditorMgr:delModSlotFileById(ITEM_MOD, v.ID, mapowid)
      self:clearTriggerandScript("item", v.ID, mapowid, curlibary)
    elseif v.type == CRAFT_MOD then
      ModEditorMgr:delModSlotFileById(CRAFT_MOD, v.ID)
      self:clearTriggerandScript("craft", v.ID, mapowid, curlibary)
    elseif v.type == FURNACE_MOD then
      ModEditorMgr:delModSlotFileById(FURNACE_MOD, v.ID)
      self:clearTriggerandScript("furnace", v.ID, mapowid, curlibary)
    elseif v.type == PLOT_MOD then
      self:AddSelTaskBySelPlot(v.ID, taskfiles)
      ModEditorMgr:delModSlotFileById(PLOT_MOD, v.ID, mapowid)
      self:clearTriggerandScript("plot", v.ID, mapowid, curlibary)
    else
      if v.type == STATUS_MOD then
        ModEditorMgr:delModSlotFileById(STATUS_MOD, v.ID)
        self:clearTriggerandScript("status", v.ID, mapowid, curlibary)
      else
      end
    end
    if 0 < v.copyid then
      reentergame = true
    end
    local vcactorid, rootdir = GetInst("VisualCodeUIHelper"):ConstructVCActroIdAndPath(v.key, v.type, v.ID, nil)
    GetInst("VCActorMgr"):DeleteActorAndDir(mapowid, rootdir, vcactorid)
  end
  for fileName, id in pairs(taskfiles) do
    ModEditorMgr:delModSlotFileById(TASK_MOD, id, mapowid)
  end
  for fileName, id in pairs(shopfiles) do
    ModEditorMgr:delModSlotFileById(SHOP_MOD, id, mapowid)
  end
  if curlibary == 1 then
    ModEditorMgr:onleaveEditCurrentMod()
  end
  if 0 < #data then
    GetInst("PluginDataManager"):RemovePluginData(curlibary, data)
  end
end

function ResourceCenterDataManager:GetConfigDefByResType(libType, resType)
  local dConfig = self.define.dataConfig[resType]
  if dConfig then
    local configDef = GetInst("ResourceLibDataManager"):GetDataConfigDef(libType + 1, dConfig.sourceId, dConfig.sourceValue)
    return configDef
  end
  return nil
end
