local InlayModel = Class("InlayModel", ClassList.UIBaseModel)

function InlayModel:Create(param)
  return ClassList.InlayModel.new(param)
end

function InlayModel:Init()
  self.data.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    modelScale = 1,
    viewAngle = 0
  }
end

function InlayModel:GetModelViewData()
  return self.data.modelViewData
end

function InlayModel:SetModelViewData(viewData)
  self.data.modelViewData = viewData
end
