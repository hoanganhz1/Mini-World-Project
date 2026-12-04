local TimeLimitAddUpRechargeProgressCtrl = Class("TimeLimitAddUpRechargeProgressCtrl")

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

function TimeLimitAddUpRechargeProgressCtrl:Create(param)
  return ClassList.TimeLimitAddUpRechargeProgressCtrl.new(param)
end

function TimeLimitAddUpRechargeProgressCtrl:Init(param)
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:Init")
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
  self.packageName = "activity_time_limit_recharge"
  self.itemFuiNodeName = "addupGift"
  self.PosNumFuiNodeName = "addupGiftPosNum"
  self.tipsFuiNodeName = "addupGiftTips"
end

function TimeLimitAddUpRechargeProgressCtrl:Start(rootNode, itemData)
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:Start")
  self.effectRatio = 1
  self.widgets = {}
  self.itemList = {}
  self.actorList = {}
  self.rootNode = rootNode
  self.widgets.progressBar = self.rootNode:getChild("progressBar")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
end

function TimeLimitAddUpRechargeProgressCtrl:SetModuleModel(moduleModel)
  self.moduleModel = moduleModel
end

function TimeLimitAddUpRechargeProgressCtrl:OnRemove()
  self:DetachView()
  self:tipsBoxAnimCancel()
end

function TimeLimitAddUpRechargeProgressCtrl:OnUpdate(dt)
  if self.m_scrollPane and not tolua.isnull(self.m_scrollPane) then
    self.effectRatio = self.effectRatio - 0.003
    self.m_scrollPane:setPercX(self.effectRatio)
    if self.effectRatio <= 0 then
      self.effectRatio = 1
      self.m_scrollPane:setPercX(1)
    end
  end
end

function TimeLimitAddUpRechargeProgressCtrl:SetProgressGranularity(Granularity)
  self.Granularity = Granularity
end

function TimeLimitAddUpRechargeProgressCtrl:SetProgressValue(progress, min, max)
  self.currentProgress = progress
  local p = progress / max * 100
  self.widgets.progressBar:setValue(p)
  self.curProgressWidth = max * self.Granularity
  self.widgets.progressBar:setWidth(self.curProgressWidth)
  local tattoo = self.widgets.progressBar:getChild("tattoo")
  tattoo:setWidth(self.curProgressWidth * (progress / max))
  local mask = self.widgets.progressBar:getChild("mask")
  mask:setWidth(self.curProgressWidth * (progress / max))
  local maskWave = mask:getChildAt(0)
  maskWave:setWidth(self.curProgressWidth * (progress / max))
  mask:setTouchable(false)
  self.m_scrollPane = mask:getScrollPane()
  self.m_scrollPane:setPercX(self.m_scrollPane:getOverlapSize().width)
end

function TimeLimitAddUpRechargeProgressCtrl:onGetButtonClick(obj, context)
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:onGetButtonClick", self.curIndex)
end

function TimeLimitAddUpRechargeProgressCtrl:onGoButtonClick(obj, context)
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:onGoButtonClick", self.curIndex)
end

function TimeLimitAddUpRechargeProgressCtrl:setProgressGift(index, giftData)
  local itemNode, numIcon
  if not self.itemList[index] then
    itemNode = self:addProgressGift()
    self.itemList[index] = {}
    self.itemList[index].itemNode = itemNode
    if not itemNode then
      DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:setProgressGift no itemNode")
      return
    end
    numIcon = self:addProgressNumIcon()
    self.itemList[index].numIcon = numIcon
    if not numIcon then
      DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:setProgressGift no numIcon")
    end
  else
    itemNode = self.itemList[index].itemNode
    numIcon = self.itemList[index].numIcon
  end
  local taskid = 0
  if giftData then
    taskid = giftData.taskid
  end
  local taskStatus = self.ActivityTimeLimitRechargeManager:GetTaskStatusByTaskID(taskid)
  local baseRatio = 1
  local scaleRatio = baseRatio * 0.7
  self.itemList[index].itemData = giftData
  giftData.index = index
  local startX = 0
  local startY = self.rootNode:getHeight()
  itemNode:setPosition(startX + giftData.progressPos * self.Granularity, startY - 30)
  local giftNodeIcon = itemNode:getChild("giftNode")
  local giftNodeModel = itemNode:getChild("giftModel")
  itemNode:setName(tostring(index))
  if taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
    itemNode:setScale(scaleRatio, scaleRatio)
  elseif taskStatus == TaskStatueTreasureEnum.TaskCompleted then
    itemNode:setScale(baseRatio, baseRatio)
  else
    itemNode:setScale(scaleRatio, scaleRatio)
  end
  local controller = itemNode:getController("c1")
  local itemDef = DefMgr:getItemDef(giftData.awardid)
  local skinId = itemDef and itemDef.ShowId
  if itemDef.ShowType == NoticeModeByExchange.ItemType.weaponType or itemDef.ShowType == NoticeModeByExchange.ItemType.weaponType1 then
    controller:setSelectedIndex(1)
    self:updateGiftModelByWeapon(giftNodeModel, giftData, taskStatus)
  elseif itemDef.ShowType == NoticeModeByExchange.ItemType.skinPart or itemDef.ShowType == NoticeModeByExchange.ItemType.skinPart1 then
    controller:setSelectedIndex(1)
    self:updateGiftModel(giftNodeModel, giftData, taskStatus)
  else
    controller:setSelectedIndex(0)
    self:updateGiftIcon(giftNodeIcon, giftData, taskStatus)
  end
  if numIcon then
    local progressNum = numIcon:getChild("num")
    progressNum:setText(tostring(giftData.progressPos))
    numIcon:setPosition(startX + giftData.progressPos * self.Granularity, startY)
  end
end

function TimeLimitAddUpRechargeProgressCtrl:updateGiftIcon(giftNodeIcon, giftData, taskStatus)
  local effect = giftNodeIcon:getChild("effect")
  local alreadyGot = giftNodeIcon:getChild("alreadyGot")
  local giftIcon = giftNodeIcon:getChild("giftIcon")
  effect:setVisible(false)
  alreadyGot:setVisible(false)
  if taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
    alreadyGot:setVisible(true)
  else
    if taskStatus == TaskStatueTreasureEnum.TaskCompleted then
      effect:setVisible(true)
    else
    end
  end
  local texture = MiniuiGetItemIconTexture(giftData.awardid)
  if texture then
    giftIcon:setTexture(texture)
  else
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:updateGiftIcon texture = nil itemid:", giftData.awardid)
  end
end

function TimeLimitAddUpRechargeProgressCtrl:updateGiftModel(giftNodeModel, giftData, taskStatus)
  local alreadyGot = giftNodeModel:getChild("alreadyGot")
  local loader3d = giftNodeModel:getChild("loader3d")
  local scaleRatio = 1.3
  loader3d:setScale(scaleRatio, scaleRatio)
  local skinId = DefMgr:getItemDef(giftData.awardid).ShowId
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:updateGiftModel ", giftData.awardid, skinId)
  local actorView = loader3d:getOrInitModelView()
  local actor = self.actorList[giftData.index]
  if not actor then
    actor = UIActorBodyManager:getSkinBody(skinId, false)
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:updateGiftModel getSkinBody", skinId)
  end
  if actor then
    self.actorList[giftData.index] = actor
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(actorView, 0, false)
    end
    actor:setScale(1)
  end
  alreadyGot:setVisible(false)
  if taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
    alreadyGot:setVisible(true)
  else
    if taskStatus == TaskStatueTreasureEnum.TaskCompleted then
    else
    end
  end
end

function TimeLimitAddUpRechargeProgressCtrl:updateGiftModelByWeapon(giftNodeModel, giftData, taskStatus)
  local alreadyGot = giftNodeModel:getChild("alreadyGot")
  local loader3d = giftNodeModel:getChild("loader3d")
  local scaleRatio = 1.3
  loader3d:setScale(scaleRatio, scaleRatio)
  local skinId = DefMgr:getItemDef(giftData.awardid).ShowId
  local giftIndex = giftData.index
  local giftAwardid = giftData.awardid
  
  local function setModelResFunc()
    if not loader3d or tolua.isnull(loader3d) then
      return
    end
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:updateGiftModel ", giftAwardid, skinId)
    local actorView = loader3d:getOrInitModelView()
    local actor = self.actorList[giftIndex]
    local zipPath = string.format("data/http/weapon/2000_%d.zip", skinId)
    local omodPath = string.format("2000_%d/%d.omod", skinId, skinId)
    local texPath = string.format("2000_%d/%d.png_", skinId, skinId)
    local resPath = string.format("2000_%d/%d.ent", skinId, skinId)
    actor = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key2")
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:updateGiftModel getSkinBody", skinId)
    if actor then
      self.actorList[giftIndex] = actor
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(actorView, 0, false)
      end
      actor:setScale(1.3)
      actorView:setRotateAngle(90)
      actorView:setCameraAngle(0, 0, 0)
      actorView:setCameraPosition(30, 50, -500)
    end
    alreadyGot:setVisible(false)
    if taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
      alreadyGot:setVisible(true)
    else
      if taskStatus == TaskStatueTreasureEnum.TaskCompleted then
      else
      end
    end
  end
  
  local shopService = GetInst("ShopService")
  local downloadWeaponDefs = {
    string.format("2000_%d", skinId)
  }
  
  local function callback()
    shopService:OnceDownloadWeaponRes(true, downloadWeaponDefs, setModelResFunc)
  end
  
  shopService:GetServerWeaponResInfo(callback, downloadWeaponDefs)
  setModelResFunc()
end

function TimeLimitAddUpRechargeProgressCtrl:DetachView()
  for index, value in ipairs(self.itemList) do
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:DetachView ")
    local actor = self.actorList[index]
    if actor then
      DebugRechargeActivityPrint("index ", index)
      local giftNodeModel = value.itemNode:getChild("giftModel")
      local loader3d = giftNodeModel:getChild("loader3d")
      local actorView = loader3d:getOrInitModelView()
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:detachActorBody(actor, 0)
      else
        actor:detachUIModelView(actorView, 0)
      end
      UIActorBodyManager:releaseSkinBodyWithoutCache(actor)
    end
  end
end

function TimeLimitAddUpRechargeProgressCtrl:addProgressNumIcon()
  if not self.rootNode then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:addProgressGift no rootNode")
    return
  end
  local newNode = UIPackage:createObject(self.packageName, self.PosNumFuiNodeName)
  if not newNode then
    DebugRechargeActivityPrint("addFirstRechargeModule createObject fail name =", self.packageName, self.PosNumFuiNodeName)
    return
  end
  self.rootNode:addChild(newNode)
  return newNode
end

function TimeLimitAddUpRechargeProgressCtrl:addProgressGift()
  if not self.rootNode then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:addProgressGift no rootNode")
    return
  end
  local newNode = UIPackage:createObject(self.packageName, self.itemFuiNodeName)
  if not newNode then
    DebugRechargeActivityPrint("addFirstRechargeModule createObject fail name =", self.packageName, self.itemFuiNodeName)
    return
  end
  self.rootNode:addChild(newNode)
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  newNode:setTouchable(true)
  MiniUIEventDispatcher:addEventListener(newNode, UIEventType_Click, handler(self, self.onGiftClick))
  return newNode
end

function TimeLimitAddUpRechargeProgressCtrl:addTipsBox()
  if not self.rootNode then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:addProgressGift no rootNode")
    return
  end
  local newNode = UIPackage:createObject(self.packageName, self.tipsFuiNodeName)
  if not newNode then
    DebugRechargeActivityPrint("addFirstRechargeModule createObject fail name =", self.packageName, self.tipsFuiNodeName)
    return
  end
  self:resetTipNodeParent(newNode)
  return newNode
end

function TimeLimitAddUpRechargeProgressCtrl:onGiftClick(obj, context)
  local itemNode = tolua.cast(obj, "miniui.GComponent")
  local index = tonumber(itemNode:getName())
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:onGiftClick", index)
  local cellData = self.itemList[index] and self.itemList[index].itemData
  if not cellData then
    DebugRechargeActivityPrint("error no cellData", index)
    return
  end
  local taskid = cellData.taskid
  local button_state = gb_EnumActivityRecharge.Report.Button_state.Error
  local status = self.ActivityTimeLimitRechargeManager:GetTaskStatusByTaskID(taskid)
  if status == TaskStatueTreasureEnum.TaskCompleted then
    if not self.ActivityTimeLimitRechargeManager:CheckActivityOKByTaskID(taskid) then
      ShowGameTips(GetS(55464))
      return
    end
    button_state = gb_EnumActivityRecharge.Report.Button_state.GetAward
    self.ActivityTimeLimitRechargeManager:FinishTaskAndReceiveGift(taskid)
  else
    if status == TaskStatueTreasureEnum.TaskReceived then
      button_state = gb_EnumActivityRecharge.Report.Button_state.DoTask
      self:PlayShake(obj)
      self:ShowTipsBox(cellData)
    else
    end
  end
  standReportEvent(93, "ROADMAP_PAGE", "ToFinishOrGetItem", "click", {
    act_id = self.moduleModel:GetActivityID(),
    slot = self.moduleModel:GetIndexInPanel(),
    extra_id = taskid,
    extra_id_type = "mission",
    button_state = button_state
  })
end

function TimeLimitAddUpRechargeProgressCtrl:ShowTipsBox(cellData)
  local posNum = cellData.progressPos
  local targetItem = cellData.targetItem
  local remain = posNum - self.currentProgress
  if not self.tipsBox then
    self.tipsBox = self:addTipsBox()
  end
  local startX = self.rootNode:getX()
  local startY = self.rootNode:getHeight() - 90
  local itemDef = DefMgr:getItemDef(cellData.awardid)
  local skinId = itemDef and itemDef.ShowId
  local skinDef = skinId and RoleSkinCsv:get(skinId)
  if not skinDef then
    startY = self.rootNode:getHeight() - 90
  else
    startY = self.rootNode:getHeight() - 90 - 20
  end
  self.tipsBox:setPosition(startX + posNum * self.Granularity + 10, self.rootNode:getY() + startY)
  local tips = self.tipsBox:getChild("tips")
  local icon = self.tipsBox:getChild("icon")
  local num = self.tipsBox:getChild("num")
  local tipsStr = GetS(55488)
  tips:setText(tipsStr)
  num:setText(tostring(remain))
  local texture = MiniuiGetItemIconTexture(targetItem)
  if texture then
    icon:setTexture(texture)
  else
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:ShowTipsBox texture = nil targetItem:", targetItem)
  end
  self.startValue = 1
  self.endValue = 0
  self:tipsBoxAnimCancel()
  self.boxTimer = GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function(dt)
    self.tween = GTween:to(self.startValue, self.endValue, 1):setTarget(self.tipsBox, Alpha_TweenPropType):onUpdate(cc.handler(self, self.tipsBoxUpdate))
  end, 2, 0, 0, false)
end

function TimeLimitAddUpRechargeProgressCtrl:resetTipNodeParent(newNode)
  local parentNode = self.rootNode:getParent():getParent()
  parentNode:addChild(newNode)
end

function TimeLimitAddUpRechargeProgressCtrl:OnProcessValueChange()
  self:tipsBoxAnimCancel()
  if self.tipsBox then
    self.tipsBox:setAlpha(0)
  end
end

function TimeLimitAddUpRechargeProgressCtrl:tipsBoxAnimCancel()
  if self.tween and not self.tween:isCompleted() then
    self.tween:kill()
  end
  if self.tipsBox then
    self.tipsBox:setAlpha(1)
  end
  if self.boxTimer then
    GetInst("MiniUIScheduler"):unreg(self.boxTimer)
  end
end

function TimeLimitAddUpRechargeProgressCtrl:tipsBoxUpdate(dt)
end

function TimeLimitAddUpRechargeProgressCtrl:PlayShake(itemNode)
  local animationT0 = itemNode:getTransition("t0")
  GetInst("MiniUIComponents"):clearCallback(animationT0, "Transition.play", nil)
  GetInst("MiniUIComponents"):run(animationT0, "Transition.play", nil)
end

function TimeLimitAddUpRechargeProgressCtrl:GetItemPosRatio(itemIndexCode)
  local viewWidth = 925
  if viewWidth < self.curProgressWidth then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:GetItemPosRatio itemIndexCode:", itemIndexCode, "viewWidth:", viewWidth)
    local centerPos = viewWidth / 2
    local moveAbleWidth = self.curProgressWidth - viewWidth
    for index, value in ipairs(self.itemList) do
      if value.itemData then
        local taskid = value.itemData and value.itemData.taskid
        if taskid == itemIndexCode then
          local progressPos = value.itemData and value.itemData.progressPos
          local t_pos = progressPos * self.Granularity - centerPos
          local ratio = t_pos / moveAbleWidth
          if t_pos < 0 then
            t_pos = 0
          end
          return t_pos
        end
      end
    end
  else
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:GetItemPosRatio no need scroll curProgressWidth:", self.curProgressWidth)
    return -1
  end
end

function TimeLimitAddUpRechargeProgressCtrl:ScrollToItem(itemIndexCode)
  local viewWidth = 820
  if viewWidth < self.curProgressWidth then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:ScrollToItem itemIndexCode:", itemIndexCode)
    for index, value in ipairs(self.itemList) do
      if index then
        local taskid = value.itemData and value.itemData.taskid
        break
      end
    end
  else
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeProgressCtrl:ScrollToItem no need scroll curProgressWidth:", self.curProgressWidth)
  end
end
