local MiniUIAccountVerifyModel = Class("MiniUIAccountVerifyModel", ClassList.UIBaseModel)

function MiniUIAccountVerifyModel:Create(param)
  return ClassList.MiniUIAccountVerifyModel.new(param)
end

function MiniUIAccountVerifyModel:SetBindCallFunc(func)
  self.data.bindCallback = func
end

function MiniUIAccountVerifyModel:GetBindCallFunc()
  return self.data.bindCallback
end
