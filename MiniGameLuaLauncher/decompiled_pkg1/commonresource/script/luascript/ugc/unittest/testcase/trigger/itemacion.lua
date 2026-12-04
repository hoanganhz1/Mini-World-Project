local ItemAcion = ClassEx("ItemAcion", ClassList.TestCaseBase)

function ItemAcion:OnStart()
  self:CreateItemToStorageBoxAndClear()
  self:DropItemRelated()
  self:Projectile()
  self:ProjectilePlayer()
  self:ProjectileDir()
  self:ItemCD()
end

function ItemAcion:CreateItemToStorageBoxAndClear()
  local pos = self.CommTools:GetPlayPos()
  pos.x = math.floor(pos.x)
  pos.y = math.floor(pos.y)
  pos.z = math.floor(pos.z + 5)
  local isCreate = GameVM.WorldContainer:addStorageBox(pos.x, pos.y, pos.z, 1180)
  local getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
  local flag = true
  if getBlockid ~= 0 and isCreate == ErrorCode.OK then
    GameVM.WorldContainer:addItemToContainer(pos.x, pos.y, pos.z, 11410, 3)
    local isHas = self.CommTools:GetStorageIshasItem(11410, pos.x, pos.y, pos.z)
    flag = flag and isHas
    self:Log("createItemToStorageBox:", isHas)
    GameVM.Trigger.Item:despawnItemFromStorageBox(pos, 3, 11410)
    isHas = self.CommTools:GetStorageIshasItem(11410, pos.x, pos.y, pos.z)
    flag = flag and not isHas
    self:Log("checkStorageEmptyGrid:", not isHas)
    GameVM.WorldContainer:addItemToContainer(pos.x, pos.y, pos.z, 11410, 3)
    GameVM.Trigger.Item:clearStorageBox(pos)
    isHas = self.CommTools:GetStorageIshasItem(11410, pos.x, pos.y, pos.z)
    flag = flag and not isHas
    self:Log("clearStorageBox:", not isHas)
    GameVM.Trigger.Block:destroyBlock(pos)
  else
    self:Log("\229\136\155\229\187\186\229\130\168\231\137\169\231\174\177\229\164\177\232\180\165: false")
    flag = false
  end
  self:SetIsSuccessEx(flag)
end

function ItemAcion:DropItemRelated()
  local testItemType = 11410
  local pos = self.CommTools:GetPlayPos()
  pos.x = math.floor(pos.x)
  pos.y = math.floor(pos.y)
  pos.z = math.floor(pos.z + 8)
  local objId = GameVM.Trigger.Item:createDropItem(pos, 2, testItemType)
  if objId ~= 0 then
    local isHas = self.CommTools:FindNearIsHasItemType(pos, 4, testItemType)
    if isHas then
      local gPos = GameVM.Trigger.Item:getPosition(objId)
      local flag = gPos and math.floor(gPos.x) == pos.x and math.floor(gPos.y) == pos.y and math.floor(gPos.z) == pos.z
      self:Log("getPosition: ", flag)
      self:SetIsSuccessEx(flag)
      local itemid = GameVM.Trigger.Item:getItemID(objId)
      flag = itemid == testItemType
      self:Log("getItemID: ", flag)
      self:SetIsSuccessEx(flag)
      local itemNum = GameVM.Trigger.Item:getItemNum(objId)
      flag = itemNum == 2
      self:Log("getItemNum: ", flag)
      self:SetIsSuccessEx(flag)
      local name = GameVM.Trigger.Item:getItemName(testItemType)
      flag = name == "\231\153\189\230\157\168\231\167\141\229\173\144"
      self:Log("getItemName: ", flag)
      self:SetIsSuccessEx(flag)
      GameVM.Trigger.Item:destroyDropItem(objId)
      local isHas = self.CommTools:FindNearIsHasItemType(pos, 4, testItemType)
      self:Log("destroyDropItem:", not isHas)
      self:SetIsSuccessEx(not isHas)
    end
    self:Log("createDropItem:", isHas)
    self:SetIsSuccessEx(isHas)
  else
    self:Log("createDropItem: false")
    self:SetIsSuccessEx(false)
  end
  self:SetIsSuccessEx(true)
end

function ItemAcion:Projectile()
  local pos = self.CommTools:GetPlayPos()
  local endPos = {
    x = 0,
    y = 0,
    z = 0
  }
  endPos.x = math.floor(pos.x)
  endPos.y = math.floor(pos.y)
  endPos.z = math.floor(pos.z + 8)
  GameVM.Trigger.Item:createProjectile(pos, 13425, endPos)
  threadpool:wait(4)
  local isHas, objId = self.CommTools:FindNearIsHasItemType(endPos, 50, 13425, OBJ_TYPE.OBJTYPE_MISSILE)
  self:Log("createProjectile:", isHas)
  self:SetIsSuccessEx(isHas)
  if objId then
    GameVM.Trigger.Item:destroyProjectile(objId)
    isHas = self.CommTools:FindNearIsHasItemType(endPos, 50, 13425)
    self:Log("destroyProjectile:", not isHas)
    self:SetIsSuccessEx(not isHas)
  end
end

function ItemAcion:ProjectilePlayer()
  local projectileId = GameVM.Trigger.Item:randomProjectileID()
  if projectileId == 0 then
    self:Log("randomProjectileID: false")
    self:SetIsSuccessEx(false)
  end
  local pos = self.CommTools:GetPlayPos()
  local endPos = {
    x = 0,
    y = 0,
    z = 0
  }
  endPos.x = math.floor(pos.x)
  endPos.y = math.floor(pos.y)
  endPos.z = math.floor(pos.z + 8)
  GameVM.Trigger.Item:createProjectileForPlayer(pos, GameVM.Trigger.Player:getHost(), 13425, endPos)
  threadpool:wait(4)
  local isHas, objId = self.CommTools:FindNearIsHasItemType(endPos, 50, 13425, OBJ_TYPE.OBJTYPE_MISSILE)
  self:Log("createProjectileForPlayer:", isHas)
  self:SetIsSuccessEx(isHas)
  if objId then
    GameVM.Trigger.Item:destroyProjectile(objId)
  end
end

function ItemAcion:ProjectileDir()
  local pos = self.CommTools:GetPlayPos()
  GameVM.Trigger.Item:createProjectileByObjDir(GameVM.Trigger.Player:getHost(), {
    x = 1,
    y = 0,
    z = 0
  }, 13425)
  threadpool:wait(4)
  local isHas, objId = self.CommTools:FindNearIsHasItemType(pos, 1000, 13425, OBJ_TYPE.OBJTYPE_MISSILE)
  self:Log("createProjectileByObjDir:", isHas)
  self:SetIsSuccessEx(isHas)
  if objId then
    GameVM.Trigger.Item:destroyProjectile(objId)
  end
end

function ItemAcion:ItemCD()
  local itemId = GameVM.Trigger.Item:randomItemID()
  if itemId == 0 then
    self:Log("randomItemID: false")
    self:SetIsSuccessEx(false)
  end
  itemId = 12601
  GameVM.Backpack:clearAllPack(self.CommTools:GetHostUin())
  local isOK, snum = GameVM.Backpack:addItem(self.CommTools:GetHostUin(), itemId, 1)
  GameVM.Trigger.Item:setCD(self.CommTools:GetHostUin(), 12601, 2)
  local player = self.CommTools:GetPlayer(self.CommTools:GetHostUin())
  if player then
    local cd = player:getSkillCD(itemId)
    if cd ~= 2 then
      self:Log("setCD:false")
      self:SetIsSuccessEx(false)
    end
  end
  GameVM.Trigger.Item:enterCD(self.CommTools:GetHostUin(), itemId)
  GameVM.Backpack:clearAllPack(self.CommTools:GetHostUin())
  self:Log("enterCD:", true)
end
