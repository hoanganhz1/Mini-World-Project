local CommonCompetitionRankModel = Class("CommonCompetitionRankModel", ClassList.UIBaseModel)

function CommonCompetitionRankModel:Create(param)
  return ClassList.CommonCompetitionRankModel.new(param)
end

function CommonCompetitionRankModel:Init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function CommonCompetitionRankModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function CommonCompetitionRankModel:getIncomingParam()
  return self.data.incomingParam
end

function CommonCompetitionRankModel:getRankInfoById(idx)
  local rank = self.data.incomingParam.param.rank
  return rank[idx]
end
