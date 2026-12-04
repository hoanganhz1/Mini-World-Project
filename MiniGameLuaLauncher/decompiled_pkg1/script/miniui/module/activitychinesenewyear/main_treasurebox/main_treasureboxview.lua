local main_treasureboxView = Class("main_treasureboxView", ClassList.UIBaseView)

function main_treasureboxView:Create(param)
  return ClassList.main_treasureboxView.new(param)
end

function main_treasureboxView:Init(param)
  self.super:Init(param)
end

function main_treasureboxView:UpdateTaskPageBg()
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/img_treasurebox_bg.png")
  self.widgets.bgLight:setURL("ui/mobile/texture0/bigtex/bglight.png")
end

function main_treasureboxView:initView(status, config)
  self.widgets.tpBTN:setSelectedIndex(0)
  if status then
    if 0 < status.free_roll_count then
      self.widgets.textTips:setText("\228\187\138\230\151\165\229\133\141\232\180\185" .. status.free_roll_count .. "\230\172\161")
      self.widgets.addPowerBtn:setGrayed(false)
      self.widgets.addPowerBtn:setTouchable(true)
    elseif 0 < status.video_roll_count then
      self.widgets.tpBTN:setSelectedIndex(1)
      self.widgets.textTips:setText("\228\187\138\230\151\165\228\184\138\233\153\144[color=#ffda0a]" .. status.video_roll_count .. "[/color]/" .. config.shareRoll.videoCount .. "\230\172\161")
    else
      self.widgets.textTips:setText("\228\187\138\230\151\165\229\133\141\232\180\1850\230\172\161")
      self.widgets.addPowerBtn:setGrayed(true)
      self.widgets.addPowerBtn:setTouchable(false)
    end
  end
end

function main_treasureboxView:ShowModelView()
  local actorView = self:GetActorView()
  if not actorView then
    return
  end
  self:DetachView(actorView)
  actorView:setCameraWidthFov(30)
  actorView:setCameraLookAt(100, 100, -200, 0, 0, 0)
  actorView:setActorPosition(-30, -90, 50)
  actorView:setRotateAngle(0)
  local actorBody = UIActorBodyManager:getMonsterBody(3899, false)
  if actorBody then
    actorBody:setScale(0.7)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actorBody, 0, false)
    else
      actorBody:attachUIModelView(actorView, 0, false)
    end
    UIActorBodyManager:playMotion(actorBody, "baoxiang2_ui")
  end
end

function main_treasureboxView:playAnim()
  local actorBody = UIActorBodyManager:getMonsterBody(3899, false)
  actorBody:playAnimBySeqId(100814)
  UIActorBodyManager:stopMotion(actorBody, "baoxiang2_ui")
  threadpool:delay(0.5, function()
    UIActorBodyManager:playMotion(actorBody, "baoxiang_ui")
  end)
  threadpool:delay(1.5, function()
    actorBody:playAnimBySeqId(100100)
    UIActorBodyManager:stopMotion(actorBody, "baoxiang_ui")
    UIActorBodyManager:playMotion(actorBody, "baoxiang2_ui")
  end)
end

function main_treasureboxView:GetActorView()
  return self.widgets.modelview:getOrInitModelView()
end

function main_treasureboxView:DetachView(actorView)
  if not actorView then
    return
  end
  local actor = actorView:getActorBody()
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
  end
  actorView:detachRootNode()
end
