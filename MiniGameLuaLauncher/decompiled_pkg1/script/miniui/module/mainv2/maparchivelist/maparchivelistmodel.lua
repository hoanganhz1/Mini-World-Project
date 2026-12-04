local MapArchiveListModel = Class("MapArchiveListModel", ClassList.UIBaseModel)

function MapArchiveListModel:Create(param)
  return ClassList.MapArchiveListModel.new(param)
end

function MapArchiveListModel:ctrl_Init(param)
  self.define = {}
  self.define.defaultText = "default"
  self.define.TOP_SELECTED_CLASSIFY = {
    MY_ALL = "MY_ALL",
    MY_DOWNLOAD = "MY_DOWNLOAD",
    MY_HISTORY = "MY_HISTORY",
    MY_FAVORITES = "MY_FAVORITES",
    MY_DOWNLOAD_AND_ALL = "MY_DOWNLOAD_AND_ALL"
  }
  self.define.TOP_SELECTED_CARDID = {
    MY_ALL = "MyMap",
    MY_DOWNLOAD = "DownloadMap",
    MY_HISTORY = "HistoryMap",
    MY_FAVORITES = "CollectionMap",
    MY_DOWNLOAD_AND_ALL = "DownloadAndMyMap"
  }
  self.define.SUB_TAB_CLASSIFY = {
    ALL = "ALL",
    NOT_UPLOAD = "NOT_UPLOAD",
    UPLOADED = "UPLOADED",
    HISTORY = "HISTORY",
    DOWNLOAD = "DOWNLOAD",
    FAVORITES = "FAVORITES",
    ABNORMAL = "ABNORMAL",
    POPULAR = "POPULAR",
    DOWNLOAD_AND_MY = "DOWNLOAD_AND_MY"
  }
  self.define.SUB_TAB_LabelId = {
    ALL = 1,
    NOT_UPLOAD = 2,
    UPLOADED = 3,
    ABNORMAL = 4,
    DOWNLOAD = 1,
    POPULAR = 2,
    HISTORY = 1,
    FAVORITES = 1
  }
  self.define.StatusTextDic = {}
  self.define.StatusEnum = {}
  self.define.MAP_STATUS_CONTENT = {
    {
      filterType = "ALL",
      cID = "MINI_ARCHIVEMAP_MYMAP_1",
      oID = "StatusContentCard",
      isStandby = true
    },
    {
      filterType = "NOT_UPLOAD",
      cID = "MINI_ARCHIVEMAP_MYMAP_2",
      oID = "StatusContentCard",
      isStandby = false
    },
    {
      filterType = "UPLOADED",
      cID = "MINI_ARCHIVEMAP_MYMAP_3",
      oID = "StatusContentCard",
      isStandby = true
    },
    {
      filterType = "ABNORMAL",
      cID = "MINI_ARCHIVEMAP_MYMAP_4",
      oID = "StatusContentCard",
      isStandby = false
    },
    {
      filterType = "DOWNLOAD",
      cID = "MINI_ARCHIVEMAP_DOWNLOADMAP_1",
      oID = "SmallContentCard",
      isStandby = false
    },
    {
      filterType = "HISTORY",
      cID = "MINI_ARCHIVEMAP_HISTORYMAP_1",
      oID = "SmallContentCard",
      isStandby = false
    },
    {
      filterType = "FAVORITES",
      cID = "MINI_ARCHIVEMAP_COLLECTMAP_1",
      oID = "SmallContentCard",
      isStandby = false
    }
  }
  self.define.WoldChange = false
  self.bFirstShow = true
  self.bPullingPopularMapList = false
  self.define.ClickButtonEvent = {
    CreateMap = "CreateMap",
    CloseArchive = "CloseArchive"
  }
  self.define.worldTypeTable = {
    [2] = {
      nameID = 418,
      normalIcon = "icon_adv_mini"
    },
    [3] = {
      nameID = 419,
      normalIcon = "icon_create_mini"
    },
    [4] = {
      nameID = 420,
      normalIcon = "icon_battle_mini"
    },
    [5] = {
      nameID = 421,
      normalIcon = "icon_elec_mini"
    },
    [6] = {
      nameID = 422,
      normalIcon = "icon_puzzle_mini"
    },
    [7] = {
      nameID = 423,
      normalIcon = "icon_run_mini"
    },
    [8] = {
      nameID = 3027,
      normalIcon = "icon_other_mini"
    }
  }
end

function MapArchiveListModel:Init(param)
  self:ctrl_Init(param)
  self.data = {}
  self.data.SearchSelectedMapOwid = ""
  self.data.SearchSelectedRoomOwUin = 0
  self.data.LobbyFrame_FirstShow = true
  self.data.MainFilterType = self.define.TOP_SELECTED_CLASSIFY.MY_ALL
  self.data.SubFilterType = self.define.SUB_TAB_CLASSIFY.ALL
  self.data.MapArchiveListData = {}
  self.data.reqFavoriousMapList = {}
  self.data.reqHistoryMapList = {}
  self.data.reqPopularMapList = {}
  self.data.MyAllMapArchiveListData = {}
  self.data.NotUpLoadMapArchiveList = {}
  self.data.UpLoadedMapArchiveList = {}
  self.data.DownLoadMapArchiveList = {}
  self.data.PopularMapArchiveList = {}
  self.data.FavoritesMapArchiveList = {}
  self.data.HistoryMapArchiveList = {}
  self.data.AbnormalMapArchiveList = {}
  self.data.DownloadAndMyMapArchiveList = {}
  self.data.GuideStep = 0
  self.data.downloadMapNums = 0
  self.data.recommandMapNums = 0
  self.data.PopularMapArchiveListMaxLength = 200
  self.topTagsConfig = {
    {
      name = "ALL",
      stringid = 3820,
      iconUrl = "ui://mainv2maparchivelist/image/icon_all_h"
    },
    {
      name = "MINE",
      stringid = 16206,
      iconUrl = "ui://mainv2maparchivelist/image/icon_mine_h"
    },
    {
      name = "DOWNLOAD",
      stringid = 3123,
      iconUrl = "ui://mainv2maparchivelist/image/icon_download_h"
    }
  }
  self.uploadProgressData = {}
end

function MapArchiveListModel:MapArchiveListChanged()
  self.data.MapArchiveListData = GetInst("lobbyDataManager"):GetArchiveListData()
end

function MapArchiveListModel:SetSearchSelectedMapOwid(mapOwid)
  self.data.SearchSelectedMapOwid = mapOwid
end

function MapArchiveListModel:GetSearchSelectedMapOwid()
  return self.data.SearchSelectedMapOwid
end

function MapArchiveListModel:SetSearchSelectedRoomOwUin(roomOwUin)
  self.data.SearchSelectedRoomOwUin = roomOwUin
end

function MapArchiveListModel:GetSearchSelectedRoomOwUin()
  return self.data.SearchSelectedRoomOwUin
end

function MapArchiveListModel:SetLobbyFrameShowFlag(showFlag)
  self.data.LobbyFrame_FirstShow = showFlag
end

function MapArchiveListModel:GetLobbyFrameShowFlag()
  return self.data.LobbyFrame_FirstShow
end

function MapArchiveListModel:SetMainnFilterType(mainFilter)
  self.data.MainFilterType = mainFilter
end

function MapArchiveListModel:GetMainFilterType()
  return self.data.MainFilterType
end

function MapArchiveListModel:SetSubFilterType(subFilter)
  self.data.SubFilterType = subFilter
end

function MapArchiveListModel:GetSubFilterType()
  return self.data.SubFilterType
end

function MapArchiveListModel:GetDownloadMapNums()
  return self.data.downloadMapNums
end

function MapArchiveListModel:AddDownloadMapNums()
  self.data.downloadMapNums = self.data.downloadMapNums + 1
end

function MapArchiveListModel:ClearDownloadMapNums()
  self.data.downloadMapNums = 0
end

function MapArchiveListModel:CheckDataIsValid()
  local archdata = self.data.MapArchiveListData
  if not archdata or not next(archdata) then
    self.data.MapArchiveListData = GetInst("lobbyDataManager"):GetArchiveListData()
  end
end

function MapArchiveListModel:GetArchiveListDataByFilterType(FilterType, bForceRefresh)
  DebugMapArchiveLog("====MapArchiveListModel:GetArchiveListDataByFilterType====", FilterType, bForceRefresh)
  print("Refresh ", gDebugTraceback())
  if FilterType == self.define.SUB_TAB_CLASSIFY.ALL then
    if bForceRefresh ~= false then
      self:CheckDataIsValid()
    end
    return self:GetMyAllArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.DOWNLOAD then
    if bForceRefresh ~= false then
      self:CheckDataIsValid()
    end
    return self:GetDownLoadArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.DOWNLOAD_AND_MY then
    return self:GetDownloadAndMyArchiveMapListData(bForceRefresh)
  end
end

function MapArchiveListModel:AddPopularArchiveMapListData(bForceRefresh)
  local temp = self.data.PopularMapArchiveList
  for i = 1, #temp do
    table.insert(self.data.PopularMapArchiveList, temp[1])
  end
end

function MapArchiveListModel:GetCanCleanMap()
  self.canCleanMap = {}
  local mapListData = self:GetDownLoadArchiveMapListData()
  for i, v in ipairs(mapListData) do
    local serMapInfo = AccountManager:findWorldDesc(v.worldid)
    if serMapInfo.openpushtype < 3 then
      table.insert(self.canCleanMap, v)
    end
  end
  return self.canCleanMap
end

function MapArchiveListModel:OnCleanDownloadMap()
  print("invoke OnCleanDownloadMap")
  local archiveMapDataList = self:GetArchiveListDataByFilterType(self.define.SUB_TAB_CLASSIFY.DOWNLOAD)
  local addTable = GetCleanedMapData()
  local worldList = AccountManager:getMyWorldList()
  local worldNum = worldList:getNumWorld()
  for i, v in ipairs(archiveMapDataList) do
    print("find world id is ", v.worldid)
    local worldInfo = AccountManager:findWorldDesc(v.worldid)
    if tonumber(v.worldid) == tonumber(worldInfo.worldid) then
      local saveMapInfo = {
        name = worldInfo.name,
        worldtype = worldInfo.worldtype,
        worldname = worldInfo.worldname,
        multilangname = worldInfo.multilangname,
        mapowneruin = worldInfo.mapowneruin,
        maprealowneruin = worldInfo.maprealowneruin,
        OpenCode = worldInfo.OpenCode,
        cloudServerID = worldInfo.cloudServerID,
        fromowid = worldInfo.fromowid,
        open = worldInfo.open,
        openpushtype = worldInfo.openpushtype,
        gameLabel = worldInfo.gameLabel,
        OpenSvr = worldInfo.OpenSvr,
        fileSize = CalcWorldSizeWithCache(worldInfo)
      }
      v.saveMapInfo = table2json(saveMapInfo)
      table.insert(addTable, v)
    end
  end
  SetCleanedMapData(addTable)
end

function MapArchiveListModel:getSaveCleanData()
  return GetCleanedMapData()
end

function MapArchiveListModel:GetMyAllArchiveMapListData(bForceRefresh)
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.MyAllMapArchiveListData = GetInst("lobbyDataManager"):GetMyAllArchiveMapListDataNew()
    for index, item in ipairs(self.data.MyAllMapArchiveListData) do
      item.index = index
      if gCurrentSelectWorldId == item.worldid then
        GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
      end
      item.FilterType = self.define.SUB_TAB_CLASSIFY.ALL
    end
  end
  self.data.MyAllMapArchiveListData = GetInst("lobbyDataManager"):SortByHistory(self.data.MyAllMapArchiveListData)
  return self.data.MyAllMapArchiveListData
end

function MapArchiveListModel:GetDownLoadArchiveMapListData(bForceRefresh)
  print("====MapArchiveListModel:GetDownLoadArchiveMapListData====")
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.DownLoadMapArchiveList = GetInst("lobbyDataManager"):GetDownLoadArchiveMapListDataNew()
  end
  for index, item in ipairs(self.data.DownLoadMapArchiveList) do
    item.index = index
    if gCurrentSelectWorldId == item.worldid then
      GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
    end
    item.FilterType = self.define.SUB_TAB_CLASSIFY.DOWNLOAD
  end
  print("self.data.DownLoadMapArchiveList:", TableToStr(self.data.DownLoadMapArchiveList))
  return self.data.DownLoadMapArchiveList
end

function MapArchiveListModel:GetDownloadAndMyArchiveMapListData(bForceRefresh)
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.DownloadAndMyMapArchiveList = {}
    local downloadMaps = self:GetDownLoadArchiveMapListData(bForceRefresh)
    local myMaps = self:GetMyAllArchiveMapListData(bForceRefresh)
    for i = 1, #downloadMaps do
      table.insert(self.data.DownloadAndMyMapArchiveList, downloadMaps[i])
    end
    for i = 1, #myMaps do
      table.insert(self.data.DownloadAndMyMapArchiveList, myMaps[i])
    end
  end
  for index, item in ipairs(self.data.DownloadAndMyMapArchiveList) do
    item.index = index
    if gCurrentSelectWorldId == item.worldid then
      GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
    end
  end
  self.data.DownloadAndMyMapArchiveList = GetInst("lobbyDataManager"):SortByHistory(self.data.DownloadAndMyMapArchiveList)
  return self.data.DownloadAndMyMapArchiveList
end

function MapArchiveListModel:GetTopTagsConfig()
  return self.topTagsConfig
end

function MapArchiveListModel:GetTopTagsConfigNum()
  return #self.topTagsConfig
end

function MapArchiveListModel:IsDownLoadMapArchive(worldInfo)
  return GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
end

function MapArchiveListModel:MakeMapCellData(idx, dataList)
  local itemData = dataList[idx]
  if not itemData then
    DebugMapArchiveLog("UpdateMapCell fail, data is null")
    return
  end
  local itemIndex = itemData.index
  local worldDesc
  if itemData.saveMapInfo then
    worldDesc = json2table(itemData.saveMapInfo)
  else
    worldDesc = AccountManager:findWorldDesc(itemData.worldid)
  end
  print("get worldDesc is ", worldDesc)
  local serMapInfo
  if not worldDesc then
    print("mapservice.mapInfoCache is ", mapservice.mapInfoCache)
    serMapInfo = mapservice.mapInfoCache[itemData.worldid]
    if not serMapInfo then
      print("map info is nil ", itemData.worldid)
      return
    end
  end
  local dataForShow = {}
  local worldid = worldDesc.worldid
  local gamelabel = worldDesc.gameLabel
  local worldtype = worldDesc.worldtype
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local nameText = worldDesc.worldname
  dataForShow.nameText = ReplaceFilterString(nameText)
  self:MakeMapTagData(dataForShow, worldDesc)
  local worldid = itemData.worldid
  local imgPath = string.format("data/w%s/thumb.png_", worldid)
  local mapInfo = mapservice.mapInfoCache[worldid]
  local cache_file_path1, cache_file_path2 = "", ""
  if mapInfo then
    if mapInfo.download_thumb_url and #mapInfo.download_thumb_url >= 10 then
      cache_file_path1 = mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(mapInfo.download_thumb_url)
    end
    cache_file_path2 = mapservice.downloadThumbnailRoot .. mapInfo.download_thumb_md5 .. ".png_"
  end
  if dataForShow.tagStatusEnum == MapStatusEnum.BAN or dataForShow.tagStatusEnum == MapStatusEnum.APPEAL then
    dataForShow.imgPath = "ui/snap_jubao.png"
  elseif gFunc_isStdioFileExist(imgPath) then
    dataForShow.imgPath = imgPath
  elseif cache_file_path1 ~= "" and gFunc_isStdioFileExist(cache_file_path1) then
    dataForShow.imgPath = cache_file_path1
  elseif cache_file_path2 ~= "" and gFunc_isStdioFileExist(cache_file_path2) then
    dataForShow.imgPath = cache_file_path2
  else
    dataForShow.imgPath = "ui/snap_empty.png"
  end
  local mapFileSize = worldDesc.fileSize
  local openpushtype = worldDesc.openpushtype
  if openpushtype < 3 and not itemData.saveMapInfo then
    mapFileSize = self:GetRecordMapSizeWithoutZip(worldid)
    if not mapFileSize then
      mapFileSize = CalcWorldSizeWithCache(worldDesc)
      self:RecordMapSizeWithoutZip(worldid, mapFileSize)
    end
  end
  mapFileSize = mapFileSize or -1
  if 0 < mapFileSize then
    dataForShow.mapSizeTxt = string.format("%0.2f", mapFileSize / 1048576) .. "M"
  else
    dataForShow.mapSizeTxt = ""
  end
  self:MakeMapTypeData(dataForShow, worldDesc)
  local selectedIndex = GetInst("lobbyDataManager"):GetCurSelectedArchiveIndex()
  if selectedIndex == itemIndex then
    dataForShow.selectBGVisible = true
  else
    dataForShow.selectBGVisible = false
  end
  print("\229\156\176\229\155\190\230\168\161\229\188\143\229\155\190\230\160\135")
  if opencode == 1 then
    dataForShow.opencode = true
  else
    dataForShow.opencode = false
  end
  print("\229\164\132\231\144\134\230\143\146\228\187\182\229\155\190\230\160\135\230\152\190\231\164\186")
  dataForShow.mod = false
  if not itemData.saveMapInfo then
    if AccountManager:isExistMod(worldid) then
      dataForShow.mod = true
    else
      dataForShow.mod = false
    end
  end
  dataForShow.material = false
  local materialType = 0
  local materialUUID = ""
  if not itemData.saveMapInfo then
    materialUUID, materialType = AccountManager:GetNotDefaultModMaterialUUID(worldid, materialUUID, materialType)
    if materialUUID == "" then
      dataForShow.material = false
    elseif isTutorialMap or mapowneruin ~= AccountManager:getUin() or materialType == 0 then
      dataForShow.material = false
    else
      dataForShow.material = true
    end
  end
  print("\229\164\132\231\144\134\230\157\144\232\180\168\229\140\133\230\152\190\231\164\186\231\155\184\229\133\179")
  dataForShow.videoMode = false
  if worldDesc.worldtype == 9 and GetRecordPkgManager():canRecordVideo() then
    dataForShow.videoMode = true
  end
  dataForShow.useTemp = worldDesc.TempType
  dataForShow.download = worldDesc.openpushtype < 3
  dataForShow.worldid = worldDesc.worldid
  dataForShow.downloadIconShow = itemData.FilterType == self.define.SUB_TAB_CLASSIFY.DOWNLOAD
  return dataForShow
end

function MapArchiveListModel:MakeMapTypeData(dataForShow, worldDesc)
  local gamelabel = worldDesc.gameLabel
  local worldtype = worldDesc.worldtype
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local worldid = worldDesc.worldid
  local wordTypeTable = GetInst("MapKindMgr"):GetMapKinds(1, 1)
  if gamelabel == 0 or worldtype == 9 then
    gamelabel = GetLabel2Owtype(worldtype)
    DebugMapArchiveLog("spec change worldtype", worldtype)
    DebugMapArchiveLog("change gamelabel ", worldDesc.gameLabel, " to", gamelabel)
  end
  if wordTypeTable and gamelabel and wordTypeTable[gamelabel] then
    local pngName = ""
    if type(wordTypeTable[gamelabel].iconName) == "string" then
      pngName = string.gsub(wordTypeTable[gamelabel].iconName, ".png", "")
    end
    dataForShow.mapKindIconUrl = "ui://mainv2maparchivelist/image/" .. pngName
    dataForShow.mapKindNameText = GetS(wordTypeTable[gamelabel].nameId)
  else
    DebugMapArchiveLog("error!!! cannot find kindtype ", gamelabel, worldtype, worldDesc.worldid)
  end
  if mapowneruin == maprealowneruin then
    if IsNewbieWorld(worldid) then
      dataForShow.mapKindNameText = GetS(418)
      dataForShow.mapKindIconUrl = "ui://mainv2maparchivelist/image/icon_adv_mini"
    elseif worldtype == g_WorldType.OWTYPE_GAMEMAKER then
      dataForShow.mapKindNameText = GetS(3807)
    elseif worldtype == g_WorldType.OWTYPE_GAMEMAKER_RUN and worldDesc.gameLabel == 0 then
      dataForShow.mapKindNameText = GetS(3806)
    end
  end
end

function MapArchiveListModel:MakeMapTagData(dataForShow, worldDesc)
  local worldid = worldDesc.worldid
  local worldtype = worldDesc.worldtype
  local worldname = worldDesc.worldname
  local multilangname = worldDesc.multilangname
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local translate_currentlang = get_game_lang()
  local opencode = worldDesc.OpenCode
  local cloudserverid = worldDesc.cloudServerID
  local fromowid = worldDesc.fromowid
  local worldopen = worldDesc.open
  local openpushtype = worldDesc.openpushtype
  local gamelabel = worldDesc.gameLabel
  local opensvr = worldDesc.OpenSvr
  local mapFileSize = worldDesc.fileSize
  local env_ = get_game_env()
  local isDownLoadMap = maprealowneruin ~= 0 and maprealowneruin ~= 1 and mapowneruin ~= maprealowneruin
  local tagStatusText = ""
  local tagStatusEnum = MapStatusEnum.UNUPLOAD
  local tagIsShow = false
  local tagTextUV
  local tagNameText = ""
  local textureHuiresXmlStr = "ui/mobile/texture0/common.xml"
  local textureHuiresXmlText = textureHuiresXmlStr
  tagNameText = tagStatusText
  print("\233\187\152\232\174\164tag\232\131\140\230\153\175\229\146\140tag\231\154\132\230\150\135\229\173\151\233\154\144\232\151\143")
  local cid = worldid
  local standby1 = 0
  if not isDownLoadMap then
    if 0 < worldopen then
      textureHuiresXmlText = textureHuiresXmlStr
      if worldopen == 1 then
        tagStatusText = GetS(25807)
        tagStatusEnum = MapStatusEnum.UPLOADED
        tagNameText = tagStatusText
        tagTextUV = "label_information_green"
        standby1 = 2
      elseif worldopen == 2 then
        tagStatusText = GetS(13208)
        tagStatusEnum = MapStatusEnum.SAVED
        tagNameText = tagStatusText
        tagTextUV = "label_information_bg"
        standby1 = 1
      end
      tagIsShow = true
    end
    local checkid = fromowid
    if checkid == 0 then
      checkid = worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
    local mapAppealStatus = MapAppealStatus(checkid)
    if worldopen ~= 0 then
      if mapIsBreakLaw == 2 then
        tagStatusText = GetS(32042)
        tagStatusEnum = MapStatusEnum.BAN
        textureHuiresXmlText = textureHuiresXmlStr
        tagTextUV = "label_information_grey"
        standby1 = 7
        tagNameText = tagStatusText
        tagIsShow = true
      elseif opensvr == 4 or opensvr == 14 then
        textureHuiresXmlText = textureHuiresXmlStr
        tagTextUV = "label_information_red"
        tagStatusText = GetS(16266)
        tagStatusEnum = MapStatusEnum.APPEAL
        standby1 = 5
        tagNameText = tagStatusText
        tagIsShow = true
      end
    end
    if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 2 then
      textureHuiresXmlText = textureHuiresXmlStr
      tagTextUV = "label_information_share"
      tagStatusText = GetS(25811)
      tagStatusEnum = MapStatusEnum.CANMODIFY
      tagNameText = tagStatusText
      tagIsShow = true
      standby1 = 3
    end
    if not (not (env_ < 10) or worldopen ~= 1 or isDownLoadMap) and opensvr == 9 or worldopen ~= 0 and (mapIsBreakLaw == 1 or mapAppealStatus == 0) then
      textureHuiresXmlText = textureHuiresXmlStr
      tagTextUV = "label_information_download"
      tagStatusText = GetS(10656)
      tagStatusEnum = MapStatusEnum.RE_EXAMINE
      tagNameText = tagStatusText
      tagIsShow = true
      standby1 = 4
    end
    if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 0 then
      textureHuiresXmlText = textureHuiresXmlStr
      tagTextUV = "label_information_purple"
      tagStatusText = GetS(20309)
      tagStatusEnum = MapStatusEnum.REVIEW
      tagNameText = tagStatusText
      tagIsShow = true
      standby1 = 6
    end
  end
  print("\230\149\176\230\141\174\229\159\139\231\130\185 1 \232\129\148\230\156\186\231\187\188\229\144\136\229\134\133\229\174\185 \229\156\176\229\155\190\229\134\133\229\174\185\229\141\161 view")
  print("\228\184\138\230\138\165")
  print("isDownLoadMap")
  if isDownLoadMap then
    tagIsShow = false
    tagStatusEnum = MapStatusEnum.DOWNLOAD
  end
  dataForShow.tagTextUV = tagTextUV
  dataForShow.textureHuiresXmlText = textureHuiresXmlText
  dataForShow.tagIsShow = tagIsShow
  dataForShow.tagStatusText = tagStatusText
  dataForShow.tagStatusEnum = tagStatusEnum
end

function MapArchiveListModel:SaveCurSelectedCellStatus(worldid)
  local status = self.define.StatusTextDic[worldid]
  if not status then
    local worldInfo = AccountManager:findWorldDesc(worldid)
    if worldInfo then
      if worldid == worldInfo.fromowid then
        status = self.define.StatusTextDic[worldInfo.worldid]
      else
        status = self.define.StatusTextDic[worldInfo.fromowid]
      end
      if not status then
        print("====statua is null========")
        status = {}
      end
    end
  end
  GetInst("lobbyDataManager"):SetMapArchiveStatus(status)
end

function MapArchiveListModel:RecordCellStatusDic(worldid, dataTable)
  self.define.StatusTextDic[tonumber(worldid)] = dataTable
end

function MapArchiveListModel:GetWorldTypeTable()
  return self.define.worldTypeTable
end

function MapArchiveListModel:SetCurArchiveListData(data)
  self.curArchiveListData = data
end

function MapArchiveListModel:GetCurArchiveListData()
  return self.curArchiveListData
end

function MapArchiveListModel:GetIndexInCurArchiveListData(wid)
  if self.curArchiveListData and next(self.curArchiveListData) then
    for index, value in ipairs(self.curArchiveListData) do
      if value.worldid == wid then
        return index
      end
    end
  end
  return 0
end

function MapArchiveListModel:MakeUploadAndDownloadProgressData(owid)
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo ~= nil then
    local isMyMapArchive = GetInst("lobbyDataManager"):IsMyOwnMapArchive(worldInfo)
    local showProgressBar = false
    local progressValue = 0
    if isMyMapArchive then
      if worldInfo.openpushtype == OPENPUSH_DOWNLOADING then
        progressValue = 1 * worldInfo.openpushprocess
      elseif worldInfo.openpushtype == OPENPUSH_UPLOADING then
        progressValue = 1 * worldInfo.openpushprocess
        showProgressBar = true
      elseif worldInfo.openpushtype == OPENPUSH_UPLOAD_PAUSED then
        progressValue = 0.68 * worldInfo.openpushprocess
        showProgressBar = true
      elseif worldInfo.open == 0 then
        if worldInfo.openpushtype == OPENPUSH_CLEAR or worldInfo.openpushtype == OPENPUSH_EMPTYWORLD then
          showProgressBar = false
        end
      elseif 0 <= worldInfo.open and (worldInfo.open == 2 or worldInfo.openpushtype == OPENPUSH_CLEAR or worldInfo.openpushtype == OPENPUSH_EMPTYWORLD) then
        showProgressBar = false
        progressValue = 100
      end
    end
    self.uploadProgressData[owid] = {showProgressBar = showProgressBar, progressValue = progressValue}
    return true, self.uploadProgressData[owid]
  else
  end
  return false
end

function MapArchiveListModel:GetUploadAndDownloadProgressData(owid)
  return self.uploadProgressData[owid]
end

function MapArchiveListModel:RecordMapSizeWithoutZip(owid, size)
  if not self.allMapSize then
    self.allMapSize = {}
  end
  self.allMapSize[owid] = size
end

function MapArchiveListModel:GetRecordMapSizeWithoutZip(owid)
  return nil
end
