local ResPoolManageResModel = Class("ResPoolManageResModel", ClassList.UIBaseModel)

function ResPoolManageResModel:Create(param)
  return ClassList.ResPoolManageResModel.new(param)
end

function ResPoolManageResModel:Init(param)
  self.super:Init(param)
end

function ResPoolManageResModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  local incomingParam = self.data.incomingParam
  self.data.manageType = incomingParam.manageType
  self.data.data = incomingParam.data
  self.data.callBack = incomingParam.callBack
  self.data.iconFormat = 1
  self.data.check = true
  self.data.toFolderName = incomingParam.toFolderName
  if #self.data.data == 0 then
    print("nodata", debug.traceback())
  end
end

function ResPoolManageResModel:PrepareData()
  self.data.iconFormat = self.data.data[1].iconFormat
end
