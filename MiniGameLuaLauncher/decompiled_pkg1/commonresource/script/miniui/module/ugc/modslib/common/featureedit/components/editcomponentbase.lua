local EditComponentBase = ClassEx("EditComponentBase")

function EditComponentBase:Init(param)
  if param then
    self.idx = param.idx
    self.root = param.root
    self.param = param.param
    self.model = param.model
    self.callBack = param.callBack
  end
end

function EditComponentBase:OnRemove()
end

function EditComponentBase:SetComponentId(id)
  self.componentId = id
end

function EditComponentBase:GetComponentId()
  return self.componentId
end
