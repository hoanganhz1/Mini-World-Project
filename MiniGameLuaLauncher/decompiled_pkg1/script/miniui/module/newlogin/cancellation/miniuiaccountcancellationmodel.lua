local MiniUIAccountCancellationModel = Class("MiniUIAccountCancellationModel", ClassList.UIBaseModel)

function MiniUIAccountCancellationModel:Create(param)
  return ClassList.MiniUIAccountCancellationModel.new(param)
end

function MiniUIAccountCancellationModel:GetAccountType()
  return self.data.accountType or 0
end

function MiniUIAccountCancellationModel:SetAccountType(accType)
  self.data.accountType = accType
end
