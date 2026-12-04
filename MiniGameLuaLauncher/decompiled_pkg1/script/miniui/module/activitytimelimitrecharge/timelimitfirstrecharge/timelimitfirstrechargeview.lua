local TimeLimitFirstRechargeView = Class("TimeLimitFirstRechargeView", ClassList.UIBaseView)

function TimeLimitFirstRechargeView:Create(param)
  return ClassList.TimeLimitFirstRechargeView.new(param)
end

function TimeLimitFirstRechargeView:Init(param)
  DebugRechargeActivityPrint("TimeLimitFirstRechargeView:Init")
  self.mapNameMaxWidth = 290
end

function TimeLimitFirstRechargeView:Start()
  DebugRechargeActivityPrint("TimeLimitFirstRechargeView:Start")
  self.componentList = {}
  self:AddComponent("ScrollTextControl", ScrollTextControl)
  self.widgets.remainTime:setText(GetS(70421, ""))
end

function TimeLimitFirstRechargeView:AddComponent(name, component)
  self.componentList[name] = component
end

function TimeLimitFirstRechargeView:StopRefitWinSizeTimer()
  if self.FrameResizeTimer then
    GetInst("MiniUIScheduler"):unreg(self.FrameResizeTimer)
  end
end

function TimeLimitFirstRechargeView:RefitWinSize()
  if not tolua.isnull(self.root) then
    local pos = self.root:getPosition()
    self.root:setPosition(0, pos.y)
  end
end

function TimeLimitFirstRechargeView:RelationDisplayArea(displayArea)
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.root:addRelation(scence, Right_Right_RelationType)
  local mainRoot = displayArea
  local commentRoot = self.root
  local height = mainRoot:getHeight()
  local width = mainRoot:getWidth()
  local pos = mainRoot:getPosition()
  if mainRoot:getChildIndex(commentRoot) < 0 then
    mainRoot:addChildAt(commentRoot, 0)
    commentRoot:setHeight(height)
    commentRoot:setWidth(width)
    commentRoot:setPosition(0, 0)
    commentRoot:addRelation(mainRoot, Size_RelationType)
  end
end

function TimeLimitFirstRechargeView:SetRemainTime(str)
  if not tolua.isnull(self.root) and not tolua.isnull(self.widgets.remainTimeValue) then
    self.widgets.remainTimeValue:setText(str)
  end
end

function TimeLimitFirstRechargeView:UpdateADImage(imgPath)
  if not self.widgets.adImage or tolua.isnull(self.widgets.adImage) then
    return
  end
  self.widgets.adImage:setURL(imgPath)
end

function TimeLimitFirstRechargeView:SetMainButtonText(str)
  self.widgets.gotoRechargeBtn:setTitle(str)
  self.widgets.gotoRechargeBtn:setText(str)
end

function TimeLimitFirstRechargeView:ShowMainButton(isShow)
  self.widgets.gotoRechargeBtn:setVisible(isShow)
end

function TimeLimitFirstRechargeView:UpdateMainButtonRedDot(taskId)
  if not taskId then
    return
  end
  local redDotData = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.Recharge, taskId)
  NewRedDotMgr:UpdateUI(self.widgets.gotoRechargeBtn, redDotData.redDotType, redDotData.redDotNum)
end

function TimeLimitFirstRechargeView:ShowButtonEffect(isShow)
  self.widgets.buttonEffect:setVisible(isShow)
end

function TimeLimitFirstRechargeView:ShowCornerMark(isShow)
  self.widgets.cornerMark:setVisible(isShow)
  self.widgets.text_topup:setVisible(isShow)
end
