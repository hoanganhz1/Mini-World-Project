function TranslateCamera(posX, poxY, posZ, rotX, rotY, rotZ, moveSpeed, rotSpeed)
  CutSceneMgr:translateCamera(posX, poxY, posZ, rotX, rotY, rotZ, moveSpeed, rotSpeed)
end

function LerpCamera(posX, poxY, posZ, rotX, rotY, rotZ, moveSpeed, rotSpeed)
  CutSceneMgr:lerpCamera(posX, poxY, posZ, rotX, rotY, rotZ, moveSpeed, rotSpeed)
end

function SetCameraTransform(posX, poxY, posZ, rotX, rotY, rotZ)
  CutSceneMgr:setCameraTransform(posX, poxY, posZ, rotX, rotY, rotZ)
end

function StartTimer(index)
  CutSceneMgr:startTimer(index)
end

function StopTimer(index)
  CutSceneMgr:stopTimer(index)
end

function GetTimer(index)
  return CutSceneMgr:getTimer(index)
end

function SpawnNPC(id, posX, posY, posZ, yaw)
  return CutSceneMgr:spawnNoAIMob(posX, posY, posZ, id, yaw)
end

function SpawnMob(id, posX, posY, posZ, rotX, rotY, rotZ, rotW)
end

function PlayEffect(id, posX, posY, posZ, rotX, rotY, rotZ, rotW)
end

function PlayAnim(actorId, animID)
end

function RotatePlayerToYaw(targetYaw, duration)
  CurMainPlayer:lerpRotationTo(targetYaw, duration)
end

function KillAllCutScene()
  CutSceneMgr:playCutScene(-1)
end

function EnableInput()
  CutSceneMgr:enableInput()
end

function DisableInput()
  CutSceneMgr:disableInput()
end

function MoveActor(actor, posX, posY, posZ, speed)
  CutSceneMgr:moveActor(actor, posX, posY, posZ, speed)
end

function RotateActor(actor, targetYaw)
  actor:getBody():lerpRotateTo(targetYaw)
end

function ShowTip(picId, content)
  getglobal("NoviceStoryFrame"):Show()
  UpdateNoviceStoryFrame(content)
end
