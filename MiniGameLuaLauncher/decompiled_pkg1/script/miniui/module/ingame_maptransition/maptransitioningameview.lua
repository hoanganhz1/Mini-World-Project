local MapTransitionInGameView = Class("MapTransitionInGameView", ClassList.UIBaseView)

function MapTransitionInGameView:Create(param)
  return ClassList.MapTransitionInGameView.new(param)
end

function MapTransitionInGameView:Init()
  self.oldPos = {x = 0, y = 0}
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(500)
end

function MapTransitionInGameView:InitMainBtnGrapRect()
  local micbtn = getglobal("MicSwitchBtn")
  local left = micbtn:GetRealLeft()
  local top = micbtn:GetRealTop()
  local offset = UIFrameMgr:GetScreenEdge() or 0
  local width = micbtn:GetRealWidth()
  self.widgets.transitionBtn:setPosition(left - width - 10 + offset, top)
  local rect = self.root:transformRect({
    x = 0,
    y = 0,
    width = self.root:getSize().width,
    height = self.root:getSize().height
  }, self.root)
  self.widgets.transitionBtn:setDraggable(true)
  if rect and rect.x then
    rect.x = rect.x - self.widgets.transitionBtn:getParent():getX()
    self.widgets.transitionBtn:setDragBounds(rect)
  end
end

function MapTransitionInGameView:UpdateTitle()
  local nickName = AccountManager:getNickName()
  local title = GetS(50202, nickName)
  print("UpdateTitle--HongGee", title)
  self.widgets.title:setText(title)
end

function MapTransitionInGameView:UpdateMainBtnPicture(tagurl)
  local normal = self.widgets.transitionBtn:getChild("n3")
  local click = self.widgets.transitionBtn:getChild("n4")
  normal:setIcon(tagurl)
  click:setIcon(tagurl)
end

function MapTransitionInGameView:OnTouchBegin(obj, context)
end

function MapTransitionInGameView:OnTouchmove(obj, context)
  local inputEvent = context:getInput()
  local touch = inputEvent:getTouch()
  local delta = touch:getDelta()
  self.oldPos.x = self.widgets.transitionBtn:getPosition().x
  self.oldPos.y = self.widgets.transitionBtn:getPosition().y
  local newPosX = self.oldPos.x + delta.x
  local newPosY = self.oldPos.y - delta.y
  if newPosX < 0 then
    newPosX = 0
  end
  if newPosY < 0 then
    newPosY = 0
  end
  self.widgets.transitionBtn:setPosition(newPosX, newPosY)
end

function MapTransitionInGameView:UpdateGuide(time)
  self.widgets.guide:setVisible(true)
  local text = GetS(50204) .. "(" .. time .. "s" .. ")"
  self.widgets.guideText:setText(text)
end
