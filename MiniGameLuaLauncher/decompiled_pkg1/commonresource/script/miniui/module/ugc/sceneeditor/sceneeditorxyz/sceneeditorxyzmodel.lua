local SceneEditorXyzModel = Class("SceneEditorXyzModel")

function SceneEditorXyzModel:Create(param)
  return ClassList.SceneEditorXyzModel.new(param)
end

function SceneEditorXyzModel:Init(param)
  self.data = {}
  self.data.adsorMode = SceneEditorUIDef.adsorbMode.free
  self.data.opType = SceneEditorUIDef.xyzOpType.rotate
  self.data.opMode = {
    [SceneEditorUIDef.xyzOpType.pos] = SceneEditorUIDef.xyzOpMode.pos_global,
    [SceneEditorUIDef.xyzOpType.rotate] = SceneEditorUIDef.xyzOpMode.rotate_free,
    [SceneEditorUIDef.xyzOpType.scale] = SceneEditorUIDef.xyzOpMode.scale_free
  }
  self.data.axle = "X"
  self.data.objId = nil
end

function SceneEditorXyzModel:GetAdsorbMode()
  return self.data.adsorMode
end

function SceneEditorXyzModel:SetAdsorbMode(mode)
  self.data.adsorMode = mode
end

function SceneEditorXyzModel:GetXyzOpType()
  return self.data.opType
end

function SceneEditorXyzModel:SetXyzOpType(ty)
  self.data.opType = ty
end

function SceneEditorXyzModel:GetXyzOpMode()
  return self.data.opMode[self.data.opType]
end

function SceneEditorXyzModel:SetXyzOpMode(mode)
  self.data.opMode[self.data.opType] = mode
end

function SceneEditorXyzModel:GetAxleType()
  return self.data.axle
end

function SceneEditorXyzModel:SetAxleType(ty)
  self.data.axle = ty
end

function SceneEditorXyzModel:ChangeAxleType()
  local cfg = {
    X = "Y",
    Y = "Z",
    Z = "X"
  }
  self.data.axle = cfg[self.data.axle]
  return self.data.axle
end

function SceneEditorXyzModel:GetCurObjId()
  return self.data.objId
end

function SceneEditorXyzModel:SetCurObjId(objId)
  self.data.objId = objId
end

function SceneEditorXyzModel:GetCurPropertyId()
  local cfg = {
    [SceneEditorUIDef.xyzOpType.pos] = "position",
    [SceneEditorUIDef.xyzOpType.rotate] = "rotation",
    [SceneEditorUIDef.xyzOpType.scale] = "scale"
  }
  return cfg[self.data.opType] or "position"
end

function SceneEditorXyzModel:GetSetFunctionName()
  local cfg = {
    [SceneEditorUIDef.xyzOpType.pos] = "SetPosition",
    [SceneEditorUIDef.xyzOpType.rotate] = "SetRotation",
    [SceneEditorUIDef.xyzOpType.scale] = "SetScale"
  }
  return cfg[self.data.opType] or "SetPosition"
end

function SceneEditorXyzModel:GetAxleKey()
  local cfg = {
    X = "x",
    Y = "y",
    Z = "z"
  }
  return cfg[self.data.axle] or "x"
end

function SceneEditorXyzModel:GetAxleIndex()
  local cfg = {
    X = 1,
    Y = 2,
    Z = 3
  }
  return cfg[self.data.axle] or 1
end

function SceneEditorXyzModel:GetStride()
  local cfg = {
    [SceneEditorUIDef.xyzOpType.pos] = 10,
    [SceneEditorUIDef.xyzOpType.rotate] = 1,
    [SceneEditorUIDef.xyzOpType.scale] = 0.1
  }
  if self.data.adsorMode == SceneEditorUIDef.adsorbMode.mesh then
    cfg[SceneEditorUIDef.xyzOpType.pos] = 100
  end
  return cfg[self.data.opType] or 1
end
