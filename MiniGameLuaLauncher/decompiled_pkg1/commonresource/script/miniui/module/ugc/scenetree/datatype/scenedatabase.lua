local SceneDataBase = ClassEx("SceneDataBase")

function SceneDataBase:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Empty.type
end

local function CopyMember(src, desc, serializetype)
  desc.__type__ = src.__type__ and src.__type__ or desc.__type__
end

function SceneDataBase:SerializeTo(desc, serializetype)
  desc.__type__ = self.__type__
end

function SceneDataBase:UnSerialize(cfg)
  self.__type__ = cfg.__type__ and cfg.__type__ or self.__type__
end

function SceneDataBase:SetType(type)
  self.__type__ = type
end

function SceneDataBase:GetType()
  return self.__type__
end

function SceneDataBase:Serialize(src, desc)
  desc.__type__ = src.__type__
end

function SceneDataBase:IsSceneData()
  return true
end
