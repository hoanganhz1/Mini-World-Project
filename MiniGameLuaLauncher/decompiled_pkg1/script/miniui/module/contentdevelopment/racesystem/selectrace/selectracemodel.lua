local SelectRaceModel = Class("SelectRaceModel", ClassList.UIBaseModel)

function SelectRaceModel:Create(param)
  return ClassList.SelectRaceModel.new(param)
end

function SelectRaceModel:Init(param)
  self.super:Init(param)
end

function SelectRaceModel:SetIncomingParam(param)
  self.mapId = param.mapId
  self.raceInfo = param.raceInfo
  self.callback = param.callback
end

function SelectRaceModel:GetMapId()
  return self.mapId
end

function SelectRaceModel:GetRaceInfo()
  return self.raceInfo
end

function SelectRaceModel:GetCallback()
  return self.callback
end

function SelectRaceModel:GetRaceListData(callback)
  local function RespCb(data)
    if callback then
      if data then
        self.raceListData = data.eventList
        
        callback(self.raceListData)
      else
        callback(nil)
      end
    end
  end
  
  GetInst("SelectRaceService"):ReqRaceList(RespCb)
end

function SelectRaceModel:GetRaceDataByIdx(idx)
  return self.raceListData[idx]
end

function SelectRaceModel:GetTraceData(raceIdx)
  if self.raceListData then
    return self.raceListData[raceIdx].divisionList
  end
  return nil
end

function SelectRaceModel:GetTraceDataByIdx(raceIdx, traceIdx)
  if self.raceListData then
    local traceData = self.raceListData[raceIdx]
    if traceData.divisionList then
      return traceData.divisionList[traceIdx]
    end
  end
  return nil
end

function SelectRaceModel:GetSetIdByRaceId(raceId)
  if self.raceListData then
    for index, value in ipairs(self.raceListData) do
      if raceId == value.id then
        return index
      end
    end
  end
  return nil
end

function SelectRaceModel:GetSetIdByTraceId(raceId, traceId)
  if self.raceListData and self.raceListData[raceId] then
    local traceData = self.raceListData[raceId]
    if traceData.divisionList then
      for index, value in ipairs(traceData.divisionList) do
        if traceId == value then
          return index
        end
      end
    end
  end
  return nil
end
