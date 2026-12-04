local MiniUINewAccountVerifyModel = Class("MiniUINewAccountVerifyModel")

function MiniUINewAccountVerifyModel:init(param, define)
  self.define = define
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUINewAccountVerifyModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountVerifyModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUINewAccountVerifyModel:getVerifyFeature()
  return self.data.incomingParam.feature
end

function MiniUINewAccountVerifyModel:getVerifySubFeature()
  return self.data.incomingParam.subFeature
end

function MiniUINewAccountVerifyModel:getVerifyType()
  return self.data.incomingParam.type
end

function MiniUINewAccountVerifyModel:setVerifyType(type)
  self.data.incomingParam.type = type
end

function MiniUINewAccountVerifyModel:getVerifyNumber(ty)
  local number = ""
  local numbers = self:getIncomingParam().numbers
  if numbers and type(numbers) == "table" then
    number = numbers[ty]
  end
  return number
end

function MiniUINewAccountVerifyModel:switchTitleBtDesc()
  local data = self.data.incomingParam.contents
  data.title, data.btDesc = data.btDesc, data.title
end
