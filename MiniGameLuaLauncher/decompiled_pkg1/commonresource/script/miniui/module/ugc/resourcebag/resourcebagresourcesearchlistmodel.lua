local ResourceBagResourceSearchListModel = ClassEx("ResourceBagResourceSearchListModel")

function ResourceBagResourceSearchListModel:Create(param)
  return ClassList.ResourceBagResourceSearchListModel.new(param)
end

function ResourceBagResourceSearchListModel:Init(param)
end

function ResourceBagResourceSearchListModel:InitData()
  self.libraryItemDataList = {}
  self.libraryItemNameList = {}
  self.libraryItemDescList = {}
  self.recentSearchList = {}
  self.SearchResult = {}
  self.curStyleIndex = 1
  self.curSecondClassifyID = 1
  self.bIsShow = false
end

function ResourceBagResourceSearchListModel:GetCurSecondClassifyID()
  return self.curSecondClassifyID
end

function ResourceBagResourceSearchListModel:SetSecondClassifyID(classifyID)
  self.curSecondClassifyID = classifyID
end

function ResourceBagResourceSearchListModel:SetIsShow(bShow)
  self.bIsShow = bShow
end

function ResourceBagResourceSearchListModel:GetIsShow()
  return self.bIsShow
end

function ResourceBagResourceSearchListModel:RefreshSearchList()
  self.libraryItemDataList = {}
  self.libraryItemNameList = {}
  self.libraryItemDescList = {}
  local libraryData = GetInst("ResourceLibDataManager"):GetSidebarData()
  if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
    libraryData = self:FilterData(libraryData)
  end
  for page, pageList in ipairs(libraryData) do
    self.libraryItemDataList[page] = {}
    self.libraryItemNameList[page] = {}
    self.libraryItemDescList[page] = {}
    for fcID, fcList in pairs(pageList) do
      self.libraryItemDataList[page][fcID] = {}
      self.libraryItemNameList[page][fcID] = {}
      self.libraryItemDescList[page][fcID] = {}
      for i, data in ipairs(fcList) do
        if data.firstClassify ~= SceneEditorResourceDef.firstClassType.object then
          self.libraryItemDataList[page][fcID][data.resourceID] = data
          self.libraryItemNameList[page][fcID][data.resourceID] = data.resourceName
          self.libraryItemDescList[page][fcID][data.resourceID] = data.resourceDesc
        end
      end
    end
  end
end

function ResourceBagResourceSearchListModel:GetDataList()
  return self.libraryItemDataList
end

function ResourceBagResourceSearchListModel:GetNameList()
  return self.libraryItemNameList
end

function ResourceBagResourceSearchListModel:GetDescList()
  return self.libraryItemDescList
end

function ResourceBagResourceSearchListModel:FilterData(libraryData)
  local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
  if libraryData[1] and params and params.menufilter then
    local data = {}
    local pageData = {}
    data[1] = pageData
    for i = 1, #libraryData[1] do
      if params.menufilter[i] then
        local tb = {}
        if params.menufilter[i] == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL then
          for j = 1, #libraryData[1][i] do
            tb[j] = copy_table(libraryData[1][i][j])
            if i == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ACTOR_EGG then
              self.model:ChangEggDataToActor(tb[j])
            end
          end
        else
          for j = 1, #libraryData[1][i] do
            if params.menufilter[i][libraryData[1][i][j].secondClassify] then
              local td = copy_table(libraryData[1][i][j])
              table.insert(tb, td)
              if i == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ACTOR_EGG then
                self.model:ChangEggDataToActor(td)
              end
            end
          end
        end
        table.insert(pageData, tb)
      end
    end
    return data
  end
  return libraryData
end

function ResourceBagResourceSearchListModel:InitAllTagList()
  self.officalTagCsvDef = {
    {
      name = "\230\164\141\231\137\169",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 11
    },
    {
      name = "\233\163\159\231\137\169",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 12
    },
    {
      name = "\233\165\178\230\150\153",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 13
    },
    {
      name = "\231\148\181\232\183\175",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 22
    },
    {
      name = "\229\174\182\229\133\183",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 32
    }
  }
  self.officalTagCsvDef[1].name = GetS(100009)
  self.officalTagCsvDef[2].name = GetS(100007)
  self.officalTagCsvDef[3].name = GetS(100008)
  self.officalTagCsvDef[4].name = GetS(100017)
  self.officalTagCsvDef[5].name = GetS(100013)
  local list = getkv("ResourceBagResourceSearchListView_records") or {}
  self.recentSearchList = {}
  for key, value in pairs(list) do
    self.recentSearchList[key] = {
      name = value.name,
      isOfficalTag = value.isOfficalTag
    }
  end
end

function ResourceBagResourceSearchListModel:GetOfficalTagCsvDef()
  return self.officalTagCsvDef
end

function ResourceBagResourceSearchListModel:GetRecentSearchList()
  return self.recentSearchList
end

function ResourceBagResourceSearchListModel:ClearRecentSearchList()
  self.recentSearchList = {}
  setkv("SEResourceSearch_records", self.recentSearchList)
end

function ResourceBagResourceSearchListModel:AddRecentSearchTag(text, tagState)
  if not self.recentSearchList then
    self.recentSearchList = {}
  end
  for index, value in ipairs(self.recentSearchList) do
    if value.name == text and value.isOfficalTag == self.OfficalTagSearch then
      return
    end
  end
  table.insert(self.recentSearchList, 1, {
    name = text,
    isOfficalTag = self.OfficalTagSearch
  })
  if #self.recentSearchList > 10 then
    self.recentSearchList[11] = nil
  end
  setkv("ResourceBagResourceSearchListView_records", self.recentSearchList)
end

function ResourceBagResourceSearchListModel:SetSearchResult(resList)
  self.SearchResult.fcList = {}
  if table.num_pairs(resList.FirstClassifyList) > 0 then
    local config = {}
    config.classifyString = GetS(3930)
    config.page = 0
    config.classifyID = 0
    config.dataList = {}
    table.insert(self.SearchResult.fcList, config)
  end
  for key, value in pairs(resList.FirstClassifyList) do
    local tx = GetInst("ResourceLibDataManager"):GetSidebarFirstClassifyString(key)
    if tx and value == 1 then
      local config = {}
      config.classifyString = tx
      config.page = value
      config.classifyID = key
      config.dataList = {}
      table.insert(self.SearchResult.fcList, config)
    end
  end
  local dataList = {}
  for index, value in ipairs(resList.DataList) do
    if value.page == 1 then
      for index = 1, #self.SearchResult.fcList do
        if 0 == self.SearchResult.fcList[index].classifyID then
          if not dataList[index] then
            dataList[index] = {}
          end
          table.insert(dataList[index], value)
        end
        if value.firstClassify == self.SearchResult.fcList[index].classifyID then
          if not dataList[index] then
            dataList[index] = {}
          end
          table.insert(dataList[index], value)
        end
      end
    end
  end
  self.SearchResult.dataList = dataList
  self.SearchResult.searchText = resList.SearchText
end

function ResourceBagResourceSearchListModel:GetSearchResult()
  return self.SearchResult
end

function ResourceBagResourceSearchListModel:GetCurStyleIndex()
  if not self.curStyleIndex then
    self.curStyleIndex = 1
  end
  return self.curStyleIndex
end

function ResourceBagResourceSearchListModel:SetCurStyleIndex(index)
  self.curStyleIndex = index
end

function ResourceBagResourceSearchListModel:RefreshItemData()
  local pageIndex = 1
  local dataList = self.SearchResult.dataList[self.curStyleIndex]
  if dataList then
    self:FormatAllListData(dataList)
  end
end

function ResourceBagResourceSearchListModel:FormatAllListData(dataList)
  local formatDataList = self:FillFormatDataList(dataList)
  self.allListData = self:FillAllDataList(formatDataList)
end

function ResourceBagResourceSearchListModel:FillFormatDataList(dataList)
  local formatDataList = {}
  if self.SearchResult.fcList and self.SearchResult.fcList[self.curStyleIndex] then
    local titleText = self.SearchResult.fcList[self.curStyleIndex].classifyString
    local data = {
      firstClassify = self.SearchResult.fcList[self.curStyleIndex].classifyID,
      titleText = titleText
    }
    table.insert(formatDataList, {type = 1, data = data})
  end
  for _, value in pairs(dataList) do
    table.insert(formatDataList, {type = 2, data = value})
  end
  return formatDataList
end

function ResourceBagResourceSearchListModel:FillAllDataList(formatDataList)
  local allListData = {}
  local min = 65536
  local dataIndex = 1
  local lastNum = 0
  local lastIconFormat = 0
  local lastFirstClassify, lastSecondClassify
  local columnNum, gap = self:GetColumn()
  for index = 1, #formatDataList do
    local value = formatDataList[index]
    if 0 < lastNum and lastFirstClassify and lastSecondClassify then
      local tmpColumnNum = columnNum
      if 0 ~= tmpColumnNum then
        local need = tmpColumnNum - lastNum % tmpColumnNum
        if tmpColumnNum > need then
          for idx = 1, need do
            local data = {
              firstClassify = lastFirstClassify,
              secondClassify = lastSecondClassify,
              isTitle = false,
              iconFormat = lastIconFormat
            }
            allListData[dataIndex] = {type = 4, data = data}
            dataIndex = dataIndex + 1
          end
        end
      end
      lastNum = 0
      lastIconFormat = 0
      lastFirstClassify = nil
    end
    allListData[dataIndex] = value
    dataIndex = dataIndex + 1
    if value.type == 1 then
      for idx = 1, columnNum - 1 do
        local data = {firstClassify = lastFirstClassify, isTitle = true}
        allListData[dataIndex] = {type = 4, data = data}
        dataIndex = dataIndex + 1
      end
    elseif value.type == 2 or value.type == 3 or value.type == 5 then
      lastNum = lastNum + 1
      lastFirstClassify = value.data.firstClassify
      lastIconFormat = value.data.iconFormat
    end
  end
  return allListData
end

function ResourceBagResourceSearchListModel:GetColumn()
  local columnNum = 10
  local gap = 8
  return columnNum, gap
end

function ResourceBagResourceSearchListModel:GetItemDataNum()
  if self.allListData then
    return #self.allListData
  end
  return 0
end

function ResourceBagResourceSearchListModel:GetItemDataByIndex(index)
  if self.allListData then
    return self.allListData[index]
  end
  return nil
end
