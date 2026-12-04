local NewMiniWorksMainV2Model = Class("NewMiniWorksMainV2Model", ClassList.UIBaseModel)

function NewMiniWorksMainV2Model:Create(param)
  return ClassList.NewMiniWorksMainV2Model.new(param)
end

function NewMiniWorksMainV2Model:Init()
  self.MapData = {}
  self.MapType = {}
end

function NewMiniWorksMainV2Model:SetConfig(config)
  self.config = config
end

function NewMiniWorksMainV2Model:SetMapData(index, data)
  self.MapData[index] = data
end

function NewMiniWorksMainV2Model:GetMapData(index)
  return self.MapData[index]
end

function NewMiniWorksMainV2Model:SetMapType(index, type)
  self.MapType[index] = type
end

function NewMiniWorksMainV2Model:GetMapType(index)
  return self.MapType[index]
end
