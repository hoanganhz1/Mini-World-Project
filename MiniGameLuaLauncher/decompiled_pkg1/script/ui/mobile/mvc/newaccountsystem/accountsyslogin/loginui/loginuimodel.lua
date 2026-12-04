local LoginUIModel = Class("LoginUIModel", ClassList.UIBaseModel)

function LoginUIModel:Create(param)
  return ClassList.LoginUIModel.new(param)
end

function LoginUIModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self.data.srcType = 2
  if param and param.srcType then
    self.data.srcType = param.srcType
  end
end

function LoginUIModel:Init()
  self.define.LoginType = {
    number = "NumberPwdLogin",
    text = "TextPwdLogin",
    wechat = "WeChatLogin",
    qq = "QQLogin",
    facebook = "FaceBookLogin"
  }
  self:SetCurLoginType(self.define.LoginType.number)
end

function LoginUIModel:SetCurLoginType(type)
  self.data.curLoginType = type
end

function LoginUIModel:GetCurLoginType()
  return self.data.curLoginType
end

function LoginUIModel:GetCurSrcType()
  return self.data.srcType
end
