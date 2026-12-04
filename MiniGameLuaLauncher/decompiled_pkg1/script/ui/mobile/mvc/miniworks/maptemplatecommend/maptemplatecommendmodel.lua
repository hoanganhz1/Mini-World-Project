local MapTemplateCommendModel = Class("MapTemplateCommendModel", ClassList.UIBaseModel)

function MapTemplateCommendModel:Create(param)
  return ClassList.MapTemplateCommendModel.new(param)
end

function MapTemplateCommendModel:Init()
  self.data.curOpt = {
    filterLabel = 1,
    filterBuy = 0,
    filterSort = 1
  }
  self.data.loadingTime = {TIME_END = 0, TIME_BEGIN = 5}
  self.data.curOrder = 0
  self.data.mapsData = {}
end

function MapTemplateCommendModel:SetBuyType(buyType)
  self.data.curOpt.filterBuy = buyType
end

function MapTemplateCommendModel:SetFilterType(filterLabel)
  self.data.curOpt.filterLabel = filterLabel
end

function MapTemplateCommendModel:SetSortType(sortType)
  self.data.curOpt.filterSort = sortType
end

function MapTemplateCommendModel:GetBuyType()
  return self.data.curOpt.filterBuy
end

function MapTemplateCommendModel:GetSortType()
  return self.data.curOpt.filterSort
end

function MapTemplateCommendModel:GetShowOptions()
  return self.data.curOpt
end

function MapTemplateCommendModel:SetShowOrder(val)
  self.data.curOrder = val
end

function MapTemplateCommendModel:GetShowOrder()
  return self.data.curOrder
end

function MapTemplateCommendModel:SetShowOptions(param)
  if param == nil then
    return
  end
  self:SetFilterType(param.filterLabel)
  self:SetSortType(param.filterSort)
  self:SetBuyType(param.filterBuy)
end

function MapTemplateCommendModel:startReqDataLoading(opt)
  local list = self:GetListData(opt)
  list.loadingTime = self.data.loadingTime.TIME_BEGIN
end

function MapTemplateCommendModel:updateAllReqDataLoading()
  for k, v in pairs(self.data.mapsData) do
    if v.loadingTime > self.data.loadingTime.TIME_END then
      v.loadingTime = v.loadingTime - 1
    end
  end
end

function MapTemplateCommendModel:SetListData(data, opt, offset, isAdd)
  local list, key = self:GetListData(opt)
  if not isAdd then
    list = self:createListDataInfoTab(opt)
    self.data.mapsData[key] = list
  end
  if data then
    if isAdd and list.offset ~= offset then
      return
    end
    for k, v in ipairs(data) do
      table.insert(list.maps, v)
    end
    list.loadingTime = self.data.loadingTime.TIME_END
    list.offset = list.offset + #data
    if #data < 20 then
      list.isEnd = true
    end
  end
end

function MapTemplateCommendModel:createListDataInfoTab(opt)
  return {
    opt = {
      filterLabel = opt.filterLabel,
      filterBuy = opt.filterBuy,
      filterSort = opt.filterSort
    },
    maps = {},
    isEnd = false,
    offset = 0,
    loadingTime = self.data.loadingTime.TIME_END
  }
end

function MapTemplateCommendModel:isNeedReqListData(listData, idx)
  if listData then
    idx = idx or 1
    if listData.isEnd then
      return false
    end
    if listData.maps and idx <= #listData.maps then
      return false
    end
    if listData.loadingTime > self.data.loadingTime.TIME_END then
      return false
    end
  end
  return true
end

function MapTemplateCommendModel:GetListData(opt)
  opt = opt or self.data.curOpt
  for k, v in pairs(self.data.mapsData) do
    if self:isEqualOpt(v.opt, opt) then
      return v, k
    end
  end
  local listData = self:createListDataInfoTab(opt)
  table.insert(self.data.mapsData, listData)
  return listData, #self.data.mapsData
end

function MapTemplateCommendModel:GetListDataMaps(opt)
  local list = self:GetListData(opt)
  return list.maps
end

function MapTemplateCommendModel:isEqualOpt(opt1, opt2)
  if opt1.filterLabel == opt2.filterLabel and opt1.filterBuy == opt2.filterBuy and opt1.filterSort == opt2.filterSort then
    return true
  end
  return false
end

function MapTemplateCommendModel:isEqualCurrOpt(opt)
  return self:isEqualOpt(self.data.curOpt, opt)
end

function MapTemplateCommendModel:GetMapsDataByIndex(idx)
  local maps = self:GetListDataMaps()
  return maps[idx]
end

function MapTemplateCommendModel:GetMapsDataByClientIdx(idx)
  local dataIdx = self:convertClientIdx2DataIdx(idx)
  return self:GetMapsDataByIndex(dataIdx)
end

function MapTemplateCommendModel:convertClientIdx2DataIdx(idx)
  local maps = self:GetListDataMaps()
  if self.data.curOrder == 0 then
    return idx
  else
    return #maps - idx + 1
  end
end

function MapTemplateCommendModel:convertDataIdx2ClientIdx(idx)
  local maps = self:GetListDataMaps()
  if self.data.curOrder == 0 then
    return idx
  else
    return #maps - idx + 1
  end
end
