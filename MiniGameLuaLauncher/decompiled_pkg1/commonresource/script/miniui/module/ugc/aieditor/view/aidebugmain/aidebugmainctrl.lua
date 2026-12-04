local AIDebugMainCtrl = Class("AIDebugMainCtrl", ClassList.UIBaseCtrl)

function AIDebugMainCtrl:Create(param)
  return ClassList.AIDebugMainCtrl.new(param)
end

function AIDebugMainCtrl:Init(param)
  self.super:Init(param)
  self.define.FRAMESTATE = {SHRINK = 1, EXPAND = 2}
end

function AIDebugMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self._aiMsgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._aiEventList = self:AIEventTab()
  self._aiMsgHandler:regByEventTab(self._aiEventList)
  self.model:SetFrameState(self.define.FRAMESTATE.EXPAND)
  local gapBetweenBtn = self.view:GetGapBetweenBtn()
  self.model:SetLeftBtnGap(gapBetweenBtn)
  self:CreateStageLayer()
  self:RegisterTick()
end

function AIDebugMainCtrl:CreateStageLayer()
  if not self.view.widgets.canvas then
    return
  end
  self.stageLayer = ClassList.AIEditorStageLayer.new({
    root = self.view.widgets.canvas
  })
end

function AIDebugMainCtrl:AIEventTab()
  local retTab = {}
  return retTab
end

function AIDebugMainCtrl:Refresh()
  self.super:Refresh()
  self:StageRefresh()
  self.view:UpdateRunOneFrameBtnEnable()
end

function AIDebugMainCtrl:StageRefresh()
  if not self.stageLayer then
    return
  end
  self.stageLayer:OnRefresh()
end

function AIDebugMainCtrl:Reset()
  self.super:Reset()
  self:KillRunningTween()
  self:KillRunningExplainTween()
  self:StopQuestionTimer()
end

function AIDebugMainCtrl:Remove()
  self.super:Reset()
  if self._aiMsgHandler and self._aiEventList and type(self._aiMsgHandler.unregByEventTab) == "function" then
    self._aiMsgHandler:unregByEventTab(self._aiEventList)
  end
end

function AIDebugMainCtrl:KillRunningTween()
  local runningGTween = self.model:GetRunningGTween()
  if runningGTween and type(runningGTween.kill) == "function" then
    runningGTween:kill()
  end
end

function AIDebugMainCtrl:KillRunningExplainTween()
  local runningGTween = self.model:GetRunningExplainGTween()
  if runningGTween and type(runningGTween.kill) == "function" then
    runningGTween:kill()
  end
end

function AIDebugMainCtrl:FGUIHandleEvent(eventName)
end

function AIDebugMainCtrl:OnTick()
  if not self.model then
    return
  end
  local actorObjID = self.model:GetBTreeObjID()
  if type(actorObjID) ~= "number" then
    return
  end
  if not CurWorld or type(CurWorld.getActorMgr) ~= "function" then
    return
  end
  local actorMgr = CurWorld:getActorMgr()
  if not actorMgr or type(actorMgr.findActorByWID) ~= "function" then
    return
  end
  local actor = actorMgr:findActorByWID(actorObjID)
  if not actor then
    return
  end
  local btreeID = self.model:GetBTreeID()
  if type(btreeID) ~= "number" then
    return
  end
  local btreeIns = BTManager and BTManager:GetInstance(btreeID)
  if not btreeIns then
    return
  end
  local btRootNode = btreeIns:GetNodeByKey(1)
  if not btRootNode then
    return
  end
  local result = {}
  self:IteratorBtree(btRootNode, result)
end

function AIDebugMainCtrl:IteratorBtree(btreeNodeBase, result)
  self.model:AddBTreeDepth()
  if not btreeNodeBase then
    return
  end
  if type(btreeNodeBase.GetChildrenNum) ~= "function" or type(btreeNodeBase.GetChildByIndex) ~= "function" or type(btreeNodeBase.GetNodeId) ~= "function" or type(btreeNodeBase.GetRunResult) ~= "function" or type(btreeNodeBase.IsActive) ~= "function" then
    return
  end
  local AIEditorFactory = GetInst("AIEditorFactory")
  if not AIEditorFactory or type(AIEditorFactory.GetLuaNode) ~= "function" then
    return
  end
  if type(btreeNodeBase.GetType) == "function" then
    local btreeNodeType = btreeNodeBase:GetType()
  end
  local nodeUUID = btreeNodeBase:GetNodeId()
  local runRet = btreeNodeBase:GetRunResult()
  local isActive = btreeNodeBase:nodeIsActive()
  result[nodeUUID] = runRet
  local uiNode = AIEditorFactory:GetLuaNode(nodeUUID)
  if uiNode and type(uiNode.SetIsSelected) == "function" then
    local isShowRect = false
    local styleIndex = 0
    local uiNodeCfg = uiNode:GetCfg()
    if uiNodeCfg.RunSort == 0 then
      isActive = false
    end
    if uiNode._decoratorNodes and 0 < #uiNode._decoratorNodes then
      local decoratorNode = self:FindDecoratorWithResult(uiNode._decoratorNodes)
      if decoratorNode and type(decoratorNode.uuid) == "string" then
        local tmpUUId = decoratorNode.uuid
        runRet = result[tmpUUId]
      end
    end
    if isActive and runRet == BTEnum.BTNODERESULT.FAIL then
      isShowRect = true
      styleIndex = 2
    elseif isActive and runRet == BTEnum.BTNODERESULT.SUCCESS then
      isShowRect = true
      styleIndex = 1
    elseif isActive and runRet == BTEnum.BTNODERESULT.WAIT then
      isShowRect = true
      styleIndex = 3
    else
      isShowRect = false
      styleIndex = 0
    end
    if uiNode._modifyNode then
    elseif isShowRect then
      uiNode:SetIsSelected(true, styleIndex)
    else
      uiNode:SetIsSelected(false)
    end
  end
  local childrenNum = btreeNodeBase:GetChildrenNum()
  if childrenNum == 0 then
    return
  end
  for index = 1, childrenNum do
    local btreeIndex = index - 1
    local childBtreeNodeBase = btreeNodeBase:GetChildByIndex(btreeIndex)
    self:IteratorBtree(childBtreeNodeBase, result)
  end
end

function AIDebugMainCtrl:FindDecoratorWithResult(decoratorNodes)
  if type(decoratorNodes) ~= "table" or #decoratorNodes == 0 then
    return nil
  end
  for index, decoratorNode in ipairs(decoratorNodes) do
    if type(decoratorNode.GetCfg) == "function" then
      local decoratorCfg = decoratorNode:GetCfg()
      if decoratorCfg.ID and decoratorCfg.ID ~= 200002 and decoratorCfg.ID ~= 200003 then
        return decoratorCfg
      end
    end
  end
  return nil
end

function AIDebugMainCtrl:UpdateBtNodeBlockValue(btreeID, btreeNodeUUID, paramTb)
  if type(btreeID) ~= "number" or type(btreeNodeUUID) ~= "string" or type(paramTb) ~= "table" then
    return
  end
  if not self.model then
    return
  end
  local debugBTreeID = self.model:GetBTreeID()
  if debugBTreeID ~= btreeID then
    return
  end
  local AIEditorFactory = GetInst("AIEditorFactory")
  local AIDataAdapter = GetInst("AIDataAdapter")
  if not (AIEditorFactory and type(AIEditorFactory.GetLuaNode) == "function" and AIDataAdapter) or type(AIDataAdapter.GetSpliceWholeBlockValue) ~= "function" then
    return
  end
  local uiNode = AIEditorFactory:GetLuaNode(btreeNodeUUID)
  if not uiNode or type(uiNode.SetBlockValue) ~= "function" or type(uiNode.GetCfg) ~= "function" then
    return
  end
  local nodeCfg = uiNode:GetCfg()
  local blockValue = AIDataAdapter:GetSpliceWholeBlockValue(nodeCfg, paramTb)
  uiNode:SetBlockValue(blockValue)
end

function AIDebugMainCtrl:RegisterTick()
  local UGCMgr = UGCGetInst("UGCMgr")
  if not UGCMgr then
    return
  end
  UGCMgr:AddMgrInstance(self)
end

function AIDebugMainCtrl:ShrinkAnimation()
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return
  end
  local canvasStartPos = self.view.widgets.stretchCanvasBtn:getPosition()
  local canvasShrinkSize = self.view:GetCanvasShrinkSize()
  local btnEndPos = self.view.widgets.stretchBtn:getPosition()
  local btnStartStopPos = self.view.widgets.startStopBtn:getPosition()
  local btnRunOneFramePos = self.view.widgets.runOneFrameBtn:getPosition()
  local btnPickActorPos = self.view.widgets.pickActorBtn:getPosition()
  local btnDragFramePos = self.view.widgets.dragFrameBtn:getPosition()
  local startStopShrinkSize = btnStartStopPos.y - btnEndPos.y
  local runOneFrameShrinkSize = btnRunOneFramePos.y - btnEndPos.y
  local pickActorShrinkSize = btnPickActorPos.y - btnEndPos.y
  local dragFrameShrinkSize = btnDragFramePos.y - btnEndPos.y
  self:KillRunningTween()
  local gTweener = GTween:to(1, 0, 0.5):setRepeat(0)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onStart", function(tweener)
    if not ClientCurGame or not ClientCurGame:isInGame() then
      return
    end
    self.model:SetRunningGTween(tweener)
    if not self.view.widgets.stretchBtn then
      return
    end
    self.view.widgets.stretchBtn:setTouchable(false)
  end)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onUpdate", function(tweener)
    if not ClientCurGame or not ClientCurGame:isInGame() then
      return
    end
    if not tweener or type(tweener.value) ~= "table" or type(tweener.value.x) ~= "number" then
      return
    end
    local value = tweener.value.x
    if not self.view.widgets.stretchCanvasBtn or not self.view.widgets.canvas then
      return
    end
    local targetPosX = canvasStartPos.x - (1 - value) * canvasShrinkSize.x
    local targetPosY = canvasStartPos.y - (1 - value) * canvasShrinkSize.y
    self.view.widgets.stretchCanvasBtn:setX(targetPosX)
    self.view.widgets.stretchCanvasBtn:setY(targetPosY)
    self.view.widgets.stretchCanvasBtn:setAlpha(value)
    self.view.widgets.canvas:setAlpha(value)
    if not (self.view.widgets.startStopBtn and self.view.widgets.runOneFrameBtn and self.view.widgets.pickActorBtn) or not self.view.widgets.dragFrameBtn then
      return
    end
    targetPosY = btnStartStopPos.y - (1 - value) * startStopShrinkSize
    self.view.widgets.startStopBtn:setY(targetPosY)
    self.view.widgets.startStopBtn:setX(btnEndPos.x)
    self.view.widgets.startStopBtn:setAlpha(value)
    targetPosY = btnRunOneFramePos.y - (1 - value) * runOneFrameShrinkSize
    self.view.widgets.runOneFrameBtn:setY(targetPosY)
    self.view.widgets.runOneFrameBtn:setX(btnEndPos.x)
    self.view.widgets.runOneFrameBtn:setAlpha(value)
    targetPosY = btnPickActorPos.y - (1 - value) * pickActorShrinkSize
    self.view.widgets.pickActorBtn:setY(targetPosY)
    self.view.widgets.pickActorBtn:setX(btnEndPos.x)
    self.view.widgets.pickActorBtn:setAlpha(value)
    targetPosY = btnDragFramePos.y - (1 - value) * dragFrameShrinkSize
    self.view.widgets.dragFrameBtn:setY(targetPosY)
    self.view.widgets.dragFrameBtn:setX(btnEndPos.x)
    self.view.widgets.dragFrameBtn:setAlpha(value)
    self.view.widgets.questionBtn:setAlpha(value)
    self.view.widgets.emptyTip:setAlpha(value)
  end)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onComplete", function()
    if not ClientCurGame or not ClientCurGame:isInGame() then
      return
    end
    self.model:SetRunningGTween(nil)
    if not self.view.widgets.stretchBtn then
      return
    end
    self.view.widgets.stretchBtn:setTouchable(true)
    if not self.view.widgets.stretchCanvasBtn or not self.view.widgets.canvas then
      return
    end
    self.view.widgets.stretchCanvasBtn:setVisible(false)
    self.view.widgets.canvas:setVisible(false)
    if not (self.view.widgets.startStopBtn and self.view.widgets.runOneFrameBtn and self.view.widgets.pickActorBtn) or not self.view.widgets.dragFrameBtn then
      return
    end
    self.view.widgets.startStopBtn:setVisible(false)
    self.view.widgets.runOneFrameBtn:setVisible(false)
    self.view.widgets.pickActorBtn:setVisible(false)
    self.view.widgets.dragFrameBtn:setVisible(false)
    self.view.widgets.questionBtn:setVisible(false)
    self.view.widgets.emptyTip:setVisible(false)
  end)
end

function AIDebugMainCtrl:ExpandAnimation()
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return
  end
  local canvasSize = self.model:GetCanvasSize()
  if type(canvasSize) ~= "table" or type(canvasSize.width) ~= "number" or type(canvasSize.height) ~= "number" then
    return
  end
  local canvasStartPos = self.view.widgets.canvas:getPosition()
  local btnStartPos = self.view.widgets.stretchBtn:getPosition()
  local btnHeight = self.view.widgets.stretchBtn:getHeight()
  local btnGap = self.model:GetLeftBtnGap()
  local pickActorExpandSize = 1 * (btnHeight + btnGap)
  local startStopExpandSize = 2 * (btnHeight + btnGap)
  local runOneFrameExpandSize = 3 * (btnHeight + btnGap)
  local dragFrameExpandSize = 4 * (btnHeight + btnGap)
  self:KillRunningTween()
  local gTweener = GTween:to(0, 1, 0.5):setRepeat(0)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onStart", function(tweener)
    if not ClientCurGame or not ClientCurGame:isInGame() then
      return
    end
    self.model:SetRunningGTween(tweener)
    if not self.view.widgets.stretchBtn then
      return
    end
    self.view.widgets.stretchBtn:setTouchable(false)
    if not self.view.widgets.stretchCanvasBtn or not self.view.widgets.canvas then
      return
    end
    self.view.widgets.stretchCanvasBtn:setVisible(true)
    self.view.widgets.canvas:setVisible(true)
    if not (self.view.widgets.startStopBtn and self.view.widgets.runOneFrameBtn and self.view.widgets.pickActorBtn) or not self.view.widgets.dragFrameBtn then
      return
    end
    self.view.widgets.startStopBtn:setVisible(true)
    self.view.widgets.runOneFrameBtn:setVisible(true)
    self.view.widgets.pickActorBtn:setVisible(true)
    self.view.widgets.dragFrameBtn:setVisible(true)
    self.view.widgets.questionBtn:setVisible(true)
    self.view.widgets.emptyTip:setVisible(true)
  end)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onUpdate", function(tweener)
    if not ClientCurGame or not ClientCurGame:isInGame() then
      return
    end
    if not tweener or type(tweener.value) ~= "table" or type(tweener.value.x) ~= "number" then
      return
    end
    local value = tweener.value.x
    if not self.view.widgets.stretchCanvasBtn or not self.view.widgets.canvas then
      return
    end
    local stretchBtnW = self.view.widgets.stretchCanvasBtn:getWidth()
    local stretchBtnH = self.view.widgets.stretchCanvasBtn:getHeight()
    local stretchBtnPivot = self.view.widgets.stretchCanvasBtn:getPivot()
    local targetPosX = canvasStartPos.x + value * canvasSize.width - stretchBtnW * stretchBtnPivot.x
    local targetPosY = canvasStartPos.y + value * canvasSize.height - stretchBtnH * stretchBtnPivot.y
    self.view.widgets.stretchCanvasBtn:setX(targetPosX)
    self.view.widgets.stretchCanvasBtn:setY(targetPosY)
    self.view.widgets.stretchCanvasBtn:setAlpha(value)
    self.view.widgets.canvas:setAlpha(value)
    if not (self.view.widgets.startStopBtn and self.view.widgets.runOneFrameBtn and self.view.widgets.pickActorBtn) or not self.view.widgets.dragFrameBtn then
      return
    end
    targetPosY = btnStartPos.y + value * startStopExpandSize
    self.view.widgets.startStopBtn:setX(btnStartPos.x)
    self.view.widgets.startStopBtn:setY(targetPosY)
    self.view.widgets.startStopBtn:setAlpha(value)
    targetPosY = btnStartPos.y + value * runOneFrameExpandSize
    self.view.widgets.runOneFrameBtn:setX(btnStartPos.x)
    self.view.widgets.runOneFrameBtn:setY(targetPosY)
    local alphaValue = 0.7
    if self.view.widgets.startStopBtn:isSelected() then
      alphaValue = 1
    end
    self.view.widgets.runOneFrameBtn:setAlpha(alphaValue * value)
    targetPosY = btnStartPos.y + value * pickActorExpandSize
    self.view.widgets.pickActorBtn:setX(btnStartPos.x)
    self.view.widgets.pickActorBtn:setY(targetPosY)
    self.view.widgets.pickActorBtn:setAlpha(value)
    targetPosY = btnStartPos.y + value * dragFrameExpandSize
    self.view.widgets.dragFrameBtn:setX(btnStartPos.x)
    self.view.widgets.dragFrameBtn:setY(targetPosY)
    self.view.widgets.dragFrameBtn:setAlpha(value)
    self.view.widgets.questionBtn:setAlpha(value)
    self.view.widgets.emptyTip:setAlpha(value)
  end)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onComplete", function()
    if not ClientCurGame or not ClientCurGame:isInGame() then
      return
    end
    self.model:SetRunningGTween(nil)
    if not self.view.widgets.stretchCanvasBtn or not self.view.widgets.stretchBtn then
      return
    end
    self.view.widgets.stretchBtn:setTouchable(true)
    local stretchBtnW = self.view.widgets.stretchCanvasBtn:getWidth()
    local stretchBtnH = self.view.widgets.stretchCanvasBtn:getHeight()
    local stretchBtnPivot = self.view.widgets.stretchCanvasBtn:getPivot()
    local targetPosX = canvasStartPos.x + canvasSize.width - stretchBtnW * stretchBtnPivot.x
    local targetPosY = canvasStartPos.y + canvasSize.height - stretchBtnH * stretchBtnPivot.y
    self.view.widgets.stretchCanvasBtn:setX(targetPosX)
    self.view.widgets.stretchCanvasBtn:setY(targetPosY)
    self._aiMsgHandler:dispatcher(AIDefine.msg.DEBUG_VIEW_SIZE_CHANGE_END)
  end)
end

function AIDebugMainCtrl:ExpandExplainAnimation()
  if not (self.view.widgets.stretchExplain and self.view.widgets.pickExplain and self.view.widgets.startStopExplain and self.view.widgets.runOneFrameExplain) or not self.view.widgets.dragExplain then
    return
  end
  self:KillRunningExplainTween()
  local stretchExplainWidth = self.view.widgets.stretchExplain:getWidth()
  local pickExplainWidth = self.view.widgets.pickExplain:getWidth()
  local startStopExplainWidth = self.view.widgets.startStopExplain:getWidth()
  local runOneFrameExplainWidth = self.view.widgets.runOneFrameExplain:getWidth()
  local dragExplainWidth = self.view.widgets.dragExplain:getWidth()
  local gTweener = GTween:to(0, 1, 0.5):setRepeat(0)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onStart", function(tweener)
    self.model:SetRunningExplainGTween(tweener)
    self.view.widgets.questionBtn:setTouchable(false)
    self:StopQuestionTimer()
    self.view.widgets.stretchExplain:setWidth(0)
    self.view.widgets.pickExplain:setWidth(0)
    self.view.widgets.startStopExplain:setWidth(0)
    self.view.widgets.runOneFrameExplain:setWidth(0)
    self.view.widgets.dragExplain:setWidth(0)
    self.view:SetExplainCompVisible(true)
  end)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onUpdate", function(tweener)
    if not tweener or type(tweener.value) ~= "table" or type(tweener.value.x) ~= "number" then
      return
    end
    local value = tweener.value.x
    self.view.widgets.stretchExplain:setWidth(stretchExplainWidth * value)
    self.view.widgets.pickExplain:setWidth(pickExplainWidth * value)
    self.view.widgets.startStopExplain:setWidth(startStopExplainWidth * value)
    self.view.widgets.runOneFrameExplain:setWidth(runOneFrameExplainWidth * value)
    self.view.widgets.dragExplain:setWidth(dragExplainWidth * value)
  end)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onComplete", function()
    self.model:SetRunningExplainGTween(nil)
    self.view.widgets.questionBtn:setTouchable(true)
    self.view.widgets.stretchExplain:setWidth(stretchExplainWidth)
    self.view.widgets.pickExplain:setWidth(pickExplainWidth)
    self.view.widgets.startStopExplain:setWidth(startStopExplainWidth)
    self.view.widgets.runOneFrameExplain:setWidth(runOneFrameExplainWidth)
    self.view.widgets.dragExplain:setWidth(dragExplainWidth)
    self:StartQuestionTimer()
  end)
end

function AIDebugMainCtrl:ShrinkExplainAnimation()
  if not (self.view.widgets.stretchExplain and self.view.widgets.pickExplain and self.view.widgets.startStopExplain and self.view.widgets.runOneFrameExplain) or not self.view.widgets.dragExplain then
    return
  end
  self:KillRunningExplainTween()
  local stretchExplainWidth = self.view.widgets.stretchExplain:getWidth()
  local pickExplainWidth = self.view.widgets.pickExplain:getWidth()
  local startStopExplainWidth = self.view.widgets.startStopExplain:getWidth()
  local runOneFrameExplainWidth = self.view.widgets.runOneFrameExplain:getWidth()
  local dragExplainWidth = self.view.widgets.dragExplain:getWidth()
  local gTweener = GTween:to(1, 0, 0.5):setRepeat(0)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onStart", function(tweener)
    self.model:SetRunningExplainGTween(tweener)
    self.view.widgets.questionBtn:setTouchable(false)
    self:StopQuestionTimer()
    self.view:SetExplainCompVisible(true)
  end)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onUpdate", function(tweener)
    if not tweener or type(tweener.value) ~= "table" or type(tweener.value.x) ~= "number" then
      return
    end
    local value = tweener.value.x
    self.view.widgets.stretchExplain:setWidth(stretchExplainWidth * value)
    self.view.widgets.pickExplain:setWidth(pickExplainWidth * value)
    self.view.widgets.startStopExplain:setWidth(startStopExplainWidth * value)
    self.view.widgets.runOneFrameExplain:setWidth(runOneFrameExplainWidth * value)
    self.view.widgets.dragExplain:setWidth(dragExplainWidth * value)
  end)
  GetInst("MiniUIComponents"):run(gTweener, "GTweener.onComplete", function()
    self.model:SetRunningExplainGTween(nil)
    self.view.widgets.questionBtn:setTouchable(true)
    self.view:SetExplainCompVisible(false)
    self.view.widgets.stretchExplain:setWidth(stretchExplainWidth)
    self.view.widgets.pickExplain:setWidth(pickExplainWidth)
    self.view.widgets.startStopExplain:setWidth(startStopExplainWidth)
    self.view.widgets.runOneFrameExplain:setWidth(runOneFrameExplainWidth)
    self.view.widgets.dragExplain:setWidth(dragExplainWidth)
  end)
end

function AIDebugMainCtrl:StretchCanvasBtnTouchBegin(obj, context)
  self.model:SetStretchCanvasSizeEnable(true)
end

function AIDebugMainCtrl:StretchCanvasBtnTouchMove(obj, context, movePos)
  if not self.model:GetStretchCanvasSizeEnable() then
    return
  end
  if not GameUI or type(GameUI.GetSafeArea) ~= "function" then
    return
  end
  local safeArea = GameUI:GetSafeArea()
  if type(safeArea.GetRight) ~= "function" or type(safeArea.GetBottom) ~= "function" then
    return
  end
  if not self.view.widgets.stretchCanvasBtn or not self.view.widgets.canvas then
    return
  end
  if type(movePos.x) ~= "number" or type(movePos.y) ~= "number" then
    return
  end
  local minLimitX = self.view.widgets.canvas:getX()
  local minLimitY = self.view.widgets.canvas:getY()
  local maxLimitX = safeArea:GetRight()
  local maxLimitY = safeArea:GetBottom()
  local targetX = movePos.x
  local targetY = movePos.y
  if minLimitX > movePos.x then
    targetX = minLimitX
  end
  if minLimitY > movePos.y then
  end
  if maxLimitX < movePos.x then
    targetX = maxLimitX
  end
  if maxLimitY < movePos.y then
    targetY = maxLimitY
  end
  self.view.widgets.stretchCanvasBtn:setPosition(targetX, targetY)
end

function AIDebugMainCtrl:StretchCanvasBtnTouchEnd(obj, context)
  self.stageLayer:SetScreenSize()
  self.model:SetStretchCanvasSizeEnable(false)
end

function AIDebugMainCtrl:StretchBtnClick(obj, context)
  if not self.view.widgets.canvas then
    return
  end
  local frameState = self.model:GetFrameState()
  if frameState == self.define.FRAMESTATE.EXPAND then
    local canvasSize = self.view.widgets.canvas:getSize()
    self.model:SetCanvasSize(canvasSize)
    self.model:SetFrameState(self.define.FRAMESTATE.SHRINK)
    self:ShrinkAnimation()
  else
    self.model:SetFrameState(self.define.FRAMESTATE.EXPAND)
    self:ExpandAnimation()
  end
  self:StopQuestionTimer()
  self.view:SetExplainCompVisible(false)
end

function AIDebugMainCtrl:PickActorBtnClick(obj, context)
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.setPickupActorBTEnable) ~= "function" then
    return
  end
  ShowGameTips(GetS(9400150))
  curGame:setPickupActorBTEnable(true)
  self:StretchBtnClick()
  GetInst("AIEditorInterface"):StandReportEventEditor("DEBUG_WINDOW", "SelectButton", "click")
end

function AIDebugMainCtrl:StartStopBtnClick(obj, context)
  if not AIDebugMgr then
    return
  end
  if type(AIDebugMgr.SetGamePause) ~= "function" then
    return
  end
  if not self.view.widgets.startStopBtn or type(self.view.widgets.startStopBtn.isSelected) ~= "function" then
    return
  end
  local isSelected = self.view.widgets.startStopBtn:isSelected()
  AIDebugMgr:SetGamePause(isSelected)
  self.view:UpdateRunOneFrameBtnEnable()
end

function AIDebugMainCtrl:RunOneFrameBtnClick(obj, context)
  if not AIDebugMgr then
    return
  end
  if type(AIDebugMgr.SetRunOneFrame) ~= "function" then
    return
  end
  AIDebugMgr:SetRunOneFrame(true)
  GetInst("AIEditorInterface"):StandReportEventEditor("DEBUG_WINDOW", "PlayButton", "click")
end

function AIDebugMainCtrl:DragFrameBtnTouchBegin(obj, context)
  self.model:SetDragCanvasEnable(true)
end

function AIDebugMainCtrl:DragFrameBtnTouchMove(obj, context, movePos)
  if not self.model:GetDragCanvasEnable() then
    return
  end
  if type(movePos.x) ~= "number" or type(movePos.y) ~= "number" then
    return
  end
  self.view:SetXInSafeArea(movePos.x)
  self.view:SetYInSafeArea(movePos.y)
end

function AIDebugMainCtrl:DragFrameBtnTouchEnd(obj, context)
  self.model:SetDragCanvasEnable(false)
end

function AIDebugMainCtrl:QuestionBtnClick(obj, context)
  local visible = self.view:IsExplainCompVisible()
  if visible then
    self:StopQuestionTimer()
    self:StartQuestionTimer()
    return
  end
  self:ExpandExplainAnimation()
end

function AIDebugMainCtrl:StartQuestionTimer()
  if tolua.type(self.view.widgets.explainVertical) ~= "miniui.GGroup" then
    return
  end
  local timer = GetInst("MiniUIScheduler"):regPrivate(self.view.widgets.explainVertical, function()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("AIDebugMain")
    if not ctrl then
      return
    end
    ctrl:ShrinkExplainAnimation()
  end, 5, 1, nil, false)
  self.model:SetQuestionTimer(timer)
end

function AIDebugMainCtrl:StopQuestionTimer()
  local timer = self.model:GetQuestionTimer()
  if not timer then
    return
  end
  GetInst("MiniUIScheduler"):unreg(timer)
end
