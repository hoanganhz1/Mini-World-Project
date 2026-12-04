local AIDebugMainView = Class("AIDebugMainView", ClassList.UIBaseView)

function AIDebugMainView:Create(param)
  return ClassList.AIDebugMainView.new(param)
end

function AIDebugMainView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(3)
  end
end

function AIDebugMainView:InitView()
  self:SetExplainCompVisible(false)
  self:InitExplainCompText()
  self:SetEmptyTipVisible(true)
end

function AIDebugMainView:GetGapBetweenBtn()
  if not self.widgets.pickActorBtn or not self.widgets.stretchBtn then
    return
  end
  local btnDistance = self.widgets.pickActorBtn:getY() - self.widgets.stretchBtn:getY()
  local btnWidth = self.widgets.stretchBtn:getWidth()
  return btnDistance - btnWidth
end

function AIDebugMainView:SetXInSafeArea(x)
  if not GameUI then
    return
  end
  if type(GameUI.GetSafeArea) ~= "function" then
    return
  end
  local safeArea = GameUI:GetSafeArea()
  if type(safeArea.GetLeft) ~= "function" or type(safeArea.GetRight) ~= "function" then
    return
  end
  local leftSafeArea = safeArea:GetLeft()
  local rightSafeArea = safeArea:GetRight()
  local dragBtnWidth = self.widgets.dragFrameBtn:getWidth()
  local halfDragBtnWidth = dragBtnWidth / 2
  local containerWidth = self.widgets.verticalContainer:getWidth()
  local canvasWidth = self.widgets.canvas:getWidth()
  local gap = self.widgets.canvasContainer:getX() - self.widgets.verticalContainer:getX() - containerWidth
  local curLeftX = x
  local curRightX = x + containerWidth + gap + canvasWidth
  local targetX = 0
  if leftSafeArea >= curLeftX then
    targetX = leftSafeArea
  elseif rightSafeArea <= curRightX then
    targetX = rightSafeArea - gap - canvasWidth - containerWidth
  else
    targetX = x
  end
  self.widgets.verticalContainer:setX(targetX)
end

function AIDebugMainView:SetYInSafeArea(y)
  if not self.widgets.dragFrameBtn or not self.widgets.verticalContainer then
    return
  end
  if not GameUI then
    return -1
  end
  if type(GameUI.GetSafeArea) ~= "function" then
    return -1
  end
  local safeArea = GameUI:GetSafeArea()
  if type(safeArea.GetTop) ~= "function" or type(safeArea.GetBottom) ~= "function" then
    return -1
  end
  local topSafeArea = safeArea:GetTop()
  local bottomSafeArea = safeArea:GetBottom()
  local dragBtnHeight = self.widgets.dragFrameBtn:getHeight()
  local containerHeight = self.widgets.verticalContainer:getHeight()
  local curBottomY = y + dragBtnHeight / 2
  local curTopY = curBottomY - containerHeight
  local targetY = 0
  if topSafeArea >= curTopY then
    targetY = topSafeArea
  elseif bottomSafeArea <= curBottomY then
    targetY = bottomSafeArea - containerHeight
  else
    targetY = curBottomY - containerHeight
  end
  self.widgets.verticalContainer:setY(targetY)
end

function AIDebugMainView:GetCanvasShrinkSize()
  if not self.widgets.stretchCanvasBtn or not self.widgets.canvas then
    return nil
  end
  local canvasStartPos = self.widgets.stretchCanvasBtn:getPosition()
  local canvasEndPos = self.widgets.canvas:getPosition()
  if type(canvasStartPos) ~= "table" or type(canvasEndPos) ~= "table" then
    return nil
  end
  return cc.p(canvasStartPos.x - canvasEndPos.x, canvasStartPos.y - canvasEndPos.y)
end

function AIDebugMainView:UpdateRunOneFrameBtnEnable()
  if not self.widgets.runOneFrameBtn or not self.widgets.startStopBtn then
    return
  end
  local isStop = self.widgets.startStopBtn:isSelected()
  local alphaValue = 0.7
  if isStop then
    alphaValue = 1
  end
  self.widgets.runOneFrameBtn:setAlpha(alphaValue)
  self.widgets.runOneFrameBtn:setTouchable(isStop)
end

function AIDebugMainView:InitExplainCompText()
  self:SetExplainCompTitle(self.widgets.stretchExplain, GetS(9400022))
  self:SetExplainCompTitle(self.widgets.pickExplain, GetS(9400023))
  self:SetExplainCompTitle(self.widgets.startStopExplain, GetS(9400024))
  self:SetExplainCompTitle(self.widgets.runOneFrameExplain, GetS(9400025))
  self:SetExplainCompTitle(self.widgets.dragExplain, GetS(9400026))
end

function AIDebugMainView:SetExplainCompTitle(comp, title)
  if not comp or type(title) ~= "string" then
    return
  end
  string.len(title)
  local titleComp = comp:getChild("title")
  if not titleComp then
    return
  end
  titleComp:setText(title)
end

function AIDebugMainView:SetExplainCompVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.widgets.explainVertical then
    return
  end
  self.widgets.explainVertical:setVisible(visible)
end

function AIDebugMainView:IsExplainCompVisible()
  if not self.widgets.explainVertical then
    return false
  end
  return self.widgets.explainVertical:isVisible()
end

function AIDebugMainView:SetEmptyTipVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.root then
    return
  end
  local emptyTipVisibleControl = self.root:getController("emptyTipVisible")
  if not emptyTipVisibleControl then
    return
  end
  if visible then
    emptyTipVisibleControl:setSelectedIndex(1)
  else
    emptyTipVisibleControl:setSelectedIndex(0)
  end
end
