local CommTools = Class("CommTools")

function CommTools:Init()
end

function CommTools:GetPlayPos()
  local pos = class.TriggerPlayerVar.new(GameVM.Trigger.Player:getHost()).Position
  return pos
end

function CommTools:GetHostUin()
  return GameVM.Trigger.Player:getHost()
end

function CommTools:GetPlayer(objid)
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(objid)
  elseif CurWorld then
    player = CurWorld:getActorMgr():findPlayerByUin(objid)
  end
  return player
end

function CommTools:FindNearItem(pos, r, objType)
  if objType == nil then
    objType = OBJ_TYPE.OBJTYPE_DROPITEM
  end
  local posbeg = {
    x = pos.x - r,
    y = pos.y - r,
    z = pos.z - r
  }
  local posend = {
    x = pos.x + r,
    y = pos.y + r,
    z = pos.z + r
  }
  return GameVM.Area:getAllObjsInAreaRange(posbeg, posend, objType)
end

function CommTools:FindNearIsHasItem(pos, r, itemId, objType)
  local code, items = self:FindNearItem(pos, r, objType)
  if code == ErrorCode.OK and items then
    for index, value in ipairs(items) do
      if value == itemId then
        return true
      end
    end
  end
  return false
end

function CommTools:FindNearIsHasItemType(pos, r, itemType, objType)
  local code, items = self:FindNearItem(pos, r, objType)
  if code == ErrorCode.OK and items then
    for index, value in ipairs(items) do
      local ret, itemid = GameVM.Item:getItemId(value)
      if ret == ErrorCode.OK and itemid == itemType then
        return true, value
      end
    end
  end
  return false
end

function CommTools:GetStorageIshasItem(itemId, x, y, z)
  if CurWorld and CurWorld.getContainerMgr ~= nil then
    local containerMgr = CurWorld:getContainerMgr()
    local storage = containerMgr:getStorageBox(x, y, z)
    if storage ~= nil then
      local count = storage:getGridCount()
      for i = 0, count - 1 do
        local grid = storage:index2Grid(STORAGE_START_INDEX + i)
        if grid and itemId == grid:getItemID() then
          return true
        end
      end
    end
  end
  return false
end
