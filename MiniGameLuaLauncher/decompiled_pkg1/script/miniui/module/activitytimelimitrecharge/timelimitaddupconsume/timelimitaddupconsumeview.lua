local TimeLimitAddUpConsumeView = Class("TimeLimitAddUpConsumeView", ClassList.UIBaseView)

function TimeLimitAddUpConsumeView:Create(param)
  return ClassList.TimeLimitAddUpConsumeView.new(param)
end

function TimeLimitAddUpConsumeView:Init(param)
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeView:Init")
  self.mapNameMaxWidth = 290
end

function TimeLimitAddUpConsumeView:Start()
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeView:Start")
  self.cellComponentList = {}
  self.widgets.remainTime:setText(GetS(70421, ""))
end

function TimeLimitAddUpConsumeView:Refresh(model)
  self.model = model
end

function TimeLimitAddUpConsumeView:StopRefitWinSizeTimer()
  if self.FrameResizeTimer then
    GetInst("MiniUIScheduler"):unreg(self.FrameResizeTimer)
  end
end

function TimeLimitAddUpConsumeView:RefitWinSize()
  if not tolua.isnull(self.root) then
    local pos = self.root:getPosition()
    self.root:setPosition(0, pos.y)
  end
end

function TimeLimitAddUpConsumeView:RelationDisplayArea(displayArea)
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

function TimeLimitAddUpConsumeView:IsComponentExist(index, name, component)
  if self.cellComponentList[index] and self.cellComponentList[index][name] then
    return true
  end
end

function TimeLimitAddUpConsumeView:AddCellComponent(index, name, component)
  if not self.cellComponentList[index] then
    self.cellComponentList[index] = {}
  end
  if self.cellComponentList[index][name] then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeView:AddCellComponent exist", index, name)
    return
  end
  self.cellComponentList[index][name] = component
end

function TimeLimitAddUpConsumeView:setTaskListNum(num)
  self.widgets.taskList:setNumItems(num)
end

function TimeLimitAddUpConsumeView:UpdateSingleLineTask(index, itemObj, itemData)
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeView:UpdateSingleLineTask", index)
  local cellCtrlName = "TimeLimitAddUpConsumeTaskCellCtrl"
  local TimeLimitAddUpConsumeTaskCellCtrl
  if not self:IsComponentExist(index, cellCtrlName) then
    TimeLimitAddUpConsumeTaskCellCtrl = ClassList.TimeLimitAddUpConsumeTaskCellCtrl.new()
    self:AddCellComponent(index, "TimeLimitAddUpConsumeTaskCellCtrl", TimeLimitAddUpConsumeTaskCellCtrl)
    TimeLimitAddUpConsumeTaskCellCtrl:Start(index, itemObj, itemData)
  else
    TimeLimitAddUpConsumeTaskCellCtrl = self.cellComponentList[index][cellCtrlName]
  end
  TimeLimitAddUpConsumeTaskCellCtrl:SetModuleModel(self.model)
  TimeLimitAddUpConsumeTaskCellCtrl:UpdateItems(index, itemObj, itemData)
end

function TimeLimitAddUpConsumeView:SetMainButtonText(str)
  print("\228\184\187\230\140\137\233\146\174\231\154\132\230\150\135\229\173\151 str=", str)
  self.widgets.getAllBtn:setTitle(str)
  self.widgets.getAllBtn:setText(str)
end

function TimeLimitAddUpConsumeView:SetMainButtonRedDot(enable)
  if enable then
    local redDotNum = NewRedDotMgr:GetRedDotNum(NewRedDotConst.E_DataType.Recharge)
    local redDotType = NewRedDotMgr:GetRedDotType(NewRedDotConst.E_DataType.Recharge)
    NewRedDotMgr:UpdateUI(self.widgets.getAllBtn, redDotType, redDotNum)
  else
    NewRedDotMgr:UpdateUI(self.widgets.getAllBtn, nil, 0)
  end
end

function TimeLimitAddUpConsumeView:ShowMainButton(isShow)
  self.widgets.getAllBtn:setVisible(isShow)
end

function TimeLimitAddUpConsumeView:ShowButtonEffect(isShow)
  self.widgets.buttonEffect:setVisible(isShow)
end

function TimeLimitAddUpConsumeView:SetRemainTime(str)
  if not tolua.isnull(self.root) and not tolua.isnull(self.widgets.remainTimeValue) then
    self.widgets.remainTimeValue:setText(str)
  end
end
