local NormalRoomDetailModel = Class("NormalRoomDetailModel", ClassList.UIBaseModel)

function NormalRoomDetailModel:Create(param)
  return ClassList.NormalRoomDetailModel.new(param)
end

function NormalRoomDetailModel:Init()
  self:Reset()
end

function NormalRoomDetailModel:Reset()
  self:SetIncomingParam({})
end

function NormalRoomDetailModel:CheckIncomingParam()
  local param = self:GetIncomingParam()
  if param.roomDesc and type(param.roomDesc.owneruin) == "number" and param.roomDesc.owneruin > 0 then
    return true
  end
  return false
end

function NormalRoomDetailModel:GetRoomDesc()
  return self:GetIncomingParam().roomDesc or {}
end

function NormalRoomDetailModel:GetReportSlot()
  return self:GetIncomingParam().reportSlot or 0
end

function NormalRoomDetailModel:GetReportTraceid()
  return self:GetIncomingParam().trace_id or ""
end
