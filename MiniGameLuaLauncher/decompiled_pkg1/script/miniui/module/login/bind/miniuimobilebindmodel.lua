local MiniUIMobileBindModel = Class("MiniUIMobileBindModel")

function MiniUIMobileBindModel:init(param, define)
  self.define = define
  self.data = {}
  self.data.BindType = self.define.BindType.Bind
  self:setIncomingParam(param)
end

function MiniUIMobileBindModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMobileBindModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMobileBindModel:getBindType()
  return self.data.BindType
end

function MiniUIMobileBindModel:setBindType(bindType)
  if bindType and self.data.BindType ~= bindType then
    self.data.BindType = bindType
  end
end
