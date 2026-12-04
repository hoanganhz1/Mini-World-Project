local GraphicsAction = ClassEx("GraphicsAction", ClassList.TestCaseBase)

function GraphicsAction:OnStart()
  self:CreateAndDestroyGraphicsByPos()
  self:CreateAndDestroyGraphicsByActor()
end

function GraphicsAction:CreateAndDestroyGraphicsByPos()
  local playerPos = self.CommTools:GetPlayPos()
  local playerid = GameVM.Trigger.Player:getHost()
  local pos2 = {
    x = playerPos.x + 100,
    y = playerPos.y,
    z = playerPos.z + 100
  }
  local color = GameVM.Trigger.Graphics:getRandomColor()
  local randomActorID = GameVM.Trigger.Creature:randomActorID()
  GameVM.Trigger.Creature:createActor(pos2, 1, randomActorID, 1)
  local objID = GameVM.Trigger.Creature:getLastCreateCreatureObjId()
  local graphicInfo = GameVM.Trigger.Graphics:makeGraphicsText("graphic", 16, 0.8, 1)
  local flotageTextInfo = GameVM.Trigger.Graphics:makeflotageText("floatageText", 16, 2)
  local progressInfo = GameVM.Trigger.Graphics:makeGraphicsPro(50, 100, color, 3)
  local arrowToPos = GameVM.Trigger.Graphics:makeGraphicsArrowToPos(pos2, 3, color, 4)
  local arrowToActor = GameVM.Trigger.Graphics:makeGraphicsArrowToActor(objID, 3, color, 5)
  local surfaceToPos = GameVM.Trigger.Graphics:makeGraphicsSurfaceToPos(pos2, 3, color, 6)
  local surfaceToActor = GameVM.Trigger.Graphics:makeGraphicsSurfaceToActor(objID, 3, color, 7)
  local lineToPos = GameVM.Trigger.Graphics:makeGraphicsLineToPos(pos2, 3, color, 8)
  local lineToActor = GameVM.Trigger.Graphics:makeGraphicsLineToActor(objID, 3, color, 9)
  local flag = true
  
  local function createAndDestroyByPos(pos, info)
    local createGraphics, graphid, hasGraphics, deleteGraphics
    local id = info.itype or info.id
    createGraphics, graphid = GameVM.Trigger.Graphics:createGraphicsByPos(pos, info)
    local x, y, z = math.floor(pos.x), math.floor(pos.y), math.floor(pos.z)
    hasGraphics = GraphicsManager:findGraphics(BlockUtil:GenerateWCoord(x, y, z), -1, info.Type)
    if createGraphics == ErrorCode.OK and hasGraphics then
      deleteGraphics = GameVM.Trigger.Graphics:removeGraphicsByPos(pos, id, info.Type)
      hasGraphics = GraphicsManager:findGraphics(BlockUtil:GenerateWCoord(x, y, z), -1, info.Type)
      if deleteGraphics == ErrorCode.OK and not hasGraphics then
        return true
      else
        return false
      end
    else
      return false
    end
  end
  
  if createAndDestroyByPos(playerPos, graphicInfo) then
    self:Log("createAndDestroyGraphicsTextByPos: true")
  else
    self:Log("createAndDestroyGraphicsTextByPos: false")
    flag = false
  end
  if createAndDestroyByPos(playerPos, flotageTextInfo) then
    self:Log("createAndDestroyFlotageTextByPos: true")
  else
    self:Log("createAndDestroyFlotageTextByPos: false")
    flag = false
  end
  if createAndDestroyByPos(playerPos, progressInfo) then
    self:Log("createAndDestroyProgressByPos: true")
  else
    self:Log("createAndDestroyProgressByPos: false")
    flag = false
  end
  if createAndDestroyByPos(playerPos, arrowToPos) then
    self:Log("createAndDestroyarrowPosToPos: true")
  else
    self:Log("createAndDestroyarrowPosToPos: false")
    flag = false
  end
  if createAndDestroyByPos(playerPos, arrowToActor) then
    self:Log("createAndDestroyArrowPosToActor: true")
  else
    self:Log("createAndDestroyArrowPosToActor: false")
    flag = false
  end
  if createAndDestroyByPos(playerPos, surfaceToPos) then
    self:Log("createAndDestroySurfacePosToPos: true")
  else
    self:Log("createAndDestroySurfacePosToPos: false")
    flag = false
  end
  if createAndDestroyByPos(playerPos, surfaceToActor) then
    self:Log("createAndDestroySurfacePosToActor: true")
  else
    self:Log("createAndDestroySurfacePosToActor: false")
    flag = false
  end
  if createAndDestroyByPos(playerPos, lineToPos) then
    self:Log("createAndDestroyLinePosToPos: true")
  else
    self:Log("createAndDestroyLinePosToPos: false")
    flag = false
  end
  if createAndDestroyByPos(playerPos, lineToActor) then
    self:Log("createAndDestroyLinePosToActor: true")
  else
    self:Log("createAndDestroyLinePosToActor: false")
    flag = false
  end
  GameVM.Trigger.Creature:removeActor(objID)
  self:SetIsSuccessEx(flag)
end

function GraphicsAction:CreateAndDestroyGraphicsByActor()
  local playerPos = self.CommTools:GetPlayPos()
  local playerid = GameVM.Trigger.Player:getHost()
  local pos2 = {
    x = playerPos.x + 100,
    y = playerPos.y,
    z = playerPos.z + 100
  }
  local color = GameVM.Trigger.Graphics:getRandomColor()
  local randomActorID = GameVM.Trigger.Creature:randomActorID()
  GameVM.Trigger.Creature:createActor(pos2, 1, randomActorID, 1)
  local objID = GameVM.Trigger.Creature:getLastCreateCreatureObjId()
  local graphicInfo = GameVM.Trigger.Graphics:makeGraphicsText("graphic", 16, 0.8, 1)
  local flotageTextInfo = GameVM.Trigger.Graphics:makeflotageText("floatageText", 16, 2)
  local progressInfo = GameVM.Trigger.Graphics:makeGraphicsPro(50, 100, color, 3)
  local arrowToPos = GameVM.Trigger.Graphics:makeGraphicsArrowToPos(pos2, 3, color, 4)
  local arrowToActor = GameVM.Trigger.Graphics:makeGraphicsArrowToActor(objID, 3, color, 5)
  local surfaceToPos = GameVM.Trigger.Graphics:makeGraphicsSurfaceToPos(pos2, 3, color, 6)
  local surfaceToActor = GameVM.Trigger.Graphics:makeGraphicsSurfaceToActor(objID, 3, color, 7)
  local lineToPos = GameVM.Trigger.Graphics:makeGraphicsLineToPos(pos2, 3, color, 8)
  local lineToActor = GameVM.Trigger.Graphics:makeGraphicsLineToActor(objID, 3, color, 9)
  local flag = true
  
  local function createAndDestroyByActor(actorId, info)
    local createGraphics, graphid, hasGraphics, deleteGraphics
    local dir = {
      x = 1,
      y = 1,
      z = 1
    }
    local id = info.itype or info.id
    createGraphics, graphid = GameVM.Trigger.Graphics:createGraphicsByActor(actorId, info, dir, 0, 0, 0)
    hasGraphics = GraphicsManager:findGraphics(BlockUtil:GenerateWCoord(0, 0, 0), actorId, info.Type)
    if createGraphics == ErrorCode.OK and hasGraphics then
      deleteGraphics = GameVM.Trigger.Graphics:removeGraphicsByObjID(actorId, id, info.Type)
      hasGraphics = GraphicsManager:findGraphics(BlockUtil:GenerateWCoord(0, 0, 0), actorId, info.Type)
      if deleteGraphics == ErrorCode.OK and not hasGraphics then
        return true
      else
        return false
      end
    else
      return false
    end
  end
  
  if createAndDestroyByActor(playerid, graphicInfo) then
    self:Log("createAndDestroyGraphicsTextByActor: true")
  else
    self:Log("createAndDestroyGraphicsTextByActor: false")
    flag = false
  end
  if createAndDestroyByActor(playerid, flotageTextInfo) then
    self:Log("createAndDestroyFlotageTextByActor: true")
  else
    self:Log("createAndDestroyFlotageTextByActor: false")
    flag = false
  end
  if createAndDestroyByActor(playerid, progressInfo) then
    self:Log("createAndDestroyProgressByActor: true")
  else
    self:Log("createAndDestroyProgressByActor: false")
    flag = false
  end
  if createAndDestroyByActor(playerid, arrowToPos) then
    self:Log("createAndDestroyArrowActorToPos: true")
  else
    self:Log("createAndDestroyArrowActorToPos: false")
    flag = false
  end
  if createAndDestroyByActor(playerid, arrowToActor) then
    self:Log("createAndDestroyArrowActorToActor: true")
  else
    self:Log("createAndDestroyArrowActorToActor: false")
    flag = false
  end
  if createAndDestroyByActor(playerid, surfaceToPos) then
    self:Log("createAndDestroySurfaceActorToPos: true")
  else
    self:Log("createAndDestroySurfaceActorToPos: false")
    flag = false
  end
  if createAndDestroyByActor(playerid, surfaceToActor) then
    self:Log("createAndDestroySurfaceActorToActor: true")
  else
    self:Log("createAndDestroySurfaceActorToActor: false")
    flag = false
  end
  if createAndDestroyByActor(playerid, lineToPos) then
    self:Log("createAndDestroyLineActorToPos: true")
  else
    self:Log("createAndDestroyLineActorToPos: false")
    flag = false
  end
  if createAndDestroyByActor(playerid, lineToActor) then
    self:Log("createAndDestroyLineActorToActor: true")
  else
    self:Log("createAndDestroyLineActorToActor: false")
    flag = false
  end
  GameVM.Trigger.Creature:removeActor(objID)
  self:SetIsSuccessEx(flag)
end
