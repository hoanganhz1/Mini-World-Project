local SelectorFrameModel = ClassEx("SelectorFrameModel", ClassList.UIBaseModel)

function SelectorFrameModel:Create(param)
  return ClassList.SelectorFrameModel.new(param)
end

function SelectorFrameModel:Init()
  self.data.curTabIndex = 1
  self.data.curCellIndex = 0
  self.data.lastCellIndex = 0
  self.data.searchData = {}
end

function SelectorFrameModel:SetCurTabIndex(index)
  self.data.curTabIndex = index
end

function SelectorFrameModel:GetCurTabIndex()
  return self.data.curTabIndex
end

function SelectorFrameModel:SetCurCellIndex(index)
  self.data.lastCellIndex = self.data.curCellIndex
  self.data.curCellIndex = index
end

function SelectorFrameModel:SetSearchCellIndex(index)
  self.data.lastCellIndex = self.data.curSearchCellIndex
  self.data.curSearchCellIndex = index
end

function SelectorFrameModel:GetCurSearchCellIndex()
  return self.data.curSearchCellIndex
end

function SelectorFrameModel:GetCurCellIndex()
  return self.data.curCellIndex
end

function SelectorFrameModel:GetLastCellIndex()
  return self.data.lastCellIndex
end

function SelectorFrameModel:SaveTmpCurTabIndex()
  if self.data.tmpCurTabIndex == nil then
    self.data.tmpCurTabIndex = self.data.curTabIndex
  end
  if self.data.tmpCurCellIndex == nil then
    self.data.tmpCurCellIndex = self.data.curCellIndex
  end
  if self.data.tmpLastCellIndex == nil then
    self.data.tmpLastCellIndex = self.data.lastCellIndex
  end
  self.data.curTabIndex = 1
  self.data.curCellIndex = 0
  self.data.lastCellIndex = 0
  self.data.curSearchCellIndex = 0
end

function SelectorFrameModel:ClearmpCurTabIndex()
  if self.data.tmpCurTabIndex then
    self.data.curTabIndex = self.data.tmpCurTabIndex
    self.data.tmpCurTabIndex = nil
  end
  if self.data.tmpCurCellIndex then
    self.data.curCellIndex = self.data.tmpCurCellIndex
    self.data.tmpCurCellIndex = nil
  end
  if self.data.tmpLastCellIndex then
    self.data.lastCellIndex = self.data.tmpLastCellIndex
    self.data.tmpLastCellIndex = nil
  end
  self.data.curSearchCellIndex = 0
end

function SelectorFrameModel:GetCurSelectedTabList()
  if self.data.incomingParam and self.data.incomingParam.tablist and self.data.incomingParam.tablist[self.data.curTabIndex] then
    return self.data.incomingParam.tablist[self.data.curTabIndex]
  end
  return {}
end

function SelectorFrameModel:loadSearchData()
  if not self.data.incomingParam or not self.data.incomingParam.tablist then
    return
  end
  self.data.searchData = {}
  for index1, tab in ipairs(self.data.incomingParam.tablist) do
    for index2, node in ipairs(tab.datalist) do
      local _node = {
        ID = node.ID,
        Name = node.Name,
        index1 = index1,
        index2 = index2,
        def = node.def,
        btnname = tab.btnname
      }
      self.data.searchData[_node.ID] = _node
    end
  end
  local data = {}
  data.ItemNameList = {}
  data.ItemNamePinyinList = {}
  data.ItemNamePinyinInitialsList = {}
  for _, def in pairs(self.data.searchData) do
    local index = def.ID
    data.ItemNameList[index] = def.Name
    if get_game_lang() == 0 or get_game_lang() == 2 then
      if def.pinyin == nil or def.pinyinInitials == nil then
        def.pinyin, def.pinyinInitials = SearchAlgorithm.chineseToPinyin(def.Name)
      end
      data.ItemNamePinyinList[index], data.ItemNamePinyinInitialsList[index] = def.pinyin, def.pinyinInitials
    end
  end
  return data
end

function SelectorFrameModel:getDataByIdList(itemIdList)
  local itemList = {}
  for index, ID in ipairs(itemIdList) do
    if self.data.searchData[ID] then
      table.insert(itemList, self.data.searchData[ID])
    end
  end
  table.sort(itemList, function(a, b)
    if a.index1 == nil or a.index2 == nil then
      return true
    end
    if b.index1 == nil or b.index2 == nil then
      return false
    end
    if a.index1 == b.index1 then
      return a.index2 < b.index2
    else
      return a.index1 < b.index1
    end
  end)
  return itemList
end
