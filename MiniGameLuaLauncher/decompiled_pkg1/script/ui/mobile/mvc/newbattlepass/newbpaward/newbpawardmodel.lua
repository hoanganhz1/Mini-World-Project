local NewBPAwardModel = Class("NewBPAwardModel", ClassList.UIBaseModel)

function NewBPAwardModel:Create(param)
  return ClassList.NewBPAwardModel.new(param)
end

function NewBPAwardModel:Init()
  self.data.awardData = {}
end

function NewBPAwardModel:SetAwardData(data)
  if data then
    self.data.awardData = data
  else
    self.data.awardData = {}
  end
end

function NewBPAwardModel:GetAwardData()
  return self.data.awardData
end

function NewBPAwardModel:GetAwardDataCount()
  return #self.data.awardData
end
