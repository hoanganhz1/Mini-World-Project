local StarStationTransferFrameModel = Class("StarStationTransferFrameModel", ClassList.UIBaseModel)

function StarStationTransferFrameModel:Create(param)
  return ClassList.StarStationTransferFrameModel.new(param)
end

function StarStationTransferFrameModel:getCostStar(srcMapID, destMapID)
  if CurWorld and (CurWorld:isGameMakerRunMode() or CurWorld:isSurviveMode() or CurWorld:isFreeMode() or CurWorld:isCreateRunMode() or CurWorld:isExtremityMode()) then
    return GetStarStationTransferCostStar(srcMapID, destMapID) or 5
  end
  return 0
end

function StarStationTransferFrameModel:Init(param)
  self.super:Init(param)
  self.chooseIndex = 1
  self:SetIncomingParam(param)
end

function StarStationTransferFrameModel:setChooseIndex(idx)
  self.chooseIndex = idx
end

function StarStationTransferFrameModel:getChooseIndex()
  return self.chooseIndex
end

function StarStationTransferFrameModel:SetIncomingParam(param)
  self.isSanjiaomen = param.isSanjiaomen or false
  self.srcStarStationID = param.srcStarStationID or 0
  self.destMapID = param.destMapID or 1
  self.selectItemIndex = 1
  self.destStarStationList = param.destStarStationList or {}
  local transferDef = StarStationTransferMgr:getStarStationDef(self.srcStarStationID)
  if self.isSanjiaomen then
    self.srcStarStationName = GetS(80036)
    self.costStar = self:getCostStar(self.destMapID, self.destMapID)
  else
    if transferDef then
      self.srcMapID = transferDef.mapID
      self.srcStarStationName = transferDef.starStationName
    else
      self.srcMapID = nil
      self.srcStarStationName = ""
    end
    self.costStar = self:getCostStar(self.srcMapID, self.destMapID)
  end
end
