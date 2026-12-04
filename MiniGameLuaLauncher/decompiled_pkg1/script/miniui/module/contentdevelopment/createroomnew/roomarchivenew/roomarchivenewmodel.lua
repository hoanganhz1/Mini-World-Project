local RoomArchiveNewModel = Class("RoomArchiveNewModel", ClassList.UIBaseModel)

function RoomArchiveNewModel:Create(param)
  return ClassList.RoomArchiveNewModel.new(param)
end

function RoomArchiveNewModel:Init(param)
  self.data = {
    {},
    {},
    {}
  }
end

function RoomArchiveNewModel:RefreshData()
  self.data[2] = GetInst("lobbyDataManager"):GetMyAllArchiveMapListDataNew(true)
  self.data[3] = GetInst("lobbyDataManager"):GetDownLoadArchiveMapListDataNew(true)
  self.data[1] = {}
  for i = 1, #self.data[3] do
    table.insert(self.data[1], self.data[3][i])
  end
  for i = 1, #self.data[2] do
    table.insert(self.data[1], self.data[2][i])
  end
  self.data[1] = GetInst("lobbyDataManager"):SortByHistory(self.data[1])
end

function RoomArchiveNewModel:GetPageData(index)
  return self.data[index]
end

function RoomArchiveNewModel:SetPageData(index, data)
  self.data[index] = data
end
