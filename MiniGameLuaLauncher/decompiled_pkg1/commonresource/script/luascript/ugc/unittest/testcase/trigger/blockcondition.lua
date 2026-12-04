local BlockCondition = ClassEx("BlockCondition", ClassList.TestCaseBase)

function BlockCondition:OnStart()
  local pos = self.CommTools:GetPlayPos()
  local posWater = {
    x = pos.x,
    y = pos.y,
    z = pos.z + 10
  }
  local face = FACE_DIRECTION.DIR_POS_Y
  local rblock = 520
  local isCreate = GameVM.Trigger.Block:createBlock(pos, rblock, face)
  local isCreateWater = GameVM.Trigger.Block:createBlock(posWater, 3)
  local flag = true
  if isCreate then
    self.pos = pos
  end
  if isCreateWater then
    self.posWater = posWater
  end
  if isCreate and isCreateWater then
    local getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
    local isSolidBlock = GameVM.Block:isSolidBlock(pos.x, pos.y, pos.z)
    local isSolidBlockW = GameVM.Block:isSolidBlock(posWater.x, posWater.y, posWater.z)
    local isLiquidBlock = GameVM.Block:isLiquidBlock(pos.x, pos.y, pos.z)
    local isLiquidBlockW = GameVM.Block:isLiquidBlock(posWater.x, posWater.y, posWater.z)
    local isAirBlock = GameVM.Block:isAirBlock(pos.x, pos.y, pos.z)
    local isAirBlockA = GameVM.Block:isAirBlock(pos.x, pos.y + 100, pos.z)
    local dis = GameVM.Trigger.Block:getBlocksDistance(pos, posWater)
    local dir = GameVM.Trigger.Block:getBlockDir(pos)
    flag = dir == face
    flag = flag and getBlockid == rblock
    flag = flag and isSolidBlock == ErrorCode.OK and isSolidBlockW ~= ErrorCode.OK and isLiquidBlock ~= ErrorCode.OK and isLiquidBlockW == ErrorCode.OK and isAirBlock ~= ErrorCode.OK and isAirBlockA == ErrorCode.OK
    self:Log("getBlockDir: ", tostring(dir == face))
    self:Log("getBlockByPos: ", tostring(getBlockid == rblock))
    self:Log("isSolidBlock: ", tostring(isSolidBlock == ErrorCode.OK and isSolidBlockW ~= ErrorCode.OK))
    self:Log("isLiquidBlock: ", tostring(isLiquidBlock ~= ErrorCode.OK and isLiquidBlockW == ErrorCode.OK))
    self:Log("isAirBlock: ", tostring(isAirBlock ~= ErrorCode.OK and isAirBlockA == ErrorCode.OK))
    self:Log("getBlocksDistance: ", tostring(dis == 10))
  else
    self:Log("createBlock: false")
    flag = false
  end
  self:SetIsSuccess(flag)
end

function BlockCondition:OnFinish()
  if self.pos then
    GameVM.Trigger.Block:destroyBlock(self.pos)
  end
  if self.posWater then
    GameVM.Trigger.Block:destroyBlock(self.posWater)
  end
end
