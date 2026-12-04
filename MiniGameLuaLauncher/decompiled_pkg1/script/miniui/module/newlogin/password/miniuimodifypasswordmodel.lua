local MiniUIModifyPasswordModel = Class("MiniUIModifyPasswordModel", ClassList.UIBaseModel)

function MiniUIModifyPasswordModel:Create(param)
  return ClassList.MiniUIModifyPasswordModel.new(param)
end

function MiniUIModifyPasswordModel:Init(param)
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

function MiniUIModifyPasswordModel:SetQuestionSwitch(bOpen)
  self.data.questionSwitch = bOpen
end

function MiniUIModifyPasswordModel:GetQuestionSwitch()
  return self.data.questionSwitch
end

function MiniUIModifyPasswordModel:GetEmail()
  return AccountSafetyManage:GetBindingEmail()
end

function MiniUIModifyPasswordModel:GetShowType()
  return self.data.ShowType
end

function MiniUIModifyPasswordModel:SetShowType(showType)
  if showType and self.data.ShowType ~= showType then
    self.data.ShowType = showType
  end
end

function MiniUIModifyPasswordModel:GetValidateType()
  return self.data.ValidateType
end

function MiniUIModifyPasswordModel:SetValidateType(validateType)
  if validateType and self.data.ValidateType ~= validateType then
    self.data.ValidateType = validateType
  end
end

function MiniUIModifyPasswordModel:SetQuePassWordQue(id, questionId)
  if id and questionId then
    self.data.Quesition[id].questionId = questionId
  end
end

function MiniUIModifyPasswordModel:GetQuePassWordQue(id)
  return self.data.Quesition[id].questionId
end

function MiniUIModifyPasswordModel:SetQuePassWordPW(id, pw)
  if id and pw then
    self.data.Quesition[id].password = pw
  end
end

function MiniUIModifyPasswordModel:GetQuePassWordPW(id)
  return self.data.Quesition[id].password
end

function MiniUIModifyPasswordModel:SetSaveData(data)
  if data then
    self.data.saveData = data
  end
end

function MiniUIModifyPasswordModel:GetSaveData()
  return self.data.saveData
end

function MiniUIModifyPasswordModel:GetPassWord()
  return self.data.PassWord
end

function MiniUIModifyPasswordModel:SetPassWord(pw)
  if pw and self.data.PassWord ~= pw then
    self.data.PassWord = pw
  end
end
