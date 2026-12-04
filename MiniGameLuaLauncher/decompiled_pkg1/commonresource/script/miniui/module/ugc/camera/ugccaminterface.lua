local UGCCamInterface = Class("UGCCamInterface")
local instance

function UGCCamInterface:GetInst()
  if instance == nil then
    instance = ClassList.UGCCamInterface.instance()
  end
  return instance
end

function UGCCamInterface:Init()
end

function UGCCamInterface:EnterUGCWorld()
end

function UGCCamInterface:ToggleGameMode(isRunning)
end

function UGCCamInterface:QuitWorld()
end

function UGCCamInterface:GameExit()
end

function UGCCamInterface:OnTriggerTask(playerid, tdata)
  if type(tdata) ~= "table" then
    return
  end
  local msgName = tdata[1]
  if type(msgName) ~= "string" then
    return
  end
  if not CameraMgr then
    return
  end
  if not CurMainPlayer then
    return
  end
  local camera = CurMainPlayer:getCamera()
  if not camera then
    return
  end
  if msgName == "CameraPosTo" then
    local positionTo = tdata[2]
    local animid = tdata[3]
    local time = tdata[4]
    if type(positionTo) ~= "table" then
      return
    end
    if type(animid) ~= "number" then
      return
    end
    local targetPos = Rainbow.Vector3f()
    local curCameraPos = camera:getPosition():toVector3()
    if type(positionTo.x) == "number" then
      targetPos.x = positionTo.x - curCameraPos.x
    else
      targetPos.x = 0
    end
    if type(positionTo.y) == "number" then
      targetPos.y = positionTo.y - curCameraPos.y
    else
      targetPos.y = 0
    end
    if type(positionTo.z) == "number" then
      targetPos.z = positionTo.z - curCameraPos.z
    else
      targetPos.z = 0
    end
    CameraMgr:ChangeCameraPos(targetPos, animid, time)
  elseif msgName == "CameraPosBy" then
    local positionBy = tdata[2]
    local animid = tdata[3]
    local time = tdata[4]
    if type(positionBy) ~= "table" then
      return
    end
    if type(animid) ~= "number" then
      return
    end
    local targetPos = Rainbow.Vector3f()
    if type(positionBy.x) == "number" then
      targetPos.x = positionBy.x
    else
      targetPos.x = 0
    end
    if type(positionBy.y) == "number" then
      targetPos.y = positionBy.y
    else
      targetPos.y = 0
    end
    if type(positionBy.z) == "number" then
      targetPos.z = positionBy.z
    else
      targetPos.z = 0
    end
    CameraMgr:ChangeCameraPos(targetPos, animid, time)
  elseif msgName == "CameraRotBy" then
    local rotBy = tdata[2]
    local animid = tdata[3]
    local time = tdata[4]
    if type(rotBy) ~= "table" then
      return
    end
    if type(animid) ~= "number" then
      return
    end
    local curYaw = camera.m_RotateYaw
    local curPitch = camera.m_RotatePitch
    local curRoll = CameraMgr:GetCameraRotRoll()
    local targetRot = Rainbow.Vector3f()
    if type(rotBy.x) == "number" then
      targetRot.x = rotBy.x
    else
      targetRot.x = 0
    end
    if type(rotBy.y) == "number" then
      targetRot.y = rotBy.y
    else
      targetRot.y = 0
    end
    if type(rotBy.z) == "number" then
      targetRot.z = rotBy.z
    else
      targetRot.z = 0
    end
    CameraMgr:ChangeCameraRot(targetRot, animid, time)
  elseif msgName == "CameraRotTo" then
    local rotTo = tdata[2]
    local animid = tdata[3]
    local time = tdata[4]
    if type(rotTo) ~= "table" then
      return
    end
    if type(animid) ~= "number" then
      return
    end
    local targetRot = Rainbow.Vector3f()
    local curYaw = camera.m_RotateYaw
    local curPitch = camera.m_RotatePitch
    local curRoll = CameraMgr:GetCameraRotRoll()
    if type(rotTo.x) == "number" then
      targetRot.x = rotTo.x - curYaw
    else
      targetRot.x = 0
    end
    if type(rotTo.y) == "number" then
      targetRot.y = rotTo.y - curPitch
    else
      targetRot.y = 0
    end
    if type(rotTo.z) == "number" then
      targetRot.z = rotTo.z - curRoll
    else
      targetRot.z = 0
    end
    CameraMgr:ChangeCameraRot(targetRot, animid, time)
  elseif msgName == "CameraFovBy" then
    local fovBy = tdata[2]
    if type(fovBy) ~= "number" then
      return
    end
    local animid = tdata[3]
    if type(animid) ~= "number" then
      return
    end
    local time = tdata[4]
    CameraMgr:ChangeCameraFov(fovBy, animid, time)
  elseif msgName == "CameraFovTo" then
    local fovTo = tdata[2]
    if type(fovTo) ~= "number" then
      return
    end
    local animid = tdata[3]
    if type(animid) ~= "number" then
      return
    end
    local time = tdata[4]
    local curFov = camera:getFov()
    local fovOffset = fovTo - curFov
    CameraMgr:ChangeCameraFov(fovOffset, animid, time)
  elseif msgName == "AttrState" then
    local attr = tdata[2]
    local enable = tdata[3]
    if type(attr) ~= "number" then
      return
    end
    if attr < CameraModel.MoveFollow or attr > CameraModel.RelativeRotate then
      return
    end
    if type(enable) ~= "number" then
      return
    end
    local available = enable == 1
    if attr == CameraModel.MoveFollow then
      CameraMgr:SetCamMoveFollowable(available)
    elseif attr == CameraModel.RotateFollow then
      local minimapCtrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
      if minimapCtrl and type(minimapCtrl.SetMapRotEnable) == "function" then
        minimapCtrl:SetMapRotEnable(available)
      end
      CameraMgr:SetCamRotFollowable(available)
    elseif attr == CameraModel.Autoindent then
      CameraMgr:SetEnableAutoZoom(available)
    else
      CameraMgr:SetCamRotBySelfCenter(available)
    end
  elseif msgName == "RotMode" then
    local attr = tdata[2]
    if type(attr) ~= "number" then
      return
    end
    if attr < CameraRotate.AllDir or attr > CameraRotate.NoTurn then
      return
    end
    CameraMgr:ChangeCameraRotMode(attr)
    local rotEnable = attr == CameraRotate.AllDir or attr == CameraRotate.OnlyYaw
    local minimapCtrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
    if minimapCtrl and type(minimapCtrl.SetMapRotEnable) == "function" then
      minimapCtrl:SetMapRotEnable(rotEnable)
    end
  elseif msgName == "MountObj" then
    local objid = tdata[2]
    if not objid then
      return
    end
    CameraMgr:SetCameraMountObj(objid)
  elseif msgName == "MountPos" then
    local pos = tdata[2]
    if type(pos) ~= "table" then
      return
    end
    local targetPos = Rainbow.Vector3f()
    targetPos.x = pos.x
    targetPos.y = pos.y
    targetPos.z = pos.z
    CameraMgr:SetCameraMountPos(targetPos)
  elseif msgName == "ResetCamera" then
    CameraMgr:ResetCamera()
  end
end
