local PackingCMAdjustModel = Class("PackingCMAdjustModel", ClassList.UIBaseModel)

function PackingCMAdjustModel:Create(param)
  return ClassList.PackingCMAdjustModel.new(param)
end

function PackingCMAdjustModel:Init()
  self:InitData()
end

function PackingCMAdjustModel:InitData()
  self.data = {}
  self.data.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraPos = {
      x = 0,
      y = 0,
      z = 0
    },
    rotateDir = "",
    modelScale = 0.7,
    viewAngle = 0,
    touchStartX = -1,
    touchStartY = -1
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

function PackingCMAdjustModel:InitMaxOffset()
  self.data.offsetRange.minX, self.data.offsetRange.minY, self.data.offsetRange.minZ, self.data.offsetRange.maxX, self.data.offsetRange.maxY, self.data.offsetRange.maxZ = CustomModelPacking:getOffsetRange(self.data.offsetRange.minX, self.data.offsetRange.minY, self.data.offsetRange.minZ, self.data.offsetRange.maxX, self.data.offsetRange.maxY, self.data.offsetRange.maxZ)
end

function PackingCMAdjustModel:GetOffsetRange()
  return self.data.offsetRange
end

function PackingCMAdjustModel:ReSet()
  print("PackingCMAjustModel:ReSet:")
end

function PackingCMAdjustModel:GetModelViewData()
  return self.data.modelViewData
end

function PackingCMAdjustModel:SetModelViewData(viewData)
  self.data.modelViewData = viewData
end

function PackingCMAdjustModel:GetModelViewDataModelScale()
  return self.data.modelViewData.modelScale
end

function PackingCMAdjustModel:SetModelViewDataModelScale(modelScale)
  self.data.modelViewData.modelScale = modelScale
end

function PackingCMAdjustModel:GetPackingCMData()
  return self.data.packingCMData
end

function PackingCMAdjustModel:GetLineFrameShow()
  return self.data.lineFrameShow
end

function PackingCMAdjustModel:SetLineFrameShow(isShow)
  self.data.lineFrameShow = isShow
end
