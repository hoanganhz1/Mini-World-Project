local MiniUISetPasswordModel = Class("MiniUISetPasswordModel", ClassList.UIBaseModel)

function MiniUISetPasswordModel:Create(param)
  return ClassList.MiniUISetPasswordModel.new(param)
end

function MiniUISetPasswordModel:SetIncomingParam(param)
  self.incommingParam = param
end

function MiniUISetPasswordModel:Init(param)
  self.super:Init(param)
  self.data.ActivateType = "Activate"
  self.data.Uin = 0
  self.data.VCCode = ""
  self.data.SelectQue = 0
  self.data.CurQuestion = 0
  self.data.PassWord = ""
  self.data.Quesition = {
    [1] = {questionId = 0, password = ""},
    [2] = {questionId = 0, password = ""}
  }
  self.data.SaveData = {}
  self.data.questionSwitch = false
end

function MiniUISetPasswordModel:GetSaveData()
  return self.data.SaveData
end

function MiniUISetPasswordModel:SetSaveData(dataInfo)
  if dataInfo then
    self.data.SaveData = dataInfo
  end
end

function MiniUISetPasswordModel:GetCurUin()
  if self.data.Uin == 0 then
    self.data.Uin = AccountManager:getUin()
  end
  return self.data.Uin
end

function MiniUISetPasswordModel:SetCurUin(uin)
  if uin and self.data.Uin ~= uin then
    self.data.Uin = uin
  end
end

function MiniUISetPasswordModel:GetVCCode()
  return self.data.VCCode
end

function MiniUISetPasswordModel:SetVCCode(code)
  if code and self.data.VCCode ~= code then
    self.data.VCCode = code
  end
end

function MiniUISetPasswordModel:GetActivateType()
  return self.data.ActivateType
end

function MiniUISetPasswordModel:SetActivateType(activate)
  if activate and self.data.ActivateType ~= activate then
    self.data.ActivateType = activate
  end
end

function MiniUISetPasswordModel:GetSelectQue()
  return self.data.SelectQue
end

function MiniUISetPasswordModel:SetSelectQue(selectQue)
  if selectQue and self.data.SelectQue ~= selectQue then
    self.data.SelectQue = selectQue
  end
end

function MiniUISetPasswordModel:GetCurQuestion()
  return self.data.CurQuestion
end

function MiniUISetPasswordModel:SetCurQuestion(curQuestion)
  if curQuestion and self.data.CurQuestion ~= curQuestion then
    self.data.CurQuestion = curQuestion
  end
end

function MiniUISetPasswordModel:GetPassWord()
  return self.data.PassWord
end

function MiniUISetPasswordModel:SetPassWord(pw)
  if pw and self.data.PassWord ~= pw then
    self.data.PassWord = pw
  end
end

function MiniUISetPasswordModel:GetQuePassWordQue(id)
  return self.data.Quesition[id].questionId
end

function MiniUISetPasswordModel:GetQuePassWordPW(id)
  return self.data.Quesition[id].password
end

function MiniUISetPasswordModel:SetQuePassWordQue(id, questionId)
  if id and questionId then
    self.data.Quesition[id].questionId = questionId
  end
end

function MiniUISetPasswordModel:SetQuePassWordPW(id, pw)
  if id and pw then
    self.data.Quesition[id].password = pw
  end
end

function MiniUISetPasswordModel:SetQuestionSwitch(bOpen)
  self.data.questionSwitch = bOpen
end

function MiniUISetPasswordModel:GetQuestionSwitch()
  return self.data.questionSwitch
end

function MiniUISetPasswordModel:SetCloseCallbackFunc(func)
  if self.incommingParam.cbfunc then
    self.closeCallbackFunc = self.incommingParam.cbfunc
  end
end

function MiniUISetPasswordModel:GetCloseCallbackFunc(func)
  return self.closeCallbackFunc
end
