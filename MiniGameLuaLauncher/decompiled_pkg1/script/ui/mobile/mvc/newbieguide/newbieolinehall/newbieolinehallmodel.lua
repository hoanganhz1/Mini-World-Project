local NewbieOlineHallModel = Class("NewbieOlineHallModel", ClassList.UIBaseModel)

function NewbieOlineHallModel:Create(params)
  return ClassList.NewbieOlineHallModel.new(params)
end

function NewbieOlineHallModel:Init(param)
  self.super:Init(param)
  Log("=======NewbieOlineHallModel:Init()=======")
  self.data.mapDatas = {}
  self.data.tempMapIds = {}
  self.data.changeRequesting = false
  self.data.enterRoomRequesting = false
  self.data.goPlayingFlag = false
  self.data.curEnterRoomMapId = 0
  self.data.mapInfo = nil
end

function NewbieOlineHallModel:ParseMapData(srcData)
  print(srcData, "ParseMapData")
  self.data.mapDatas = srcData
  self.data.tempMapIds = {}
  for key, _ in pairs(srcData) do
    self.data.tempMapIds[#self.data.tempMapIds + 1] = key
  end
end

function NewbieOlineHallModel:GetMapDataByMapId(MapId)
  local tempIndex = 1
  for key, value in pairs(self.data.mapDatas) do
    if key == MapId then
      return tempIndex, value
    end
    tempIndex = tempIndex + 1
  end
  return tempIndex, nil
end

function NewbieOlineHallModel:GetCurShowMapIds()
  return self.data.tempMapIds
end

function NewbieOlineHallModel:GetMapDatas()
  return self.data.mapDatas
end

function NewbieOlineHallModel:GetChangeRequesting()
  return self.data.changeRequesting
end

function NewbieOlineHallModel:SetChangeRequesting(changing)
  self.data.changeRequesting = changing
end

function NewbieOlineHallModel:GetEnterRoomRequesting()
  return self.data.enterRoomRequesting
end

function NewbieOlineHallModel:SetEnterRoomRequesting(reqing)
  self.data.enterRoomRequesting = reqing
end

function NewbieOlineHallModel:GetCurEnterRoomMapId()
  return self.data.curEnterRoomMapId
end

function NewbieOlineHallModel:SetCurEnterRoomMapId(mapId)
  self.data.curEnterRoomMapId = mapId
end

function NewbieOlineHallModel:GetGoPlayingFlag()
  return self.data.goPlayingFlag
end

function NewbieOlineHallModel:SetGoPlayingFlag(flag)
  self.data.goPlayingFlag = flag
end

function NewbieOlineHallModel:SetMapInfo(map)
  self.data.mapInfo = map
end

function NewbieOlineHallModel:GetMapInfo()
  return self.data.mapInfo
end
