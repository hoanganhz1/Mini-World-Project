local MiniUINewAccountBFModel = Class("MiniUINewAccountBFModel")

function MiniUINewAccountBFModel:init(param, define)
  self.define = define
  self.data = {}
  self:setIncomingParam(param)
  self:setSureContinueFlag(true)
  if self:getBFFeature() == NewAccountHelper.FEATURE_CHANGE then
    self:setSureContinueFlag(false)
  end
end

function MiniUINewAccountBFModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountBFModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUINewAccountBFModel:getBFType()
  return self.data.incomingParam.type
end

function MiniUINewAccountBFModel:setBFType(type)
  self.data.incomingParam.type = type
end

function MiniUINewAccountBFModel:getBFFeature()
  return self.data.incomingParam.feature
end

function MiniUINewAccountBFModel:getBFSubFeature()
  return self.data.incomingParam.subFeature
end

function MiniUINewAccountBFModel:getBFPreResult()
  return self.data.incomingParam.result
end

function MiniUINewAccountBFModel:getFindNumberStatus(type)
  return self.data.incomingParam.status[type]
end

function MiniUINewAccountBFModel:switchTitleBtDesc()
  local data = self.data.incomingParam.contents
  data.title, data.btDesc = data.btDesc, data.title
end

function MiniUINewAccountBFModel:getSureContinueFlag()
  return self.data.sureContinueFlag
end

function MiniUINewAccountBFModel:setSureContinueFlag(flag)
  self.data.sureContinueFlag = flag
end
