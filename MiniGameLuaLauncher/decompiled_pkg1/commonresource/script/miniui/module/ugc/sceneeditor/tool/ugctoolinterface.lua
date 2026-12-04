local UGCToolInterface = Class("UGCToolInterface")
local instance

function UGCToolInterface:GetInst()
  if instance == nil then
    instance = ClassList.UGCToolInterface.instance()
  end
  return instance
end

function UGCToolInterface:Init(param)
  self.define = {}
  self.data = {}
  self.data.ToolMode = UGCTOOLTYPE_NULL
  self.data.MapEditor = {}
  self:InitBrushData()
  self.m_RefreshDisplayBoardCallBack = nil
end

function UGCToolInterface:InitBrushData()
  self.BRUSH_TYPE = {
    SQUARE = 1,
    CYLINDER = 2,
    SPHERE = 3,
    POINT = 4,
    PLANE = 5,
    LINE = 6,
    SLOPE = 7
  }
  self.PHYSICS_TYPE = {
    Sphere = 0,
    Box = 1,
    Capsule = 2,
    Mesh = 3
  }
  self.brushData = {}
  self.brushData.handleType = 1
  self.brushData.brushTypeIndex = self.BRUSH_TYPE.POINT
  self.brushData.isSolid = {}
  self.brushData.isSolid[self.BRUSH_TYPE.SQUARE] = false
  self.brushData.isSolid[self.BRUSH_TYPE.CYLINDER] = false
  self.brushData.isSolid[self.BRUSH_TYPE.SPHERE] = false
  self.brushData.isSolid[self.BRUSH_TYPE.POINT] = false
  self.brushData.isSolid[self.BRUSH_TYPE.PLANE] = false
  self.brushData.isSolid[self.BRUSH_TYPE.LINE] = false
  self.brushData.isSolid[self.BRUSH_TYPE.SLOPE] = false
  self.brushData.pointplaneDir = 1
  self.brushData.pointplaneMode = 1
  self.brushData.seedistance = {
    value = 32,
    value_min = 5,
    value_max = 64
  }
  self.brushData.blockIds = {
    667,
    100,
    104
  }
  self.brushData.selectBlockIndex = 1
end

function UGCToolInterface:GetBrushData()
  return self.brushData
end

function UGCToolInterface:isUseToolConformity()
  return true
end

function UGCToolInterface:SelectToolType(ToolType)
  local oldType = self.data.ToolMode
  if oldType == UGCTOOLTYPE_OBJECT then
    TriggerObjLibMgr:AreaRevert()
  elseif oldType == UGCTOOLTYPE_TERRAINBRUSH then
    MapEditBrushMgr:SetIsStartEdit(false)
  end
  if ToolType == UGCTOOLTYPE_TERRAINBRUSH then
    self:MapEditorStart()
    self:InitMapEditorDefaultData()
  end
  self.data.ToolMode = ToolType
  ClientGameMgr:getCurGame():setToolMode(ToolType)
end

function UGCGetMapEditBrushParam(param)
  local data = UGCToolInterface.data
  if param then
    param.shapeType = data.MapEditor.shapeType
    param.handleType = data.MapEditor.handleType
    param.extraParam.isSolid = data.MapEditor.extraParam.isSolid
    param.extraParam.fillerId = data.MapEditor.extraParam.fillerId
    param.extraParam.pointplaneDir = data.MapEditor.extraParam.pointplaneDir
    param.extraParam.pointplaneMode = data.MapEditor.extraParam.pointplaneMode
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.OnMapEditMessage then
    ctrl:OnMapEditParam(param)
  end
end

function UGCGetBlockOperateParam(boxColorParam)
  if boxColorParam == nil then
    return
  end
  boxColorParam.fillBoxColor = "#F8F8FFFF"
  boxColorParam.replaceBoxColor = "#F8F8FFFF"
  boxColorParam.copyBoxColor = "#F8F8FFFF"
  boxColorParam.moveBoxColor = "#F8F8FFFF"
  boxColorParam.deleteBoxColor = "#FF0000FF"
  boxColorParam.copySourceBoxColor = "#000000FF"
  boxColorParam.moveSourceBoxColor = "#000000FF"
  boxColorParam.selectBoxOfFaceColor = "0000FFFF"
  boxColorParam.fillBoxFrameColor = 13
  boxColorParam.replaceBoxFrameColor = 14
  boxColorParam.copyBoxFrameColor = 13
  boxColorParam.moveBoxFrameColor = 13
  boxColorParam.deleteBoxFrameColor = 15
end

function UGCGetMapEditBrushLimit(param)
  if param then
    param.Cube_Length = 64
    param.Sphere_Radius = 32
    param.Cylinder_Radius = 32
    param.Cylinder_Height = 64
    param.Ladder_Length = 64
    param.Plane_Radius = 16
    param.Ray_Length = 256
    param.Cmds_MaxCount = 15
  end
end

function UGCStandReportEvent(sID, cID, oID, event, standby1, standby2, standby3)
  local eventTb = {}
  if standby1 and standby1 ~= "" then
    eventTb.standby1 = standby1
  end
  if standby2 and standby2 ~= "" then
    eventTb.standby2 = standby2
  end
  if standby3 and standby3 ~= "" then
    eventTb.standby3 = standby3
  end
  GetInst("UGCCommon"):UGCStandReportEvent(sID, cID, oID, event, eventTb)
end

function UGCSelectAreaOperationChanged(op, uiType, param)
  local _op = op
  local _uiType = uiType
  local _param = param
  if uiType == 1 then
    if op == 0 then
      if GetClientInfo():isPC() then
        SceneEditorShowCenterTip(GetS(300323), false, nil, true)
      else
        SceneEditorShowCenterTip(GetS(300322), false, nil, true)
      end
    elseif op == 1 then
    elseif op == 2 then
      if GetClientInfo():isPC() then
        SceneEditorShowCenterTip(GetS(300323), false, nil, true)
      else
        SceneEditorShowCenterTip(GetS(300322), false, nil, true)
      end
    end
  elseif uiType == 2 then
    if op == 0 then
      if GetClientInfo():isPC() then
        SceneEditorShowCenterTip(GetS(300323), false, nil, true)
      else
        SceneEditorShowCenterTip(GetS(300322), false, nil, true)
      end
    elseif op == 1 then
      SceneEditorShowCenterTip(GetS(300324), false, nil, true)
    elseif op == 2 then
      if GetClientInfo():isPC() then
        SceneEditorShowCenterTip(GetS(300323), false, nil, true)
      else
        SceneEditorShowCenterTip(GetS(300322), false, nil, true)
      end
    end
  end
end

function UGCSetResetShapeBtnVisible(visible)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.SetResetBtnVisible then
    ctrl:SetResetBtnVisible(visible)
  end
  local conformityCtrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolConformity")
  if conformityCtrl and conformityCtrl.UpdateSurCancelBtnVisible then
    conformityCtrl:UpdateSurCancelBtnVisible(visible)
  end
end

function UGCSetResetShapeBtnEnable(bEnable)
  local selectAreaMain = GetInst("MiniUIManager"):GetCtrl("SceneEditorSelectAreaMain")
  if selectAreaMain and type(selectAreaMain.SetSureAndCancelBtnEnable) == "function" then
    selectAreaMain:SetSureAndCancelBtnEnable(bEnable)
  end
end

function UGCSetResetToolBtnEnable(bEnable)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolMode")
  if ctrl and ctrl.SetResetBtnEnable then
    ctrl:SetResetBtnEnable(bEnable)
  end
end

function UGCBrushOperateDone(shapeType)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorToolConformity")
  local visible = GetInst("MiniUIManager"):IsShown("SceneEditorToolConformityAutoGen")
  if ctrl and visible and ctrl.BrushShapeOperateDone then
    ctrl:BrushShapeOperateDone(shapeType)
  end
end

function UGCGetToolModeDistance()
  local distance = 3
  if IsUGCEditMode() then
    distance = GetInst("UGCToolInterface"):GetUseDistance() or 3
  end
  return distance
end

function UGCToolInterface:GetUseDistance()
  local distance = 3
  if self.data and self.data.MapEditor and self.data.MapEditor.extraParam then
    distance = self.data.MapEditor.extraParam.distance or 3
  end
  return distance
end

function UGCToolInterface:InitMapEditorDefaultData()
  self.data.MapEditor = {}
  self.data.MapEditor.handleType = MAP_EDIT_BRUSH_HANDLE_TYPE_FILL
  self.data.MapEditor.shapeType = MAP_EDIT_BRUSH_SHAPE_TYPE_POINTS
  self.data.MapEditor.extraParam = {}
  self.data.MapEditor.extraParam.isSolid = false
  if CurMainPlayer then
    local curToolId = CurMainPlayer:getCurToolID()
    if 4095 <= curToolId or curToolId <= 0 then
      curToolId = 0
    end
    self.data.MapEditor.extraParam.fillerId = curToolId
  else
    self.data.MapEditor.extraParam.fillerId = 667
  end
  self.data.MapEditor.extraParam.distance = 8
  self.data.MapEditor.extraParam.pointplaneDir = 1
  self.data.MapEditor.extraParam.pointplaneMode = 1
end

function UGCToolInterface:MapEditorStart()
  local isPlayerCtrlExist = MapEditBrushMgr:IsPlayerCtrlExist()
  if isPlayerCtrlExist then
    local isStartMapEdit = MapEditBrushMgr:GetIsStartEdit()
    if not isStartMapEdit then
      self:InitMapEditorDefaultData()
      MapEditBrushMgr:Init()
      MapEditBrushMgr:SetIsStartEdit(true)
    end
  end
end

function UGCToolInterface:MapEditorSetHandleType(handleType, bExcuteCmd, callback, obj, param)
end

function UGCToolInterface:ResetHandleType()
  if self.data.MapEditor then
    self.data.MapEditor.handleType = 0
  end
end

function UGCToolInterface:MapEditorIntoMove()
end

function UGCToolInterface:MapEditorSetMove(callback, obj, param, x, y, z, rotation)
end

function UGCToolInterface:SetMapEditorHandleType(handleType)
  self.data.MapEditor.handleType = handleType
end

function UGCToolInterface:GetMapEditorHandleType()
  return self.data.MapEditor.handleType
end

function UGCToolInterface:MapEditorSetShapeType(shapeType)
  self.data.MapEditor.shapeType = shapeType
end

function UGCToolInterface:MapEditorSetExtraParam(key, value)
  if not self.data.MapEditor or not self.data.MapEditor.extraParam then
    self:InitMapEditorDefaultData()
  end
  self.data.MapEditor.extraParam[key] = value
end

function UGCToolInterface:MapEditorGetExtraParams()
  return self.data.MapEditor.extraParam
end

function UGCToolInterface:ClearAreaModePasteState()
end

function UGCToolInterface:CleanHandleType()
end

function UGCToolInterface:TryRefreshEditParam()
  MapEditBrushMgr:OrganizeEditParam()
  MapEditBrushMgr:CopyEditParam()
end

function UGCToolInterface:SetEditParam(firstparam, secondparam, value)
  if self.data.MapEditor and firstparam then
    if not secondparam then
      self.data.MapEditor[firstparam] = value
    else
      self.data.MapEditor[firstparam][secondparam] = value
    end
  end
end

function UGCToolInterface:OnUpdate()
  if self.m_RefreshDisplayBoardCallBack then
    self.m_RefreshDisplayBoardCallBack()
    self.m_RefreshDisplayBoardCallBack = nil
  end
end

function UGCToolInterface:OnLoad()
  this:setUpdateTime(0.05)
  if not self.m_UgcEventCallback then
    self.m_UgcEventCallback = SubscribeGameEvent(nil, GameEventType.UgcGameEvent, function(context)
      NewEventBridgeOldEvent(GameEventType.UgcGameEvent, context)
      self:OnGameEvent(GameEventType.UgcGameEvent)
    end)
  end
end

function UGCToolInterface:GetSceneNodeByActorId(actorID)
  if actorID == nil then
    return nil
  end
  local SceneProjectMgr = GetInst("SceneProjectMgr")
  if not SceneProjectMgr or type(SceneProjectMgr.GetCurProject) ~= "function" then
    return nil
  end
  local SceneProject = SceneProjectMgr:GetCurProject()
  if not SceneProject or type(SceneProject.GetNodeByInstanceId) ~= "function" then
    return nil
  end
  return SceneProject:GetNodeByInstanceId(actorID)
end

function UGCToolInterface:OnGameEvent(arg1)
  if arg1 == "GE_UGC_GAMEEVENT" then
    local ge = GameEventQue:getCurEvent()
    if ge == nil or ge.body == nil or ge.body.ugcGameEvent == nil then
      return
    end
    local sceneEditorMsgHandler = GetInst("SceneEditorMsgHandler")
    local data = ge.body.ugcGameEvent
    local eventName = data.eventName
    if eventName == "RefreshDisplayBoard" then
      local mapid = data.num0
      local uuid = data.num1
      
      function self.m_RefreshDisplayBoardCallBack()
        RefreshDisplayBoard(mapid, uuid)
      end
    elseif eventName == "RefreshPrefabPos" then
      local actorID = tonumber(data.str0)
      local actorPosX = data.f0
      local actorPosY = data.f1
      local actorPosZ = data.f2
      local transformSceneNode = self:GetSceneNodeByActorId(actorID)
      if not transformSceneNode or type(transformSceneNode.SetPosition) ~= "function" then
        return
      end
      sceneEditorMsgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
        objId = actorID,
        componentId = "Transform",
        propertyId = "position",
        funcName = "SetPosition",
        property = {
          x = actorPosX,
          y = actorPosY,
          z = actorPosZ
        }
      })
    elseif eventName == "RefreshPrefabRot" then
      local actorID = tonumber(data.str0)
      local actorPosX = data.num0
      local actorPosY = data.num1
      local actorPosZ = data.num2
      local actorRotX = data.f0
      local actorRotY = data.f1
      local actorRotZ = data.f2
      local transformSceneNode = self:GetSceneNodeByActorId(actorID)
      if not transformSceneNode or type(transformSceneNode.SetPosition) ~= "function" or type(transformSceneNode.SetRotation) ~= "function" then
        return
      end
      if ClientGameMgr:getCurGame() then
        local selectNodeArry = ClientGameMgr:getCurGame():GetSelectSceneNode()
        local arraySize = selectNodeArry:size()
        if 1 < arraySize then
          sceneEditorMsgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
            objId = actorID,
            componentId = "Transform",
            propertyId = "position",
            funcName = "SetPosition",
            property = {
              x = actorPosX,
              y = actorPosY,
              z = actorPosZ
            }
          })
        end
      end
      sceneEditorMsgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
        objId = actorID,
        componentId = "Transform",
        propertyId = "rotation",
        funcName = "SetRotation",
        property = {
          x = actorRotX,
          y = actorRotY,
          z = actorRotZ
        }
      })
    elseif eventName == "RefreshPrefabScale" then
      local actorID = tonumber(data.str0)
      local actorScaleX = data.f0
      local actorScaleY = data.f1
      local actorScaleZ = data.f2
      local transformSceneNode = self:GetSceneNodeByActorId(actorID)
      if not transformSceneNode or type(transformSceneNode.SetScale) ~= "function" then
        return
      end
      if GetScaleEqually(actorID) then
        local Transform = transformSceneNode:GetComponentByName("Transform")
        local property = Transform:GetProperty("scale").value
        local xRatio = actorScaleX / property.x
        local yRatio = actorScaleY / property.y
        local zRatio = actorScaleZ / property.z
        local scaleRatio = 1
        if self.coordIndex > 0 then
          if self.coordIndex == 1 then
            scaleRatio = xRatio
          elseif self.coordIndex == 2 then
            scaleRatio = yRatio
          else
            scaleRatio = zRatio
          end
        elseif math.abs(xRatio - 1) > math.abs(yRatio - 1) and math.abs(xRatio - 1) > math.abs(zRatio - 1) then
          scaleRatio = xRatio
          self.coordIndex = 1
        elseif math.abs(yRatio - 1) > math.abs(zRatio - 1) then
          scaleRatio = yRatio
          self.coordIndex = 2
        else
          scaleRatio = zRatio
          self.coordIndex = 3
        end
        actorScaleX = property.x * scaleRatio
        actorScaleY = property.y * scaleRatio
        actorScaleZ = property.z * scaleRatio
      end
      sceneEditorMsgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
        objId = actorID,
        componentId = "Transform",
        propertyId = "scale",
        funcName = "SetScale",
        property = {
          x = actorScaleX,
          y = actorScaleY,
          z = actorScaleZ
        }
      })
    elseif eventName == "UpdatePrefabTransformStart" then
      self.oldData = {}
      self.coordIndex = 0
      local filterNodes = GetInst("SceneTreeInterface"):GetSelectFirstLevelNodes()
      if filterNodes and 0 < #filterNodes then
        for _, sceneNode in ipairs(filterNodes) do
          local component = sceneNode:GetComponentByName("Transform")
          if component then
            local data = {
              objId = sceneNode:GetInstanceId()
            }
            local property = component:GetProperty("position")
            data.propertyPos = table.clone(property:GetValue())
            property = component:GetProperty("rotation")
            data.propertyRot = table.clone(property:GetValue())
            property = component:GetProperty("scale")
            data.propertyScale = table.clone(property:GetValue())
            table.insert(self.oldData, data)
          end
        end
      end
    elseif eventName == "UpdatePrefabTransformEnd" then
      local actorID = data.str0
      self.coordIndex = 0
      if not self.oldData then
        return
      end
      local newData = {}
      local filterNodes = GetInst("SceneTreeInterface"):GetSelectFirstLevelNodes()
      if filterNodes and 0 < #filterNodes then
        for _, sceneNode in ipairs(filterNodes) do
          local component = sceneNode:GetComponentByName("Transform")
          if component then
            local data = {
              objId = sceneNode:GetInstanceId()
            }
            local property = component:GetProperty("position")
            data.propertyPos = table.clone(property:GetValue())
            property = component:GetProperty("rotation")
            data.propertyRot = table.clone(property:GetValue())
            property = component:GetProperty("scale")
            data.propertyScale = table.clone(property:GetValue())
            table.insert(newData, data)
          end
        end
      end
      local curCmd = ClassList.SceneTreeCmdTransform.new({
        oldData = self.oldData,
        newData = newData
      })
      GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
      self.OldData = nil
    elseif eventName == "RefreshColliderPos" then
      local actorID = tonumber(data.str0)
      local physicsType = tonumber(data.str1)
      local colliderOffsetX = data.f0
      local colliderOffsetY = data.f1
      local colliderOffsetZ = data.f2
      local propertyId, funcName
      if physicsType == self.PHYSICS_TYPE.Box then
        propertyId = "boxCenter"
        funcName = "SetBoxCenter"
      elseif physicsType == self.PHYSICS_TYPE.Sphere then
        propertyId = "sphereCenter"
        funcName = "SetSphereCenter"
      elseif physicsType == self.PHYSICS_TYPE.Capsule then
        propertyId = "capsuleCenter"
        funcName = "SeCapsuleCenter"
      end
      sceneEditorMsgHandler:dispatcher(SceneEditorUIDef.common.Notify_Physics_Attribute_Change, {
        objId = actorID,
        componentId = "Physics",
        propertyId = propertyId,
        funcName = funcName,
        property = {
          x = colliderOffsetX,
          y = colliderOffsetY,
          z = colliderOffsetZ
        }
      })
    elseif eventName == "RefreshColliderScale" then
      local actorID = tonumber(data.str0)
      local physicsType = tonumber(data.str1)
      local colliderSizeX = data.f0
      local colliderSizeY = data.f1
      local colliderSizeZ = data.f2
      local propertyId, funcName
      if physicsType == self.PHYSICS_TYPE.Box then
        propertyId = "boxSize"
        funcName = "SetBoxSize"
        sceneEditorMsgHandler:dispatcher(SceneEditorUIDef.common.Notify_Physics_Attribute_Change, {
          objId = actorID,
          componentId = "Physics",
          propertyId = propertyId,
          funcName = funcName,
          property = {
            x = colliderSizeX,
            y = colliderSizeY,
            z = colliderSizeZ
          }
        })
      elseif physicsType == self.PHYSICS_TYPE.Sphere then
        propertyId = "sphereRadius"
        funcName = "SetSphereRadius"
        sceneEditorMsgHandler:dispatcher(SceneEditorUIDef.common.Notify_Physics_Attribute_Change, {
          objId = actorID,
          componentId = "Physics",
          propertyId = propertyId,
          funcName = funcName,
          property = colliderSizeX
        })
      elseif physicsType == self.PHYSICS_TYPE.Capsule then
        propertyId = "capsuleRadius"
        funcName = "SetCapsuleRadius"
        sceneEditorMsgHandler:dispatcher(SceneEditorUIDef.common.Notify_Physics_Attribute_Change, {
          objId = actorID,
          componentId = "Physics",
          propertyId = propertyId,
          funcName = funcName,
          property = colliderSizeX
        })
        propertyId = "height"
        funcName = "SetHeight"
        sceneEditorMsgHandler:dispatcher(SceneEditorUIDef.common.Notify_Physics_Attribute_Change, {
          objId = actorID,
          componentId = "Physics",
          propertyId = propertyId,
          funcName = funcName,
          property = colliderSizeY
        })
      end
    end
  end
end

function SceneEditorRefreshActionParam(refreshType, objId, extraData, worldPosX, worldPosY, worldPosZ, localPosX, localPosY, localPosZ)
  if not objId then
    return
  end
  objId = tonumber(objId)
  if refreshType == "endPos" then
    if type(extraData) ~= "string" and string.len(extraData) == 0 then
      return
    end
    local patternStr = "[^,]+"
    local _, pos = string.find(extraData, ",")
    if not pos then
      return
    end
    local extraList = {}
    string.gsub(extraData, patternStr, function(subStr)
      table.insert(extraList, subStr)
    end)
    if #extraList < 2 then
      return
    end
    local actionType = tonumber(extraList[1])
    local arrayIdx = tonumber(extraList[2])
    if not actionType or not arrayIdx then
      return
    end
    if actionType == Mini.Action.ActionType.Line then
      local componentId = "ActionGroup"
      local propertyId = "actionArray"
      local posComponentId = "Transform"
      local posPropertyId = "position"
      local key = "runTime"
      local runTime = GetInst("SceneTreeInterface"):GetSceneNodeValue(componentId, propertyId, arrayIdx, key)
      if type(runTime) ~= "number" then
        return
      end
      key = "relativeType"
      local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(componentId, propertyId, arrayIdx, key)
      local speedX, speedY, speedZ
      if relativeType == Mini.Action.RelativeType.World then
        speedX = worldPosX / runTime
        speedY = worldPosY / runTime
        speedZ = worldPosZ / runTime
      else
        speedX = localPosX / runTime
        speedY = localPosY / runTime
        speedZ = localPosZ / runTime
      end
      key = "speedX"
      local speedXNode = GetInst("ParamsManager"):GetArrayParam(componentId, propertyId, arrayIdx, key)
      if not speedXNode or type(speedXNode.GetObjId) ~= "function" or speedXNode:GetObjId() ~= objId then
        return
      end
      key = "speedY"
      local speedYNode = GetInst("ParamsManager"):GetArrayParam(componentId, propertyId, arrayIdx, key)
      if not speedYNode or type(speedYNode.GetObjId) ~= "function" or speedYNode:GetObjId() ~= objId then
        return
      end
      key = "speedZ"
      local speedZNode = GetInst("ParamsManager"):GetArrayParam(componentId, propertyId, arrayIdx, key)
      if not speedZNode or type(speedZNode.GetObjId) ~= "function" or speedZNode:GetObjId() ~= objId then
        return
      end
      speedXNode:SetComponentValue(speedX)
      speedYNode:SetComponentValue(speedY)
      speedZNode:SetComponentValue(speedZ)
      speedXNode:OnValueChanged(speedX)
      speedYNode:OnValueChanged(speedY)
      speedZNode:OnValueChanged(speedZ)
    elseif actionType == Mini.Action.ActionType.Path then
      local componentId = "ActionGroup"
      local propertyId = "actionArray"
      local key = "paths"
      local pointIdx = tonumber(extraList[3])
      if not pointIdx then
        return
      end
      local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(componentId, propertyId, arrayIdx, "relativeType")
      local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
      local curPointPos
      if isUseWorldPos then
        curPointPos = {
          x = worldPosX,
          y = worldPosY,
          z = worldPosZ
        }
      else
        curPointPos = {
          x = localPosX,
          y = localPosY,
          z = localPosZ
        }
      end
      local paths = GetInst("SceneTreeInterface"):GetSceneNodeValue(componentId, propertyId, arrayIdx, "paths")
      local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
      local sceneNode = SceneProject:GetNodeByInstanceId(objId)
      if not sceneNode then
        return
      end
      local component = sceneNode:GetComponentByName(componentId)
      if not component then
        return
      end
      local property = component:GetProperty(propertyId)
      if not property then
        return
      end
      local item = property:GetItemByIndex(arrayIdx)
      if not item then
        return
      end
      local lastPathsOffset = Rainbow.Vector3f(0, 0, 0)
      local originPathsOffset = Rainbow.Vector3f(0, 0, 0)
      for index, path in ipairs(paths or {}) do
        local pathValue = path:GetValue()
        if pathValue and type(pathValue.pos) == "table" then
          local pos = pathValue.pos
          local offset = Rainbow.Vector3f(lastPathsOffset.x, lastPathsOffset.y, lastPathsOffset.z)
          local originOffset = Rainbow.Vector3f(originPathsOffset.x, originPathsOffset.y, originPathsOffset.z)
          if index == pointIdx then
            local curPosOffset = {
              x = curPointPos.x - lastPathsOffset.x,
              y = curPointPos.y - lastPathsOffset.y,
              z = curPointPos.z - lastPathsOffset.z
            }
            item:SetPathMemberValue(arrayIdx, pointIdx, "pos", curPosOffset)
            offset.x = offset.x + curPosOffset.x
            offset.y = offset.y + curPosOffset.y
            offset.z = offset.z + curPosOffset.z
            originOffset.x = originOffset.x + pos.x
            originOffset.y = originOffset.y + pos.y
            originOffset.z = originOffset.z + pos.z
          elseif index == pointIdx + 1 then
            local curPointOffset = {
              x = originPathsOffset.x - lastPathsOffset.x,
              y = originPathsOffset.y - lastPathsOffset.y,
              z = originPathsOffset.z - lastPathsOffset.z
            }
            curPointOffset.x = curPointOffset.x + pos.x
            curPointOffset.y = curPointOffset.y + pos.y
            curPointOffset.z = curPointOffset.z + pos.z
            item:SetPathMemberValue(arrayIdx, index, "pos", curPointOffset)
            offset.x = offset.x + curPointOffset.x
            offset.y = offset.y + curPointOffset.y
            offset.z = offset.z + curPointOffset.z
          else
            offset.x = offset.x + pos.x
            offset.y = offset.y + pos.y
            offset.z = offset.z + pos.z
            originOffset.x = originOffset.x + pos.x
            originOffset.y = originOffset.y + pos.y
            originOffset.z = originOffset.z + pos.z
            local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, index)
            local displayName = pathValue.displayName
            GetInst("SceneTreeInterface"):UpdateTransparentActor(objId, offset, extraData, displayName, isUseWorldPos)
          end
          lastPathsOffset = offset
          originPathsOffset = originOffset
        end
      end
      local luaNode = GetInst("ParamsManager"):GetPathPointParam(componentId, propertyId, arrayIdx, key, pointIdx, "pos")
      if luaNode and luaNode.OnValueChanged then
        luaNode:OnValueChanged(curPointPos)
      end
    end
  elseif refreshType == "gravityPos" then
    local sceneProject = GetInst("SceneProjectMgr"):GetCurProject()
    if not sceneProject then
      return nil
    end
    local sceneNode = sceneProject:GetNodeByInstanceId(objId)
    if not sceneNode then
      return nil
    end
    local componentId = "ActionGroup"
    local propertyId = "center"
    local oldData = GetInst("SceneTreeInterface"):GetSceneNodeValue(componentId, propertyId)
    local newData = {
      x = worldPosX,
      y = worldPosY,
      z = worldPosZ
    }
    local position = sceneNode:GetInstanceWorldPosition()
    local curCmd = ClassList.SceneTreeCmdModifyAnchor.new({
      newData = newData,
      oldData = oldData,
      objId = objId,
      componentId = componentId,
      propertyId = propertyId,
      propertyType = ParamTypeDef.PropertyType.Normal,
      worldPos = position
    })
    GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
  end
end

function UGCToolModeUpdateLoadingTexture(worldInfo)
  if worldInfo == nil or worldInfo.realowneruin == nil or worldInfo.worldtype == nil or worldInfo.editorSceneSwitch == nil then
    return
  end
  if worldInfo.realowneruin ~= AccountManager:getUin() then
    return
  end
  local bIsUgcMode = (worldInfo.worldtype == OWTYPE_GAMEMAKER or worldInfo.worldtype == OWTYPE_GAMEMAKER_RUN) and worldInfo.editorSceneSwitch == 1
  if not bIsUgcMode then
    return
  end
  local loadingFrameBkg = getglobal("LoadingFrameBkg")
  if not loadingFrameBkg then
    return
  end
  local sUgcModeBgPicMainland = "ui/mobile/texture0/bigtex/jzjm_ugc_tool_mode_beijing.png"
  local sUgcModeBgPicOversea = "ui/mobile/texture0/bigtex/jzjm_ugc_tool_mode_beijing.png"
  loadingFrameBkg:SetTextureMainlandOrOverseas(sUgcModeBgPicMainland, sUgcModeBgPicOversea)
end

function UGCOperateBlockViewVisible(visible)
  local frameVisible = GetInst("MiniUIManager"):IsShown("SceneEditorSelectAreaMainAutoGen")
  if visible then
    SceneEditorHideCenterTip()
    if frameVisible then
      return
    end
    GetInst("MiniUIManager"):OpenUI("SceneEditorSelectAreaMain", "miniui/miniworld/ugc_sceneeditor", "SceneEditorSelectAreaMainAutoGen", {disableOperateUI = true})
  else
    if not frameVisible then
      return
    end
    GetInst("MiniUIManager"):CloseUI("SceneEditorSelectAreaMainAutoGen")
  end
end

function UGCOperateBlockRefreshReplaceList()
  local frameVisible = GetInst("MiniUIManager"):IsShown("SceneEditorSelectAreaMainAutoGen")
  if not frameVisible then
    return
  end
  local selectAreaMain = GetInst("MiniUIManager"):GetCtrl("SceneEditorSelectAreaMain")
  if not selectAreaMain or not selectAreaMain.RefreshReplaceList then
    return
  end
  selectAreaMain:RefreshReplaceList()
end

function UGCToolConfimityVisible(visible, isClose)
  if type(visible) ~= "boolean" then
    return
  end
  local MiniUIManagerTemp = GetInst("MiniUIManager")
  if not MiniUIManagerTemp then
    return
  end
  local gametype = GetInst("SceneEditorUIDataCenter"):GetGameType()
  if visible and (not IsUGCEditing() or UGCModeMgr:GetGameType() ~= UGCGAMETYPE_HIGH or gametype ~= SceneEditorUIDef.GAME_TYPE.BUILD) then
    visible = false
  end
  if visible then
    if MiniUIManagerTemp:GetUI("SceneEditorToolConformityAutoGen") then
      if MiniUIManagerTemp:IsShown("SceneEditorToolConformityAutoGen") then
        local ctrl = MiniUIManagerTemp:GetCtrl("SceneEditorToolConformity")
        ctrl:Refresh()
      else
        MiniUIManagerTemp:ShowUI("SceneEditorToolConformityAutoGen")
      end
      return
    else
      MiniUIManagerTemp:OpenUI("SceneEditorToolConformity", "miniui/miniworld/ugc_sceneeditor", "SceneEditorToolConformityAutoGen", {disableOperateUI = true})
    end
  else
    if not MiniUIManagerTemp:GetUI("SceneEditorToolConformityAutoGen") then
      return
    end
    if isClose then
      MiniUIManagerTemp:CloseUI("SceneEditorToolConformityAutoGen")
    elseif MiniUIManagerTemp:IsShown("SceneEditorToolConformityAutoGen") then
      MiniUIManagerTemp:HideUI("SceneEditorToolConformityAutoGen")
    end
  end
end

function OnClickSceneBlankArea()
  if GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_bgmask_click)
  end
end

function G_CheckObjectUIShowEnable()
  local function GetWDescEx(key)
    local owid = G_GetFromMapid()
    
    if CSOWorldMgr and owid then
      if not CSOWorldMgr:findWDescExt(owid) then
        CSOWorldMgr:loadDescExt(owid)
      end
      return CSOWorldMgr:GetWDescExtValue(owid, key)
    end
    return nil
  end
  
  local clientVer = GetWDescEx("CreateVersion")
  local versionInt = GetClientInfo():clientVersionFromStr("1.31.0")
  if isAbroadEvn() then
    versionInt = GetClientInfo():clientVersionFromStr("1.5.17")
  end
  if clientVer and type(clientVer) == "number" and clientVer > versionInt then
    return UGCGetInst("UGCRemoteConfig"):GetNewmapCreateNewObjectSwitch()
  else
    return UGCGetInst("UGCRemoteConfig"):GetOldmapCreateNewObjectSwitch()
  end
end

function G_SetCreateVersion(owid)
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    local clientVer = GetClientInfo():GetClientVersion()
    CSOWorldMgr:UpdateWDescExt(owid, "CreateVersion", clientVer)
    CSOWorldMgr:UpdateWDescExt(owid, "NewMapFlag", 1)
  end
end
