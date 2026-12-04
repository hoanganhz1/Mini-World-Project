local MiniUINewAccountLoginMoreModel = Class("MiniUINewAccountLoginMoreModel")

function MiniUINewAccountLoginMoreModel:init(param, define)
  self.define = define
  self.data = {}
  self:setIncomingParam(param)
  self.data.incomingParam.questionPassword = {key = 0, value = ""}
  self.data.incomingParam.numberPassword = ""
end

function MiniUINewAccountLoginMoreModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountLoginMoreModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUINewAccountLoginMoreModel:getLoginType()
  return self.data.incomingParam.type
end

function MiniUINewAccountLoginMoreModel:setLoginType(loginType)
  self.data.incomingParam.type = loginType
end

function MiniUINewAccountLoginMoreModel:getQuestionList()
  return self.data.incomingParam.questionList
end

function MiniUINewAccountLoginMoreModel:setNumberPassword(password)
  self.data.incomingParam.numberPassword = password or ""
end

function MiniUINewAccountLoginMoreModel:getNumberPassword()
  return self.data.incomingParam.numberPassword
end

function MiniUINewAccountLoginMoreModel:setQuestionPassword(key, password)
  self.data.incomingParam.questionPassword = {
    key = key or 0,
    value = password or ""
  }
end

function MiniUINewAccountLoginMoreModel:getQuestionPassword()
  return self.data.incomingParam.questionPassword
end
