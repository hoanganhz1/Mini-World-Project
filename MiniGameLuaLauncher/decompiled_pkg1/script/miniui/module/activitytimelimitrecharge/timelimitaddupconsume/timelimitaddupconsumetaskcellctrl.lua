local TimeLimitAddUpConsumeTaskCellCtrl = Class("TimeLimitAddUpConsumeTaskCellCtrl")

local function handler(obj, method)
  return function(...)
    if method then
      return method(obj, ...)
    else
      return function()
        DebugRechargeActivityPrint("error TimeLimitAddUpConsumeAutoGen handler function is nil")
      end
    end
  end
end

function TimeLimitAddUpConsumeTaskCellCtrl:Create(param)
  return ClassList.TimeLimitAddUpConsumeTaskCellCtrl.new(param)
end

function TimeLimitAddUpConsumeTaskCellCtrl:Init(param)
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
end

function TimeLimitAddUpConsumeTaskCellCtrl:Start(index, itemObj, itemData)
  self.widgets = {}
  self.taskGiftList = {}
  self.imgUrlHead = "ui://activity_time_limit_recharge/"
  self.costId = {coin = 10002, bean = 10000}
  self.lineCellIndex = index
  self.widgets.itemList = itemObj:getChild("itemList")
  self.widgets.taskTitle = itemObj:getChild("taskTitle")
  self.widgets.taskIcon = itemObj:getChild("taskIcon")
  self.widgets.taskStatusCtrl = itemObj:getController("taskStatusCtrl")
  self.widgets.goButton = itemObj:getChild("goButton")
  self.widgets.getButton = itemObj:getChild("getButton")
  local btnEffectCtrl = self.widgets.getButton:getController("effect")
  btnEffectCtrl:setSelectedIndex(1)
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListener(self.widgets.goButton, UIEventType_Click, handler(self, self.onGoButtonClick))
  MiniUIEventDispatcher:addEventListener(self.widgets.getButton, UIEventType_Click, handler(self, self.onGetButtonClick))
  MiniUIComponents:setCallbackWithCaller(self.widgets.itemList, "GList.itemRenderer", self.RefreshItem, self)
  MiniUIEventDispatcher:addEventListener(self.widgets.itemList, UIEventType_ClickItem, handler(self, self.onItemIconClick))
end

function TimeLimitAddUpConsumeTaskCellCtrl:SetModuleModel(moduleModel)
  self.moduleModel = moduleModel
end

function TimeLimitAddUpConsumeTaskCellCtrl:SetAdGoBtnShow(goButton, _ad_position)
  local ad_position = _ad_position
  if IsAdUseNewLogic(ad_position) then
    local function callback(result)
      if tolua.isnull(goButton) or not goButton then
        return
      end
      MiniLog("\229\185\191\229\145\138\229\138\160\232\189\189\231\138\182\230\128\129newLogic adPosition,result = ", ad_position, result)
      if not result then
        goButton:setTouchable(false)
        goButton:setGrayed(true)
        self:CheckAdLoad(goButton, _ad_position)
      elseif self.checkAdTimer then
        GetInst("MiniUIScheduler"):unreg(self.checkAdTimer)
      end
    end
    
    local ad_inso = ad_data_new.GetAdInfoByPosId(ad_position)
    if ad_inso then
      callback(ad_data_new.canShow(ad_position, ad_inso))
    else
      GetInst("AdService"):IsAdCanShow(ad_position, callback)
    end
  else
    local bAdLoadStatus = t_ad_data.getAdLoadStatus(ad_position)
    if tolua.isnull(goButton) or not goButton then
      return
    end
    MiniLog("\229\185\191\229\145\138\229\138\160\232\189\189\231\138\182\230\128\129oldLogic adPosition,status = ", ad_position, bAdLoadStatus)
    if not bAdLoadStatus then
      self:CheckAdLoad(goButton, _ad_position)
      goButton:setGrayed(true)
      goButton:setTouchable(false)
    else
      if self.checkAdTimer then
        GetInst("MiniUIScheduler"):unreg(self.checkAdTimer)
      end
      goButton:setGrayed(false)
      goButton:setTouchable(true)
    end
  end
end

function TimeLimitAddUpConsumeTaskCellCtrl:CheckAdLoad(goBtn, _ad_position)
  if self.checkAdTimer then
    GetInst("MiniUIScheduler"):unreg(self.checkAdTimer)
  end
  self.checkAdTimer = GetInst("MiniUIScheduler"):regPrivate(goBtn, function(dt)
    self:SetAdGoBtnShow(goBtn, _ad_position)
  end, 1, 1, 2, false)
end

function TimeLimitAddUpConsumeTaskCellCtrl:RefreshItem(comp, index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  itemObj:setCustomData(index)
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeTaskCellCtrl:RefreshItem index:", self.lineCellIndex, index)
  local text = itemObj:getChild("text")
  local randomTxt = itemObj:getChild("randomTxt")
  local itemIcon = itemObj:getChild("itemIcon")
  local bg = itemObj:getChild("bg")
  local giftData = self.taskGiftList[index]
  if not giftData then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeTaskCellCtrl:RefreshItem error no giftData")
    return
  end
  if giftData.isExchange then
    text:setText("")
  else
    text:setText(tostring(giftData.num))
  end
  randomTxt:setVisible(giftData.isExchange)
  local itemDef = DefMgr:getItemDef(giftData.id)
  if itemDef.ShowType == NoticeModeByExchange.ItemType.weaponType or itemDef.ShowType == NoticeModeByExchange.ItemType.weaponType1 then
    local skinId = itemDef.ShowId
    if tostring(skinId) then
      local path = "ui/gunicons/" .. tostring(skinId) .. ".png"
      itemIcon:setIcon(path)
    end
  else
    itemIcon:setTexture(MiniuiGetItemIconTexture(giftData.id))
  end
  local scaleRatio = 0.8181818181818182
  if index == 1 and not giftData.isExchange then
    bg:setURL(self.imgUrlHead .. "add_up_consume/board_topup_yellow")
    itemObj:setScale(1, 1)
  else
    bg:setURL(self.imgUrlHead .. "add_up_consume/board_topup_blue")
    itemObj:setScale(scaleRatio, scaleRatio)
  end
end

function TimeLimitAddUpConsumeTaskCellCtrl:onItemIconClick(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GComponent")
  local index = itemNode:getCustomData() or 0
  local giftData = self.taskGiftList[index]
  if not giftData then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeTaskCellCtrl:onItemIconClick error no giftData")
    return
  end
  self:ShowItemTipsByNewUINode(itemNode, giftData.id)
end

function TimeLimitAddUpConsumeTaskCellCtrl:ShowItemTipsByNewUINode(itemNode, giftDataId)
  SetMTipsInfo(-1, "", false, giftDataId)
  local btn_worldpos = itemNode:localToGlobal({0, 0})
  local offset = {}
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  local height = scence:getHeight()
  offset.x = btn_worldpos.x - width / 2
  offset.y = btn_worldpos.y - height / 2
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  local ItemTipsHeight = MItemTipsFrame:GetHeight()
  local tempY = offset.y + 180
  if tempY < height / 2 - ItemTipsHeight / 2 then
    offset.y = tempY
  else
    offset.y = offset.y - 90
  end
  MItemTipsFrame:SetPoint("center", "$parent", "center", offset.x, offset.y)
end

function TimeLimitAddUpConsumeTaskCellCtrl:onGetButtonClick(obj, context)
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeTaskCellCtrl:onGetButtonClick", self.curIndex)
  if not self.ActivityTimeLimitRechargeManager:CheckActivityOKByTaskID(self.lineCellData.taskid) then
    ShowGameTips(GetS(55464))
    return
  end
  self.ActivityTimeLimitRechargeManager:FinishTaskAndReceiveGift(self.lineCellData.taskid)
  standReportEvent(93, "ROADMAP_PAGE", "ToFinishOrGetItem", "click", {
    act_id = self.moduleModel:GetActivityID(),
    slot = self.moduleModel:GetIndexInPanel(),
    extra_id = self.lineCellData.taskid,
    extra_id_type = "mission",
    button_state = gb_EnumActivityRecharge.Report.Button_state.GetAward
  })
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.Recharge, self.lineCellData.taskid)
  GetInst("ActivityTimeLimitRechargeManager"):ComputeGroupRedDot(nil)
end

function TimeLimitAddUpConsumeTaskCellCtrl:onGoButtonClick(obj, context)
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeTaskCellCtrl:onGoButtonClick", self.curIndex)
  local taskTarget = self.lineCellData.taskTarget[1]
  if self.lineCellData.jumpPosition then
    local param = self.lineCellData.jumpPositionId
    if self.lineCellData.jumpPosition == 36 then
      GetInst("ActivityTimeLimitRechargeManager"):JumpToUIAndCloseActivityPanel(self.lineCellData.jumpPosition, nil)
    else
      GetInst("ActivityTimeLimitRechargeManager"):JumpToUIAndCloseActivityPanel(self.lineCellData.jumpPosition, param)
    end
  elseif taskTarget.conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew or conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew1 then
    GetInst("ActivityTimeLimitRechargeManager"):GoToRecharge()
  elseif taskTarget.conditionTypeId == UserTaskReportType.UserTaskReportType_CostCoin then
    GetInst("ActivityTimeLimitRechargeManager"):GoToShop()
  elseif taskTarget.conditionTypeId == UserTaskReportType.UserTaskReportType_WatchADNow then
    WatchAbByCanViewTask(taskTarget.relateId, true)
  else
    MiniLog("error, \228\187\187\229\138\161\231\155\174\230\160\135\233\148\153\232\175\175 conditionTypeId", taskTarget.conditionTypeId)
  end
  standReportEvent(93, "ROADMAP_PAGE", "ToFinishOrGetItem", "click", {
    act_id = self.moduleModel:GetActivityID(),
    slot = self.moduleModel:GetIndexInPanel(),
    extra_id = self.lineCellData.taskid,
    extra_id_type = "mission",
    button_state = gb_EnumActivityRecharge.Report.Button_state.DoTask
  })
end

function TimeLimitAddUpConsumeTaskCellCtrl:UpdateItems(index, itemObj, itemData)
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeTaskCellCtrl:UpdateItems index:", index, " icon num:", #itemData.taskGiftList, "status:", itemData.taskStatus)
  self.lineCellData = itemData
  self.curIndex = index
  self.widgets.taskTitle:setText(itemData.taskName)
  local taskIconNum = itemObj:getChild("taskIconNum")
  local taskIcon = itemObj:getChild("taskIcon")
  local taskProgress = itemObj:getChild("taskProgress")
  local conditionsIndex = 1
  local taskTarget = itemData.taskTarget[conditionsIndex]
  MiniLog("taskTarget info is", table2json(taskTarget))
  taskIconNum:setText(taskTarget.quantity)
  if taskTarget.relateId == self.costId.coin or taskTarget.relateId == self.costId.bean then
    taskIcon:setVisible(true)
    taskIcon:setTexture(MiniuiGetItemIconTexture(taskTarget.relateId))
  else
    taskIcon:setVisible(false)
  end
  self.widgets.taskStatusCtrl = itemObj:getController("taskStatusCtrl")
  if itemData.taskStatus == TaskStatueTreasureEnum.TaskCompleted then
    local redDotNum = NewRedDotMgr:GetRedDotNum(NewRedDotConst.E_DataType.Recharge)
    local redDotType = NewRedDotMgr:GetRedDotType(NewRedDotConst.E_DataType.Recharge)
    NewRedDotMgr:UpdateUI(self.widgets.getButton, redDotType, redDotNum)
    self.widgets.taskStatusCtrl:setSelectedIndex(1)
  elseif itemData.taskStatus == TaskStatueTreasureEnum.TaskReceived then
    self.widgets.taskStatusCtrl:setSelectedIndex(0)
    if taskTarget.conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew or taskTarget.conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew1 then
      self.widgets.goButton:setTitle(GetS(55471))
      self.widgets.goButton:setVisible(true)
    elseif taskTarget.conditionTypeId == UserTaskReportType.UserTaskReportType_CostCoin then
      self.widgets.goButton:setTitle(GetS(55472))
      self.widgets.goButton:setVisible(true)
    else
      self.widgets.goButton:setTitle(GetS(50254))
    end
  else
    if itemData.taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
      self.widgets.taskStatusCtrl:setSelectedIndex(2)
    else
    end
  end
  local progressStr = "(" .. tostring(itemData.taskProgress) .. "/" .. taskTarget.quantity .. ")"
  taskProgress:setText(progressStr)
  local taskTarget = self.lineCellData.taskTarget[1]
  if taskTarget.conditionTypeId == UserTaskReportType.UserTaskReportType_WatchADNow then
    self.widgets.goButton:setTitle(GetS(30122))
    self:SetAdGoBtnShow(self.widgets.goButton, taskTarget.relateId)
  else
    self.widgets.goButton:setTouchable(true)
    self.widgets.goButton:setGrayed(false)
  end
  local giftTable = {}
  local taskCfg = TaskApi:getTaskCfgById(self.lineCellData.taskid, TaskType.timeLimitRecharge)
  for i, v in ipairs(taskCfg.gifts) do
    if v.save_call == TaskGiftType.exchange then
      local exchangeItem
      for i, convertItem in ipairs(NoticeModeByExchange.data) do
        if convertItem.itemId == v.id then
          exchangeItem = convertItem
        end
      end
      if exchangeItem then
        for _, award in ipairs(exchangeItem.awards) do
          table.insert(giftTable, {
            id = award.rewardId,
            num = award.quantity,
            isExchange = true
          })
        end
      end
    else
      table.insert(giftTable, {
        id = v.id,
        num = v.num,
        isExchange = false
      })
    end
  end
  giftTable = self:RemoveExchangeSame(giftTable)
  itemData.taskGiftList = giftTable
  self.taskGiftList = itemData.taskGiftList
  local amount = 0
  for index, value in ipairs(itemData.taskGiftList) do
    amount = amount + 1
  end
  self.widgets.itemList:setNumItems(amount)
end

function TimeLimitAddUpConsumeTaskCellCtrl:RemoveExchangeSame(giftTable)
  local exchangeTable = {}
  local removeIndex = {}
  local retTable = {}
  for i, v in ipairs(giftTable) do
    if exchangeTable[v.id] then
      removeIndex[i] = true
    end
    if v.isExchange then
      exchangeTable[v.id] = v
    end
  end
  for i, v in ipairs(giftTable) do
    if not removeIndex[i] then
      table.insert(retTable, v)
    end
  end
  return retTable
end

function TimeLimitAddUpConsumeTaskCellCtrl:OnUpdate(dt)
end
