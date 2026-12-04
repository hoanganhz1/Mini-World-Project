local UGCSelectorCustomViewModel = ClassEx("UGCSelectorCustomViewModel")

function UGCSelectorCustomViewModel:Create(param)
  return ClassList.UGCSelectorCustomViewModel.new(param)
end

function UGCSelectorCustomViewModel:Init(param)
  self.incomingParam = param.incomingParam
end
