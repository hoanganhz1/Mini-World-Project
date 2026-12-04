local MiniUIMergePwdLoginModel = Class("MiniUIMergePwdLoginModel")

function MiniUIMergePwdLoginModel:init(param)
  self.data = {}
  self.data.question = ""
  self:setIncomingParam(param)
end

function MiniUIMergePwdLoginModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergePwdLoginModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMergePwdLoginModel:setQuestion(question)
  self.data.question = question
end

function MiniUIMergePwdLoginModel:getQuestion()
  return self.data.question
end

function MiniUIMergePwdLoginModel:setLoginData(loginData)
  self.data.loginData = loginData
end

function MiniUIMergePwdLoginModel:getLoginData()
  return self.data.loginData
end

function MiniUIMergePwdLoginModel:setAccountType(type)
  self.data.loginData.accountType = type
end

function MiniUIMergePwdLoginModel:getAccountType()
  return self.data.loginData.accountType
end
