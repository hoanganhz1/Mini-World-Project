local ResourceCenterImportModelModel = Class("ResourceCenterImportModelModel", ClassList.UIBaseModel)

function ResourceCenterImportModelModel:Create(param)
  return ClassList.ResourceCenterImportModelModel.new(param)
end

function ResourceCenterImportModelModel:Init(param)
  self.data.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraPos = {
      x = 0,
      y = 0,
      z = 0
    },
    rotateDir = "",
    modelScale = 1,
    viewAngle = 0,
    touchStartX = -1,
    touchStartY = -1
  }
end

function ResourceCenterImportModelModel:getIncomeName(...)
  local data = self.data.incomingParam
  return data.name or "new"
end

function ResourceCenterImportModelModel:GetModelViewData()
  return self.data.modelViewData
end

function ResourceCenterImportModelModel:SetModelViewData(viewData)
  self.data.modelViewData = viewData
end
