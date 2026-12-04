local CommonAccountPlaneModel = Class("CommonAccountPlaneModel", ClassList.UIBaseModel)

function CommonAccountPlaneModel:Create(param)
  return ClassList.CommonAccountPlaneModel.new(param)
end

function CommonAccountPlaneModel:Init()
  self.data.ShowType = self.define.ShowType.RrtrieveAccount
end

function CommonAccountPlaneModel:GetShowType()
  return self.data.ShowType
end

function CommonAccountPlaneModel:SetShowType(showType)
  if showType and self.data.ShowType ~= showType then
    self.data.ShowType = showType
  end
end
