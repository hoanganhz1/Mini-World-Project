local AIEditorSelectorMainModel = ClassEx("AIEditorSelectorMainModel")

function AIEditorSelectorMainModel:Create(param)
  return ClassList.AIEditorSelectorMainModel.new(param)
end

function AIEditorSelectorMainModel:Init(param)
  self.incomingParam = param.incomingParam
  self.ShowType = {
    PARAM = 1,
    ADDMODE = 2,
    VAREIDT = 3,
    INVALID = 255
  }
end
