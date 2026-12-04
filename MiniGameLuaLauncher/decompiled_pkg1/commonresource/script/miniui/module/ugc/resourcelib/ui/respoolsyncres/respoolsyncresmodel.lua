local ResPoolSyncResModel = Class("ResPoolSyncResModel", ClassList.UIBaseModel)

function ResPoolSyncResModel:Create(param)
  return ClassList.ResPoolSyncResModel.new(param)
end

function ResPoolSyncResModel:Init(param)
  self.super:Init(param)
end

function ResPoolSyncResModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  local incomingParam = self.data.incomingParam
  self.data.manageType = incomingParam.manageType
  self.data.data = incomingParam.data
  self.data.callBack1 = incomingParam.callBack
  self.data.callBack2 = incomingParam.callBack2
  self.data.closeCallBack = incomingParam.closeCallBack
  self.data.iconFormat = 1
  self.data.check = true
  self.data.toFolderName = incomingParam.toFolderName
  if #self.data.data == 0 then
    print("nodata", debug.traceback())
  end
end

function ResPoolSyncResModel:PrepareData()
  self.data.iconFormat = self.data.data[1].iconFormat
end
