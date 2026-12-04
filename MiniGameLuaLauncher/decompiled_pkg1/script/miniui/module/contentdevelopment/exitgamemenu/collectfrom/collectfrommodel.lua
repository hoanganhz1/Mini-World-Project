local collectFromModel = Class("collectFromModel", ClassList.UIBaseModel)

function collectFromModel:Create(param)
  return ClassList.collectFromModel.new(param)
end

function collectFromModel:Init(param)
  self.super:Init(param)
end

function collectFromModel:GetMapInfo()
  return self.data.incomingParam.mapinfo
end

function collectFromModel:GetMapName()
  return self.data.incomingParam.mapname
end

function collectFromModel:GetIsLocal()
  return self.data.incomingParam.localDate
end

function collectFromModel:GetIsPc()
  return self.data.incomingParam.ispc
end
