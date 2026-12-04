local SocialRoomDetailCtrl = Class("SocialRoomDetailCtrl", ClassList.UIBaseCtrl)

function SocialRoomDetailCtrl:Create(param)
  return ClassList.SocialRoomDetailCtrl.new(param)
end

function SocialRoomDetailCtrl:Init(param)
  self.super:Init(param)
end

function SocialRoomDetailCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.define.PlayerInfoCard_LifeTag = "SocialRoomDetailCtrl"
  self.dataType = {
    friend = 1,
    intraCity = 2,
    recommed = 3
  }
end

function SocialRoomDetailCtrl:Refresh()
  self.super:Refresh()
  self:RegistEvtListener()
  self._cachePlayerListTk = nil
  self._cacheTeamListTk = nil
  self:ReloadPlayerList()
  self:ReloadTeamList()
  self:RegScheduler()
  local playerInfo = self.model:GetPlayerList()
  local friendCnt = playerInfo.friendCnt or 0
  self:StandReport("SOCIA_HALL_LIST", "-", "view", {
    standby1 = #playerInfo,
    standby2 = self.model:GetWholeWorldPlayerNum(),
    standby3 = friendCnt
  })
  self:JumpToDetailFirstView()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHall")
  if ctrl then
    ctrl:SetMiniChatMinX(self.view.widgets.detialView:getWidth() + self.view.widgets.detialView:getPosition().x)
  end
end

function SocialRoomDetailCtrl:Reset()
  self.super:Reset()
  self:UnRegistEvtListener()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHall")
  if ctrl then
    ctrl:SetMiniChatMinX(0)
  end
end

function SocialRoomDetailCtrl:Remove()
  if self.controllers.detialPage:getSelectedPage() == "set" then
    self:ReportCurrentSettings()
  end
  self.super:Reset()
  self:UnRegistEvtListener()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHall")
  if ctrl then
    ctrl:SetMiniChatMinX(0)
  end
end

function SocialRoomDetailCtrl:CloseSelf()
  GetInst("MiniUIManager"):CloseUI("SocialRoomDetailAutoGen")
end

function SocialRoomDetailCtrl:FGUIHandleEvent(eventName)
end

function SocialRoomDetailCtrl:RegistEvtListener()
  self:UnRegistEvtListener()
  self.sanboxEvtListener = {}
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local evtListenCfg = {
    {
      evtName = infoCardMgr:CreateSandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self.define.PlayerInfoCard_LifeTag),
      funcName = "SandboxHandler_PlayerInfoCard_FuncBtnClick"
    },
    {
      evtName = GetInst("SocialHallDataMgr").SandEvt.WorldPlayerNum,
      funcName = "SandboxHandler_WorldPlayerNum"
    },
    {
      evtName = "OnRoom_Member_Out_Team_Changed",
      funcName = "SandboxHandler_MemberTeamChanged"
    },
    {
      evtName = "TeamUpService_DataChanged",
      funcName = "SandboxHandler_SelfTeamChanged"
    }
  }
  for index, evtCfg in ipairs(evtListenCfg or {}) do
    if "table" == type(evtCfg) and evtCfg.evtName and "function" == type(self[evtCfg.funcName]) then
      local function evtCb(context)
        if self:IsEnable() then
          local paramData = context:GetParamData()
          
          self[evtCfg.funcName](self, paramData)
        end
      end
      
      local listener = SandboxLua.eventDispatcher:SubscribeEvent(nil, evtCfg.evtName, evtCb)
      if listener then
        table.insert(self.sanboxEvtListener, {
          evtName = evtCfg.evtName,
          listener = listener
        })
      end
    end
  end
end

function SocialRoomDetailCtrl:UnRegistEvtListener()
  for index, value in ipairs(self.sanboxEvtListener or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, value.evtName, value.listener)
  end
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.sanboxEvtListener = {}
  infoCardMgr:DestroySandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self.define.PlayerInfoCard_LifeTag)
end

function SocialRoomDetailCtrl:SandboxHandler_PlayerInfoCard_FuncBtnClick(paramData)
  paramData = paramData or {}
  if paramData.lifeTag == self.define.PlayerInfoCard_LifeTag and paramData.btnType == GetInst("PlayerInfoCardMgr").def_funcBtn.PrivateChat then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHall")
    if ctrl then
      ctrl:FastEnterFriendChat(paramData.uin)
    end
  end
end

function SocialRoomDetailCtrl:SandboxHandler_WorldPlayerNum(paramData)
  paramData = paramData or {}
  if paramData.WorldPlayerNum then
    self.model:SetWholeWorldPlayerNum(paramData.WorldPlayerNum)
  end
  self:RefreshPlayerCntDesc()
end

function SocialRoomDetailCtrl:SandboxHandler_MemberTeamChanged(paramData)
  self:ReloadTeamList()
end

function SocialRoomDetailCtrl:SandboxHandler_SelfTeamChanged(paramData)
  self:ReloadTeamList()
end

function SocialRoomDetailCtrl:IsEnable()
  return not tolua.isnull(self.view.root) and self.view.root:isVisible()
end

function SocialRoomDetailCtrl:IsDetailViewEnable()
  return self:IsEnable() and self.view.widgets.detialView:isVisible()
end

function SocialRoomDetailCtrl:RegScheduler()
  if not self.schedulerPlayerListKey then
    self.schedulerPlayerListKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
      if tolua.isnull(self.view.root) then
        return
      end
      self:ReloadPlayerList()
    end, 0.1, 4294967280, 0, false)
  end
end

function SocialRoomDetailCtrl:ReloadPlayerList()
  local playerList, listTk = self.model:ReloadPlayerList()
  if self.view:GetDetailViewShow() and self.controllers.detialFirstOpTab:getSelectedPage() == self.controllerPages.detialFirstOpTab.member then
    if self._cachePlayerListTk ~= listTk then
      self.view:ResetPlayerList(#playerList, true)
    end
    self._cachePlayerListTk = listTk
  end
  self:RefreshPlayerCntDesc()
end

function SocialRoomDetailCtrl:ReloadTeamList()
  local teamList, listTk = self.model:ReloadTeamList()
  if self.view:GetDetailViewShow() and self.controllers.detialFirstOpTab:getSelectedPage() == self.controllerPages.detialFirstOpTab.team then
    if self._cacheTeamListTk ~= listTk then
      self.view:ResetTeamList(#teamList, true)
    end
    self._cacheTeamListTk = listTk
  end
end

function SocialRoomDetailCtrl:ReloadSwitchFirstView()
  if self.view:GetDetailViewShow() and self.controllers.detialPage:getSelectedPage() == "switch" and self.controllers.detialSwitchShowType:getSelectedPage() == self.controllerPages.detialSwitchShowType.first then
    self.controllers.detialSwitchLoading:setSelectedPage(self.controllerPages.detialSwitchLoading.working)
    self.model:ReqFriendSocialInfo(self, self.ReqSwitchFirstResp)
  end
end

function SocialRoomDetailCtrl:ReqSwitchFirstResp()
  if self.view:GetDetailViewShow() and self.controllers.detialPage:getSelectedPage() == "switch" and self.controllers.detialSwitchShowType:getSelectedPage() == self.controllerPages.detialSwitchShowType.first then
    self.controllers.detialSwitchLoading:setSelectedPage(self.controllerPages.detialSwitchLoading.ended)
    if #self.model:GetFriendSocialInfo() == 0 then
      self.controllers.detialSwitchHasData:setSelectedPage(self.controllerPages.detialSwitchHasData.none)
    end
    self.view:ResetFriendSocialList(#self.model:GetFriendSocialInfo(), true)
    local socialInfo = self.model:GetFriendSocialInfo()
    local eventTbChange = {standby1 = 1}
    self:StandReportRoomCardView(socialInfo, eventTbChange)
  end
end

function SocialRoomDetailCtrl:ReloadSwitchRecommendSocialView()
  if self.view:GetDetailViewShow() and self.controllers.detialPage:getSelectedPage() == "switch" and self.controllers.detialSwitchShowType:getSelectedPage() == self.controllerPages.detialSwitchShowType.recommend then
    self.controllers.detialSwitchLoading:setSelectedPage(self.controllerPages.detialSwitchLoading.working)
    self.model:ReqRecommendSocialInfo(self, self.ReqSwitchRecommendSocialResp)
  end
end

function SocialRoomDetailCtrl:ReqSwitchRecommendSocialResp()
  if self.view:GetDetailViewShow() and self.controllers.detialPage:getSelectedPage() == "switch" and self.controllers.detialSwitchShowType:getSelectedPage() == self.controllerPages.detialSwitchShowType.recommend then
    self.controllers.detialSwitchLoading:setSelectedPage(self.controllerPages.detialSwitchLoading.ended)
    if #self.model:GetRecommendSocialInfo() == 0 then
      self.controllers.detialSwitchHasData:setSelectedPage(self.controllerPages.detialSwitchHasData.none)
    end
    self.view:ResetRecommendSocialList(#self.model:GetRecommendSocialInfo(), true)
    local socialInfo = self.model:GetRecommendSocialInfo()
    local eventTbChange = {standby1 = 2, standby4 = 2}
    self:StandReportRoomCardView(socialInfo, eventTbChange)
  end
end

function SocialRoomDetailCtrl:ReloadSwitchIntraCitySocialView()
  if self.view:GetDetailViewShow() and self.controllers.detialPage:getSelectedPage() == "switch" and self.controllers.detialSwitchShowType:getSelectedPage() == self.controllerPages.detialSwitchShowType.intraCity then
    self.controllers.detialSwitchLoading:setSelectedPage(self.controllerPages.detialSwitchLoading.working)
    self.model:ReqIntraCitySocialInfo(self, self.ReqSwitchIntraCitySocialResp)
  end
end

function SocialRoomDetailCtrl:ReqSwitchIntraCitySocialResp()
  if self.view:GetDetailViewShow() and self.controllers.detialPage:getSelectedPage() == "switch" and self.controllers.detialSwitchShowType:getSelectedPage() == self.controllerPages.detialSwitchShowType.intraCity then
    self.controllers.detialSwitchLoading:setSelectedPage(self.controllerPages.detialSwitchLoading.ended)
    if #self.model:GetIntraCitySocialInfo() == 0 then
      self.controllers.detialSwitchHasData:setSelectedPage(self.controllerPages.detialSwitchHasData.none)
    end
    self.view:ResetIntraCitySocialList(#self.model:GetIntraCitySocialInfo(), true)
    local socialInfo = self.model:GetIntraCitySocialInfo()
    local eventTbChange = {standby1 = 3}
    self:StandReportRoomCardView(socialInfo, eventTbChange)
  end
end

function SocialRoomDetailCtrl:RefreshPlayerCntDesc()
  local max = 0
  if ClientCurGame and ClientCurGame.getMaxPlayerNum then
    max = ClientCurGame:getMaxPlayerNum()
  end
  self.view:UpdatePlayerCntLabel(#self.model:GetPlayerList(), max, self.model:GetWholeWorldPlayerNum())
end

function SocialRoomDetailCtrl:JumpToDetailFirstView(isBack)
  self.controllers.detialPage:setSelectedPage("room")
  if not isBack then
    self.controllers.detialFirstOpTab:setSelectedPage(self.controllerPages.detialFirstOpTab.member)
  end
  if self:IsDetailViewEnable() then
    if self.controllers.detialFirstOpTab:getSelectedPage() == self.controllerPages.detialFirstOpTab.member then
      self:ReloadPlayerList()
    elseif self.controllers.detialFirstOpTab:getSelectedPage() == self.controllerPages.detialFirstOpTab.team then
      self:ReloadTeamList()
    end
  end
end

function SocialRoomDetailCtrl:JumpToSwitchFirstView()
  self.controllers.detialPage:setSelectedPage("switch")
  self.controllers.detialSwitchShowType:setSelectedPage(self.controllerPages.detialSwitchShowType.first)
  self.view:ChangeSwitchTitle(GetS(28609))
  if self:IsDetailViewEnable() then
    self:ReloadSwitchFirstView()
  end
end

function SocialRoomDetailCtrl:JumpToDetailSetView()
  if self:IsDetailViewEnable() then
    self.controllers.detialPage:setSelectedPage("set")
    self.view:RefreshSetView()
  end
end

function SocialRoomDetailCtrl:PlayerListItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  local playerInfo = self.model:GetPlayerList()
  local friendCnt = playerInfo.friendCnt or 0
  if 1 == luaidx or friendCnt + 1 == luaidx then
    if playerInfo[luaidx].isMyFriend then
      self.view:RenderPlayerItem(obj, self, playerInfo[luaidx], true, friendCnt)
    else
      self.view:RenderPlayerItem(obj, self, playerInfo[luaidx], true, #playerInfo - friendCnt)
    end
  else
    self.view:RenderPlayerItem(obj, self, playerInfo[luaidx])
  end
end

function SocialRoomDetailCtrl:VoiceBtnClick(uin, isBlack, obj, playerInfo, showTitle, titleCnt)
  local ret = YouMeVoiceMgr:setListenOtherVoiceByChanel(false, uin, isBlack)
  if not isBlack then
    local player = WorldMgr:getPlayerByUin(uin)
    if player then
      local body = player:getBody()
      if body then
        body:setVoiceIconVisible(false)
      end
    end
  end
  if ret == YOUME_SUCCESS then
    self.view:RenderPlayerItem(obj, self, playerInfo, showTitle, titleCnt)
  end
end

function SocialRoomDetailCtrl:SwitchBtnClick(obj, context)
  self:StandReport("CHANGE_HALL_HUTTON_LIST", "-", "view", {})
  self:JumpToSwitchFirstView()
  self.view.widgets.switchBtnGuide:setVisible(false)
end

function SocialRoomDetailCtrl:PlayerItemHeadClick(playerInfo, obj)
  self:StandReport("SOCIA_HALL_LIST", "CardListHead", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = IsMyFriend(playerInfo.uin),
    object_uin = playerInfo.uin
  })
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  infoCardMgr:ShowByParamFguiObj({
    lifeTag = self.define.PlayerInfoCard_LifeTag,
    uin = tonumber(playerInfo.uin),
    nickName = playerInfo.name,
    headInfo = headInfo,
    showMode = infoCardMgr.def_mode.Whole,
    funcBtns = {
      {
        type = infoCardMgr.def_funcBtn.PlayerCenter,
        hock = false
      },
      {
        type = infoCardMgr.def_funcBtn.SendGift,
        hock = false
      },
      {
        type = infoCardMgr.def_funcBtn.AddFriend,
        hock = false
      },
      {
        type = infoCardMgr.def_funcBtn.PrivateChat,
        hock = true
      }
    },
    showRoleLabel = false,
    fromPage = infoCardMgr.def_fromPage.SocialCommon,
    supportSelf = true
  }, obj, infoCardMgr.def_direction.right, {x = 0, y = 0})
end

function SocialRoomDetailCtrl:PlayerItemGiveGiftClick(uin)
  self:StandReport("SOCIA_HALL_LIST", "CardListGift", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = IsMyFriend(uin),
    object_uin = uin
  })
  GetInst("FriendGiftDataMgr"):OpenGiftUI(uin, 1, 3)
end

function SocialRoomDetailCtrl:PlayerItemFridChatClick(uin)
  if IsMyFriend(uin) then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHall")
    if ctrl then
      ctrl:FastEnterFriendChat(uin)
    end
  end
end

function SocialRoomDetailCtrl:PlayerItemTeamClick(uin)
  self:StandReport("SOCIA_HALL_LIST", "CardListTeam", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = IsMyFriend(uin),
    object_uin = uin
  })
  local bInvited = FriendMgr:IsMemberInvitedToTeam(uin)
  if bInvited then
  else
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      local members = teamupSer:GetTeamupData()
      local maxNumber = tonumber(teamupSer:GetTeamMemberMaxNum()) or 6
      if not members or maxNumber <= #members then
        ShowGameTips(GetS(26037))
        return
      end
      teamupSer:reqTeamInvite(uin)
      FriendMgr:SetFriendInvitedUin(uin)
    else
      GetInst("TeamupService"):SetTeamUpMainViewOnShowMin(true)
      GetInst("TeamupInterface"):CreateTeamAndInviteFriend(uin, true)
    end
  end
end

function SocialRoomDetailCtrl:PlayerItemAddFridClick(uin)
  self:StandReport("SOCIA_HALL_LIST", "CardListAddFriend", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = IsMyFriend(uin),
    object_uin = uin
  })
  self:StandReport("SOCIA_HALL_LIST", "CardListAddFriend", "friend_add", {object_uin = uin})
  local result, retCode = addFriendLogic(uin, function()
  end)
  if result then
    self.model:CacheApplyAddFriend(uin)
  end
  return result
end

function SocialRoomDetailCtrl:TeamListItemClick(teamDesc)
  self:StandReport("HALL_TEAM_TAB", "HallTeamCard", "click", {
    standby1 = teamDesc.id,
    standby2 = teamDesc.leader
  })
  if GetInst("TeamupService"):GetTeamID() == teamDesc.id then
    GetInst("TeamupService"):OpenTeamupFrame()
  else
    local param = {
      team_id = teamDesc.id
    }
    GetInst("TeamupPreSetService"):ReqJoinTeamSync(param, type)
  end
end

function SocialRoomDetailCtrl:TeamListItemMoreClick(teamDesc)
end

function SocialRoomDetailCtrl:TeamListItemReportClick(teamDesc)
  local tid = GetInst("ReportManager"):GetTidTypeTbl().teamup_name
  GetInst("ReportManager"):OpenReportView({
    tid = tid,
    op_uin = teamDesc.leader,
    team_name = teamDesc.name or "",
    team_id = teamDesc.id
  })
end

function SocialRoomDetailCtrl:OpTabControllerChanged(obj, context)
  if self.controllers.detialFirstOpTab:getSelectedPage() == self.controllerPages.detialFirstOpTab.member then
    self:ReloadPlayerList()
  elseif self.controllers.detialFirstOpTab:getSelectedPage() == self.controllerPages.detialFirstOpTab.team then
    self:ReloadTeamList()
  end
end

function SocialRoomDetailCtrl:TabMemberClick(obj, context)
  self:StandReport("SOCIA_HALL_LIST", "HallUserTab", "click", {})
end

function SocialRoomDetailCtrl:TabTeamClick(obj, context)
  self:StandReport("SOCIA_HALL_LIST", "HallTeamTab", "click", {})
  self:StandReport("HALL_TEAM_TAB", "-", "view", {
    standby1 = #self.model:GetTeamList()
  })
end

function SocialRoomDetailCtrl:SetTouchObjClick(obj, context)
  self:StandReport("SOCIA_HALL_LIST", "SetButton", "click", {})
  self:JumpToDetailSetView()
  self:StandReport("SET_LIST", "-", "view", {
    standby1 = self.controllers.detialSetBubble:getSelectedIndex() + 1,
    standby2 = self.controllers.detialSetStrangeTeamInvite:getSelectedIndex() + 1,
    standby3 = self.controllers.detialSetMiniChatPosLock:getSelectedIndex() + 1,
    standby4 = self.controllers.detialSetLocUpload:getSelectedIndex() + 1
  })
end

function SocialRoomDetailCtrl:TeamListItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  local teamList = self.model:GetTeamList()
  self.view:RenderTeamItem(obj, self, teamList[luaidx])
end

function SocialRoomDetailCtrl:FriendSocialListItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  local friendSocialList = self.model:GetFriendSocialInfo()
  local titleStr
  if luaidx == 1 then
    titleStr = GetS(28657)
  end
  self.view:RenderPlayerSocialItem(obj, self, friendSocialList[luaidx], titleStr, self.dataType.friend)
end

function SocialRoomDetailCtrl:RecommendSocialListItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  local recommendSocialList = self.model:GetRecommendSocialInfo()
  if recommendSocialList[luaidx] then
    if 1 == luaidx or recommendSocialList[luaidx].dataType ~= recommendSocialList[luaidx - 1].dataType then
      if recommendSocialList[luaidx].dataType == self.model.recommendType.recentlyPlay then
        self.view:RenderPlayerSocialItem(obj, self, recommendSocialList[luaidx], GetS(28663), self.dataType.recommed)
      else
        self.view:RenderPlayerSocialItem(obj, self, recommendSocialList[luaidx], GetS(28664), self.dataType.recommed)
      end
    else
      self.view:RenderPlayerSocialItem(obj, self, recommendSocialList[luaidx], nil, self.dataType.recommed)
    end
  else
    self.view:RenderPlayerSocialItem(obj, self, nil, nil, self.dataType.recommed)
  end
end

function SocialRoomDetailCtrl:IntraCitySocialListItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  local intraCitySocialList = self.model:GetIntraCitySocialInfo()
  if intraCitySocialList[luaidx] then
    if 1 == luaidx or intraCitySocialList[luaidx].loc ~= intraCitySocialList[luaidx - 1].loc then
      self.view:RenderPlayerSocialItem(obj, self, intraCitySocialList[luaidx], intraCitySocialList[luaidx].loc, self.dataType.intraCity)
    else
      self.view:RenderPlayerSocialItem(obj, self, intraCitySocialList[luaidx], nil, self.dataType.intraCity)
    end
  else
    self.view:RenderPlayerSocialItem(obj, self, nil, nil, self.dataType.intraCity)
  end
end

function SocialRoomDetailCtrl:SwitchCompBackClick(obj, context)
  local curPage = self.controllers.detialSwitchShowType:getSelectedPage()
  if curPage == self.controllerPages.detialSwitchShowType.first then
    self:JumpToDetailFirstView(true)
  else
    self:StandReport("CHANGE_HALL_HUTTON_LIST", "Close", "click", {})
    self:JumpToSwitchFirstView()
  end
end

function SocialRoomDetailCtrl:SwitchCompRecommendClick(obj, context)
  self:StandReport("CHANGE_HALL_HUTTON_LIST", "PeopleYouMayKnow", "click", {})
  self:StandReport("PEOPLE_YOU_MAY_KNOW_LIST", "-", "view", {})
  self:StandReport("CHANGE_HALL_HUTTON_LIST", "HallCardTag", "click", {standby1 = 2, standby4 = 2})
  self.controllers.detialSwitchShowType:setSelectedPage(self.controllerPages.detialSwitchShowType.recommend)
  self.view:ChangeSwitchTitle(GetS(28649))
  if self:IsDetailViewEnable() then
    self:ReloadSwitchRecommendSocialView()
  end
end

function SocialRoomDetailCtrl:SwitchCompIntraCityClick(obj, context)
  self:StandReport("CHANGE_HALL_HUTTON_LIST", "PeopleFromTheSameArea", "click", {})
  self:StandReport("PEOPLE_FROM_THE_SAME_AREA", "-", "view", {})
  self:StandReport("CHANGE_HALL_HUTTON_LIST", "HallCardTag", "click", {standby1 = 3})
  self.controllers.detialSwitchShowType:setSelectedPage(self.controllerPages.detialSwitchShowType.intraCity)
  self.view:ChangeSwitchTitle(GetS(28650))
  if self:IsDetailViewEnable() then
    self:ReloadSwitchIntraCitySocialView()
  end
end

function SocialRoomDetailCtrl:SwitchCompRandomClick(obj, context)
  self:StandReport("CHANGE_HALL_HUTTON_LIST", "MorePeopleInTheHall", "click", {})
  self:StandReport("CHANGE_HALL_HUTTON_LIST", "HallCardTag", "click", {standby1 = 4})
  local _, mapid, roomid = RoomInteractiveData:IsSocialHallRoom()
  local rptInfo = {
    sceneid = 1003,
    cardid = "CHANGE_HALL_HUTTON_LIST",
    compid = "HallCard"
  }
  GetInst("SocialHallDataMgr"):ReqJoinRandomSocialScene({roomid}, rptInfo)
end

function SocialRoomDetailCtrl:PlayerSocialItemClick(socialDesc, dataType)
  if dataType == self.dataType.friend then
    self:StandReport("CHANGE_HALL_HUTTON_LIST", "FriendsInTheHallCard", "click", {
      standby1 = table.concat(socialDesc.uins, ","),
      standby2 = socialDesc.roomid
    })
  elseif dataType == self.dataType.intraCity then
    self:StandReport("PEOPLE_FROM_THE_SAME_AREA", "PeopleFromTheSameAreaCard", "click", {
      standby1 = table.concat(socialDesc.uins, ","),
      standby2 = socialDesc.roomid
    })
  elseif dataType == self.dataType.recommed then
    local evtTab = {
      standby1 = table.concat(socialDesc.uins, ","),
      standby2 = socialDesc.roomid
    }
    if socialDesc.dataType == self.model.recommendType.recentlyPlay then
      evtTab.standby3 = 1
    else
      evtTab.standby3 = 2
    end
    self:StandReport("PEOPLE_YOU_MAY_KNOW_LIST", "PeopleYouMayKnowCard", "click", evtTab)
  end
  self:StandReport("CHANGE_HALL_HUTTON_LIST", "HallCard", "click", {
    standby1 = 1,
    standby2 = table.concat(socialDesc.uins, ","),
    standby3 = socialDesc.roomid,
    standby4 = 2
  })
  if RentPermitCtrl:GetRentRoomID() == socialDesc.roomid then
    ShowGameTipsWithoutFilter(GetS(28665))
  else
    local rptInfo = {
      sceneid = 1003,
      cardid = "CHANGE_HALL_HUTTON_LIST",
      compid = "HallCard"
    }
    GetInst("SocialHallDataMgr"):ReqjoinDesSocialScene(socialDesc.roomid, rptInfo)
  end
end

function SocialRoomDetailCtrl:ReportCurrentSettings()
  self:StandReport("SET_LIST", "SettingSave", "click", {
    standby1 = self.controllers.detialSetBubble:getSelectedIndex() + 1,
    standby2 = self.controllers.detialSetStrangeTeamInvite:getSelectedIndex() + 1,
    standby3 = self.controllers.detialSetMiniChatPosLock:getSelectedIndex() + 1,
    standby4 = self.controllers.detialSetLocUpload:getSelectedIndex() + 1
  })
end

function SocialRoomDetailCtrl:SetCompBackClick(obj, context)
  self:ReportCurrentSettings()
  self:JumpToDetailFirstView(true)
end

function SocialRoomDetailCtrl:SetCompBubbleOpenClick(obj, context)
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetBubbleSwitch(socialDataMgr.BubbleSwType.open)
end

function SocialRoomDetailCtrl:SetCompBubbleClose1Click(obj, context)
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetBubbleSwitch(socialDataMgr.BubbleSwType.close5m)
end

function SocialRoomDetailCtrl:SetCompBubbleClose2Click(obj, context)
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetBubbleSwitch(socialDataMgr.BubbleSwType.close30m)
end

function SocialRoomDetailCtrl:SetCompBubbleClose3Click(obj, context)
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetBubbleSwitch(socialDataMgr.BubbleSwType.close60m)
end

function SocialRoomDetailCtrl:SetCompStraTeamIviteOpenClick(obj, context)
  self:StandReport("SET_LIST", "StrangersTeamOptions", "click", {standby1 = 1})
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetStrangeTeamInviteSwitch(true)
end

function SocialRoomDetailCtrl:SetCompStraTeamIviteCloseClick(obj, context)
  self:StandReport("SET_LIST", "StrangersTeamOptions", "click", {standby1 = 2})
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetStrangeTeamInviteSwitch(false)
end

function SocialRoomDetailCtrl:SetCompMiniChatPosLockClick(obj, context)
  self:StandReport("SET_LIST", "ChatWindowLocationOptions", "click", {standby1 = 1})
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetMiniChatPosLockSwitch(true)
end

function SocialRoomDetailCtrl:SetCompMiniChatPosFreeClick(obj, context)
  self:StandReport("SET_LIST", "ChatWindowLocationOptions", "click", {standby1 = 2})
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetMiniChatPosLockSwitch(false)
end

function SocialRoomDetailCtrl:SetCompLocUploadOpenClick(obj, context)
  self:StandReport("SET_LIST", "LocationOptions", "click", {standby1 = 1})
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetLocUploadSwitch(true, true)
end

function SocialRoomDetailCtrl:SetCompLocUploadCloseClick(obj, context)
  self:StandReport("SET_LIST", "LocationOptions", "click", {standby1 = 2})
  local socialDataMgr = GetInst("SocialHallDataMgr")
  socialDataMgr:SetLocUploadSwitch(false, true)
end

function SocialRoomDetailCtrl:ReAddEventListener(obj, evtType, callBack)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  local evtTypeStr = tostring(evtType)
  if "table" == type(customData[evtTypeStr]) then
    if customData[evtTypeStr].evtKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(obj, customData[evtTypeStr].evtKey)
    end
    if customData[evtTypeStr].exitRmKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(obj, customData[evtTypeStr].exitRmKey)
    end
  end
  customData[evtTypeStr] = nil
  if callBack then
    customData[evtTypeStr] = {}
    local evtKey, exitRmKey
    
    local function rmListenerCb()
      if not tolua.isnull(obj) and not obj:getParent() then
        if evtKey then
          GetInst("MiniUIEventDispatcher"):removeEventListener(obj, evtKey)
        end
        if evtKey then
          GetInst("MiniUIEventDispatcher"):removeEventListener(obj, exitRmKey)
        end
      end
    end
    
    evtKey = GetInst("MiniUIEventDispatcher"):addEventListener(obj, evtType, callBack)
    exitRmKey = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Exit, rmListenerCb)
    customData[evtTypeStr].evtKey = evtKey
    customData[evtTypeStr].exitRmKey = exitRmKey
  end
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

function SocialRoomDetailCtrl:GetExitRptInfo()
  return {
    sceneid = 1003,
    cardid = "SOCIA_HALL_TOP",
    compid = "-",
    event = "scene_exit"
  }
end

function SocialRoomDetailCtrl:StandReport(cid, oid, evt, eventTb, sid)
  sid = sid or 1003
  if eventTb then
    eventTb.cid = eventTb.cid or G_GetFromMapid()
    eventTb.standby1 = eventTb.standby1 or #self.model:GetPlayerList()
    eventTb.standby2 = eventTb.standby2 or self.model:GetWholeWorldPlayerNum()
    eventTb.game_session_id = eventTb.game_session_id or g_game_session_id
  else
    eventTb = {
      cid = G_GetFromMapid(),
      standby1 = #self.model:GetPlayerList(),
      standby2 = self.model:GetWholeWorldPlayerNum()
    }
  end
  eventTb.cid = eventTb.cid or G_GetFromMapid()
  standReportEvent(sid, cid, oid, evt, eventTb)
end

function SocialRoomDetailCtrl:StandReportRoomCardView(socialInfo, eventTbChange)
  local extra_id = ""
  local friendList = ""
  for index, singleHall in ipairs(socialInfo) do
    if 1 < index then
      extra_id = extra_id .. ","
      friendList = friendList .. ","
    end
    extra_id = extra_id .. singleHall.roomid
    local pName = singleHall.playerInfos and singleHall.playerInfos[1] and tostring(singleHall.playerInfos[1].uin)
    if pName then
      friendList = friendList .. pName
    end
  end
  local baseEventTb = {
    cid = tostring(G_GetFromMapid()),
    extra_id = extra_id,
    extra_id_type = "room",
    standby1 = 2,
    standby2 = friendList,
    standby3 = extra_id,
    standby4 = 2
  }
  for index, value in pairs(eventTbChange) do
    baseEventTb[index] = value
  end
  self:StandReport("CHANGE_HALL_HUTTON_LIST", "RoomCard", "view", baseEventTb)
end
