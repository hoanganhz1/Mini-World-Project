local ContainerAction = ClassEx("ContainerAction", ClassList.TestCaseBase)

function ContainerAction:getHost()
  local playerid = GameVM.Trigger.Player:getHost()
  if not playerid or playerid == 0 then
    self:Log("ERROR ContainerAction GameVM.Trigger.Player:getHost Faile")
    self:SetIsSuccessEx(false)
  end
  self:SetIsSuccessEx(true)
  return playerid
end

function ContainerAction:getHostPosition()
  local playerid = self:getHost()
  local pos = GameVM.Trigger.Player:getPosition(self:getHost())
  return pos
end

function ContainerAction:addFurnace()
  local pos = self:getHostPosition()
  pos.x = pos.x + 3
  pos.y = pos.y + 3
  pos.z = pos.z + 3
  local ret = GameVM.WorldContainer:addFurnace(pos.x, pos.y, pos.z, 802)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:addFurnace 1 ")
  end
  local Blockid = GameVM.Trigger.Block:getBlockByPos(pos)
  if Blockid ~= 802 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:addFurnace 2 ")
  end
  local ret = GameVM.WorldContainer:checkFurnace(pos.x, pos.y, pos.z)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:checkFurnace 1 ")
  end
  local ret = GameVM.WorldContainer:removeFurnace(pos.x, pos.y, pos.z)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeFurnace 1 ")
  end
  local Blockid = GameVM.Trigger.Block:getBlockByPos(pos)
  if Blockid == 802 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeFurnace 2 ")
  end
end

function ContainerAction:addStorageBox()
  local pos = self:getHostPosition()
  pos.x = pos.x + 3
  pos.y = pos.y + 3
  pos.z = pos.z + 3
  local ret = GameVM.WorldContainer:addStorageBox(pos.x, pos.y, pos.z)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:addStorageBox 1 ")
  end
  local Blockid = GameVM.Trigger.Block:getBlockByPos(pos)
  if Blockid ~= BLOCK_CHEST then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:addStorageBox 2 ")
  end
  local ret = GameVM.WorldContainer:checkStorage(pos.x, pos.y, pos.z)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:checkStorage 1 ")
  end
  local ret = GameVM.WorldContainer:removeStorageBox(pos.x, pos.y, pos.z)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeStorageBox 1 ")
  end
  local Blockid = GameVM.Trigger.Block:getBlockByPos(pos)
  if Blockid == BLOCK_CHEST then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeStorageBox 2 ")
  end
end

function ContainerAction:Storageitem()
  local pos = self:getHostPosition()
  pos.x = pos.x + 3
  pos.y = pos.y + 3
  pos.z = pos.z + 3
  local ret = GameVM.WorldContainer:addStorageBox(pos.x, pos.y, pos.z, 1180)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:Storageitem 1 ")
  end
  local Blockid = GameVM.Trigger.Block:getBlockByPos(pos)
  if Blockid ~= 1180 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:Storageitem 2 ")
  end
  local ret = GameVM.WorldContainer:checkStorage(pos.x, pos.y, pos.z)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:Storageitem 3 ")
  end
  local ret = GameVM.WorldContainer:setStorageItem(pos.x, pos.y, pos.z, 0, 100, 10)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:setStorageItem 1 ")
  end
  local ret, itemid, num = GameVM.WorldContainer:getStorageItem(pos.x, pos.y, pos.z, 0)
  if ret == ErrorCode.FAILED or itemid ~= 100 or num ~= 10 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:getStorageItem 1 ")
  end
  local ret = GameVM.WorldContainer:addStorageItem(pos.x, pos.y, pos.z, 230, 10)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:addStorageItem 1 ")
  end
  local ret, itemid, num = GameVM.WorldContainer:getStorageItem(pos.x, pos.y, pos.z, 1)
  if ret == ErrorCode.FAILED or itemid ~= 230 or num ~= 10 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:getStorageItem 2 ")
  end
  local ret, itemid, num = GameVM.WorldContainer:clearStorageBox(pos.x, pos.y, pos.z)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:getStorageItem 2 ")
  end
  local ret, itemid, num = GameVM.WorldContainer:getStorageItem(pos.x, pos.y, pos.z, 1)
  if ret == ErrorCode.FAILED or itemid ~= 0 or num ~= 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:getStorageItem 2 ")
  end
end

function ContainerAction:removesStage()
  local pos = self:getHostPosition()
  pos.x = pos.x + 3
  pos.y = pos.y + 3
  pos.z = pos.z + 3
  GameVM.WorldContainer:clearStorageBox(pos.x, pos.y, pos.z)
  local ret = GameVM.WorldContainer:addStorageItem(pos.x, pos.y, pos.z, 230, 10)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removesStage 11 ")
  end
  local ret = GameVM.WorldContainer:removeStorageItemByID(pos.x, pos.y, pos.z, 230, 5)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeStorageItemByID 1 ")
  end
  local ret, itemid, num = GameVM.WorldContainer:getStorageItem(pos.x, pos.y, pos.z, 0)
  if ret == ErrorCode.FAILED or itemid ~= 230 or num ~= 5 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeStorageItemByID 2 ")
  end
  GameVM.WorldContainer:clearStorageBox(pos.x, pos.y, pos.z)
end

function ContainerAction:removeStorageItemByIndex()
  local pos = self:getHostPosition()
  pos.x = pos.x + 3
  pos.y = pos.y + 3
  pos.z = pos.z + 3
  GameVM.WorldContainer:clearStorageBox(pos.x, pos.y, pos.z)
  local ret = GameVM.WorldContainer:setStorageItem(pos.x, pos.y, pos.z, 10, 100, 10)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:setStorageItem 1 ")
  end
  local ret = GameVM.WorldContainer:removeStorageItemByIndex(pos.x, pos.y, pos.z, 10, 5)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeStorageItemByIndex 1 ")
  end
  local ret, itemid, num = GameVM.WorldContainer:getStorageItem(pos.x, pos.y, pos.z, 10)
  if ret == ErrorCode.FAILED or itemid ~= 100 or num ~= 5 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeStorageItemByIndex 2 ")
  end
  GameVM.WorldContainer:clearStorageBox(pos.x, pos.y, pos.z)
end

function ContainerAction:addItemToContainer()
  local pos = self:getHostPosition()
  pos.x = pos.x + 3
  pos.y = pos.y + 3
  pos.z = pos.z + 3
  GameVM.WorldContainer:clearStorageBox(pos.x, pos.y, pos.z)
  local ret = GameVM.WorldContainer:addItemToContainer(pos.x, pos.y, pos.z, 12201, 60)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:setStorageItem 1 ")
  end
  local ret = GameVM.WorldContainer:removeContainerItemByID(pos.x, pos.y, pos.z, 12201)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeStorageItemByIndex 1 ")
  end
  local ret, itemid, num = GameVM.WorldContainer:getStorageItem(pos.x, pos.y, pos.z, 0)
  if ret == ErrorCode.FAILED or itemid ~= 0 or num ~= 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeContainerItemByID 2 ")
  end
  GameVM.WorldContainer:clearStorageBox(pos.x, pos.y, pos.z)
end

function ContainerAction:clearContainer()
  local pos = self:getHostPosition()
  pos.x = pos.x + 3
  pos.y = pos.y + 3
  pos.z = pos.z + 3
  GameVM.WorldContainer:clearStorageBox(pos.x, pos.y, pos.z)
  local ret = GameVM.WorldContainer:addItemToContainer(pos.x, pos.y, pos.z, 12201, 60)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:setStorageItem 1 ")
  end
  local ret = GameVM.WorldContainer:clearContainer(pos.x, pos.y, pos.z)
  if ret == ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeStorageItemByIndex 1 ")
  end
  local ret, itemid, num = GameVM.WorldContainer:getStorageItem(pos.x, pos.y, pos.z, 0)
  if ret == ErrorCode.FAILED or itemid ~= 0 or num ~= 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR ContainerAction:removeContainerItemByID 2 ")
  end
end

function ContainerAction:OnStart()
  self:addFurnace()
  self:addStorageBox()
  self:Storageitem()
  self:removesStage()
  self:removeStorageItemByIndex()
  self:addItemToContainer()
  self:clearContainer()
end
