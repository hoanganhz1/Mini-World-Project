local PvpCompetitionModel = Class("PvpCompetitionModel", ClassList.UIBaseModel)

function PvpCompetitionModel:Create(param)
  return ClassList.PvpCompetitionModel.new(param)
end

function PvpCompetitionModel:Init(param)
  self.data = {}
  self.data.listData = {}
  self:setIncomingParam(param)
  self.data.ownInfo = {}
end

function PvpCompetitionModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function PvpCompetitionModel:getIncomingParam()
  return self.data.incomingParam
end

function PvpCompetitionModel:getOwnInfo()
  return self.data.ownInfo
end

function PvpCompetitionModel:setOwnInfo(data)
  self.data.ownInfo = data
end
