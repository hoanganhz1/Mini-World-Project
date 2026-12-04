local AccountManageModel = Class("AccountManageModel", ClassList.UIBaseModel)

function AccountManageModel:Create(param)
  return ClassList.AccountManageModel.new(param)
end

function AccountManageModel:Init()
  self.data.ShowType = self.define.ShowType.LoginAccountManage
  self.data.MiniAccount = ""
end

function AccountManageModel:GetShowType()
  return self.data.ShowType
end

function AccountManageModel:SetShowType(showType)
  if showType and self.data.ShowType ~= showType then
    self.data.ShowType = showType
  end
end

function AccountManageModel:GetMiniAccount()
  return AccountManager:getUin()
end
