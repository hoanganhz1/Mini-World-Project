local CloudServerCreateRoomModel = Class("CloudServerCreateRoomModel", ClassList.UIBaseModel)

function CloudServerCreateRoomModel:Create(param)
  return ClassList.CloudServerCreateRoomModel.new(param)
end

function CloudServerCreateRoomModel:Init()
  self.data.TabType = 1
  self.data.MapIndex = 1
  self.data.MapBtnName = "CloudServerCreateRoomMapBoxBtn1"
  self.data.AllowFriends = false
  self.data.AllowWhiteList = false
  self.data.PassWord = false
  self.data.OpeningRoomMatModUuid = -1
  self.data.OldRoomName = ""
  self.data.OldRoomDesc = ""
  self.data.MyWorldList = {}
  self.data.MapIndexList = {}
end
