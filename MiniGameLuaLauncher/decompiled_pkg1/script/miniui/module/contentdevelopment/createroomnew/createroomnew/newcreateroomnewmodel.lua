local NewCreateRoomNewModel = Class("NewCreateRoomNewModel", ClassList.UIBaseModel)

function NewCreateRoomNewModel:Create(param)
  return ClassList.NewCreateRoomNewModel.new(param)
end

function NewCreateRoomNewModel:Init(param)
end

function NewCreateRoomNewModel:GetWorldInfo()
  if self:GetIncomingParam().owid then
    return AccountManager:findWorldDesc(self:GetIncomingParam().owid)
  elseif self:GetIncomingParam().mapInfo then
    return CreateWorldDescFromMap(self:GetIncomingParam().mapInfo)
  end
end

function NewCreateRoomNewModel:GetMapInfo()
  return self:GetIncomingParam().mapInfo
end
