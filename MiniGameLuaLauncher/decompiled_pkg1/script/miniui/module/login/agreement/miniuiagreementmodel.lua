local MiniUIAgreementModel = Class("MiniUIAgreementModel")

function MiniUIAgreementModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIAgreementModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIAgreementModel:getIncomingParam()
  return self.data.incomingParam
end
