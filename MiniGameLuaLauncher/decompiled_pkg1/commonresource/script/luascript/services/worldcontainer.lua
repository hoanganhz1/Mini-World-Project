if not class then
  return
end
return class.define("WorldContainer", {
  checkFurnaceID = function(self, itemid)
    if itemid ~= 802 and itemid ~= 798 and itemid ~= 799 then
      return ErrorCode.FAILED
    end
    return ErrorCode.OK
  end,
  checkStorageBoxID = function(self, itemid)
    if itemid ~= 801 and itemid ~= 1180 and itemid ~= 1181 then
      return ErrorCode.FAILED
    end
    return ErrorCode.OK
  end,
  addFurnace = function(self, x, y, z, blockid)
    if CurWorld then
      if isTypeError("number", x, y, z) then
        return ErrorCode.FAILED
      end
      blockid = blockid == nil and 802 or blockid
      if self:checkFurnaceID(blockid) == ErrorCode.FAILED then
        return ErrorCode.FAILED
      end
      CurWorld:setBlockEx(blockid, x, y, z, 3)
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local object = containerMgr:addFurnace(x, y, z)
        if object then
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  removeFurnace = function(self, x, y, z)
    if CurWorld then
      if isTypeError("number", x, y, z) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        containerMgr:removeFurnace(x, y, z)
        CurWorld:destroyBlock(x, y, z, false)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  checkFurnace = function(self, x, y, z)
    if CurWorld then
      if isTypeError("number", x, y, z) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local object = containerMgr:getFurnace(x, y, z)
        if object then
          local blockid = CurWorld:getBlockID(x, y, z)
          return ErrorCode.OK, blockid
        end
      end
    end
    return ErrorCode.FAILED
  end,
  getFurnaceHeatPercent = function(self, x, y, z, lev)
    if CurWorld then
      if isTypeError("number", x, y, z, lev) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local object = containerMgr:getFurnace(x, y, z)
        if object and object.getHeatPercent ~= nil then
          local val = object:getHeatPercent(lev)
          return ErrorCode.OK, val
        end
      end
    end
    return ErrorCode.FAILED, 0
  end,
  getFurnaceMeltPercent = function(self, x, y, z)
    if CurWorld then
      if isTypeError("number", x, y, z) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local object = containerMgr:getFurnace(x, y, z)
        if object and object.getMeltTicksPercent ~= nil then
          local val = object:getMeltTicksPercent()
          return ErrorCode.OK, val
        end
      end
    end
    return ErrorCode.FAILED, 0
  end,
  addStorageBox = function(self, x, y, z, blockid)
    if CurWorld then
      if isTypeError("number", x, y, z) then
        return ErrorCode.FAILED
      end
      blockid = blockid == nil and BLOCK_CHEST or blockid
      if self:checkStorageBoxID(blockid) == ErrorCode.FAILED then
        return ErrorCode.FAILED
      end
      CurWorld:setBlockEx(blockid, x, y, z, 3)
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local object = containerMgr:addStorageBox(x, y, z)
        if object then
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  removeStorageBox = function(self, x, y, z)
    if CurWorld then
      if isTypeError("number", x, y, z) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        containerMgr:removeStorageBox(x, y, z)
        CurWorld:destroyBlock(x, y, z, false)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  checkStorage = function(self, x, y, z)
    if CurWorld then
      if isTypeError("number", x, y, z) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local object = containerMgr:getStorageBox(x, y, z)
        if object then
          local blockid = CurWorld:getBlockID(x, y, z)
          return ErrorCode.OK, blockid
        end
      end
    end
    return ErrorCode.FAILED
  end,
  checkStorageEmptyGrid = function(self, x, y, z, itemid)
    if CurWorld then
      if isTypeError("number", x, y, z, itemid) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local object = containerMgr:getStorageBox(x, y, z)
        if object and object.checkEmptyGrid ~= nil then
          local rt = object:checkEmptyGrid(itemid)
          if rt then
            return ErrorCode.OK
          end
        end
      end
    end
    return ErrorCode.FAILED
  end,
  setStorageItem = function(self, x, y, z, offset, itemid, num)
    if CurWorld then
      if isTypeError("number", x, y, z, offset, itemid, num) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local object = containerMgr:getStorageBox(x, y, z)
        if object and object.setItem ~= nil and offset < object:getGridCount() then
          object:setItem(offset, itemid, num)
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  getStorageItem = function(self, x, y, z, offset)
    offset = offset or 0
    if offset < 3000 then
      offset = offset + 3000
    end
    if CurWorld then
      if isTypeError("number", x, y, z, offset) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local storage = containerMgr:getStorageBox(x, y, z)
        if storage ~= nil and offset < storage:getGridCount() + 3000 then
          local grid = storage:index2Grid(offset)
          if grid then
            local itemId = grid:getItemID()
            local itemCnt = grid:getNum()
            return ErrorCode.OK, itemId, itemCnt
          end
        end
      end
    end
    return ErrorCode.FAILED
  end,
  addStorageItem = function(self, x, y, z, itemid, num)
    if CurWorld then
      if isTypeError("number", x, y, z, itemid, num) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local storage = containerMgr:getStorageBox(x, y, z)
        if storage ~= nil then
          local itemCnt = storage:addItemByCount(itemid, num)
          return ErrorCode.OK, itemCnt
        end
      end
    end
    return ErrorCode.FAILED
  end,
  removeStorageItemByID = function(self, x, y, z, itemid, num)
    num = num or 999999
    if CurWorld then
      if isTypeError("number", x, y, z, itemid, num) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local storage = containerMgr:getStorageBox(x, y, z)
        if storage ~= nil then
          storage:removeItemByCount(itemid, num)
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  removeStorageItemByIndex = function(self, x, y, z, offset, num)
    offset = offset or 0
    if offset < 3000 then
      offset = offset + 3000
    end
    num = num or 999
    if CurWorld then
      if isTypeError("number", x, y, z, offset, num) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local storage = containerMgr:getStorageBox(x, y, z)
        if storage ~= nil and offset < storage:getGridCount() + 3000 then
          storage:removeItemByIndex(offset, num)
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  clearStorageBox = function(self, x, y, z)
    if CurWorld then
      if isTypeError("number", x, y, z) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local storage = containerMgr:getStorageBox(x, y, z)
        if storage ~= nil then
          storage:clear()
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  addItemToContainer = function(self, x, y, z, itemid, num)
    if CurWorld then
      if isTypeError("number", x, y, z, itemid, num) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local container = containerMgr:getContainer(x, y, z)
        if container then
          local itemCnt = container:addItemByCount(itemid, num)
          if 0 < itemCnt then
            return ErrorCode.OK, itemCnt
          end
        end
      end
    end
    return ErrorCode.FAILED
  end,
  removeContainerItemByID = function(self, x, y, z, itemid, num)
    num = num or 999999
    if CurWorld then
      if isTypeError("number", x, y, z, itemid, num) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local container = containerMgr:getContainer(x, y, z)
        if container then
          container:removeItemByCount(itemid, num)
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  clearContainer = function(self, x, y, z)
    if CurWorld then
      if isTypeError("number", x, y, z) then
        return ErrorCode.FAILED
      end
      if CurWorld.getContainerMgr ~= nil then
        local containerMgr = CurWorld:getContainerMgr()
        local container = containerMgr:getContainer(x, y, z)
        if container then
          container:clear()
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
