local MiniUIRegisterResultModel = Class("MiniUIRegisterResultModel", ClassList.UIBaseModel)

function MiniUIRegisterResultModel:Create(param)
  return ClassList.MiniUIRegisterResultModel.new(param)
end

function MiniUIRegisterResultModel:SetCallbackFunc(func)
  self.data.callfunc = func
end

function MiniUIRegisterResultModel:GetCallbackFunc()
  return self.data.callfunc
end
