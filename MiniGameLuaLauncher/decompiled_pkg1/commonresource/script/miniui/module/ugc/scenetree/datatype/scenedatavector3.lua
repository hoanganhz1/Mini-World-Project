local SceneDataVector3 = ClassEx("SceneDataVector3", ClassList.SceneDataType)

function SceneDataVector3:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Vector3.type
  self.value = {
    x = 0,
    y = 0,
    z = 0
  }
end

function SceneDataVector3:SetX(x)
  self.value.x = x
  self:OnValueChanged()
end

function SceneDataVector3:SetY(y)
  self.value.y = y
  self:OnValueChanged()
end

function SceneDataVector3:SetZ(z)
  self.value.z = z
  self:OnValueChanged()
end

function SceneDataVector3:SetXYZ(x, y, z, onlyUI)
  self.value.x = x
  self.value.y = y
  self.value.z = z
  if onlyUI then
    self:ReportDirty()
  else
    self:OnValueChanged()
  end
end

function SceneDataVector3:ToSPType()
  return Mini.Vec3(self.value.x, self.value.y, self.value.z)
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
    desc.style = src.style
    desc.format = src.format
    desc.stride = src.stride
  end
  desc.minValue = src.minValue
  desc.maxValue = src.maxValue
  desc.stride = src.stride
end

function SceneDataVector3:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
end

function SceneDataVector3:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
end
