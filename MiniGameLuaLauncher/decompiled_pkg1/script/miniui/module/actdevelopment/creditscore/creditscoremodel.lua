local CreditScoreModel = Class("CreditScoreModel")
local instance

function CreditScoreModel:GetInst()
  if instance == nil then
    instance = ClassList.CreditScoreModel.instance()
  end
  return instance
end

function CreditScoreModel:SetCreditScore(creditScore)
  self.creditScore = creditScore
end

function CreditScoreModel:GetCreditScore()
  return self.creditScore
end

function CreditScoreModel:SetCreditScoreUrl(url)
  self.creditScoreUrl = url
end

function CreditScoreModel:GetCreditScoreUrl()
  return self.creditScoreUrl
end

function CreditScoreModel:SetActionLimitData(data)
  self.actionLimitData = data
end

function CreditScoreModel:GetActionLimitData()
  return self.actionLimitData
end
