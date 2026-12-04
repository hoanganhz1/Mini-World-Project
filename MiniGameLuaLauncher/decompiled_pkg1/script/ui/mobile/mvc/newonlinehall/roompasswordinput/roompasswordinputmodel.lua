local RoomPassWordInputModel = Class("RoomPassWordInputModel", ClassList.UIBaseModel)

function RoomPassWordInputModel:Create(param)
  return ClassList.RoomPassWordInputModel.new(param)
end

function RoomPassWordInputModel:Init()
  self:Reset()
end

function RoomPassWordInputModel:Reset()
  self:SetIncomingParam({})
end

function RoomPassWordInputModel:CheckIncomingParam()
  local param = self:GetIncomingParam()
  if type(param.callBack) == "function" then
    return true
  end
  return false
end

function RoomPassWordInputModel:GetCallBack()
  return self:GetIncomingParam().callBack or function()
  end
end

function RoomPassWordInputModel:GetCheckBoxSelStatus()
  if self.checkBoxSelStatus ~= nil then
    return self.checkBoxSelStatus
  end
  return false
end

function RoomPassWordInputModel:SetCheckBoxSelStatus(status)
  self.checkBoxSelStatus = status
end
