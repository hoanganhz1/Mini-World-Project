local BlockNormalAcion = ClassEx("BlockNormalAcion", ClassList.TestCaseBase)

function BlockNormalAcion:OnStart()
  self:CreateAndDestroy()
  self:DestroyBlockDrop()
  self:SetBlockSettingAttStatus()
  self:SetBlockSwitchStatus()
  self:SetBlockAllOther()
end

function BlockNormalAcion:CreateAndDestroy()
  local pos = self.CommTools:GetPlayPos()
  local blockType = GameVM.Trigger.Block:randomBlockID()
  self:Log("randomBlockID: ", tostring(blockType ~= 0))
  local isCreate = GameVM.Trigger.Block:createBlock(pos, 200)
  local getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
  local flag = true
  if getBlockid ~= 0 and isCreate then
    self:Log("createBlock: true")
    local replaceBlock = GameVM.Trigger.Block:replaceBlock(pos, 105)
    local greplaceBlockId = GameVM.Trigger.Block:getBlockByPos(pos)
    if replaceBlock and greplaceBlockId == 105 then
      self:Log("replaceBlock: true")
    else
      self:Log("replaceBlock: false")
      flag = false
    end
    local isDestroy = GameVM.Trigger.Block:destroyBlock(pos)
    flag = flag and isDestroy
    getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
    if getBlockid ~= 0 then
      flag = false
    end
    self:Log("destroyBlock: ", tostring(getBlockid == 0))
  else
    self:Log("createBlock: false or getBlockByPos: false")
    flag = false
  end
  self:SetIsSuccessEx(flag)
end

function BlockNormalAcion:DestroyBlockDrop()
  local pos = self.CommTools:GetPlayPos()
  local isCreate = GameVM.Trigger.Block:createBlock(pos, 520)
  local getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
  local flag = true
  if getBlockid ~= 0 and isCreate then
    flag = GameVM.Trigger.Block:destroyBlockDrop(pos)
    if flag then
      local isFind = self.CommTools:FindNearIsHasItemType(pos, 10, 520)
      if isFind == false then
        flag = false
      end
    end
    getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
    if getBlockid ~= 0 then
      flag = false
    end
    self:Log("destroyBlockDrop: ", tostring(getBlockid == 0))
  else
    self:Log("createBlock: false or destroyBlockDrop: false")
    flag = false
  end
  self:SetIsSuccessEx(flag)
end

function BlockNormalAcion:SetBlockSettingAttStatus()
  local pos = self.CommTools:GetPlayPos()
  pos.z = pos.z + 5
  local isCreate = GameVM.Trigger.Block:createBlock(pos, 200)
  local getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
  local flag = true
  if getBlockid ~= 0 and isCreate then
    GameVM.Trigger.Block:setBlockSettingAttStatus(200, BLOCKATTR.ENABLE_DESTROYED, false)
    local isDestroy = GameVM.Trigger.Block:destroyBlock(pos)
    local res, state = GameVM.Block:getBlockSettingAttState(200, BLOCKATTR.ENABLE_DESTROYED)
    if res == ErrorCode.OK and state == false then
    else
      self:Log("GameVM.Block:getBlockSettingAttState: false ")
      flag = false
    end
    getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
    if getBlockid == 0 then
      self:Log("BlockState: false   BLOCKATTR.ENABLE_DESTROYED")
      flag = false
    else
      GameVM.Trigger.Block:setBlockSettingAttStatus(200, BLOCKATTR.ENABLE_DESTROYED, true)
      isDestroy = GameVM.Trigger.Block:destroyBlock(pos)
      getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
      if not isDestroy or getBlockid ~= 0 then
        flag = false
      end
    end
    self:Log("BlockState: ", tostring(flag))
  else
    self:Log("createBlock: false or BlockState: false")
    flag = false
  end
  self:SetIsSuccessEx(flag)
end

function BlockNormalAcion:SetBlockSwitchStatus()
  local pos = self.CommTools:GetPlayPos()
  pos.x = math.floor(pos.x)
  pos.y = math.floor(pos.y)
  pos.z = math.floor(pos.z)
  local isCreate = GameVM.Trigger.Block:createBlock(pos, 724, FACE_DIRECTION.DIR_NEG_Y)
  local getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
  local flag = true
  if isCreate and getBlockid == 724 then
    GameVM.Trigger.Block:setBlockSwitchStatus(pos, true)
    local isOK, state = GameVM.Block:getBlockSwitchStatus(pos)
    GameVM.Trigger.Block:setBlockSwitchStatus(pos, false)
    local isOK2, state2 = GameVM.Block:getBlockSwitchStatus(pos)
    flag = isOK == ErrorCode.OK and isOK2 == ErrorCode.OK and state and not state2
    self:Log("SetBlockSwitchStatus:", tostring(flag))
    GameVM.Trigger.Block:destroyBlock(pos)
  else
    self:Log("createBlock: false or SetBlockSwitchStatus: false")
    flag = false
  end
  self:SetIsSuccessEx(flag)
end

function BlockNormalAcion:SetBlockAllOther()
  local posplayer = self.CommTools:GetPlayPos()
  local pos = {
    x = posplayer.x,
    y = posplayer.y,
    z = posplayer.z
  }
  pos.x = math.floor(pos.x)
  pos.y = math.floor(pos.y)
  pos.z = math.floor(pos.z + 10)
  local posDian = {
    x = pos.x + 1,
    y = pos.y,
    z = pos.z
  }
  local pos2 = {
    x = pos.x + 30,
    y = pos.y,
    z = pos.z
  }
  GameVM.Trigger.Block:createBlock(pos, 707)
  GameVM.Trigger.Block:createBlock(posDian, 415)
  GameVM.Trigger.Block:createBlock(pos2, 707)
  local ret, blockdata = GameVM.Block:getBlockData(pos.x, pos.y, pos.z)
  local ret1, isactive = GameVM.Block:getBlockPowerStatus(pos)
  local ret11, isactive2 = GameVM.Block:getBlockPowerStatus(pos2)
  self:Log("getBlockPowerStatus: ", isactive and not isactive2)
  self:SetIsSuccessEx(isactive and not isactive2)
  local ret2 = GameVM.Block:setBlockAllForUpdate(pos2.x, pos2.y, pos2.z, 707)
  local ret3 = GameVM.Block:setBlockAllForNotify(pos2.x, pos2.y, pos2.z, 707)
  local ret4 = GameVM.Block:setBlockAll(pos2.x, pos2.y, pos2.z, 707, blockdata)
  self:Log("setBlockAllForUpdate: ", ret2 == ErrorCode.OK)
  self:SetIsSuccessEx(ret4 == ErrorCode.OK)
  self:Log("setBlockAllForNotify: ", ret3 == ErrorCode.OK)
  self:SetIsSuccessEx(ret4 == ErrorCode.OK)
  self:Log("setBlockAll: ", ret4 == ErrorCode.OK)
  self:SetIsSuccessEx(ret4 == ErrorCode.OK)
  GameVM.Trigger.Block:destroyBlock(posDian)
  GameVM.Trigger.Block:destroyBlock(pos)
  GameVM.Trigger.Block:destroyBlock(pos2)
end
