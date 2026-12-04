local MiniUIMergeAccountMainModel = Class("MiniUIMergeAccountMainModel")

function MiniUIMergeAccountMainModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIMergeAccountMainModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeAccountMainModel:getIncomingParam()
  return self.data.incomingParam
end
