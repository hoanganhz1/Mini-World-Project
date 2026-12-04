local StarStationTransferModel = Class("StarStationTransferModel", ClassList.UIBaseModel)

function StarStationTransferModel:Create(param)
  return ClassList.StarStationTransferModel.new(param)
end

function StarStationTransferModel:Init()
end

function StarStationTransferModel:getCostStar(srcMapID, destMapID)
  if CurWorld and (CurWorld:isGameMakerRunMode() or CurWorld:isSurviveMode() or CurWorld:isFreeMode() or CurWorld:isCreateRunMode() or CurWorld:isExtremityMode()) then
    return GetStarStationTransferCostStar(srcMapID, destMapID) or 5
  end
  return 0
end
