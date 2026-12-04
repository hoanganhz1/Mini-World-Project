local activity_douluo_mainView = Class("activity_douluo_mainView", ClassList.UIBaseView)

function activity_douluo_mainView:Create(param)
  return ClassList.activity_douluo_mainView.new(param)
end

function activity_douluo_mainView:Init(param)
  self.super:Init(param)
end

function activity_douluo_mainView:InitView()
  self.root:SetFrameLevel(4)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:getChild("loader_bg"):setURL("ui/mobile/texture0/bigtex/img_douluobg01.png")
  self.root:getChild("loader_bg02"):setURL("ui/mobile/texture0/bigtex/img_douluobg02.png")
  self.widgets.loader_avatar = self.root:getChild("loader_avatar")
  self.player = nil
end

function activity_douluo_mainView:ShowBodyView()
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_main") then
    return
  end
  local player
  local roleview = self:GetActorView()
  if not roleview then
    return
  end
  roleview:detachActorBody()
  if lobbyIsAvtModel then
    player = UIActorBodyManager:getAvatarBody(97, false)
  else
    player = GetPlayer2Model()
  end
  if player == nil then
    return
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleview:attachActorBody(player, 0, false)
  else
    player:attachUIModelView(roleview, 0, false)
  end
  if lobbyIsAvtModel then
    player:setScale(0.83)
  else
    player:setScale(1)
  end
  roleview:setRotateAngle(0)
  player:setAnimSwitchIsCall(true)
  self.player = player
end

local dls_path = {
  "dl_white",
  "dl_yellow",
  "dl_purple",
  "dl_black",
  "dl_gules",
  "dl_golden"
}

function activity_douluo_mainView:RefreshHuan(mainMsg)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_main") then
    return
  end
  local roleview = self:GetActorView()
  mainMsg.level_info.huan_map = mainMsg.level_info.huan_map or {}
  local huans = {}
  for i, v in ipairs(mainMsg.level_info.huan_map) do
    if 0 < v then
      table.insert(huans, v)
    end
  end
  if 0 < #huans and self.player and not tolua.isnull(self.root) then
    local dt = 0.2
    local dtime = dt * #huans + 0.8
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      local index = 1
      GetInst("MiniUIScheduler"):regGloabel(function()
        self.player:playMotion(dls_path[huans[index]] .. index)
        if index >= #huans then
          index = 1
        else
          index = index + 1
        end
      end, dt, #huans - 1, nil, false)
    end, dtime, nil, nil, false)
  end
  self.widgets.image_title:setURL("ui://activity_douluo_comtitle/c_lang_title/douluo_maintitle_" .. get_game_lang())
end

function activity_douluo_mainView:RoleViewReset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_main") then
    return
  end
  local roleview = self:GetActorView()
  if roleview == nil then
    return
  end
  for i, v in pairs(dls_path) do
    roleview:deleteBackgroundEffect(v)
  end
  roleview:detachActorBody()
end

function activity_douluo_mainView:GetActorView()
  return self.widgets.loader_avatar:getOrInitModelView()
end
