local ShopWarehouseModel = Class("ShopWarehouseModel", ClassList.UIBaseModel)

function ShopWarehouseModel:Create(param)
  return ClassList.ShopWarehouseModel.new(param)
end

function ShopWarehouseModel:Init()
  self.data.ItemDataList = {}
  self.data.filterIndex = 1
  self.data.filterIsFolder = true
  self:InitSearchData()
  self.data.accountItemMap = {}
  self.data.searchState = false
  self.data.searchResultData = {}
  self.data.functionBtnIsFolder = true
  self.data.retrieve = {}
  self.data.retrieve.item_list = {}
  self.data.retrieve.item_value_list = {}
end

function ShopWarehouseModel:InitSearchData()
  self.data.searchResource = {}
  self.data.searchResource.ItemNameList = {}
  self.data.searchResource.ItemDescList = {}
  self.data.searchResource.ItemNamePinyinList = {}
  self.data.searchResource.ItemDescPinyinList = {}
  self.data.searchResource.ItemNamePinyinInitialsList = {}
  self.data.searchResource.ItemDescPinyinInitialsList = {}
end

function ShopWarehouseModel:OrganizeItemListData()
  self.data.ItemDataList = {}
  self.data.PackItemList = {}
  local filterIndex = self.data.filterIndex or 1
  local filterType = self.define.filterType[filterIndex]
  local chipType = filterType.chipType
  local count = AccountManager:getAccountData():getBagSize()
  for i = 1, count do
    local accountItem = AccountManager:getAccountData():getAccountItem(i - 1)
    if accountItem ~= nil then
      local itemDef = ItemDefCsv:get(accountItem.itemId)
      if itemDef and accountItem.num > 0 then
        local node = {}
        node.accountItem = accountItem
        node.itemDef = itemDef
        local chip = itemDef.Chip
        if chip == 8 then
          chip = 0
        end
        if chipType == self.define.ChipTypeEnum.all or chipType == chip then
          table.insert(self.data.ItemDataList, node)
        end
        if 2 <= chip and chip <= 4 then
          table.insert(self.data.PackItemList, accountItem)
        end
      end
    end
  end
  if CurMainPlayer and CurMainPlayer.UploadCheckInfo2Host then
    CurMainPlayer:UploadCheckInfo2Host(3, table2json(self.data.PackItemList))
  end
  local discountItem = GetInst("SkinDiscountManager"):GetSkinDiscountItem()
  for key, value in pairs(discountItem) do
    local itemDef = ItemDefCsv:get(value.itemId)
    if itemDef and value.num > 0 then
      local node = {}
      node.accountItem = value
      node.itemDef = itemDef
      if chipType == self.define.ChipTypeEnum.all then
        table.insert(self.data.ItemDataList, node)
      end
    end
  end
end

function ShopWarehouseModel:GetItemListData()
  return self.data.ItemDataList
end

function ShopWarehouseModel:OrganizeSearchResource()
  local count = AccountManager:getAccountData():getBagSize()
  local discountItem = GetInst("SkinDiscountManager"):GetSkinDiscountItem()
  self:InitSearchData()
  local searchResource = self.data.searchResource
  
  local function callBack(accountItem)
    local itemDef = ItemDefCsv:get(accountItem.itemId)
    if itemDef and accountItem.num > 0 and itemDef.ID ~= 10001 then
      searchResource.ItemNameList[itemDef.ID] = itemDef.Name
      searchResource.ItemDescList[itemDef.ID] = itemDef.Desc
      if (get_game_lang() == 0 or get_game_lang() == 2) and closePinyinSearch == false then
        searchResource.ItemNamePinyinList[itemDef.ID], searchResource.ItemNamePinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Name)
        searchResource.ItemDescPinyinList[itemDef.ID], searchResource.ItemDescPinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Desc)
      end
      self.data.accountItemMap[tonumber(accountItem.itemId)] = {accountItem = accountItem, itemDef = itemDef}
    end
  end
  
  for i = 1, count do
    local accountItem = AccountManager:getAccountData():getAccountItem(i - 1)
    if accountItem ~= nil then
      callBack(accountItem)
    end
  end
  for key, value in pairs(discountItem) do
    if value ~= nil then
      callBack(value)
    end
  end
end

function ShopWarehouseModel:ExecuteSearch(editText)
  print("ExecuteSearch:")
  self.data.searchResultData = {}
  if editText and editText ~= "" then
    local idList = SearchAlgorithm.Search(editText, self.data.searchResource)
    print("idList:")
    print(idList)
    if idList and self.data.accountItemMap then
      for i = 1, #idList do
        local node = self.data.accountItemMap[tonumber(idList[i])] or {}
        if node and node.accountItem and node.itemDef then
          table.insert(self.data.searchResultData, node)
        end
      end
    end
  end
end

function ShopWarehouseModel:GetSearchData()
  return self.data.searchResultData
end

function ShopWarehouseModel:FilterStash(itemDef, chipType)
  if chipType == self.define.ChipTypeEnum.all then
    return true
  end
  if itemDef.Chip == chipType then
    return true
  end
  return false
end
