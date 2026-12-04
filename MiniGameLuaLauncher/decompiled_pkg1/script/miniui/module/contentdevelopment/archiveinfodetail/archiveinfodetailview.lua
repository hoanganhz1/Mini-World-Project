local ArchiveInfoDetailView = Class("ArchiveInfoDetailView", ClassList.UIBaseView)

function ArchiveInfoDetailView:Create(param)
  return ClassList.ArchiveInfoDetailView.new(param)
end

function ArchiveInfoDetailView:Init(param)
  self.curFrameLevel = 2600
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self:SetFrameLevel()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.isCloudServerMode = false
  self.mapDetailType = self.define.mapDetailType.template
end

function ArchiveInfoDetailView:InitLevel()
  pcall(function()
    if getglobal("PlayerCenterFrame"):IsShown() then
      self:SetFrameLevel(3000)
    elseif getglobal("WorkSpaceDetail"):IsShown() then
      self:SetFrameLevel(3100)
    else
      self:SetFrameLevel(2600)
    end
    MiniWorksTopicDetailSetLevel()
  end)
end

function ArchiveInfoDetailView:InitView(isCloudServer, mapDetailType)
  self:InitLevel()
  self.isCloudServerMode = isCloudServer
  self.mapDetailType = mapDetailType
  self:SetMapOperateDetail(1, 0)
  for index = 1, 4 do
    self:SetMapDetail(index, 0)
  end
  self:SetButtonSelfPlayTitle()
  self:SetButtonOnlinePlayTitle()
  self:SetRoomListButtonSelfPlayTitle()
  self:SetRoomListButtonOnlinePlayTitle()
  local screenEdgeOffset = (UIFrameMgr:GetScreenEdge() or 0) - 10
  screenEdgeOffset = math.max(0, screenEdgeOffset)
  self.widgets.edge_obj:setWidth(screenEdgeOffset)
  self.widgets.rankViewBg:setURL("ui/mobile/texture0/bigtex/bg_list_lim.png")
  if getglobal("ActivityMainFrame"):IsShown() then
    self.isFromActivity = true
    getglobal("ActivityMainFrame"):Hide()
    getglobal("RecommendMapFrame"):Hide()
  end
end

function ArchiveInfoDetailView:SetMapName(mapName)
  self.widgets.mapName:setText(ReplaceFilterString(mapName))
end

function ArchiveInfoDetailView:SetMapAuthor(archiveWorldDesc)
  MiniLog("LwtaoP ArchiveInfoDetailView SetMapAuthor", archiveWorldDesc.realowneruin)
  local name = ReplaceFilterString(archiveWorldDesc.realNickName or "")
  name = GetInst("GameHallToolInterface"):CutStringByWord(name, 14)
  G_VipNamePreFixEntrency(self.widgets.authorName, archiveWorldDesc.realowneruin, name, self.widgets.authorName:getColor())
  if t_exhibition:CheckOtherProfileBlackStat(archiveWorldDesc.realowneruin) then
    self.widgets.headIcon:setURL("ui/snap_jubao.png")
  elseif AccountManager:getUin() == archiveWorldDesc.realowneruin then
    HeadCtrl:CurrentIconHead(self.widgets.headIcon)
    self.widgets.headFrame:setURL(HeadFrameCtrl:getTexPath(archiveWorldDesc.ownerIconFrame))
  else
    if archiveWorldDesc.realAVT ~= nil and archiveWorldDesc.realAVT ~= "" then
      local avt = JSON:decode(archiveWorldDesc.realAVT)
      HeadCtrl:SetPlayerHeadTex(self.widgets.headIcon, 3, avt)
    else
      t_exhibition:GetPlayerProfileByUin(archiveWorldDesc.realowneruin, function(ret)
        if ret and ret.ret then
          if ret.ret == 1 then
            return
          end
          t_exhibition.setRetToPoolByUin(ret, archiveWorldDesc.realowneruin)
          local profile = ret.profile
          if profile and profile.RoleInfo then
            local playerInfo = {
              NickName = profile.RoleInfo and profile.RoleInfo.NickName or "",
              SkinID = profile.RoleInfo and profile.RoleInfo.SkinID or 0,
              Model = profile.RoleInfo and profile.RoleInfo.Model or 0
            }
            if 0 >= playerInfo.Model then
              playerInfo.Model = 2
            end
            HeadCtrl:SetPlayerHeadIcoByUin(self.widgets.headIcon, archiveWorldDesc.realowneruin, playerInfo.Model, playerInfo.SkinID)
          end
        end
      end, nil)
    end
    self.widgets.headFrame:setURL(HeadFrameCtrl:getTexPath(archiveWorldDesc.ownerIconFrame))
  end
  local rolemodel = archiveWorldDesc.realModel
  rolemodel = rolemodel < 0 and rolemodel + 256 or rolemodel
  if rolemodel then
    MapRewardClass:SetHeadIcon("ui/roleicons/" .. rolemodel .. ".png")
  end
  self.widgets.authorMapNums:setText(string.format("%s:%s", GetS(25224), ""))
  GetMapAuthorProducts(archiveWorldDesc.realowneruin, function(msg)
    if tolua.isnull(self.widgets.authorMapNums) then
      return
    end
    local ret = msg and msg.ret or -1
    if ret == 0 then
      self.widgets.authorMapNums:setText(string.format("%s:%s", GetS(25224), #msg.list))
    elseif 0 < ret then
    end
  end)
end

function ArchiveInfoDetailView:SetFollowButtonState(bCanFollow, isSelf)
  local itemCfg = {
    node = self.widgets.btnFollow,
    stateSrc = {
      GetS(4738),
      GetS(25238)
    }
  }
  local title = itemCfg.node:getChild("title")
  local index = bCanFollow and 1 or 2
  title:setText(itemCfg.stateSrc[index])
  local ctrl = itemCfg.node:getController("followStatus")
  local ctrlIndex = bCanFollow and 1 or 0
  ctrl:setSelectedIndex(ctrlIndex)
  self.widgets.btnFollow:setVisible(not isSelf)
end

function ArchiveInfoDetailView:SetMapOperateDetail(index, value, state, titleText)
  local cfgs = {
    {
      node = self.widgets.shareWidget,
      title = GetS(1070),
      stateSrc = {
        "ui://umialctamwqi28"
      }
    }
  }
  local itemCfg = cfgs[index]
  if not itemCfg then
    return
  end
  local loader = itemCfg.node:getChildByPath("button.loader")
  local title = itemCfg.node:getChild("title")
  loader:setURL(itemCfg.stateSrc[state or 1])
  local txt = (titleText or itemCfg.title) .. " " .. self:TransToTenThousand(value)
  title:setText(txt)
end

function ArchiveInfoDetailView:SetMapDetail(index, value)
  local cfgs = {
    {
      node = self.widgets.playedCount,
      icon = "ui://umialctamwqi2a",
      title = GetS(28956)
    },
    {
      node = self.widgets.onlineCount,
      icon = "ui://umialctamwqi2h",
      title = GetS(28963)
    },
    {
      node = self.widgets.mapType,
      icon = "ui://umialctamwqi2g",
      title = GetS(25751)
    },
    {
      node = self.widgets.updateTime,
      icon = "ui://umialctamwqi2n",
      title = GetS(25227)
    }
  }
  local cfgsTemplate = {
    {
      node = self.widgets.playedCount,
      icon = "ui://umialctamwqi2a",
      title = GetS(55398)
    },
    {
      node = self.widgets.onlineCount,
      icon = "ui://umialctamwqi38",
      title = GetS(3845)
    },
    {
      node = self.widgets.mapType,
      icon = "ui://umialctamwqi2g",
      title = GetS(25751)
    },
    {
      node = self.widgets.updateTime,
      icon = "ui://umialctamwqi2n",
      title = GetS(25227)
    }
  }
  local itemCfg = cfgsTemplate[index]
  if self.mapDetailType == self.define.mapDetailType.miniGame then
    itemCfg = cfgs[index]
  end
  if not itemCfg then
    return
  end
  local w_loader = itemCfg.node:getChild("loader")
  local w_title = itemCfg.node:getChild("title")
  local w_value = itemCfg.node:getChild("value")
  w_loader:setURL(itemCfg.icon)
  w_title:setText(itemCfg.title)
  w_value:setText(value)
  if index == 3 then
    GetInst("MapKindMgr"):ShowKind(value, 1, 1, nil, w_value)
  end
end

function ArchiveInfoDetailView:SetTemplateTime(time)
  local strcount = ""
  if 10000 < time then
    strcount = string.format("%0.1f", time / 10000) .. GetS(3841)
  else
    strcount = time
  end
  self:SetMapDetail(1, strcount)
end

function ArchiveInfoDetailView:SetDownloadCount(count)
  local strcount = ""
  if 10000 < count then
    strcount = string.format("%0.1f", count / 10000) .. GetS(3841)
  else
    strcount = count
  end
  self:SetMapDetail(2, strcount)
end

function ArchiveInfoDetailView:SetMapPlayedCount(count)
  local strcount = ""
  if 10000 < count then
    strcount = string.format("%0.1f", count / 10000) .. GetS(3841)
  else
    strcount = count
  end
  self:SetMapDetail(1, strcount)
end

function ArchiveInfoDetailView:SetMapPlayingCount(count)
  self:SetMapDetail(2, count)
end

function ArchiveInfoDetailView:SetMapType(sType)
  self:SetMapDetail(3, sType)
end

function ArchiveInfoDetailView:SetMapUpGradeTime(time)
  time = tonumber(time) or 0
  if time <= 0 then
    time = 1514788349
  end
  local sTime = os.date("%Y-%m-%d", time)
  self:SetMapDetail(4, sTime)
end

function ArchiveInfoDetailView:SetMapLikeCount(nLike, nDislike)
  local totleCount = nLike + nDislike
  local percent = 0
  if totleCount == 0 then
  else
    percent = nLike / totleCount
  end
  percent = string.format("%.3f", percent)
  percent = tonumber(percent) * 100
  local level = 1
  if 95 <= percent then
    level = 4
  elseif 60 <= percent then
    level = 3
  elseif 20 <= percent then
    level = 2
  else
    level = 1
    if totleCount == 0 then
      level = 4
    end
  end
  local colorCfg = {
    {
      icon = "icon_praise_red",
      color = {
        r = 239,
        g = 45,
        b = 45
      }
    },
    {
      icon = "icon_praise_orange",
      color = {
        r = 243,
        g = 109,
        b = 0
      }
    },
    {
      icon = "icon_praise_yellow",
      color = {
        r = 255,
        g = 168,
        b = 0
      }
    },
    {
      icon = "icon_praise_green",
      color = {
        r = 10,
        g = 170,
        b = 26
      }
    }
  }
  self.widgets.iconLoader:setURL("ui://ArchiveInfoDetail/texture/" .. colorCfg[level].icon)
  self.widgets.percent:setText(percent .. "%")
  self.widgets.percent:setColor(colorCfg[level].color)
  self.widgets.percentText:setColor(colorCfg[level].color)
  self.widgets.lkeNum:setText(GetS(25269, nLike))
end

function ArchiveInfoDetailView:SetMapLikeButtonStatus(bLike, bDislike)
  local like_loader = self.widgets.likeBtn:getChild("icon")
  local path = bLike and "ui://umialctamwqi2o" or "ui://umialctamwqi2d"
  like_loader:setURL(path)
  like_loader:setScaleY(bLike and 1 or -1)
  local dis_loader = self.widgets.dislikeBtn:getChild("icon")
  local path = bDislike and "ui://umialctamwqi25" or "ui://umialctamwqi2d"
  dis_loader:setURL(path)
end

function ArchiveInfoDetailView:SetDownloadInfo(data)
  local touchEnable = true
  local downProgressText = self.widgets.detailViewInteractRm2_downloadWidget:getChild("progressText")
  local iconLoader = self.widgets.detailViewInteractRm2_downloadBtn:getChild("loader")
  iconLoader:setVisible(true)
  downProgressText:setText("")
  if data.isCloudServer then
    self:SetMapOperateDetail(1, "", 3, "\230\151\160\233\156\128\n\228\184\139\232\189\189")
    touchEnable = false
  elseif data.type == DOWNBTN_ENTERWORLD then
    self:SetMapOperateDetail(1, self:TransToTenThousand(data.downloadCount), 2, GetS(16119))
    touchEnable = false
  elseif data.type == DOWNBTN_DOWNLOAD then
    if data.isUpdateType then
      self:SetMapOperateDetail(1, data.mapSize .. "M", 1, GetS(32045))
    else
      self:SetMapOperateDetail(1, data.mapSize .. "M", 1)
    end
  elseif data.downloadType then
    if data.downloadType == 4 then
      self:SetMapOperateDetail(1, data.mapSize .. "M")
      iconLoader:setVisible(false)
      downProgressText:setText("" .. data.progress .. "%")
    elseif data.downloadType == 5 then
      self:SetMapOperateDetail(1, data.mapSize .. "M", 5)
    elseif data.downloadType == 6 then
      self:SetMapOperateDetail(1, data.mapSize .. "M", 4)
    end
  end
  if not touchEnable then
    self.widgets.detailViewInteractRm2_downloadBtn:setGrayed(true)
    self.widgets.detailViewInteractRm2_downloadBtn:setTouchable(false)
  end
end

function ArchiveInfoDetailView:SetMapSize(mapSize)
  local mapSizeText = self.widgets.downloadBtn2:getChild("mapSize")
  if mapSize then
    mapSizeText:setVisible(true)
    mapSizeText:setText("(" .. mapSize .. "M)")
  else
    mapSizeText:setVisible(false)
  end
end

function ArchiveInfoDetailView:SetMapDownloadProgress(progress)
  local ctrlState = (progress == 0 or progress == 100) and 0 or 1
  local createRoom_ctrl = self.widgets.createRoomBtn:getController("progress")
  createRoom_ctrl:setSelectedIndex(ctrlState)
  local createRoom_progress = self.widgets.createRoomBtn:getChild("progress")
  local downloadBtn2_ctrl = self.widgets.downloadBtn2:getController("progress")
  downloadBtn2_ctrl:setSelectedIndex(ctrlState)
  local downloadBtn2_progress = self.widgets.downloadBtn2:getChild("progress")
  if ctrlState == 1 then
    createRoom_progress:setValue(progress)
    downloadBtn2_progress:setValue(progress)
  end
end

function ArchiveInfoDetailView:SetMapShareInfo(count)
  self:SetMapOperateDetail(1, self:TransToTenThousand(count))
end

function ArchiveInfoDetailView:SetButtonSelfPlayTitle(idx, bUpdate)
  if bUpdate then
    idx = 0
  end
  idx = idx or 0
  local startBtnCfg = {
    [1] = GetS(3840),
    [2] = GetS(434)
  }
  if idx == 0 then
    self.widgets.selfPlayBtn:setTitle(GetS(3767))
  else
    self.widgets.selfPlayBtn:setTitle(startBtnCfg[idx])
  end
  local ctrl = self.widgets.selfPlayBtn:getController("downloadStatus")
  ctrl:setSelectedIndex(idx)
end

function ArchiveInfoDetailView:SetButtonOnlinePlayTitle()
  self.widgets.linkOnlineBtn:setTitle(GetS(28810))
end

function ArchiveInfoDetailView:SetRoomListButtonSelfPlayTitle(idx)
  if self.isCloudServerMode then
    self.widgets.createRoomBtn:setVisible(false)
  else
    self.widgets.createRoomBtn:setVisible(true)
    idx = idx or 0
    local startBtnCfg = {
      [0] = GetS(28809),
      [1] = GetS(3840),
      [2] = GetS(434)
    }
    self.widgets.createRoomBtn:setTitle(startBtnCfg[idx])
    local ctrl = self.widgets.createRoomBtn:getController("downloadStatus")
    ctrl:setSelectedIndex(idx or 0)
  end
end

function ArchiveInfoDetailView:SetRoomListButtonOnlinePlayTitle()
  self.widgets.quickJoinBtn:setTitle(GetS(55399))
end

function ArchiveInfoDetailView:SetMapTags(count)
  if self.widgets.tagList then
    self.widgets.tagList:setVirtual()
    self.widgets.tagList:setNumItems(count)
  end
end

function ArchiveInfoDetailView:OnMapTagListItemRender(idx, sender, itemData)
  sender = tolua.cast(sender, "miniui.GComponent")
  local interface = GetInst("MapBindTagsInterface")
  local isOfficial = interface:IsOfficial(itemData)
  local isActivity = interface:IsActivity(itemData)
  local oriContent = itemData.content or ""
  local ctl = sender:getController("tagType")
  local text = sender:getChild("text")
  ctl:setSelectedIndex(isActivity and 1 or 0)
  if isOfficial then
    oriContent = "<img src='ui://umialctamwqi3r'>" .. oriContent
  end
  text:setText(oriContent)
end

function ArchiveInfoDetailView:SetMapRooms(count)
  if self.widgets.roomList then
    self.widgets.roomList:setVirtual()
    self.widgets.roomList:setNumItems(count)
  end
end

function ArchiveInfoDetailView:RoomItemRenderer(idx, sender, itemdata)
  sender = tolua.cast(sender, "miniui.GComponent")
  local lockCtl = sender:getController("lockStatus")
  lockCtl:setSelectedIndex(itemdata.passWord or 0)
  local roomTypeCtl = sender:getController("roomType")
  roomTypeCtl:setSelectedIndex(AllRoomManager.RoomType.Normal == itemdata.roomType and 0 or 1)
  local roomName = sender:getChild("roomName")
  local nameStr = itemdata.roomName
  local strlen, bdef = getStringLength(nameStr, 36)
  if bdef then
    nameStr = string.sub(nameStr, 1, strlen) .. "..."
  end
  roomName:setText(nameStr)
  local hostName = sender:getChild("hostName")
  G_VipNamePreFixEntrency(hostName, itemdata.hostUin, ReplaceFilterString(itemdata.hostName), {
    r = 121,
    g = 169,
    b = 179
  })
  local playerCount = sender:getChild("playerCount")
  playerCount:setText(itemdata.curPlayerNum .. "/" .. itemdata.maxPlayerNum)
end

function ArchiveInfoDetailView:SetTopTagsInfo(list)
  if self.widgets.mapTagsList then
    self.widgets.mapTagsList:setVirtual()
    self.widgets.mapTagsList:setNumItems(#list)
  end
end

function ArchiveInfoDetailView:MapTagsListRender(idx, sender, itemdata)
  sender = tolua.cast(sender, "miniui.GComponent")
  local text = sender:getChild("text")
  text:setText(itemdata.text)
end

function ArchiveInfoDetailView:MapExpandTouch()
  local ctrl = self.widgets.expandwidget:getController("expandCtrl")
  local curIndex = ctrl:getSelectedIndex()
  ctrl:setSelectedIndex(curIndex == 0 and 1 or 0)
end

function ArchiveInfoDetailView:SetMapCommentBtn(param)
  if not param then
    return
  end
  local commentCtrl = self.widgets.expandView:getController("commentCtrl")
  local openCtrl = self.widgets.expandView:getController("openCtrl")
  commentCtrl:setSelectedIndex(param.comOper and 1 or 0)
  openCtrl:setSelectedIndex(param.comOpenStat and 1 or 0)
end

function ArchiveInfoDetailView:TransToTenThousand(count)
  if count == nil then
    return
  end
  local count = tonumber(count)
  if 10000 <= count then
    count = string.format("%.1f", count / 10000) .. GetS(3841)
  end
  return count
end

function ArchiveInfoDetailView:SetMapRank(count)
  if 0 < count then
    self.widgets.playerController:setSelectedIndex(1)
  else
    self.widgets.playerController:setSelectedIndex(0)
  end
  if self.widgets.rankList then
    self.widgets.rankList:setVirtual()
    self.widgets.rankList:setNumItems(count)
    self.widgets.rankList:getScrollPane():scrollTop(false)
  end
end

function ArchiveInfoDetailView:GetSubNickName(name, sublen)
  if not name then
    return
  end
  local length = 0
  for i = 1, sublen do
    local curByte = string.byte(name, i)
    if not curByte then
      return string.sub(name, 1, length)
    end
    if 0 < curByte and curByte <= 127 then
      length = length + 1
    elseif 192 <= curByte and curByte < 223 then
      length = length + 2
    elseif 224 <= curByte and curByte < 239 then
      length = length + 3
    elseif 240 <= curByte and curByte <= 247 then
      length = length + 4
    end
    if sublen <= length then
      break
    end
  end
  local subName = string.sub(name, 1, length)
  return subName
end

function ArchiveInfoDetailView:SetUserInfo(icon, border, nickName, realowneruin)
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      
      local function pcallFunction()
        local curUin = icon:getCustomData()
        if curUin ~= realowneruin then
          return
        end
        t_exhibition.setRetToPoolByUin(ret, realowneruin)
        local profile = ret.profile
        if profile then
          local playerInfo = {}
          if profile.RoleInfo then
            playerInfo.NickName = profile.RoleInfo.NickName or ""
            playerInfo.SkinID = profile.RoleInfo.SkinID or 0
            playerInfo.Model = profile.RoleInfo.Model or 0
            if 0 >= playerInfo.Model then
              playerInfo.Model = 2
            end
          end
          HeadCtrl:SetPlayerHeadIcoByUin(icon, realowneruin, playerInfo.Model, playerInfo.SkinID)
          if border then
            local image = PEC_GetHeadFrameName(profile.head_frame_id)
            border:setURL(image)
          end
          if nickName then
            local text_name = playerInfo.NickName or ""
            nickName:setText(text_name)
            G_VipNamePreFixEntrency(nickName, realowneruin, ReplaceFilterString(text_name), {
              r = 121,
              g = 169,
              b = 179
            })
          end
        end
      end
      
      pcall(pcallFunction)
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(realowneruin, callBack, nil)
end

function ArchiveInfoDetailView:RenderUserInfo(uin, sender)
  local headBkg = sender:getChild("headBkg")
  local headframe = headBkg:getChild("m2_headFrame")
  local headicon = headBkg:getChild("m2_headIcon")
  local nickName = sender:getChild("m2_nickName")
  uin = tonumber(uin or AccountManager:getUin())
  headicon:setCustomData(uin)
  headframe:setCustomData(uin)
  self:SetUserInfo(headicon, headframe, nickName, uin)
end

function ArchiveInfoDetailView:OnRankListItemRender(idx, sender, itemdata, select_idx, creator_data)
  sender = tolua.cast(sender, "miniui.GComponent")
  sender:setCustomData(idx)
  local rank_select = sender:getChild("m2_select")
  if idx == select_idx then
    rank_select:setVisible(true)
  else
    rank_select:setVisible(false)
  end
  local index = itemdata.index or idx + 1
  local text_rank = sender:getChild("text_rank")
  text_rank:setText(index)
  local loader_tag = sender:getChild("loader_tag")
  if index <= 3 and 0 < index then
    loader_tag:setVisible(true)
    loader_tag:setURL("ui://ArchiveInfoDetail/" .. "icon_top" .. index)
  else
    loader_tag:setVisible(false)
  end
  local uin = itemdata.uin
  local playerController = sender:getController("c1")
  if uin then
    playerController:setSelectedIndex(0)
    self:RenderUserInfo(uin, sender)
    local score = sender:getChild("m2_score")
    local value = itemdata.value or 0
    local str_type = self:GetShowStrType(creator_data)
    local show_type = tonumber(creator_data.show_type or 0)
    if show_type == 3 then
      local str_time = self:FormatTime2Tb(value)
      score:setText(GetS(181018) .. "\239\188\154" .. str_time)
    else
      score:setText(GetS(181018) .. "\239\188\154" .. value .. str_type)
    end
  else
    playerController:setSelectedIndex(1)
  end
end

function ArchiveInfoDetailView:FormatTime2Tb(time)
  if time and 0 <= time then
    local tb = {}
    tb.hh = math.floor(time / 3600)
    tb.mm = math.floor(time / 60) % 60
    tb.ss = math.floor(time % 60)
    local str_time = string.format("%02s:%02s:%02s", tb.hh, tb.mm, tb.ss)
    return str_time
  end
end

function ArchiveInfoDetailView:GetShowStrType(creator_data)
  local show_type = 0
  local str_type = ""
  if creator_data then
    show_type = tonumber(creator_data.show_type or 0)
    str_type = creator_data.unit or ""
  end
  local str_list = {
    181017,
    502,
    559
  }
  if 0 < show_type and show_type <= 3 then
    str_type = GetS(str_list[show_type]) or ""
  end
  return str_type
end

function ArchiveInfoDetailView:OnRankSelf(itemdata, creator_data)
  local sender = tolua.cast(self.widgets.rankSelf, "miniui.GComponent")
  local index = itemdata.index or 0
  local text_rank = sender:getChild("text_rank")
  text_rank:setText(index)
  local loader_tag = sender:getChild("loader_tag")
  if index <= 3 and 0 < index then
    loader_tag:setVisible(true)
    loader_tag:setURL("ui://ArchiveInfoDetail/" .. "icon_top" .. index)
  else
    loader_tag:setVisible(false)
  end
  if 100 < index then
    text_rank:setText(GetS(181019))
  elseif index <= 0 then
    text_rank:setText(GetS(181020))
  end
  local uin = itemdata.uin or AccountManager:getUin()
  self:RenderUserInfo(uin, sender)
  local score = sender:getChild("m2_score")
  if index <= 0 then
    score:setText(GetS(181021))
  else
    local value = itemdata.value or 0
    local str_type = self:GetShowStrType(creator_data)
    local show_type = tonumber(creator_data.show_type or 0)
    if show_type == 3 then
      local str_time = self:FormatTime2Tb(value)
      score:setText(GetS(181022) .. "\239\188\154" .. str_time)
    else
      score:setText(GetS(181022) .. "\239\188\154" .. value .. str_type)
    end
  end
end

function ArchiveInfoDetailView:OnRankSelfSelect(isSelect)
  local sender = tolua.cast(self.widgets.rankSelf, "miniui.GComponent")
  local m2_select = sender:getChild("m2_select")
  if isSelect then
    m2_select:setVisible(true)
  else
    m2_select:setVisible(false)
  end
end

function ArchiveInfoDetailView:showAvatarView(uin)
  GetInst("RankDataManager"):updatePlayerActorBody(uin, function(uin, actorBody, name, gender, type)
    self:detachAvatarView()
    self.uin2ActorBody = {
      actor = actorBody,
      uin = uin,
      name = name,
      gender = gender,
      type = type
    }
    self:ShowMode(actorBody)
  end)
end

function ArchiveInfoDetailView:ShowMode(actorBody)
  if actorBody then
    if not self.widgets.avatarLoader.getOrInitModelView then
      return
    end
    local modelView = self.widgets.avatarLoader:getOrInitModelView()
    if modelView then
      modelView:attachActorBody(actorBody.actor, 0, false)
      modelView:setCameraWidthFov(30)
      modelView:setCameraLookAt(0, 220, -1200, 0, 128, 0)
      modelView:setActorPosition(0, 50, -560)
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelView:attachActorBody(self.uin2ActorBody.actor, 0, false)
      else
        self.uin2ActorBody.actor:attachUIModelView(modelView, 0, false)
      end
      self.uin2ActorBody.actor:setScale(1.1)
    end
    self.widgets.img_avatar:setVisible(false)
  end
end

function ArchiveInfoDetailView:detachAvatarView()
  local modelView = self.widgets.avatarLoader:getOrInitModelView()
  if self.uin2ActorBody and not tolua.isnull(self.uin2ActorBody.actor) then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:detachActorBody(self.uin2ActorBody.actor)
    else
      self.uin2ActorBody.actor:detachUIModelView(modelView)
    end
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.uin2ActorBody.actor)
  end
  self.uin2ActorBody = nil
  self.widgets.img_avatar:setVisible(true)
end

function ArchiveInfoDetailView:Reset()
  if self.isFromActivity then
    ShowFromeDetailView = true
    getglobal("ActivityMainFrame"):Show()
    ENABLE_REFRESH_MAP = false
    getglobal("RecommendMapFrame"):Show()
  end
end

function ArchiveInfoDetailView:UpdateDetailViewOpBtnStatue(mapDetailType, mapExit)
  local con = self.widgets.detailView:getController("mapStatus")
  if mapDetailType == self.define.mapDetailType.miniGame then
    con:setSelectedIndex(0)
  elseif mapExit then
    con:setSelectedIndex(2)
  else
    con:setSelectedIndex(1)
  end
end

function ArchiveInfoDetailView:GetFrameLevel()
  return self.curFrameLevel
end

function ArchiveInfoDetailView:SetFrameLevel(level)
  self.curFrameLevel = tonumber(level) or self.curFrameLevel
  if not tolua.isnull(self.root) then
    self.root:SetFrameLevel(self.curFrameLevel)
  end
end
