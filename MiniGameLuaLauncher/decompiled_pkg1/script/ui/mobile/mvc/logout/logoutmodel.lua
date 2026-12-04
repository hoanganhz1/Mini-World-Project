local LogoutModel = Class("LogoutModel", ClassList.UIBaseModel)

function LogoutModel:Create(param)
  return ClassList.LogoutModel.new(param)
end

function LogoutModel:Init()
  self.data.frameType = 1
  self.data.checkRet = {
    ret1 = 0,
    ret2 = {},
    ret3 = 0
  }
  self.data.curAccountType = 0
  self:Reset()
end

function LogoutModel:Reset()
end

function LogoutModel:SetAccountType(t)
  self.data.curAccountType = t
end

function LogoutModel:GetAccountType()
  return self.data.curAccountType
end
