local AICustomViewModel = ClassEx("AICustomViewModel")

function AICustomViewModel:Create(param)
  return ClassList.AICustomViewModel.new(param)
end

function AICustomViewModel:Init(param)
  self.incomingParam = param.incomingParam
end
