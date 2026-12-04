local DeveloperEditTriggerItemModel = Class("DeveloperEditTriggerItemModel", ClassList.UIBaseModel)

function DeveloperEditTriggerItemModel:Create(param)
  return ClassList.DeveloperEditTriggerItemModel.new(param)
end

function DeveloperEditTriggerItemModel:Init()
  self.data.curTabIndex = 0
  self.data.searchData = {}
  self.data.loadSearchData = {}
end

function DeveloperEditTriggerItemModel:SetCurTabIndex(tabIndex)
  self.data.curTabIndex = tabIndex
end

function DeveloperEditTriggerItemModel:GetCurTabIndex()
  return self.data.curTabIndex
end

function DeveloperEditTriggerItemModel:SaveTmpCurTabIndex()
  if self.data.tmpCurTabIndex == nil then
    self.data.tmpCurTabIndex = self.data.curTabIndex
  end
end

function DeveloperEditTriggerItemModel:ClearmpCurTabIndex()
  self.data.tmpCurTabIndex = nil
end

function DeveloperEditTriggerItemModel:GetTmpCurTabIndex()
  return self.data.tmpCurTabIndex or 0
end

function DeveloperEditTriggerItemModel:SetCurOptionIndex(optionIndex)
  self.data.curOptionIndex = optionIndex
end

function DeveloperEditTriggerItemModel:loadSearchData()
  self.data.searchData = {}
  local tabConfig = self:GetIncomingParam().typeConfig
  for i = 1, self.define.tabList.count do
    if tabConfig[i] then
      for index, value in ipairs(tabConfig[i]) do
        local title = value.ChildName or value.TypeName or self.define.enumTitle
        local name = value.Name or value.EnumName
        local order = i * 1000 + index
        table.insert(self.data.searchData, {
          title = title,
          name = name,
          order = order,
          def = value
        })
      end
    end
  end
  local data = {}
  data.ItemNameList = {}
  data.ItemNamePinyinList = {}
  data.ItemNamePinyinInitialsList = {}
  for index, value in ipairs(self.data.searchData) do
    data.ItemNameList[index] = value.name
    if get_game_lang() == 0 or get_game_lang() == 2 then
      if value.pinyin == nil or value.pinyinInitials == nil then
        value.pinyin, value.pinyinInitials = SearchAlgorithm.chineseToPinyin(value.name)
      end
      data.ItemNamePinyinList[index], data.ItemNamePinyinInitialsList[index] = value.pinyin, value.pinyinInitials
    end
  end
  return data
end

function DeveloperEditTriggerItemModel:getDataByIdList(itemIdList)
  local itemdatalist = {}
  for _, id in ipairs(itemIdList) do
    table.insert(itemdatalist, self.data.searchData[id])
  end
  table.sort(itemdatalist, function(a, b)
    return a.order < b.order
  end)
  self.data.loadSearchData = itemdatalist
  return itemdatalist
end

function DeveloperEditTriggerItemModel:getIndexByOrder(order)
  return math.floor(order / 1000), math.mod(order, 1000)
end
