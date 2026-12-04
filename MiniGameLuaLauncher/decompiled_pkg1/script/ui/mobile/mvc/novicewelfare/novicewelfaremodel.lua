local noviceWelfareModel = Class("noviceWelfareModel", ClassList.UIBaseModel)

function noviceWelfareModel:Create(param)
  return ClassList.noviceWelfareModel.new(param)
end

function noviceWelfareModel:Init()
  self.data.welfare = {}
end

function noviceWelfareModel:Reset()
  self.data.welfare = {}
end

function noviceWelfareModel:GetWelfareData()
  return self.data.welfare
end

function noviceWelfareModel:SetWelfareData(data)
  self.data.welfare = data
end
