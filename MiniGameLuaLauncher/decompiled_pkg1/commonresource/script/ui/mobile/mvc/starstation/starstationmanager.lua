local StarStationManager = Class("StarStationManager")
local instance
local frameIndex = {
  [1] = "StarStationStarTravelFrame",
  [2] = "StarStationTransferFrame",
  [3] = "StarStationInfoFrame"
}

function StarStationManager:GetInst()
  if instance == nil then
    instance = ClassList.StarStationManager.instance()
  end
  return instance
end

function StarStationManager:Init()
  self.data = {}
  self.define = {}
  self.define.gDestStarStationID = -1
  self.define.gCabinPos = {
    x = 0,
    y = 0,
    z = 0
  }
  self.define.DestStarStationList = {}
end

function StarStationManager:getCabinPos()
  return self.define.gCabinPos
end

function StarStationManager:setDefine(key, value)
  self.define[key] = value
end

function StarStationManager:getDefine(key)
  return self.define[key]
end

function StarStationManager:checkCabinPos()
  if self.define.gCabinPos.x == 0 and self.define.gCabinPos.y == 0 and self.define.gCabinPos.z == 0 then
    return false
  end
  return true
end

function StarStationManager:setCabinPos(x, y, z)
  self.define.gCabinPos = {
    x = x,
    y = y,
    z = z
  }
end

function StarStationManager:openStarStationView(idx, param)
  if not idx or not frameIndex[idx] then
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common"
  })
  local frameName = frameIndex[idx]
  local args = table.clone(param) or {}
  if idx == 3 then
    args.disableOperateUI = true
  elseif idx == 2 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_ingame"
    })
  end
  args.fullScreen = {Type = "IgnoreEdge"}
  GetInst("MiniUIManager"):OpenUI(frameName, "miniui/miniworld/adventure", frameName .. "AutoGen", args)
end

function StarStationManager:closeStarStationView(idx)
  if not idx or not frameIndex[idx] then
    return
  end
  GetInst("MiniUIManager"):CloseUI(frameIndex[idx] .. "AutoGen")
end

function StarStationManager:GetDestStarStationTransferList(srcStarStationID, destMapID)
  local srcStarStationMapId = -1
  local srcStarStationDef
  if srcStarStationID then
    srcStarStationDef = StarStationTransferMgr:getStarStationDef(srcStarStationID)
    if srcStarStationDef then
      srcStarStationMapId = srcStarStationDef.mapID
    end
  end
  self.define.DestStarStationList = {}
  local num = StarStationTransferMgr:getStarStationDefNum()
  local j = 1
  for i = 1, num do
    local transferDef = StarStationTransferMgr:getStarStationDefByIndex(i - 1)
    if transferDef and transferDef.starStationID ~= srcStarStationID and (not destMapID or transferDef.mapID == destMapID) and transferDef.isActive then
      self.define.DestStarStationList[j] = {}
      self.define.DestStarStationList[j].starStationID = transferDef.starStationID
      self.define.DestStarStationList[j].starStationName = transferDef.starStationName
      self.define.DestStarStationList[j].consolePos = {}
      self.define.DestStarStationList[j].consolePos.x = transferDef.consolePosX
      self.define.DestStarStationList[j].consolePos.y = transferDef.consolePosY
      self.define.DestStarStationList[j].consolePos.z = transferDef.consolePosZ
      j = j + 1
    end
  end
  if #self.define.DestStarStationList == 0 and destMapID and srcStarStationMapId ~= destMapID then
    self.define.DestStarStationList[j] = {}
    self.define.DestStarStationList[j].starStationID = 0
    local strStarStationName = GetStarStationName(destMapID, srcStarStationID)
    self.define.DestStarStationList[j].starStationName = strStarStationName
  end
  return self.define.DestStarStationList
end
