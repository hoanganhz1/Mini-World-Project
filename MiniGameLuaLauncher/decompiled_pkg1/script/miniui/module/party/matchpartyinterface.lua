local MatchPartyInterface = ClassEx("MatchPartyInterface")
local instance

function MatchPartyInterface:GetInst()
  if instance == nil then
    instance = ClassList.MatchPartyInterface:instance()
    instance:AfterInit()
  end
  return instance
end

function MatchPartyInterface:AfterInit()
  self.checkMapIndex = getkv("quickmatch") or {
    0,
    0,
    0,
    0
  }
end

function MatchPartyInterface:GetMatchMapIds()
  local mapIds = {}
  if not ns_version.match_party then
    return {}
  end
  for i, v in ipairs(ns_version.match_party) do
    table.insert(mapIds, tonumber(v.mapId))
  end
  return mapIds
end

function MatchPartyInterface:StartMatch(mapIndex)
  local mapId = self:GetMatchMapIds()[mapIndex[math.random(#mapIndex)]]
  local standby = {}
  for i, v in ipairs(mapIndex) do
    standby["standby" .. i] = self:GetMatchMapIds()[v]
  end
  standReportEvent("9809", "QUICK_MATCH", "SelectMap", "click", standby)
  self.curMapId = mapId
  threadpool:work(function()
    for i = 1, 3 do
      local ok, tips = GetInst("RoomService"):ReqForceJoinQuickupCSRoomByMap(mapId, nil, nil, nil, 4)
      if ok then
        GetInst("MiniUIManager"):CloseUI("main_speed_datingAutoGen", true)
        GetInst("MiniUIManager"):CloseUI("main_hallAutoGen", true)
        standReportEvent("9809", "QUICK_MATCH", "SelectMap", "click", {
          standby1 = self.curMapId,
          standby2 = 1
        })
        return
      else
        ShowGameTips(tips)
        standReportEvent("9809", "QUICK_MATCH", "SelectMap", "click", {
          standby1 = self.curMapId,
          standby2 = 2
        })
      end
    end
  end)
end

function MatchPartyInterface:IsInPartyMap(mapId)
  for i, v in ipairs(self:GetMatchMapIds()) do
    if mapId == v then
      return true
    end
  end
  return false
end

function MatchPartyInterface:ReMatch()
  threadpool:work(function()
    for i = 1, 3 do
      local ok = GetInst("RoomService"):ReqForceJoinQuickupCSRoomByMap(self.curMapId, {
        forceQuickUpCSRoom = true,
        last_room_id = GetCurrentCSRoomId()
      }, _, _, 4)
      if ok then
        return
      end
    end
    ShowGameTips(GetS(102619))
  end)
end

function MatchPartyInterface:ShowReMatchBtn()
  if self:IsInPartyMap(WorldMgr:getFromWorldID()) then
    getglobal("RoomMatchBtn"):Hide()
    threadpool:work(function()
      local cnt = 1
      while true do
        if not ClientCurGame or not ClientCurGame:isInGame() then
          return
        end
        threadpool:wait(1)
        cnt = cnt + 1
        if 30 <= cnt then
          break
        end
      end
      getglobal("RoomMatchBtn"):Show()
    end)
    self:ReplaceSkyTex()
  end
end

function MatchPartyInterface:ReplaceSkyTex()
  if not (WorldMgr and WorldMgr:getWorld(0) and WorldMgr:getWorld(0):getRenderer()) or not WorldMgr:getWorld(0):getRenderer():getSky() then
    return
  end
  for i, v in ipairs(ns_version.match_party) do
    if tonumber(v.mapId) == WorldMgr:getFromWorldID() and v.skytex then
      WorldMgr:getWorld(0):getRenderer():setSkyTex("sky/" .. v.skytex)
      return
    end
  end
end

function MatchPartyInterface:OpenReMatchUI(mapIds)
  mapIds = mapIds or self:GetMatchMapIds()
  ShowLoadLoopFrame(true, "MatchPartyInterface:QueryPlayerCnt")
  threadpool:work(function()
    local retTab = GetInst("RoomService"):ReqQuickUpMapPlayerCount(mapIds)
    local cnt = 0
    for i, v in ipairs(mapIds) do
      local mapCnt = retTab[tostring(v)] or 0
      cnt = cnt + mapCnt
    end
    ShowLoadLoopFrame(false)
    standReportEvent("1003", "QUICK_REPLACE_ROOM", "", "view")
    MessageBoxFrame2:Open(7, GetS(102623), GetS(102620) .. cnt, function(btn)
      if btn == "right" then
        GetInst("MatchPartyInterface"):ReMatch()
        standReportEvent("1003", "QUICK_REPLACE_ROOM", "Comfirm", "view")
      else
        standReportEvent("1003", "QUICK_REPLACE_ROOM", "Cancel", "view")
      end
    end)
  end)
end

function MatchPartyInterface:OpenMatchUI()
  ShowLoadLoopFrame(true, "MatchPartyInterface:QueryPlayerCnt")
  threadpool:work(function()
    local retTab = GetInst("RoomService"):ReqQuickUpMapPlayerCount(self:GetMatchMapIds())
    local cnt = 0
    for i, v in ipairs(self:GetMatchMapIds()) do
      local mapCnt = retTab[v] or 0
      cnt = cnt + mapCnt
    end
    ShowLoadLoopFrame(false)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/activity_speed_dating"
    })
    GetInst("MiniUIManager"):OpenUI("main_speed_dating", "miniui/miniworld/activity_speed_dating", "main_speed_datingAutoGen")
  end)
end
