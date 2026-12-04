local CompetitionRankModel = Class("CompetitionRankModel", ClassList.UIBaseModel)

function CompetitionRankModel:Create(param)
  return ClassList.CompetitionRankModel.new(param)
end

function CompetitionRankModel:Init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function CompetitionRankModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function CompetitionRankModel:getIncomingParam()
  return self.data.incomingParam
end

function CompetitionRankModel:getRankInfoById(idx)
  local rank = self.data.incomingParam.param.rank
  return rank[idx]
end
