local UGCSelectorMainModel = Class("UGCSelectorMainModel", ClassList.UIBaseModel)

function UGCSelectorMainModel:Create(param)
  return ClassList.UGCSelectorMainModel.new(param)
end

function UGCSelectorMainModel:Init(param)
  self.incomingParam = param
  self.ShowType = {
    PARAM = 1,
    ADDMODE = 2,
    VAREIDT = 3,
    INVALID = 255
  }
end
