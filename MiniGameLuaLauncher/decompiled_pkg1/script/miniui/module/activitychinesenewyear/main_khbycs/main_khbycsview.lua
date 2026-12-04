local main_khbycsView = Class("main_khbycsView", ClassList.UIBaseView)

function main_khbycsView:Create(param)
  return ClassList.main_khbycsView.new(param)
end

function main_khbycsView:Init(param)
  self.super:Init(param)
end

function main_khbycsView:InitView()
  self.widgets.timeTxt = self.root:getChild("timeTxt")
  for i = 1, 8 do
    local key = string.format("count%dTxt", i)
    self.widgets[key] = self.root:getChild(key)
  end
  self.widgets.countDownTxt2 = self.root:getChild("countDownTxt2")
  self.widgets.getAwardTxt2 = self.root:getChild("getAwardTxt2")
  self.widgets.timeText3 = self.root:getChild("timeText3")
  self.widgets.timeText2 = self.root:getChild("timeText2")
  self.widgets.getState = self.root:getChild("getState")
  self.widgets.getState2 = self.root:getChild("getState2")
  self.widgets.progressBar = self.root:getChild("progressBar")
  self.widgets.r_title_number = self.root:getChildByPath("currency1.r_title_number")
  self.widgets.loader_bg = self.root:getChild("loader_bg")
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/img_board_khbycs.png")
  self.widgets.pcount1 = self.root:getChild("pcount1")
  self.widgets.pcount2 = self.root:getChild("pcount2")
  self.widgets.pcount3 = self.root:getChild("pcount3")
  self.widgets.pcount4 = self.root:getChild("pcount4")
end

function main_khbycsView:GetModelView()
  return self.widgets.modelview
end

function main_khbycsView:ShowModelView()
  local monsterId = 3898
  local isBlcok = false
  local actorView = self:GetActorView()
  if not actorView then
    return
  end
  self:DetachView()
  actorView:setCameraWidthFov(30)
  actorView:setCameraLookAt(100, 100, -200, 0, 0, 0)
  actorView:setActorPosition(-16, -70, 50)
  actorView:setRotateAngle(0)
  local scale = 0.8
  if isBlcok then
    GetClientInfo():setBlockNode(actorView, monsterId, 0, scale)
  else
    local actorbody = UIActorBodyManager:getMonsterBody(monsterId, false)
    if actorbody then
      actorbody:setScale(scale)
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:attachActorBody(actorbody, 0, false)
      else
        actorbody:attachUIModelView(actorView, 0, false)
      end
      UIActorBodyManager:playMotion(actorbody, "ui_3898_1")
    end
  end
end

function main_khbycsView:DetachView()
  local actorView = self:GetActorView()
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

function main_khbycsView:GetActorView()
  return self.widgets.modelview:getOrInitModelView()
end
