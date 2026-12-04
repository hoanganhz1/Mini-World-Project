local MiniUINewAccountLoginOffModel = Class("MiniUINewAccountLoginOffModel")

function MiniUINewAccountLoginOffModel:init(param, define)
  self.define = define
  self.data = {}
  self.data.failReason = {}
  self.data.isDeveloper = false
  self:setIncomingParam(param)
  self.data.incomingParam.numberPassword = ""
  self.data.incomingParam.questionPassword = {key = 0, value = ""}
end

function MiniUINewAccountLoginOffModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountLoginOffModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUINewAccountLoginOffModel:getLoginOffType()
  return self.data.incomingParam.type
end

function MiniUINewAccountLoginOffModel:getLoginOffUin()
  return self.data.incomingParam.uin
end

function MiniUINewAccountLoginOffModel:setLoginOffType(type)
  self.data.incomingParam.type = type
end

function MiniUINewAccountLoginOffModel:getQuestionList()
  return self.data.incomingParam.questionList
end

function MiniUINewAccountLoginOffModel:setNumberPassword(password)
  self.data.incomingParam.numberPassword = password or ""
end

function MiniUINewAccountLoginOffModel:getNumberPassword()
  return self.data.incomingParam.numberPassword
end

function MiniUINewAccountLoginOffModel:setDeveloperSts(bSure)
  self.data.isDeveloper = bSure or false
end

function MiniUINewAccountLoginOffModel:getDeveloperSts()
  return self.data.isDeveloper
end

function MiniUINewAccountLoginOffModel:setQuestionPassword(key, password)
  self.data.incomingParam.questionPassword = {
    key = key or 0,
    value = password or ""
  }
end

function MiniUINewAccountLoginOffModel:getQuestionPassword()
  return self.data.incomingParam.questionPassword
end

function MiniUINewAccountLoginOffModel:setFailReason(reason)
  self.data.failReason = reason or {}
end

function MiniUINewAccountLoginOffModel:getFailReason()
  return self.data.failReason
end
