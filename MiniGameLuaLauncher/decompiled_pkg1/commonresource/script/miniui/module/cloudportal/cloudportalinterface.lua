local CloudPortalInterface = Class("CloudPortalInterface")
local instance

function CloudPortalInterface:GetInst()
  if instance == nil then
    instance = ClassList.CloudPortalInterface.instance()
  end
  return instance
end

function CloudPortalInterface:Init()
  self:ResetData()
end

function CloudPortalInterface:ResetData()
  self.mapInfo = {mapId = 0}
  self.blockPos = {
    x = 0,
    y = 0,
    z = 0
  }
  self.isShowPanel = false
  self.transferInfo = {}
  self.transfermembers = {}
end

function CloudPortalInterface:OnEnterGame()
  self:ResetData()
  self.tempMemberList = nil
end

function CloudPortalInterface:GetInfoMsg(retInfo)
  local result
  local retmsg = retInfo and retInfo.msg
  if retInfo ~= nil then
    local retmsg = retInfo.msg or ""
    if string.find(retmsg, "forbid create") then
      result = GetS(111715)
    elseif string.find(retmsg, "wid wrong") then
      result = GetS(111716)
    elseif string.find(retmsg, "timeout") then
      result = retmsg
    end
  end
  return result
end

function CloudPortalInterface:PreTransfer(callback)
  local mapId = self.mapInfo.mapId
  if mapId and tonumber(mapId) > 0 then
    threadpool:work(function()
      local members = self:GetTranferMembers()
      local ret, pos_x, pos_y, pos_z = self:GetTransferPos()
      local targetPos = ret and {
        x = pos_x,
        y = pos_y,
        z = pos_z
      } or {}
      ShowLoadLoopFrame2(true, "CloudPortalInterface:PreTransfer", 15)
      ReqMultiMapTeleport(mapId, members, targetPos, function(retcode, info)
        if retcode ~= 0 then
          if callback then
            callback(false)
          end
          local msg = self:GetInfoMsg(info)
          ShowGameTips(msg or GetS(35888))
        end
        ShowLoadLoopFrame2(false, "CloudPortalInterface:PreTransfer")
      end)
    end)
  else
    if callback then
      callback(false)
    end
    ShowGameTips(GetS(111714, mapId or ""))
    return false
  end
  return true
end

function CloudPortalInterface:AddTranferMember(uin)
  local curSize = #self.transfermembers
  for idx = 1, curSize do
    if uin == self.transfermembers[idx] then
      return
    end
  end
  self.transfermembers[curSize + 1] = uin
end

function CloudPortalInterface:GetTranferMembers()
  self:AddTranferMember(AccountManager:getUin())
  return deep_copy_table(self.transfermembers)
end

function CloudPortalInterface:GetAllPlayers()
  local size = ClientCurGame:requireArrayOfPlayers(-1, -1)
  local num = 0
  local array = {}
  for i = 1, size do
    local player = ClientCurGame:getIthPlayerInArray(i - 1)
    if player then
      num = num + 1
      array[num] = player:getUin()
    end
  end
  return array
end

function CloudPortalInterface:StartTransfer(telContent)
  self.transferInfo = copy_table(telContent)
  self:SetShowPanel(false, 2)
  GetInst("MiniUIManager"):CloseUI("MemberListAutoGen")
  GetInst("MiniUIManager"):CloseUI("TransferBoxAutoGen")
  self.transfermembers = {}
  if telContent.mapinfo then
    local roomId = telContent.mapinfo.roomid
    if roomId and 0 < #roomId then
      EnterMainMenuInfo.OpenCloudRoomID = roomId
      EnterMainMenuInfo.EnterMainMenuBy = "TravelRoom"
      ShowLoadingFrame(GetS(4889), 5)
      GetClientGameManagerPtr():gotoGame("MainMenuStage")
      return true
    end
  end
  ShowGameTips(GetS(41308))
end

function CloudPortalInterface:ReqTransferNow(callback)
  local roomInfo = self.transferInfo.mapinfo
  if roomInfo then
    threadpool:work(function()
      local spData = {outtime = 15, forceQuickUpCSRoom = true}
      local result, tips = GetInst("RoomService"):inFunc_ReqStartJoinQuickupRent(roomInfo, spData, {standby3 = 1})
      if callback then
        callback(result, tips)
      end
    end)
  elseif callback then
    callback(false)
  end
end

function CloudPortalInterface:GetIsTransfer()
  return (self:GetTransferPos())
end

function CloudPortalInterface:GetTransferPos()
  local targetPos = self.mapInfo.mapPos
  if not targetPos or not next(targetPos) then
    return false
  end
  local pos_x = targetPos[1] or 0
  local pos_y = targetPos[2] or 7
  local pos_z = targetPos[3] or 0
  return true, pos_x, pos_y, pos_z
end

function CloudPortalInterface:InitInfo(strInfo, blockPos)
  self:UpdateMapInfo(strInfo)
  self:UpdateBlockPos(blockPos)
end

function CloudPortalInterface:UpdateMapInfo(strInfo)
  self.mapInfo = {mapId = 0, mapName = nil}
  local mapInfo = self:ParseMapInfo(strInfo)
  if mapInfo then
    self.mapInfo = mapInfo
  end
end

function CloudPortalInterface:UpdateBlockPos(blockPos)
  self.blockPos = blockPos
end

function CloudPortalInterface:ParseMapInfo(strInfo)
  if type(strInfo) ~= "string" then
    return
  end
  local result = string.match(strInfo, "^{.+}$")
  if result then
    local ok, json = pcall(JSON.decode, JSON, strInfo)
    if ok then
      return json
    end
  else
    local pos = string.find(strInfo, "-")
    if not pos then
      return {mapId = strInfo, mapName = ""}
    else
      local mapId = string.sub(strInfo, 1, pos - 1)
      local mapName = string.sub(strInfo, pos + 1)
      return {mapId = mapId, mapName = mapName}
    end
  end
end

function CloudPortalInterface:GetMapInfo()
  return self.mapInfo or {}
end

function CloudPortalInterface:GetBlockPos()
  return self.blockPos
end

function CloudPortalInterface:IsShowPanel()
  return self.isShowPanel
end

function CloudPortalInterface:SetShowPanel(doshow, dtime)
  if self.delayFuncId then
    threadpool:kick(self.delayFuncId)
    self.delayFuncId = nil
  end
  if dtime then
    self.delayFuncId = threadpool:delay(dtime, function()
      self.isShowPanel = doshow
    end)
  else
    self.isShowPanel = doshow
  end
end

function CloudPortalInterface:UpdateEditInfo(mapId, mapName)
  local portalCtrl = GetInst("MiniUIManager"):GetCtrl("CloudPortal")
  if portalCtrl then
    portalCtrl:ShowCallBack(mapId, mapName)
  end
end

function CloudPortalInterface:GetMemberInfos()
  return self.tempMemberList
end

function CloudPortalInterface:SaveMemberInfos(memberList)
  self.tempMemberList = copy_table(memberList)
end

function GetIsShowEnterPanel()
  return GetInst("CloudPortalInterface"):IsShowPanel()
end

function OpenCloudPortal(x, y, z, strInfo)
  UIPackage:addPackage("miniui/miniworld/common")
  local pkgpath = "miniui/miniworld/cloudportal"
  GetInst("CloudPortalInterface"):InitInfo(strInfo, {
    x = x,
    y = y,
    z = z
  })
  GetInst("MiniUIManager"):OpenUI("CloudPortal", pkgpath, "CloudPortalAutoGen")
  return true
end

function OpenEnterComfirm(strInfo, hideinvite, btrigger)
  if GetInst("CloudPortalInterface"):IsShowPanel() then
    return
  end
  if GetInst("MessageBoxFrameMgr"):IsShown() then
    GetInst("CloudPortalInterface"):SetShowPanel(true)
    GetInst("CloudPortalInterface"):SetShowPanel(false, 2)
    return
  end
  if not ClientCurGame then
    return
  end
  if not ClientCurGame:isInGame() then
    return
  end
  GetInst("CloudPortalInterface"):InitInfo(strInfo)
  UIPackage:addPackage("miniui/miniworld/common")
  UIPackage:addPackage("miniui/miniworld/common_comp")
  local pkgpath = "miniui/miniworld/cloudportal"
  GetInst("MiniUIManager"):OpenUI("TransferBox", pkgpath, "TransferBoxAutoGen", {hideinvite = hideinvite, btrigger = btrigger})
end
