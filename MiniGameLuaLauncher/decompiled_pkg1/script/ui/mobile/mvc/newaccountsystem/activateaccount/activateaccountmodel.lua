local ActivateAccountModel = Class("ActivateAccountModel", ClassList.UIBaseModel)

function ActivateAccountModel:Create(param)
  return ClassList.ActivateAccountModel.new(param)
end

function ActivateAccountModel:Init(param)
  self:Reset()
end

function ActivateAccountModel:Reset()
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
end

function ActivateAccountModel:GetSaveData()
  return self.data.SaveData
end

function ActivateAccountModel:SetSaveData(dataInfo)
  if dataInfo then
    self.data.SaveData = dataInfo
  end
end

function ActivateAccountModel:GetCurUin()
  if self.data.Uin == 0 then
    self.data.Uin = AccountManager:getUin()
  end
  return self.data.Uin
end

function ActivateAccountModel:SetCurUin(uin)
  if uin and self.data.Uin ~= uin then
    self.data.Uin = uin
  end
end

function ActivateAccountModel:GetVCCode()
  return self.data.VCCode
end

function ActivateAccountModel:SetVCCode(code)
  if code and self.data.VCCode ~= code then
    self.data.VCCode = code
  end
end

function ActivateAccountModel:GetActivateType()
  return self.data.ActivateType
end

function ActivateAccountModel:SetActivateType(activate)
  if activate and self.data.ActivateType ~= activate then
    self.data.ActivateType = activate
  end
end

function ActivateAccountModel:GetSelectQue()
  return self.data.SelectQue
end

function ActivateAccountModel:SetSelectQue(selectQue)
  if selectQue and self.data.SelectQue ~= selectQue then
    self.data.SelectQue = selectQue
  end
end

function ActivateAccountModel:GetCurQuestion()
  return self.data.CurQuestion
end

function ActivateAccountModel:SetCurQuestion(curQuestion)
  if curQuestion and self.data.CurQuestion ~= curQuestion then
    self.data.CurQuestion = curQuestion
  end
end

function ActivateAccountModel:GetPassWord()
  return self.data.PassWord
end

function ActivateAccountModel:SetPassWord(pw)
  if pw and self.data.PassWord ~= pw then
    self.data.PassWord = pw
  end
end

function ActivateAccountModel:GetQuePassWordQue(id)
  return self.data.Quesition[id].questionId
end

function ActivateAccountModel:GetQuePassWordPW(id)
  return self.data.Quesition[id].password
end

function ActivateAccountModel:SetQuePassWordQue(id, questionId)
  if id and questionId then
    self.data.Quesition[id].questionId = questionId
  end
end

function ActivateAccountModel:SetQuePassWordPW(id, pw)
  if id and pw then
    self.data.Quesition[id].password = pw
  end
end
