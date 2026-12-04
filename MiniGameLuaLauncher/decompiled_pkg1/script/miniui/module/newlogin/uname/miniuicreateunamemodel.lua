local MiniUICreateUnameModel = Class("MiniUICreateUnameModel", ClassList.UIBaseModel)

function MiniUICreateUnameModel:Create(param)
  return ClassList.MiniUICreateUnameModel.new(param)
end

function MiniUICreateUnameModel:SetUserName(uname)
  self.uname = uname
end

function MiniUICreateUnameModel:GetUserName()
  return self.uname or ""
end

function MiniUICreateUnameModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.incommingParam = deep_copy_table(param)
end

function MiniUICreateUnameModel:GetOriginalIncomingParam()
  return self.incommingParam
end

function MiniUICreateUnameModel:SetShowType(type)
  self.showType = type
end

function MiniUICreateUnameModel:GetShowType()
  return self.showType
end

function MiniUICreateUnameModel:GetSaveFuncCallback()
  return self.data.saveFuncCallback
end

function MiniUICreateUnameModel:SetSaveFuncCallback(callback)
  self.data.saveFuncCallback = callback
end
