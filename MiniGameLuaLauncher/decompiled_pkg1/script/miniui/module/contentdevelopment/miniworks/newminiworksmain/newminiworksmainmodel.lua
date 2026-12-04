local NewMiniWorksMainModel = Class("NewMiniWorksMainModel", ClassList.UIBaseModel)

function NewMiniWorksMainModel:Create(param)
  return ClassList.NewMiniWorksMainModel.new(param)
end

function NewMiniWorksMainModel:Init()
  self.MapData = {}
  self.MapType = {}
end

function NewMiniWorksMainModel:SetConfig(config)
  self.config = config
end

function NewMiniWorksMainModel:SetMapData(index, data)
  self.MapData[index] = data
end

function NewMiniWorksMainModel:GetMapData(index)
  return self.MapData[index]
end

function NewMiniWorksMainModel:SetMapType(index, type)
  self.MapType[index] = type
end

function NewMiniWorksMainModel:GetMapType(index)
  return self.MapType[index]
end
