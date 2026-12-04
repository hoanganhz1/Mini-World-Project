local TeamupFriendlistView = Class("TeamupFriendlistView", ClassList.UIBaseView)

function TeamupFriendlistView:Create(param)
  return ClassList.TeamupFriendlistView.new(param)
end

function TeamupFriendlistView:Init(param)
  self.super:Init(param)
  self.lastExpand = nil
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(1503)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TeamupFriendlistView:InitView()
  self.widgets.emptyFrame = self.root:getChild("Empty")
  self.widgets.tab1_text = self.widgets.btn_tab1:getChild("lbl_name")
  self.widgets.tab2_text = self.widgets.btn_tab2:getChild("lbl_name")
  self.widgets.tab1_text:setText(GetS(26048))
  self.widgets.tab2_text:setText(GetS(26049))
  self.listview_controler = self.root:getController(self.define.listview_controller)
  self.tab1_controler = self.widgets.btn_tab1:getController(self.define.tab_controller)
  self.tab2_controler = self.widgets.btn_tab2:getController(self.define.tab_controller)
  self.tab1_controler:setSelectedIndex(1)
  self.tab2_controler:setSelectedIndex(0)
  self.btn_expand_controler = self.widgets.btn_Expand:getController(self.define.expand_controller)
  self.ani_controler = self.root:getController(self.define.ani_controller)
  self.btn_ready_Name = self.widgets.btn_GameReady:getChild("lbl_text")
  self.mapShowFrame = self.root:getChild("mapshow")
  self.mapShowFrame_select = self.mapShowFrame:getChild("bg_Select")
  self.mapShowFrame_noselect = self.mapShowFrame:getChild("bg_NoSelect")
  self.mapShowFrame_tip = self.mapShowFrame:getChild("rlb_Tip")
  self.mapShowFrame_MapSelected = self.mapShowFrame:getChild("MapSelected")
  self.mapPic = self.mapShowFrame_MapSelected:getChild("Pic")
  self.map_type = self.mapShowFrame_MapSelected:getChild("lbl_Type")
  self.map_name = self.mapShowFrame_MapSelected:getChild("lbl_Name")
  self.widgets.mapshowMapRecommend:setVisible(false)
  self.widgets.list_friend:setVirtual()
  self.widgets.guide2_effectlight = {}
  self.widgets.guide3_effectlight = {}
  for i = 1, self.define.effectlightcount do
    local guide2_effectlight = self.root:getChildByPath("GuideStep2.root.light" .. i)
    guide2_effectlight:setVisible(false)
    table.insert(self.widgets.guide2_effectlight, guide2_effectlight)
    local guide3_effectlight = self.root:getChildByPath("GuideStep3.root.light" .. i)
    guide3_effectlight:setVisible(false)
    table.insert(self.widgets.guide3_effectlight, guide3_effectlight)
  end
  self:loadGuideWidgets()
end

function TeamupFriendlistView:List_friendItemRenderer(obj, data, leftTime, tabType)
  local bg = obj:getChild("bg")
  local name = obj:getChild("rlb_name")
  local state = obj:getChild("rlb_state")
  local uin = obj:getChild("lbl_uin")
  local headIcon = obj:getChildByPath("head.ld_headicon")
  local headFrame = obj:getChildByPath("head.ld_headframe")
  local headBkg = obj:getChildByPath("head.bg_head")
  self:ShowInviteBtnState(obj, leftTime)
  if data.headurl and data.headurl ~= "" then
    HeadCtrl:SetPlayerHead(headIcon, 1, data.headurl)
  else
    HeadCtrl:SetPlayerHeadByUin(headIcon, data.uin, data.headmodel, data.headskin, data.HasAvatar)
  end
  if t_exhibition:CheckProfileBlackStat(data.uin) then
    headIcon:setURL("ui/snap_jubao.png")
  end
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(headFrame, data.headframe)
  local nameText = ReplaceFilterString(data.name) or ""
  G_VipNamePreFixEntrency(name, data.uin, nameText, {
    r = 255,
    g = 255,
    b = 255
  })
  if isShouQPlatform() then
    local curFridData = GetQQFriendDataByUin(data.uin)
    if curFridData and curFridData.QQNickName and curFridData.QQNickName ~= "" then
      local MiniNickname = ReplaceFilterString(data.name) or ""
      local QQNickName = ReplaceFilterString(curFridData.QQNickName) or ""
      local finalName = MiniNickname .. "(" .. QQNickName .. ")"
      name:setText(finalName)
    end
  end
  if data.is_online == 1 then
    if data.is_ingame == 1 then
      state:setText(GetS(4711))
      state:setColor({
        r = 225,
        g = 218,
        b = 10
      })
    else
      state:setText(GetS(26057))
      state:setColor({
        r = 90,
        g = 234,
        b = 10
      })
    end
    headIcon:setGrayed(false)
    headFrame:setGrayed(false)
    headBkg:setGrayed(false)
  else
    state:setText(GetS(26058))
    state:setColor({
      r = 214,
      g = 214,
      b = 214
    })
    headIcon:setGrayed(true)
    headFrame:setGrayed(true)
    headBkg:setGrayed(true)
  end
  uin:setText(tostring(data.uin))
  if tabType == self.define.tab.friend and IsFriendTop and IsFriendTop(data.uin) then
    bg:setVisible(true)
  else
    bg:setVisible(false)
  end
end

function TeamupFriendlistView:ShowInviteBtnState(obj, leftTime)
  local inviteBtn = obj:getChild("btn_Invite")
  local inviteBtn_text = obj:getChildByPath("btn_Invite.lbl_text")
  if leftTime and 0 <= leftTime then
    if not tolua.isnull(inviteBtn) then
      inviteBtn:setTouchable(false)
      inviteBtn:setGrayed(true)
    end
    if not tolua.isnull(inviteBtn_text) then
      inviteBtn_text:setText(GetS(26064) .. "(" .. tostring(leftTime) .. ")")
    end
  else
    if not tolua.isnull(inviteBtn) then
      inviteBtn:setTouchable(true)
      inviteBtn:setGrayed(false)
    end
    if not tolua.isnull(inviteBtn_text) then
      inviteBtn_text:setText(GetS(26064))
    end
  end
end

function TeamupFriendlistView:ShowEmptyFrame(isShow, showBtn)
  if isShow then
    self.widgets.emptyFrame:setVisible(true)
    if showBtn and (not ClientCurGame or not ClientCurGame:isInGame()) then
      self.widgets.emptyBtn_GotoOnline:setVisible(true)
    else
      self.widgets.emptyBtn_GotoOnline:setVisible(false)
    end
    self.listview_controler:setSelectedIndex(1)
  else
    self.widgets.emptyFrame:setVisible(false)
    self.listview_controler:setSelectedIndex(0)
  end
end

function TeamupFriendlistView:RefreshTabState(state)
  if state == self.define.tab.friend then
    self.tab1_controler:setSelectedIndex(1)
    self.tab2_controler:setSelectedIndex(0)
  else
    self.tab1_controler:setSelectedIndex(0)
    self.tab2_controler:setSelectedIndex(1)
  end
end

function TeamupFriendlistView:SetExpand(isExpand)
  if not isExpand then
    self.btn_expand_controler:setSelectedIndex(0)
    self.ani_controler:setSelectedIndex(0)
  else
    self.btn_expand_controler:setSelectedIndex(1)
    self.ani_controler:setSelectedIndex(1)
  end
  if isExpand and self.lastExpand ~= isExpand then
    standReportEvent("1005", "INVITATION_LIST_CONTAINER", "-", "view")
    standReportEvent("1005", "INVITATION_LIST_CONTAINER", "ExternalInvitation", "view")
    standReportEvent("1005", "INVITATION_LIST_CONTAINER", "Friends", "view")
    standReportEvent("1005", "INVITATION_LIST_CONTAINER", "Recent", "view")
  end
  self.lastExpand = isExpand
end

function TeamupFriendlistView:CutString(text, maxChar)
  local strlen, bDefault = getStringLength(text, maxChar + 1)
  if bDefault then
    strlen = getStringLength(text, maxChar - 3)
    return string.sub(text, 1, strlen) .. "..."
  end
  return text
end

function TeamupFriendlistView:refreshTeamWidgets()
  local myuin = AccountManager:getUin()
  local teamService = GetInst("TeamupService")
  if teamService and teamService:IsInTeam(myuin) then
    local isLeader = teamService:IsLeader(myuin)
    if isLeader then
      self.widgets.btn_GameStart:setVisible(true)
      self.widgets.btn_GameReady:setVisible(false)
    else
      self.widgets.btn_GameStart:setVisible(false)
      self.widgets.btn_GameReady:setVisible(true)
    end
    local isLock = GetInst("TeamupService"):IsLock()
    if isLock then
      if GetInst("TeamupService"):IsTeamPlaying() then
        self.btn_ready_Name:setText(GetS(26078))
        self.widgets.btn_GameReady:setGrayed(false)
      else
        self.btn_ready_Name:setText(GetS(26078))
        self.widgets.btn_GameReady:setGrayed(true)
      end
    else
      self.widgets.btn_GameReady:setGrayed(false)
      if teamService:IsMemberReady(myuin) then
        self.btn_ready_Name:setText(GetS(26067))
      else
        self.btn_ready_Name:setText(GetS(26023))
      end
    end
    local teamMapInfo = teamService:GetTeamMapInfo()
    if next(teamMapInfo) then
      self.mapShowFrame_select:setVisible(false)
      self.mapShowFrame_noselect:setVisible(false)
      self.mapShowFrame_MapSelected:setVisible(true)
      self.mapPic:setURL(mapservice.thumbnailDefaultTexture)
      self.map_type:setText(teamMapInfo.labelname)
      self.map_name:setText(self:CutString(teamMapInfo.worldname, 24))
      if isLeader and teamMapInfo.worldid ~= 0 then
        local huires = Snapshot:getSnapshotTexture(teamMapInfo.worldid)
        self.mapPic:setTexture(huires)
      elseif not teamMapInfo.islocal and teamMapInfo.fromowid then
        local function callBack(maps, wid)
          if maps and next(maps) and teamService:IsInTeam(AccountManager:getUin()) and wid == teamMapInfo.fromowid then
            local mapData = maps[1]
            
            if mapData then
              local thumbType, thumbPath = GetMapThumbnailPath(mapData)
              local data = {
                localType = thumbType == 0,
                path = thumbPath
              }
              if data.localType then
                self.mapPic:setURL(data.path)
              else
                GetInst("GameHallToolInterface"):DownloadPng(self.mapPic, data.path)
              end
            end
          end
        end
        
        ReqMapInfo({
          teamMapInfo.fromowid
        }, callBack, teamMapInfo.fromowid)
      end
    elseif isLeader then
      self.mapShowFrame_select:setVisible(true)
      self.mapShowFrame_noselect:setVisible(false)
      self.mapShowFrame_MapSelected:setVisible(false)
      self.mapShowFrame_tip:setVisible(true)
      self.mapShowFrame_tip:setText(GenerateUBBStr(GetS(26070)))
    else
      self.mapShowFrame_select:setVisible(false)
      self.mapShowFrame_noselect:setVisible(true)
      self.mapShowFrame_MapSelected:setVisible(false)
      self.mapShowFrame_tip:setVisible(true)
      self.mapShowFrame_tip:setText(GenerateUBBStr(GetS(26071)))
    end
  end
end

function TeamupFriendlistView:loadGuideWidgets()
  local guideservice = GetInst("TeamupGuideService")
  if guideservice then
    local guideObjs = {}
    guideObjs[guideservice.def_Step.Step_Invite] = self.widgets.guideStep2
    guideObjs[guideservice.def_Step.Step_ArchiveEnter] = self.widgets.guideStep3
    guideservice:RegGuideObjs(guideObjs)
  end
end

function TeamupFriendlistView:ShowGuide_Effect(step, isshow)
  local guideservice = GetInst("TeamupGuideService")
  if guideservice then
    if step == guideservice.def_Step.Step_Invite then
      for i = 1, self.define.effectlightcount do
        self.widgets.guide2_effectlight[i]:setVisible(isshow)
      end
    elseif step == guideservice.def_Step.Step_ArchiveEnter then
      for i = 1, self.define.effectlightcount do
        self.widgets.guide3_effectlight[i]:setVisible(isshow)
      end
    end
  end
end
