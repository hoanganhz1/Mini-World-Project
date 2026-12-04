local CommonCompetitionModel = Class("CommonCompetitionModel", ClassList.UIBaseModel)

function CommonCompetitionModel:Create(param)
  return ClassList.CommonCompetitionModel.new(param)
end

function CommonCompetitionModel:Init(param)
  self.data = {}
  self.data.listData = {}
  self:setIncomingParam(param)
  self.data.ownInfo = {}
end

function CommonCompetitionModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function CommonCompetitionModel:getIncomingParam()
  return self.data.incomingParam
end

function CommonCompetitionModel:getOwnInfo()
  return self.data.ownInfo
end

function CommonCompetitionModel:setOwnInfo(data)
  self.data.ownInfo = data
end
