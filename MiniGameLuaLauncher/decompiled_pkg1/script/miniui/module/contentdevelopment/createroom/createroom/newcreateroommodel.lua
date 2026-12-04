local NewCreateRoomModel = Class("NewCreateRoomModel", ClassList.UIBaseModel)

function NewCreateRoomModel:Create(param)
  return ClassList.NewCreateRoomModel.new(param)
end

function NewCreateRoomModel:Init(param)
end

function NewCreateRoomModel:GetWorldInfo()
  if self:GetIncomingParam().owid then
    return AccountManager:findWorldDesc(self:GetIncomingParam().owid)
  elseif self:GetIncomingParam().mapInfo then
    return CreateWorldDescFromMap(self:GetIncomingParam().mapInfo)
  end
end

function NewCreateRoomModel:GetMapInfo()
  return self:GetIncomingParam().mapInfo
end
