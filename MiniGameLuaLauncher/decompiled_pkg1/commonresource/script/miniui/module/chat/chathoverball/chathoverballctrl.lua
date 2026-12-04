local ChatHoverBallCtrl = Class("ChatHoverBallCtrl", ClassList.UIBaseCtrl)

function ChatHoverBallCtrl:Create(param)
  return ClassList.ChatHoverBallCtrl.new(param)
end

function ChatHoverBallCtrl:Init(param)
  self.super:Init(param)
  self.define.msgStatus = {
    noMsg = 1,
    newMsg = 2,
    enter = 3
  }
  self.lastPos = {x = 0, y = 0}
  self.selectStatus = 1
  self.schedulerKey = nil
  self.ndelayCloseTime = 5
  self.btnHeight = 0
end

function ChatHoverBallCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.btnHeight = self.view.widgets.btn_hoverBall:getHeight()
end

function ChatHoverBallCtrl:Refresh()
  self.super:Refresh()
  local needHide = self:IsHoverBallNeedHide()
  if needHide then
    GetInst("MiniUIManager"):HideUI("ChatHoverBallAutoGen")
    return
  end
  self:refreshHoverBallStatus()
end

function ChatHoverBallCtrl:Reset()
  self.super:Reset()
end

function ChatHoverBallCtrl:FGUIHandleEvent(eventName)
end

function ChatHoverBallCtrl:Btn_hoverBallClick()
  standReportEvent("62", "SUSPENSION_BALL", "SuspensionBall", "click", {
    standby1 = self.selectStatus
  })
  if self.selectStatus == self.define.msgStatus.noMsg then
    self.selectStatus = self.define.msgStatus.enter
    self.view.widgets.btn_hoverBall:setY(0)
    self:SetViewDelayChange()
  else
    self.selectStatus = self.define.msgStatus.noMsg
    self:OpenFriendChatFream()
  end
end

function ChatHoverBallCtrl:OpenFriendChatFream()
  local friendlist = GetFriendList()
  table.sort(friendlist, MyFriendListSorter)
  threadpool:work(function()
    for key, value in pairs(friendlist or {}) do
      local fridData = GetFriendDataByUin(value.uin)
      if fridData and fridData.needpull and fridData.needpull < 3 and not fridData.headframe then
        fridData.needpull = fridData.needpull + 1
        local code, ret = QueryGriendInfo(value.uin)
        if code == ErrorCode.OK then
          OnFriendInfo(ret)
        end
      end
    end
    EnsureHasMiniCaption()
    local fridData = {
      uin = GetMiniCaptainUin()
    }
    FriendChat_OpenFrame(5100, FriendMgr.ChatFrame_Tab_Friend, fridData)
    UpdateMyFriendList(true)
  end)
  self.view:ShowChatTips()
  GetInst("MiniUIManager"):HideUI("ChatHoverBallAutoGen")
end

function ChatHoverBallCtrl:Btn_hoverBallTouchBegin(obj, context)
  if context.getInput then
    local evt = context:getInput()
    context:captureTouch()
    if evt and evt.getPosition then
      self.lastPos = evt:getPosition()
    end
  end
end

function ChatHoverBallCtrl:Btn_hoverBallTouchEnd(obj, context)
  self:refreshHoverBallStatus()
end

function ChatHoverBallCtrl:Btn_hoverBallTouchMove(obj, context)
  if context and context.getInput then
    local evt = context:getInput()
    if evt and evt.getPosition then
      local pos = evt:getPosition()
      if self.lastPos and next(self.lastPos) ~= nil then
        local y = self.view.widgets.btn_hoverBall:getPosition().y - self.lastPos.y + pos.y
        local x = self.view.widgets.btn_hoverBall:getPosition().x - self.lastPos.x + pos.x
        local miny = 0
        local minx = 0
        if y < miny then
          y = miny
        end
        if x < minx then
          x = minx
        end
        local maxy = GetScreenHeight() - (self.view.widgets.btn_hoverBall:getHeight() or 0)
        local maxx = GetScreenWidth() - (self.view.widgets.btn_hoverBall:getWidth() or 0)
        if y > maxy then
          y = maxy
        end
        if x > maxx then
          x = maxx
        end
        self.view.widgets.btn_hoverBall:setPosition(x, y)
      end
      self.lastPos = evt:getPosition()
    end
  end
end

function ChatHoverBallCtrl:SetViewDelayChange()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    if self.selectStatus == self.define.msgStatus.enter then
      self.selectStatus = self.define.msgStatus.noMsg
      self.view.widgets.btn_hoverBall:setY(-0.65 * self.btnHeight)
    end
  end, 0, 0, self.ndelayCloseTime, false)
end

function ChatHoverBallCtrl:IsHoverBallNeedHide()
  local isHide = false
  if not getglobal("PlayerExhibitionCenter"):IsShown() and not GetInst("MiniUIManager"):IsShown("TeamupMain") and (getglobal("MiniLobbyFrame"):IsShown() or getglobal("FriendFrame"):IsShown() or getglobal("PlayMainFrame"):IsShown()) then
    isHide = true
  end
  return isHide
end

function ChatHoverBallCtrl:refreshHoverBallStatus()
  local count1 = 0
  for uin, value in pairs(friendservice.myfriendsUnreadUinSet) do
    if value then
      count1 = count1 + 1
    end
  end
  local redTag = self.view.widgets.btn_hoverBall:getChild("redTag")
  redTag:setVisible(false)
  if 0 < count1 then
    self.selectStatus = self.define.msgStatus.newMsg
    self.view.widgets.btn_hoverBall:setY(-0.35 * self.btnHeight)
    redTag:setVisible(true)
  else
    self.view.widgets.btn_hoverBall:setY(-0.65 * self.btnHeight)
  end
end
