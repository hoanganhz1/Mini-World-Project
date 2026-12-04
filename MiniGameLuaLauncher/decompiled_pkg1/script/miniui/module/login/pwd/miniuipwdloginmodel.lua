local MiniUIPwdLoginModel = Class("MiniUIPwdLoginModel")

function MiniUIPwdLoginModel:init(param)
  self.data = {}
  self.data.question = ""
  self:setIncomingParam(param)
end

function MiniUIPwdLoginModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIPwdLoginModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIPwdLoginModel:setQuestion(question)
  self.data.question = question
end

function MiniUIPwdLoginModel:getQuestion()
  return self.data.question
end

function MiniUIPwdLoginModel:setLoginData(loginData)
  self.data.loginData = loginData
end

function MiniUIPwdLoginModel:getLoginData()
  return self.data.loginData
end
