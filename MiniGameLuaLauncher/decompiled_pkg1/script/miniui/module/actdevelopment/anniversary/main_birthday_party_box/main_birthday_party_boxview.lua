local main_birthday_party_boxView = Class("main_birthday_party_boxView", ClassList.UIBaseView)

function main_birthday_party_boxView:Create(param)
  return ClassList.main_birthday_party_boxView.new(param)
end

function main_birthday_party_boxView:Init(param)
  self.super:Init(param)
end

function main_birthday_party_boxView:UpdateTaskPageBg()
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/board_bj.png")
end

function main_birthday_party_boxView:initView(status, config)
  self.widgets.tpBTN:setSelectedIndex(0)
  if status then
    if 0 < status.free_roll_count then
      self.widgets.textTips:setText(GetS(102658, status.free_roll_count))
      self.widgets.addPowerBtn:setGrayed(false)
      self.widgets.addPowerBtn:setTouchable(true)
    elseif 0 < status.video_roll_count then
      self.widgets.tpBTN:setSelectedIndex(1)
      self.widgets.textTips:setText(GetS(102659, status.video_roll_count, config.shareRoll.videoCount))
    else
      self.widgets.textTips:setText(GetS(102658, 0))
      self.widgets.addPowerBtn:setGrayed(true)
      self.widgets.addPowerBtn:setTouchable(false)
    end
  end
  local _trans = self.root:getTransition("t0")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play")
end

function main_birthday_party_boxView:ShowModelView()
  local actorView = self:GetActorView()
  if not actorView then
    return
  end
  self:DetachView(actorView)
  local actorBody = UIActorBodyManager:getMonsterBody(3899, false)
  if actorBody then
    actorBody:setScale(1)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actorBody, 3, false)
    else
      actorBody:attachUIModelView(actorView, 3, false)
    end
    actorBody:playMotion("baoxiang2_ui")
  end
  threadpool:delay(0.5, function()
    actorBody:playAnimBySeqId(100822)
  end)
end

function main_birthday_party_boxView:playAnim()
  local actorBody = UIActorBodyManager:getMonsterBody(3899, false)
  actorBody:playAnimBySeqId(100823)
  actorBody:stopMotion("baoxiang2_ui")
  threadpool:delay(0.5, function()
    actorBody:playMotion("baoxiang_ui")
  end)
  threadpool:delay(1.5, function()
    actorBody:playAnimBySeqId(100822)
    actorBody:stopMotion("baoxiang_ui")
    actorBody:playMotion("baoxiang2_ui")
  end)
end

function main_birthday_party_boxView:GetActorView()
  return self.widgets.modelview:getOrInitModelView()
end

function main_birthday_party_boxView:DetachView(actorView)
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
