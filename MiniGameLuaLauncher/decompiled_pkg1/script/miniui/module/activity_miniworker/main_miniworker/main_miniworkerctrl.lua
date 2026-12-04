local main_miniWorkerCtrl = Class("main_miniWorkerCtrl", ClassList.UIBaseCtrl)

function main_miniWorkerCtrl:Create(param)
  return ClassList.main_miniWorkerCtrl.new(param)
end

function main_miniWorkerCtrl:Init(param)
  self.super:Init(param)
  self.isReqing = false
  self.schedulerKey = nil
end

function main_miniWorkerCtrl:Start()
  self.super:Start()
  self.model:OrganizeSkinPartDefs()
  self:initStatus()
  self:UpdateExchangeNum()
  self.view:InitView()
end

function main_miniWorkerCtrl:Refresh()
  self.super:Refresh()
  self:checkGuide()
  standReportEvent("9811", "HAPPY_TOWN_TOP", "-", "view")
end

function main_miniWorkerCtrl:Reset()
  self.super:Reset()
  self.isReqing = false
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
  self.schedulerKey = nil
end

function main_miniWorkerCtrl:FGUIHandleEvent(eventName)
end

function main_miniWorkerCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function main_miniWorkerCtrl:checkGuide()
  local needGuide = not getkv("main_miniWorker_guide")
  if needGuide then
    local isOpen = GetInst("MiniWorkerManger"):getMiniWorkerStatus()
    local taskDateList = GetInst("MiniWorkerManger"):getTaskDate() or {}
    local loginTask
    local eventType = GetInst("UserTaskInterface").define and GetInst("UserTaskInterface").define.EventType and GetInst("UserTaskInterface").define.EventType.LoginCount or 18
    for key, value in pairs(taskDateList) do
      if value.event == eventType then
        loginTask = value
        break
      end
    end
    if isOpen and loginTask and loginTask.status == 1 then
      self.view.widgets.guide:setVisible(true)
      self:setGuideTaskItemView(self.view.widgets.guide_task_item, loginTask)
    else
      self.view.widgets.guide:setVisible(false)
    end
    setkv("main_miniWorker_guide", 1)
  else
    self.view.widgets.guide:setVisible(false)
  end
end

function main_miniWorkerCtrl:setGuideTaskItemView(guide_task_item, taskData)
  local icon = guide_task_item:getChild("icon")
  local txtNum = guide_task_item:getChild("number")
  local title = guide_task_item:getChild("title")
  local btn_type = guide_task_item:getChild("btn_type")
  local itemId = taskData.bonus[1].itemId
  itemId = itemId == "mis_item_3" and GetInst("MiniWorkerManger"):GetSpecialItemId() or itemId
  local itemNum = taskData.bonus[1].num
  title:setText(taskData.name .. "(" .. taskData.progress .. "/" .. taskData.target .. ")")
  txtNum:setText("X" .. itemNum)
  icon:setIcon("items/icon" .. itemId .. ".png")
  btn_type:setTouchable(true)
  btn_type:getController("tpTab"):setSelectedIndex(1)
  self:RemoveListener(btn_type)
  btn_type.key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_type, UIEventType_Click, function(obj, context)
    GetInst("MiniWorkerService"):ReqGetReward("mini_worker_mission", 18, 1, self:handler(self, self.ResRewardStatus))
    self.view.widgets.guide:setVisible(false)
  end)
end

function main_miniWorkerCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("main_miniWorkerAutoGen", true)
end

function main_miniWorkerCtrl:initStatus()
  local isOpen = GetInst("MiniWorkerManger"):getMiniWorkerStatus()
  if isOpen then
    self.view.widgets.btn_taskTab:setVisible(true)
    local taskList = GetInst("MiniWorkerManger"):getTaskDate() or {}
    self.view.widgets.list_task:setNumItems(#taskList)
    self.view.widgets.title_infp:setText(GetS(102904))
  else
    self.view.widgets.btn_taskTab:setVisible(false)
    self.view.widgets.title_infp:setText(GetS(102905))
    self.view.widgets.ctrl_tap:setSelectedIndex(1)
  end
  local shopList = GetInst("MiniWorkerManger"):getShopConfig() or {}
  self.view.widgets.list_shop:setNumItems(#shopList)
end

function main_miniWorkerCtrl:Btn_helpClick()
  GetInst("MiniWorkerManger"):openRulesView(string.gsub(GetS(102901), "\\n", "\n"))
end

function main_miniWorkerCtrl:Btn_gotoClick()
  standReportEvent("9811", "HAPPY_TOWN_TOP", "DailyButton", "click")
  threadpool:work(function()
    local mapId = GetInst("MiniWorkerManger"):getWorkerMapId()
    local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(mapId, {forceQuickUpCSRoom = true}, nil, nil, 7)
    if not ret then
      ShowGameTips(tips or GetS(35888))
    else
      GetInst("MiniWorkerManger"):SetBackUI(74)
    end
  end)
end

function main_miniWorkerCtrl:Btn_taskTabClick()
  self.view.widgets.ctrl_tap:setSelectedIndex(0)
end

function main_miniWorkerCtrl:Btn_shopTabClick()
  standReportEvent("9811", "HAPPY_TOWN_TOP", "ShopButton", "click")
  self.view.widgets.ctrl_tap:setSelectedIndex(1)
end

function main_miniWorkerCtrl:List_taskItemRenderer(comp, idx, obj)
  local taskDateList = GetInst("MiniWorkerManger"):getTaskDate()
  if not taskDateList or next(taskDateList) == nil then
    return
  end
  self.view:TaskItemRenderer(obj, idx + 1, taskDateList[idx + 1])
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon_loader = item:getChild("icon")
  self:RemoveListener(icon_loader)
  icon_loader.key = GetInst("MiniUIEventDispatcher"):addEventListener(icon_loader, UIEventType_Click, function(obj, context)
    self:ShowTips_ShopItem_OnClick(obj, context, taskConfiglist.mission[idx + 1].bonus[1].itemId)
  end)
  local buyBtn = item:getChild("btn_type")
  self:RemoveListener(buyBtn)
  buyBtn.key = GetInst("MiniUIEventDispatcher"):addEventListener(buyBtn, UIEventType_Click, function(obj, context)
    if self.List_taskClickItem then
      self:List_taskClickItem(obj, context, idx)
    end
  end)
end

function main_miniWorkerCtrl:List_taskClickItem(obj, context, idx)
  local itemIndex = idx + 1
  local taskList = GetInst("MiniWorkerManger"):getTaskDate()
  if not taskList or next(taskList) == nil then
    return
  end
  if taskList[itemIndex].status == 0 then
    self:Btn_gotoClick()
  elseif taskList[itemIndex].status == 1 then
    GetInst("MiniWorkerService"):ReqGetReward("mini_worker_mission", taskList[itemIndex].event, taskList[itemIndex].taskIndex, self:handler(self, self.ResRewardStatus))
  end
end

function main_miniWorkerCtrl:List_shopItemRenderer(comp, idx, obj)
  local shopList = GetInst("MiniWorkerManger"):getShopConfig()
  if not shopList or next(shopList) == nil then
    return
  end
  local itemUnlock = self.model:GetSkinParttatus(shopList[idx + 1].items[1].id)
  self.view:ShopItemRenderer(obj, idx + 1, shopList[idx + 1], itemUnlock)
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon_loader = item:getChild("itemIcon")
  self:RemoveListener(icon_loader)
  icon_loader.key = GetInst("MiniUIEventDispatcher"):addEventListener(icon_loader, UIEventType_Click, function(obj, context)
    self:ShowTips_ShopItem_OnClick(obj, context, shopList[idx + 1].items[1].id)
  end)
  local buyBtn = item:getChild("btn_type")
  self:RemoveListener(buyBtn)
  buyBtn.key = GetInst("MiniUIEventDispatcher"):addEventListener(buyBtn, UIEventType_Click, function(obj, context)
    if self.List_shopClickItem then
      self:List_shopClickItem(obj, context, idx)
    end
  end)
end

function main_miniWorkerCtrl:ShowTips_ShopItem_OnClick(obj, context, itemId)
  local tipsId = itemId == "mis_item_3" and GetInst("MiniWorkerManger"):GetSpecialItemId() or itemId
  if tipsId then
    SetMTipsInfo(-1, "", false, tipsId)
  end
end

function main_miniWorkerCtrl:List_shopClickItem(obj, context, idx)
  local itemIndex = idx + 1
  if self.isReqing then
    return
  end
  self.isReqing = true
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
  GetInst("MiniWorkerService"):ReqExchangeProp("mini_worker_store", itemIndex, 1, self:handler(self, self.ResExchangeProp))
end

function main_miniWorkerCtrl:refreshMissionStatus(ret)
  if not GetInst("MiniUIManager"):IsShown("main_miniWorkerAutoGen") then
    return
  end
  GetInst("MiniWorkerManger"):setAwardNum(ret.msg.exchange_num)
  GetInst("MiniWorkerManger"):setTaskDate(ret.msg.tasks)
  self:UpdateExchangeNum()
  local taskList = GetInst("MiniWorkerManger"):getTaskDate() or {}
  self.view.widgets.list_task:setNumItems(#taskList)
end

function main_miniWorkerCtrl:refreshExchangeStatus(ret)
  if not GetInst("MiniUIManager"):IsShown("main_miniWorkerAutoGen") then
    return
  end
  GetInst("MiniWorkerManger"):setAwardNum(ret.msg.num)
  self:UpdateExchangeNum()
  local itemDef = ItemDefCsv:get(ret.msg.t_goods[1].id)
  if itemDef and itemDef.ShowType == 3 then
    local function refreshCall()
      if not GetInst("MiniUIManager"):IsShown("main_miniWorkerAutoGen") then
        return
      end
      self.model:OrganizeSkinPartDefs()
      local shopList = GetInst("MiniWorkerManger"):getShopConfig() or {}
      self.view.widgets.list_shop:setNumItems(#shopList)
    end
    
    local ShopServiceInst = GetInst("ShopService")
    ShopServiceInst:ReqOwnedPartInfo(refreshCall)
  end
end

function main_miniWorkerCtrl:ResRewardStatus(ret)
  if ret then
    if ret.ret == 0 then
      self:refreshMissionStatus(ret)
      local itemId = ret.msg.bonus.share[1].id
      itemId = itemId == "mis_item_3" and GetInst("MiniWorkerManger"):GetSpecialItemId() or itemId
      local num = ret.msg.bonus.share[1].num
      GetInst("MiniWorkerManger"):oprenRewardUI(itemId, num)
    elseif ret.ret == 6000006 then
      ShowGameTipsWithoutFilter(GetS(102916))
    else
      ShowGameTipsWithoutFilter(GetS(102915))
    end
  else
    print("ret== nil")
  end
end

function main_miniWorkerCtrl:ResExchangeProp(ret)
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function()
    self.isReqing = false
  end, 0, 0, 0.5, false)
  if ret then
    if ret.ret == 0 then
      self:refreshExchangeStatus(ret)
      local id = ret.msg.t_goods[1].id
      local num = ret.msg.t_goods[1].num
      GetInst("MiniWorkerManger"):oprenRewardUI(id, num)
    elseif ret.ret == 6000002 then
      ShowGameTipsWithoutFilter(GetS(102913))
    elseif ret.ret == 6000006 then
      ShowGameTipsWithoutFilter(GetS(102916))
    else
      ShowGameTipsWithoutFilter(GetS(102915))
    end
  else
    print("ret== nil")
  end
end

function main_miniWorkerCtrl:UpdateExchangeNum()
  local awardNum = GetInst("MiniWorkerManger"):getAwardNum()
  self.view.widgets.coinNum:setText(awardNum)
end

function main_miniWorkerCtrl:RemoveListener(btn)
  if btn and btn.key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.key)
    btn.key = nil
  end
end
