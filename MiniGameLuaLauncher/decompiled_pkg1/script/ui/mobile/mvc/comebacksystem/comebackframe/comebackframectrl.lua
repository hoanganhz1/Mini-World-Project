local ComeBackFrameCtrl = Class("ComeBackFrameCtrl", ClassList.UIBaseCtrl)

function ComeBackFrameCtrl:Create(param)
  return ClassList.ComeBackFrameCtrl.new(param)
end

function ComeBackFrameCtrl:Init(param)
  self.enableEscapeClose = true
end

function ComeBackFrameCtrl:ComeBackFrame_OnShow()
  self.hasReqRoomList = false
  statisticsGameEventNew(1030, get_game_lang())
  standReportEvent("9914", "OLDRETURN_POPUP", "-", "view")
end

function ComeBackFrameCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ComeBackFrameCtrl:EnterRoomBtn_OnClick()
  statisticsGameEventNew(1308, get_game_lang())
  standReportEvent("9914", "OLDRETURN_POPUP", "GoButton", "click")
  MiniLobbyFrameCenterMultiplayer_OnClick()
  threadpool:work(function()
    threadpool:wait(1.5)
    local mapInfo = AllRoomManager:GetMapTypeRoomCache("RoomFrame"):GetCache()
    local len = #mapInfo
    if 0 < len then
      math.randomseed(tostring(os.time()):reverse():sub(1, 7))
      local index = math.random(len)
      RoomFrameEnterRoomBtn_OnClick(index)
      self:CloseBtn_OnClick()
    else
      ShowGameTips(GetS(35888))
    end
  end)
end

function ComeBackFrameCtrl:EnterRoomSuccess(result, cid)
  statisticsGameEventNew(1031, get_game_lang(), cid, result)
  self.view:GetEnterRoomBtn():Enable()
  self:CloseBtn_OnClick()
end

function ComeBackFrameCtrl:EnterRoomFail(result, cid)
  statisticsGameEventNew(1031, get_game_lang(), cid, result)
  self.model:SetRequestStatus(false)
  self.view:GetEnterRoomBtn():Enable()
  ShowGameTips(GetS(35888))
end

function ComeBackFrameCtrl:EnterRoomHandle()
  local curVersion = GetClientInfo():GetClientVersion()
  local RoomList = {}
  local count = 0
  for i = 1, #AllRoomManager.RoomsCache do
    local roomCache = AllRoomManager.RoomsCache[i]
    if roomCache then
      if roomCache.type == AllRoomManager.RoomType.Normal then
        local roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
        if roomDesc then
          local t_extra = JSON:decode(roomDesc.extraData)
          local isVer = true
          if t_extra then
            local myVer = math.floor(curVersion / 256)
            local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
            isVer = myVer == roomVer
          end
          if isVer and roomDesc.nplayers and roomDesc.maxplayers and isVer and roomDesc.nplayers < roomDesc.maxplayers then
            local str = roomCache.extraData
            if roomDesc.password == nil or roomDesc.password == "" then
              count = count + 1
              RoomList[count] = i
            elseif Room_Data.password_record[roomDesc.owneruin] then
              count = count + 1
              RoomList[count] = i
            end
          end
        end
      elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
        local roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
        if roomDesc then
          local isVer = true
          if roomDesc.ver then
            local myVer = math.floor(curVersion / 256)
            local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomDesc.ver) / 256)
            isVer = myVer == roomVer
          end
          if isVer and roomDesc.player_count and roomDesc.player_max and isVer and roomDesc.player_count < roomDesc.player_max then
            if roomDesc.password == nil or roomDesc.password == "" then
              count = count + 1
              RoomList[count] = i
            elseif Room_Data.password_record[roomDesc.owneruin] then
              count = count + 1
              RoomList[count] = i
            end
          end
        end
      end
    end
  end
  self.view:GetEnterRoomBtn():Enable()
  self.model:SetRequestStatus(true)
  self.model:SetRequestRoomList(RoomList)
end
