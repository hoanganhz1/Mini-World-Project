local MiniUINewAccountPWModel = Class("MiniUINewAccountPWModel")

function MiniUINewAccountPWModel:init(param, define)
  self.define = define
  self.data = {}
  self.data.numberPassword = ""
  self.data.questionPassword = {key = 0, value = ""}
  self:setIncomingParam(param)
end

function MiniUINewAccountPWModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountPWModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUINewAccountPWModel:getPasswordType()
  return self.data.incomingParam.type
end

function MiniUINewAccountPWModel:getPasswordFeature()
  return self.data.incomingParam.feature
end

function MiniUINewAccountPWModel:getPasswordUin()
  return self.data.incomingParam.uin
end

function MiniUINewAccountPWModel:getQuestionList()
  return self.data.incomingParam.questionList
end

function MiniUINewAccountPWModel:getModifyNumber()
  return self.data.incomingParam.number
end

function MiniUINewAccountPWModel:getModifyPreResult()
  return self.data.incomingParam.result
end

function MiniUINewAccountPWModel:getModifyVerifyCode()
  return self.data.incomingParam.verifyCode
end

function MiniUINewAccountPWModel:setNumberPassword(password)
  self.data.numberPassword = password or ""
end

function MiniUINewAccountPWModel:getNumberPassword()
  return self.data.numberPassword
end

function MiniUINewAccountPWModel:setQuestionPassword(key, password)
  self.data.questionPassword = {
    key = key or 0,
    value = password or ""
  }
end

function MiniUINewAccountPWModel:getQuestionPassword()
  return self.data.questionPassword
end
