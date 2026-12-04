local IceFieldHomePageView = Class("IceFieldHomePageView", ClassList.UIBaseView)

function IceFieldHomePageView:Create(param)
  return ClassList.IceFieldHomePageView.new(param)
end

function IceFieldHomePageView:Init(param)
  self.super:Init(param)
end

function IceFieldHomePageView:InitView()
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(99)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.widgets.loader_bg01:setURL("ui/mobile/texture0/bigtex/bg_night_background.jpg")
  self.widgets.btn_play:setVisible(false)
  local now = getServerTime()
  local cfgs = GetInst("IceFieldHomePageInterface"):GetCfgs()
  if cfgs and now >= cfgs.anchorStartTime / 1000 and now <= cfgs.anchorEndTime / 1000 then
    self.widgets.btn_play:setVisible(true)
    standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "WithLiveStreamer", "view")
  end
  self.asyncTk = gen_gid()
  self.widgets.btn_how:getController("c1"):setSelectedIndex(0)
  self.widgets.btn_task:getController("c1"):setSelectedIndex(1)
  self.widgets.btn_award:getController("c1"):setSelectedIndex(2)
end

function IceFieldHomePageView:RefreshView()
  if GetInst("MiniUIManager"):IsShown("IceFieldHomePageAutoGen") then
    local datas = GetInst("IceFieldHomePageData"):GetUserDatas()
    local cfg = GetInst("IceFieldHomePageInterface"):GetCfgs()
    self.widgets.list_awardAwardList:setNumItems(#cfg.exchange_cfg)
    self:RefreshCoin()
    local timeStr = GetInst("IceFieldHomePageInterface"):GetActTime()
    self.widgets.title_time:setText(string.format("\230\180\187\229\138\168\230\151\182\233\151\180\239\188\154[color=#f1fbfb]%s[/color]", timeStr))
  end
end

function IceFieldHomePageView:RefreshCoin()
  local datas = GetInst("IceFieldHomePageData"):GetUserDatas()
  self.widgets.tab_iceTitle_number:setText(datas.exchange_num)
end

function IceFieldHomePageView:RefreshMainRedPoint()
  local bigTabRed1 = GetInst("IceFieldHomePageRedPointCtrl"):CheckBigTabRed(1)
  self:SetBigTabRed(1, bigTabRed1)
  local bigTabRed2 = GetInst("IceFieldHomePageRedPointCtrl"):CheckBigTabRed(2)
  self:SetBigTabRed(2, bigTabRed2)
end

function IceFieldHomePageView:SetBigTabRed(idx, isShow)
  local redPoint
  if idx == 1 then
    redPoint = self.root:getChild("red_how")
  else
    redPoint = self.root:getChild("red_task")
  end
  redPoint:setVisible(isShow)
end

function IceFieldHomePageView:SetTaskListNum(num)
  self.widgets.list_taskTasklist:setNumItems(num)
end

function IceFieldHomePageView:RefreshArchivesView(archives)
  local num = #archives
  self.widgets.list_mapMaplist1:setNumItems(num)
  if 0 < num then
    self.root:getChild("list_map"):getController("mapListEmpty"):setSelectedIndex(0)
  else
    self.root:getChild("list_map"):getController("mapListEmpty"):setSelectedIndex(1)
  end
end

function IceFieldHomePageView:GetCurArchivesViewShowIndex()
  return self.root:getChild("list_map"):getController("mapListEmpty"):getSelectedIndex()
end

function IceFieldHomePageView:ShowNoRoomTips(isShow)
  local img_clean_room = self.root:getChildByPath("list_map.img_clean_room")
  img_clean_room:setVisible(isShow)
end

function IceFieldHomePageView:SetMapEnterBtnStatus(status)
  if status == 1 then
    self.widgets.list_mapBtn_begin:setVisible(true)
    self.widgets.list_mapBtn_moreRoom:setVisible(false)
  else
    self.widgets.list_mapBtn_begin:setVisible(false)
    self.widgets.list_mapBtn_moreRoom:setVisible(true)
  end
end

function IceFieldHomePageView:List_mapMaplist2ItemRenderer(comp, idx, obj, room, playerInfo)
  local item = tolua.cast(obj, "miniui.GComponent")
  local title_mapname = item:getChild("title_mapname")
  local tag = item:getChild("tag")
  local headIcon = item:getChild("icon")
  local headFrame = item:getChild("headframe")
  local bkg = item:getChild("bkg")
  local name = item:getChild("name")
  local count = item:getChild("count")
  local bolTeam = true
  if room.type == 1 then
  else
    bolTeam = false
  end
  local hostUin = room.uin
  if bolTeam then
    hostUin = tonumber(room.dataLeaderUin)
  else
    hostUin = tonumber(room.uin)
  end
  local hostName = room.nick_name
  local roomName = room.name
  self:BindPlayerItemUin(item, hostUin, room.roomID, idx)
  local roomTypeCtl = item:getController("roomType")
  roomTypeCtl:setSelectedIndex(0)
  title_mapname:setText(roomName)
  count:setText(string.format("%d/%d", room.cur_player, room.max_player))
  name:setText(hostName)
  headIcon:setURL("")
  headFrame:setURL("")
  self:SetObjBindUin(headIcon, hostUin)
  if hostUin then
    bkg:setVisible(true)
    headIcon:setVisible(true)
    local profile = t_exhibition.getRetFromPool(hostUin)
    if profile then
      self:UpdatePlayerHead(headIcon, headFrame, profile.profile, hostUin)
    else
      headIcon:setURL("ui/roleicons/2.png")
      GetInst("TeamupPreSetService"):AutoBatchReqProfile(hostUin, function(ret)
        if not ret or tolua.isnull(headIcon) then
          return
        end
        if self:GetObjBindUin(headIcon) == ret.uin then
          self:UpdatePlayerHead(headIcon, headFrame, ret.profile, hostUin)
        end
      end)
    end
  else
  end
  local isNight = room.xkzy_flag
  local isNightCtl = item:getController("isNight")
  isNightCtl:setSelectedIndex(isNight == 1 and 1 or 0)
end

function IceFieldHomePageView:UpdatePlayerHead(headicon, headframe, profile, uin)
  if not (headicon and headframe) or not uin then
    return
  end
  if profile then
    local modelId = 2
    local skinId = 0
    if profile.RoleInfo then
      modelId = profile.RoleInfo.Model or 0
      skinId = profile.RoleInfo.SkinID or 0
      if modelId <= 0 then
        modelId = 2
      end
    end
    headicon:setVisible(true)
    HeadCtrl:SetPlayerHeadIcoByUin(headicon, uin, modelId, skinId)
    headframe:setVisible(true)
    local image = PEC_GetHeadFrameName(profile.head_frame_id)
    headframe:setURL(image)
  else
    headicon:setURL("ui/roleicons/2.png")
    GetInst("TeamupPreSetService"):AutoBatchReqProfile(uin, function(ret)
      if not ret or tolua.isnull(headicon) then
        return
      end
      if self:GetObjBindUin(headicon) == ret.uin then
        self:UpdatePlayerHead(headicon, headframe, ret.profile, uin)
      end
    end)
  end
end

function IceFieldHomePageView:SetObjBindUin(obj, fromUin)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  customData.__bind_uin = fromUin
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

function IceFieldHomePageView:GetObjBindUin(obj)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  return customData.__bind_uin
end

function IceFieldHomePageView:List_taskTasklistItemRenderer(comp, idx, obj, task, taskCfg)
  local item = tolua.cast(obj, "miniui.GComponent")
  local title_task = item:getChild("title_task")
  local title_number = item:getChild("title_number")
  local btn = item:getChild("btn")
  if taskCfg then
    title_task:setText(taskCfg.name)
    if taskCfg.items[1] then
      title_number:setText(taskCfg.items[1].num)
    end
  end
  if task then
    if task.status == 0 then
      btn:getController("c1"):setSelectedIndex(1)
    elseif task.status == 1 then
      btn:getController("c1"):setSelectedIndex(0)
    elseif task.status == 2 then
      btn:getController("c1"):setSelectedIndex(2)
    end
    if taskCfg.event == GetInst("IceFieldHomePageInterface").eventType.play_map then
      title_task:setText(string.format("%s(%d/%d)", taskCfg.name, task.value / 60, task.target / 60))
    else
      local progress = " (" .. tostring(task.value) .. "/" .. tostring(task.target) .. ")"
      title_task:setText(taskCfg.name .. progress)
    end
  else
    MiniLog("List_taskTasklistItemRenderer No taskData", idx)
    btn:getController("c1"):setSelectedIndex(3)
  end
end

function IceFieldHomePageView:List_awardAwardListItemRenderer(comp, idx, obj, exchange_num)
  local itemNode = tolua.cast(obj, "miniui.GComponent")
  local loader_icon = itemNode:getChild("loader_icon")
  local title_name = itemNode:getChild("title_name")
  local lblPrice = itemNode:getChild("lblPrice")
  local lblBuyLimit = itemNode:getChild("lblBuyLimit")
  local lblTag = itemNode:getChild("lblTag")
  local imgTag = itemNode:getChild("imgTag")
  exchange_num = exchange_num or 0
  local awardCfg = GetInst("IceFieldHomePageInterface"):GetExchangeCfgById(idx)
  if awardCfg then
    MiniLog("IceFieldHomePageView:List_awardAwardListItemRenderer", table.tostring(awardCfg))
    local item = awardCfg.items[1]
    loader_icon:setTexture(MiniuiGetItemIconTexture(item.id))
    local itemDef = ItemDefCsv:get(item.id)
    if itemDef then
      local nameStr = itemDef.Name .. "x" .. tostring(item.num)
      title_name:setText(nameStr)
      local limitStr = GetS(21816) .. tostring(awardCfg.limit - exchange_num) .. "/" .. tostring(awardCfg.limit)
      lblBuyLimit:setText(limitStr)
      local strTag = awardCfg.type_tag or ""
      lblTag:setText(strTag)
      imgTag:setVisible(strTag ~= "")
    end
    lblPrice:setText(awardCfg.score)
  end
end

function IceFieldHomePageView:UpdateAwardItemInfo(itemDef, awardCfg, itemData, limitStr)
  local name = itemDef.Name
  local desc = itemDef.Desc
  local price = awardCfg.score
  local lblItemName = self.widgets.list_awardAward:getChild("lblItemName")
  local lblItemDesc = self.widgets.list_awardAward:getChild("lblItemDesc")
  local lblBuyLimit = self.widgets.list_awardAward:getChild("lblBuyLimit")
  local editBuyNum = self.widgets.list_awardAward:getChild("editBuyNum")
  local btn_buy = self.widgets.list_awardAward:getChild("btn_buy")
  lblItemName:setText(name)
  desc = GenerateUBBStr(desc)
  lblItemDesc:setText(desc)
  lblBuyLimit:setText(limitStr)
  editBuyNum:setText("0")
  if itemData and itemData.desc and itemData.desc ~= "" then
    desc = GenerateUBBStr(itemData.desc)
    lblItemDesc:setText(desc)
  end
  self:ShowRewardItem(itemData.id)
end

function IceFieldHomePageView:UpdateAwardTotalPrice(totalPrice)
  local btn_buy = self.widgets.list_awardAward:getChild("btn_buy")
  btn_buy:getChild("title_number"):setText(tostring(totalPrice))
end

function IceFieldHomePageView:UpdateAwardBuyButtonStatus(status)
  local btn_buy = self.widgets.list_awardAward:getChild("btn_buy")
  btn_buy:getController("c1"):setSelectedIndex(status)
end

function IceFieldHomePageView:TrySetItemThumb(thumbLoader, worldid, fromowid)
  local toolInst = GetInst("GameHallToolInterface")
  local thumbData = toolInst:TryGetArchiveThumbnailPath(worldid, fromowid)
  if thumbData then
    if thumbData.localType then
      thumbLoader:setURL(thumbData.path)
    else
      GetInst("GameHallToolInterface"):DownloadPng(thumbLoader, thumbData.path)
    end
    return true
  else
    thumbLoader:setURL("ui/snap_empty.png")
    return false
  end
end

function IceFieldHomePageView:SetItemWorldName(nameObj, nameStr)
  nameStr = nameStr or "***"
  nameStr = DefMgr:filterString(nameStr, false)
  nameStr = GetInst("GameHallToolInterface"):CutStringByWord(nameStr, 10)
  nameObj:setText(nameStr)
end

function IceFieldHomePageView:IsMapDownloaded(map)
  local button_state = GetMapDownloadBtnState(map)
  if button_state.buttontype == DOWNBTN_ENTERWORLD then
    return true
  end
  return false
end

function IceFieldHomePageView:List_mapMaplist1ItemRenderer(comp, idx, obj, data)
  local item = tolua.cast(obj, "miniui.GComponent")
  if item == nil then
    return
  end
  local thumbnailLoader = item:getChild("loader_map")
  local stateRichText = item:getChild("title_state")
  local labelRichText = item:getChild("title_type")
  local lbl_playTime = item:getChild("lbl_playTime")
  local nameText = item:getChild("title_mapname")
  local ctrl_type = item:getController("typeCtrl")
  ctrl_type:setSelectedPage("native")
  local lableIcon
  stateRichText:setText("")
  self:SetObjBindOwid(obj, data.fromowid)
  local dataMgrInst = GetInst("NewArchiveLobbyDataManager")
  local oriData = data
  local mapFileSize = 0
  if data.worldid and 0 < data.worldid then
    local worldDesc = AccountManager:findWorldDesc(data.worldid)
    if worldDesc then
      data = dataMgrInst:ParseWorldDescExpendInfo(worldDesc)
      data.oriType = oriData.oriType
      mapFileSize = GetInst("NewArchiveLobbyDataManager"):CalcWorldSizeWithCache(worldDesc, true)
    end
  end
  local thumbSetted = self:TrySetItemThumb(thumbnailLoader, data.worldid, data.fromowid)
  if not thumbSetted and oriData.svrBakBindEx then
    thumbnailLoader:setURL("ui/snap_empty.png")
    local key = tostring(gen_gid())
    thumbnailLoader:setCustomData(key)
    
    local function thumbCb(filePath)
      if not tolua.isnull(thumbnailLoader) and thumbnailLoader:getCustomData() == key and filePath and gFunc_isStdioFileExist(filePath) then
        thumbnailLoader:setURL(filePath)
      end
    end
    
    GetInst("ArchiveServerBackupMgr"):AutoBatchReqSvrBackThumb(oriData.svrBakBindEx.resid, thumbCb)
    mapFileSize = oriData.svrBakBindEx.size
    thumbSetted = true
  end
  self:SetItemWorldName(nameText, data.worldName)
  local gameLabel = data.label or 0
  if gameLabel <= 0 then
    gameLabel = GetLabel2Owtype(data.worldType or 0)
  end
  if oriData.lastPlayStr then
    lbl_playTime:setText(oriData.lastPlayStr)
  end
  local hasSvrBak = false
  if data.fromowid and data.fromowid > 0 then
    hasSvrBak = GetInst("ArchiveServerBackupMgr"):HasSvrBak(data.fromowid, data.bindShareVersion)
  end
  local stateTxt = dataMgrInst:GetStatusTagTxt(data.statusEnum, data.fromowid, hasSvrBak)
  stateRichText:setText(stateTxt)
  local needRefreshByMapInfo = data.worldid == 0 and data.fromowid > 0
  if needRefreshByMapInfo or not thumbSetted then
    local fromowid = data.fromowid
    local worldid = data.worldid
    local curAsyncTk = self.asyncTk
    GetInst("GameHallToolInterface"):AutoBatchReqMapInfo(fromowid, function(mapInfo)
      if not mapInfo or tolua.isnull(obj) or tolua.isnull(self.root) or self.asyncTk ~= curAsyncTk then
        return
      end
      if self:GetObjBindOwid(obj) == mapInfo.owid then
        if not thumbSetted then
          self:TrySetItemThumb(thumbnailLoader, worldid, fromowid)
        end
        if needRefreshByMapInfo then
          if data.oriType ~= dataMgrInst.dataType.native_myself then
            local gameLabel = mapInfo.label
            if gameLabel <= 0 then
              gameLabel = GetLabel2Owtype(mapInfo.worldtype or 0)
            end
            SetRoomTag(lableIcon, labelRichText, gameLabel)
          end
          if not oriData.svrBakBindEx then
            self:SetItemWorldName(nameText, mapInfo.name)
          end
        end
        if not self:IsMapDownloaded(mapInfo) and not tolua.isnull(ctrl_type) then
          ctrl_type:setSelectedPage("none")
        end
      end
    end)
  end
end

function IceFieldHomePageView:SetObjBindOwid(obj, fromowid)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  customData.__bind_owid = fromowid
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

function IceFieldHomePageView:GetObjBindOwid(obj)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  return customData.__bind_owid
end

function IceFieldHomePageView:ResetAsyncTk()
  self.asyncTk = gen_gid()
end

function IceFieldHomePageView:BindPlayerItemUin(itemObj, uin, roomID, idx)
  local customData = itemObj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  customData._bindUin = tonumber(uin)
  customData._bindRoomID = roomID
  customData._bindIdx = idx
  itemObj:setCustomData(customData)
end

function IceFieldHomePageView:BindPlayerItemHead(itemObj, headComp)
  local customData = itemObj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  customData._bindHeadComp = headComp
  itemObj:setCustomData(customData)
end

function IceFieldHomePageView:UpdateRoomList(playerInfo)
  local cnt = self.widgets.list_mapMaplist2:numChildren()
  for i = 1, cnt do
    local item = self.widgets.list_mapMaplist2:getChildAt(i - 1)
    if item then
      local keydata = item:getCustomData()
      if keydata and keydata._bindHeadComp == 0 and keydata._bindUin == playerInfo.HostUin then
        local headIcon = item:getChild("icon")
        local headFrame = item:getChild("headframe")
        local bkg = item:getChild("bkg")
        HeadCtrl:SetPlayerHeadIcoByUin(headIcon, playerInfo.HostUin, playerInfo.Model, playerInfo.SkinID)
        local frameUrl = HeadFrameCtrl:getTexPath(playerInfo.Frame) or ""
        headFrame:setIcon(frameUrl)
        bkg:setVisible(false)
        self:BindPlayerItemHead(item, 1)
      end
    end
  end
end

function IceFieldHomePageView:RefreshTaskTagButtons(num, keepTaskTabSel)
  local selectNum = 0
  if keepTaskTabSel then
    selectNum = self.widgets.list_taskTaskTab:getSelectedIndex()
  end
  self.widgets.list_taskTaskTab:setNumItems(num)
  self.widgets.list_taskTaskTab:setSelectedIndex(selectNum)
end

function IceFieldHomePageView:SetCoinDescShow(isShow, itemIndex, obj, text)
  self.widgets.list_taskCoinDesc:setVisible(isShow)
  if isShow then
    local cIndex = itemIndex - 1
    local itemList = self.widgets.list_taskTasklist
    local compTask = self.root:getChild("list_task")
    local taskPos = compTask:getPosition()
    local absPos = Helper:convertBoundingBoxToScreen(obj:displayObject())
    MiniLog("IceFieldHomePageView:SwitchCoinDescShow absPos", table.tostring(absPos))
    local offset = {x = -160, y = 90}
    local targetPos = {
      x = absPos.x - taskPos.x + offset.x,
      y = absPos.y - taskPos.y + offset.y
    }
    self.widgets.list_taskCoinDesc:setPosition(targetPos.x, targetPos.y)
    local lblTips = self.widgets.list_taskCoinDesc:getChild("lblTips")
    lblTips:setText(text)
    if self.listTaskCoinDescTimer then
      GetInst("MiniUIScheduler"):unreg(self.listTaskCoinDescTimer)
    end
    self.listTaskCoinDescTimer = nil
    self.listTaskCoinDescTimer = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
      self.widgets.list_taskCoinDesc:setVisible(false)
    end, 2, 0, 0)
  end
end

function IceFieldHomePageView:ShowRewardItem(itemId)
  local itemDef = ItemDefCsv:get(itemId)
  if not itemDef then
    return
  end
  local str = "[img]ui://zou44x2zmg9919m[/img]"
  self.widgets.ShowPanel = self.widgets.list_awardAward:getChild("ShowPanel")
  local ctrl_ShowPanel = self.widgets.ShowPanel:getController("c1")
  local Model3D = self.widgets.ShowPanel:getChild("Model3D")
  local btn_rotate = self.widgets.ShowPanel:getChild("btn_rotate")
  local ItemIcon = self.widgets.ShowPanel:getChild("ItemIcon")
  local ItemName = self.widgets.ShowPanel:getChild("ItemName")
  local LevelTips = self.widgets.ShowPanel:getChild("LevelTips")
  local itemType = itemDef.ShowType
  if itemType == 1 then
    Show3DModelView(Model3D, itemId, 1.2)
    ctrl_ShowPanel:setSelectedIndex(1)
  elseif itemType == 3 then
    Show3DModelView(Model3D, itemId)
    ctrl_ShowPanel:setSelectedIndex(1)
  elseif itemType == 6 then
    Show3DModelView(Model3D, itemId, 0.8)
    ctrl_ShowPanel:setSelectedIndex(1)
  elseif itemType == 9 then
    MiniuiSetItemIcon(itemId, ItemIcon)
    ctrl_ShowPanel:setSelectedIndex(3)
  else
    MiniuiSetItemIcon(itemId, ItemIcon)
    ctrl_ShowPanel:setSelectedIndex(2)
  end
end

function IceFieldHomePageView:UpdateMaxBuyText(curBuyItemNum, maxBuyItemNum)
  local editBuyNum = self.widgets.list_awardAward:getChild("editBuyNum")
  editBuyNum:setText(tostring(curBuyItemNum))
  local btnBuyNumPlus1 = self.widgets.list_awardAward:getChild("btnBuyNumPlus1")
  local btnBuyNumReduce1 = self.widgets.list_awardAward:getChild("btnBuyNumReduce1")
  local btnBuyNumMax = self.widgets.list_awardAward:getChild("btnBuyNumMax")
  self:NumButtonSetGray(btnBuyNumPlus1, false)
  self:NumButtonSetGray(btnBuyNumReduce1, false)
  self:NumButtonSetGray(btnBuyNumMax, false)
  if curBuyItemNum <= 1 then
    self:NumButtonSetGray(btnBuyNumReduce1, true)
  end
  if maxBuyItemNum <= curBuyItemNum then
    self:NumButtonSetGray(btnBuyNumPlus1, true)
    self:NumButtonSetGray(btnBuyNumMax, true)
  end
end

function IceFieldHomePageView:NumButtonSetGray(btn, isGray)
  local ctrl = btn:getController("gray")
  ctrl:setSelectedIndex(isGray and 1 or 0)
end

function IceFieldHomePageView:SetPlayGuideNodeName(idx, str, isRed)
  local name = "btn_playGuide" .. tostring(idx)
  if self.widgets[name] then
    self.widgets[name]:setTitle(str)
    local redNode = self.widgets[name]:getChild("red")
    redNode:setVisible(isRed)
  end
end

function IceFieldHomePageView:MapModulePlayShake()
  local function doCallback(params)
  end
  
  local animationT1 = self.root:getTransition("t0")
  if not animationT1 then
    doCallback(_displayData)
  end
  animationT1.params = {}
  animationT1.timeOutTime = 1
  GetInst("MiniUIComponents"):clearCallback(animationT1, "Transition.play", nil)
  MiniLog("\232\191\155\229\156\186\229\138\168\231\148\187--\230\146\173\230\148\190")
  GetInst("MiniUIComponents"):run(animationT1, "Transition.play", function(obj)
    MiniLog("\232\191\155\229\156\186\229\138\168\231\148\187--\230\146\173\230\148\190\229\174\140\230\136\144")
    doCallback(obj)
  end)
end

function IceFieldHomePageView:SetFastTasteBtnShow(isShow)
  self.widgets.list_mapbtnFastTaste:setVisible(isShow)
end

function IceFieldHomePageView:IsArchiveListShow()
  if self.root:getChildByPath("list_map"):getController("tab"):getSelectedIndex() == 0 then
    return true
  end
end

function IceFieldHomePageView:IsRoomListShow()
  if self.root:getChildByPath("list_map"):getController("tab"):getSelectedIndex() == 1 then
    return true
  end
end
