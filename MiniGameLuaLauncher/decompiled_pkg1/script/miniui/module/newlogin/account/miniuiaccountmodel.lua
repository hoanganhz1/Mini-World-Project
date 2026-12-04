local MiniUIAccountModel = Class("MiniUIAccountModel", ClassList.UIBaseModel)

function MiniUIAccountModel:Create(param)
  return ClassList.MiniUIAccountModel.new(param)
end

function MiniUIAccountModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.incommingParam = deep_copy_table(param)
end

function MiniUIAccountModel:GetOriginalIncomingParam()
  return self.incommingParam
end

function MiniUIAccountModel:GetShowType()
  return self.incommingParam.ShowType
end

function MiniUIAccountModel:SetShowType(showType)
  self.incommingParam.ShowType = showType
end

function MiniUIAccountModel:GetMiniAccount()
  return AccountManager:getUin()
end

function MiniUIAccountModel:SetUserName(uname)
  self.uname = uname
end

function MiniUIAccountModel:GetUserName()
  return self.uname or ""
end
