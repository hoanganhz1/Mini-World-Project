function AllRoomManager:UpdateRoomUI(index)
  local i = index
  
  local buttonname = "RoomRoomBox" .. "Btn" .. i
  local roomCache = AllRoomManager.RoomsCache[i]
  if HasUIFrame(buttonname) then
    local button = getglobal(buttonname)
    if roomCache and next(roomCache) ~= nil then
      button:Show()
      local roomDesc
      button:SetClientUserData(0, i)
      if roomCache.type == AllRoomManager.RoomType.Normal then
        roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
      elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
        roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
      end
      if roomDesc == nil then
        button:Hide()
      else
        local roomName = getglobal(buttonname .. "RoomName")
        local passWord = getglobal(buttonname .. "PassWord")
        local uin = getglobal(buttonname .. "Uin")
        local enterBtnNormal = getglobal(buttonname .. "EnterBtnNormal")
        local enterBtn = getglobal(buttonname .. "EnterBtn")
        local enterIcon = getglobal(buttonname .. "EnterBtnNumIcon")
        local playerNum = getglobal(buttonname .. "Num")
        local tag = getglobal(buttonname .. "Tag")
        local tagIcon = getglobal(buttonname .. "TagIcon")
        local version = getglobal(buttonname .. "Version")
        local netName = getglobal(buttonname .. "NetName")
        local collocBtn = getglobal(buttonname .. "Collect")
        local collectIcon = getglobal(buttonname .. "CollectIcon")
        local foreRoom = getglobal(buttonname .. "ForeEnter")
        local pic = getglobal(buttonname .. "Pic")
        local platformIcon = getglobal(buttonname .. "PlatformIcon")
        local gamestage = getglobal(buttonname .. "GameStage")
        local gamestagebkg = getglobal(buttonname .. "GameStageBkg")
        local netIcon = getglobal(buttonname .. "NetIcon")
        local maintenanceIcon = getglobal(buttonname .. "MaintenanceIcon")
        local nearbyBkg = getglobal(buttonname .. "NearByBkg")
        local nearbyFont = getglobal(buttonname .. "NearBy")
        local pcHint = getglobal(buttonname .. "PCHint")
        local violationBtn = getglobal(buttonname .. "ViolationBtn")
        local violationBtnTxt = getglobal(buttonname .. "ViolationBtnTxt")
        local mapViolationBtn = getglobal(buttonname .. "MapViolationBtn")
        if roomDesc.room_name then
          local tmpRoomName = GetCSRoomNameShow(roomDesc)
          local filteredRoomName = DefMgr:filterString(tmpRoomName)
          roomName:SetText(filteredRoomName)
        elseif roomDesc.roomname then
          local filteredRoomName = DefMgr:filterString(roomDesc.roomname)
          roomName:SetText(filteredRoomName)
        else
          roomName:SetText("")
        end
        if roomDesc.owneruin then
          uin:SetText(getShortUin(roomDesc.owneruin))
        elseif roomDesc._k_ then
          local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
          if ruin then
            uin:SetText(ruin .. "-" .. rid)
          else
            uin:SetText("")
          end
        end
        nearbyBkg:Hide()
        nearbyFont:SetText("")
        if roomDesc.isnearby and 0 < roomDesc.isnearby then
          nearbyBkg:Show()
          nearbyFont:SetText(GetS(9334))
        end
        if roomDesc.game_stage and roomDesc.game_stage == 1 then
          gamestage:Show()
          gamestagebkg:Show()
          gamestage:SetText(GetS(1343))
        else
          gamestage:Hide()
          gamestagebkg:Hide()
        end
        pcHint:Show()
        if roomDesc.isServer ~= nil and not roomDesc.isServer then
          platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
          platformIcon:SetTexUV("icon_pc")
          platformIcon:SetSize(21, 19)
          if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
            pcHint:SetText(GetS(6090))
          else
            pcHint:SetText("")
          end
        else
          platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
          platformIcon:SetTexUV("icon_cloud")
          platformIcon:SetSize(20, 16)
          pcHint:SetText(GetS(9502))
        end
        if roomDesc.nplayers and roomDesc.maxplayers then
          playerNum:SetText(roomDesc.nplayers .. "/" .. roomDesc.maxplayers)
        elseif roomDesc.player_max then
          local playercount = roomDesc.player_count or 0
          playerNum:SetText(playercount .. "/" .. roomDesc.player_max)
        else
          playerNum:SetText("")
        end
        local stat = 1
        if roomDesc.stat then
          stat = roomDesc.stat + 1
        end
        if roomDesc.op_stat then
          stat = 3
        end
        if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers >= roomDesc.maxplayers then
          enterBtnNormal:SetGray(true)
          enterBtn:Disable()
          enterIcon:SetGray(true)
        elseif roomDesc.stat and roomDesc.stat == 0 then
          stat = 1
          maintenanceIcon:Hide()
          enterBtn:Enable()
          enterBtnNormal:SetGray(true)
          enterIcon:SetGray(true)
        elseif roomDesc.maintain and roomDesc.maintain == 1 then
          maintenanceIcon:Show()
          enterBtn:Enable()
          enterBtnNormal:SetGray(true)
          enterIcon:SetGray(true)
        elseif roomDesc.stat and roomDesc.stat == 1 then
          maintenanceIcon:Hide()
          enterBtn:Enable()
          enterBtnNormal:SetGray(false)
          enterIcon:SetGray(false)
        else
          maintenanceIcon:Hide()
          enterBtnNormal:SetGray(false)
          enterBtn:Enable()
          enterIcon:SetGray(false)
        end
        local iconTextures = {
          "icon_server_red_",
          "icon_wifi_green",
          "icon_server_yellow"
        }
        netIcon:SetTexUV(iconTextures[stat])
        local version_string = ""
        if roomDesc.extraData then
          local t_extra = JSON:decode(roomDesc.extraData)
          if t_extra then
            version:SetText(t_extra.version)
            version_string = t_extra.version
            if t_extra.platform then
              platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
              if t_extra.platform == 1 then
                platformIcon:SetTexUV("icon_pc")
                platformIcon:SetSize(21, 19)
              else
                platformIcon:SetTexUV("icon_moble")
                platformIcon:SetSize(14, 21)
              end
            end
          else
            version:SetText("")
          end
        elseif roomDesc.ver then
          version_string = roomDesc.ver
          version:SetText(version_string)
        else
          version:SetText("")
        end
        local curVersion = GetClientInfo():GetClientVersion()
        local myVer = math.floor(curVersion / 256)
        local roomVer = math.floor(GetClientInfo():clientVersionFromStr(version_string) / 256)
        if myVer ~= roomVer then
          version:SetTextColor(238, 80, 18)
        else
          version:SetTextColor(255, 255, 255)
        end
        if roomDesc.owneruin then
          local AccountData = AccountManager:getAccountData()
          if AccountData ~= nil then
            if AccountData:isCollectUin(roomDesc.owneruin) then
              collectIcon:SetGray(false)
              collocBtn:Show()
            else
              collectIcon:SetGray(true)
              collocBtn:Hide()
            end
          end
        elseif roomDesc._k_ and CSCollectRoom:IsCollectRoom(roomDesc._k_) then
          collectIcon:SetGray(false)
          collocBtn:Show()
        else
          collectIcon:SetGray(true)
          collocBtn:Hide()
        end
        local bAdd = false
        if roomDesc.widblocked == true then
          pic:SetTexture("ui/snap_close.png")
          pic:SetDrawType(0)
        else
          pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
          if roomDesc.thumbnail_url and roomDesc.thumbnail_md5 and roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
            local url_list = {
              roomDesc.thumbnail_url
            }
            local cache_file_path = AllRoomManager.RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
            if i <= 8 then
              DownloadThumbnail(url_list, cache_file_path, pic:GetName(), roomDesc.thumbnail_md5, 0.3)
              statistics_9500_handler.addData(i)
            else
              local value = {
                url = url_list,
                file_path = cache_file_path,
                picName = pic:GetName(),
                md5 = roomDesc.thumbnail_md5
              }
              AddThumbnaillist(value)
            end
            SetThumbnailBeginIndex(9)
            bAdd = true
          elseif roomDesc.thumbnail then
            local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail)
            if getFileExt(thumbnail_) == "png" then
              thumbnail_ = thumbnail_ .. "_"
            end
            ns_http.func.downloadPng(roomDesc.thumbnail, thumbnail_, nil, buttonname .. "Pic", function(name)
              getglobal(name):SetTexture(thumbnail_)
            end)
          end
        end
        if not bAdd and i <= 8 then
          statistics_9500_handler.addData(i)
        end
        if roomDesc.gamelabel then
          Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, tagIcon, tag)
        elseif roomDesc.label then
          Update_RoomTagInfo(roomDesc.label, roomDesc.worldtype, tagIcon, tag)
        end
        if not mIsLanRoom and roomDesc.lastPing then
          UpdateNetDelayUi(button, roomDesc.lastPing)
        else
        end
        local key = roomDesc._k_
        local roomUin, roomid = getRoomUinAndRoomID(key)
        if violationBtn then
          if IsCSRoomViolation(roomDesc.open_svr) then
            if roomUin == AccountManager:getUin() then
              if roomDesc.appeal then
                violationBtnTxt:SetText(GetS(9779))
              elseif getkv("cshaveChecked_" .. key) then
                violationBtnTxt:SetText(GetS(9778))
              else
                violationBtnTxt:SetText(GetS(3635))
              end
            else
              violationBtnTxt:SetText(GetS(3635))
            end
            violationBtn:Show()
          else
            violationBtn:Hide()
            if roomUin == AccountManager:getUin() then
              setkv("cshaveChecked_" .. key, false)
            end
          end
        end
        if mapViolationBtn then
          if roomDesc.widblocked == true then
            mapViolationBtn:Show()
          else
            mapViolationBtn:Hide()
          end
        end
        if MiniStandInData and 0 == AccountManager:getCurGameType() then
          local cid = "0"
          if roomDesc.map_type then
            cid = roomDesc.map_type
          elseif roomDesc.owid then
            cid = tostring(roomDesc.owid)
          elseif roomDesc.wid then
            cid = tostring(roomDesc.wid)
          end
          local roomType = "1"
          local uniqueCode
          if roomDesc.isServer then
            roomType = "1"
          elseif roomDesc.maxplayers and roomDesc.maxplayers > 6 then
            roomType = "4"
          elseif roomDesc.extraData then
            local t_extra = JSON:decode(roomDesc.extraData)
            if t_extra then
              uniqueCode = t_extra.uniqueCode
              if t_extra.platform then
                if t_extra.platform == 1 then
                  roomType = "3"
                else
                  roomType = "2"
                end
              end
            end
          end
          local roomName = ""
          if roomDesc.owneruin then
            roomName = uniqueCode or getShortUin(roomDesc.owneruin)
          elseif roomDesc._k_ then
            roomName = roomDesc._k_
          end
          local tb = {
            cid = tostring(cid),
            slot = tostring(i),
            standby1 = "1" .. roomType,
            standby2 = tostring(roomName)
          }
          if GetPlayerRoomClickedState and GetPlayerRoomClickedState() then
            standReportEvent("10", "MINI_MUTIPLAYERLOBBY_ALLCON_3", "SmallMapCard", "view", tb)
          else
            standReportEvent("10", "MINI_MUTIPLAYERLOBBY_ALLCON_1", "SmallMapCard", "view", tb)
          end
        end
      end
    else
      button:Hide()
      if i == 1 then
        ShowGameTips(GetS(152), 3)
      end
    end
  end
end

function AllRoomManager:UpdateAllRoomUI()
  ClearThumbnaillist()
  for i = 1, 20 do
    self:UpdateRoomUI(i)
  end
end

function AllRoomManager:InitAllRoomUIListViewFrame(row, roomBoxUI, ret)
  ClearThumbnaillist()
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if not multiGameCtrl then
    return
  elseif ret then
    multiGameCtrl:pageListRender(ret)
  end
  ReportPlayerRoom()
end

function ReportPlayerRoom()
  local rooms = AllRoomManager.RoomsCache
  local cacheLabel = AllRoomManager:GetMapTypeRoomCache("RoomFrame").cacheLabel
  local requestid = AllRoomManager:GetMapTypeRoomCache("RoomFrame").requestid
  if #rooms == 0 then
    regTryReqMapSchedule_universe()
  end
  local reportInfos = {}
  for i, value in ipairs(rooms) do
    local roomDesc = AccountManager:getIthRoom(i - 1)
    local roomCid
    if roomDesc then
      if roomDesc.fromowid and 0 < roomDesc.fromowid then
        roomCid = tostring(roomDesc.fromowid)
      elseif roomDesc.owid and 0 < roomDesc.owid then
        roomCid = tostring(roomDesc.owid)
      elseif roomDesc.wid and 0 < roomDesc.wid then
        roomCid = tostring(roomDesc.wid)
      elseif roomDesc.map_type then
        roomCid = roomDesc.map_type
      end
    end
    local reportInfo = {
      cid = roomCid or "",
      slot = i,
      standby3 = 1,
      _shown_ = true
    }
    table.insert(reportInfos, reportInfo)
  end
  GetMapTypeRoomsReport():Report()
  GetMapTypeRoomsReport():Reset()
  GetMapTypeRoomsReport():SetReportInfos(reportInfos, GetCurLeftLabel(), requestid)
  GetMapTypeRoomsReport().locked = true
  GetMapTypeRoomsReport():Report(true)
  GetMapTypeRoomsReport().locked = false
end

function AllRoomManager:UpdateAllRoomUIPartCellInfo(index, data, uiFrame)
  if not uiFrame then
    return
  end
  local buttonname = uiFrame:GetName()
  local roomCache = data
  if roomCache and next(roomCache) ~= nil then
    uiFrame:Show()
    local roomDesc
    uiFrame:SetClientUserData(0, index)
    if roomCache.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
    elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
    end
    if roomDesc == nil then
      uiFrame:Hide()
    else
      if not GetMapShieldConfig() then
        local shieldBtn = getglobal(buttonname .. "MapShieldBtn")
        shieldBtn:Hide()
      else
        local res, reason = IsInShieldList(roomDesc.map_type)
        if res then
          ShowShieldCover(index, reason, buttonname)
        else
          HideShieldCover(index, buttonname)
        end
      end
      local roomName = getglobal(buttonname .. "RoomName")
      local passWord = getglobal(buttonname .. "PassWord")
      local uin = getglobal(buttonname .. "Uin")
      local enterBtnNormal = getglobal(buttonname .. "EnterBtnNormal")
      local enterBtn = getglobal(buttonname .. "EnterBtn")
      local enterIcon = getglobal(buttonname .. "EnterBtnNumIcon")
      local playerNum = getglobal(buttonname .. "Num")
      local tag = getglobal(buttonname .. "Tag")
      local tagIcon = getglobal(buttonname .. "TagIcon")
      local version = getglobal(buttonname .. "Version")
      local netName = getglobal(buttonname .. "NetName")
      local collocBtn = getglobal(buttonname .. "Collect")
      local collectIcon = getglobal(buttonname .. "CollectIcon")
      local foreRoom = getglobal(buttonname .. "ForeEnter")
      local pic = getglobal(buttonname .. "Pic")
      local platformIcon = getglobal(buttonname .. "PlatformIcon")
      local gamestage = getglobal(buttonname .. "GameStage")
      local gamestagebkg = getglobal(buttonname .. "GameStageBkg")
      local netIcon = getglobal(buttonname .. "NetIcon")
      local maintenanceIcon = getglobal(buttonname .. "MaintenanceIcon")
      local nearbyBkg = getglobal(buttonname .. "NearByBkg")
      local nearbyFont = getglobal(buttonname .. "NearBy")
      local pcHint = getglobal(buttonname .. "PCHint")
      local bkg = getglobal(buttonname .. "Bkg")
      local rightMask = getglobal(buttonname .. "RightMask")
      local violationBtn = getglobal(buttonname .. "ViolationBtn")
      local violationBtnTxt = getglobal(buttonname .. "ViolationBtnTxt")
      local mapViolationBtn = getglobal(buttonname .. "MapViolationBtn")
      if roomDesc.room_name then
        local tmpRoomName = GetCSRoomNameShow(roomDesc)
        local filteredRoomName = DefMgr:filterString(tmpRoomName)
        roomName:SetText(filteredRoomName)
      elseif roomDesc.roomname then
        local filteredRoomName = DefMgr:filterString(roomDesc.roomname)
        roomName:SetText(filteredRoomName)
      else
        roomName:SetText("")
      end
      if roomDesc.owneruin then
        uin:SetText(getShortUin(roomDesc.owneruin))
      elseif roomDesc._k_ then
        local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
        if ruin then
          uin:SetText(ruin .. "-" .. rid)
        else
          uin:SetText("")
        end
      end
      nearbyBkg:Hide()
      nearbyFont:SetText("")
      if roomDesc.isnearby and 0 < roomDesc.isnearby then
        nearbyBkg:Show()
        nearbyFont:SetText(GetS(9334))
      end
      if roomDesc.game_stage and roomDesc.game_stage == 1 then
        gamestage:Show()
        gamestagebkg:Show()
        gamestage:SetText(GetS(1343))
      else
        gamestage:Hide()
        gamestagebkg:Hide()
      end
      pcHint:Hide()
      if roomDesc.isServer ~= nil and not roomDesc.isServer then
        platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
        platformIcon:SetTexUV("icon_pc")
        platformIcon:SetSize(21, 19)
        bkg:SetTexUV("board_map_info")
        rightMask:SetTexUV("img_borad_map_ray")
        if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
          pcHint:SetText(GetS(6090))
        else
          pcHint:SetText("")
        end
      else
        platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
        platformIcon:SetTexUV("icon_cloud")
        platformIcon:SetSize(20, 16)
        pcHint:SetText(GetS(9502))
        bkg:SetTexUV("board_map_info_self")
        rightMask:SetTexUV("img_borad_map_ray_self")
      end
      if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers >= roomDesc.maxplayers then
        playerNum:SetTextColor(225, 10, 10)
      else
        playerNum:SetTextColor(1, 194, 16)
      end
      if roomDesc.nplayers and roomDesc.maxplayers then
        playerNum:SetText(roomDesc.nplayers .. "/" .. roomDesc.maxplayers)
      elseif roomDesc.player_max then
        local playercount = roomDesc.player_count or 0
        playerNum:SetText(playercount .. "/" .. roomDesc.player_max)
      else
        playerNum:SetText("")
      end
      local stat = 1
      if roomDesc.stat then
        stat = roomDesc.stat + 1
      end
      if roomDesc.op_stat then
        stat = 3
      end
      if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers >= roomDesc.maxplayers then
        enterBtn:Enable()
        enterBtn:SetGray(true)
        enterIcon:SetGray(true)
      elseif roomDesc.stat and roomDesc.stat == 0 then
        stat = 1
        maintenanceIcon:Hide()
        enterBtn:Enable()
        enterBtn:SetGray(true)
        enterIcon:SetGray(true)
      elseif roomDesc.maintain and roomDesc.maintain == 1 then
        maintenanceIcon:Show()
        enterBtn:Enable()
        enterBtn:SetGray(true)
        enterIcon:SetGray(true)
      elseif roomDesc.stat and roomDesc.stat == 1 then
        maintenanceIcon:Hide()
        enterBtn:Enable()
        enterBtn:SetGray(false)
        enterIcon:SetGray(false)
      elseif NormalRoomFilterRuleFunc(roomDesc) == 3 then
        maintenanceIcon:Hide()
        enterBtn:Enable()
        enterBtn:SetGray(true)
        enterIcon:SetGray(true)
      else
        maintenanceIcon:Hide()
        enterBtn:Enable()
        enterBtn:SetGray(false)
        enterIcon:SetGray(false)
      end
      if roomDesc.password and 0 < #roomDesc.password then
        passWord:Show()
      else
        passWord:Hide()
      end
      local iconTextures = {
        "icon_server_red_",
        "icon_wifi_green",
        "icon_server_yellow"
      }
      netIcon:SetTexUV(iconTextures[stat])
      local version_string = ""
      if roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra then
          version:SetText(t_extra.version)
          version_string = t_extra.version
          if t_extra.platform then
            platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
            if t_extra.platform == 1 then
              platformIcon:SetTexUV("icon_pc")
              platformIcon:SetSize(21, 19)
            else
              platformIcon:SetTexUV("icon_moble")
              platformIcon:SetSize(14, 21)
            end
          end
        else
          version:SetText("")
        end
      elseif roomDesc.ver then
        version_string = roomDesc.ver
        version:SetText(version_string)
      else
        version:SetText("")
      end
      local curVersion = GetClientInfo():GetClientVersion()
      local myVer = math.floor(curVersion / 256)
      local roomVer = math.floor(GetClientInfo():clientVersionFromStr(version_string) / 256)
      if myVer ~= roomVer then
        version:SetTextColor(238, 80, 18)
      else
        version:SetTextColor(255, 255, 255)
      end
      if roomDesc.owneruin then
        local AccountData = AccountManager:getAccountData()
        if AccountData ~= nil then
          if AccountData:isCollectUin(roomDesc.owneruin) then
            collectIcon:SetGray(false)
            collocBtn:Show()
          else
            collectIcon:SetGray(true)
            collocBtn:Hide()
          end
        end
      elseif roomDesc._k_ and CSCollectRoom:IsCollectRoom(roomDesc._k_) then
        collectIcon:SetGray(false)
        collocBtn:Show()
      else
        collectIcon:SetGray(true)
        collocBtn:Hide()
      end
      local bAdd = false
      if roomDesc.widblocked == true then
        pic:SetTexture("ui/snap_close.png")
        pic:SetDrawType(0)
      else
        pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
        if roomDesc.thumbnail_url and roomDesc.thumbnail_md5 and roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
          local url_list = {
            roomDesc.thumbnail_url
          }
          local cache_file_path = AllRoomManager.RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
          DownloadThumbnail(url_list, cache_file_path, pic:GetName(), roomDesc.thumbnail_md5, 0.3)
          statistics_9500_handler.addData(index)
          bAdd = true
        elseif roomDesc.thumbnail then
          local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail)
          if getFileExt(thumbnail_) == "png" then
            thumbnail_ = thumbnail_ .. "_"
          end
          ns_http.func.downloadPng(roomDesc.thumbnail, thumbnail_, nil, pic:GetName())
        end
      end
      if not bAdd then
        statistics_9500_handler.addData(index)
      end
      if roomDesc.gamelabel then
        Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, tagIcon, tag)
      elseif roomDesc.label then
        Update_RoomTagInfo(roomDesc.label, roomDesc.worldtype, tagIcon, tag)
      end
      if not mIsLanRoom and roomDesc.lastPing then
        UpdateNetDelayUi(uiFrame, roomDesc.lastPing)
      else
      end
      local key = roomDesc._k_
      local roomUin, roomid = getRoomUinAndRoomID(key)
      if violationBtn then
        if IsCSRoomViolation(roomDesc.open_svr) then
          if roomUin == AccountManager:getUin() then
            if roomDesc.appeal then
              violationBtnTxt:SetText(GetS(9779))
            elseif getkv("cshaveChecked_" .. key) then
              violationBtnTxt:SetText(GetS(9778))
            else
              violationBtnTxt:SetText(GetS(3635))
            end
          else
            violationBtnTxt:SetText(GetS(3635))
          end
          violationBtn:Show()
        else
          violationBtn:Hide()
          if roomUin == AccountManager:getUin() then
            setkv("cshaveChecked_" .. key, false)
          end
        end
      end
      if mapViolationBtn then
        if roomDesc.widblocked == true then
          mapViolationBtn:Show()
        else
          mapViolationBtn:Hide()
        end
      end
    end
  else
    uiFrame:Hide()
  end
end

function AllRoomManager:UpdateAllRoomUIPartCell(index, roomBoxUI)
  local i = index + 1
  local templateName = "NewRoomRoomTemplate"
  local uiFrame = roomBoxUI
  local cell, uiIndex = uiFrame:dequeueCell(0)
  if not cell then
    local itemName = uiFrame:GetName() .. "Btn" .. uiIndex
    local tableViewName = uiFrame:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateAllRoomUIPartCellInfo(i, AllRoomManager.RoomsCache[i], cell)
  return cell
end

function AllRoomManager:DoRefreshRoomUIViolationBtnRef(cell, roomDesc)
  if not cell then
    return
  end
  if not roomDesc then
    return
  end
  local buttonname = cell:GetName()
  local serverid = roomDesc._k_
  local roomUin, roomid = getRoomUinAndRoomID(serverid)
  local violationBtn = getglobal(buttonname .. "ViolationBtn")
  local violationBtnTxt = getglobal(buttonname .. "ViolationBtnTxt")
  local mapViolationBtn = getglobal(buttonname .. "MapViolationBtn")
  local pic = getglobal(buttonname .. "Pic")
  if not violationBtn then
    return
  end
  if roomDesc.wid and roomDesc.wid > 0 then
    if IsCSRoomViolation(roomDesc.open_svr) then
      if roomUin == AccountManager:getUin() then
        if roomDesc.appeal then
          violationBtnTxt:SetText(GetS(9779))
        elseif getkv("cshaveChecked_" .. serverid) then
          violationBtnTxt:SetText(GetS(9778))
        else
          violationBtnTxt:SetText(GetS(3635))
        end
      else
        violationBtnTxt:SetText(GetS(3635))
      end
      violationBtn:Show()
    else
      violationBtn:Hide()
      if roomUin == AccountManager:getUin() then
        setkv("cshaveChecked_" .. serverid, false)
      end
    end
    if mapViolationBtn then
      if roomDesc.widblocked == true then
        mapViolationBtn:Show()
        pic:SetTexture("ui/snap_close.png")
      else
        mapViolationBtn:Hide()
      end
    end
  else
    violationBtn:Hide()
    mapViolationBtn:Hide()
  end
end

function AllRoomManager:RefreshRoomUIViolationBtnRef(cell, roomDesc)
  AllRoomManager:DoRefreshRoomUIViolationBtnRef(cell, roomDesc)
end

function AllRoomManager:TransNormalRoomToLuaTb(normalRoomDesc)
  local roomDesc = {}
  AllRoomManager:CpRoomDesc(normalRoomDesc, roomDesc)
  return roomDesc
end

function AllRoomManager:CpRoomDesc(src, des)
  local temp = src
  local roomDesc = des
  roomDesc.owneruin = temp.owneruin
  roomDesc.ownericon = temp.ownericon
  roomDesc.ownericonframe = temp.ownericonframe
  roomDesc.nplayers = temp.nplayers
  roomDesc.maxplayers = temp.maxplayers
  roomDesc.createtime = temp.createtime
  roomDesc.gametype = temp.gametype
  roomDesc.roomname = temp.roomname
  roomDesc.ownername = temp.ownername
  roomDesc.desc = temp.desc
  roomDesc.isCollect = temp.isCollect
  roomDesc.password = temp.password
  roomDesc.extraData = temp.extraData
  roomDesc.lastPing = temp.lastPing
  roomDesc.province = temp.province
  roomDesc.isp = temp.isp
  roomDesc.gamelabel = temp.gamelabel
  roomDesc.owid = temp.owid
  roomDesc.gotpic = temp.gotpic
  roomDesc.ApiID = temp.ApiID
  roomDesc.regionIp = temp.regionIp
  roomDesc.locked = temp.locked
  roomDesc.from_http = temp.from_http
  roomDesc.isServer = temp.isServer
  roomDesc.serverIp = temp.serverIp
  roomDesc.serverPort = temp.serverPort
  roomDesc.roomIp = temp.roomIp
  roomDesc.roomPort = temp.roomPort
  roomDesc.owid_md5 = temp.owid_md5
  roomDesc.thumbnail_md5 = temp.thumbnail_md5
  roomDesc.thumbnail_url = temp.thumbnail_url
  roomDesc.thumbnail_ext = temp.thumbnail_ext
  roomDesc.map_type = temp.map_type
  roomDesc.game_stage = temp.game_stage
  roomDesc.isnearby = temp.isnearby
  roomDesc.hasAvatar = temp.hasAvatar
  roomDesc.connect_mode = temp.connect_mode
  roomDesc.use_proxy = temp.use_proxy
  roomDesc.public_type = temp.public_type or 0
  roomDesc.owner_can_trace = temp.owner_can_trace or 268435455
  roomDesc.editorSceneSwitch = temp.editorSceneSwitch or 0
  pcall(function()
    if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers > roomDesc.maxplayers then
      roomDesc.maxplayers = roomDesc.nplayers
    end
  end)
  return roomDesc
end

function AllRoomManager:TransHttpNormalRoom(normalHttpRoomDesc)
  local temp = JSON:encode({room_info = normalHttpRoomDesc})
  return AccountManager:addHttpNormalRoomDesc(temp)
end

G_TempNormalRoomDesc = RoomDesc:new_local()

function AllRoomManager:TransHttpNormalRoomNotAdd(normalHttpRoomDesc)
  local temp = JSON:encode({room_info = normalHttpRoomDesc})
  if AccountManager:parseHttpNormalRoomDesc(temp, G_TempNormalRoomDesc) then
    return self:TransNormalRoomToLuaTb(G_TempNormalRoomDesc)
  else
    return nil
  end
end

function AllRoomManager:UpdateHotRoomRightUI(isResp)
  ClearThumbnaillist()
  local reportDataCount = 0
  for i = 1, 20 do
    local buttonname = "MapRoomBoxBtn" .. i
    local roomCache = AllRoomManager.RoomsCache[i]
    if HasUIFrame(buttonname) then
      local button = getglobal(buttonname)
      if roomCache and next(roomCache) ~= nil then
        button:Show()
        local roomDesc
        button:SetClientUserData(0, i)
        if roomCache.type == AllRoomManager.RoomType.Normal then
          roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
        elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
          roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
        end
        if roomDesc == nil then
          print("AllRoomManager:UpdateHotRoomRightUI()", roomCache.type, roomCache.roomid)
          button:Hide()
        else
          local roomName = getglobal(buttonname .. "RoomName")
          local passWord = getglobal(buttonname .. "PassWord")
          local uin = getglobal(buttonname .. "Uin")
          local enterBtnNormal = getglobal(buttonname .. "EnterBtnNormal")
          local enterBtn = getglobal(buttonname .. "EnterBtn")
          local enterIcon = getglobal(buttonname .. "EnterBtnNumIcon")
          local playerNum = getglobal(buttonname .. "Num")
          local tag = getglobal(buttonname .. "Tag")
          local tagIcon = getglobal(buttonname .. "TagIcon")
          local version = getglobal(buttonname .. "Version")
          local netName = getglobal(buttonname .. "NetName")
          local collocBtn = getglobal(buttonname .. "Collect")
          local collectIcon = getglobal(buttonname .. "CollectIcon")
          local foreRoom = getglobal(buttonname .. "ForeEnter")
          local pic = getglobal(buttonname .. "Pic")
          local platformIcon = getglobal(buttonname .. "PlatformIcon")
          local gamestage = getglobal(buttonname .. "GameStage")
          local gamestagebkg = getglobal(buttonname .. "GameStageBkg")
          local netIcon = getglobal(buttonname .. "NetIcon")
          local maintenanceIcon = getglobal(buttonname .. "MaintenanceIcon")
          local nearbyBkg = getglobal(buttonname .. "NearByBkg")
          local nearbyFont = getglobal(buttonname .. "NearBy")
          local pcHint = getglobal(buttonname .. "PCHint")
          local bkg = getglobal(buttonname .. "Bkg")
          local rightMask = getglobal(buttonname .. "RightMask")
          if roomDesc.room_name then
            roomName:SetText(ReplaceFilterString(roomDesc.room_name))
          elseif roomDesc.roomname then
            roomName:SetText(ReplaceFilterString(roomDesc.roomname))
          end
          if roomDesc.owneruin then
            uin:SetText(getShortUin(roomDesc.owneruin))
          elseif roomDesc._k_ then
            local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
            if ruin then
              uin:SetText(ruin .. "-" .. rid)
            else
              uin:SetText("")
            end
          end
          nearbyBkg:Hide()
          nearbyFont:SetText("")
          if roomDesc.isnearby and 0 < roomDesc.isnearby then
            nearbyBkg:Show()
            nearbyFont:SetText(GetS(9334))
          end
          if roomDesc.game_stage and roomDesc.game_stage == 1 then
            gamestage:Show()
            gamestagebkg:Show()
            gamestage:SetText(GetS(1343))
          else
            gamestage:Hide()
            gamestagebkg:Hide()
          end
          pcHint:Show()
          if roomDesc.isServer ~= nil and not roomDesc.isServer then
            platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
            platformIcon:SetTexUV("icon_pc")
            bkg:SetTexUV("board_map_info")
            rightMask:SetTexUV("img_borad_map_ray")
            if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
              pcHint:SetText(GetS(6090))
            else
              pcHint:SetText("")
            end
          else
            platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
            platformIcon:SetTexUV("icon_cloud")
            platformIcon:SetSize(20, 16)
            pcHint:SetText(GetS(9502))
            bkg:SetTexUV("board_map_info_self")
            rightMask:SetTexUV("img_borad_map_ray_self")
          end
          if roomDesc.nplayers and roomDesc.maxplayers then
            playerNum:SetText(roomDesc.nplayers .. "/" .. roomDesc.maxplayers)
          elseif roomDesc.player_max then
            local playercount = roomDesc.player_count or 0
            playerNum:SetText(playercount .. "/" .. roomDesc.player_max)
          else
            playerNum:SetText("")
          end
          local stat = 1
          if roomDesc.stat then
            stat = roomDesc.stat + 1
          end
          if roomDesc.op_stat then
            stat = 3
          end
          if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers >= roomDesc.maxplayers then
            enterBtnNormal:SetGray(true)
            enterBtn:Disable()
            enterIcon:SetGray(true)
          elseif roomDesc.stat and roomDesc.stat == 0 then
            stat = 1
            maintenanceIcon:Hide()
            enterBtn:Enable()
            enterBtnNormal:SetGray(true)
            enterIcon:SetGray(true)
          elseif roomDesc.maintain and roomDesc.maintain == 1 then
            maintenanceIcon:Show()
            enterBtn:Enable()
            enterBtnNormal:SetGray(true)
            enterIcon:SetGray(true)
          elseif roomDesc.stat and roomDesc.stat == 1 then
            maintenanceIcon:Hide()
            enterBtn:Enable()
            enterBtnNormal:SetGray(false)
            enterIcon:SetGray(false)
          else
            maintenanceIcon:Hide()
            enterBtnNormal:SetGray(false)
            enterBtn:Enable()
            enterIcon:SetGray(false)
          end
          local iconTextures = {
            "icon_server_red_",
            "icon_wifi_green",
            "icon_server_yellow"
          }
          netIcon:SetTexUV(iconTextures[stat])
          if MiniStandInData and isResp and reportDataCount < 4 then
            local cid = "0"
            if roomDesc.map_type then
              cid = roomDesc.map_type
            elseif roomDesc.owid then
              cid = tostring(roomDesc.owid)
            elseif roomDesc.wid then
              cid = tostring(roomDesc.wid)
            end
            local data = MiniStandInData()
            data.sceneInfo.scene_id = "10"
            data.sceneInfo.card_id = "MINI_MUTIPLAYERLOBBY_SPECCON_1"
            data.eventinfo.comp_id = "SmallMapCard"
            data.eventinfo.event_code = "view"
            data.eventinfo.slot = tostring(i)
            data.eventinfo.cid = cid
            ReportMgr:standReport(data)
            reportDataCount = reportDataCount + 1
          end
          local version_string = ""
          if roomDesc.extraData then
            local t_extra = JSON:decode(roomDesc.extraData)
            if t_extra then
              version:SetText(t_extra.version)
              version_string = t_extra.version
              platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
              if t_extra.platform and t_extra.platform == 1 then
                platformIcon:SetTexUV("icon_pc")
                platformIcon:SetSize(21, 19)
              else
                platformIcon:SetTexUV("icon_moble")
                platformIcon:SetSize(14, 21)
              end
            else
              version:SetText("")
            end
          elseif roomDesc.ver then
            version_string = roomDesc.ver
            version:SetText(version_string)
          else
            version:SetText("")
          end
          local curVersion = GetClientInfo():GetClientVersion()
          local myVer = math.floor(curVersion / 256)
          local roomVer = math.floor(GetClientInfo():clientVersionFromStr(version_string) / 256)
          if myVer ~= roomVer then
            version:SetTextColor(238, 80, 18)
          else
            version:SetTextColor(255, 255, 255)
          end
          if roomDesc.owneruin then
            local AccountData = AccountManager:getAccountData()
            if AccountData ~= nil then
              if AccountData:isCollectUin(roomDesc.owneruin) then
                collectIcon:SetGray(false)
                collocBtn:Show()
              else
                collectIcon:SetGray(true)
                collocBtn:Hide()
              end
            end
          elseif roomDesc._k_ and CSCollectRoom:IsCollectRoom(roomDesc._k_) then
            collectIcon:SetGray(false)
            collocBtn:Show()
          else
            collectIcon:SetGray(true)
            collocBtn:Hide()
          end
          local bAdd = false
          pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
          if roomDesc.thumbnail_url and roomDesc.thumbnail_md5 and roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
            local url_list = {
              roomDesc.thumbnail_url
            }
            local cache_file_path = AllRoomManager.RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
            if i <= 8 then
              DownloadThumbnail(url_list, cache_file_path, pic:GetName(), roomDesc.thumbnail_md5, 0.3)
              statistics_9500_handler.addData(i)
            else
              local value = {
                url = url_list,
                file_path = cache_file_path,
                picName = pic:GetName(),
                md5 = roomDesc.thumbnail_md5
              }
              AddThumbnaillist(value)
            end
            bAdd = true
            SetThumbnailBeginIndex(9)
          elseif roomDesc.thumbnail then
            local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail)
            if getFileExt(thumbnail_) == "png" then
              thumbnail_ = thumbnail_ .. "_"
            end
            ns_http.func.downloadPng(roomDesc.thumbnail, thumbnail_, nil, buttonname .. "Pic")
          end
          if not bAdd and i <= 8 then
            statistics_9500_handler.addData(i)
          end
          if roomDesc.gamelabel then
            Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, tagIcon, tag)
          elseif roomDesc.label then
            Update_RoomTagInfo(roomDesc.label, roomDesc.worldtype, tagIcon, tag)
          end
          if not mIsLanRoom and roomDesc.lastPing then
            UpdateNetDelayUi(button, roomDesc.lastPing)
          else
          end
        end
      else
        button:Hide()
      end
    end
  end
end

function AllRoomManager:UpdateNormalRooms()
  local num = AccountManager:getNumRoom()
  local roomDescCache = {}
  AllRoomManager.NorRoomsList = {}
  for i = 1, num do
    local roomDesc = AccountManager:getIthRoom(i - 1)
    if roomDesc and roomDesc.connect_mode == 0 then
      roomDesc.index = i
      table.insert(roomDescCache, roomDesc)
    end
  end
  local shieldMaps = getkv("MapShield") or {}
  for i = 1, #roomDescCache do
    local roomDesc = roomDescCache[i]
    if roomDesc then
      local cache = {
        type = AllRoomManager.RoomType.Normal,
        roomid = roomDesc.index,
        roomname = roomDesc.roomname,
        sort_nearby = roomDesc.isnearby
      }
      local curVersion = GetClientInfo():GetClientVersion()
      local t_extra = JSON:decode(roomDesc.extraData)
      if t_extra then
        local myVer = math.floor(curVersion / 256)
        local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
        if myVer <= roomVer and not self:IsShieldMaps(roomDesc.map_type, shieldMaps) then
          if NormalRoomFilterRuleFunc(roomDesc) >= 6 or not IsNeedInsertRoomShowList(roomDesc, 1) then
            table.insert(AllRoomManager.RoomsCache, cache)
            table.insert(AllRoomManager.NorRoomsList, cache)
          else
            print("max player or locked")
          end
        else
          print("Harkey-- low version room")
        end
      end
      if #AllRoomManager.RoomsCache >= 20 then
        break
      end
    end
  end
  self:TickNormalRoomCache()
end

function AllRoomManager:IsShieldMaps(mapID, shieldMaps)
  for i = 1, #shieldMaps do
    if tostring(mapID) == tostring(shieldMaps[i].value) then
      return true
    end
  end
  return false
end

function AllRoomManager:filterEnterNormalRoom(roomDesc)
  if not g_roomFrameNormalRoomState then
    return true
  end
  if roomDesc then
    if GetInst("RoomService"):GetRoomType(roomDesc) ~= AllRoomManager.RoomType.Normal then
      return true
    end
    if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers >= roomDesc.maxplayers then
      if roomDesc.game_stage and roomDesc.game_stage == 3 and roomDesc.locked and roomDesc.locked ~= 1 then
        ReSetShowGameTips(GetS(55136))
      else
        ReSetShowGameTips(GetS(55134))
      end
      return false
    elseif roomDesc.game_stage and (roomDesc.game_stage == 3 or roomDesc.game_stage == 8) then
      if roomDesc.game_stage == 8 then
        ReSetShowGameTips(GetS(26006))
      elseif roomDesc.game_stage == 3 and roomDesc.locked and roomDesc.locked ~= 1 then
      else
        ReSetShowGameTips(GetS(55136))
      end
      if roomDesc.game_stage == 3 and roomDesc.locked and roomDesc.locked ~= 1 then
        return true
      end
      return false
    end
  end
  return true
end

function ReSetShowGameTips(tips)
  if GetIsFastEnterClicked() then
    MiniLog("Harkey work_hall_quickmatch showGameTips: ", tips)
  else
    ShowGameTips(tips)
  end
end
