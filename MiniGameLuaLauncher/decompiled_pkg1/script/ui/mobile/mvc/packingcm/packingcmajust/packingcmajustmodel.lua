local PackingCMAjustModel = Class("PackingCMAjustModel", ClassList.UIBaseModel)

function PackingCMAjustModel:Create(param)
  return ClassList.PackingCMAjustModel.new(param)
end

function PackingCMAjustModel:Init()
  print("PackingCMAjustModel:Init:")
  self.data.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    modelScale = 0.7,
    viewAngle = 0
  }
  self.data.packingCMData = {
    offsetX = 0,
    offsetY = 0,
    offsetZ = 0,
    rotateType = PACKING_CM_RORATE_0
  }
  self.data.offsetRange = {
    minX = 0,
    minY = 0,
    minZ = 0,
    maxX = 0,
    maxY = 0,
    maxZ = 0
  }
  self.data.lineFrameShow = true
end

function PackingCMAjustModel:InitMaxOffset()
  self.data.offsetRange.minX, self.data.offsetRange.minY, self.data.offsetRange.minZ, self.data.offsetRange.maxX, self.data.offsetRange.maxY, self.data.offsetRange.maxZ = CustomModelPacking:getOffsetRange(self.data.offsetRange.minX, self.data.offsetRange.minY, self.data.offsetRange.minZ, self.data.offsetRange.maxX, self.data.offsetRange.maxY, self.data.offsetRange.maxZ)
end

function PackingCMAjustModel:GetOffsetRange()
  return self.data.offsetRange
end

function PackingCMAjustModel:ReSet()
  print("PackingCMAjustModel:ReSet:")
end

function PackingCMAjustModel:GetModelViewData()
  return self.data.modelViewData
end

function PackingCMAjustModel:SetModelViewData(viewData)
  self.data.modelViewData = viewData
end

function PackingCMAjustModel:GetModelViewDataModelScale()
  return self.data.modelViewData.modelScale
end

function PackingCMAjustModel:SetModelViewDataModelScale(modelScale)
  self.data.modelViewData.modelScale = modelScale
end

function PackingCMAjustModel:GetPackingCMData()
  return self.data.packingCMData
end

function PackingCMAjustModel:GetLineFrameShow()
  return self.data.lineFrameShow
end

function PackingCMAjustModel:SetLineFrameShow(isShow)
  self.data.lineFrameShow = isShow
end
