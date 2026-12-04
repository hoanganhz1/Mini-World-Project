local Physics = ComponentClass("Physics")
Physics.displayName = "\231\137\169\231\144\134"
Physics.ColliderShape = Mini.Enum({
  Sphere = 0,
  Box = 1,
  Capsule = 2,
  Mesh = 3
})
Physics.PhysicsType = Mini.Enum({
  None = 0,
  Dynamic = 1,
  Static = 2,
  Trigger = 3
})
Physics.LayerType = Mini.Enum({
  Ground = Rainbow.kLayerIndexCustom_GROUND,
  Obstacle = Rainbow.kLayerIndexCustom_OBSTACLE,
  FrontScene = Rainbow.kLayerIndexCustom_FRONT_SCENE,
  Player = Rainbow.kLayerIndexCustom_Player,
  Trigger = Rainbow.kLayerIndexCustom_Trigger,
  Effect = Rainbow.kLayerIndexCustom_Effect,
  DropItem = Rainbow.kLayerIndexCustom_DropItem,
  HUD = Rainbow.kLayerIndexCustom_HUD
})
Physics.propertys = {
  physicsType = {
    type = Physics.PhysicsType,
    default = Physics.PhysicsType.Static,
    displayName = UGCTools.GetS(300602),
    isNotSave = true,
    style = ComponentUIStyle.EnumController,
    Get = function(self)
      return self:GetPhysicsType()
    end,
    Set = function(self, value)
      self:SetPhysicsType(value)
    end,
    initSort = 2,
    sort = 1,
    children = {
      "colliderShapeEnter",
      "phyMaterialEnter",
      "mass",
      "drag",
      "angularDrag",
      "isUseGravity",
      "isKinematic",
      "isOpenEvent"
    },
    optionDesc = {
      Dynamic = {
        displayName = UGCTools.GetS(300603),
        sort = 3,
        group = {
          "colliderShapeEnter",
          "phyMaterialEnter",
          "mass",
          "drag",
          "angularDrag",
          "isUseGravity",
          "isKinematic",
          "isOpenEvent"
        }
      },
      Static = {
        displayName = UGCTools.GetS(300604),
        sort = 2,
        group = {
          "colliderShapeEnter",
          "phyMaterialEnter",
          "isOpenEvent"
        }
      },
      Trigger = {
        displayName = UGCTools.GetS(300605),
        sort = 1,
        group = {
          "colliderShapeEnter",
          "isOpenEvent"
        }
      },
      None = {
        displayName = UGCTools.GetS(300606),
        sort = 4,
        group = {}
      }
    }
  },
  colliderShapeEnter = {
    type = Mini.GroupView,
    displayName = UGCTools.GetS(300607),
    sort = 2,
    style = ComponentUIStyle.Jump,
    children = {
      "colliderShape"
    },
    output = {
      format = " %s",
      children = {
        "colliderShape"
      }
    }
  },
  colliderShape = {
    type = Physics.ColliderShape,
    default = Physics.ColliderShape.Box,
    displayName = UGCTools.GetS(300607),
    Get = function(self)
      return self:GetColliderShape()
    end,
    Set = function(self, value)
      self:SetColliderShape(value)
    end,
    style = ComponentUIStyle.EnumController,
    initSort = 1,
    children = {
      "boxSize",
      "boxCenter",
      "capsuleCenter",
      "capsuleRadius",
      "height",
      "sphereCenter",
      "sphereRadius",
      "isConvex"
    },
    optionDesc = {
      Mesh = {
        displayName = UGCTools.GetS(300608),
        sort = 1,
        group = {"isConvex"}
      },
      Box = {
        displayName = UGCTools.GetS(300609),
        sort = 2,
        group = {"boxSize", "boxCenter"}
      },
      Sphere = {
        displayName = UGCTools.GetS(300610),
        sort = 3,
        group = {
          "sphereCenter",
          "sphereRadius"
        }
      },
      Capsule = {
        displayName = UGCTools.GetS(300611),
        sort = 4,
        group = {
          "capsuleCenter",
          "capsuleRadius",
          "height"
        }
      }
    }
  },
  boxSize = {
    type = Mini.Vec3,
    default = Mini.Vec3(100, 100, 100),
    displayName = UGCTools.GetS(300621),
    format = "%.0f",
    Get = function(self)
      return self:GetBoxSize()
    end,
    Set = function(self, value)
      self:SetBoxSize(value)
    end,
    initSort = 101
  },
  boxCenter = {
    type = Mini.Vec3,
    default = Mini.Vec3(0, 50, 0),
    displayName = UGCTools.GetS(300622),
    format = "%.0f",
    Get = function(self)
      return self:GetBoxCenter()
    end,
    Set = function(self, value)
      self:SetBoxCenter(value)
    end,
    initSort = 100
  },
  capsuleCenter = {
    type = Mini.Vec3,
    default = Mini.Vec3(0, 0, 0),
    displayName = UGCTools.GetS(300622),
    format = "%.0f",
    Get = function(self)
      return self:GeCapsuleCenter()
    end,
    Set = function(self, value)
      self:SeCapsuleCenter(value)
    end
  },
  capsuleRadius = {
    type = Mini.Number,
    default = 100,
    displayName = UGCTools.GetS(300623),
    format = "%.0f",
    Get = function(self)
      return self:GetCapsuleRadius()
    end,
    Set = function(self, value)
      self:SetCapsuleRadius(value)
    end,
    style = ComponentUIStyle.NumberButton
  },
  height = {
    type = Mini.Number,
    default = 100,
    displayName = UGCTools.GetS(300624),
    format = "%.0f",
    Get = function(self)
      return self:GetHeight()
    end,
    Set = function(self, value)
      self:SetHeight(value)
    end,
    style = ComponentUIStyle.NumberButton
  },
  sphereCenter = {
    type = Mini.Vec3,
    default = Mini.Vec3(0, 0, 0),
    displayName = UGCTools.GetS(300622),
    format = "%.0f",
    Get = function(self)
      return self:GetSphereCenter()
    end,
    Set = function(self, value)
      self:SetSphereCenter(value)
    end
  },
  sphereRadius = {
    type = Mini.Number,
    default = 50,
    displayName = UGCTools.GetS(300623),
    format = "%.0f",
    Get = function(self)
      return self:GetSphereRadius()
    end,
    Set = function(self, value)
      self:SetSphereRadius(value)
    end,
    style = ComponentUIStyle.NumberButton
  },
  phyMaterialEnter = {
    type = Mini.GroupView,
    style = ComponentUIStyle.Jump,
    default = true,
    displayName = UGCTools.GetS(300613),
    sort = 4,
    children = {
      "staticFriction",
      "dynamicFriction",
      "restitution"
    }
  },
  staticFriction = {
    type = Mini.Number,
    default = 0.5,
    minValue = 0,
    maxValue = 1,
    displayName = UGCTools.GetS(300618),
    format = "%.2f",
    stride = 0.01,
    Get = function(self)
      return self._staticFriction or 0
    end,
    Set = function(self, value)
      if type(value) == "number" then
        self._staticFriction = value
        self:SetPhxMaterial(self._staticFriction, self._dynamicFriction, self._restitution)
      end
    end,
    style = ComponentUIStyle.NumberSlider
  },
  dynamicFriction = {
    type = Mini.Number,
    default = 0.5,
    minValue = 0,
    maxValue = 1,
    format = "%.2f",
    displayName = UGCTools.GetS(300619),
    stride = 0.01,
    Get = function(self)
      return self._dynamicFriction or 0
    end,
    Set = function(self, value)
      if type(value) == "number" then
        self._dynamicFriction = value
        self:SetPhxMaterial(self._staticFriction, self._dynamicFriction, self._restitution)
      end
    end,
    style = ComponentUIStyle.NumberSlider
  },
  restitution = {
    type = Mini.Number,
    default = 0.5,
    minValue = 0,
    maxValue = 1,
    stride = 0.01,
    format = "%.2f",
    displayName = UGCTools.GetS(300620),
    Get = function(self)
      return self._restitution or 0
    end,
    Set = function(self, value)
      if type(value) == "number" then
        self._restitution = value
        self:SetPhxMaterial(self._staticFriction, self._dynamicFriction, self._restitution)
      end
    end,
    style = ComponentUIStyle.NumberSlider
  },
  mass = {
    type = Mini.Number,
    default = 60,
    minValue = 0,
    maxValue = 100000,
    format = "%.0fkg",
    displayName = UGCTools.GetS(300614),
    stride = 1,
    Get = function(self)
      return self:GetMass()
    end,
    Set = function(self, value)
      self:SetMass(value)
    end,
    style = ComponentUIStyle.NumberButton,
    sort = 5
  },
  drag = {
    type = Mini.Number,
    default = 0.5,
    displayName = UGCTools.GetS(300615),
    minValue = 0,
    maxValue = 1,
    stride = 0.01,
    Get = function(self)
      return self:GetDrag()
    end,
    Set = function(self, value)
      self:SetDrag(value)
    end,
    sort = 6,
    style = ComponentUIStyle.NumberSlider
  },
  angularDrag = {
    type = Mini.Number,
    default = 0.5,
    displayName = UGCTools.GetS(300616),
    minValue = 0,
    maxValue = 1,
    stride = 0.01,
    Get = function(self)
      return self:GetAngularDrag()
    end,
    Set = function(self, value)
      self:SetAngularDrag(value)
    end,
    style = ComponentUIStyle.NumberSlider,
    sort = 7
  },
  isUseGravity = {
    type = Mini.Bool,
    default = true,
    displayName = UGCTools.GetS(300617),
    Get = function(self)
      return self:GetUseGravity()
    end,
    Set = function(self, value)
      self:SetUseGravity(value)
    end,
    sort = 8
  },
  isKinematic = {
    type = Mini.Bool,
    default = false,
    displayName = "\232\191\144\229\138\168\229\173\166\229\136\154\228\189\147",
    Get = function(self)
      return self:GetIsKinematic()
    end,
    Set = function(self, value)
      self:SetIsKinematic(value)
    end,
    sort = 9,
    hide = true
  },
  isConvex = {
    type = Mini.Bool,
    default = false,
    displayName = UGCTools.GetS(300612),
    Get = function(self)
      return self._isConvex
    end,
    Set = function(self, value)
      self:SetConvex(value)
    end,
    sort = 9
  },
  isOpenEvent = {
    type = Mini.Bool,
    default = false,
    displayName = UGCTools.GetS(300625),
    children = {
      "collideMsg",
      "enterMsg",
      "leaveMsg"
    },
    Get = function(self)
      return self._isOpenEvent
    end,
    Set = function(self, value)
      self:SetIsOpenEvent(value)
    end
  },
  collideMsg = {
    type = Mini.CustomMsg,
    displayName = UGCTools.GetS(300626)
  },
  enterMsg = {
    type = Mini.CustomMsg,
    displayName = UGCTools.GetS(300627)
  },
  leaveMsg = {
    type = Mini.CustomMsg,
    displayName = UGCTools.GetS(300628)
  }
}

function Physics:Init(defaultData, extraparam)
  self.isLoad = extraparam and extraparam.isLoad
  self.isStart = false
  self.physicsCmp = self.gameObject:CreateComponentByFactory("PhysicsComponent")
  self.physicsCmp:SetNeedResetColliderSize(not self.isLoad)
  self:AddActorEvent(ObjectEvent.OnModelChange, function(cmpObj, event, isLoad)
    if not isLoad then
      self:SetColliderShape(self._colliderShape)
    end
  end)
end

function Physics:OnSave()
  local data = {}
  data.physicsType = self._physicsType
  return data
end

function Physics:OnLoad(data)
  if data and data.physicsType then
    self.isLoad = true
    self:SetPhysicsType(data.physicsType)
  end
end

function Physics:OnStart()
  self.isStart = true
  if self._physicsType == Physics.PhysicsType.Dynamic then
    self:SetIsKinematic(self._isKinematic)
  end
  if self.gameObject:IsRegActorEventType(ObjectEvent.OnCollide) then
    self.physicsCmp:AddPhysicsEvent(self._physicsType == Physics.PhysicsType.Trigger)
  end
  if self._isOpenEvent and (self._physicsType == Physics.PhysicsType.Trigger and (self.enterMsg or self.leaveMsg) or (self._physicsType == Physics.PhysicsType.Dynamic or self._physicsType == Physics.PhysicsType.Static) and self.collideMsg) then
    self:AddActorEvent(ObjectEvent.OnCollide, self.OnCollide)
  end
end

function Physics:OnCollide(event, target, isTrigger, isEnter)
  if not self._isOpenEvent or not target then
    return
  end
  local objId = target:getObjId()
  local param = {}
  local CurEventParam = {}
  param.CurEventParam = CurEventParam
  param.eventobjid = objId
  if target:getObjType() == OBJ_TYPE_ROLE then
    CurEventParam.TriggerByPlayer = objId
  else
  end
  local params = {curparams = CurEventParam, param = param}
  if isTrigger then
    if isEnter then
      if self.enterMsg and self.enterMsg ~= "" then
        param.vcsid = self.enterMsg
        self:PushEventAsync(self.enterMsg, params)
      end
    elseif self.leaveMsg and self.leaveMsg ~= "" then
      param.vcsid = self.leaveMsg
      self:PushEventAsync(self.leaveMsg, params)
    end
  elseif isEnter and self.collideMsg and self.collideMsg ~= "" then
    param.vcsid = self.collideMsg
    self:PushEventAsync(self.collideMsg, params)
  end
end

function Physics:OnInteract()
  MiniLog("OnInteract--------------------", self.gameObject:GetId())
end

function Physics:SetPlatform(bOpen)
  if self.physicsCmp then
    self.physicsCmp:SetPlatform(bOpen)
  end
end

function Physics:OnDestroy()
  if self.physicsCmp then
    if self.physicsCmp.RemovePhysics then
      self.physicsCmp:RemovePhysics()
    end
    self.gameObject:RemoveComponentCC(self.physicsCmp)
    self.physicsCmp = nil
  end
end

function Physics:ResetPhysicsTypeEvent()
  if self.isStart and self.gameObject and self.physicsCmp then
    if self._physicsType == nil or self._physicsType == Physics.PhysicsType.None then
      self.physicsCmp:RemovePhysicsEvent()
    elseif self.gameObject:IsRegActorEventType(ObjectEvent.OnCollide) then
      self.physicsCmp:AddPhysicsEvent(self._physicsType == Physics.PhysicsType.Trigger)
    end
  end
end

function Physics:SetPhysicsType(physicsType)
  if self.physicsCmp and physicsType then
    if physicsType == self._physicsType then
      return
    end
    self._physicsType = physicsType
    if physicsType == Physics.PhysicsType.Dynamic and not self._colliderShape then
      return
    end
    self.physicsCmp:SetNeedResetColliderSize(not self.isLoad)
    self.physicsCmp:SetPhysicsType(physicsType, self._colliderShape or -1)
    self:ResetPhysicsTypeEvent()
    local retSetCldCS = false
    if not self.isLoad then
      retSetCldCS = self:SetColliderCenterAndSize()
    end
    self.isLoad = nil
    self.physicsCmp:SetNeedResetColliderSize(not self.isLoad)
    if self._boxSize == nil then
      return
    end
    if physicsType ~= Physics.PhysicsType.None then
      if not retSetCldCS then
        if self._colliderShape == Physics.ColliderShape.Box then
          self:SetBoxSize(self._boxSize)
          self:SetBoxCenter(self._boxCenter)
        elseif self._colliderShape == Physics.ColliderShape.Capsule then
          self:SeCapsuleCenter(self._capsuleCenter)
          self:SetCapsuleRadius(self._capsuleRadius)
          self:SetHeight(self._height)
        elseif self._colliderShape == Physics.ColliderShape.Sphere then
          self:SetSphereRadius(self._sphereRadius)
          self:SetSphereCenter(self._sphereCenter)
        elseif self._colliderShape == Physics.ColliderShape.Mesh then
          self:SetConvex(self._isConvex)
        end
      end
      if physicsType ~= Physics.PhysicsType.Trigger then
        self:SetPhxMaterial(self._staticFriction, self._dynamicFriction, self._restitution)
        if physicsType == Physics.PhysicsType.Dynamic then
          self:SetIsKinematic(self._isKinematic)
          self:SetMass(self._mass)
          self:SetDrag(self._drag)
          self:SetAngularDrag(self._angularDrag)
          self:SetUseGravity(self._isUseGravity)
        end
      end
    end
  end
end

function Physics:NotifyValueChange(propertyId, property)
  local actorID = self.gameObject:GetId()
  local luaNode = GetInst("ParamsManager"):GetParam("Physics", propertyId)
  if not luaNode or type(luaNode.GetObjId) ~= "function" then
    return
  end
  if luaNode:GetObjId() ~= actorID then
    return
  end
  if type(luaNode.OnValueChanged) == "function" then
    luaNode:OnValueChanged(property)
  end
end

function Physics:SetPropertyVec3(com, propertyId, vector3f)
  if not com then
    return
  end
  local propObj = com:GetProperty(propertyId)
  if propObj and propObj.SetValue then
    propObj:SetValue(Mini.Vec3(vector3f.x, vector3f.y, vector3f.z))
    self:NotifyValueChange(propertyId, Mini.Vec3(vector3f.x, vector3f.y, vector3f.z))
  end
end

function Physics:SetPropertyF(com, propertyId, fValue)
  if not com then
    return
  end
  local propObj = com:GetProperty(propertyId)
  if propObj and propObj.SetValue then
    propObj:SetValue(fValue)
    self:NotifyValueChange(propertyId, fValue)
  end
end

function Physics:SetColliderCenterAndSize(bResetCollider)
  local actor = self.gameObject:GetActor()
  if actor and actor.IsLoadModelFinished and actor:IsLoadModelFinished() then
    local function func(bResetCollider)
      local component
      
      if self.gameObject.isEditorMode then
        local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
        if SceneProject then
          local actorID = self.gameObject:GetId()
          local sceneNode = SceneProject:GetNodeByInstanceId(actorID)
          if sceneNode then
            component = sceneNode:GetComponentByName("Physics")
          else
            return false
          end
        end
      end
      local colliderShape = self:GetColliderShape()
      if not colliderShape then
        return false
      end
      if bResetCollider then
        self.physicsCmp:SetCollider(colliderShape)
      end
      if colliderShape == Physics.ColliderShape.Box then
        local boxCenter = self.physicsCmp:GetBoxCenter()
        self._boxCenter = Rainbow.Vector3f(boxCenter.x, boxCenter.y, boxCenter.z)
        self:SetPropertyVec3(component, "boxCenter", boxCenter)
        local boxSize = self.physicsCmp:GetBoxSize()
        self._boxSize = Rainbow.Vector3f(boxSize.x, boxSize.y, boxSize.z)
        self:SetPropertyVec3(component, "boxSize", boxSize)
      elseif colliderShape == Physics.ColliderShape.Capsule then
        local capsuleCenter = self.physicsCmp:GetCapsuleCenter()
        self._capsuleCenter = Rainbow.Vector3f(capsuleCenter.x, capsuleCenter.y, capsuleCenter.z)
        self:SetPropertyVec3(component, "capsuleCenter", capsuleCenter)
        local radius = self.physicsCmp:GetCapsuleRadius()
        self._capsuleRadius = radius
        self:SetPropertyF(component, "capsuleRadius", radius)
        local height = self.physicsCmp:GetHeight()
        self._height = height
        self:SetPropertyF(component, "height", height)
      elseif colliderShape == Physics.ColliderShape.Sphere then
        local sphereCenter = self.physicsCmp:GetSphereCenter()
        self._sphereCenter = Rainbow.Vector3f(sphereCenter.x, sphereCenter.y, sphereCenter.z)
        self:SetPropertyVec3(component, "sphereCenter", sphereCenter)
        local radius = self.physicsCmp:GetSphereRadius()
        self._sphereRadius = radius
        self:SetPropertyF(component, "sphereRadius", radius)
      elseif colliderShape == Physics.ColliderShape.Mesh then
        self:SetConvex(self._isConvex)
      end
      return true
    end
    
    if not func(bResetCollider) then
      UGCGetInst("GameObjectMgr"):AddEditUpdate(self.gameObject, self)
    else
      return true
    end
  end
  return false
end

function Physics:OnEditUpdate(dt)
  UGCGetInst("GameObjectMgr"):RemoveEditUpdate(self)
  self:SetColliderCenterAndSize(true)
end

function Physics:GetPhysicsType()
  if self.physicsCmp then
    return self._physicsType
  end
end

function Physics:SetMass(mass)
  if type(mass) == "number" then
    if self._mass == nil then
      self._mass = mass
    end
    if self.physicsCmp and self._physicsType == Physics.PhysicsType.Dynamic then
      self._mass = mass
      self.physicsCmp:SetMass(mass)
    end
  end
end

function Physics:GetMass()
  if self.physicsCmp then
    return self._mass or 0
  end
  return 0
end

function Physics:GetDrag()
  if self.physicsCmp then
    return self._drag
  end
end

function Physics:SetDrag(drag)
  if drag then
    if self._drag == nil then
      self._drag = drag
    end
    if self.physicsCmp and self._physicsType == Physics.PhysicsType.Dynamic then
      self._drag = drag
      self.physicsCmp:SetDrag(drag)
    end
  end
end

function Physics:GetAngularDrag()
  if self.physicsCmp then
    return self._angularDrag
  end
end

function Physics:SetAngularDrag(angularDrag)
  if self._angularDrag == nil then
    self._angularDrag = angularDrag
  end
  if self.physicsCmp and angularDrag and self._physicsType == Physics.PhysicsType.Dynamic then
    self._angularDrag = angularDrag
    self.physicsCmp:SetAngularDrag(angularDrag)
  end
end

function Physics:SetUseGravity(bUse)
  if type(bUse) == "boolean" then
    if self._isUseGravity == nil then
      self._isUseGravity = bUse
    end
    if self.physicsCmp and self._physicsType == Physics.PhysicsType.Dynamic then
      self._isUseGravity = bUse
      self.physicsCmp:SetUseGravity(bUse)
    end
  end
end

function Physics:GetUseGravity()
  if self.physicsCmp then
    return self._isUseGravity
  end
end

function Physics:SetIsKinematic(isKinematic)
  if type(isKinematic) == "boolean" then
    if self._isKinematic == nil then
      self._isKinematic = isKinematic
    end
    if self.physicsCmp and self._physicsType == Physics.PhysicsType.Dynamic then
      self._isKinematic = isKinematic
      if self.isStart then
        self.physicsCmp:SetIsKinematic(isKinematic)
        if isKinematic then
          self.physicsCmp:SetConvex(self._isConvex)
        end
      else
        self.physicsCmp:SetIsKinematic(true)
      end
    end
  end
end

function Physics:GetIsKinematic()
  return self._isKinematic
end

function Physics:SetConstraints(constraints)
  self._constraints = constraints
end

function Physics:GetConstraints()
  return self._constraints
end

function Physics:SetColliderShape(colliderShape)
  if type(colliderShape) == "number" then
    self._colliderShape = colliderShape
  else
    return
  end
  if not (self._physicsType and self.physicsCmp) or self._physicsType == Physics.PhysicsType.None then
    return
  end
  self.physicsCmp:SetNeedResetColliderSize(not self.isLoad)
  self.physicsCmp:SetCollider(colliderShape)
  if not self.isLoad then
    self:SetColliderCenterAndSize()
  end
end

function Physics:GetColliderShape()
  return self._colliderShape
end

function Physics:CheckIsV3(v3)
  local t = type(v3)
  if (t == "table" or t == "userdata") and v3.x and v3.y and v3.z then
    return true
  end
  return false
end

function Physics:SetBoxSize(size)
  if not self:CheckIsV3(size) then
    return
  end
  if self._boxSize == nil then
    self._boxSize = Rainbow.Vector3f(size.x, size.y, size.z)
  end
  if self.physicsCmp and self._colliderShape == Physics.ColliderShape.Box then
    self._boxSize.x = size.x
    self._boxSize.y = size.y
    self._boxSize.z = size.z
    self.physicsCmp:SetBoxSize(self._boxSize)
  end
end

function Physics:GetBoxSize()
  if self._boxSize then
    return Mini.Vec3(self._boxSize.x, self._boxSize.y, self._boxSize.z)
  end
end

function Physics:SetBoxCenter(center)
  if not self:CheckIsV3(center) then
    return
  end
  if self._boxCenter == nil then
    self._boxCenter = Rainbow.Vector3f(center.x, center.y, center.z)
  end
  if self.physicsCmp and self._colliderShape == Physics.ColliderShape.Box then
    self._boxCenter.x = center.x
    self._boxCenter.y = center.y
    self._boxCenter.z = center.z
    self.physicsCmp:SetBoxCenter(self._boxCenter)
  end
end

function Physics:GetBoxCenter()
  if self._boxCenter then
    return Mini.Vec3(self._boxCenter.x, self._boxCenter.y, self._boxCenter.z)
  end
end

function Physics:SeCapsuleCenter(center)
  if not self:CheckIsV3(center) then
    return
  end
  if self._capsuleCenter == nil then
    self._capsuleCenter = Rainbow.Vector3f(center.x, center.y, center.z)
  end
  if self.physicsCmp and self._colliderShape == Physics.ColliderShape.Capsule then
    self._capsuleCenter.x = center.x
    self._capsuleCenter.y = center.y
    self._capsuleCenter.z = center.z
    self.physicsCmp:SetCapsuleCenter(self._capsuleCenter)
  end
end

function Physics:GeCapsuleCenter()
  if self._capsuleCenter then
    return Mini.Vec3(self._capsuleCenter.x, self._capsuleCenter.y, self._capsuleCenter.z)
  end
end

function Physics:SetCapsuleRadius(radius)
  if type(radius) == "number" then
    if self._capsuleRadius == nil then
      self._capsuleRadius = radius
    end
    if self.physicsCmp and self._colliderShape == Physics.ColliderShape.Capsule then
      self._capsuleRadius = radius
      self.physicsCmp:SetCapsuleRadius(radius)
    end
  end
end

function Physics:GetCapsuleRadius()
  return self._capsuleRadius
end

function Physics:SetHeight(height)
  if type(height) == "number" then
    if self._height == nil then
      self._height = height
    end
    if self.physicsCmp and self._colliderShape == Physics.ColliderShape.Capsule then
      self._height = height
      self.physicsCmp:SetHeight(height)
    end
  end
end

function Physics:GetHeight()
  return self._height
end

function Physics:SetSphereRadius(radius)
  if type(radius) == "number" then
    if self._sphereRadius == nil then
      self._sphereRadius = radius
    end
    if self.physicsCmp and self._colliderShape == Physics.ColliderShape.Sphere then
      self._sphereRadius = radius
      self.physicsCmp:SetSphereRadius(radius)
    end
  end
end

function Physics:GetSphereRadius()
  return self._sphereRadius
end

function Physics:SetSphereCenter(center)
  if not self:CheckIsV3(center) then
    return
  end
  if self._sphereCenter == nil then
    self._sphereCenter = Rainbow.Vector3f(center.x, center.y, center.z)
  end
  if self.physicsCmp and self._colliderShape == Physics.ColliderShape.Sphere then
    self._sphereCenter.x = center.x
    self._sphereCenter.y = center.y
    self._sphereCenter.z = center.z
    self.physicsCmp:SetSphereCenter(self._sphereCenter)
  end
end

function Physics:GetSphereCenter()
  if self._sphereCenter then
    return Mini.Vec3(self._sphereCenter.x, self._sphereCenter.y, self._sphereCenter.z)
  end
end

function Physics:SetLayer(layer)
  if type(layer) == "number" then
    if self._layer == nil then
      self._layer = layer
    end
    if self.physicsCmp and self._physicsType ~= Physics.PhysicsType.None then
      self._layer = layer
      self.physicsCmp:SetLayer(layer)
    end
  end
end

function Physics:GetLayer()
  return self._layer
end

function Physics:SetPhxMaterial(staticFriction, dynamicFriction, restitution)
  self._staticFriction = staticFriction or self._staticFriction
  self._dynamicFriction = dynamicFriction or self._dynamicFriction
  self._restitution = restitution or self._restitution
  if self.physicsCmp and (self._physicsType == Physics.PhysicsType.Dynamic or self._physicsType == Physics.PhysicsType.Static) then
    self._staticFriction = staticFriction or 0
    self._dynamicFriction = dynamicFriction or 0
    self._restitution = restitution or 0
    self.physicsCmp:SetPhxMaterial(staticFriction or 0, dynamicFriction or 0, restitution or 0)
  end
end

function Physics:SetConvex(bConvex)
  if type(bConvex) == "boolean" then
    if self._isConvex == nil then
      self._isConvex = bConvex
    end
    if self.physicsCmp and self._colliderShape == Physics.ColliderShape.Mesh then
      self._isConvex = bConvex
      self.physicsCmp:SetConvex(true)
    end
  end
  if self.physicsCmp then
    self.physicsCmp:SetConvex(bConvex)
  end
end

function Physics:SetIsOpenEvent(isOpenEvent)
  self._isOpenEvent = isOpenEvent
end
