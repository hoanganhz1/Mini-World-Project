local GoogleAgreementModel = Class("GoogleAgreementModel")

function GoogleAgreementModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function GoogleAgreementModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function GoogleAgreementModel:getIncomingParam()
  return self.data.incomingParam
end
