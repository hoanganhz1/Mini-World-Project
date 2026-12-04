local RoomArchiveModel = Class("RoomArchiveModel", ClassList.UIBaseModel)

function RoomArchiveModel:Create(param)
  return ClassList.RoomArchiveModel.new(param)
end

function RoomArchiveModel:Init(param)
  self.data = {
    {},
    {},
    {}
  }
end

function RoomArchiveModel:RefreshData()
  self.data[1] = GetInst("lobbyDataManager"):GetDownLoadArchiveMapListData()
  self.data[2] = GetInst("lobbyDataManager"):GetMyAllArchiveMapListDataExceptCloudArchive(true)
end

function RoomArchiveModel:GetPageData(index)
  return self.data[index]
end

function RoomArchiveModel:SetPageData(index, data)
  self.data[index] = data
end
