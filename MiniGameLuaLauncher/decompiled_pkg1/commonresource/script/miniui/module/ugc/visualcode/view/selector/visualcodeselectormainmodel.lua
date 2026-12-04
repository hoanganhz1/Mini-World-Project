local VisualCodeSelectorMainModel = ClassEx("VisualCodeSelectorMainModel")

function VisualCodeSelectorMainModel:Create(param)
  return ClassList.VisualCodeSelectorMainModel.new(param)
end

function VisualCodeSelectorMainModel:Init(param)
  self.incomingParam = param.incomingParam
  self.ShowType = {
    PARAM = 1,
    ADDMODE = 2,
    VAREIDT = 3,
    INVALID = 255
  }
end
