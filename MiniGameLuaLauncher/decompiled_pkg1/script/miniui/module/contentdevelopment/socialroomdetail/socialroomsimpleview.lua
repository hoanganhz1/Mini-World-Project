local SocialRoomSimpleView = Class("SocialRoomSimpleView", ClassList.UIBaseView)

function SocialRoomSimpleView:Create(param)
  return ClassList.SocialRoomSimpleView.new(param)
end

function SocialRoomSimpleView:Init(param)
  self.super:Init(param)
  self.teamBtnBubbleCache = {}
end

function SocialRoomSimpleView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  local screenEdgeOffset = (UIFrameMgr:GetScreenEdge() or 0) - 10
  if 0 < screenEdgeOffset then
    self.widgets.edgeObj:setWidth(screenEdgeOffset)
  end
  if screenEdgeOffset ~= 0 then
    self.widgets.changeChanelBtn:setX(self.widgets.changeChanelBtn:getX() - screenEdgeOffset)
  end
  self:resetChanelBubbleLevel()
  self:setChangeChanelBubbleState(false)
end

function SocialRoomSimpleView:setChangeChanelBtnState(state)
  if YouMeVoiceMgr:configIsOpen() then
    self.widgets.changeChanelBtn:setVisible(state)
  else
    self.widgets.changeChanelBtn:setVisible(false)
  end
end

function SocialRoomSimpleView:setChangeChanelBubbleState(state)
  self.widgets.chanelBubble:setVisible(state)
end

function SocialRoomSimpleView:resetChanelBubbleLevel()
  self.widgets.chanelBubble:setSortingOrder(21)
end

function SocialRoomSimpleView:ShowTeamBtnBubble(contentText, bubbleType)
  if not GetInst("SocialHallDataMgr"):GetBubbleSwitch() then
    return
  end
  local alignOldNode = getglobal("GongNengFrameTeamBtn")
  if "string" == type(contentText) and alignOldNode then
    table.insert(self.teamBtnBubbleCache, {content = contentText, type = bubbleType})
    self:ExcuteTeamBtnBubbleShow()
  end
end

function SocialRoomSimpleView:ResetComponent(refNodeInfo, bubbleNode, rootNode, desc)
  if not refNodeInfo or not bubbleNode then
    return
  end
  desc = desc or "unknow"
  local rect = getNodeRect(refNodeInfo)
  local clientWidth, clientHeight = GetClientInfo():getClientWindowSize(0, 0)
  local size = rootNode:getSize()
  local width = rect:getWidth()
  local height = rect:getHeight()
  local edge = 0
  local wpos = {
    x = rect:getLeft() + width * refNodeInfo.dir.x + edge,
    y = rect.getTop() + height * refNodeInfo.dir.y
  }
  MiniLog("\230\176\148\230\179\161\231\187\132\228\187\182:", desc, ",\228\189\141\231\189\174-\230\176\148\230\179\161 wpos.x=", wpos.x, ",wpos.y=", wpos.y, ",width=", width, ",height=", height)
  local lpos = rootNode:globalToLocal(wpos)
  lpos.y = lpos.y / clientHeight * size.height
  lpos.x = lpos.x / clientWidth * size.width
  bubbleNode:setPosition(lpos.x, lpos.y)
end

function SocialRoomSimpleView:ExcuteTeamBtnBubbleShow()
  if self.isTeamBtnBubbleWorking or #self.teamBtnBubbleCache == 0 then
    return false
  end
  if not GetInst("SocialHallDataMgr"):GetBubbleSwitch() then
    self.teamBtnBubbleCache = {}
    return false
  end
  local alignOldNode = getglobal("GongNengFrameTeamBtn")
  if not alignOldNode then
    return false
  end
  local contentText = self.teamBtnBubbleCache[1].content
  local bubbleType = self.teamBtnBubbleCache[1].type
  table.remove(self.teamBtnBubbleCache, 1)
  self.isTeamBtnBubbleWorking = true
  self.bubbleType = bubbleType
  self.widgets.teamBubbleContent:setText(contentText)
  threadpool:work(function()
    threadpool:wait(0)
    local t = self.root:getTransition("teamBubbleAutoHide")
    t:stop()
    self.widgets.teamBubble:setVisible(true)
    self.widgets.teamBubble:setAlpha(1)
    local refNodeInfo = {}
    refNodeInfo.isFGUI = false
    refNodeInfo.node = alignOldNode
    refNodeInfo.arrowDir = 1
    refNodeInfo.dir = {
      x = -2.616,
      y = 1,
      w = 1,
      y = 1
    }
    self:ResetComponent(refNodeInfo, self.widgets.teamBubble, GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), "teamBubble")
    GetInst("MiniUIScheduler"):regPrivate(self.widgets.teamBubble, function()
      if tolua.isnull(self.root) then
        return
      end
      self.isTeamBtnBubbleWorking = false
      self.bubbleType = nil
      if not self:ExcuteTeamBtnBubbleShow() then
        GetInst("MiniUIComponents"):run(t, "Transition.play", function()
          self.widgets.teamBubble:setVisible(false)
        end)
      end
    end, 0, 0, 3, false)
  end)
  return true
end

function SocialRoomSimpleView:ShowFriendBubble(contentText)
  if not GetInst("SocialHallDataMgr"):GetBubbleSwitch() then
    return
  end
  self.widgets.friendBubbleContent:setText(contentText)
  local t = self.root:getTransition("friendBubbleAutoHide")
  t:stop()
  self.widgets.friendBubble:setVisible(true)
  self.widgets.friendBubble:setAlpha(1)
  GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    self.widgets.friendBubble:setVisible(false)
    self.bubbleType = nil
  end, 1, 3)
end

function SocialRoomSimpleView:ShowChangeChanelBubble(contentText)
  self.widgets.chanelBubbleContent:setText(contentText)
  local t = self.root:getTransition("changeChanelBuddleAutoHide")
  t:stop()
  self.widgets.changeChanelBtn:setVisible(true)
  local refNodeInfo = {}
  refNodeInfo.isFGUI = true
  refNodeInfo.node = self.widgets.changeChanelBtn
  refNodeInfo.arrowDir = 1
  refNodeInfo.dir = {
    x = -2.6799999999999997,
    y = 1,
    w = 1,
    y = 1
  }
  self.widgets.chanelBubble:setVisible(true)
  self:ResetComponent(refNodeInfo, self.widgets.chanelBubble, self.root, "chanelBubble")
  self.widgets.chanelBubble:setAlpha(1)
  GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    self.widgets.chanelBubble:setVisible(false)
  end)
end

function SocialRoomSimpleView:UpdatePlayerCntLabel(cur, max)
  if 0 < max then
    self.widgets.playerCnt:setText(string.format("[color=#C3C3C3]%s:[/color]  %d/%d", GetS(154) or "", cur, max))
  else
    self.widgets.playerCnt:setText(string.format("[color=#C3C3C3]%s:[/color]  %d", GetS(154) or "", cur))
  end
end

function SocialRoomSimpleView:UpdateMatchProgress(current, totla, str)
  print("SocialRoomSimpleView:UpdateMatchProgress str = ", str)
  if str then
    local progressTxt = self.widgets.comp_match:getChild("title_progress")
    progressTxt:setText(str)
    self.widgets.comp_match:setVisible(true)
  end
  self.widgets.btn_cancelMatch:setTouchable(current < totla)
end
