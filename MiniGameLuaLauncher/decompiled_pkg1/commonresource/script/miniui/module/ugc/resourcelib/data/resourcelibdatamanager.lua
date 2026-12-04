local ResourceLibDataManager = ClassEx("ResourceLibDataManager")
local instance

function ResourceLibDataManager:GetInst()
  if instance == nil then
    instance = ClassList.ResourceLibDataManager.instance()
  end
  return instance
end

function ResourceLibDataManager:Init()
  self.define = {}
  self.define.LibraryType = {
    MAP = 1,
    RES = 2,
    STORE = 3
  }
  self.define.EnableCreateFolderClassID = {}
  self.m_curLibrary = self.define.LibraryType.MAP
  self.m_firstClassifyConfig = {}
  self.m_secondClassifyConfig = {}
  self.m_data = {}
  self.m_newResCount = {}
  self.m_DataIndex = {}
  self.m_msgHandler = GetInst("SceneEditorMsgHandler")
  self:LoadDataConfig()
  self.m_backpackDataMgr = GetInst("BackpackDataManager")
  self.m_fuctitiousDataMgr = GetInst("FictitiousDataManager")
  self.m_pluginDataMgr = GetInst("PluginDataManager")
  self.m_resourceCenterDataMgr = GetInst("ResourceCenterDataManager")
  self.m_hasLoadResData = false
  self.m_hasReloadData = false
  self.m_sidebarData = {}
  self.m_mapResDatas = {}
  self.m_mapResTypeList = {}
  self.m_lastLibrary = nil
  self.banItems = {}
  self:LoadBlockColorCache()
end

function ResourceLibDataManager:GetLibraryTypeConfig()
  return self.define.LibraryType
end

function ResourceLibDataManager:RegisterEvent()
  self.m_msgHandler:regByEventTab(self:GetEvents())
end

function ResourceLibDataManager:GetEvents()
  local events = {
    [SceneEditorUIDef.common.close_resource_pool] = function(...)
      self:DealDataOnCloseResourcePool()
    end,
    [SceneEditorResourceDef.event.modify_folder_name] = function(eventName, param)
      self:ModifyFolderName(param)
    end,
    [SceneEditorResourceDef.event.create_folder] = function(eventName, param)
      self:CreateFolder(param)
    end,
    [SceneEditorResourceDef.event.delete_folder] = function(eventName, param)
      self:DeleteFolder(param)
    end,
    [SceneEditorResourceDef.event.single_model_status_update] = function(eventName, param)
      self.m_resourceCenterDataMgr:ModelUpdateData(param)
    end,
    [SceneEditorResourceDef.event.single_pluginpkg_status_update] = function(eventName, param)
      self.m_resourceCenterDataMgr:PluginPkgUpdata(param)
    end,
    [SceneEditorResourceDef.event.single_animation_status_update] = function(eventName, param)
      self.m_resourceCenterDataMgr:AnimiationUpdateData(param)
    end,
    [SceneEditorResourceDef.event.single_blueprint_status_update] = function(eventName, param)
      self.m_pluginDataMgr:BluePrintUpdateData(param)
    end,
    [SceneEditorResourceDef.event.update_audio_resource] = function(eventName, param)
      self:LoadAudioResource(param)
    end,
    [SceneEditorResourceDef.event.delete_resource_data] = function(eventName, param)
      self:DeleteResourceData(param)
    end,
    [SceneEditorResourceDef.event.reload_resource_data] = function(eventName, param)
      self:ReloadResourceData(param)
    end,
    [SceneEditorResourceDef.event.reload_resource_center_data] = function(eventName, param)
      self:ReloadResourceCenterData(param)
    end,
    [SceneEditorResourceDef.event.setting_ui_sort] = function(eventName, param)
      self:SortUIData(param)
    end,
    [SceneEditorResourceDef.event.setting_pluginpkg_changed] = function(eventName, param)
      self:FilterPluginPkgData(param)
    end,
    [SceneEditorResourceDef.event.setting_model_changed] = function(eventName, param)
      self:FilterModelData(param)
    end,
    [SceneEditorResourceDef.event.setting_action_changed] = function(eventName, param)
      self:FilterMotionData(param)
    end
  }
  return events
end

function ResourceLibDataManager:LoadDataConfig()
  local num = ResourcePackDefCsv:getNum()
  local res = {}
  for i = 0, num - 1 do
    local def = ResourcePackDefCsv:getByIndex(i)
    if def.Library and def.Page and def.FirstClassifyID then
      if not res[def.Library] then
        res[def.Library] = {}
      end
      if not self.m_data[def.Library] then
        self.m_data[def.Library] = {}
        self.m_DataIndex[def.Library] = {}
        self.m_firstClassifyConfig[def.Library] = {}
        self.m_secondClassifyConfig[def.Library] = {}
      end
      if not self.m_data[def.Library][def.Page] then
        self.m_data[def.Library][def.Page] = {}
        self.m_DataIndex[def.Library][def.Page] = {}
      end
      if not self.m_data[def.Library][def.Page][def.FirstClassifyID] then
        self.m_data[def.Library][def.Page][def.FirstClassifyID] = {}
        self.m_DataIndex[def.Library][def.Page][def.FirstClassifyID] = {}
      end
      if not self.m_firstClassifyConfig[def.Library][def.Page] then
        self.m_firstClassifyConfig[def.Library][def.Page] = {}
        res[def.Library][def.Page] = {}
      end
      if not res[def.Library][def.Page][def.FirstClassifyID] then
        res[def.Library][def.Page][def.FirstClassifyID] = true
        local firstConfig = {
          classifyID = def.FirstClassifyID,
          classifyString = GetS(tonumber(def.FirstClassifyString))
        }
        table.insert(self.m_firstClassifyConfig[def.Library][def.Page], firstConfig)
      end
      if not self.m_secondClassifyConfig[def.Library][def.Page] then
        self.m_secondClassifyConfig[def.Library][def.Page] = {}
      end
      if not self.m_secondClassifyConfig[def.Library][def.Page][def.FirstClassifyID] then
        self.m_secondClassifyConfig[def.Library][def.Page][def.FirstClassifyID] = {}
      end
      if 0 < def.SecondClassifyID then
        local secondConfig = {
          classifyID = def.SecondClassifyID,
          classifyString = GetS(tonumber(def.SecondClassifyString)),
          sortID = def.SecondClassifySort,
          addButton = def.AddButton
        }
        table.insert(self.m_secondClassifyConfig[def.Library][def.Page][def.FirstClassifyID], secondConfig)
      end
      if 0 < def.CustomFolder then
        self.define.EnableCreateFolderClassID[def.FirstClassifyID] = true
      end
    end
  end
  for i = 1, 2 do
    for page, config in ipairs(self.m_firstClassifyConfig[i]) do
      if self.m_firstClassifyConfig[i][page] then
        table.sort(self.m_firstClassifyConfig[i][page], function(a, b)
          local aid = a.classifyID
          local bid = b.classifyID
          aid = aid == SceneEditorResourceDef.firstClassType.object and SceneEditorResourceDef.firstClassType.play + 0.5 or aid
          bid = bid == SceneEditorResourceDef.firstClassType.object and SceneEditorResourceDef.firstClassType.play + 0.5 or bid
          return aid < bid
        end)
      end
    end
  end
  for i = 1, 2 do
    for page, config in ipairs(self.m_secondClassifyConfig[i]) do
      for firstClassifyID, v in pairs(config) do
        if self.m_secondClassifyConfig[i][page][firstClassifyID] then
          table.sort(self.m_secondClassifyConfig[i][page][firstClassifyID], function(a, b)
            if a and b and a.sortID and b.sortID then
              return a.sortID < b.sortID
            end
          end)
        end
      end
    end
  end
  self:DealVersionConfig()
end

function ResourceLibDataManager:DealVersionConfig()
  self:DealMusicLibConfig()
  self:DealCustomPicConfig()
  self:DealUILibConfig()
  self:DealObjectConfig()
end

function ResourceLibDataManager:DealMusicLibConfig()
  local library = 2
  local page = 1
  local classifyID = 14
  if not ResourceCenterIsShowSoundLib or not ResourceCenterIsShowSoundLib() then
    for i = 1, #self.m_firstClassifyConfig[library][page] do
      local config = self.m_firstClassifyConfig[library][page][i]
      if config and config.classifyID == classifyID then
        table.remove(self.m_firstClassifyConfig[library][page], i)
        break
      end
    end
    self.m_secondClassifyConfig[library][page][classifyID] = {}
  else
    if not ResourceCenterSoundLibIsOpen() and self.m_secondClassifyConfig[library][page][classifyID] then
      for i = #self.m_secondClassifyConfig[library][page][classifyID], 1, -1 do
        local config = self.m_secondClassifyConfig[library][page][classifyID][i]
        if config and config.classifyID == 101 then
          table.remove(self.m_secondClassifyConfig[library][page][classifyID], i)
        end
      end
    end
    if not ResourceCenterMidiEntryIsOpen() then
      if self.m_secondClassifyConfig[library][page][classifyID] then
        for i = #self.m_secondClassifyConfig[library][page][classifyID], 1, -1 do
          local config = self.m_secondClassifyConfig[library][page][classifyID][i]
          if config and config.classifyID == 102 then
            table.remove(self.m_secondClassifyConfig[library][page][classifyID], i)
          end
        end
      end
    elseif not ResourceCenterMidiIsOpen() and self.m_secondClassifyConfig[library][page][classifyID] then
      for i = #self.m_secondClassifyConfig[library][page][classifyID], 1, -1 do
        local config = self.m_secondClassifyConfig[library][page][classifyID][i]
        if config and config.classifyID == 102 then
          config.addButton = 0
        end
      end
    end
  end
end

function ResourceLibDataManager:DealCustomPicConfig()
  local library_map = 1
  local library_res = 2
  local page = 1
  local classifyID = 13
  if not RC_CustomPicLibIsOpen() then
    for i = 1, #self.m_firstClassifyConfig[library_map][page] do
      local config = self.m_firstClassifyConfig[library_map][page][i]
      if config and config.classifyID == classifyID then
        table.remove(self.m_firstClassifyConfig[library_map][page], i)
        break
      end
    end
    self.m_secondClassifyConfig[library_map][page][classifyID] = {}
    for i = 1, #self.m_firstClassifyConfig[library_res][page] do
      local config = self.m_firstClassifyConfig[library_res][page][i]
      if config and config.classifyID == classifyID then
        table.remove(self.m_firstClassifyConfig[library_res][page], i)
        break
      end
    end
    self.m_secondClassifyConfig[library_res][page][classifyID] = {}
  end
end

function ResourceLibDataManager:DealUILibConfig()
  local library_map = 1
  local library_res = 2
  local page = 1
  local classifyID = 5
  if not self:UILibIsOpen() then
    for i = 1, #self.m_firstClassifyConfig[library_map][page] do
      local config = self.m_firstClassifyConfig[library_map][page][i]
      if config and config.classifyID == classifyID then
        table.remove(self.m_firstClassifyConfig[library_map][page], i)
        break
      end
    end
    self.m_secondClassifyConfig[library_map][page][classifyID] = {}
    for i = 1, #self.m_firstClassifyConfig[library_res][page] do
      local config = self.m_firstClassifyConfig[library_res][page][i]
      if config and config.classifyID == classifyID then
        table.remove(self.m_firstClassifyConfig[library_res][page], i)
        break
      end
    end
    self.m_secondClassifyConfig[library_res][page][classifyID] = {}
  end
end

function ResourceLibDataManager:DealObjectConfig()
  local library_map = 1
  local page = 1
  local classifyID = 16
  if not G_CheckObjectUIShowEnable() then
    for i = 1, #self.m_firstClassifyConfig[library_map][page] do
      local config = self.m_firstClassifyConfig[library_map][page][i]
      if config and config.classifyID == classifyID then
        table.remove(self.m_firstClassifyConfig[library_map][page], i)
        break
      end
    end
    self.m_secondClassifyConfig[library_map][page][classifyID] = {}
  end
end

function ResourceLibDataManager:DealColorBlockConfig()
  local library_map = 1
  local library_res = 2
  local page = 1
  local firstClassifyID = 1
  local classifyID = 16
  local blockConfig = self.m_data[library_map][page][firstClassifyID]
  for _, v in pairs(blockConfig) do
    local oldIndex = self.m_DataIndex[library_map][page][firstClassifyID][v.resourceID]
    if v.secondClassify == classifyID and IsDyeableBlockLua(v.resourceID) then
      local defaultid = GetDefaultBlockId2(v.resourceID)
      if oldIndex and not self.m_DataIndex[library_map][page][firstClassifyID][defaultid] then
        self.m_DataIndex[library_map][page][firstClassifyID][defaultid] = oldIndex
      end
      local realColorBlockID, color = self:GetRealBlockColorID(v.resourceID)
      if realColorBlockID ~= v.resourceID then
        local itemDef = DefMgr:getBlockDef(realColorBlockID)
        if itemDef then
          v.resourceID = realColorBlockID
          v.resourceName = itemDef.Name
          v.resourceDesc = itemDef.Desc
        end
      end
      v.colorValue = color
    end
  end
end

function ResourceLibDataManager:UILibIsOpen()
  local data = ns_version.UI_edit_switch
  if data then
    local uin = AccountManager:getUin()
    local api = GetClientInfo():getApiId()
    local superUinList = data.super_uin_list
    if superUinList and type(superUinList) == "string" and superUinList ~= "" and string.find("," .. superUinList .. ",", "," .. uin .. ",") then
      return true
    end
    local uinOk = true
    local uinList = data.uin_list
    if uinList and type(uinList) == "string" and uinList ~= "" then
      uinOk = string.find("," .. uinList .. ",", "," .. uin .. ",") ~= nil
    end
    local apiOk = true
    local apiids = data.apiids_no
    if apiids and type(apiids) == "string" and apiids ~= "" then
      apiOk = string.find("," .. apiids .. ",", "," .. api .. ",") == nil
    end
    local versionOk = true
    local versionMin = data.version_min
    if versionMin and versionMin ~= "" then
      local version_min = GetClientInfo():clientVersionFromStr(versionMin)
      local version_now = GetClientInfo():clientVersion()
      versionOk = version_min <= version_now
    end
    return uinOk and apiOk and versionOk and data.open == 1
  end
  return false
end

function ResourceLibDataManager:GetPageCount()
  if self.m_data[self.m_curLibrary] then
    local count = 0
    for _, v in pairs(self.m_data[self.m_curLibrary]) do
      count = count + 1
    end
    return count
  end
  return 0
end

function ResourceLibDataManager:ChangeLibrary(library)
  if self.m_data[library] then
    self.m_curLibrary = library
    return true
  end
  return false
end

function ResourceLibDataManager:GetLibrary()
  return self.m_curLibrary
end

function ResourceLibDataManager:GetFirstClassifyConfig(page, libraryId)
  libraryId = libraryId or self.m_curLibrary
  return self.m_firstClassifyConfig[libraryId][page] or {}
end

function ResourceLibDataManager:GetFirstClassifyString(page, classifyID)
  if self.m_firstClassifyConfig[self.m_curLibrary][page] then
    for _, v in pairs(self.m_firstClassifyConfig[self.m_curLibrary][page]) do
      if v.classifyID == classifyID then
        return v.classifyString
      end
    end
  end
  return nil
end

function ResourceLibDataManager:SetSecondClassifyConfig(libraryId, page, firstClassifyID, config)
  if self.m_secondClassifyConfig[libraryId] and self.m_secondClassifyConfig[libraryId][page] and self.m_secondClassifyConfig[libraryId][page][firstClassifyID] then
    self.m_secondClassifyConfig[libraryId][page][firstClassifyID] = config
  end
end

function ResourceLibDataManager:AddSecondClassifyConfig(libraryId, page, firstClassifyID, config)
  if self.m_secondClassifyConfig[libraryId] and self.m_secondClassifyConfig[libraryId][page] and self.m_secondClassifyConfig[libraryId][page][firstClassifyID] then
    table.insert(self.m_secondClassifyConfig[libraryId][page][firstClassifyID], config)
  end
end

function ResourceLibDataManager:GetSecondClassifyConfig(page, firstClassifyID, libraryId)
  libraryId = libraryId or self.m_curLibrary
  local classifyConfig = self.m_secondClassifyConfig[libraryId][page][firstClassifyID]
  if classifyConfig then
    return classifyConfig
  end
  return {}
end

function ResourceLibDataManager:GetSecondClassifyString(page, firstClassifyID, classifyID)
  local classifyConfig = self.m_secondClassifyConfig[self.m_curLibrary][page][firstClassifyID]
  if classifyConfig then
    for _, v in ipairs(classifyConfig) do
      if v.classifyID == classifyID then
        return v.classifyString
      end
    end
  end
  return "empty title"
end

function ResourceLibDataManager:LoadData()
  if not self.m_hasLoadResData then
    self:ClearData()
    self:LoadBackpackResource()
    self:LoadFictitiousResource()
    self:LoadPluginResource()
    self:LoadResourceCenterResource()
    self:LoadMapResData()
    self:SortData()
    self:LoadDataIndex()
    self:LoadResPrefab()
    self:LoadSidebarData()
    self:RegisterEvent()
    self:DealColorBlockConfig()
    self.m_hasLoadResData = true
  end
end

function ResourceLibDataManager:ClearData()
  self:Init()
  self.m_backpackDataMgr:ClearData()
  self.m_fuctitiousDataMgr:ClearData()
  self.m_pluginDataMgr:ClearData()
  self.m_resourceCenterDataMgr:ClearData()
end

function ResourceLibDataManager:LoadBackpackResource()
  if not self.m_backpackDataMgr then
    self.m_backpackDataMgr = GetInst("BackpackDataManager")
  end
  self.m_backpackDataMgr:LoadData()
end

function ResourceLibDataManager:LoadResourceCenterResource()
  if not self.m_resourceCenterDataMgr then
    self.m_resourceCenterDataMgr = GetInst("ResourceCenterDataManager")
  end
  self.m_resourceCenterDataMgr:LoadData()
end

function ResourceLibDataManager:LoadModelData(libraryId, firstClassify, secondClassify, sourceId, data)
  if firstClassify and secondClassify and sourceId then
    local tmpData = copy_table(data)
    tmpData.page = 1
    tmpData.modelClassify = tmpData.firstClassify
    tmpData.firstClassify = firstClassify
    tmpData.firstClassifyString = ""
    tmpData.fromIndex = tmpData.secondClassify
    tmpData.secondClassify = secondClassify
    tmpData.manage = "[2]"
    tmpData.isModel = true
    local configDef = self:GetDataConfigDef(libraryId, sourceId, 0)
    if configDef then
      tmpData.firstClassifyString = GetS(tonumber(configDef.FirstClassifyString))
      tmpData.secondClassify = configDef.SecondClassifyID
    end
    self:PushPool(libraryId, tmpData.page, firstClassify, tmpData)
  end
end

function ResourceLibDataManager:LoadFictitiousResource()
  if not self.m_fuctitiousDataMgr then
    self.m_fuctitiousDataMgr = GetInst("FictitiousDataManager")
  end
  self.m_fuctitiousDataMgr:LoadData()
end

function ResourceLibDataManager:LoadPluginResource()
  if not self.m_pluginDataMgr then
    self.m_pluginDataMgr = GetInst("PluginDataManager")
  end
  self.m_pluginDataMgr:LoadData()
end

function ResourceLibDataManager:SortData()
  if not self.m_firstClassifyConfig then
    return
  end
  for libraryId, config in pairs(self.m_firstClassifyConfig) do
    if type(config) == "table" then
      for pageID, v in pairs(config) do
        if type(v) == "table" then
          for _, fConfig in pairs(v) do
            self:sortDataByFirstClassifyID(libraryId, pageID, fConfig.classifyID)
          end
        end
      end
    end
  end
end

function ResourceLibDataManager:LoadDataIndex()
  if not self.m_data then
    return
  end
  for libraryId, lData in pairs(self.m_data) do
    if type(lData) == "table" then
      for page, pData in pairs(lData) do
        if type(pData) == "table" then
          for firstClassify, fData in pairs(pData) do
            if type(fData) == "table" then
              self:LoadDataIndexByFirstClassifyID(libraryId, page, firstClassify)
            end
          end
        end
      end
    end
  end
end

function ResourceLibDataManager:LoadDataIndexByFirstClassifyID(libraryId, page, firstClassify)
  if self.m_data[libraryId] and self.m_data[libraryId][page] and self.m_data[libraryId][page][firstClassify] then
    for index, data in ipairs(self.m_data[libraryId][page][firstClassify]) do
      self.m_DataIndex[libraryId][page][firstClassify][data.resourceID] = index
    end
  end
end

function ResourceLibDataManager:NeedOperateNewProcess(libraryId, type)
  if libraryId == self.define.LibraryType.MAP and (type == SceneEditorResourceDef.firstClassType.model or type == SceneEditorResourceDef.firstClassType.object) then
    return true
  end
  return false
end

function ResourceLibDataManager:LoadMapResData()
  self:ClearMapResData()
  self.m_resourceCenterDataMgr:LoadMapResData()
end

function ResourceLibDataManager:ClearMapResData()
  self.m_mapResDatas = {}
  self.m_mapResTypeList = {}
end

function ResourceLibDataManager:GetMapResDataByResId(ResId)
  return self.m_mapResDatas[ResId]
end

function ResourceLibDataManager:GetMapResTypeListByType(Type)
  return self.m_mapResTypeList[Type] or {}
end

function ResourceLibDataManager:DeleteMapResDataByResId(ResId)
  if self.m_mapResDatas[ResId] then
    local data = self.m_mapResDatas[ResId]
    local type = data.firstClassify
    local count = #self.m_mapResTypeList[type]
    for i = 1, count do
      if self.m_mapResTypeList[type][i] == ResId then
        table.remove(self.m_mapResTypeList[type], i)
        break
      end
    end
    self.m_mapResDatas[ResId] = nil
  end
end

function ResourceLibDataManager:GetDataConfigDef(libraryId, sourceId, sourceValue)
  if not libraryId or not sourceId then
    return nil
  end
  local configIndex = libraryId * 1000000 + sourceId * 10000 + (sourceValue or 0)
  local configDef = ResourcePackDefCsv:get(configIndex)
  return configDef
end

function ResourceLibDataManager:PushPool(libraryId, page, firstClassify, data, bnotify)
  if not self.m_data[libraryId] then
    return
  end
  if not self.m_DataIndex[libraryId] then
    self.m_DataIndex = {}
  end
  if not self.m_data[libraryId][page] then
    self.m_data[libraryId][page] = {}
    self.m_DataIndex[libraryId][page] = {}
  end
  if not self.m_data[libraryId][page][firstClassify] then
    self.m_data[libraryId][page][firstClassify] = {}
    self.m_DataIndex[libraryId][page][firstClassify] = {}
  end
  if not self.m_newResCount[page] then
    self.m_newResCount[page] = {}
  end
  if not self.m_newResCount[page][firstClassify] then
    self.m_newResCount[page][firstClassify] = {}
  end
  if libraryId == self.define.LibraryType.MAP and data.isNew then
    if not self.m_newResCount[page][firstClassify][data.secondClassify] then
      self.m_newResCount[page][firstClassify][data.secondClassify] = 0
    end
    self.m_newResCount[page][firstClassify][data.secondClassify] = self.m_newResCount[page][firstClassify][data.secondClassify] + 1
  end
  local index = self.m_DataIndex[libraryId][page][firstClassify][data.resourceID]
  if not index then
    if data.isMapResData then
      self.m_mapResDatas[data.resourceID] = data
      if not self.m_mapResTypeList[data.firstClassify] then
        self.m_mapResTypeList[data.firstClassify] = {}
      end
      table.insert(self.m_mapResTypeList[data.firstClassify], data.resourceID)
    end
    table.insert(self.m_data[libraryId][page][firstClassify], data)
    local len = #self.m_data[libraryId][page][firstClassify]
    self.m_DataIndex[libraryId][page][firstClassify][data.resourceID] = len
    if bnotify then
      self.m_msgHandler:dispatcher(SceneEditorUIDef.common.update_resource_list, data)
    end
  else
    if data.isMapResData then
      self.m_mapResDatas[data.resourceID] = data
      if not self.m_mapResTypeList[data.firstClassify] then
        self.m_mapResTypeList[data.firstClassify] = {}
      end
      table.insert(self.m_mapResTypeList[data.firstClassify], data.resourceID)
    end
    self.m_data[libraryId][page][firstClassify][index] = data
    if bnotify then
      self.m_msgHandler:dispatcher(SceneEditorResourceDef.event.refish_single_itemview, data)
    end
  end
end

function ResourceLibDataManager:GetItemEditType(firstClassify, resourceID)
  local itemDef, blockdef
  local editType = 0
  if firstClassify == SceneEditorResourceDef.firstClassType.block then
    itemDef = DefMgr:getBlockDef(resourceID)
  elseif firstClassify == SceneEditorResourceDef.firstClassType.actor then
    itemDef = DefMgr:getMonsterDef(resourceID - 10000)
  elseif firstClassify == SceneEditorResourceDef.firstClassType.item then
    if resourceID < 4095 then
      blockdef = DefMgr:getBlockDef(resourceID)
    end
    itemDef = DefMgr:getItemDef(resourceID)
  elseif firstClassify == SceneEditorResourceDef.firstClassType.buff then
    itemDef = DefMgr:getStatusDef(resourceID)
  elseif firstClassify == SceneEditorResourceDef.firstClassType.furnace then
    itemDef = DefMgr:getFurnaceDef(resourceID)
  elseif firstClassify == SceneEditorResourceDef.firstClassType.craft then
    itemDef = DefMgr:getCraftingDef(resourceID)
  end
  if itemDef and itemDef.EditType then
    editType = itemDef.EditType
  end
  if blockdef and blockdef.EditType then
    editType = blockdef.EditType
  end
  return editType
end

function ResourceLibDataManager:AddData(className, index, def, libraryId, sourceId, extraParam, bnotify)
  local configDef = self:GetDataConfigDef(libraryId, sourceId, def.ResType or 0)
  if not configDef then
    return
  end
  if not self.m_data[libraryId] then
    return
  end
  extraParam = extraParam or {}
  local archiveLang = AccountManager:getArchiveLang()
  local desc = def.Desc
  if type(desc) == "string" then
    desc = GetClientInfo():parseTextFromLanguageJson(desc, archiveLang)
  end
  local needUnlock = false
  if def.UnlockFlag and 0 < def.UnlockFlag and not isItemUnlockByItemId(def.ID) then
    needUnlock = true
  end
  local data = {}
  data.page = configDef.Page
  data.firstClassify = configDef.FirstClassifyID
  data.firstClassifyString = GetS(tonumber(configDef.FirstClassifyString))
  data.secondClassify = extraParam.secondClassifyId or configDef.SecondClassifyID
  data.resourceType = def.CreateType or 0
  data.resourceID = def.ID
  data.resourceName = def.Name
  data.resourceDesc = desc
  data.resourceIcon = def.resourceIcon or ""
  data.resourceStatus = def.Status or 0
  data.resourceAuthor = def.resourceAuthor or 0
  data.resourceSize = def.size or 0
  data.resourceKey = index
  data.sourceId = sourceId
  data.colorId = def.colorId or 1
  data.fileType = def.fileType or 0
  data.fileName = def.fileName or ""
  data.isBan = 0 < AccountManager:getMultiPlayer() and CheckAllServerBanByIdNumber(def.ID)
  data.needUnlock = needUnlock
  data.involvedID = def.InvolvedID or 0
  data.chipNum = def.ChipNum or 0
  data.resType = def.resType or 0
  data.resId = def.resId or "0"
  data.needDownload = def.needDownload or false
  data.isNew = self:IsResourceNew(def.ID, def.Version)
  data.sortId = def.EXSortId or 0
  data.copyID = def.CopyID or 0
  data.className = className
  data.addButton = configDef.AddButton
  data.source = configDef.Source
  data.iconFormat = configDef.Format
  data.iconClick = configDef.Click
  data.shortcutBars = configDef.ShortcutBars
  data.editAble = configDef.Editable
  data.manage = configDef.Manage
  data.PreviewInfo = configDef.PreviewInfo
  if className == "BackpackDataManager" then
    data.editType = self:GetItemEditType(data.firstClassify, data.resourceID)
  end
  if def.resType == ANIMATION_TYPE then
    data.canUpload = def.canUpload
    data.canCancelUpload = def.canCancelUpload
    data.canMove = def.canMove
  end
  local modelClassify
  if libraryId == 1 and data.firstClassify == 11 and data.fileName then
    local sid = 2
    local secondClassify = 19
    local fType = ResourceCenterGetModelType(libraryId - 1, data.fileName)
    if fType == BLOCK_MODEL or fType == FULLY_BLOCK_MODEL or fType == IMPORT_BLOCK_MODEL then
      modelClassify = SceneEditorResourceDef.firstClassType.block
      sid = 2
      secondClassify = 19
    elseif fType >= WEAPON_MODEL and fType <= BOW_MODEL or fType == FULLY_ITEM_MODEL or fType == IMPORT_ITEM_MODEL then
      modelClassify = SceneEditorResourceDef.firstClassType.item
      sid = 4
      secondClassify = 39
    elseif fType == ACTOR_MODEL or fType == FULLY_ACTOR_MODEL or fType == IMPORT_ACTOR_MODEL then
      modelClassify = SceneEditorResourceDef.firstClassType.actor
      sid = 3
      secondClassify = 29
    elseif fType == FULLY_PACKING_CUSTOM_MODEL then
      modelClassify = SceneEditorResourceDef.firstClassType.block
      sid = 2
      secondClassify = 19
    end
    if modelClassify then
      data.modelClassify = modelClassify
      self:LoadModelData(libraryId, modelClassify, secondClassify, sid, data)
    end
  end
  self:PushPool(libraryId, data.page, data.firstClassify, data, bnotify)
end

function ResourceLibDataManager:AddFictitiousData(className, libraryId, def, bnotify)
  local configDef = self:GetDataConfigDef(libraryId, def.SourceID, def.SourceValue or 0)
  if not configDef then
    return
  end
  if not self.m_data[libraryId] then
    return
  end
  local data = {}
  data.page = configDef.Page
  data.firstClassify = configDef.FirstClassifyID
  data.firstClassifyString = GetS(tonumber(configDef.FirstClassifyString))
  data.secondClassify = configDef.SecondClassifyID
  data.resourceType = def.restype
  data.resourceID = def.ID
  local archiveLang = AccountManager:getArchiveLang()
  local desc = def.Des
  if type(desc) == "string" then
    desc = GetClientInfo():parseTextFromLanguageJson(desc, archiveLang)
  end
  data.resourceName = def.Name
  data.resourceDesc = desc
  data.resourceIcon = def.Icon
  data.resourceStatus = def.Status or 0
  data.resourceAuthor = def.Author or 0
  data.resourceAuthorName = def.AuthorName or ""
  data.resourceSize = def.Size
  data.colorId = def.colorid
  data.resourceKey = def.index
  data.isBan = def.forbidden
  data.import = def.importpkg
  data.sourceId = def.SourceID
  data.needDownload = def.needDownload or false
  data.isNew = false
  data.uuid = def.uuid
  data.sortId = def.EXSortId or 0
  data.copyID = def.CopyID or 0
  data.editType = def.edittype
  data.resId = "" .. (def.resId or "")
  data.InvolvedID = def.InvolvedID
  data.editTime = def.edittime
  data.className = className
  data.redFlag = def.redFlag
  data.addButton = configDef.AddButton
  data.source = configDef.Source
  data.iconFormat = configDef.Format
  data.iconClick = configDef.Click
  data.shortcutBars = configDef.ShortcutBars
  data.editAble = configDef.Editable
  data.manage = configDef.Manage
  data.PreviewInfo = configDef.PreviewInfo
  data.redExFlag = def.redExFlag
  if def.restype == CUSTOM_BLUE_PRINT then
    data.canUpload = def.canUpload
    data.canCancelUpload = def.canCancelUpload
    data.canMove = def.canMove
  end
  self:PushPool(libraryId, data.page, data.firstClassify, data, bnotify)
end

function ResourceLibDataManager:AddMapResData(className, mapData)
  local libraryId = 1
  local configDef = self:GetDataConfigDef(libraryId, mapData.sourceId, mapData.sourceValue or 0)
  if not configDef then
    return
  end
  if not self.m_data[libraryId] then
    return
  end
  local data = {}
  data.page = configDef.Page
  data.firstClassify = configDef.FirstClassifyID
  data.firstClassifyString = GetS(tonumber(configDef.FirstClassifyString))
  data.secondClassify = mapData:GetFolderIdx() or configDef.SecondClassifyID
  data.resourceID = mapData.id
  data.resourceName = mapData.Name
  data.resourceDesc = mapData.Desc
  data.resourceStatus = mapData.Status or 0
  data.resourceAuthor = mapData.resourceAuthor or 0
  data.resourceSize = mapData.size or 0
  data.sourceId = mapData.sourceId
  data.colorId = mapData.colorId or 1
  data.fileType = mapData.fileType or 0
  data.fileName = mapData.fileName or ""
  data.resType = mapData.resType or 0
  data.resId = mapData.id or "0"
  data.needDownload = mapData.needDownload or false
  data.isNew = self:IsResourceNew(mapData.ID, mapData.Version)
  data.sortId = mapData.EXSortId or 0
  data.isMapResData = true
  data.className = className
  data.picSize = mapData.picSize
  data.resourceSize = mapData.fSize or 0
  data.addButton = configDef.AddButton
  data.source = configDef.Source
  data.iconFormat = configDef.Format
  data.iconClick = configDef.Click
  data.shortcutBars = configDef.ShortcutBars
  data.editAble = configDef.Editable
  data.manage = configDef.Manage
  data.PreviewInfo = configDef.PreviewInfo
  data.assetType = mapData:GetAssetType()
  data.editType = configDef.Editable
  if configDef.FirstClassifyID == SceneEditorResourceDef.firstClassType.object then
    data.copyID = 1
    data.colorId = 3
  end
  local bnotify = true
  self:PushPool(libraryId, data.page, data.firstClassify, data, bnotify)
end

function ResourceLibDataManager:sortDataByFirstClassifyID(libraryId, pageID, firstClassifyID)
  local libID = libraryId or self.m_curLibrary
  if not (self.m_data[libID] and self.m_data[libID][pageID]) or not self.m_data[libID][pageID][firstClassifyID] then
    return {}
  end
  local data = self.m_data[libID][pageID][firstClassifyID]
  table.sort(data, function(a, b)
    if a.sourceId == b.sourceId then
      if a.sourceId == 1 then
        if a.resourceType and a.resourceType == 5 and a.copyID ~= b.copyID then
          return a.copyID > b.copyID
        end
        if a.sortId == b.sortId then
          return a.resourceID > b.resourceID
        else
          return a.sortId > b.sortId
        end
      elseif a.sourceId > 1 and a.sourceId < 5 or a.sourceId > 5 and a.sourceId < 8 or a.sourceId > 8 and a.sourceId < 14 then
        return a.resourceID < b.resourceID
      elseif a.sourceId == 5 or a.sourceId >= 14 and a.sourceId < 19 then
        local aTime = "0"
        if a.resId and type(a.resId) == "string" then
          aTime = string.sub(a.resId, -10)
        end
        local bTime = "0"
        if b.resId and type(b.resId) == "string" then
          bTime = string.sub(b.resId, -10)
        end
        aTime = tonumber(aTime) or 0
        bTime = tonumber(bTime) or 0
        return aTime < bTime
      end
    else
      return a.sourceId > b.sourceId
    end
  end)
  return data
end

function ResourceLibDataManager:GetLibraryData(library)
  if self.m_data[library] then
    return self.m_data[library]
  end
  return nil
end

function ResourceLibDataManager:GetPageData(page)
  if self.m_data[self.m_curLibrary] and self.m_data[self.m_curLibrary][page] then
    return self.m_data[self.m_curLibrary][page]
  end
  return nil
end

function ResourceLibDataManager:GetFirstClassifyData(page, firstClassify, libraryId)
  libraryId = libraryId or self.m_curLibrary
  if self.m_data[libraryId] and self.m_data[libraryId][page] and self.m_data[libraryId][page][firstClassify] then
    return self.m_data[libraryId][page][firstClassify]
  end
  return nil
end

function ResourceLibDataManager:GetSecondClassifyData(page, firstClassify, secondClassify, libraryId)
  libraryId = libraryId or self.m_curLibrary
  if self.m_data[libraryId] and self.m_data[libraryId][page] and self.m_data[libraryId][page][firstClassify] then
    local tmp = {}
    local count = #self.m_data[libraryId][page][firstClassify]
    for i = 1, count do
      local info = self.m_data[libraryId][page][firstClassify][i]
      if info.secondClassify == secondClassify then
        table.insert(tmp, info)
      end
    end
    return tmp
  end
  return nil
end

function ResourceLibDataManager:GetFirstClassifyNewCount(page, firstClassify)
  local count = 0
  if self.m_curLibrary == self.define.LibraryType.MAP and self.m_newResCount[page] and self.m_newResCount[page][firstClassify] then
    for _, v in pairs(self.m_newResCount[page][firstClassify]) do
      count = count + v
    end
    return count
  end
  return count
end

function ResourceLibDataManager:GetSecondClassifyHasNew(page, firstClassify, secondClassify)
  if self.m_curLibrary == self.define.LibraryType.MAP and self.m_newResCount[page] and self.m_newResCount[page][firstClassify] and self.m_newResCount[page][firstClassify][secondClassify] then
    return self.m_newResCount[page][firstClassify][secondClassify] > 0
  end
  return false
end

function ResourceLibDataManager:HasAllNewCount()
  return IsNewItemVersionTagMore1()
end

function ResourceLibDataManager:GetALLDataByFirstClassifyID(classifyID)
  local ret = {}
  local num = ResourcePackDefCsv:getNum()
  for i = 0, num - 1 do
    local def = ResourcePackDefCsv:getByIndex(i)
    if def.Library and def.Page and def.FirstClassifyID and def.FirstClassifyID == classifyID and self.m_data[def.Library] and self.m_data[def.Library][def.Page] and self.m_data[def.Library][def.Page][classifyID] then
      if not ret[def.Library] then
        ret[def.Library] = {}
      end
      for _, v in ipairs(self.m_data[def.Library][def.Page][classifyID]) do
        table.insert(ret[def.Library], v)
      end
    end
  end
  return ret
end

function ResourceLibDataManager:CreateFolderByResTypeLibType(param)
  if param and param.libType and param.resType and param.folderName and self.m_resourceCenterDataMgr then
    local configDef = self.m_resourceCenterDataMgr:GetConfigDefByResType(param.libType, param.resType)
    if configDef then
      return self:CreateFolderByFirstClassifyID(configDef.FirstClassifyID, configDef.Page, configDef.Library, param.folderName)
    end
  end
  return -1
end

function ResourceLibDataManager:CreateFolderByFirstClassifyID(classifyID, pageID, libraryId, folderName)
  if self.define.EnableCreateFolderClassID[classifyID] then
    local param = {
      libraryId = libraryId,
      pageID = pageID,
      firstClassifyID = classifyID,
      folderName = folderName
    }
    if self:CreateFolder(param) and self.m_secondClassifyConfig[libraryId] and self.m_secondClassifyConfig[libraryId][pageID] and self.m_secondClassifyConfig[libraryId][pageID][classifyID] then
      return #self.m_secondClassifyConfig[libraryId][pageID][classifyID]
    end
  end
  return -1
end

function ResourceLibDataManager:MoveDataToOtherFolder(originLibraryId, targetLibraryId, page, firstClassifyID, secondClassifyID, data)
  if not data or #data == 0 then
    return false
  end
  if self.m_data[targetLibraryId] and self.m_data[targetLibraryId][page] and self.m_data[targetLibraryId][page][firstClassifyID] then
    for i, v in ipairs(data) do
      local tmpOriginLib = v.fromResPoolLib or originLibraryId
      if tmpOriginLib == targetLibraryId then
        for j, info in ipairs(self.m_data[targetLibraryId][page][firstClassifyID]) do
          if v.resourceID == info.resourceID and v.secondClassify == info.secondClassify then
            self.m_data[targetLibraryId][page][firstClassifyID][j].secondClassify = secondClassifyID
          end
        end
      else
        local newData = copy_table(data[i])
        newData.page = page
        newData.secondClassify = secondClassifyID
        newData.beMultiSelect = false
        table.insert(self.m_data[targetLibraryId][page][firstClassifyID], newData)
      end
      v.fromResPoolLib = nil
    end
    return true
  end
  return false
end

function ResourceLibDataManager:CreateFolder(param)
  if param and param.pageID and param.firstClassifyID and param.folderName then
    local libraryId = param.libraryId or self.m_curLibrary
    local libType = libraryId - 1
    local firstClassifyID = param.firstClassifyID
    local resType = self.m_resourceCenterDataMgr:GetResTypeByFirstClassifyID(firstClassifyID)
    if ResourceCenter:addClass(libType, param.folderName, resType) then
      if self:NeedOperateNewProcess(libraryId, firstClassifyID) then
        local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
        local resFolder = mapResource:GetResFolderInfo(param.firstClassifyID)
        resFolder:AddNewFolder(param.folderName)
        mapResource:Save()
      end
      self.m_resourceCenterDataMgr:AddSecondClassifyConfig(libType, resType, param.folderName)
      if self.m_msgHandler then
        self.m_msgHandler:dispatcher(SceneEditorUIDef.common.second_classify_new, param)
      end
      return true
    end
  end
  return false
end

function ResourceLibDataManager:ModifyFolderName(param)
  if param and param.firstClassifyID and param.pageID and param.secondClassifyID and param.folderName then
    local libraryId = param.libraryId or self.m_curLibrary
    local ret = self.m_resourceCenterDataMgr:GetFolderClassIndex(libraryId, param.pageID, param.firstClassifyID, param.secondClassifyID)
    if not ret then
      return
    end
    if ResourceCenter:modifyClassName(ret.libType, ret.classIndex, param.folderName, ret.resType) then
      if self:NeedOperateNewProcess(libraryId, param.firstClassifyID) then
        local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
        local resFolder = mapResource:GetResFolderInfo(param.firstClassifyID)
        resFolder:ModifyFolderName(param.secondClassifyID, param.folderName)
        mapResource:Save()
      end
      self.m_resourceCenterDataMgr:LoadSecondClassifyConfig(ret.libType, ret.resType)
      if self.m_msgHandler then
        self.m_msgHandler:dispatcher(SceneEditorUIDef.common.second_classify_rename, param)
      end
    end
  end
end

function ResourceLibDataManager:DeleteFolder(param)
  if param and param.pageID and param.firstClassifyID and param.secondClassifyID then
    local libraryId = param.libraryId or self.m_curLibrary
    local firstClassifyID = param.firstClassifyID
    local secondClassifyID = param.secondClassifyID
    local ret = self.m_resourceCenterDataMgr:GetFolderClassIndex(libraryId, param.pageID, firstClassifyID, secondClassifyID)
    if not ret then
      return
    end
    if ResourceCenter:delClass(ret.libType, ret.classIndex, ret.resType) then
      if self:NeedOperateNewProcess(libraryId, param.firstClassifyID) then
        local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
        local data = mapResource:GetInfosByFolderIdx(firstClassifyID, secondClassifyID)
        local num = #data
        if 0 < num then
          for i = 1, num do
            data[i]:SetFolderIdx(0)
          end
        end
        local resFolder = mapResource:GetResFolderInfo(param.firstClassifyID)
        resFolder:RemoveFolderByIndex(secondClassifyID)
        mapResource:Save()
      end
      self.m_resourceCenterDataMgr:LoadSecondClassifyConfig(ret.libType, ret.resType)
      if self.m_data[libraryId] and self.m_data[libraryId][param.pageID] and self.m_data[libraryId][param.pageID][param.firstClassifyID] then
        for i, v in ipairs(self.m_data[libraryId][param.pageID][param.firstClassifyID]) do
          local secondClassify = v.secondClassify
          if v.secondClassify == param.secondClassifyID then
            secondClassify = 0
          elseif v.secondClassify > param.secondClassifyID then
            secondClassify = v.secondClassify - 1
          end
          self.m_data[libraryId][param.pageID][param.firstClassifyID][i].secondClassify = secondClassify
          if libraryId == 1 and v.modelClassify and self.m_DataIndex[libraryId][1][v.modelClassify] then
            local modelClassify = v.modelClassify
            local updateIndex = self.m_DataIndex[libraryId][1][modelClassify][v.resourceID]
            if updateIndex and self.m_data[libraryId][1][modelClassify][updateIndex] then
              self.m_data[libraryId][1][modelClassify][updateIndex].fromIndex = secondClassify
            end
          end
        end
      end
      if self.m_msgHandler then
        self.m_msgHandler:dispatcher(SceneEditorUIDef.common.second_classify_delete, param)
      end
      return true
    end
  end
  return false
end

function ResourceLibDataManager:GetFolderClassDataNum(page, firstClassifyID, secondClassifyID)
  if not (page and firstClassifyID) or not secondClassifyID then
    return 0
  end
  local num = 0
  if self:NeedOperateNewProcess(self.m_curLibrary, firstClassifyID) then
    local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
    local data = mapResource:GetInfosByFolderIdx(firstClassifyID, secondClassifyID)
    num = num + #data
  else
    local data = self.m_resourceCenterDataMgr:GetFolderClassData(self.m_curLibrary, page, firstClassifyID, secondClassifyID)
    if data then
      num = num + data:getModelNum()
    end
  end
  return num
end

function ResourceLibDataManager:GetBackpackData()
  if self.m_backpackDataMgr then
    return self.m_backpackDataMgr:GetData()
  end
  return nil
end

function ResourceLibDataManager:GetResourceInfoByData(data)
  if not data then
    return nil
  end
  if data.page == 1 and self.m_backpackDataMgr then
    return self.m_backpackDataMgr:GetCreateBackpackResourceDef(data.resourceType, data.resourceKey)
  end
  return nil
end

function ResourceLibDataManager:GetUploadResourceTips(firstClassifyID)
  if self.m_curLibrary == self.define.LibraryType.RES and self.m_resourceCenterDataMgr then
    return self.m_resourceCenterDataMgr:GetUploadResourceTips(firstClassifyID)
  end
  return ""
end

function ResourceLibDataManager:IsShowNewItemTag(version)
  if not version then
    return false
  end
  local bit = require("bit")
  local myVer = bit.band(bit.rshift(GetClientInfo():GetClientVersion(), 8), 255)
  if myVer - version <= 2 and 0 <= myVer - version then
    return true
  else
    return false
  end
end

function ResourceLibDataManager:IsMotionViolation(fileName)
  if not fileName then
    return false
  end
  if not ARMotionCapture or not ARMotionCapture.GetSingleMotionData then
    return false
  end
  local motionData = ARMotionCapture:GetSingleMotionData(fileName)
  if not motionData then
    return false
  end
  return ARMotionCapture:MotionIsViolations(motionData)
end

function ResourceLibDataManager:DeleteResourceData(param, library)
  library = library or self.m_curLibrary
  local removed = false
  local otherRemoved = false
  local modelClassify
  if param and param[1] then
    for _, data in pairs(param) do
      if self.m_data[library] and self.m_data[library][data.page] and self.m_data[library][data.page][data.firstClassify] then
        for j, v in ipairs(self.m_data[library][data.page][data.firstClassify]) do
          if data.firstClassify == v.firstClassify and data.resourceID == v.resourceID then
            table.remove(self.m_data[library][data.page][data.firstClassify], j)
            if v.isMapResData then
              self:DeleteMapResDataByResId(v.resourceID)
            end
            removed = true
            break
          end
        end
      end
    end
    local firstClassify = param[1].firstClassify
    if firstClassify and firstClassify == 13 and library == self.define.LibraryType.RES then
      for _, data in pairs(param) do
        if self.m_data[self.define.LibraryType.MAP] and self.m_data[self.define.LibraryType.MAP][data.page] and self.m_data[self.define.LibraryType.MAP][data.page][data.firstClassify] then
          for j, v in ipairs(self.m_data[self.define.LibraryType.MAP][data.page][data.firstClassify]) do
            if data.firstClassify == v.firstClassify and data.resourceID == v.resourceID then
              table.remove(self.m_data[self.define.LibraryType.MAP][data.page][data.firstClassify], j)
              removed = true
              break
            end
          end
        end
      end
    end
    if (firstClassify < 5 or firstClassify == 11) and library == self.define.LibraryType.MAP then
      for _, data in pairs(param) do
        if data.modelClassify and self.m_DataIndex[library][1][data.modelClassify] then
          modelClassify = data.modelClassify
          local removeIndex = self.m_DataIndex[library][1][data.modelClassify][data.resourceID]
          if removeIndex and self.m_data[library][1][modelClassify][removeIndex] then
            table.remove(self.m_data[library][1][modelClassify], removeIndex)
            self.m_DataIndex[library][1][modelClassify][data.resourceID] = nil
            otherRemoved = true
          end
        end
      end
    end
  end
  if removed and param[1] then
    local page = param[1].page
    local firstClassify = param[1].firstClassify
    for index, data in ipairs(self.m_data[library][page][firstClassify]) do
      self.m_DataIndex[library][page][firstClassify][data.resourceID] = index
    end
    if firstClassify == 13 and library == self.define.LibraryType.RES and self.m_data[self.define.LibraryType.MAP] and self.m_data[self.define.LibraryType.MAP][page] and self.m_data[self.define.LibraryType.MAP][page][firstClassify] then
      for index, data in ipairs(self.m_data[self.define.LibraryType.MAP][page][firstClassify]) do
        self.m_DataIndex[self.define.LibraryType.MAP][page][firstClassify][data.resourceID] = index
      end
    end
  end
  if otherRemoved and param[1] then
    local page = param[1].page
    if modelClassify then
      local count = #self.m_data[library][page][modelClassify]
      for i = 1, count do
        local resourceID = self.m_data[library][page][modelClassify][i].resourceID
        self.m_DataIndex[library][page][modelClassify][resourceID] = i
      end
    end
  end
  self:SetReloadResourceDataState(true)
end

function ResourceLibDataManager:LoadUIProject(libraryId)
  local page = 1
  local firstClassify = 5
  if libraryId then
    self:ClearDataByFirstClassifyID(libraryId, page, firstClassify)
    self.m_pluginDataMgr:ReloadCustomUIData(libraryId)
    self:sortDataByFirstClassifyID(libraryId, page, firstClassify)
    self:LoadDataIndexByFirstClassifyID(libraryId, page, firstClassify)
  else
    for lib = 1, 2 do
      self:ClearDataByFirstClassifyID(lib, page, firstClassify)
      self.m_pluginDataMgr:ReloadCustomUIData(lib)
      self:sortDataByFirstClassifyID(lib, page, firstClassify)
      self:LoadDataIndexByFirstClassifyID(lib, page, firstClassify)
    end
  end
  if self.m_msgHandler then
    self.m_msgHandler:dispatcher(SceneEditorUIDef.common.update_resource_list)
  end
end

function ResourceLibDataManager:LoadAudioResource(params)
  local audioType = params.audioType or 1
  local libraryId = 2
  local page = 1
  local firstClassify = 14
  local secondClassifyID = audioType == 1 and 101 or 102
  if audioType == 1 then
    self:ClearDataBySecondClassifyID(libraryId, page, firstClassify, secondClassifyID)
    self.m_resourceCenterDataMgr:LoadCustomAudioData()
  elseif audioType == 2 then
    self:ClearDataBySecondClassifyID(libraryId, page, firstClassify, secondClassifyID)
    self.m_resourceCenterDataMgr:LoadMidiData()
  end
  self:sortDataByFirstClassifyID(libraryId, page, firstClassify)
  self:LoadDataIndexByFirstClassifyID(libraryId, page, firstClassify)
  if self.m_msgHandler then
    self.m_msgHandler:dispatcher(SceneEditorUIDef.common.update_resource_list)
  end
end

function ResourceLibDataManager:LoadBluePrint(libraryId)
  local page = 1
  local firstClassify = 15
  if libraryId then
    self:ClearDataByFirstClassifyID(libraryId, page, firstClassify)
    self.m_pluginDataMgr:ReloadBluePrintData(libraryId)
    self:LoadDataIndexByFirstClassifyID(libraryId, page, firstClassify)
  else
    for lib = 1, 2 do
      self:ClearDataByFirstClassifyID(lib, page, firstClassify)
      self.m_pluginDataMgr:ReloadBluePrintData(lib)
      self:LoadDataIndexByFirstClassifyID(lib, page, firstClassify)
    end
  end
  if self.m_msgHandler then
    self.m_msgHandler:dispatcher(SceneEditorUIDef.common.update_resource_list)
  end
end

function ResourceLibDataManager:ReloadResourceData(param)
  if param and param.page and param.firstClassify then
    local libraryId = param.libraryId or self.m_curLibrary
    self:ClearDataByFirstClassifyID(libraryId, param.page, param.firstClassify)
    if param.firstClassify >= 1 and param.firstClassify <= 9 and param.firstClassify ~= 5 then
    elseif param.firstClassify == 5 then
      self.m_pluginDataMgr:ReloadCustomUIData(libraryId)
    elseif param.firstClassify == 10 then
      self.m_pluginDataMgr:ReloadModPkgData(libraryId)
    elseif param.firstClassify == 11 then
      self.m_resourceCenterDataMgr:ReloadResDataByResType(libraryId - 1, CUSTOM_MODEL_TYPE)
    elseif param.firstClassify == 12 then
      self.m_resourceCenterDataMgr:ReloadResDataByResType(libraryId - 1, ANIMATION_TYPE)
    elseif param.firstClassify == 13 then
      self.m_resourceCenterDataMgr:ReloadResDataByResType(libraryId - 1, CUSTOM_PIC_TYPE)
    elseif param.firstClassify == 14 then
      self.m_resourceCenterDataMgr:LoadCustomAudioData()
      self.m_resourceCenterDataMgr:LoadMidiData()
    elseif param.firstClassify == 15 then
      self.m_pluginDataMgr:ReloadBluePrintData(libraryId)
    end
    self:ReloadMapResDataByFirstClassify(param)
    self:sortDataByFirstClassifyID(libraryId, param.page, param.firstClassify)
    self:LoadDataIndexByFirstClassifyID(libraryId, param.page, param.firstClassify)
    if param and param.notfresh then
      return
    end
    if self.m_msgHandler then
      self.m_msgHandler:dispatcher(SceneEditorUIDef.common.update_resource_list)
    end
  end
end

function ResourceLibDataManager:ReloadResourceCenterData(param)
  if param and param.libType and param.resType and self.m_resourceCenterDataMgr then
    local configDef = self.m_resourceCenterDataMgr:GetConfigDefByResType(param.libType, param.resType)
    if configDef then
      self:ReloadResourceData({
        libraryId = configDef.Library,
        page = configDef.Page,
        firstClassify = configDef.FirstClassifyID,
        notfresh = param.notfresh
      })
    end
  end
end

function ResourceLibDataManager:ReloadMapResDataByFirstClassify(param)
  local library = 1
  local firstClassify = param.firstClassify
  if not self:NeedOperateNewProcess(library, firstClassify) then
    return false
  end
  if self.m_mapResTypeList[firstClassify] then
    local list = self.m_mapResTypeList[firstClassify]
    local count = #list
    for i = count, 1, -1 do
      local resId = list[i]
      if self.m_mapResDatas[resId] then
        local mData = self.m_mapResDatas[resId]
        local page = mData.page
        local keyIndex = self.m_DataIndex[library][page][firstClassify][mData.resourceID]
        if keyIndex and self.m_data[library] and self.m_data[library][page] and self.m_data[library][page][firstClassify] then
          table.remove(self.m_data[library][page][firstClassify], keyIndex)
          self.m_DataIndex[library][page][firstClassify][mData.resourceID] = nil
        end
        self.m_mapResDatas[resId] = nil
      end
    end
    self.m_mapResTypeList[firstClassify] = {}
  end
  self.m_resourceCenterDataMgr:LoadMapResDataByResType(firstClassify)
  return true
end

function ResourceLibDataManager:ReloadMapResData(param)
  if param and param.resType then
    param.firstClassify = param.resType
    if self:ReloadMapResDataByFirstClassify(param) then
      if param and param.notfresh then
        return
      end
      if self.m_msgHandler then
        self.m_msgHandler:dispatcher(SceneEditorUIDef.common.update_resource_list)
      end
    end
  end
end

function ResourceLibDataManager:ClearDataByFirstClassifyID(libraryId, pageID, firstClassifyID)
  if self.m_data[libraryId] and self.m_data[libraryId][pageID] and self.m_data[libraryId][pageID][firstClassifyID] then
    self.m_data[libraryId][pageID][firstClassifyID] = {}
    self.m_DataIndex[libraryId][pageID][firstClassifyID] = {}
  end
end

function ResourceLibDataManager:ClearDataBySecondClassifyID(libraryId, pageID, firstClassifyID, secondClassifyID)
  if self.m_data[libraryId] and self.m_data[libraryId][pageID] and self.m_data[libraryId][pageID][firstClassifyID] then
    self.m_DataIndex[libraryId][pageID][firstClassifyID] = {}
    local resData = {}
    local index = 1
    for _, v in ipairs(self.m_data[libraryId][pageID][firstClassifyID]) do
      if v.secondClassify ~= secondClassifyID then
        table.insert(resData, v)
        self.m_DataIndex[libraryId][pageID][firstClassifyID][v.resourceID] = index
        index = index + 1
      end
    end
    self.m_data[libraryId][pageID][firstClassifyID] = resData
  end
end

function ResourceLibDataManager:RemoveDataByClassify(libraryId, pageID, firstClassifyID, ID)
  local param = {
    {
      page = pageID,
      firstClassify = firstClassifyID,
      resourceID = ID
    }
  }
  self:DeleteResourceData(param, libraryId)
end

function ResourceLibDataManager:FilterModelData(param)
  local resData = {}
  if param and param.page and param.firstClassify then
    local libraryId = param.libraryId or self.m_curLibrary
    if param.type == 1 then
      resData = self.m_data[libraryId][param.page][param.firstClassify]
    else
      for _, v in ipairs(self.m_data[libraryId][param.page][param.firstClassify]) do
        if v.fileName then
          local fType = ResourceCenterGetModelType(libraryId - 1, v.fileName)
          if param.type == 2 and fType == BLOCK_MODEL or param.type == 3 and fType >= WEAPON_MODEL and fType <= BOW_MODEL or param.type == 4 and fType == ACTOR_MODEL or param.type == 5 and (fType >= FULLY_BLOCK_MODEL and fType < FULLY_PACKING_CUSTOM_MODEL or fType >= IMPORT_BLOCK_MODEL and fType <= IMPORT_MODEL_MAX) or param.type == 6 and fType == FULLY_PACKING_CUSTOM_MODEL then
            table.insert(resData, v)
          end
        end
      end
    end
  end
  param.data = resData
  if self.m_msgHandler then
    self.m_msgHandler:dispatcher(SceneEditorResourceDef.event.refresh_listview_data, param)
  end
end

function ResourceLibDataManager:FilterMotionData(param)
  local resData = {}
  if param and param.page and param.firstClassify then
    local libraryId = param.libraryId or self.m_curLibrary
    if param.type == 1 then
      resData = self.m_data[libraryId][param.page][param.firstClassify]
    else
      for _, v in ipairs(self.m_data[libraryId][param.page][param.firstClassify]) do
        if v.fileName then
          local motionData = ARMotionCapture:GetSingleMotionData(v.fileName)
          if motionData and (param.type == 2 and motionData.DataType == MotionDataType.SINGLE or param.type == 3 and motionData.DataType == MotionDataType.GROUP) then
            table.insert(resData, v)
          end
        end
      end
    end
  end
  param.data = resData
  if self.m_msgHandler then
    self.m_msgHandler:dispatcher(SceneEditorResourceDef.event.refresh_listview_data, param)
  end
end

function ResourceLibDataManager:FilterPluginPkgData(param)
  local resData = {}
  if param and param.page and param.firstClassify then
    local libraryId = param.libraryId or self.m_curLibrary
    if param.type == 1 then
      resData = self.m_data[libraryId][param.page][param.firstClassify]
    else
      for _, v in ipairs(self.m_data[libraryId][param.page][param.firstClassify]) do
        if v.colorId then
          local colorId = v.colorId or 1
          if param.type == 2 and colorId == 3 or param.type == 3 and colorId == 4 or param.type == 4 and colorId == 1 then
            table.insert(resData, v)
          end
        end
      end
    end
  end
  param.data = resData
  if self.m_msgHandler then
    self.m_msgHandler:dispatcher(SceneEditorResourceDef.event.refresh_listview_data, param)
  end
end

function ResourceLibDataManager:SortUIData(param)
  local resData = {}
  if param and param.page and param.firstClassify then
    local libraryId = param.libraryId or self.m_curLibrary
    if param.type == 1 then
      resData = self.m_data[libraryId][param.page][param.firstClassify]
    elseif param.type == 2 then
      resData = copy_table(self.m_data[libraryId][param.page][param.firstClassify])
      table.sort(resData, function(a, b)
        return a.editTime > b.editTime
      end)
    end
  end
  param.data = resData
  if self.m_msgHandler then
    self.m_msgHandler:dispatcher(SceneEditorResourceDef.event.refresh_listview_data, param)
  end
end

function ResourceLibDataManager:SaveTempUnLockInfo(id)
  if not id then
    self.tempUnlockInfo = nil
    return
  end
  local sceneEditorResourceUIHelp = GetInst("SceneEditorResourceUIHelp")
  if not sceneEditorResourceUIHelp then
    self.tempUnlockInfo = nil
    return
  end
  if not sceneEditorResourceUIHelp.GetFirstClassify or not sceneEditorResourceUIHelp.GetPage then
    self.tempUnlockInfo = nil
    return
  end
  local curFirstClassify = sceneEditorResourceUIHelp:GetFirstClassify()
  local curPage = sceneEditorResourceUIHelp:GetPage()
  self.tempUnlockInfo = {
    classify = curFirstClassify,
    page = curPage,
    id = id
  }
  print("---------------------------", self.tempUnlockInfo)
end

function ResourceLibDataManager:UpdateNeedUnlockVar(Id)
  if not Id then
    return
  end
  local itemDef = ItemDefCsv:get(Id)
  if itemDef then
    self:AddData("BackpackDataManager", Id, itemDef, 1, 1, nil, true)
  end
end

function ResourceLibDataManager:IsResourceNew(resourceID, version)
  if resourceID and type(resourceID) == "number" and 0 < resourceID then
    if not version then
      local def = ItemDefCsv:get(resourceID)
      if def then
        version = def.Version
      end
    end
    if not InClickItemVersionTag(resourceID) and version ~= "" and self:IsShowNewItemTag(tonumber(version)) then
      return true
    end
  end
  return false
end

function ResourceLibDataManager:RemoveNewResourceTag(page, firstClassify, secondClassify, resourceID)
  if InCreateBackPackNewItemVersionTag(resourceID) then
    RemoveCreateBackPackNewItemVersionTag(resourceID)
    if page and firstClassify and self.m_newResCount[page][firstClassify] then
      self.m_newResCount[page][firstClassify][secondClassify] = self.m_newResCount[page][firstClassify][secondClassify] - 1
      self.m_msgHandler:dispatcher(SceneEditorResourceDef.event.refresh_listview_red)
    end
  end
end

function ResourceLibDataManager:DownloadCustomMusic(itemData)
  if not itemData then
    return
  end
  local resType = itemData.resType
  local isMidi
  if resType == CUSTOM_SOUND_TYPE then
    isMidi = false
  elseif resType == CUSTOM_MIDI_TYPE then
    isMidi = true
  end
  if isMidi == nil then
    return
  end
  local uuid = itemData.resourceID
  local fileName = tostring(uuid)
  if isMidi then
    local midiAudioInfo = GetInst("ResourceDataManager"):GetMidiItemById(uuid)
    if not midiAudioInfo or not midiAudioInfo.md5 then
      return
    end
    if midiAudioInfo.md5 and string.len(midiAudioInfo.md5) > 0 then
      fileName = midiAudioInfo.md5
    end
  end
  if not fileName or not uuid then
    return
  end
  if GetInst("ResourceDataManager"):IsInCustomAudioDownloadQueue(uuid) then
    return
  end
  ShowGameTipsWithoutFilter(GetS(33355))
  GetInst("ResourceDataManager"):AddDownloadCustomAudioQueue(uuid, fileName, function(userdata, val)
    if not (val == 0 and userdata and userdata.uuid) or not userdata.fileName then
      return
    end
    local downloadAudioUUid = userdata.uuid
    local downloadFileName = userdata.fileName
    local libData = self:GetLibraryData(self.define.LibraryType.RES)
    if not libData then
      return
    end
    if not libData[1] then
      return
    end
    local firstClassify = 14
    local classifyItemData = libData[1][firstClassify]
    if not classifyItemData then
      return
    end
    local downloadItem
    for _, audioData in ipairs(classifyItemData) do
      if audioData.resourceID == downloadAudioUUid then
        downloadItem = audioData
        break
      end
    end
    if not (downloadItem and downloadItem.fileName) or not downloadItem.resType then
      return
    end
    if downloadItem.resType ~= CUSTOM_MIDI_TYPE and downloadItem.resType ~= CUSTOM_SOUND_TYPE then
      return
    end
    local isMidi = downloadItem.resType == CUSTOM_MIDI_TYPE
    if self:IsAudioFileExist(downloadFileName, isMidi) then
      downloadItem.needDownload = false
      downloadItem.manage = SceneEditorResourceDef:GetManage(downloadItem)
      self.m_msgHandler:dispatcher(SceneEditorResourceDef.event.refish_single_itemview, downloadItem)
    end
  end, nil, isMidi)
end

function ResourceLibDataManager:IsAudioFileExist(fileName, isMidi)
  local path = GetInst("ResourceDataManager"):GetCustomAudioPathById(fileName)
  if isMidi then
    path = GetInst("ResourceDataManager"):GetMidiPathById(fileName)
  end
  if path and gFunc_isFileExist(path) then
    return true
  end
  return false
end

function ResourceLibDataManager:DealDataOnOpenResourcePool()
  if self.m_lastLibrary and self.m_lastLibrary ~= self.m_curLibrary then
    self.m_curLibrary = self.m_lastLibrary
  end
  self.m_lastLibrary = nil
  if self.m_backpackDataMgr then
    self.m_backpackDataMgr:LoadUserClientNewItemPro()
  end
  if self.m_resourceCenterDataMgr then
    if self.m_hasReloadData then
      self.m_reloadResourceDataState = false
      self.m_resourceCenterDataMgr:ReloadData()
      self:LoadResPrefab()
      self:LoadMapResData()
      self:LoadSidebarData()
      self:ClearDataByFirstClassifyID(2, 1, 10)
      self.m_pluginDataMgr:ReloadModPkgData(2)
      self.m_pluginDataMgr:LoadUploadMOdPkg()
      self:sortDataByFirstClassifyID(2, 1, 10)
    end
    self.m_hasReloadData = true
  end
end

function ResourceLibDataManager:DealDataOnCloseResourcePool()
  self.m_lastLibrary = self.m_curLibrary
  if self.m_backpackDataMgr then
    self.m_backpackDataMgr:SaveUserClientNewItemPro()
  end
end

function ResourceLibDataManager:ClearFirstClassifyDataBySourceId(libraryId, sourceId, sourceValue)
  local configDef = self:GetDataConfigDef(libraryId, sourceId, sourceValue or 0)
  if configDef then
    self:ClearDataByFirstClassifyID(libraryId, configDef.Page, configDef.FirstClassifyID)
  end
end

function ResourceLibDataManager:UpdateMapPluginPkgStatus(data)
  if data and self.m_resourceCenterDataMgr then
    local configDef = self.m_resourceCenterDataMgr:GetConfigDefByResType(MAP_MODEL_CLASS, PLUGIN_PACKAGE_TYPE)
    if configDef then
      local datas = self.m_data[configDef.Library][configDef.Page][configDef.FirstClassifyID]
      for _, value in ipairs(datas or {}) do
        if value.resourceKey == data.resourceKey then
          value.resourceStatus = data.resourceStatus
        end
      end
    end
  end
end

function ResourceLibDataManager:ClearLastBanItems()
  self.banItems = {}
end

function ResourceLibDataManager:SaveCurBanItem(banItemId)
  if banItemId == nil then
    return
  end
  table.sort(self.banItems)
  for index = 1, #self.banItems do
    if self.banItems == banItemId then
      return
    end
  end
  table.insert(self.banItems, banItemId)
end

function ResourceLibDataManager:GetLastBanItems()
  return self.banItems
end

function ResourceLibDataManager:GetSidebarFirstClassifyConfig()
  if self.m_hasLoadResData then
    local filter = {}
    if self.m_checkBlockState then
      filter = {
        [2] = true,
        [3] = true
      }
    else
      local gameType = GetInst("SceneEditorUIDataCenter"):GetGameType()
      if gameType and gameType == 2 then
        filter = {
          [16] = true
        }
      end
    end
    local libraryId = 1
    local page = 1
    if self.m_firstClassifyConfig[libraryId][page] then
      local tmp = self.m_firstClassifyConfig[libraryId][page]
      local config = {}
      for _, v in ipairs(tmp) do
        if v.classifyID and not filter[v.classifyID] and (v.classifyID < 5 or v.classifyID == SceneEditorResourceDef.firstClassType.object) then
          table.insert(config, v)
        end
      end
      return config
    end
  end
  return {}
end

function ResourceLibDataManager:GetSidebarFirstClassifyString(classifyID)
  if self.m_hasLoadResData then
    local config = self:GetSidebarFirstClassifyConfig()
    for _, v in pairs(config) do
      if v.classifyID == classifyID then
        return v.classifyString
      end
    end
  end
  return nil
end

function ResourceLibDataManager:GetSidebarSecondClassifyConfig(firstClassifyID)
  if self.m_hasLoadResData then
    local libraryId = 1
    local page = 1
    local classifyConfig = self.m_secondClassifyConfig[libraryId][page][firstClassifyID]
    if classifyConfig then
      return classifyConfig
    end
  end
  return {}
end

function ResourceLibDataManager:ChangeCheckBlockState(state)
  self.m_checkBlockState = state
  self:LoadSidebarData()
end

function ResourceLibDataManager:CheckBlockID(resourceID)
  if not self.m_checkBlockState then
    return true
  end
  if type(resourceID) ~= "number" then
    return false
  end
  if 0 < resourceID and resourceID <= 4095 or 90001 < resourceID and resourceID <= 524200 then
    return true
  end
  return false
end

function ResourceLibDataManager:LoadSidebarData()
  self.m_sidebarData = {}
  local filter = {}
  if self.m_checkBlockState then
    filter = {
      [2] = true,
      [3] = true
    }
  else
  end
  local libraryId = 1
  local page = 1
  if self.m_data[libraryId] and self.m_data[libraryId][page] then
    local tmp = self.m_data[libraryId][page]
    self.m_sidebarData[page] = {}
    for i, v in pairs(tmp) do
      if v and not filter[i] then
        self.m_sidebarData[page][i] = {}
        for j = 1, #v do
          if self:CheckBlockID(v[j].resourceID) and (v[j].firstClassify < 5 or v[j].firstClassify == SceneEditorResourceDef.firstClassType.object) then
            table.insert(self.m_sidebarData[page][i], v[j])
          end
        end
      end
    end
  end
end

function ResourceLibDataManager:LoadResPrefab()
  if not self.m_prefabDataMgr then
    self.m_prefabDataMgr = GetInst("PrefabDataManager")
  end
  self.m_prefabDataMgr:LoadData()
end

function ResourceLibDataManager:GetSidebarData()
  return self.m_sidebarData
end

function ResourceLibDataManager:GetSidebarFirstClassifyData(firstClassify)
  local data = self:GetSidebarData()
  local page = 1
  if data[page] and data[page][firstClassify] then
    return data[page][firstClassify]
  end
  return nil
end

function ResourceLibDataManager:GetSidebarSecondClassifyData(firstClassify, secondClassify)
  local data = self:GetSidebarFirstClassifyData(firstClassify)
  if data then
    local tmp = {}
    local count = #data
    for i = 1, count do
      local info = data[i]
      if info.secondClassify == secondClassify then
        table.insert(tmp, info)
      end
    end
    return tmp
  end
  return nil
end

function ResourceLibDataManager:GetSecondClassifyByResourceID(resourceID, libraryId)
  if IsDyeableBlockLua(resourceID) then
    resourceID = GetDefaultBlockId2(resourceID)
  end
  local itemDef = DefMgr:getItemDef(resourceID)
  if not itemDef then
    return nil, nil
  end
  local configDef = self:GetDataConfigDef(libraryId, 1, itemDef.ResType or 0)
  if configDef then
    local firstClassify = configDef.FirstClassifyID
    local page = configDef.Page
    libraryId = libraryId or self.m_curLibrary
    if self.m_DataIndex[libraryId][page][firstClassify][resourceID] then
      local index = self.m_DataIndex[libraryId][page][firstClassify][resourceID]
      if self.m_data[libraryId][page][firstClassify][index] then
        local data = self.m_data[libraryId][page][firstClassify][index]
        return data.secondClassify, firstClassify
      end
    end
  end
  return nil, nil
end

function ResourceLibDataManager:SetReloadResourceDataState(state)
  self.m_reloadResourceDataState = state
end

function ResourceLibDataManager:ReloadSidebarData()
  if self.m_reloadResourceDataState then
    self.m_reloadResourceDataState = false
    self.m_resourceCenterDataMgr:ReloadData()
    self:LoadMapResData()
    self:LoadSidebarData()
  end
end

function ResourceLibDataManager:GetBlockColorCacheWritePath()
  local uin = AccountManager:getUin() or get_default_uin()
  return "data/u" .. uin .. "blockcolorcache.plist"
end

function ResourceLibDataManager:SaveBlockColorCache()
end

function ResourceLibDataManager:LoadBlockColorCache()
  self.m_blockColorCache = {}
end

function ResourceLibDataManager:WriteFile(filepath, tabledata)
  if filepath and tabledata == nil then
    return
  end
  local jsonStr = JSON:encode(tabledata)
  gFunc_writeTxtFile(filepath, jsonStr)
end

function ResourceLibDataManager:ReadFile(filepath)
  local s_ = gFunc_readTxtFile(filepath)
  if s_ == "" then
    return false, nil
  end
  local ret, data = pcall(JSON.decode, JSON, s_)
  return ret, data
end

function ResourceLibDataManager:GetBlockCacheColor(blockid)
  local defaultColor = tonumber("ffffff", 16)
  if not self.m_blockColorCache then
    return defaultColor
  end
  local defaultid = GetDefaultBlockId2(blockid)
  if self.m_blockColorCache[defaultid] then
    local color = self.m_blockColorCache[defaultid].color or defaultColor
    return color
  else
    self.m_blockColorCache[defaultid] = {}
    self.m_blockColorCache[defaultid].isTriggerPalette = false
    self.m_blockColorCache[defaultid].color = defaultColor
  end
  return defaultColor
end

function ResourceLibDataManager:GetRealBlockColorID(blockid)
  if not self.m_blockColorCache then
    return blockid
  end
  local defaultColor = tonumber("ffffff", 16)
  local defaultid = GetDefaultBlockId2(blockid)
  if self.m_blockColorCache[defaultid] then
    local color = self.m_blockColorCache[defaultid].color or defaultColor
    local newBlockID = Color2BlockInfo(color, blockid)
    return newBlockID, color
  else
    self.m_blockColorCache[defaultid] = {}
    self.m_blockColorCache[defaultid].isTriggerPalette = false
    self.m_blockColorCache[defaultid].color = defaultColor
  end
  return blockid, defaultColor
end

function ResourceLibDataManager:CheckTriggerPalette(blockid, color)
  if not self.m_blockColorCache then
    return false
  end
  local defaultid = GetDefaultBlockId2(blockid)
  if self.m_blockColorCache[defaultid] and not self.m_blockColorCache[defaultid].isTriggerPalette then
    self.m_blockColorCache[defaultid].isTriggerPalette = true
    self:SaveBlockColorCache()
    return true
  end
  return false
end

function ResourceLibDataManager:UpdateBlockColor(blockid, color)
  if not self.m_blockColorCache then
    return blockid
  end
  local library_map = 1
  local library_res = 2
  local page = 1
  local firstClassifyID = 1
  local classifyID = 16
  local newBlockID = blockid
  local defaultid = GetDefaultBlockId2(blockid)
  if not self.m_blockColorCache[defaultid] then
    self.m_blockColorCache[defaultid] = {}
    self.m_blockColorCache[defaultid].isTriggerPalette = true
    self.m_blockColorCache[defaultid].color = tonumber("ffffff", 16)
  end
  local oldColor = self.m_blockColorCache[defaultid].color
  self.m_blockColorCache[defaultid].color = color
  local index = self.m_DataIndex[library_map][page][firstClassifyID][defaultid]
  if index then
    local data = self.m_data[library_map][page][firstClassifyID][index]
    local realColorBlockID, color = self:GetRealBlockColorID(blockid)
    newBlockID = realColorBlockID
    if realColorBlockID ~= blockid then
      local itemDef = DefMgr:getBlockDef(realColorBlockID)
      if itemDef then
        data.resourceID = realColorBlockID
        data.resourceName = itemDef.Name or data.resourceName
        data.resourceDesc = itemDef.Desc or data.resourceDesc
      end
    end
    data.colorValue = color
    self.m_msgHandler:dispatcher(SceneEditorResourceDef.event.refish_single_itemview, data)
    self:SaveBlockColorCache()
  end
  return newBlockID
end

function ResourceLibDataManager:UpdateResCustomModelType(fileName)
  if not fileName or fileName == "" then
    return
  end
  local datas = self.m_data[2][1][11]
  if datas then
    for k, v in pairs(datas) do
      if v.fileName == fileName then
        local ftype = v.fileType
        if ftype < 0 then
          local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(1, fileName, true)
          if fullyCustomModel then
            ftype = fullyCustomModel:getModelType()
          else
            local importCustomModel = ImportCustomModelMgr:findImportCustomModel(1, fileName)
            if importCustomModel then
              ftype = importCustomModel:getModelType()
            else
              local csmodel = CustomModelMgr:getCustomModel(1, fileName)
              if csmodel then
                ftype = csmodel:getModelType()
              else
                local actormodel = CustomModelMgr:findCustomActorModelData(1, fileName)
                if actormodel then
                  ftype = 10
                end
              end
            end
          end
          v.fileType = ftype
        end
      end
    end
  end
end

function TubesDefIdCallBack(type, defId, blockData)
  if type == 2 then
    local def = ModEditorMgr:getMonsterDefById(defId) or DefMgr:getMonsterDef(defId)
    if def and def.gamemod and def.CopyID > 0 then
      local count = def.gamemod:GetItemDefSize()
      for i = 1, count do
        local curDef = def.gamemod:GetItemDefByIndex(i - 1)
        if curDef.InvolvedID == def.ID then
          defId = curDef.ID
          break
        end
      end
    else
      defId = defId + 10000
    end
  end
  if IsDyeableBlockLua(defId) and blockData then
    local color = GetColorFromBlockInfo(defId, blockData)
    local newBlockID = GetInst("ResourceLibDataManager"):UpdateBlockColor(defId, color)
    if newBlockID then
      defId = newBlockID
    end
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
  if ctrl then
    if 0 < type and ctrl.JumpToTubesRes then
      if ctrl.SetTubesState then
        ctrl:SetTubesState(false)
      end
      local secondClassify, firstClassify = GetInst("ResourceLibDataManager"):GetSecondClassifyByResourceID(defId, 1)
      if secondClassify then
        ctrl:JumpToTubesRes(firstClassify, secondClassify, defId, true)
        local eventTb = {}
        eventTb.standby1 = defId
        GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_LIBRARY", "Complete", "click", eventTb)
      else
        ShowGameTipsWithoutFilter(GetS(300270))
      end
    elseif type == 0 and ctrl.OnTubesClickUp then
      ctrl:OnTubesClickUp(false)
    end
  end
end

function OnChangeResourceData()
  GetInst("ResourceLibDataManager"):SetReloadResourceDataState(true)
end

function ResourceLibDataManager:DelNoQuoteFilesInMap()
  if not WorldMgr then
    return
  end
  local itype = MAP_MODEL_CLASS
  local resType = CUSTOM_MODEL_TYPE
  local QuoteFiles = {}
  
  local function pushfile(filename)
    if not filename or filename == "" then
      return
    end
    if not QuoteFiles[filename] then
      QuoteFiles[filename] = 0
    end
    QuoteFiles[filename] = QuoteFiles[filename] + 1
  end
  
  local searchChildFile
  
  function searchChildFile(bonedata)
    if not bonedata then
      return
    end
    if bonedata.model ~= "" then
      pushfile(bonedata.model)
    end
    local icount = bonedata:getChildBoneDataNum()
    for i = 1, icount do
      searchChildFile(bonedata:getChildBoneDat(i - 1))
    end
  end
  
  local function addfilename(filename)
    if not filename or filename == "" then
      return
    end
    local customModel = CustomModelMgr:getCustomModel(itype, filename)
    if not customModel then
      local actorModelData = CustomModelMgr:findCustomActorModelData(itype, filename)
      if actorModelData and not actorModelData.leaveworlddel then
        pushfile(filename)
        local files = actorModelData:getQuoteFiles()
        files = utils.split(files, ",")
        if files then
          for s = 1, #files do
            pushfile(files[s])
          end
        end
      else
        local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(itype, filename, true)
        if fullyCustomModel and not fullyCustomModel:isLeaveWorldDel() then
          pushfile(filename)
          local bonum = fullyCustomModel:getBoneDataNum()
          for s = 1, bonum do
            local bonedata = fullyCustomModel:getBoneDataByIndex(s - 1)
            if bonedata then
              searchChildFile(bonedata)
            end
          end
        else
          local importCustomModel = ImportCustomModelMgr:findImportCustomModel(itype, filename)
          if importCustomModel then
            pushfile(filename)
          end
        end
      end
    elseif not customModel:isLeaveWorldDel() then
      pushfile(filename)
    end
  end
  
  local function removefilename(filename)
    if not filename or filename == "" then
      return false
    end
    local customModel = CustomModelMgr:getCustomModel(itype, filename)
    if not customModel then
      local actorModelData = CustomModelMgr:findCustomActorModelData(itype, filename)
      if actorModelData then
        actorModelData.leaveworlddel = true
        return true
      else
        local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(itype, filename, true)
        if fullyCustomModel and not fullyCustomModel:isLeaveWorldDel() then
          fullyCustomModel:setLeaveWorldDel(true)
          return true
        else
          local importCustomModel = ImportCustomModelMgr:findImportCustomModel(itype, filename)
          if importCustomModel then
            importCustomModel:setLeaveWorldDel(true)
            return true
          end
        end
      end
    else
      customModel:setLeaveWorldDel(true)
      return true
    end
    return false
  end
  
  local foldersNum = ResourceCenter:getResClassNum(itype, resType)
  for i = 0, foldersNum - 1 do
    local data = ResourceCenter:getClassInfo(itype, i, resType)
    local resNum = data:getModelNum()
    for j = 0, resNum - 1 do
      local filename = data:getModelName(j)
      addfilename(filename)
    end
  end
  local modpkgcount = ModMgr:getMapModCount()
  for ix = 1, modpkgcount do
    local modpkg = ModMgr:getMapModByIndex(ix - 1)
    if modpkg then
      local plcont = modpkg:GetItemDefSize()
      for s = 1, plcont do
        local def = modpkg:GetItemDefByIndex(s - 1)
        if def then
          addfilename(def.Model)
        end
      end
      plcont = modpkg:GetBlockDefSize()
      for s = 1, plcont do
        local def = modpkg:GetBlockDefByIndex(s - 1)
        if def then
          addfilename(def.Texture2)
        end
      end
      plcont = modpkg:GetMonsterDefSize()
      for s = 1, plcont do
        local def = modpkg:GetMonsterDefByIndex(s - 1)
        if def then
          addfilename(def.Model)
        end
      end
    end
  end
  local MAX_GAME_TEAMS = 7
  local gameRule = WorldMgr:getGameMakerManager()
  if gameRule then
    for i = 1, MAX_GAME_TEAMS do
      local modelName = gameRule:getPlayerBaseModelID(i)
      local ix = string.find(modelName, "_")
      if ix then
        local typename = string.sub(modelName, 1, ix - 1)
        local typeID = string.sub(modelName, ix + 1)
        if typename == "custom" or typename == "fullycustom" or typename == "importmodel" then
          addfilename(typeID)
        end
      end
    end
  end
  local owid = WorldMgr:getWorldId()
  local path = "data/w" .. owid .. "/custommodel"
  local DeleNoQuoteFile
  
  function DeleNoQuoteFile(tpath)
    local outlist = ScriptSupportCtrl:findFromDir(tpath)
    if outlist then
      for i = #outlist, 1, -1 do
        local filename = outlist[i].name
        local ix = string.find(filename, "%.")
        if ix then
          filename = string.sub(filename, 1, ix - 1)
        end
        if outlist[i].isdir then
          DeleNoQuoteFile(tpath .. "/" .. filename)
        elseif not QuoteFiles[filename] and string.find(filename, "%d") then
          local ret = removefilename(filename)
          if not ret then
            GetInst("UgcFileSystem"):DeleteFile(tpath .. "/" .. outlist[i].name)
          end
        end
      end
    end
  end
  
  DeleNoQuoteFile(path)
end
