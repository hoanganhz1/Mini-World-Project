local MiniUIMobileQuickModel = Class("MiniUIMobileQuickModel")

function MiniUIMobileQuickModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIMobileQuickModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMobileQuickModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMobileQuickModel:getPolicyLink()
  if self.data.incomingParam.uiElement and type(self.data.incomingParam.uiElement) == "table" then
    return self.data.incomingParam.uiElement.privacyUrl or ""
  end
  return ""
end
