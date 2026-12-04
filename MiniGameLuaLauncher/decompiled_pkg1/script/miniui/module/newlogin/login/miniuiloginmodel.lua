local MiniUILoginModel = Class("MiniUILoginModel", ClassList.UIBaseModel)

function MiniUILoginModel:Create(param)
  return ClassList.MiniUILoginModel.new(param)
end

function MiniUILoginModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.incommingParam = deep_copy_table(param)
end

function MiniUILoginModel:GetOriginalIncomingParam()
  return self.incommingParam
end
