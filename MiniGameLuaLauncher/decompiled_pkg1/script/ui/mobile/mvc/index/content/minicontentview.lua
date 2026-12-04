local MiniContentView = Class("MiniContentView", ClassList.UIBaseView)

function MiniContentView:Create(param)
  return ClassList.MiniContentView.new(param)
end

function MiniContentView:Init()
  self.modelViewScaleOf90 = {
    6,
    7,
    9,
    11,
    17,
    20,
    22,
    25,
    28,
    31,
    32,
    38,
    41,
    43,
    59,
    67,
    71,
    73,
    79,
    82,
    88,
    103,
    109
  }
  self.modelViewScaleOf80 = {
    8,
    13,
    14,
    18,
    29,
    46,
    52,
    53,
    58,
    64,
    65,
    66,
    74,
    75,
    76,
    80,
    105
  }
end

function MiniContentView:Show()
  self:UpdateRoleModel()
end

function MiniContentView:IsInTable(skinID, modelTable)
  for k, v in ipairs(modelTable) do
    if v == skinID then
      return true
    end
  end
  return false
end

function MiniContentView:UpdateRedtag()
  local redTag = getglobal("MiniContentBottomAdvertBtnRedTag")
  local readed_cache = GetNewSiftRedDotReaded()
  if ns_sift and ns_sift.content then
    for i = 1, #ns_sift.content do
      ns_sift.content[i].showRed = true
      if check_apiid_ver_conditions(ns_sift.content[i]) then
        for k, v in ipairs(readed_cache) do
          if v == ns_sift.content[i].id .. "_" .. ns_sift.content[i].start_time then
            ns_sift.content[i].showRed = false
            break
          end
        end
      end
    end
    for i = 1, #ns_sift.content do
      if ns_sift.content[i].showRed then
        redTag:Show()
        break
      end
    end
  end
end

function MiniContentView:UpdateRoleModel()
  local skinModel = AccountManager:getRoleSkinModel()
  self.playerModel = GetPlayer2Model()
  if self.playerModel == nil then
    return
  end
  Log("Lobby1")
  if lobbyIsAvtModel then
    self.playerModel = UIActorBodyManager:getAvatarBody(97, false)
  end
  local body = self.playerView:getActorBody()
  if body then
    body:detachUIModelView(self.playerView)
  end
  self.playerModel:attachUIModelView(self.playerView, 0, false)
  self:SetModelScale(self.playerModel, skinModel)
  self.playerView:setActorPosition(0, 85, 0)
  self.playerView:setBackgroundPos(160, 350, 0)
  if self.playerModel and t_exhibition.mood_icon and t_exhibition.mood_icon ~= "" then
    print("mood_icon = " .. t_exhibition.mood_icon)
    local id, effect = ZoneGetModeViewAnimId(t_exhibition.mood_icon)
    if lobbyIsAvtModel then
      self.playerModel = UIActorBodyManager:getAvatarBody(97, false)
    else
      self.playerModel = GetPlayer2Model()
    end
    if self.playerModel == nil then
      return
    end
    self.playerModel:stopAnimBySeqId(id)
    if effect and "" ~= effect then
      print("ZoneStopPlayAnim:222:" .. ", effect = " .. effect)
      local exhibitionCenterRoleView = getglobal("PlayerExhibitionCenterRoleView")
      if exhibitionCenterRoleView:IsShown() then
        exhibitionCenterRoleView:stopEffect(effect, 0)
      end
    end
  end
  self.playerView:setRotateAngle(0)
  self.playerView:playActorAnim(100108, 0)
  self.playerModel:setAnimSwitchIsCall(true)
  if 0 < skinModel then
    local skinDef = DefMgr:getRoleSkinDef(skinModel)
    if skinDef ~= nil then
      if skinDef.ShowTimeEffect ~= nil then
        self.playerView:playEffect(skinDef.ShowTimeEffect, 0)
      end
      local bgPath = ""
      if skinDef.BackgroundPic ~= "" then
        bgPath = string.format("ui/mobile/texture2/bigtex/%s.png", skinDef.BackgroundPic)
      end
      if skinDef.BackgroundAnim ~= "" then
        bgPath = string.format("ui/models/%s.omod", skinDef.BackgroundAnim)
        self.playerView:setBackground(bgPath)
      else
        self.playerView:setBackground("")
      end
    end
  end
end

function MiniContentView:UpdateFriendsList(tabview, idx)
  local cell, uiidx = tabview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "MiniContentFriendsList" .. uiidx, "MiniContentFriendsIconTemplate", "MiniContentFriendsList")
  else
    cell:Show()
  end
  local index = idx + 1
  if index <= #friendservice.myfriends then
    local info = friendservice.myfriends[index]
    self:UpdateFriendIcon(cell, info)
  else
    self:UpdateFriendIcon(cell, nil)
  end
  cell:SetClientUserData(0, index)
  return cell
end

function MiniContentView:UpdateFriendIcon(cell, info)
  print("UpdateFriendIcon", info)
  local normal = getglobal(cell:GetName() .. "FrameNormal")
  local pushedBG = getglobal(cell:GetName() .. "FramePushedBG")
  local HeadBkg = getglobal(cell:GetName() .. "Bkg")
  if info == nil then
    normal:SetSize(76, 76)
    pushedBG:SetSize(73, 73)
    normal:SetTextureHuiresXml("ui/mobile/texture2/index.xml")
    normal:SetTexUV("btn_addfriends")
    pushedBG:SetTextureHuiresXml("ui/mobile/texture2/index.xml")
    pushedBG:SetTexUV("btn_addfriends")
    HeadBkg:Hide()
    return
  else
    normal:SetSize(98, 98)
    pushedBG:SetSize(94, 94)
    normal:SetTexture("ui/headframes/1.png", true)
    pushedBG:SetTexture("ui/headframes/1.png", true)
    HeadBkg:Show()
  end
  normal:SetPoint("center", cell:GetName(), "center", 0, 0)
  pushedBG:SetPoint("center", cell:GetName(), "center", 0, 0)
  if info and info.needpull == 1 then
    threadpool:work(function()
      getglobal(cell:GetName() .. "Icon"):SetTexture("items/hand.png")
      local code, ret = BuddyManager:query_friend_info(info.uin, true)
      if code == ErrorCode.OK then
        self.define.NeedUpdateMyFriendList = true
        local fridData = ParseFriendData(ret)
        print("UpdateFriendIcon222", fridData)
        AddOrUpdateMyFriend(fridData)
        UpdateFriendHeadButton(cell:GetName(), fridData)
      end
    end)
  else
    UpdateFriendHeadButton(cell:GetName(), info)
  end
  if not info.is_online and info.uin ~= GetMiniCaptainUin() then
    getglobal(cell:GetName() .. "Icon"):SetGray(true)
  else
    getglobal(cell:GetName() .. "Icon"):SetGray(false)
  end
end

function MiniContentView:CellWillRecycle(tableView, cell)
  if not cell then
    return
  end
  cell:Hide()
end

function MiniContentView:AnimComplete(animID)
  print("MiniCenterActorAnimComplete:", animID)
  if self.playerView and self.playerView:IsShown() then
    local body = self.playerView:getActorBody()
    if body and animID == 100108 and body.getPlayerIndex and body:getPlayerIndex() > 0 then
      body:setAnimSwitchIsCall(false)
      local skinModel = body:getSkinID()
      if skinModel == 74 or skinModel == 75 or skinModel == 76 then
        local skinDef = DefMgr:getRoleSkinDef(skinModel)
        if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
          local horse = UIActorBodyManager:getHorseBody(skinDef.ChangeContact[0] + 0, false)
          body:detachUIModelView(self.playerView)
          horse:attachUIModelView(self.playerView)
          self:SetModelScale(horse, skinModel)
          self.playerModel = horse
        end
      end
      self.playerView:setRotateAngle(0)
    end
  end
end

function MiniContentView:SetModelScale(playerModel, skinID)
  if self:IsInTable(skinID, self.modelViewScaleOf80) then
    playerModel:setScale(0.5)
  elseif self:IsInTable(skinID, self.modelViewScaleOf90) or skinID == 0 then
    playerModel:setScale(0.6)
  else
    playerModel:setScale(0.7)
  end
end

function MiniContentView:GetPlayerModelView()
  return self.playerView
end

function MiniContentView:UpdateBottomFriendsList(tabview, idx)
  local cell, uiidx = tabview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "MiniContentBottomFriendsList" .. uiidx, "MiniContentBottomFriendsIconTemplate", "MiniContentBottomFriendsList")
  else
    cell:Show()
  end
  local index = idx + 1
  if index <= #friendservice.myfriends then
    local info = friendservice.myfriends[index]
    self:UpdateBottomFriendIcon(cell, info)
  else
    self:UpdateBottomFriendIcon(cell, nil)
  end
  cell:SetClientUserData(0, index)
  return cell
end

function MiniContentView:UpdateBottomFriendIcon(cell, info)
  print("UpdateBottomFriendIcon", info)
  local normal = getglobal(cell:GetName() .. "FrameNormal")
  local push = getglobal(cell:GetName() .. "FramePushedBG")
  if info == nil then
    normal:SetTextureHuiresXml("ui/mobile/texture2/index.xml")
    normal:SetTexUV("btn_addfriends")
    push:SetTextureHuiresXml("ui/mobile/texture2/index.xml")
    push:SetTexUV("btn_addfriends")
    return
  end
  if info and info.needpull == 1 then
    threadpool:work(function()
      getglobal(cell:GetName() .. "FrameNormal"):SetTexture("items/hand.png")
      local code, ret = BuddyManager:query_friend_info(info.uin, true)
      if code == ErrorCode.OK then
        self.define.NeedUpdateMyFriendList = true
        local fridData = ParseFriendData(ret)
        print("UpdateFriendIcon222", fridData)
        AddOrUpdateMyFriend(fridData)
        self:UpdateFriendHeadButton(cell:GetName(), fridData)
      end
    end)
  else
    self:UpdateFriendHeadButton(cell:GetName(), info)
  end
  if not info.is_online and info.uin ~= GetMiniCaptainUin() then
    getglobal(cell:GetName() .. "FrameNormal"):SetGray(true)
  else
    getglobal(cell:GetName() .. "FrameNormal"):SetGray(false)
  end
end

function MiniContentView:UpdateFriendHeadButton(headbutton, fridData)
  Log("UpdateFriendHeadButton222 " .. headbutton)
  if fridData.headurl and fridData.headurl ~= "" then
    HeadCtrl:SetPlayerHead(headbutton .. "FrameNormal", 1, fridData.headurl)
    HeadCtrl:SetPlayerHead(headbutton .. "FramePushedBG", 1, fridData.headurl)
  else
    HeadCtrl:SetPlayerHeadByUin(headbutton .. "FrameNormal", fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
    HeadCtrl:SetPlayerHeadByUin(headbutton .. "FramePushedBG", fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
  end
  if t_exhibition:CheckProfileBlackStat(fridData.uin) then
    getglobal(headbutton .. "FrameNormal"):SetTextureCentrally("ui/snap_jubao.png")
    getglobal(headbutton .. "FramePushedBG"):SetTextureCentrally("ui/snap_jubao.png")
  end
end

function MiniContentView:BottomCellWillRecycle(tableView, cell)
  if not cell then
    return
  end
  cell:Hide()
end
