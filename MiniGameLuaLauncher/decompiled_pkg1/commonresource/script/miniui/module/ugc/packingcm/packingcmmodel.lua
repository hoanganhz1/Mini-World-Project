local PackingCMModel = Class("PackingCMModel", ClassList.UIBaseModel)

function PackingCMModel:Create(param)
  return ClassList.PackingCMModel.new(param)
end

function PackingCMModel:Init()
  self.data.packingMode = {}
end

function PackingCMModel:InitMapEditParam()
  self.data.packingMode = PACKING_CM_MODE_BLOCK
end

function PackingCMModel:GetPackingMode()
  return self.data.packingMode
end

function PackingCMModel:SetPackingMode(mode)
  self.data.packingMode = mode
end
