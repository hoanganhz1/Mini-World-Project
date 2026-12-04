local MiniUIPetExploreFoodSelectMainModel = Class("MiniUIPetExploreFoodSelectMainModel")

function MiniUIPetExploreFoodSelectMainModel:init(pagram)
  self.data = {}
  self.data.param = pagram
end

function MiniUIPetExploreFoodSelectMainModel:GetIncomingParam()
  return self.data.param
end
