local TeamupPreSetMainView = Class("TeamupPreSetMainView", ClassList.UIBaseView)

function TeamupPreSetMainView:Create(param)
  return ClassList.TeamupPreSetMainView.new(param)
end

function TeamupPreSetMainView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    local frameLevel = math.max(1501, getglobal("RoomFrame"):GetFrameLevel() + 2)
    self.root:SetFrameLevel(frameLevel)
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function TeamupPreSetMainView:InitView()
  local n26 = self.root:getChild("n26")
  if n26 then
    local offset = UIFrameMgr:GetScreenEdge()
    if 0 < offset then
      local pos = n26:getPosition()
      n26:setPosition(pos.x + offset, pos.y)
    end
  end
  self.widgets.m_changBg = self.root:getChild("m_changBg")
  if self.widgets.m_changBg then
    self.widgets.m_changBg:setVisible(false)
  end
  self.widgets.m_tip = self.root:getChild("m_tip")
  if self.widgets.m_tip then
    self.widgets.m_tip:setVisible(false)
  end
  self.widgets.m_btns = self.root:getChild("m_btns")
  self.widgets.m_SearchUi = self.root:getChild("m_SearchUi")
  self.widgets.m_SearchUi:setVisible(false)
  self.widgets.sUi_top = self.widgets.m_SearchUi:getChild("sUi_top")
  self.widgets.sUi_inputSearch = self.widgets.sUi_top:getChild("sUi_inputSearch")
  self.widgets.sUi_noContentTip = self.widgets.m_SearchUi:getChild("sUi_tip")
  self.widgets.sUi_noContentTip:setVisible(false)
  if self.widgets.sUi_inputSearch then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.sUi_inputSearch, UIEventType_TextChange, function(obj, context)
      self:onSearchInputTextChange(context)
    end)
  end
  if self.widgets.m_SearchUiSUi_topSUi_deleteSearch then
    self.widgets.m_SearchUiSUi_topSUi_deleteSearch:setVisible(false)
  end
  self.widgets.m_SearchUiSUi_topSUi_deleteSearch:setVisible(false)
  self.widgets.m_listTeam:removeChildren()
  self:RefreshFaceGameView()
end

function TeamupPreSetMainView:setCreateTeamName(name)
  if self.widgets.cUi_inputTeamName then
    self.widgets.cUi_inputTeamName:setText(name)
  end
end

function TeamupPreSetMainView:onSearchInputTextChange(context)
  if self.widgets.m_SearchUiSUi_topSUi_deleteSearch then
    local text = self.widgets.sUi_inputSearch:getText()
    self.widgets.m_SearchUiSUi_topSUi_deleteSearch:setVisible(text ~= "")
  end
end

function TeamupPreSetMainView:setSearchUiVisable(visable)
  if self.widgets.m_SearchUi then
    self.widgets.m_SearchUi:setVisible(visable)
    if visable then
      self.widgets.sUi_inputSearch:setText("")
      self.widgets.m_SearchUiSUi_topSUi_deleteSearch:setVisible(false)
      self.widgets.m_SearchUiSUi_list:removeChildren()
      self.widgets.sUi_noContentTip:setVisible(false)
    end
  end
end

function TeamupPreSetMainView:deleteSearchWord()
  if self.widgets.sUi_inputSearch then
    self.widgets.sUi_inputSearch:setText("")
  end
  if self.widgets.m_SearchUiSUi_topSUi_deleteSearch then
    self.widgets.m_SearchUiSUi_topSUi_deleteSearch:setVisible(false)
  end
  if self.widgets.sUi_noContentTip then
    self.widgets.sUi_noContentTip:setVisible(false)
  end
end

function TeamupPreSetMainView:refreshTeamList(teamListData)
  if self.widgets.m_listTeam then
    self.widgets.m_listTeam:removeChildren()
    if teamListData and #teamListData == 0 then
      if self.widgets.m_changBg then
        self.widgets.m_changBg:setVisible(false)
      end
      if self.widgets.m_tip then
        self.widgets.m_tip:setVisible(true)
      end
      if self.widgets.m_btns then
        self.widgets.m_btns:setVisible(false)
      end
      return
    end
    if self.widgets.m_tip then
      self.widgets.m_tip:setVisible(false)
    end
    if self.widgets.m_changBg then
      self.widgets.m_changBg:setVisible(true)
    end
    if self.widgets.m_btns then
      self.widgets.m_btns:setVisible(true)
    end
    local extraData = {
      slot = {},
      dataLeaderUin = {},
      dataTeamId = {}
    }
    for index, val in ipairs(teamListData) do
      self:showTheViewByData(1, index, val)
      table.insert(extraData.slot, index)
      table.insert(extraData.dataLeaderUin, val.dataLeaderUin)
      table.insert(extraData.dataTeamId, val.dataTeamId)
    end
    local slot = table.concat(extraData.slot, ",")
    local standby1 = table.concat(extraData.dataLeaderUin, ",")
    local standby2 = table.concat(extraData.dataTeamId, ",")
    standReportEvent("1007", "TEAM_LIST", "TeamCard", "view", {
      slot = slot,
      standby1 = standby1,
      standby2 = standby2
    })
  end
end

function TeamupPreSetMainView:refreshSearchTeamList(searchTeamListData)
  if self.widgets.m_SearchUiSUi_list then
    self.widgets.m_SearchUiSUi_list:removeChildren()
    if searchTeamListData == nil then
      self.widgets.sUi_noContentTip:setVisible(true)
      return
    end
    self.widgets.sUi_noContentTip:setVisible(false)
    self:showTheViewByData(2, 1, searchTeamListData)
    standReportEvent("1007", "SEARCH_RESULT", "TeamCard", "view", {
      standby1 = searchTeamListData.dataLeaderUin,
      standby2 = searchTeamListData.dataTeamId
    })
  end
end

function TeamupPreSetMainView:UpdateTeamList(info)
  if not info then
    return
  end
  local updateTeamId = tonumber(info.id)
  local updateMember = info.membernum
  local updateMemberMax = info.member_max
  if not (updateTeamId and updateMember) or not updateMemberMax then
    return
  end
  local list = self.widgets.m_listTeam
  local allNum = list:numChildren()
  for i = 1, allNum do
    local nodeItem = list:getChildAt(i - 1)
    if nodeItem then
      local teamId = tonumber(nodeItem:getName())
      if teamId and teamId == updateTeamId then
        local teamData = {}
        teamData.dataTeamId = updateTeamId
        teamData.dataLeaderUin = info.leader_uin
        teamData.dataMemberUins = info.member_uins
        teamData.dataCurNum = updateMember
        teamData.dataAllNum = updateMemberMax
        teamData.dataLabelName = info.labelname
        teamData.dataWorldType = info.worldtype
        teamData.dataLabel = info.label
        self:UpdateItemExtInfo(nodeItem, teamData)
        break
      end
    end
  end
end

function TeamupPreSetMainView:UpdatePlayerHead(headicon, headframe, profile, uin)
  if not (headicon and headframe and profile) or not uin then
    return
  end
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
end

function TeamupPreSetMainView:getLeaderName(leaderUin, leaderName)
  if not leaderName then
    local leaderInfo = t_exhibition.getRetFromPool(leaderUin) or {}
    local profile = leaderInfo.profile
    if profile then
      leaderName = profile.RoleInfo and profile.RoleInfo.NickName or ""
    else
      leaderName = ""
    end
  end
  return DefMgr:filterString(leaderName)
end

function TeamupPreSetMainView:UpdateLeaderName(item, leaderUin, leaderName)
  if not (item and leaderUin) or not leaderName then
    return
  end
  local txtLeaderName = item:getChild("txtLeaderName")
  if not txtLeaderName then
    return
  end
  local nameStr = Utf8StringSub(ReplaceFilterString(leaderName), 12)
  local hexcolor = converRGB2Hex(txtLeaderName:getColor())
  local txt = nameStr .. "[color=#" .. hexcolor .. "]( " .. leaderUin .. " )[/color]"
  G_VipNamePreFixEntrency(txtLeaderName, leaderUin, txt, txtLeaderName:getColor())
end

function TeamupPreSetMainView:UpdateItemExtInfo(item, teamData)
  if not item or not teamData then
    return
  end
  local dataTeamId = tonumber(teamData.dataTeamId)
  local dataLeaderUin = tonumber(teamData.dataLeaderUin)
  local dataLeaderName = self:getLeaderName(dataLeaderUin, teamData.dataLeaderName)
  local dataMemberUins = teamData.dataMemberUins
  local dataCurNum = teamData.dataCurNum
  local dataAllNum = teamData.dataAllNum
  local dataMapType = teamData.dataLabelName
  local dataWorldType = teamData.dataWorldType
  local dataLabel = teamData.dataLabel
  local itemTeamId = tonumber(item:getName())
  if not (itemTeamId and dataTeamId) or itemTeamId ~= dataTeamId then
    return
  end
  local TxtPlayerNum = item:getChild("TxtPlayerNum")
  if TxtPlayerNum then
    local playerNumStr = "[color=#F6841E]" .. dataCurNum .. "[/color][color=#3D4546]/" .. dataAllNum .. "[/color]"
    TxtPlayerNum:setText(playerNumStr)
  end
  local player0 = item:getChild("player0")
  local leaderProfile = t_exhibition.getRetFromPool(dataLeaderUin) or {}
  local leaderHeadicon = player0:getChild("m2_headIcon")
  local leaderHeadframe = player0:getChild("m2_headFrame")
  self:UpdatePlayerHead(leaderHeadicon, leaderHeadframe, leaderProfile.profile, dataLeaderUin)
  self:UpdateLeaderName(item, dataLeaderUin, dataLeaderName)
  local nameStr = Utf8StringSub(DefMgr:filterString(dataLeaderName), 12)
  local dataTeamName = nameStr .. GetS(26114)
  local TxtTeamTitle = item:getChild("TxtTeamTitle")
  TxtTeamTitle:setText(dataTeamName)
  if dataMemberUins then
    for i, u in ipairs(dataMemberUins) do
      if u == dataLeaderUin then
        table.remove(dataMemberUins, i)
        break
      end
    end
  end
  local memberCnt = dataAllNum - 1
  for i = 1, 5 do
    local playerItem = item:getChild("player" .. i)
    if i > memberCnt then
      playerItem:setVisible(false)
    else
      playerItem:setVisible(true)
      local bkg = playerItem:getChild("bkg")
      local headIcon = playerItem:getChild("m2_headIcon")
      local headFrame = playerItem:getChild("m2_headFrame")
      headIcon:setVisible(false)
      headFrame:setVisible(false)
      local uin
      if dataMemberUins then
        uin = dataMemberUins[i]
      end
      self:SetObjBindUin(headIcon, uin)
      if uin then
        bkg:setVisible(true)
        headIcon:setVisible(true)
        local profile = t_exhibition.getRetFromPool(uin)
        if profile then
          self:UpdatePlayerHead(headIcon, headFrame, profile.profile, uin)
        else
          headIcon:setURL("ui/roleicons/2.png")
          GetInst("TeamupPreSetService"):AutoBatchReqProfile(uin, function(ret)
            if not ret or tolua.isnull(headIcon) then
              return
            end
            if self:GetObjBindUin(headIcon) == ret.uin then
              self:UpdatePlayerHead(headIcon, headFrame, ret.profile, uin)
            end
          end)
        end
      else
        bkg:setVisible(false)
      end
    end
  end
  local mapTypeBkg = item:getChild("mapTypeBkg")
  local mapType = item:getChild("mapType")
  local gameLabel = dataLabel or 8
  if dataWorldType then
    mapTypeBkg:setVisible(true)
    mapType:setVisible(true)
    local mapTypeStr = GetInst("MapKindMgr"):GetKindName(gameLabel, dataWorldType)
    mapType:setText(mapTypeStr)
  else
    mapTypeBkg:setVisible(false)
    mapType:setVisible(false)
  end
end

function TeamupPreSetMainView:showTheViewByData(type, index, val)
  local dataTeamId = val.dataTeamId
  local dataLeaderName = val.dataLeaderName
  local dataLeaderUin = val.dataLeaderUin
  local dataLeaderGender = val.dataLeaderGender
  local item
  if type == 1 then
    item = self.widgets.m_listTeam:addItemFromPool()
  else
    item = self.widgets.m_SearchUiSUi_list:addItemFromPool()
  end
  if not item then
    return
  end
  self:ReAddEventListener(item, UIEventType_Click, function(obj, context)
    if type == 1 then
      standReportEvent("1007", "TEAM_LIST", "TeamCard", "click", {
        slot = index,
        standby1 = dataLeaderUin,
        standby2 = dataTeamId
      })
    elseif type == 2 then
      standReportEvent("1007", "SEARCH_RESULT", "TeamCard", "click", {standby1 = dataLeaderUin, standby2 = dataTeamId})
    end
    self:OnClickItem(dataTeamId, type)
  end)
  local reportPanel = item:getChild("n16")
  reportPanel:setVisible(false)
  local btnReport = reportPanel:getChild("m2_ReportBtn")
  btnReport:setVisible(false)
  self:ReAddEventListener(btnReport, UIEventType_Click, function(obj, context)
    context:stopPropagation()
    local dataTeamName = dataLeaderName .. GetS(26114)
    local tid = GetInst("ReportManager"):GetTidTypeTbl().teamup_name
    GetInst("ReportManager"):OpenReportView({
      tid = tid,
      op_uin = dataLeaderUin,
      team_name = dataTeamName,
      team_id = dataTeamId
    })
    reportPanel:setVisible(false)
  end)
  item:setName(dataTeamId)
  self:UpdateItemExtInfo(item, val)
end

function TeamupPreSetMainView:HideAllReportPanel()
  local function doHideAllReportPanel(list)
    if not list or not list:isVisible() then
      return
    end
    local allNum = list:numChildren()
    for i = 1, allNum do
      local nodeItem = list:getChildAt(i - 1)
      if nodeItem then
        local reportPanel = nodeItem:getChild("n16")
        if reportPanel then
          reportPanel:setVisible(false)
        end
      end
    end
  end
  
  doHideAllReportPanel(self.widgets.m_SearchUiSUi_list)
  doHideAllReportPanel(self.widgets.m_listTeam)
end

function TeamupPreSetMainView:OnClickItem(teamId, type)
  threadpool:work(function()
    local param = {team_id = teamId}
    GetInst("TeamupPreSetService"):ReqJoinTeamSync(param, type)
  end)
end

function TeamupPreSetMainView:reSetFrameSt(gainFocus)
  if self.widgets.sUi_top and gainFocus then
    self.widgets.sUi_top:SetFrameStrata(FS_HIGH)
    self.widgets.sUi_top:SetFrameLevel(7001)
  else
  end
end

function TeamupPreSetMainView:RefreshFaceGameView()
  local faceGameCtrl = self.root:getController("face_game")
  faceGameCtrl:setSelectedIndex(0)
end

function TeamupPreSetMainView:SetFace2FaceTipsShow()
  self.isBubbleShow = false
  self.widgets.m_face_gameUiBtnBubble:setVisible(false)
  local lastShowTime = tonumber(getkv("teamup-pre-face2face-tips-show-time")) or 0
  local now = getServerTime()
  if GetInst("TeamupTaskRewardService") then
    GetInst("TeamupTaskRewardService"):ReqTeamupTaskConfig(function(cfg)
      if cfg.control == 1 and GetInst("TimerUtil"):IsNowTimeInRange(cfg.startTime, cfg.endTime) == 1 and math.floor(now / 86400) ~= math.floor(lastShowTime / 86400) then
        self.isBubbleShow = true
        self.widgets.m_face_gameUiBtnBubble:setVisible(true)
      end
      standReportEvent("1007", "TEAM_LIST_CONTAINER", "FaceToFaceTeam", "view", {
        standby1 = self.isBubbleShow and 1 or 2
      })
    end)
  end
end

function TeamupPreSetMainView:ReAddEventListener(obj, evtType, callBack)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  local key = tostring(evtType)
  if customData[key] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, customData[key])
  end
  customData[key] = nil
  if callBack then
    customData[key] = GetInst("MiniUIEventDispatcher"):addEventListener(obj, evtType, callBack)
  end
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

function TeamupPreSetMainView:SetObjBindUin(obj, fromUin)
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

function TeamupPreSetMainView:GetObjBindUin(obj)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  return customData.__bind_uin
end

return TeamupPreSetMainView
