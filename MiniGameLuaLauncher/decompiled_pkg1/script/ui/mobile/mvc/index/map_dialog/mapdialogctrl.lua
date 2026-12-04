local MapDialogCtrl = Class("MapDialogCtrl", ClassList.UIBaseCtrl)
local cId = "10001"

function MapDialogCtrl:Create(param)
  return ClassList.MapDialogCtrl.new(param)
end

function MapDialogCtrl:Init(param)
  print(" MapDialogCtrl:Init")
end

function MapDialogCtrl:Start()
  print("MapDialogCtrl:Start")
end

function MapDialogCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if param == nil then
    self:OnBackgroundClick()
  end
  local map = param.map
  self.view:ShowData(map)
  local eventTb = {}
  eventTb.cid = map.WID or map.wid
  eventTb.standby3 = map.Mode_ID
  local categoryId = param.categoryId
  if not categoryId then
    if param.IsShownMore then
      categoryId = "CONTENT_PAGE_1_MORE"
    else
      categoryId = "CONTENT_PAGE_1"
    end
  end
  standReportEvent(cId, categoryId, "Map_card", "view", eventTb)
  standReportEvent(cId, categoryId, "Map_card_detail", "view", eventTb)
  standReportEvent(cId, categoryId, "Map_card_start", "view", eventTb)
end

function MapDialogCtrl:Reset()
end

function MapDialogCtrl:OnBackgroundClick()
  GetInst("UIManager"):Close("MapDialog")
end

function MapDialogCtrl:OnClickDetail()
  print("MapDialogCtrl:OnClickDetail()")
  CloseDeveloperDialog()
  local param = self.model:GetIncomingParam()
  if param == nil then
    self:OnBackgroundClick()
  end
  local map = param.map
  local eventTb = {}
  eventTb.cid = map.WID or map.wid
  if param.mode then
    eventTb.standby3 = map.Mode_ID or param.mode.ID
  end
  eventTb.standby2 = map.type
  local categoryId = ""
  if param.IsShownMore then
    categoryId = "CONTENT_PAGE_1_MORE"
  else
    categoryId = "CONTENT_PAGE_1"
  end
  standReportDetailMapParam.cid = map.WID or map.wid
  standReportGameOpenMapParam.cid = map.WID or map.wid
  standReportGameOpenMapParam.standby1 = self:GetReportParam(map)
  standReportHomePageEnterGameParam = true
  standReportEvent(cId, categoryId, "Map_card_detail", "click", eventTb)
  local info = param.map.info
  ShowMiniWorksMapDetail(info)
  self:OnBackgroundClick()
end

function MapDialogCtrl:OnClickPlay()
  local param = self.model:GetIncomingParam()
  if param == nil then
    self:OnBackgroundClick()
  end
  local map = param.map
  local eventTb = {}
  eventTb.cid = map.WID or map.wid
  if param.mode then
    eventTb.standby3 = map.Mode_ID or param.mode.ID
  end
  local categoryId = param.categoryId
  if not categoryId then
    if param.IsShownMore then
      categoryId = "CONTENT_PAGE_1_MORE"
    else
      categoryId = "CONTENT_PAGE_1"
    end
    standReportGameEnterCategoryId = categoryId
    standReportGameOpenMapParam.standby1 = self:GetReportParam(map)
    standReportGameOpenMapParam.standby3 = map.Mode_ID or param.mode.ID
    local roomDesc = AccountManager:getCurHostRoom()
  else
    standReportGameEnterCategoryId = "CONTENT_PAGE_DEVELOPER"
    standReportGameOpenMapParam.standby3 = param.uin
  end
  standReportDetailMapParam.cid = map.WID or map.wid
  standReportGameOpenMapParam.cid = map.WID or map.wid
  standReportGameEnterEventId = "Map_card_start"
  standReportHomePageEnterGameParam = true
  standReportEvent(cId, categoryId, "Map_card_start", "click", eventTb)
  local canPlay = CheckMapVersionIsValid(map.info)
  if canPlay == false then
    ShowLoadLoopFrame(false)
    return false
  end
  if setReportParamsCache then
    print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[MapDialogCtrl:OnClickDetail]", IsEnterFromCloudServer() and "\232\181\176\228\186\145\230\156\141\230\181\129\231\168\139" or "\232\181\176\233\157\158\228\186\145\230\156\141\230\181\129\231\168\139")
    setReportParamsCache("10001", "CONTENT_PAGE_1", "Map_card_start", g_stat_game_src.multi_join_from_lobby_new, {
      worldtype = map.info.worldtype,
      gameLabel = map.info.label,
      open = map.info.open,
      owneruin = map.info.author_uin,
      worldid = map.info.owid,
      cid = map.info.owid
    })
  end
  if IsEnterFromCloudServer() then
    SetMiniWorksOneKeyEnterRoomState(3)
    if AccountManager:loginRoomServer() then
    end
    CloudRoomEntranceCtrl.ReqCloudServerGetRoom(AccountManager:getUin(), map.WID or map.wid, map.info)
  else
    ShowLoadLoopFrame(true, "MapDialog")
    JumpArchiveMap(map.info)
  end
  self:OnBackgroundClick()
end

function MapDialogCtrl:GetReportParam(mapInfo)
  if not mapInfo then
    return ""
  end
  local worldDesc = AccountManager:findWorldDesc(mapInfo.WID or mapInfo.wid)
  local mapType = mapInfo.author_uin == AccountManager:getUin() and 1 or 2
  local gameMode = 1
  local gameLabel = worldDesc and worldDesc.gameLabel or 0
  if gameLabel == 0 then
    gameLabel = GetLabel2Owtype(worldDesc and worldDesc.worldtype or 0)
  end
  if gameLabel == 2 then
    gameMode = 1
  elseif gameLabel == 3 then
    gameMode = 2
  else
    gameMode = 3
  end
  local gameType = 2
  if mapInfo.type == 99 then
    if AccountManager:getMultiPlayer() == 0 then
      gameType = 1
    elseif IsArchiveMapCollaborationMode() then
      gameType = 3
    else
      gameType = 2
    end
  elseif IsArchiveMapCollaborationMode() then
    gameType = 3
  else
    gameType = 2
  end
  return tostring(mapType .. gameType .. gameMode)
end

function MapDialogCtrl:GetReportParam2()
  local roomDesc = AccountManager:getCurHostRoom()
  local cid = "0"
  local stanby1_1, stanby1_2 = "", ""
  if roomDesc then
    if roomDesc.fromowid and roomDesc.fromowid > 0 then
      cid = tostring(roomDesc.fromowid)
    elseif roomDesc.owid and 0 < roomDesc.owid then
      cid = tostring(roomDesc.owid)
    elseif roomDesc.wid and 0 < roomDesc.wid then
      cid = tostring(roomDesc.wid)
    elseif roomDesc.map_type then
      cid = roomDesc.map_type
    end
    if roomDesc.connect_mode then
      stanby1_1 = roomDesc.connect_mode + 1
    end
    if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
      stanby1_2 = 4
    elseif roomDesc.extraData then
      local t_extra = JSON:decode(roomDesc.extraData)
      if t_extra and t_extra.platform then
        if t_extra.platform == 1 then
          stanby1_2 = 3
        else
          stanby1_2 = 2
        end
      end
    end
  end
  print("standby1====", stanby1_1 .. stanby1_2)
  return stanby1_1 .. stanby1_2
end
