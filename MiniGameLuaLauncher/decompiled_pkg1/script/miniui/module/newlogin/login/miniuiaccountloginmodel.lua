local MiniUIAccountLoginModel = Class("MiniUIAccountLoginModel", ClassList.UIBaseModel)

function MiniUIAccountLoginModel:Create(param)
  return ClassList.MiniUIAccountLoginModel.new(param)
end

function MiniUIAccountLoginModel:Init(param)
  self.super:Init(param)
  self.data.Quesition = {questionId = 0, password = ""}
end

function MiniUIAccountLoginModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.incommingParam = deep_copy_table(param)
end

function MiniUIAccountLoginModel:GetOriginalIncomingParam()
  return self.incommingParam
end

function MiniUIAccountLoginModel:SetQuePassWordQue(questionId)
  if questionId then
    self.data.Quesition.questionId = questionId
  end
end

function MiniUIAccountLoginModel:GetQuePassWordQue(id)
  return self.data.Quesition.questionId or ""
end

function MiniUIAccountLoginModel:SetLoginData(loginData)
  self.data.loginData = loginData
end

function MiniUIAccountLoginModel:GetLoginData()
  return self.data.loginData
end
