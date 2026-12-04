local PlayerAction = ClassEx("PlayerAction", ClassList.TestCaseBase)

function PlayerAction:getHost()
  local playerid = GameVM.Trigger.Player:getHost()
  if not playerid or playerid == 0 then
    self:Log("ERROR GameVM.Trigger.Player:getHost Faile")
    self:SetIsSuccessEx(false)
  end
  self:SetIsSuccessEx(true)
  return playerid
end

function PlayerAction:getPosition()
  local pos = GameVM.Trigger.Player:getPosition(self:getHost())
  if not pos or not pos.x then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getPosition ")
  end
  self:SetIsSuccessEx(true)
  return pos
end

function PlayerAction:PlayerAttr()
  local playerid = self:getHost()
  local setnum = {
    150,
    20,
    2,
    10,
    2,
    1,
    1,
    2,
    1,
    1,
    5,
    5,
    5,
    2,
    10,
    2,
    10,
    2,
    10,
    50,
    2,
    2,
    2
  }
  local att = {
    1,
    2,
    3,
    6,
    8,
    10,
    11,
    12,
    13,
    14,
    16,
    17,
    18,
    19,
    20,
    21,
    22,
    23,
    26,
    27,
    29,
    30
  }
  for i = 1, #att do
    GameVM.Trigger.Player:setPlayerAttr(playerid, att[i], setnum[i])
    local num = GameVM.Trigger.Player:getPlayerAttr(playerid, att[i])
    if num ~= setnum[i] then
      self:SetIsSuccessEx(false)
      if 28 <= att[i] and att[i] <= 30 then
        self:Log("ERROR GameVM.Trigger.Player:getPlayerAttr ", att[i], "\233\156\128\232\166\129\232\174\190\231\189\174\228\189\147\229\138\155\229\128\188")
      elseif 5 <= att[i] and att[i] <= 6 then
        self:Log("ERROR GameVM.Trigger.Player:getPlayerAttr ", att[i], "\233\156\128\232\166\129\232\174\190\231\189\174\233\165\165\233\165\191\229\128\188")
      elseif att[i] == 27 then
        self:Log("ERROR GameVM.Trigger.Player:getPlayerAttr ", att[i], num, setnum[i], "\233\156\128\232\166\129\229\188\128\229\144\175\231\187\143\233\170\140\230\168\161\229\188\143 \230\156\128\229\164\167\231\187\143\233\170\14050")
      else
        self:Log("ERROR GameVM.Trigger.Player:getPlayerAttr " .. att[i], num, setnum[i])
      end
    end
  end
  self:SetIsSuccessEx(true)
end

function PlayerAction:setPosition()
  local pos = self:getPosition(self:getHost())
  if not pos or not pos.x then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setPosition1 ")
  end
  local pos1 = {
    x = pos.x + 1,
    y = pos.y + 1,
    z = pos.z + 1
  }
  local ret = GameVM.Trigger.Player:setPosition(self:getHost(), pos1)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setPosition2 ")
  end
  pos = self:getPosition(self:getHost())
  if table.equal(pos, pos1) == false then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setPosition3 ", pos)
  end
  self:SetIsSuccessEx(true)
  return pos
end

function PlayerAction:killPlayer()
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:killPlayer(playerid)
  if ret == false then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:killPlayer1 ")
  end
  threadpool:wait(1)
  local die = false
  local ret, num, arr = GameVM.World:getAllPlayers(1)
  for k, v in pairs(arr) do
    if v == playerid then
      die = true
      break
    end
  end
  if not die then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:killPlayer2", arr)
  end
end

function PlayerAction:reviveToPos()
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:killPlayer(playerid)
  if ret == false then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:reviveToPos1 ")
  end
  threadpool:wait(1)
  local pos = self:getPosition()
  pos = {
    x = pos.x + 1,
    y = pos.y + 1,
    z = pos.z + 1
  }
  local ret = GameVM.Trigger.Player:reviveToPos(playerid, pos)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:reviveToPos2 ")
  end
  local die = false
  local ret, num, arr = GameVM.World:getAllPlayers(0)
  for k, v in pairs(arr) do
    if v == playerid then
      die = true
      break
    end
  end
  if not die then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:reviveToPos3", arr)
  end
end

function PlayerAction:teleportHome()
  local playerid = self:getHost()
  local pos = self:getPosition(playerid)
  local pos1 = {
    x = pos.x + 11,
    y = pos.y,
    z = pos.z + 10
  }
  GameVM.Trigger.Player:setPosition(playerid, pos1)
  threadpool:wait(1)
  local ret = GameVM.Player:teleportHome(playerid)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:teleportHome ")
  end
  threadpool:wait(1)
  local pos = self:getPosition()
  local ret, x, y, z = GameVM.Spawnport:getSpawnPoint()
  if not ret or math.abs(pos.x - x) + math.abs(pos.z - z) > 2 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:teleportHome2 ", pos, x, y, z)
  end
end

function PlayerAction:setRevivePoint()
  local playerid = self:getHost()
  local pos = self:getPosition(playerid)
  pos = {
    x = pos.x + 1,
    y = pos.y + 3,
    z = pos.z + 1
  }
  local ret = GameVM.Trigger.Player:setRevivePoint(playerid, pos)
  if ret == false then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setRevivePoint ")
  end
end

function PlayerAction:Team()
  local teamid = 2
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:setTeam(playerid, teamid)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setTeam ")
  end
  local tid = GameVM.Trigger.Player:getTeam(playerid)
  if tid ~= teamid then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getTeam ")
  end
end

function PlayerAction:setFaceDir()
  local dir = {
    90,
    -180,
    -90,
    0
  }
  local camera = CurMainPlayer and CurMainPlayer:getCamera()
  for i = 1, 4 do
    local playerid = self:getHost()
    local oldyaw = camera:getRotateYaw()
    local ret = GameVM.Player:rotateCamera(playerid, dir[i], 0)
    if ret ~= ErrorCode.OK then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Player:setFaceDir ")
    else
      local newyaw = camera:getRotateYaw()
      if newyaw == oldyaw then
        self:SetIsSuccessEx(false)
        self:Log("ERROR GameVM.Trigger.Player:setFaceDir2 ", newyaw, oldyaw, dir[i])
      end
    end
  end
end

function PlayerAction:FaceYaw()
  local yaw = 90
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:setFaceYaw(playerid, yaw)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setFaceYaw ")
  end
  threadpool:wait(3)
  local tid = GameVM.Trigger.Player:getFaceYaw(playerid)
  if tid % yaw == 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getFaceYaw ", tid, yaw)
  end
end

function PlayerAction:mountActor()
  local pos = self:getPosition()
  local ret, objs = GameVM.World:spawnCreature(pos.x, pos.y, pos.z, 3410, 1, false)
  if not ret or not objs[1] then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:mountActor1 ")
  end
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:mountActor(playerid, objs[1])
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:mountActor2 ")
  end
  local objid = GameVM.Trigger.Player:getMountObjid(playerid)
  if objid ~= objs[1] then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getMountObjid1 ")
  end
  threadpool:wait(1)
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:mountActor(playerid)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:mountActor3 ")
  end
  local objid = GameVM.Trigger.Player:getMountObjid(playerid)
  if objid then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getMountObjid2 ")
  end
end

function PlayerAction:getAllPlayers()
  local ret, num, arr = GameVM.World:getAllPlayers()
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getPosition ")
  end
  for k, v in pairs(arr) do
    local ret = GameVM.Actor:isPlayer(v)
    if ret == ErrorCode.FAILED then
      self:SetIsSuccessEx(false)
      self:Log("ERROR World:getAllPlayers ", arr)
    end
  end
  self:SetIsSuccessEx(true)
end

function PlayerAction:playAct()
  local animid = 3
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:playAct(playerid, animid)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:playAct ")
  end
  threadpool:wait(0.5)
  local def = DefMgr:getTriggerActDef(animid)
  if def then
    animid = def.ActID
  end
  local ret = self.unitTestManager:isPlayerPlayAct(playerid, animid)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:playAct2 ")
  end
end

function PlayerAction:useItem()
  local playerid = self:getHost()
  local ret, shotcut = GameVM.Player:getCurShotcut(playerid)
  if ret == ErrorCode.OK then
    self:SetIsSuccessEx(false)
    _G.GameVM.Backpack:setGridItem(playerid, shotcut + 1000, 12500, 1)
  else
    self:Log("ERROR GameVM.Trigger.Player:useItem1 ")
  end
  threadpool:wait(1)
  local ret = GameVM.Trigger.Player:useItem(playerid)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:useItem2 ")
  end
end

function PlayerAction:setJoinJudge()
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:setJoinJudge(playerid)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setJoinJudge ")
  end
  threadpool:wait(1)
  ret = GameVM.Trigger.Player:setQuitJudge(playerid)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setQuitJudge ")
  end
end

function PlayerAction:rotateCamera()
  local path = 20
  local yaw = 20
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:rotateCamera(playerid, path, yaw)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:rotateCamera1 ")
  end
end

function PlayerAction:changeViewMode()
  local playerid = self:getHost()
  for i = 0, 5 do
    local ret = GameVM.Trigger.Player:changeViewMode(playerid, i, false)
    if ret ~= ErrorCode.OK then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Player:changeViewMode ", i)
    end
  end
end

function PlayerAction:setActionAttrState()
  local playerid = self:getHost()
  for i = 0, 11 do
    local ret = GameVM.Trigger.Player:setActionAttrState(playerid, 2 ^ i, false)
    if ret ~= ErrorCode.OK then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Player:setActionAttrState1 ")
    end
    threadpool:wait(0.5)
    local ret = GameVM.Trigger.Player:checkActionAttrState(playerid, 2 ^ i)
    if ret ~= false then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Player:checkActionAttrState ")
    end
    GameVM.Trigger.Player:setActionAttrState(playerid, 2 ^ i, true)
  end
end

function PlayerAction:setItemThrowAttAction()
  local playerid = self:getHost()
  local ret = _G.GameVM.Backpack:addItem(playerid, 257, 1)
  local num = GameVM.Trigger.Player:getBackpackItemNum(playerid, 257)
  if num == 0 then
    self:Log("ERROR GameVM.Trigger.Player:setItemThrowAttAction0 ", num)
  end
  
  local function DisCardFun(disitem)
    GameVM.Trigger.Player:setItemThrowAttAction(playerid, 257, disitem)
    GameVM.Trigger.Player:discardItem(playerid, 1, 257)
    local num = GameVM.Trigger.Player:getBackpackItemNum(playerid, 257)
    if num == 1 and not disitem then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Player:setItemThrowAttAction2 ", disitem)
    elseif num ~= 1 and disitem then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Player:setItemThrowAttAction3 ", disitem)
    end
  end
  
  DisCardFun(true)
  threadpool:wait(1)
  DisCardFun(false)
end

function PlayerAction:getBackpackItemNum()
  local playerid = self:getHost()
  local ret, shotcut = GameVM.Player:getCurShotcut(playerid)
  if ret == ErrorCode.OK then
    _G.GameVM.Backpack:setGridItem(playerid, 1007, 12247, 1)
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getBackpackItemNum ")
  end
  local num = GameVM.Trigger.Player:getBackpackItemNum(playerid, 12247)
  if num ~= 1 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getBackpackItemNum2 ")
  end
end

function PlayerAction:getPropsType()
  local playerid = self:getHost()
  local ret, shotcut = GameVM.Player:getCurShotcut(playerid)
  if ret == ErrorCode.OK then
    _G.GameVM.Backpack:setGridItem(playerid, shotcut + 1000, 12201, 1)
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getPropsType1 ")
  end
  local itemid = GameVM.Trigger.Player:getPropsType(playerid)
  if itemid ~= 12201 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getPropsType2 ")
  end
end

function PlayerAction:actEquipUpByResID()
  local playerid = self:getHost()
  local ret, shotcut = GameVM.Player:getCurShotcut(playerid)
  if ret == ErrorCode.OK then
    _G.GameVM.Backpack:setGridItem(playerid, 1006, 12201, 1)
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getCurShotcut ")
  end
  local ret = GameVM.Trigger.Player:actEquipUpByResID(playerid, 12201)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:actEquipUpyResID ")
  end
  threadpool:wait(1)
  local num = GameVM.Trigger.Player:isEquipByResID(playerid, 12201)
  if not num then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:isEquipByResID ")
  end
  local ret, itemid, num = GameVM.Backpack:getGridItemID(playerid, 8000)
  if itemid ~= 12201 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:actEquipUpyResID2 ")
  end
end

function PlayerAction:actEquipOffByEquipID()
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:actEquipOffByEquipID(playerid, 8000)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:actEquipOffByEquipID1 ")
  end
  local ret, hasnum = GameVM.Backpack:getGridItemID(playerid, 8000)
  if ret ~= ErrorCode.OK or hasnum ~= 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:actEquipOffByEquipID2 ")
  end
end

function PlayerAction:actCreateEquip()
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:actCreateEquip(12201, playerid)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:actCreateEquip ")
  end
  threadpool:wait(1)
  local num = GameVM.Trigger.Player:isEquipByResID(playerid, 12201)
  if not num then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:isEquipByResID ")
  end
  local ret = GameVM.Trigger.Player:actDestructEquip(playerid, 8000)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:actDestructEquip ")
  end
  local num = GameVM.Trigger.Player:isEquipByResID(playerid, 12201)
  if num then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:isEquipByResID ")
  end
end

function PlayerAction:setNickName()
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:setNickName(playerid, "123456")
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setNickName ")
  end
  local ret = GameVM.Trigger.Player:getPlayerName(playerid)
  if ret ~= "123456" then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getPlayerName ", ret)
  end
  local ret = GameVM.Actor:shownickname(playerid, false)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:shownickname ", ret)
  end
end

function PlayerAction:setBodyEffect()
  local playerid = self:getHost()
  local particleid = 1000
  local ret = GameVM.Trigger.Player:playBodyEffectById(playerid, particleid, 1)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:playBodyEffectById ", particleid)
  end
  threadpool:wait(1)
  local ret = self.unitTestManager:isPlayerPlayEffect(playerid, particleid)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:playBodyEffectById2 ")
  end
  local ret = GameVM.Trigger.Player:setBodyEffectScale(playerid, particleid, 10)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setBodyEffectScale ", particleid)
  end
  threadpool:wait(1)
  local ret = GameVM.Trigger.Player:stopBodyEffectById(playerid, particleid)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:stopBodyEffectById ", particleid)
  end
  threadpool:wait(2)
  local ret = self.unitTestManager:isPlayerPlayEffect(playerid, particleid)
  if ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:stopBodyEffectById2 ")
  end
end

function PlayerAction:playSoundEffect()
  local playerid = self:getHost()
  local soundid = 10000
  local ret = GameVM.Trigger.Player:playSoundEffectById(playerid, soundid, 100, 1, true)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:playSoundEffectById1 ", soundid)
  end
  local ret = self.unitTestManager:isPlayerPlaySound(playerid, soundid)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:playSoundEffectById2 ")
  end
  threadpool:wait(10)
  local ret = GameVM.Trigger.Player:stopSoundEffectById(playerid, soundid)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:stopSoundEffectById ", soundid)
  end
  local ret = self.unitTestManager:isPlayerPlaySound(playerid, soundid)
  if ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:stopSoundEffectById2 ")
  end
end

function PlayerAction:playMusic()
  local playerid = self:getHost()
  local soundid = 10000
  local ret = GameVM.Trigger.Player:playMusic(playerid, soundid, 100, 1, true)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:playMusic ", soundid)
  end
  threadpool:wait(10)
  local ret = GameVM.Trigger.Player:stopMusic(playerid, soundid)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:stopMusic ", soundid)
  end
end

function PlayerAction:ImmuneAttackType()
  local playerid = self:getHost()
  
  local function func(iset)
    local ret
    if iset then
      ret = GameVM.Trigger.Player:setImmuneAttackType(playerid, 3)
    else
      ret = GameVM.Trigger.Player:removeImmuneAttackType(playerid, 3)
    end
    if ret == ErrorCode.OK then
    else
      self:Log("ERROR GameVM.Trigger.Player:setImmuneAttackType1 ", iset)
    end
    local val1 = GameVM.Trigger.Player:getPlayerAttr(playerid, 2)
    local buff1 = {id = 33, lvl = 1}
    local addBuff = GameVM.Trigger.Buff:addBuff(playerid, buff1, true)
    threadpool:wait(2)
    local val2 = GameVM.Trigger.Player:getPlayerAttr(playerid, 2)
    GameVM.Trigger.Buff:removeBuff(playerid, buff1)
    if val1 ~= val2 and iset then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Player:setImmuneAttackType2 ", val1, val2)
    elseif val1 == val2 and not iset then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Player:setImmuneAttackType3 ", val1, val2)
    end
  end
  
  func(true)
  threadpool:wait(2)
  func(false)
end

function PlayerAction:shakeCamera()
  local playerid = self:getHost()
  
  local function func(iset)
    local ret
    if iset then
      ret = GameVM.Trigger.Player:shakeCamera(playerid, 3, 500)
    else
      ret = GameVM.Trigger.Player:stopShakeCamera(playerid)
    end
    if ret ~= ErrorCode.OK then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Player:shakeCamera ", iset)
    end
  end
  
  func(true)
  threadpool:wait(4)
  func(false)
end

function PlayerAction:getLeftLifeNum()
  local playerid = self:getHost()
  local ret, num = GameVM.Player:getLeftLifeNum(playerid)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Player:getLeftLifeNum ")
  end
  if num == -1 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Player:getLeftLifeNum2  \229\143\175\232\131\189\233\156\128\232\166\129\229\188\128\229\144\175\229\159\186\231\161\128\232\174\190\231\189\174\231\148\159\229\145\189\230\149\176\229\138\159\232\131\189")
  end
end

function PlayerAction:getDieTimes()
  local playerid = self:getHost()
  local ret, num = GameVM.Player:getDieTimes(playerid)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Player:getDieTimes ")
  end
  if num == -1 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Player:getDieTimes")
  end
end

function PlayerAction:changPlayerMoveType()
  local playerid = self:getHost()
  local ret, num = GameVM.Trigger.Player:changPlayerMoveType(playerid, 1)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Player:changPlayerMoveType ")
  end
  local ret = self.unitTestManager:isPlayerFly(playerid, 1)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:changPlayerMoveType2 ")
  end
  local ret, num = GameVM.Trigger.Player:changPlayerMoveType(playerid, 0)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Player:changPlayerMoveType3 ")
  end
  local ret = self.unitTestManager:isPlayerFly(playerid, 0)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:changPlayerMoveType4 ")
  end
end

function PlayerAction:forceOpenBoxUI()
  local playerid = self:getHost()
  local ret, num = GameVM.Player:forceOpenBoxUI(playerid, 802)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Player:forceOpenBoxUI ", 802)
  end
  threadpool:wait(1)
  local furnaceframe = GetInst("MiniUIManager"):GetUI("MiniUIFurnaceMain")
  if not furnaceframe or (furnaceframe and furnaceframe.rootNode:isVisible()) == false then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Player:forceOpenBoxUI2 ")
  end
  if furnaceframe then
    GetInst("MiniUIManager"):HideUI("MiniUIFurnaceMain")
  end
end

function PlayerAction:openBoxByPos()
  local playerid = self:getHost()
  local pos = self:getPosition()
  local pos1 = {
    x = pos.x + 5,
    y = pos.y,
    z = pos.z + 5
  }
  local ids = {
    800,
    801,
    802
  }
  local framename = {
    "ToolBoxFrameAutoGen",
    "storageBoxFrameAutoGen",
    "MiniUIFurnaceMain"
  }
  for i = 1, 3 do
    local id = ids[i]
    GameVM.Block:placeBlock(id, pos1.x, pos1.y, pos1.z)
    local ret, num = GameVM.Player:openBoxByPos(playerid, pos1.x, pos1.y, pos1.z)
    if ret ~= ErrorCode.OK then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Player:openBoxByPos ", id)
    end
    threadpool:wait(1)
    local ComposeMain = GetInst("MiniUIManager"):GetUI(framename[i])
    if not ComposeMain or (ComposeMain and ComposeMain.rootNode:isVisible()) == false then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Player:openBoxByPos2 ", id, framename[i], ComposeMain)
    end
    if ComposeMain then
      GetInst("MiniUIManager"):HideUI(framename[i])
    end
  end
end

function PlayerAction:onCurToolUsed()
  local playerid = self:getHost()
  local ret, shotcut = GameVM.Player:getCurShotcut(playerid)
  if ret == ErrorCode.OK then
    self:SetIsSuccessEx(false)
    _G.GameVM.Backpack:setGridItem(playerid, shotcut + 1000, 12502, 10)
  end
  threadpool:wait(1)
  local ret = GameVM.Player:onCurToolUsed(playerid, 1)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:onCurToolUsed ")
  end
  local ret, shotcut = GameVM.Player:getCurShotcut(playerid)
  if ret == ErrorCode.OK then
    self:SetIsSuccessEx(false)
    _G.GameVM.Backpack:setGridItem(playerid, shotcut + 1000, 12005, 10)
  end
  GameVM.Player:setSkillCD(12005, 5)
  threadpool:wait(1)
  local ret = GameVM.Player:onCurToolUsed(playerid, 20)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:onCurToolUsed ")
  end
end

function PlayerAction:playAdvertisingCallback()
  local rest = GameVM.Player:playAdvertisingCallback(self.CommTools:GetHostUin(), "\229\185\191\229\145\138\230\181\139\232\175\149", function(b)
  end)
  self:SetIsSuccessEx(rest == ErrorCode.OK)
  self:Log("playAdvertisingCallback", rest == ErrorCode.OK)
end

function PlayerAction:playQQMusic()
  local musicList = GetInst("QQMusicPlayerManager"):GetRecommendList()
  if musicList and 0 < #musicList then
    self.playeMusicId = musicList[1]
    local rest = GameVM.Player:playQQMusic(GameVM.Trigger.Player:getHost(), self.playeMusicId, 1, false)
    self:SetIsSuccessEx(rest == ErrorCode.OK)
    self:Log("playQQMusic", rest == ErrorCode.OK)
  else
    self:SetIsSuccessEx(false)
    self:Log("playQQMusic: \232\142\183\229\143\150\228\184\141\229\136\176\233\159\179\228\185\144id\230\151\160\230\179\149\230\181\139\232\175\149")
  end
end

function PlayerAction:operateQQMusic()
  if self.playeMusicId then
    local rest = GameVM.Player:operateQQMusic(_G.QQMUSICOP.PAUSE, GameVM.Trigger.Player:getHost())
    self:SetIsSuccessEx(rest == ErrorCode.OK)
    self:Log("operateQQMusic", rest == ErrorCode.OK)
  end
end

function PlayerAction:hideUIView()
  local rest = GameVM.Player:hideUIView(GameVM.Trigger.Player:getHost(), self.UiId)
  self:SetIsSuccessEx(rest == ErrorCode.OK)
  self:Log("hideUIView---\233\156\128\232\166\129\229\156\168\229\155\186\229\174\154\232\180\166\229\143\183\230\181\139\232\175\149", rest == ErrorCode.OK)
end

function PlayerAction:openUIView()
  local rest = GameVM.Player:openUIView(GameVM.Trigger.Player:getHost(), self.UiId)
  self:SetIsSuccessEx(rest == ErrorCode.OK)
  self:Log("hideUIView---\233\156\128\232\166\129\229\156\168\229\155\186\229\174\154\232\180\166\229\143\183\230\181\139\232\175\149", rest == ErrorCode.OK)
end

function PlayerAction:appendSpeed()
  local playerid = self:getHost()
  local pos = GameVM.Trigger.Actor:getPosition(playerid)
  local ret = GameVM.Trigger.Actor:appendSpeed(playerid, {
    x = 1,
    y = 0,
    z = 0
  }, 2)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("Warn GameVM.Trigger.Actor:appendSpeed1 ", ret)
  end
  threadpool:wait(0.5)
  local pos1 = GameVM.Trigger.Actor:getPosition(playerid)
  if pos.x == pos1.x then
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Actor:appendSpeed ", pos, pos1)
  end
end

function PlayerAction:OnStart()
  self:getHost()
  self:PlayerAttr()
  self:getPosition()
  self:setPosition()
  self:killPlayer()
  self:reviveToPos()
  self:getAllPlayers()
  self:Team()
  self:FaceYaw()
  self:mountActor()
  self:playAct()
  self:useItem()
  self:setJoinJudge()
  self:rotateCamera()
  self:changeViewMode()
  self:setActionAttrState()
  self:setItemThrowAttAction()
  self:getBackpackItemNum()
  self:getPropsType()
  self:actCreateEquip()
  self:actEquipUpByResID()
  self:actEquipOffByEquipID()
  self:setNickName()
  self:setBodyEffect()
  self:playSoundEffect()
  self:ImmuneAttackType()
  self:shakeCamera()
  self:setFaceDir()
  self:FaceYaw()
  self:getLeftLifeNum()
  self:getDieTimes()
  self:changPlayerMoveType()
  self:forceOpenBoxUI()
  self:openBoxByPos()
  self:onCurToolUsed()
  self:teleportHome()
  self:playAdvertisingCallback()
  self:playQQMusic()
  self:operateQQMusic()
  self:appendSpeed()
  local envid = get_game_env()
  if envid == 0 then
    self.UiId = "7020341840237560820"
  else
    self.UiId = "7019170924349585623"
  end
  self:hideUIView()
  self:openUIView()
end
