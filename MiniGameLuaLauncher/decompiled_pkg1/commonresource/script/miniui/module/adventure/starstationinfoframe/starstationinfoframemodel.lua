local StarStationInfoFrameModel = Class("StarStationInfoFrameModel", ClassList.UIBaseModel)

function StarStationInfoFrameModel:Create(param)
  return ClassList.StarStationInfoFrameModel.new(param)
end

function StarStationInfoFrameModel:Init(param)
  self.super:Init(param)
  self.status = STARSTATION_INACTIVE
  self.starStationID = 0
  self.destStarStationID = 0
  self.destMapID = 0
  self.destStarStationName = ""
end

function StarStationInfoFrameModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.destMapID = param.destMapID or 0
  self.destStarStationID = param.destStarStationID or 0
  self.starStationID = param.starStationID or 0
  self.status = param.status or STARSTATION_INACTIVE
  local transferDef = StarStationTransferMgr:getStarStationDef(self.destStarStationID)
  if transferDef then
    self.destStarStationName = transferDef.starStationName
  else
    self.destStarStationName = GetStarStationName(self.destMapID, 0)
  end
end

function StarStationInfoFrameModel:setStatus(status)
  self.status = status
end

function StarStationInfoFrameModel:checkCountdown()
  return self.status == STARSTATION_TRANSFERING
end
