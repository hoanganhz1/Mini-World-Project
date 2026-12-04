local ResourceBagResourceListModel = ClassEx("ResourceBagResourceListModel")

function ResourceBagResourceListModel:Create(param)
  return ClassList.ResourceBagResourceListModel.new(param)
end

function ResourceBagResourceListModel:Init(param)
  self.m_data = {}
  self.m_data.pageIndex = 1
  self.m_data.curTypeIndex = 1
  self.m_data.curStyleIndex = {}
  self.m_data.curFirstClassifyID = 1
  self.m_data.curSecondClassifyID = {}
  self.m_data.resTypeConfig = {}
  self.m_data.resStyleConfig = {}
  self.scrollToPoints = {}
  self.filterID = {43}
end

function ResourceBagResourceListModel:InitData()
  GetInst("ResourceLibDataManager"):LoadData()
  self:InitResTypeConfig()
  self:InitResStyleConfig()
end

function ResourceBagResourceListModel:GetPageIndex()
  return self.m_data.pageIndex
end

function ResourceBagResourceListModel:GetCurTypeIndex()
  return self.m_data.curTypeIndex
end

function ResourceBagResourceListModel:SetCurTypeIndex(index)
  self.m_data.curTypeIndex = index
end

function ResourceBagResourceListModel:GetCurStyleIndex()
  if not self.m_data.curStyleIndex[self.m_data.curTypeIndex] then
    self.m_data.curStyleIndex[self.m_data.curTypeIndex] = 1
  end
  return self.m_data.curStyleIndex[self.m_data.curTypeIndex]
end

function ResourceBagResourceListModel:SetCurStyleIndex(index)
  self.m_data.curStyleIndex[self.m_data.curTypeIndex] = index
end

function ResourceBagResourceListModel:GetCurFirstClassifyID()
  return self.m_data.curFirstClassifyID
end

function ResourceBagResourceListModel:SetCurFirstClassifyID(classifyID)
  self.m_data.curFirstClassifyID = classifyID
end

function ResourceBagResourceListModel:GetCurSecondClassifyID()
  return self.m_data.curSecondClassifyID[self.m_data.curFirstClassifyID]
end

function ResourceBagResourceListModel:SetCurSecondClassifyID(classifyID)
  self.m_data.curSecondClassifyID[self.m_data.curFirstClassifyID] = classifyID
end

function ResourceBagResourceListModel:InitResTypeConfig()
  self.m_data.resTypeConfig = GetInst("ResourceLibDataManager"):GetSidebarFirstClassifyConfig()
  local menufilter = {
    [16] = true
  }
  local list = {}
  for i = 1, #self.m_data.resTypeConfig do
    if not menufilter[self.m_data.resTypeConfig[i].classifyID] then
      table.insert(list, self.m_data.resTypeConfig[i])
    end
  end
  self.m_data.resTypeConfig = list
  if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
    local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
    if params and params.menufilter then
      local tb = {}
      for i = 1, #self.m_data.resTypeConfig do
        if params.menufilter[self.m_data.resTypeConfig[i].classifyID] then
          table.insert(tb, self.m_data.resTypeConfig[i])
        end
      end
      self.m_data.resTypeConfig = tb
    end
  end
end

function ResourceBagResourceListModel:GetResTypeConfigNum()
  if self.m_data.resTypeConfig then
    return #self.m_data.resTypeConfig
  end
  return 0
end

function ResourceBagResourceListModel:GetCurResTypeConfig()
  if self.m_data.resTypeConfig then
    return self.m_data.resTypeConfig[self.m_data.curTypeIndex]
  end
  return nil
end

function ResourceBagResourceListModel:GetResTypeConfigByIndex(index)
  if self.m_data.resTypeConfig then
    return self.m_data.resTypeConfig[index]
  end
  return nil
end

function ResourceBagResourceListModel:GetIndexByFirstClassify(firstClassify)
  for i = 1, #self.m_data.resTypeConfig do
    if self.m_data.resTypeConfig[i].classifyID == firstClassify then
      return i
    end
  end
  return nil
end

function ResourceBagResourceListModel:InitResStyleConfig()
  for i = 1, #self.m_data.resTypeConfig do
    local typeConfig = self.m_data.resTypeConfig[i]
    self.m_data.resStyleConfig[i] = {}
    if typeConfig then
      local config = GetInst("ResourceLibDataManager"):GetSidebarSecondClassifyConfig(self.m_data.curFirstClassifyID)
      for j = 1, #config do
        table.insert(self.m_data.resStyleConfig[i], config[j])
      end
      if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
        local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
        if params and params.menufilter and params.menufilter[self.m_data.curFirstClassifyID] and params.menufilter[self.m_data.curFirstClassifyID] ~= SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL then
          local tb = {}
          for k = 1, #self.m_data.resStyleConfig[i] do
            if params.menufilter[self.m_data.curFirstClassifyID][self.m_data.resStyleConfig[i][k].classifyID] then
              table.insert(tb, self.m_data.resStyleConfig[i][k])
            end
          end
          self.m_data.resStyleConfig[i] = tb
        end
      end
    end
  end
end

function ResourceBagResourceListModel:GetResStyleConfigNum()
  local curStyleIndex = self:GetCurStyleIndex()
  if self.m_data.resStyleConfig[curStyleIndex] then
    return #self.m_data.resStyleConfig[curStyleIndex]
  end
  return 0
end

function ResourceBagResourceListModel:GetResStyleConfigByIndex(index)
  local curStyleIndex = self:GetCurStyleIndex()
  if self.m_data.resStyleConfig[curStyleIndex] and self.m_data.resStyleConfig[curStyleIndex][index] then
    return self.m_data.resStyleConfig[curStyleIndex][index]
  end
  return nil
end

function ResourceBagResourceListModel:GetResStyleIdBySecondClassify(secondClassify)
  local curStyleIndex = self:GetCurStyleIndex()
  if self.m_data.resStyleConfig[curStyleIndex] then
    for i, v in ipairs(self.m_data.resStyleConfig[curStyleIndex]) do
      if v.classifyID == secondClassify then
        return i
      end
    end
  end
  return nil
end

function ResourceBagResourceListModel:RefreshItemData()
  GetInst("ResourceLibDataManager"):ReloadSidebarData()
  local pageIndex = self:GetPageIndex()
  local firstClassifyID = self:GetCurFirstClassifyID()
  local dataList = GetInst("ResourceLibDataManager"):GetSidebarFirstClassifyData(firstClassifyID)
  local secondClassifyList = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(pageIndex, firstClassifyID)
  if firstClassifyID == 4 then
    secondClassifyList = self:DeleteFO(secondClassifyList, "classifyID")
    dataList = self:DeleteFO(dataList, "secondClassify")
  end
  dataList = self:ReOrderList(dataList)
  self:FormatAllListData(dataList, secondClassifyList, firstClassifyID)
end

function ResourceBagResourceListModel:ReOrderList(dataList)
  local list = {}
  if "table" == type(dataList) then
    for index, value in ipairs(dataList) do
      local reIndex = #dataList + 1 - index
      list[reIndex] = value
    end
  end
  return list
end

function ResourceBagResourceListModel:DeleteFO(dataList, name)
  local list = {}
  if list and "table" == type(dataList) then
    for i = 1, #dataList do
      local isFilted = false
      for j = 1, #self.filterID do
        if dataList[i] and dataList[i][name] == self.filterID[j] then
          isFilted = true
          break
        end
      end
      if not isFilted then
        table.insert(list, dataList[i])
      end
    end
  end
  return list
end

function ResourceBagResourceListModel:GetItemDataNum()
  if self.m_data.allListData then
    return #self.m_data.allListData
  end
  return 0
end

function ResourceBagResourceListModel:GetItemDataByIndex(index)
  if self.m_data.allListData then
    return self.m_data.allListData[index]
  end
  return nil
end

function ResourceBagResourceListModel:FormatAllListData(dataList, secondList, firstClassify)
  local formatDataList = self:FillFormatDataList(dataList, secondList, firstClassify)
  self.m_data.allListData = self:FillAllDataList(formatDataList, secondList)
end

function ResourceBagResourceListModel:FillFormatDataList(dataList, secondList, firstClassify)
  local addItemRecode = {}
  local formatDataList = {}
  local _firstClassify = 0
  local _iconFormat = 0
  self.secondNum = {}
  self.firstTitle = nil
  local min
  if secondList and secondList[1] and secondList[1].classifyID then
    min = secondList[1].classifyID
  end
  for index, value in ipairs(secondList) do
    self.secondNum[value.classifyID] = {}
    self.secondNum[value.classifyID].num = 0
    self.secondNum[value.classifyID].addButton = value.addButton
    self.secondNum[value.classifyID].title = value.classifyString
    self.secondNum[value.classifyID].firstClassifyID = value.firstClassifyID or firstClassify
  end
  local isFirstData = true
  for _, value in pairs(dataList) do
    if self.secondNum[value.secondClassify] then
      self.secondNum[value.secondClassify].num = self.secondNum[value.secondClassify].num + 1
      if isFirstData then
        _firstClassify = value.firstClassify
        _iconFormat = value.iconFormat
      end
    end
    if formatDataList[value.secondClassify] or formatDataList.default then
      local list = formatDataList[value.secondClassify] or formatDataList.default
      table.insert(list, {type = 2, data = value})
    else
      local newList
      if value.secondClassify then
        formatDataList[value.secondClassify] = {}
        newList = formatDataList[value.secondClassify]
      else
        formatDataList.default = {}
        newList = formatDataList.default
      end
      if newList then
        local config = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(value.page, value.firstClassify)
        if table.num_pairs(config) == 0 then
        else
          local titleText = GetInst("ResourceLibDataManager"):GetSecondClassifyString(value.page, value.firstClassify, value.secondClassify)
          if min == value.secondClassify and self.firstTitle == nil then
            self.firstTitle = titleText
          else
            local data = {
              firstClassify = value.firstClassify,
              secondClassify = value.secondClassify,
              titleText = titleText
            }
            table.insert(newList, {type = 1, data = data})
          end
        end
        if value.addButton == 1 and self:CanShowAddButton(value.firstClassify) then
          local recode
          if value.secondClassify then
            recode = addItemRecode[value.secondClassify]
          else
            recode = addItemRecode.default
          end
          if not recode then
            recode = true
            if AccountManager:getMultiPlayer() == 0 then
              local data = {
                firstClassify = value.firstClassify,
                secondClassify = value.secondClassify,
                iconFormat = value.iconFormat
              }
              table.insert(newList, {type = 3, data = data})
            end
          end
        end
        if value.addButton == 2 and self:CanShowUploadButton() then
          local recode
          if value.secondClassify then
            recode = addItemRecode[value.secondClassify]
          else
            recode = addItemRecode.default
          end
          if not recode then
            recode = true
            local data = {
              firstClassify = value.firstClassify,
              secondClassify = value.secondClassify,
              iconFormat = value.iconFormat
            }
            table.insert(newList, {type = 5, data = data})
          end
        end
        table.insert(newList, {type = 2, data = value})
      end
    end
  end
  for index, value in pairs(self.secondNum) do
    if value.num == 0 and value.addButton == 1 and self:CanShowAddButton(value.firstClassifyID) and not formatDataList[index] then
      formatDataList[index] = {}
      if value.firstClassifyID then
        _firstClassify = value.firstClassifyID
      end
      local data = {
        firstClassify = _firstClassify,
        secondClassify = index,
        titleText = value.title
      }
      table.insert(formatDataList[index], {type = 1, data = data})
      if AccountManager:getMultiPlayer() == 0 then
        local data = {
          firstClassify = _firstClassify,
          secondClassify = index,
          iconFormat = _iconFormat
        }
        table.insert(formatDataList[index], {type = 3, data = data})
      end
    end
    if value.num == 0 and value.addButton == 2 and self:CanShowUploadButton() and not formatDataList[index] then
      formatDataList[index] = {}
      if value.firstClassifyID then
        _firstClassify = value.firstClassifyID
      end
      local data = {
        firstClassify = _firstClassify,
        secondClassify = index,
        titleText = value.title
      }
      table.insert(formatDataList[index], {type = 1, data = data})
      if AccountManager:getMultiPlayer() == 0 then
        local data = {
          firstClassify = _firstClassify,
          secondClassify = index,
          iconFormat = _iconFormat
        }
        table.insert(formatDataList[index], {type = 5, data = data})
      end
    end
  end
  if 0 == #dataList then
    if self:CanShowAddButton(firstClassify) and (firstClassify == 5 or firstClassify == 10) then
      formatDataList[1] = {}
      if AccountManager:getMultiPlayer() == 0 then
        local data = {
          firstClassify = firstClassify,
          secondClassify = 0,
          iconFormat = 1
        }
        table.insert(formatDataList[1], {type = 3, data = data})
      end
    end
    if self:CanShowUploadButton() and (firstClassify == 13 or firstClassify == 14) and 0 == table.num_pairs(self.secondNum) then
      formatDataList[1] = {}
      local data = {
        firstClassify = firstClassify,
        secondClassify = 0,
        iconFormat = 1
      }
      table.insert(formatDataList[1], {type = 5, data = data})
    end
    if self:CanShowAddButton(firstClassify) and firstClassify == 7 then
      formatDataList[1] = {}
      if AccountManager:getMultiPlayer() == 0 then
        local data = {
          firstClassify = firstClassify,
          secondClassify = 0,
          iconFormat = 0
        }
        table.insert(formatDataList[1], {type = 3, data = data})
      end
    end
  end
  return formatDataList
end

function ResourceBagResourceListModel:FillAllDataList(formatDataList, secondList)
  local allListData = {}
  self.scrollToPoints = {}
  local min = 65536
  local dataIndex = 1
  local lastNum = 0
  local lastIconFormat = 0
  local lastFirstClassify, lastSecondClassify
  local columnNum, gap = self:GetColumn()
  local lenght = table.num_pairs(formatDataList)
  for index = 1, lenght do
    if #secondList == 0 then
      for key, _ in pairs(formatDataList) do
        if key < min then
          min = key
        end
      end
    else
      for _, value in ipairs(secondList) do
        if formatDataList[value.classifyID] then
          min = value.classifyID
          break
        end
      end
    end
    local list = formatDataList[min]
    if list then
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
        lastSecondClassify = nil
      end
      for _, value in pairs(list) do
        allListData[dataIndex] = value
        if not (value.type ~= 2 or self.scrollToPoints[value.data.secondClassify]) or value.type == 3 then
          self.scrollToPoints[value.data.secondClassify] = dataIndex
          allListData[dataIndex].data.secondIndex = index
        end
        dataIndex = dataIndex + 1
        if value.type == 1 then
          for idx = 1, columnNum - 1 do
            local data = {
              firstClassify = lastFirstClassify,
              secondClassify = lastSecondClassify,
              isTitle = true
            }
            allListData[dataIndex] = {type = 4, data = data}
            dataIndex = dataIndex + 1
          end
        elseif value.type == 2 or value.type == 3 or value.type == 5 then
          lastNum = lastNum + 1
          lastFirstClassify = value.data.firstClassify
          lastSecondClassify = value.data.secondClassify
          lastIconFormat = value.data.iconFormat
        end
      end
      formatDataList[min] = nil
      min = 65536
    end
  end
  return allListData
end

function ResourceBagResourceListModel:CanShowUploadButton()
  return false
end

function ResourceBagResourceListModel:CanShowPreview()
  local can = false
  return can
end

function ResourceBagResourceListModel:CanShowAddButton()
  return true
end

function ResourceBagResourceListModel:GetColumn()
  local columnNum = 10
  local gap = 8
  return columnNum, gap
end

function ResourceBagResourceListModel:GetCurScrollPoint(secondClassifyID)
  local pageIndex = self:GetPageIndex()
  local firstClassifyID = self:GetCurFirstClassifyID()
  local secondClassifyList = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(pageIndex, firstClassifyID)
  local tmpSecondClassifyID = 10000 + firstClassifyID
  for _, secondConfig in ipairs(secondClassifyList) do
    if secondConfig.classifyID == secondClassifyID then
      tmpSecondClassifyID = secondClassifyID
      break
    end
  end
  if tmpSecondClassifyID then
    local distance = self.scrollToPoints[tmpSecondClassifyID]
    if distance then
      local distance2 = distance - 1
      if self.allListData and distance2 > #self.allListData then
        distance2 = #self.allListData - 1
      end
      if 0 < distance2 then
        return distance2
      else
        return distance
      end
    end
  end
  return 0
end

function ResourceBagResourceListModel:GetPageIndexAndFirstClassifyAndSecondClassify()
  return self:GetPageIndex(), self:GetCurFirstClassifyID(), self:GetCurSecondClassifyID()
end

function ResourceBagResourceListModel:GetFirstTitle()
  return self.firstTitle
end

function ResourceBagResourceListModel:GetFilterID()
  return self.filterID
end
