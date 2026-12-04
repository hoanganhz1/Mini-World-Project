local StarStationStarTravelFrameModel = Class("StarStationStarTravelFrameModel", ClassList.UIBaseModel)

function StarStationStarTravelFrameModel:Create(param)
  return ClassList.StarStationStarTravelFrameModel.new(param)
end

function StarStationStarTravelFrameModel:Init(param)
  self.super:Init(param)
  self.selectIdx = 0
  self.curMapIdx = -1
  self.stationId = 0
  self.readOnly = false
end

function StarStationStarTravelFrameModel:SetIncomingParam(param)
  self.readOnly = param.readOnly or false
  self.stationId = param.starStationID or 0
end

function StarStationStarTravelFrameModel:getCostStar(srcMapID, destMapID)
  if CurWorld and (CurWorld:isGameMakerRunMode() or CurWorld:isSurviveMode() or CurWorld:isFreeMode() or CurWorld:isCreateRunMode() or CurWorld:isExtremityMode()) then
    return GetStarStationTransferCostStar(srcMapID, destMapID) or 5
  end
  return 0
end
