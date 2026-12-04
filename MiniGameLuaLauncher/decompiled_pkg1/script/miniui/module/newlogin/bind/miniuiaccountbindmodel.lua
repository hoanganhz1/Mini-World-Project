local MiniUIAccountBindModel = Class("MiniUIAccountBindModel", ClassList.UIBaseModel)

function MiniUIAccountBindModel:Create(param)
  return ClassList.MiniUIAccountBindModel.new(param)
end

function MiniUIAccountBindModel:SetIncomingParam(param)
  self.incommingParam = param
end
