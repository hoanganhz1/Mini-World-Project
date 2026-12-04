local VisualCodeCustomViewModel = ClassEx("VisualCodeCustomViewModel")

function VisualCodeCustomViewModel:Create(param)
  return ClassList.VisualCodeCustomViewModel.new(param)
end

function VisualCodeCustomViewModel:Init(param)
  self.incomingParam = param.incomingParam
end
