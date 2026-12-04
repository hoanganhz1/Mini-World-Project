local MiniUIActivateAccountModel = Class("MiniUIActivateAccountModel")

function MiniUIActivateAccountModel:init(param)
  self.data = {}
  self.data.selectdIndex = 0
  self.data.passWord = ""
  self.data.quesition = {
    [1] = {question = "", password = ""},
    [2] = {question = "", password = ""}
  }
  self.data.saveData = {}
  self.data.saveFuncCallback = nil
  self:setIncomingParam(param)
end

function MiniUIActivateAccountModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIActivateAccountModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIActivateAccountModel:getUIType()
  return self.data.incomingParam.showType
end

function MiniUIActivateAccountModel:getSelectdIndex()
  return self.data.selectdIndex
end

function MiniUIActivateAccountModel:setSelectdIndex(index)
  if index and self.data.selectdIndex ~= index then
    self.data.selectdIndex = index
  end
end

function MiniUIActivateAccountModel:setUserName(txt)
  self.data.username = txt
end

function MiniUIActivateAccountModel:getUserName()
  return self.data.username or ""
end

function MiniUIActivateAccountModel:getPassWord()
  return self.data.passWord
end

function MiniUIActivateAccountModel:setPassWord(pw)
  if pw and self.data.passWord ~= pw then
    self.data.passWord = pw
  end
end

function MiniUIActivateAccountModel:getQuePassWordQue(id)
  return self.data.quesition[id].question
end

function MiniUIActivateAccountModel:getQuePassWordPW(id)
  return self.data.quesition[id].password
end

function MiniUIActivateAccountModel:setQuePassWordQue(id, question)
  if id and question then
    self.data.quesition[id].question = question
  end
end

function MiniUIActivateAccountModel:setQuePassWordPW(id, pw)
  if id and pw then
    self.data.quesition[id].password = pw
  end
end

function MiniUIActivateAccountModel:getSaveData()
  return self.data.saveData or {}
end

function MiniUIActivateAccountModel:setSaveData(saveData)
  if saveData and self.data.saveData ~= saveData then
    self.data.saveData = saveData
  end
end

function MiniUIActivateAccountModel:GetSaveFuncCallback()
  return self.data.saveFuncCallback
end

function MiniUIActivateAccountModel:SetSaveFuncCallback(callback)
  self.data.saveFuncCallback = callback
end
