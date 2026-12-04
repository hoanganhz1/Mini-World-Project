local ScoreRankMainModel = Class("ScoreRankMainModel", ClassList.UIBaseModel)

function ScoreRankMainModel:Create(param)
  return ClassList.ScoreRankMainModel.new(param)
end

function ScoreRankMainModel:Init(param)
end

function ScoreRankMainModel:SetIncomingParam(param)
  self.playScoreList = {}
  if param and param.playScoreList and type(param.playScoreList) == "table" then
    self.playScoreList = param.playScoreList
  end
end

function ScoreRankMainModel:getPlayScoreList()
  return self.playScoreList
end
