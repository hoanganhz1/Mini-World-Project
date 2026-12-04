local activityTreasureMainView = Class("activityTreasureMainView", ClassList.UIBaseView)
local defaultPath = "ui/mobile/texture0/bigtex/img_mini_treasure_bg_mnbk.png"
local bgUrl = defaultPath
local isTouchIndex = -1
local ad_positon_call_pool = {}

function activityTreasureMainView:Create(param)
  return ClassList[self.className].new(param)
end

function activityTreasureMainView:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function activityTreasureMainView:GetHandleNodes()
  self.widgets, self.exchange, self.task, self.record = {}, {}, {}, {}
  local widgets = self.widgets
  widgets.pageCtrl = self.root:getController("c1")
  widgets.exchangeStatueCtrl = self.root:getController("c2")
  widgets.bgImg = self.root:getChild("img_bg")
  widgets.bgLoader = self.root:getChild("bgLoader")
  widgets.taskListPageBtn = self.root:getChild("taskListPageBtn")
  widgets.exchangePageBtn = self.root:getChild("exchangePageBtn")
  widgets.recordPageBtn = self.root:getChild("recordPageBtn")
  widgets.btn_close = self.root:getChild("btn_close")
  widgets.btn_help = self.root:getChild("btn_help")
  widgets.r_title_date = self.root:getChild("r_title_date")
  widgets.loader_icon = self.root:getChild("loader_icon")
  widgets.cost_item_number_txt = self.root:getChild("cost_item_number_txt")
  widgets.title_txt = self.root:getChild("title_txt")
  local exchange = self.exchange
  exchange.loader_icon02 = self.root:getChild("loader_icon02")
  exchange.loader3d_js = self.root:getChild("loader3d_js")
  exchange.btn_reduce = self.root:getChild("btn_reduce")
  exchange.input_exchange_value = self.root:getChild("input_exchange_value")
  exchange.btn_add = self.root:getChild("btn_add")
  exchange.btn_duihuan = self.root:getChild("btn_duihuan")
  exchange.list_02 = self.root:getChild("list_02")
  exchange.exchangeCost = exchange.btn_duihuan:getChild("cost_txt")
  exchange.costItemIcon = exchange.btn_duihuan:getChild("item_img")
  exchange.convertCtrl = self.root:getController("c2")
  local record = self.record
  record.list_03 = self.root:getChild("list_03")
  record.txt_not_record = self.root:getChild("txt_not_record")
  local task = self.task
  task.list_01 = self.root:getChild("list_01")
end

function activityTreasureMainView:OnStart()
  self:RefreshBg()
  self.record.txt_not_record:setVisible(false)
end

function activityTreasureMainView:OnRemove()
  print("invoke activityTreasureMainView remove")
  self:DetachView()
end

function activityTreasureMainView:RefreshBg()
  self.widgets.bgLoader:setVisible(bgUrl ~= defaultPath)
  self.widgets.bgImg:setVisible(bgUrl == defaultPath)
  self.widgets.bgLoader:setURL(bgUrl)
end

function activityTreasureMainView:SetActivityTime(activityTime)
  local startTime = activityTime
  if GetS(35951) then
    startTime = GetS(35951) .. activityTime
  end
  self.widgets.r_title_date:setText(startTime)
end

function activityTreasureMainView:ShowTaskView()
  self.define.currentIndex = 1
  self.widgets.pageCtrl:setSelectedIndex(0)
  self:setPageBtnSelected(self.widgets.taskListPageBtn)
  standReportEvent("9815", "TREASURE_MAINPAGE", "MiniTreasure", "view")
end

function activityTreasureMainView:ShowExchangeView()
  self.define.currentIndex = 2
  self.widgets.pageCtrl:setSelectedIndex(1)
  self:setPageBtnSelected(self.widgets.exchangePageBtn)
  local mgr = activityTreasureMgr
  mgr.noticeModeExchangeInfo = mgr.noticeModeExchangeInfo or {}
  standReportEvent("9815", "TREASURE_REDEEM_REWARD", "MiniTreasure", "view", {
    standby1 = mgr.noticeModeExchangeInfo.id
  })
end

function activityTreasureMainView:ShowRecordView()
  self.define.currentIndex = 3
  self.widgets.pageCtrl:setSelectedIndex(2)
  self:setPageBtnSelected(self.widgets.recordPageBtn)
end

function activityTreasureMainView:setPageBtnSelected(selectBtn)
  self.widgets.taskListPageBtn:setSelected(false)
  self.widgets.exchangePageBtn:setSelected(false)
  self.widgets.recordPageBtn:setSelected(false)
  selectBtn:setSelected(true)
  local mgr = activityTreasureMgr
  local recordInfo = mgr.convertRecodeMsg or {}
  print("treasure main view self.define.currentIndex is", self.define.currentIndex)
  local haveRecord = recordInfo.data and #recordInfo.data == 0 and self.define.currentIndex == 3
  self.record.txt_not_record:setVisible(haveRecord)
end

function activityTreasureMainView:InitActor()
  local actorView = self.exchange.loader3d_js:getOrInitModelView()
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

function activityTreasureMainView:ExchangeShowItemInfo(itemCfg, type)
  local awardCfg = itemCfg.awards[1]
  local itemId = awardCfg.rewardId
  local itemType = DefMgr:getItemDef(itemId).ShowType
  if itemType == NoticeModeByExchange.ItemType.avatarType then
    self:SetAvatar(awardCfg)
  elseif itemType == NoticeModeByExchange.ItemType.skinPart or itemType == NoticeModeByExchange.ItemType.skinPart1 then
    self:ShowSkin(awardCfg)
  elseif itemType == NoticeModeByExchange.ItemType.weaponType or itemType == NoticeModeByExchange.ItemType.weaponType1 then
    self:ShowWeapon(awardCfg)
  else
    self.exchange.loader_icon02:setVisible(true)
    self.exchange.loader3d_js:setVisible(false)
    self.exchange.loader_icon02:setTexture(MiniuiGetItemIconTexture(itemId))
  end
end

function activityTreasureMainView:ShowWeapon(itemCfg)
  local actorView = self.exchange.loader3d_js:getOrInitModelView()
  if not actorView then
    return
  end
  self.exchange.loader_icon02:setVisible(false)
  self.exchange.loader3d_js:setVisible(true)
  self:DetachView()
  local skinId = DefMgr:getItemDef(itemCfg.rewardId).ShowId
  local zipPath = string.format("data/http/weapon/2000_%d.zip", skinId)
  local omodPath = string.format("2000_%d/%d.omod", skinId, skinId)
  local texPath = string.format("2000_%d/%d.png_", skinId, skinId)
  local resPath = string.format("2000_%d/%d.ent", skinId, skinId)
  self.actorSkin = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key2")
  if gFunc_isStdioFileExist(zipPath) and self.actorSkin then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(self.actorSkin, 0, false)
    else
      self.actorSkin:attachUIModelView(actorView, 0, false)
    end
    actorView:setRotateAngle(90)
    actorView:setActorPosition(0, 90, 0)
    self.actorSkin:setScale(1)
    self.actorSkin:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
  end
end

function activityTreasureMainView:SetExchangeNum(num)
  if self.exchange.input_exchange_value:getText() ~= num then
    self.exchange.input_exchange_value:setText(num)
  end
end

function activityTreasureMainView:SetCanConvert(canConvert)
  if canConvert then
    self.exchange.convertCtrl:setSelectedIndex(0)
  else
    self.exchange.convertCtrl:setSelectedIndex(1)
  end
end

function activityTreasureMainView:SetExchangeTypeCount(num)
  self.exchange.list_02:setNumItems(num)
end

function activityTreasureMainView:SetExchangeCostItem(itemId)
  self.widgets.loader_icon:setTexture(MiniuiGetItemIconTexture(itemId))
  self.exchange.costItemIcon:setTexture(MiniuiGetItemIconTexture(itemId))
end

function activityTreasureMainView:SetExchangeCostItemNum(num)
  self.widgets.cost_item_number_txt:setText(num)
end

function activityTreasureMainView:SetTitle(titleStr)
  self.widgets.title_txt:setText(titleStr)
end

function activityTreasureMainView:SetBg(url)
  print("set bg url is", url)
  if url ~= "" then
    bgUrl = url
    self:RefreshBg()
  end
end

function activityTreasureMainView:RefreshRecordView(recordInfo)
  print("record info msg is", recordInfo)
  if tolua.isnull(self.root) then
    return
  end
  self.record.list_03:setNumItems(#recordInfo)
end

function activityTreasureMainView:RenderRecordItem(item, info, idx)
  local getItemNum = item:getChild("r_title_amount01")
  local getItemIcon = item:getChild("loader_icon01")
  local timeTxt = item:getChild("r_title_time")
  local costItemIcon = item:getChild("loader_icon02")
  local costItemNum = item:getChild("r_title_amount02")
  local bg = item:getChild("bg")
  local costNumber, costItemId = self:getParamNumAndId(info.costItems)
  local getNumber, getId = self:getParamNumAndId(info.items)
  timeTxt:setText(TimerApi.getLocalTime("%Y-%m-%d %H:%M:%S", info.timestamp))
  local firstItemGetStr = string.split(info.items, "|")[1]
  local firstItemGetInfo = string.split(firstItemGetStr, ",")
  costItemNum:setText(string.format("x%s", costNumber))
  costItemIcon:setTexture(MiniuiGetItemIconTexture(costItemId))
  getItemNum:setText(string.format("x%s", getNumber))
  local itemDef = DefMgr:getItemDef(getId)
  if itemDef.ShowType == 6 or itemDef.ShowType == 7 then
    if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, getItemIcon, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
      getItemIcon:setURL(path)
    else
      getItemIcon:setURL("ui/gunicons/weapon_default.png")
    end
  else
    getItemIcon:setTexture(MiniuiGetItemIconTexture(getId))
  end
  bg:setVisible(idx % 2 == 0)
end

function activityTreasureMainView:getParamNumAndId(str)
  local num, id = 0, 0
  for i, costInfoStr in ipairs(string.split(str, "|")) do
    local costInfo = string.split(costInfoStr, ",")
    if id == 0 and costInfo[2] then
      id = costInfo[2]
    end
    if costInfo[3] then
      num = num + tonumber(costInfo[3])
    end
  end
  return num, id
end

function activityTreasureMainView:RenderExchangeItem(item, idx, data, countData, exchangeIndex)
  local cfg = data[idx]
  local awardsInfo = cfg.awards[1]
  local consumeInfo = cfg.consumes[1]
  local extendData = cfg.extend
  local qualityCtrl = item:getController("c1")
  local amountTxt_complete = item:getChild("amount_txt_complete")
  local amountTxt_playing = item:getChild("amount_txt_playing")
  local costNumTxt = item:getChild("r_title_number2")
  local costImg = item:getChild("loader_icon2")
  local itemImg = item:getChild("item_img")
  local getNumTxt = item:getChild("get_num_txt")
  local getNumCtrl = item:getController("c2")
  amountTxt_playing:setVisible(true)
  local amountStr = string.format("%s/%s", 0, extendData.totalLimit)
  amountTxt_playing:setText(amountStr)
  amountTxt_complete:setVisible(false)
  costNumTxt:setText(consumeInfo.num)
  qualityCtrl:setSelectedIndex(awardsInfo.quality or 2)
  local itemDef = DefMgr:getItemDef(awardsInfo.rewardId)
  if not itemImg or tolua.isnull(itemImg) then
    return
  end
  if itemDef.ShowType == 6 or itemDef.ShowType == 7 then
    if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, itemImg, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
      itemImg:setURL(path)
    else
      itemImg:setURL("ui/gunicons/weapon_default.png")
    end
  else
    itemImg:setTexture(MiniuiGetItemIconTexture(awardsInfo.rewardId))
  end
  costImg:setTexture(MiniuiGetItemIconTexture(consumeInfo.id))
  if tonumber(awardsInfo.quantity) ~= 1 then
    getNumCtrl:setSelectedIndex(1)
  else
    getNumCtrl:setSelectedIndex(0)
  end
  getNumTxt:setText(awardsInfo.quantity)
  if tonumber(exchangeIndex) == tonumber(idx) then
    self:ClickExchangeItem(item)
  else
    self:HideSelectItem(item)
  end
  for itemId, v in pairs(countData.data) do
    print("activityTreasureMainView:RenderExchangeItem ", itemId, cfg.id)
    if tonumber(itemId) == tonumber(cfg.itemId) then
      local amountStr = string.format("%s/%s", v, extendData.totalLimit)
      local isComplete = tonumber(v) >= tonumber(extendData.totalLimit)
      amountTxt_playing:setText(amountStr)
      amountTxt_complete:setText(amountStr)
      amountTxt_playing:setVisible(not isComplete)
      amountTxt_complete:setVisible(isComplete)
    end
  end
  self:AddConvertTipShow(item, idx)
  if itemDef.ShowType == NoticeModeByExchange.ItemType.avatarType then
    GetInst("ShopService"):CheckSkinPartRes(itemDef.ShowId)
  end
end

function activityTreasureMainView:AddConvertTipShow(item, _idx)
  local eventDispatcher = GetInst("MiniUIEventDispatcher")
  local itemImg = item:getChild("item_img")
  item:setName("activityTreasureMainView_covert" .. _idx)
  itemImg:setCustomData(_idx)
  
  local function touchBeginFunc(obj, context)
    local idx = obj:getCustomData()
    local clickItem = obj
    isTouchIndex = idx
    threadpool:work(function()
      threadpool:wait(2)
      local uiManager = GetInst("MiniUIManager")
      local isShown = uiManager:IsShown("activityTreasureMain")
      if isShown and self.define.currentIndex == 2 and isTouchIndex == idx then
        local mgr = activityTreasureMgr
        local itemCfg = mgr.noticeModeExchangeInfo[idx]
        local award = itemCfg.awards[1]
        SetMTipsInfo(-1, clickItem:getCustomData(), false, award.rewardId)
        UpdateMTipsPosForMiniUINode(clickItem)
      end
    end)
  end
  
  local function touchEndFunc(obj, context)
    isTouchIndex = -1
    HideMTipsInfo()
  end
  
  eventDispatcher:addEventListener(itemImg, UIEventType_TouchBegin, touchBeginFunc)
  eventDispatcher:addEventListener(itemImg, UIEventType_TouchEnd, touchEndFunc)
end

function activityTreasureMainView:ClickExchangeItem(item)
  local selected_img = item:getChild("selected_img")
  selected_img:setVisible(true)
end

function activityTreasureMainView:HideSelectItem(item)
  local selected_img = item:getChild("selected_img")
  selected_img:setVisible(false)
  print("hide select item ")
end

function activityTreasureMainView:SetTaskCount(num)
  print("set num is", num)
  self.task.list_01:setNumItems(num)
  local redDotData = NewRedDotMgr:GetRedDotData(NewRedDotConst.E_DataType.BaoKu)
  NewRedDotMgr:UpdateUI(self.widgets.taskListPageBtn, redDotData.redDotType, redDotData.redDotNum)
end

function activityTreasureMainView:GetTaskConfigByItemIndex(idx)
  local mgr = activityTreasureMgr
  return mgr.taskCfgData.data[idx]
end

function activityTreasureMainView:RenderTaskItem(item, idx, taskCfg, taskStatue)
  print("activityTreasureMainView:RenderTaskItem idx,taskCfg,taskStatue:", idx, taskCfg.conditions, taskStatue.task_status)
  local title = item:getChild("r_title_renwu")
  local ctrlTaskStatue = item:getController("c1")
  local rewardList = item:getChild("reward_list")
  local receiveBtn = item:getChild("receive_btn")
  local goBtn = item:getChild("go_btn")
  local goText = goBtn:getChild("n5")
  local receivedBtn = item:getChild("received_btn")
  if not item:getName() or not tonumber(item:getName()) then
    local function onClickReceiveBtn()
      local service = GetInst("activityTreasureService")
      
      local itemIndex = tonumber(item:getName())
      local cfg = self:GetTaskConfigByItemIndex(itemIndex)
      service:CreateTaskSendMsg()
      self.define.currentTaskId = cfg.task_id
      service:SetReceiveGift(cfg.task_id)
      service:SendTaskMsg()
      print("\231\130\185\229\135\187\228\186\134\233\162\134\229\143\150\230\140\137\233\146\174")
      NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BaoKu, cfg.task_id)
      standReportEvent("9815", "TREASURE_MAINPAGE", "MissionReward", "click", {
        standby1 = cfg.task_id
      })
    end
    
    local function onClickGoBtn()
      local itemIndex = tonumber(item:getName())
      local cfg = self:GetTaskConfigByItemIndex(itemIndex)
      local taskStatus = activityTreasureMgr:GetTaskStatueById(cfg.task_id)
      if self:NeedJumpWatchAD(cfg, taskStatus) then
        print("activityTreasureMgr WatchAD call.", cfg.conditions)
        for k, v in pairs(cfg.conditions) do
          if tonumber(k) == UserTaskReportType.UserTaskReportType_WatchADNow then
            for adPos, value in pairs(v) do
              print("test ConfigAdPosition onClickGoBtn adPos = ", adPos)
              if adPos ~= -1 then
                WatchAdByPositionTask(adPos, true)
                break
              end
            end
          end
        end
      else
        global_jump_ui(cfg.action.action_go, cfg.action.action_value)
        local mgr = activityTreasureMgr
        mgr:CloseTreasureView()
        standReportEvent("9815", "TREASURE_MAINPAGE", "GoButton", "click", {
          standby1 = cfg.task_id
        })
        print("\231\130\185\229\135\187\228\186\134\229\137\141\229\190\128\230\140\137\233\146\174")
        local taskMgr = GetInst("UserTaskTriggerManager")
        taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_Jump, cfg.action.action_go, 1)
      end
    end
    
    local function onClickReceivedBtn()
      print("\231\130\185\229\135\187\228\186\134\229\183\178\233\162\134\229\143\150\230\140\137\233\146\174")
    end
    
    local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
    MiniUIEventDispatcher:addEventListener(receiveBtn, UIEventType_Click, onClickReceiveBtn)
    MiniUIEventDispatcher:addEventListener(goBtn, UIEventType_Click, onClickGoBtn)
    MiniUIEventDispatcher:addEventListener(receivedBtn, UIEventType_Click, onClickReceivedBtn)
  end
  
  local function renderGiftItem(comp, idx, obj)
    idx = idx + 1
    local giftItem = tolua.cast(obj, "miniui.GComponent")
    local itemIcon = giftItem:getChild("loader_icon01")
    local numTxt = giftItem:getChild("num_txt")
    giftItem:setName(tostring(idx))
    local giftInfo = taskCfg.gifts[idx]
    local itemDef = DefMgr:getItemDef(giftInfo.id)
    if itemDef.ShowType == 6 or itemDef.ShowType == 7 then
      if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, itemIcon, true) == 0 then
        local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
        itemIcon:setURL(path)
      else
        itemIcon:setURL("ui/gunicons/weapon_default.png")
      end
    else
      itemIcon:setTexture(MiniuiGetItemIconTexture(giftInfo.id))
    end
    numTxt:setVisible(giftInfo.num ~= 1)
    numTxt:setText(giftInfo.num)
  end
  
  local function clickGiftItem(obj, context)
    local giftItem = tolua.cast(context:getData(), "miniui.GComponent")
    local idx = tonumber(giftItem:getName())
    local giftInfo = taskCfg.gifts[idx]
    if not giftInfo then
      return
    end
    SetMTipsInfo(-1, "", false, giftInfo.id)
    UpdateMTipsPosForMiniUINode(giftItem)
  end
  
  local MiniUIComponents = GetInst("MiniUIComponents")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIComponents:clearCallback(rewardList, "GList.itemRenderer")
  MiniUIComponents:setCallback(rewardList, "GList.itemRenderer", renderGiftItem)
  MiniUIEventDispatcher:addEventListener(rewardList, UIEventType_ClickItem, clickGiftItem)
  title:setText(taskCfg.task_title)
  if taskStatue.task_status == TaskStatueTreasureEnum.TaskReceived then
    ctrlTaskStatue:setSelectedIndex(2)
  end
  if taskStatue.task_status == TaskStatueTreasureEnum.TaskCompleted then
    ctrlTaskStatue:setSelectedIndex(0)
    local redDotData = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.BaoKu, taskCfg.task_id)
    NewRedDotMgr:UpdateUI(receiveBtn, redDotData.redDotType, redDotData.redDotNum)
  end
  if taskStatue.task_status == TaskStatueTreasureEnum.TaskRewardReceived then
    ctrlTaskStatue:setSelectedIndex(1)
  end
  rewardList:setNumItems(#taskCfg.gifts)
  if taskCfg.action.action_go == 0 then
    goText:setText(GetS(50253))
    goBtn:setGrayed(true)
    goBtn:setTouchable(false)
  else
    goText:setText(GetS(50510))
    goBtn:setGrayed(false)
    goBtn:setTouchable(true)
  end
  local taskCondition = taskCfg.conditions
  for key, v in pairs(taskCondition) do
    if tonumber(key) == UserTaskReportType.UserTaskReportType_WatchADNow and taskStatue.task_status == TaskStatueTreasureEnum.TaskReceived then
      goText:setText(GetS(70452))
      goBtn:setGrayed(false)
      goBtn:setTouchable(true)
      for adPos, value in pairs(v) do
        if adPos ~= -1 then
          self:SetAdGetBtn(goBtn, adPos)
          break
        end
      end
    end
  end
end

function activityTreasureMainView:Timer(node)
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(node, function()
    self:OnUpdate()
  end, 1, -1, 1, false)
end

function activityTreasureMainView:OnUpdate()
  for k, v in pairs(ad_positon_call_pool) do
    if v then
      print("activityTreasureMainView:OnUptate ", ad_positon_call_pool)
      if v() then
        ad_positon_call_pool[k] = nil
      end
    end
  end
end

function activityTreasureMainView:SetAdGetBtn(btn, _ad_position)
  local ad_position = _ad_position
  if IsAdUseNewLogic(ad_position) then
    local function callback(result)
      print("\229\185\191\229\145\138\229\138\160\232\189\189\231\138\182\230\128\129newLogic adPosition,result = ", ad_position, result)
      
      if not result then
        btn:setTouchable(false)
        btn:setGrayed(true)
        if not ad_data_new.getAdLoadStatus(ad_position) then
          ad_positon_call_pool[ad_position] = function()
            if ad_data_new.getAdLoadStatus(ad_position) then
              print("\229\185\191\229\145\138\229\138\160\232\189\189\229\174\140\230\136\1441,id = ", ad_position)
              if GetInst("MiniUIManager"):IsShown("activityTreasureMainAutoGen") then
                self:SetTaskCount(#activityTreasureMgr.taskCfgData.data)
              end
              return true
            end
            return false
          end
        end
      end
    end
    
    local ad_inso = ad_data_new.GetAdInfoByPosId(ad_position)
    if ad_info then
      callback(ad_data_new.canShow(ad_position, ad_info))
    else
      GetInst("AdService"):IsAdCanShow(ad_position, callback)
    end
  else
    local bAdLoadStatus = t_ad_data.getAdLoadStatus(ad_position)
    print("\229\185\191\229\145\138\229\138\160\232\189\189\231\138\182\230\128\129oldLogic adPosition,status = ", ad_position, bAdLoadStatus)
    if not bAdLoadStatus then
      btn:setGrayed(true)
      btn:setTouchable(false)
      ad_positon_call_pool[ad_position] = function()
        if t_ad_data.getAdLoadStatus(ad_position) then
          print("\229\185\191\229\145\138\229\138\160\232\189\189\229\174\140\230\136\1442,id = ", ad_position)
          if GetInst("MiniUIManager"):IsShown("activityTreasureMainAutoGen") then
            self:SetTaskCount(#activityTreasureMgr.taskCfgData.data)
          end
          return true
        end
        return false
      end
    end
  end
end

function activityTreasureMainView:SetExchangeCostNum(num)
  self.exchange.exchangeCost:setText(num)
end

function activityTreasureMainView:ShowSkin(itemCfg)
  local actorView = self.exchange.loader3d_js:getOrInitModelView()
  if not actorView then
    return
  end
  self.exchange.loader_icon02:setVisible(false)
  self.exchange.loader3d_js:setVisible(true)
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

function activityTreasureMainView:SetAvatar(itemCfg)
  self.exchange.loader_icon02:setVisible(false)
  self.exchange.loader3d_js:setVisible(true)
  self:InitActor()
  local actorView = self.exchange.loader3d_js:getOrInitModelView()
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

function activityTreasureMainView:DetachView()
  local actorView = self.exchange.loader3d_js:getOrInitModelView()
  local actor = self.actor or self.actorSkin
  if actorView then
    actorView:setActorPosition(0, 0, 0)
  end
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor, 0)
    else
      actor:detachUIModelView(actorView, 0)
    end
  end
  if self.actorSkin then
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

function activityTreasureMainView:NeedJumpWatchAD(taskCfg, taskStatus)
  print("activityTreasureMainView:NeedJumpWatchAD taskCfg = ", taskCfg)
  print("activityTreasureMainView:NeedJumpWatchAD taskStatue = ", taskStatus)
  local taskCondition = taskCfg.conditions
  print("NeedJumpWatchAD taskCondition =", taskCondition)
  for k, v in pairs(taskCondition) do
    if tonumber(k) == UserTaskReportType.UserTaskReportType_WatchADNow and taskStatus.task_status == TaskStatueTreasureEnum.TaskReceived then
      return true
    end
  end
  return false
end

function activityTreasureMainView:UnRegTimer()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end
