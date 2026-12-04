local MiniWorksTopicDetailModel = Class("MiniWorksTopicDetailModel", ClassList.UIBaseModel)

function MiniWorksTopicDetailModel:Create(param)
  return ClassList.MiniWorksTopicDetailModel.new(param)
end

function MiniWorksTopicDetailModel:Init()
  self.data.maxPage = 5
  self.data.maxCount = 20
  self.data.isRequesting = false
  self.data.mapDataList = {}
  self.data.mapShowList = {}
  self.data.sortType = 1
end

function MiniWorksTopicDetailModel:ResetData()
  self.data.isRequesting = false
  self.data.mapDataList = {}
  self.data.mapShowList = {}
  self.data.sortType = 1
end

function MiniWorksTopicDetailModel:SetMapList(list, pageIndex, direction)
  if not self.data.mapDataList[self.data.sortType] then
    self.data.mapDataList[self.data.sortType] = {}
  end
  self.data.mapDataList[self.data.sortType][pageIndex] = list
  local count = self:GetTableLenght(self.data.mapDataList[self.data.sortType])
  if count > self.data.maxPage then
    if direction == self.define.direction.FORWARD then
      direction = self.define.direction.BACKWARD
    elseif direction == self.define.direction.BACKWARD then
      direction = self.define.direction.FORWARD
    end
    self:PopmapList(direction)
  end
  self.data.mapShowList = self:MergeMapList()
end

function MiniWorksTopicDetailModel:MergeMapList()
  local list = {}
  local index = 0
  for key, value in pairs(self.data.mapDataList[self.data.sortType]) do
    if type(value) == "table" then
      for key1, value1 in pairs(value) do
        index = index + 1
        list[index] = value1
      end
    end
  end
  return list
end

function MiniWorksTopicDetailModel:GetMapList()
  if not self.data.mapShowList then
    return {}
  end
  return self.data.mapShowList
end

function MiniWorksTopicDetailModel:GetMapListCount()
  local count = 0
  if self.data.mapDataList[self.data.sortType] then
    for key, value in pairs(self.data.mapDataList[self.data.sortType]) do
      if type(value) == "table" then
        count = count + #value
      end
    end
  end
  return count
end

function MiniWorksTopicDetailModel:SetSortType(sortType)
  self.data.sortType = sortType
end

function MiniWorksTopicDetailModel:GetSortType()
  return self.data.sortType
end

function MiniWorksTopicDetailModel:GetmapListPageIndex(direction)
  local pageIndex = 1
  if self.data.mapDataList[self.data.sortType] then
    if direction == self.define.direction.FORWARD then
      pageIndex = 1000
      for key, value in pairs(self.data.mapDataList[self.data.sortType]) do
        if key < pageIndex then
          pageIndex = key
        end
      end
    elseif direction == self.define.direction.BACKWARD then
      for key, value in pairs(self.data.mapDataList[self.data.sortType]) do
        if key > pageIndex then
          pageIndex = key
        end
      end
    end
  end
  return pageIndex
end

function MiniWorksTopicDetailModel:PopmapList(direction)
  local index = self:GetmapListPageIndex(direction)
  if self.data.mapDataList[self.data.sortType] and self.data.mapDataList[self.data.sortType][index] then
    self.data.mapDataList[self.data.sortType][index] = nil
  end
end

function MiniWorksTopicDetailModel:SetIsRequesting(b_requesting)
  self.data.isRequesting = b_requesting
end

function MiniWorksTopicDetailModel:IsRequesting()
  return self.data.isRequesting
end

function MiniWorksTopicDetailModel:GetPageMaxCount()
  return self.data.maxCount
end

function MiniWorksTopicDetailModel:GetTableLenght(list)
  local i = 0
  for k, v in pairs(list) do
    i = i + 1
  end
  return i
end
