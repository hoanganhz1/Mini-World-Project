local MiniUILoginResultModel = Class("MiniUILoginResultModel", ClassList.UIBaseModel)

function MiniUILoginResultModel:Create(param)
  return ClassList.MiniUILoginResultModel.new(param)
end

function MiniUILoginResultModel:SetCallbackFunc(func)
  self.data.callfunc = func
end

function MiniUILoginResultModel:GetCallbackFunc()
  return self.data.callfunc
end
