local view = Class("CompetitionLotteryView", ClassList.UIBaseView)

function view:Create(param)
  return ClassList[self.className].new(param)
end

function view:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameLevel(3000)
end

function view:GetHandleNodes()
  local widgets = {}
  widgets.titleTxt = self.root:getChild("title_raffleshop")
  widgets.rewardNumTxt = self.root:getChild("title_number210")
  widgets.closeBtn = self.root:getChild("btn_close")
  widgets.timeTxt = self.root:getChild("title_date")
  widgets.rewardNameTxt = self.root:getChild("title_Reward name")
  widgets.taskList = self.root:getChild("list_currentprogress")
  widgets.taskProcess = self.root:getChild("title_current")
  widgets.taskProcessBar = self.root:getChild("taskProcess")
  widgets.lottery1CostTxt = self.root:getChild("title_number10")
  widgets.lottery2CostTxt = self.root:getChild("title_number100")
  widgets.convertList = self.root:getChild("list_awardsshow")
  widgets.ObjectLoader = self.root:getChild("ObjectLoader")
  widgets.imgLoader = self.root:getChild("loader_object")
  widgets.lottery1Btn = self.root:getChild("btn_blue")
  widgets.lottery1BtnTxt = widgets.lottery1Btn:getChild("n1")
  widgets.lottery10Btn = self.root:getChild("btn_yellow")
  widgets.lottery10BtnTxt = widgets.lottery10Btn:getChild("n1")
  widgets.probabilityBtn = self.root:getChild("btn_probability")
  widgets.helpBtn = self.root:getChild("btn_help")
  widgets.progressBg = self.root:getChild("progressBg")
  widgets.progressBar = self.root:getChild("progressBar")
  widgets.title_RewardName = self.root:getChild("title_RewardName")
  widgets.loader_icon1 = self.root:getChild("loader_icon1")
  widgets.icon_finalRewardState = self.root:getChild("icon_finalRewardState")
  widgets.awardShowTitleTxt = self.root:getChild("title_awardsshow")
  widgets.probabilityBtnTxt = self.root:getChild("title_probability")
  widgets.exchangeItem = self.root:getChild("exchangeItem")
  widgets.exchangeItem1 = self.root:getChild("exchangeItem1")
  widgets.exchangeItem2 = self.root:getChild("exchangeItem2")
  widgets.bgImg = self.root:getChild("loader_bg_shop")
  self.widgets = widgets
end

function view:SetConvertListNum(num)
  self.widgets.convertList:setNumItems(num)
end

function view:SetTaskListNum(num)
  self.widgets.taskList:setNumItems(num)
end

function view:SetBgImg(imgPath)
  MiniLog("set url path is", imgPath)
  self.widgets.bgImg:setURL(imgPath)
end

function view:RenderConvertItem(item, itemInfo, idx)
  item:setCustomData(idx)
  local numTxt = item:getChild("title_number")
  local img = item:getChild("loader_icon_awards2")
  local bg = item:getChild("btn_shop_gray")
  local quality = bg:getController("c1")
  local selectImg = bg:getChild("img_sel_shop")
  print("Render cover item data is", itemInfo)
  numTxt:setText(itemInfo.quantity)
  quality:setSelectedIndex(itemInfo.quality)
  img:setTexture(MiniuiGetItemIconTexture(itemInfo.rewardId))
  if itemInfo.otherInfo then
    img:setGrayed(not itemInfo.otherInfo.canConvert)
  else
    img:setGrayed(true)
  end
  numTxt:setVisible(false)
  local itemDef = DefMgr:getItemDef(itemInfo.rewardId)
  if itemDef.ShowType == NoticeModeByExchange.ItemType.avatarType then
    GetInst("ShopService"):CheckSkinPartRes(itemDef.ShowId)
  end
  return selectImg
end

function view:SetLotteryCost(convertCfg)
  local costCfg = convertCfg.consumes[1]
  local oneCost = tonumber(costCfg.num or 0)
  local itemId = tonumber(costCfg.id or 0)
  self.widgets.lottery1CostTxt:setText(oneCost)
  self.widgets.lottery2CostTxt:setText(oneCost * 10)
  self.widgets.exchangeItem:setTexture(MiniuiGetItemIconTexture(itemId))
  self.widgets.exchangeItem1:setTexture(MiniuiGetItemIconTexture(itemId))
  self.widgets.exchangeItem2:setTexture(MiniuiGetItemIconTexture(itemId))
end

function view:ShowSelectItemIcon(itemInfo)
  self:DetachView()
  self.widgets.imgLoader:setVisible(true)
  self.widgets.ObjectLoader:setVisible(false)
  self.widgets.imgLoader:setTexture(MiniuiGetItemIconTexture(itemInfo.rewardId))
end

function view:OnStart()
  self.widgets.lottery1BtnTxt:setText(string.format(GetS(55293), 1))
  self.widgets.lottery10BtnTxt:setText(string.format(GetS(55293), 10))
  self.widgets.probabilityBtnTxt:setText(GetS(50518))
  self.widgets.awardShowTitleTxt:setText(GetS(55294))
end

function view:OnRemove()
  print("invoke activityTreasureMainView remove")
end

function view:ShowSkin(itemCfg)
  local actorView = self.widgets.ObjectLoader:getOrInitModelView()
  if not actorView then
    return
  end
  actorView:setCameraWidthFov(30)
  actorView:setCameraLookAt(0, 220, -1300, 0, 128, 0)
  actorView:setActorPosition(0, 30, -320)
  self.widgets.imgLoader:setVisible(false)
  self.widgets.ObjectLoader:setVisible(true)
  self:DetachView()
  local skinId = DefMgr:getItemDef(itemCfg.rewardId).ShowId
  self.actorSkin = UIActorBodyManager:getSkinBodyWithoutCache(skinId)
  if self.actorSkin then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(self.actorSkin, 0, false)
    else
      self.actorSkin:attachUIModelView(actorView, 0, false)
    end
    if skinId == 90 or skinId == 96 then
      self.actorSkin:setScale(1.3)
    else
      local actorViewDef = self.define.ShowSkinSetting
      self.actorSkin:setScale(actorViewDef.actorScale)
    end
  end
end

function view:SetAvatar(itemCfg)
  self.widgets.imgLoader:setVisible(false)
  self.widgets.ObjectLoader:setVisible(true)
  self:InitActor()
  local actorView = self.widgets.ObjectLoader:getOrInitModelView()
  if actorView then
    actorView:setCameraWidthFov(30)
    actorView:setCameraLookAt(0, 220, -1300, 0, 128, 0)
    actorView:setActorPosition(0, 30, -320)
  end
  if self.actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(self.actor, 0, false)
    else
      self.actor:attachUIModelView(actorView, 0, false)
    end
    local footPrintPoint = {
      x = -50,
      y = 0,
      z = 0
    }
    local showId = DefMgr:getItemDef(itemCfg.rewardId).ShowId
    if GetInst("ShopService"):CheckSkinPartRes(showId, self.actor, nil, nil, nil, {footPrintPoint = footPrintPoint}) == ErrorCode.OK then
      GetInst("AvatarBodyManager"):AddSkinPart({
        id = tonumber(showId),
        body = self.actor,
        actorView = actorView,
        footPrintPoint = footPrintPoint
      })
    end
  end
end

function view:SetHorse(itemCfg)
  self.widgets.imgLoader:setVisible(false)
  self.widgets.ObjectLoader:setVisible(true)
  local showId = DefMgr:getItemDef(itemCfg.rewardId).ShowId
  self:InitHours(showId)
end

function view:DetachView()
  local actorView = self.widgets.ObjectLoader:getOrInitModelView()
  local actorViewDef = self.define.ShowSkinSetting
  self.actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
  if self.actor then
    self:detachActor(self.actor, actorView)
  end
  if self.actorSkin then
    self:detachActor(self.actorSkin, actorView)
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.actorSkin)
  end
  GetInst("AvatarBodyManager"):DelSkinPart({
    isAll = true,
    body = self.actor,
    isUse = false
  })
  self.actorSkin = nil
  self.actor = nil
end

function view:detachActor(actor, actorView)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:detachActorBody(actor, 0)
  else
    actor:detachUIModelView(actorView, 0)
  end
end

function view:InitActor()
  local actorView = self.widgets.ObjectLoader:getOrInitModelView()
  if not actorView then
    return
  end
  self:DetachView()
  self.normalActor = nil
  local actorViewDef = self.define.ShowSkinSetting
  self.actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
  self.actor:setBodyType(actorViewDef.actorBodyType)
  self.actor:setScale(actorViewDef.actorScale)
  self.actor:addAnimModel(actorViewDef.actorAnimType)
  self.actor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
end

function view:InitHours(horseId)
  local actorView = self.widgets.ObjectLoader:getOrInitModelView()
  if not actorView then
    return
  end
  actorView:setCameraWidthFov(30)
  actorView:setCameraLookAt(0, 220, -1300, 0, 128, 0)
  actorView:setActorPosition(0, -140, 660)
  self:DetachView()
  local horse = UIActorBodyManager:getHorseBody(horseId, false)
  self.actor = horse
  local StoreFrameRoleView = actorView
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    StoreFrameRoleView:attachActorBody(horse, 0, false)
  else
    horse:attachUIModelView(StoreFrameRoleView, 0, false)
  end
  StoreFrameRoleView:setRotateAngle(40)
  local interval = 4
  local nowtime = AccountManager:getSvrTime()
  self.lastTime = self.lastTime or nowtime
  local monsterDef = MonsterCsv:get(horseId)
  if monsterDef ~= nil and monsterDef.Effect ~= nil and monsterDef.Effect ~= "" then
    StoreFrameRoleView:playEffect(monsterDef.Effect, 0)
  else
    StoreFrameRoleView:playEffect(1038, 0)
  end
  local def_scale = 0.9
  local horseDef = DefMgr:getHorseDef(horseId)
  if horseDef and 0 < horseDef.ShopUIScale then
    def_scale = horseDef.ShopUIScale
  end
  horse:setScale(def_scale)
end

function view:SetTaskProcess(processValue, maxValue, allTaskNumList)
  self.widgets.taskProcess:setText(string.format("%s:%s", GetS(50348), processValue))
  local firstSection = 34
  local allSection = 281
  local normalSection = (allSection - firstSection) / 3
  local curProgress = 0
  local sections = {
    firstSection,
    normalSection,
    normalSection,
    normalSection
  }
  for idx, val in pairs(allTaskNumList) do
    if processValue >= val then
      curProgress = curProgress + sections[idx]
    else
      if idx == 1 then
        do
          local process = processValue / val
          curProgress = curProgress + firstSection * process
        end
        break
      end
      do
        local curSection = sections[idx]
        local lastPoint = allTaskNumList[idx - 1]
        local process = (processValue - lastPoint) / (val - lastPoint)
        curProgress = curProgress + curSection * process
      end
      break
    end
  end
  self.widgets.progressBar:setHeight(curProgress)
end

function view:SetTaskNum(taskNum)
  self.widgets.taskList:setNumItems(taskNum)
end

function view:setHaveConvertItemNum(num)
  if tolua.isnull(self.root) then
    return
  end
  self.widgets.rewardNumTxt:setText(num)
end

function view:SetTitle(title)
  self.widgets.titleTxt:setText(title)
end

function view:SetTime(timeStr)
  self.widgets.timeTxt:setText(timeStr)
end

function view:RenderTaskItem(item, idx, taskCfg, taskStatue, bLastItem)
  local rewardIcon = item:getChild("loader_icon")
  local title_Num = item:getChild("title_current_number")
  local completeImg = item:getChild("completeImg")
  local icon_status = item:getChild("icon_status")
  local title_giftNum = item:getChild("title_giftNum")
  local anim_reward = item:getChild("n83")
  local taskNum = taskCfg and taskCfg.allTaskNum
  local itemID = taskCfg.gifts[1] and taskCfg.gifts[1].id
  local itemNum = taskCfg.gifts[1] and taskCfg.gifts[1].num
  if itemNum then
    title_giftNum:setText("x" .. itemNum)
  end
  title_Num:setText(taskNum)
  rewardIcon:setTexture(MiniuiGetItemIconTexture(itemID))
  print("RenderTaskItem taskCfg, taskStatue = ", taskCfg, taskStatue)
  if taskStatue then
    local curTaskNum = taskStatue.progress[tostring(UserTaskReportType.UserTaskReportType_WorldCupLottery)]["-1"]
    if taskNum <= curTaskNum then
      completeImg:setIcon("ui://b107cxgfr5e7x")
      if taskStatue.task_status == TaskStatueTreasureEnum.TaskRewardReceived then
        icon_status:setVisible(true)
        rewardIcon:setGrayed(true)
        rewardIcon:setTouchable(false)
        anim_reward:setVisible(false)
        if bLastItem then
          self:updateFinalRewardState(true)
        end
      elseif taskStatue.task_status == TaskStatueTreasureEnum.TaskCompleted then
        anim_reward:setVisible(true)
      end
    end
  end
  if not item:getName() or not tonumber(item:getName()) then
    local function onRewardBtnClick()
      local itemIndex = tonumber(item:getName())
      
      local cfg = CompetitionLotteryMgr:GetSortTaskCfg(itemIndex)
      CompetitionLotteryService:CreateTaskMsg()
      CompetitionLotteryService:SetReceiveGift(cfg.task_id)
      self.define.currentTaskId = cfg.task_id
      CompetitionLotteryService:SendTaskMsg()
    end
    
    local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
    MiniUIEventDispatcher:addEventListener(rewardIcon, UIEventType_Click, onRewardBtnClick)
  end
end

function view:ShowFinalReward(reward)
  if not reward then
    return
  end
  local targetItemId = reward.gifts and reward.gifts[1].id
  local item = ItemDefCsv:get(targetItemId)
  local itemName = item and item.Name or ""
  self.widgets.title_RewardName:setText(itemName)
  self.widgets.loader_icon1:setTexture(MiniuiGetItemIconTexture(targetItemId))
end

function view:updateFinalRewardState(state)
  self.widgets.icon_finalRewardState:setVisible(state)
end
