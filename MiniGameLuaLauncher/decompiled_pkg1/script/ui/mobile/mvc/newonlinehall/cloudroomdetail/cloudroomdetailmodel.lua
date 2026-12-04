local CloudRoomDetailModel = Class("CloudRoomDetailModel", ClassList.UIBaseModel)

function CloudRoomDetailModel:Create(param)
  return ClassList.CloudRoomDetailModel.new(param)
end

function CloudRoomDetailModel:Init()
  self:Reset()
end

function CloudRoomDetailModel:Reset()
  self:SetIncomingParam({})
end

function CloudRoomDetailModel:CheckIncomingParam()
  local param = self:GetIncomingParam()
  if param.roomDesc and type(param.roomDesc._k_) == "string" and type(param.roleProfile) == "table" then
    return true
  end
  return false
end

function CloudRoomDetailModel:GetRoomDesc()
  return self:GetIncomingParam().roomDesc or {}
end

function CloudRoomDetailModel:GetReportSlot()
  return self:GetIncomingParam().reportSlot or 0
end

function CloudRoomDetailModel:GetRoomUinAndRoomID()
  local serverid = self:GetRoomDesc()._k_
  if serverid then
    return getRoomUinAndRoomID(serverid)
  end
end

function CloudRoomDetailModel:GetRoleProfile()
  return self:GetIncomingParam().roleProfile or {}
end

function CloudRoomDetailModel:GetReportTraceid()
  return self:GetIncomingParam().trace_id or ""
end
