local MiniUIAccountManageModel = Class("MiniUIAccountManageModel", ClassList.UIBaseModel)

function MiniUIAccountManageModel:Create(param)
  return ClassList.MiniUIAccountManageModel.new(param)
end

function MiniUIAccountManageModel:SetIncomingParam(param)
  self.incommingParam = param
end

function MiniUIAccountManageModel:GetShowType()
  return self.incommingParam.ShowType
end

function MiniUIAccountManageModel:SetShowType(showType)
  if showType and self.data.ShowType ~= showType then
    self.data.ShowType = showType
  end
end

function MiniUIAccountManageModel:GetMiniAccount()
  return AccountManager:getUin()
end

function MiniUIAccountManageModel:SetUserName(uname)
  self.uname = uname
end

function MiniUIAccountManageModel:GetUserName()
  return self.uname or ""
end
