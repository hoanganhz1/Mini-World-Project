local MaterialLibKindModel = Class("MaterialLibKindModel", ClassList.UIBaseModel)

function MaterialLibKindModel:Create(param)
  return ClassList.MaterialLibKindModel.new(param)
end

function MaterialLibKindModel:Init()
  self.data.curPage = {}
  self.data.maxPage = {}
  self.data.rankIdx = {}
  self.data.sortIdxOne = {}
  self.data.sortIdxTwo = {}
  self.data.sortIdxThree = {}
  for i = 1, self.define.tabNum do
    self.data.curPage[i] = 1
    self.data.maxPage[i] = 6
    self.data.rankIdx[i] = 1
    self.data.sortIdxOne[i] = 1
    self.data.sortIdxTwo[i] = 1
    self.data.sortIdxThree[i] = 1
  end
  self.data.curTabIndex = 1
end

function MaterialLibKindModel:GetCurAndMaxPageNum()
  return self.data.curPage[self.data.curTabIndex], self.data.maxPage[self.data.curTabIndex]
end

function MaterialLibKindModel:SetCurAndMaxPageNum(cur, max)
  self.data.curPage[self.data.curTabIndex] = cur
  self.data.maxPage[self.data.curTabIndex] = max
end

function MaterialLibKindModel:GetRankAndSortIdx()
  return self.data.rankIdx[self.data.curTabIndex], self.data.sortIdxOne[self.data.curTabIndex], self.data.sortIdxTwo[self.data.curTabIndex], self.data.sortIdxThree[self.data.curTabIndex]
end

function MaterialLibKindModel:SetRankAndSortIdx(rankIdx, sortIdx1, sortIdx2, sortIdx3)
  self.data.rankIdx[self.data.curTabIndex], self.data.sortIdxOne[self.data.curTabIndex], self.data.sortIdxTwo[self.data.curTabIndex], self.data.sortIdxThree[self.data.curTabIndex] = rankIdx, sortIdx1, sortIdx2, sortIdx3
end

function MaterialLibKindModel:GetSelectSortIds(type)
  local sort, rank, money = 0, 1, 1
  local resTags = GetInst("ResourceConfig"):GetKindFilterConf(type or 1)
  if not resTags or #resTags < 3 then
    return sort, rank, money
  end
  local tags1 = resTags[1]
  local sortIdx1 = self.data.sortIdxOne[self.data.curTabIndex]
  if sortIdx1 <= #tags1 then
    sort = tags1[sortIdx1].id
  end
  local tags2 = resTags[2]
  local sortIdx2 = self.data.sortIdxTwo[self.data.curTabIndex]
  if sortIdx2 <= #tags2 then
    rank = tags2[sortIdx2].id
  end
  local tags3 = resTags[3]
  local sortIdx3 = self.data.sortIdxThree[self.data.curTabIndex]
  if sortIdx3 <= #tags3 then
    money = tags3[sortIdx3].id
  end
  return sort, rank, money
end

function MaterialLibKindModel:GetCurPageData(bq, rank, money)
  local rankIdx = self.data.rankIdx[self.data.curTabIndex]
  local data = GetInst("ResourceService"):GetResShopKindData(self.data.curTabIndex, rankIdx, rank, money, bq)
  if not data then
    return {}
  end
  local curPage = self.data.curPage[self.data.curTabIndex]
  return data[curPage] or {}
end

function MaterialLibKindModel:GetPageData(page, bq, rank, money)
  local rankIdx = self.data.rankIdx[self.data.curTabIndex]
  local data = GetInst("ResourceService"):GetResShopKindData(self.data.curTabIndex, rankIdx, rank, money, bq)
  if not data then
    return nil
  end
  return data[page]
end

function MaterialLibKindModel:GetPageDataEx(tabIndex, page, bq, rank, money)
  local rankIdx = self.data.rankIdx[tabIndex]
  local data = GetInst("ResourceService"):GetResShopKindData(tabIndex, rankIdx, rank, money, bq)
  if not data then
    return nil
  end
  return data[page]
end

function MaterialLibKindModel:GetReqPageData(page, bq, rank, money)
  local rankIdx = self.data.rankIdx[self.data.curTabIndex]
  local data = GetInst("ResourceService"):GetResShopKindData(self.data.curTabIndex, rankIdx, rank, money, bq)
  if not data then
    return {}
  end
  if page > #data then
    return {}
  elseif #data < page + 1 then
    return data[page]
  end
  local pagedata, firstpage, nextpage = {}, data[page], data[page + 1]
  for i = 1, #firstpage do
    table.insert(pagedata, firstpage[i])
  end
  for i = 1, #nextpage do
    table.insert(pagedata, nextpage[i])
  end
  return pagedata
end

function MaterialLibKindModel:SetCurTabIndex(index)
  self.data.curTabIndex = index
end

function MaterialLibKindModel:GetCurTabIndex()
  return self.data.curTabIndex
end
