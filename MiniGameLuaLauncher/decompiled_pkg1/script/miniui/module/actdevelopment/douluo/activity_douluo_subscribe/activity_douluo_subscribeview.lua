local activity_douluo_subscribeView = Class("activity_douluo_subscribeView", ClassList.UIBaseView)

function activity_douluo_subscribeView:Create(param)
  return ClassList.activity_douluo_subscribeView.new(param)
end

function activity_douluo_subscribeView:Init(param)
  self.super:Init(param)
end

function activity_douluo_subscribeView:InitView()
  self.root:SetFrameLevel(5)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:getChild("loader_bg01"):setURL("ui/mobile/texture0/bigtex/img_douluo_video_bg.png")
  self.root:getChild("loader_bg02"):setURL("ui/mobile/texture0/bigtex/img_douluo_frame.png")
  self.root:getChild("loader_bg03"):setURL("ui/mobile/texture0/bigtex/img_douluo_birds.png")
  self.root:getChild("m1_loader_video"):setURL("ui/mobile/texture0/bigtex/img_douluo_subscrible_bg.png")
  self.widgets.image_title:setURL("ui://activity_douluo_comtitle/c_lang_title/douluo_subscribetitle_" .. get_game_lang())
end

function activity_douluo_subscribeView:ShowBodyView()
  local model = AccountManager:getRoleModel()
  local player = GetPlayer2ModelByNum(model, 240)
  if player == nil then
    return
  end
  local roleview = self:GetActorView()
  if not roleview then
    return
  end
  local actorBody = roleview:getActorBody(0)
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleview:detachActorBody(actorBody)
    else
      actorBody:detachUIModelView(roleview)
    end
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleview:attachActorBody(player, 0, false)
  else
    player:attachUIModelView(roleview, 0, false)
  end
  roleview:setRotateAngle(0)
  player:setAnimSwitchIsCall(true)
  self.player = player
end

function activity_douluo_subscribeView:RoleViewReset()
  local model = AccountManager:getRoleModel()
  local player = GetPlayer2ModelByNum(model, 240)
  local roleview = self:GetActorView()
  if player == nil then
    return
  end
  if player.getPlayerIndex and player:getPlayerIndex() > 0 then
    local skinModel = player:getSkinID()
    if skinModel == 74 or skinModel == 75 or skinModel == 76 then
      local body = roleview:getActorBody()
      if body then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          roleview:detachActorBody(body)
        else
          body:detachUIModelView(roleview)
        end
      end
    elseif MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleview:detachActorBody(player)
    else
      player:detachUIModelView(roleview)
    end
  elseif MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleview:detachActorBody(player)
  else
    player:detachUIModelView(roleview)
  end
end

function activity_douluo_subscribeView:GetActorView()
  return self.root:getChild("loader_avatar"):getOrInitModelView()
end
