local RSParamSelectorMainModel = ClassEx("RSParamSelectorMainModel")

function RSParamSelectorMainModel:Create(param)
  return ClassList.RSParamSelectorMainModel.new(param)
end

function RSParamSelectorMainModel:Init(param)
  self.incomingParam = param.incomingParam
end
