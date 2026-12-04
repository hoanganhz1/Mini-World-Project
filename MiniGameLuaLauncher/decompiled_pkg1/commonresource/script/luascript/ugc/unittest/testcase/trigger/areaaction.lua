local AreaAction = ClassEx("AreaAction", ClassList.TestCaseBase)

function AreaAction:OnStart()
  self:AreaApi()
  self:fillAction()
  self:RectAction()
end

function AreaAction:fillAction()
  local AllDir = {
    DIR_NEG_X,
    DIR_POS_X,
    DIR_NEG_Z,
    DIR_POS_Z,
    DIR_NEG_Y,
    DIR_POS_Y
  }
  local flag = true
  local tempid
  local playerPos = self.CommTools:GetPlayPos()
  local center = {
    x = playerPos.x,
    y = playerPos.y + 10,
    z = playerPos.z
  }
  local cloneStartPos = {
    x = center.x + 5,
    y = center.y,
    z = center.z
  }
  local _, areaid = GameVM.Area:createAreaRect(center, {
    x = 2,
    y = 2,
    z = 2
  })
  local hasArea, tempid = GameVM.Area:getAreaByPos(center)
  if areaid then
    for i, dir in ipairs(AllDir) do
      local fillByBlock = GameVM.Trigger.Area:fillByBlock(200, areaid, dir)
      threadpool:wait(2)
      local getBlockid1 = GameVM.Trigger.Block:getBlockByPos(center)
      if fillByBlock and getBlockid1 ~= 0 then
        self:Log("fillByBlock true, dir:", dir)
      else
        self:Log("fillByBlock false, dir:", dir, fillByBlock, getBlockid1)
        flag = false
      end
      local replaceBlock = GameVM.Trigger.Area:replaceBlockToNewBlock(areaid, 200, 332, dir)
      threadpool:wait(2)
      local rpid = GameVM.Trigger.Block:getBlockByPos(center)
      if replaceBlock and rpid == 332 then
        self:Log("replaceBlockToNewBlock true, dir:", dir)
      else
        self:Log("replaceBlockToNewBlock false, dir:", dir, replaceBlock, rpid)
      end
      local cloneArea = GameVM.Trigger.Area:cloneArea(areaid, cloneStartPos)
      threadpool:wait(2)
      local getBlockid2 = GameVM.Trigger.Block:getBlockByPos(cloneStartPos)
      if cloneArea and getBlockid2 ~= 0 then
        self:Log("cloneArea true, dir:", dir)
      else
        self:Log("cloneArea false, dir:", dir, cloneArea, getBlockid2)
        flag = false
      end
      local clearAllBlock = GameVM.Trigger.Area:clearAllBlock(areaid, 332)
      threadpool:wait(2)
      local getBlockid3 = GameVM.Trigger.Block:getBlockByPos(center)
      local clearAreaRealAllBlock = GameVM.Trigger.Area:clearAreaRealAllBlock(cloneStartPos, {
        x = cloneStartPos.x + 20,
        y = cloneStartPos.y + 20,
        z = cloneStartPos.z + 20
      }, 332)
      threadpool:wait(2)
      local getBlockid4 = GameVM.Trigger.Block:getBlockByPos(cloneStartPos)
      if getBlockid1 ~= 0 and getBlockid3 == 0 then
        self:Log("clearAllBlock true, dir:", dir)
      else
        self:Log("clearAllBlock false, dir:", dir, getBlockid1, getBlockid3)
        flag = false
      end
      if getBlockid2 ~= 0 and getBlockid4 == 0 then
        self:Log("clearAreaRealAllBlock true")
      else
        self:Log("clearAreaRealAllBlock false", getBlockid2, getBlockid4)
        flag = false
      end
    end
    GameVM.Area:destroyArea(areaid)
  else
    flag = false
  end
  self:SetIsSuccessEx(flag)
end

function AreaAction:RectAction()
  local flag = true
  local playerid = self.CommTools:GetHostUin()
  local playerPos = self.CommTools:GetPlayPos()
  local actorPos = {
    x = playerPos.x + 1,
    y = playerPos.y,
    z = playerPos.z
  }
  local blockPos = {
    x = playerPos.x + 3,
    y = playerPos.y + 1,
    z = playerPos.z
  }
  local randomActorID = GameVM.Trigger.Creature:randomActorID()
  GameVM.Trigger.Creature:createActor(actorPos, 1, randomActorID, 1)
  local objID = GameVM.Trigger.Creature:getLastCreateCreatureObjId()
  local blockid = 200
  local createBlock = GameVM.Trigger.Block:createBlock(blockPos, blockid)
  
  local function comparePos(pos1, pos2)
    if type(pos1) ~= "table" and type(pos2) ~= "table" then
      return false
    end
    return math.floor(pos1.x) == math.floor(pos2.x) and math.floor(pos1.y) == math.floor(pos2.y) and math.floor(pos1.z) == math.floor(pos2.z)
  end
  
  local function isObjInTable(id, tb)
    if type(tb) ~= "table" then
      return false
    end
    for i, v in ipairs(tb) do
      if v == id then
        return true
      end
    end
    return false
  end
  
  local tempid
  local areaid = GameVM.Trigger.Area:createAreaRect(playerPos, 10, 10, 10)
  local hasArea, tempid = GameVM.Area:getAreaByPos(playerPos)
  if areaid and tempid == areaid and hasArea == ErrorCode.OK then
    self:Log("createAreaRect true")
    local center = GameVM.Trigger.Area:getCenterPos(areaid)
    if center and comparePos(center, playerPos) then
      self:Log("getCenterPos true")
    else
      self:Log("getCenterPos false")
      flag = false
    end
    local areaid2 = GameVM.Trigger.Area:offsetArea(areaid, 50, 50, 50)
    hasArea = GameVM.Area:getAreaByPos({
      x = playerPos.x + 50,
      y = playerPos.y + 50,
      z = playerPos.z + 50
    })
    if areaid2 and hasArea == ErrorCode.OK then
      self:Log("offsetArea true")
      local posInArea1 = GameVM.Trigger.Area:posInArea(playerPos, areaid)
      local posInArea2 = GameVM.Trigger.Area:posInArea(playerPos, areaid2)
      if posInArea1 and not posInArea2 then
        self:Log("posInArea true")
      else
        self:Log("posInArea false")
        flag = false
      end
      local randomPos = GameVM.Trigger.Area:getRandomPos(areaid)
      if GameVM.Trigger.Area:posInArea(randomPos, areaid) then
        self:Log("getRandomPos true")
      else
        self:Log("getRandomPos false")
        flag = false
      end
      local objInArea1 = GameVM.Trigger.Area:objInArea(playerid, areaid)
      local objInArea2 = GameVM.Trigger.Area:objInArea(playerid, areaid2)
      if objInArea1 and not objInArea2 then
        self:Log("objInArea true")
      else
        self:Log("objInArea false")
        flag = false
      end
      local blockInArea1 = GameVM.Trigger.Area:blockInArea(blockid, areaid)
      local blockInArea2 = GameVM.Trigger.Area:blockInArea(blockid, areaid2)
      if createBlock and blockInArea1 and not blockInArea2 then
        self:Log("blockInArea true")
      else
        self:Log("blockInArea false")
        flag = false
      end
      local group1 = GameVM.Trigger.Area:getAreaPlayers(areaid)
      local group2 = GameVM.Trigger.Area:getAreaPlayers(areaid2)
      local ret1, players1 = GameVM.PlayerGroup:getAllPlayers(group1)
      local ret2, players2 = GameVM.PlayerGroup:getAllPlayers(group2)
      local getArea1 = players1 and isObjInTable(playerid, players1)
      local getArea2 = players2 and isObjInTable(playerid, players2)
      if getArea1 and not getArea2 then
        self:Log("getAreaPlayers true")
      else
        self:Log("getAreaPlayers false")
        flag = false
      end
      local group3 = GameVM.Trigger.Area:getAreaCreatures(areaid)
      local group4 = GameVM.Trigger.Area:getAreaCreatures(areaid2)
      local ret1, objs1 = GameVM.CreatureGroup:getAllCreatures(group3)
      local ret2, objs2 = GameVM.CreatureGroup:getAllCreatures(group4)
      local getAreaCreatures1 = objs1 and isObjInTable(objID, objs1)
      local getAreaCreatures2 = objs2 and isObjInTable(objID, objs2)
      if getAreaCreatures1 and not getAreaCreatures2 then
        self:Log("getAreaCreatures true")
      else
        self:Log("getAreaCreatures false")
        flag = false
      end
      local code, getPosBegin, getPosEnd = GameVM.Area:getAreaRectRange(areaid)
      local ret, objs = GameVM.Area:getAllObjsInAreaRangeByObjTypes(getPosBegin, getPosEnd, {
        OBJ_TYPE.OBJTYPE_PLAYER,
        OBJ_TYPE.OBJTYPE_CREATURE
      })
      if ErrorCode.OK == ret and isObjInTable(playerid, objs) and isObjInTable(objID, objs) then
        self:Log("api getAllObjsInAreaRangeByObjTypes true")
      else
        self:Log("api getAllObjsInAreaRangeByObjTypes false")
        flag = false
      end
    else
      self:Log("offsetArea false")
      self:Log("posInArea false")
      self:Log("objInArea false")
      self:Log("blockInArea false")
      self:Log("getAreaPlayers false")
      self:Log("getAreaCreatures false")
      flag = false
    end
    local areaid3 = GameVM.Trigger.Area:expandArea(areaid, 10, 10, 10)
    hasArea, tempid = GameVM.Area:getAreaByPos({
      x = playerPos.x + 15,
      y = playerPos.y,
      z = playerPos.z
    })
    if areaid3 and tempid == areaid3 and hasArea == ErrorCode.OK then
      self:Log("expandArea true")
    else
      self:Log("expandArea false")
      flag = false
    end
    GameVM.Area:destroyArea(areaid)
    if areaid2 then
      GameVM.Area:destroyArea(areaid2)
    end
    if areaid3 then
      GameVM.Area:destroyArea(areaid3)
    end
  else
    self:Log("createAreaRect false")
    flag = false
  end
  GameVM.Trigger.Creature:removeActor(objID)
  GameVM.Trigger.Block:destroyBlock(blockPos)
  self:SetIsSuccessEx(flag)
end

function AreaAction:AreaApi()
  local playerid = self.CommTools:GetHostUin()
  local playerPos = self.CommTools:GetPlayPos()
  local center = {
    x = math.floor(playerPos.x),
    y = math.floor(playerPos.y) + 10,
    z = math.floor(playerPos.z)
  }
  local r = 2
  local posBegin = {
    x = center.x - r,
    y = center.y - r,
    z = center.z - r
  }
  local posEnd = {
    x = center.x + r,
    y = center.y + r,
    z = center.z + r
  }
  local code, areaid = GameVM.Area:createAreaRect(center, {
    x = r,
    y = r,
    z = r
  })
  local hasArea, tempid = GameVM.Area:getAreaByPos(center)
  if ErrorCode.OK == code and ErrorCode.OK == hasArea then
    self:Log("api createAreaRect true")
  else
    self:Log("api createAreaRect false")
    self:SetIsSuccessEx(false)
  end
  local code, lenx, leny, lenz = GameVM.Area:getAreaRectLength(areaid)
  local len = r + r + 1
  if len == lenx and len == leny and len == lenz then
    self:Log("api getAreaRectLength true")
  else
    self:Log("api getAreaRectLength false")
    self:SetIsSuccessEx(false)
  end
  local code, getPosBegin, getPosEnd = GameVM.Area:getAreaRectRange(areaid)
  if posBegin.x == getPosBegin.x and posBegin.y == getPosBegin.y and posBegin.z == getPosBegin.z and posEnd.x == getPosEnd.x and posEnd.y == getPosEnd.y and posEnd.z == getPosEnd.z then
    self:Log("api getAreaRectRange true")
  else
    self:Log("api getAreaRectRange false")
    self:SetIsSuccessEx(false)
  end
  local code = GameVM.Area:destroyArea(areaid)
  threadpool:wait(3)
  local hasArea, tempid = GameVM.Area:getAreaByPos(center)
  if ErrorCode.OK == code and ErrorCode.OK ~= hasArea then
    self:Log("api destroyArea true")
  else
    self:Log("api destroyArea false")
    self:SetIsSuccessEx(false)
  end
  local code, areaid = GameVM.Area:createAreaRectByRange({
    x = center.x - r,
    y = center.y - r,
    z = center.z - r
  }, {
    x = center.x + r,
    y = center.y + r,
    z = center.z + r
  })
  local hasArea, tempid = GameVM.Area:getAreaByPos(center)
  if ErrorCode.OK == code and ErrorCode.OK == hasArea then
    self:Log("api createAreaRectByRange true")
  else
    self:Log("api createAreaRectByRange false")
    self:SetIsSuccessEx(false)
  end
  local code = GameVM.Area:destroyArea(areaid)
  threadpool:wait(3)
end
