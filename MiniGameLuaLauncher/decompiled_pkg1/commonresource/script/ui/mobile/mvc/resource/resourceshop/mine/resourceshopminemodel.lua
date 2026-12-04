local ResourceShopMineModel = Class("ResourceShopMineModel", ClassList.UIBaseModel)

function ResourceShopMineModel:Create(param)
  return ClassList.ResourceShopMineModel.new(param)
end

function ResourceShopMineModel:Init()
  self.data.listViews = {
    Sell = {
      data = {},
      sortData = {},
      maxUnlockCount = GetInst("ResourceService"):GetData("shop", "selfSkuMaxNum")
    },
    Buy = {
      data = {},
      sortData = {},
      maxUnlockCount = GetInst("ResourceService"):GetData("shop", "selfSkuMaxNum")
    },
    Collect = {
      data = {},
      sortData = {},
      maxUnlockCount = GetInst("ResourceService"):GetData("shop", "selfSkuMaxNum")
    }
  }
  self.data.curPagTag = "none"
end

function ResourceShopMineModel:UpdateMineSeatInfo(tag)
  local curTag = tag
  if curTag then
    if curTag == "none" then
      curTag = "Sell"
    end
    local datalist = GetInst("ResourceService"):GetData("shop", self.define.listViews[curTag].goodsListValue)
    local selfSkuMaxNum = GetInst("ResourceService"):GetData("shop", self.define.listViews[curTag].goodsMaxNumValue)
    local goodsData = {}
    if curTag == "Sell" then
      if not GetInst("ResourceDataManager"):EnableUploadMaxLimit() and datalist then
        selfSkuMaxNum = #datalist + 1
      end
      goodsData = self:OrganizeSellSeatInfo(datalist, selfSkuMaxNum + 1)
    elseif curTag == "Buy" then
      goodsData = self:OrganizeBuySeatInfo(datalist)
    elseif curTag == "Collect" then
      goodsData = self:OrganizeCollectSeatInfo(datalist)
    end
    self.data.listViews[curTag].data = {}
    self.data.listViews[curTag].maxUnlockCount = selfSkuMaxNum
    self.data.listViews[curTag].data = goodsData
    self.data.listViews[curTag].sortData = {}
    local count = goodsData.showCount
    for _, v in pairs(self.define.selectType) do
      if 0 < v then
        if not self.data.listViews[curTag].sortData[v] then
          self.data.listViews[curTag].sortData[v] = {}
          self.data.listViews[curTag].sortData[v].data = {}
          self.data.listViews[curTag].sortData[v].showCount = 0
        end
        for i = 1, count do
          local data = goodsData[i]
          if data and data.type and (data.type == 0 or data.type == v) then
            table.insert(self.data.listViews[curTag].sortData[v].data, data)
            self.data.listViews[curTag].sortData[v].showCount = self.data.listViews[curTag].sortData[v].showCount + 1
          end
        end
      end
    end
  end
end

function ResourceShopMineModel:OrganizeSellSeatInfo(datalist, selfSkuMaxNum)
  if not datalist or not selfSkuMaxNum then
    return {}
  end
  local goodsData = {}
  local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
  local addorUnlockItemNum = 0
  for i = 1, selfSkuMaxNum do
    goodsData[i] = {isEmpty = true, id = 0}
    if datalist then
      if datalist[i] then
        local id = datalist[i]
        goodsData[i].id = id
        goodsData[i].isEmpty = false
        if skuInfoCache[id] and skuInfoCache[id].type then
          goodsData[i].type = skuInfoCache[id].type
        else
          goodsData[i].type = 0
        end
      elseif addorUnlockItemNum <= 0 then
        if i <= selfSkuMaxNum - 1 then
          goodsData[i].id = -1
          goodsData[i].isEmpty = false
          goodsData[i].type = 0
        else
        end
        addorUnlockItemNum = addorUnlockItemNum + 1
        goodsData.showCount = i
      end
    elseif addorUnlockItemNum <= 0 then
      if i <= selfSkuMaxNum - 1 then
        goodsData[i].id = -1
        goodsData[i].isEmpty = false
        goodsData[i].type = 0
      else
      end
      addorUnlockItemNum = addorUnlockItemNum + 1
      goodsData.showCount = i
    end
  end
  if not goodsData.showCount then
    goodsData.showCount = selfSkuMaxNum
  end
  return goodsData
end

function ResourceShopMineModel:OrganizeBuySeatInfo(datalist)
  if not datalist then
    return {}
  end
  local goodsData = {}
  local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
  local index = 1
  local tmpList = {}
  for i = 1, #datalist + 1 do
    if GetSkuStatus(datalist[i]) ~= SkuStatus.BreakRule then
      local id = datalist[i]
      if id then
        local skuInfo = skuInfoCache[id]
        local uuid
        if skuInfo and skuInfo.type and skuInfo.type == SkuType.plugin and skuInfo.list_detail and skuInfo.list_detail[1] and skuInfo.list_detail[1].uuid then
          uuid = skuInfo.list_detail[1].uuid
        end
        if uuid and tmpList[uuid] then
          local tmpData = tmpList[uuid]
          if tmpData.rid < skuInfo.id then
            goodsData[tmpData.index] = {isEmpty = false, id = id}
            tmpList[uuid] = {
              rid = skuInfo.id,
              index = tmpData.index,
              skuid = id
            }
          end
          index = index - 1
        else
          goodsData[index] = {isEmpty = true, id = 0}
          goodsData[index].id = id
          goodsData[index].isEmpty = false
          if skuInfo and skuInfo.type then
            if uuid then
              tmpList[uuid] = {
                rid = skuInfo.id,
                index = index,
                skuid = id
              }
            end
            goodsData[index].type = skuInfo.type
          else
            goodsData[index].type = 0
          end
        end
      else
        goodsData.showCount = index - 1
        break
      end
      index = index + 1
    end
  end
  return goodsData
end

function ResourceShopMineModel:OrganizeCollectSeatInfo(datalist)
  if not datalist then
    return {}
  end
  local goodsData = {}
  if self.define.curSelectType == self.define.selectType.devStore then
    local skuInfoCache = GetInst("ResourceService"):GetData("shop", "devSkinProList")
    for k, v in pairs(skuInfoCache) do
      local temp = {
        isEmpty = false,
        type = self.define.selectType.devStore,
        id = k
      }
      table.insert(goodsData, temp)
    end
    goodsData.showCount = #goodsData
  else
    local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
    for i = 1, #datalist + 1 do
      if datalist[i] then
        local id = datalist[i]
        goodsData[i] = {isEmpty = true, id = 0}
        goodsData[i].id = datalist[i]
        goodsData[i].isEmpty = false
        if skuInfoCache[id] and skuInfoCache[id].type then
          goodsData[i].type = skuInfoCache[id].type
        else
          goodsData[i].type = 0
        end
      else
        goodsData.showCount = i - 1
        break
      end
    end
  end
  return goodsData
end

function ResourceShopMineModel:SetCurTag(tag)
  if tag then
    self.data.curPagTag = tag
  end
end

function ResourceShopMineModel:GetCurTag()
  return self.data.curPagTag
end

function ResourceShopMineModel:GetListViewData(tag, isAll)
  if tag and self.data.listViews[tag] then
    if isAll or self.define.curSelectType == self.define.selectType.all then
      return self.data.listViews[tag]
    else
      return self.data.listViews[tag].sortData[self.define.curSelectType]
    end
  end
  return nil
end

function ResourceShopMineModel:SetListViewData(tag, listViewsData)
  if listViewsData and tag and self.data.listViews[tag] then
    self.data.listViews[tag] = listViewsData
  end
end

function ResourceShopMineModel:IndexByListName(index)
  for k, v in pairs(self.define.listViews) do
    if v.index == index then
      return k
    end
  end
end
