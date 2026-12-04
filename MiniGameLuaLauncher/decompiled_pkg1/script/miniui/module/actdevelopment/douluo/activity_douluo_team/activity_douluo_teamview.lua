local activity_douluo_teamView = Class("activity_douluo_teamView", ClassList.UIBaseView)

function activity_douluo_teamView:Create(param)
  return ClassList.activity_douluo_teamView.new(param)
end

function activity_douluo_teamView:Init(param)
  self.super:Init(param)
end

function activity_douluo_teamView:InitView()
  self.root:SetFrameLevel(5)
  local bg_loader = self.root:getChild("loader_bg")
  bg_loader:setURL("ui/mobile/texture0/bigtex/img_douluo_team_bg.png")
  local team_pic_scroll = self.root:getChild("loader_img_douluo_team_pic_scroll_back_50")
  team_pic_scroll:setURL("ui/mobile/texture0/bigtex/img_douluo_team_pic_scroll_back_50.png")
  local loader_bg_green = self.root:getChildByPath("loader_bg_green.loader_bg_green")
  loader_bg_green:setURL("ui/mobile/texture0/bigtex/img_douluo_invite_green.png")
  local loader_bg_yellow = self.root:getChildByPath("loader_bg_yellow.loader_bg_yellow")
  loader_bg_yellow:setURL("ui/mobile/texture0/bigtex/img_douluo_invite_tint.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.schedulerKeysA = {}
  self.schedulerKeysB = {}
  self.players = {}
  self.dls_path = {
    "dl_white",
    "dl_yellow",
    "dl_purple",
    "dl_black",
    "dl_gules",
    "dl_golden"
  }
  self.widgets.image_title:setURL("ui://activity_douluo_comtitle/c_lang_title/douluo_teamtitle_" .. get_game_lang())
end

function activity_douluo_teamView:ShowOtherBodyView(teamData, showIndex)
  local roleview = self:GetActorView(showIndex)
  if not roleview then
    return
  end
  self:RoleViewReset(nil, roleview)
  local player = self:getPlayerByModelAndSkin(teamData.role_module)
  if player == nil then
    return
  end
  roleview:attachActorBody(player, 0, false)
  if lobbyIsAvtModel then
    player:setScale(0.83)
  else
    player:setScale(1)
  end
  roleview:setRotateAngle(0)
  player:setAnimSwitchIsCall(true)
  self.players[showIndex] = player
end

function activity_douluo_teamView:ShowSelfBodyView()
  local skinModel = AccountManager:getRoleSkinModel()
  local skinId = 0
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      skinId = skinDef.ID
    end
  end
  local module = AccountManager:getRoleModel()
  local player
  local roleview = self:GetActorView(1)
  if not roleview then
    return
  end
  self:RoleViewReset(player, roleview)
  if lobbyIsAvtModel then
    player = UIActorBodyManager:getAvatarBody(97, false)
  else
    player = self:getPlayerByModelAndSkin(tostring(module) .. "_" .. skinId)
  end
  if player == nil then
    return
  end
  roleview:attachActorBody(player, 0, false)
  if lobbyIsAvtModel then
    player:setScale(0.83)
  else
    player:setScale(1)
  end
  roleview:setRotateAngle(0)
  player:setAnimSwitchIsCall(true)
  self.players[1] = player
end

function activity_douluo_teamView:GetActorView(teamIndex)
  local avatarItem = self.root:getChild("comp_0" .. tostring(teamIndex))
  local loader_avatar = avatarItem:getChild("loader_avatar")
  return loader_avatar:getOrInitModelView()
end

function activity_douluo_teamView:ResetAllBodyView()
  for i = 1, 7 do
    if self.players and self.players[i] then
      local roleview = self:GetActorView(i)
      self:RoleViewReset(self.players[i], roleview)
    end
  end
  self.players = nil
  if self.schedulerKeysA then
    for k, v in pairs(self.schedulerKeysA) do
      GetInst("MiniUIScheduler"):unreg(v)
      self.schedulerKeysA[k] = nil
    end
  end
  self.schedulerKeysA = nil
  if self.schedulerKeysB then
    for k, v in pairs(self.schedulerKeysB) do
      GetInst("MiniUIScheduler"):unreg(v)
      self.schedulerKeysB[k] = nil
    end
  end
  self.schedulerKeysB = nil
end

function activity_douluo_teamView:RoleViewReset(player, roleview)
  for i, v in pairs(self.dls_path) do
    roleview:deleteBackgroundEffect(v)
  end
  roleview:detachActorBody()
end

function activity_douluo_teamView:RefreshHuan()
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_teamAutoGen") and tolua.isnull(self.root) then
    return
  end
  if self.schedulerKeysA then
    for k, v in pairs(self.schedulerKeysA) do
      GetInst("MiniUIScheduler"):unreg(v)
      self.schedulerKeysA[k] = nil
    end
  end
  if self.schedulerKeysB then
    for k, v in pairs(self.schedulerKeysB) do
      GetInst("MiniUIScheduler"):unreg(v)
      self.schedulerKeysB[k] = nil
    end
  end
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_team") then
    return
  end
  self.mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  local teamList = {}
  if not (self.mainMsg and self.mainMsg.team) or #self.mainMsg.team <= 0 then
    table.insert(teamList, self.mainMsg.level_info)
  else
    teamList = self.mainMsg.team
  end
  local huans = {}
  for i = 1, #teamList do
    if teamList[i].huan_map then
      huans[i] = {}
      for k, v in ipairs(teamList[i].huan_map) do
        if 0 < v then
          table.insert(huans[i], v)
        end
      end
      if 0 < #huans[i] and self.players[i] and not tolua.isnull(self.root) then
        local dt = 0.2
        local dtime = dt * #huans[i] + 0.8
        self.schedulerKeysA[i] = GetInst("MiniUIScheduler"):regGloabel(function()
          local index = 1
          self.schedulerKeysB[i] = GetInst("MiniUIScheduler"):regGloabel(function()
            self.players[i]:playMotion(self.dls_path[huans[i][index]] .. index)
            if index >= #huans[i] then
              index = 1
            else
              index = index + 1
            end
          end, dt, #huans[i] - 1, nil, false)
        end, dtime, nil, nil, false)
      end
    end
  end
end

function activity_douluo_teamView:getPlayerByModelAndSkin(model_skin)
  if not model_skin then
    return nil
  end
  local model, skinId = string.match(model_skin, "(%d+)_(%d+)")
  local player
  if skinId and tonumber(skinId) > 0 then
    player = UIActorBodyManager:getSkinBodyWithoutCache(tonumber(skinId))
  else
    player = UIActorBodyManager:getRoleBodyWithoutCache(tonumber(model) - 1)
  end
  return player
end
