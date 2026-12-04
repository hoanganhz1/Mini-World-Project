local MiniUINewAccountBindSelModel = Class("MiniUINewAccountBindSelModel")

function MiniUINewAccountBindSelModel:init(param, define)
  self.define = define
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUINewAccountBindSelModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountBindSelModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUINewAccountBindSelModel:getBindSubFeaure(tag)
  return self.data.incomingParam.subFeature[tag]
end

function MiniUINewAccountBindSelModel:getBindNumber(tag)
  return self.data.incomingParam.numbers[tag]
end

function MiniUINewAccountBindSelModel:getBindChangeBindSwitch()
  return self.data.incomingParam.cBindSwitch
end
