local boat_festival_taskCtrl = Class("boat_festival_taskCtrl", ClassList.UIBaseCtrl)
local configTask, serverMsg
local default_item_id = 12945

function boat_festival_taskCtrl:Create(param)
  return ClassList.boat_festival_taskCtrl.new(param)
end

function boat_festival_taskCtrl:Init(param)
  self.super:Init(param)
end

function boat_festival_taskCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function boat_festival_taskCtrl:Refresh()
  self.super:Refresh()
  configTask = GetInst("BoatFestivalManager").config_parse.taskList[1]
  self:setConfigView()
  local len = #configTask.mission
  for i = 1, len do
    GetInst("RoomService"):ReqMapSupportQuickupRent(configTask.mission[i].mapId)
  end
  if not serverMsg then
    self:getServerData()
  else
    self:setServerMsgView()
  end
end

function boat_festival_taskCtrl:Reset()
  self.super:Reset()
  configTask = nil
  serverMsg = nil
end

function boat_festival_taskCtrl:FGUIHandleEvent(eventName)
end

function boat_festival_taskCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("boat_festival_taskAutoGen", true)
end

function boat_festival_taskCtrl:setConfigView()
  local len = #configTask.mission
  self.view.widgets.list_task:setNumItems(len)
end

function boat_festival_taskCtrl:getServerData()
  GetInst("BoatFestivalManager"):reqMission("share_mission_status", "boat_festival", nil, self:handler(self, self.taskDataCalBack))
end

function boat_festival_taskCtrl:setServerMsgView()
  if not serverMsg then
    return
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("boat_festival_task")
  if not ctrl then
    return
  end
  self:SortList()
  local nodeItem
  for i = 1, #configTask.mission do
    nodeItem = self.view.widgets.list_task:getChildAt(i - 1)
    self:setListItemView(nodeItem, configTask.mission[i])
  end
  ctrl = GetInst("MiniUIManager"):GetCtrl("boat_festival_main")
  if ctrl then
    ctrl:refreshViewByData(serverMsg)
  end
  self:checkGuide(serverMsg)
end

function boat_festival_taskCtrl:List_taskItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon_loader = item:getChild("icon")
  local btn_get = item:getChild("btn_get")
  local btn_goto = item:getChild("btn_goto")
  local btn_grey = item:getChild("btn_grey")
  self:RemoveListener(icon_loader)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(icon_loader, UIEventType_Click, function(obj, context)
    self:ShowTips_icon_OnClick(obj, context, idx)
  end)
  icon_loader:setCustomData({
    eventKey = tonumber(key)
  })
  self:RemoveListener(btn_get)
  key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_get, UIEventType_Click, function(obj, context)
    self:btn_get_OnClick(obj, context, idx)
  end)
  btn_get:setCustomData({
    eventKey = tonumber(key)
  })
  self:RemoveListener(btn_goto)
  key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_goto, UIEventType_Click, function(obj, context)
    self:btn_goto_OnClick(obj, context, idx)
  end)
  btn_goto:setCustomData({
    eventKey = tonumber(key)
  })
end

function boat_festival_taskCtrl:setListItemView(nodeItem, itemConfig)
  local bonus = itemConfig.bonus[1]
  local itemId = bonus.itemId
  local num = bonus.num
  local progress = serverMsg.tasks[itemConfig.taskId].progress
  local status = serverMsg.tasks[itemConfig.taskId].status
  local label_name = nodeItem:getChild("title")
  local icon_loader = nodeItem:getChild("icon")
  local label_count = nodeItem:getChild("number")
  local btn_get = nodeItem:getChild("btn_get")
  local btn_goto = nodeItem:getChild("btn_goto")
  local btn_grey = nodeItem:getChild("btn_grey")
  local ctrlC1 = nodeItem:getController("c1")
  label_name:setText(string.format([[
%s
(%d/%d)]], itemConfig.name, progress, itemConfig.target))
  icon_loader:setTexture(itemId == "mis_item_3" and MiniuiGetItemIconTexture(default_item_id) or MiniuiGetItemIconTexture(itemId))
  label_count:setText("x" .. tostring(num))
  if status and status == 0 or status == 1 or status == 2 then
    ctrlC1:setSelectedIndex(status)
  end
end

function boat_festival_taskCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function boat_festival_taskCtrl:ShowTips_icon_OnClick(obj, context, idx)
  local itemConfig = configTask.mission[idx + 1]
  local itemId = itemConfig.bonus[1].itemId
  if itemId then
    SetMTipsInfo(-1, "", false, itemId == "mis_item_3" and 10002 or itemId)
  end
end

function boat_festival_taskCtrl:btn_get_OnClick(obj, context, idx)
  local itemConfig = configTask.mission[idx + 1]
  GetInst("BoatFestivalManager"):reqMission("share_mission_getaward", "boat_festival", {
    taskId = itemConfig.taskId
  }, self:handler(self, self.taskDataCalBack))
end

function boat_festival_taskCtrl:btn_goto_OnClick(obj, context, idx)
  local itemConfig = configTask.mission[idx + 1]
  if itemConfig.event == 28 then
    GetInst("BoatFestivalManager"):OpenShareView({c_index = 0, code = ""})
    GetInst("MiniUIManager"):CloseUI("boat_festival_taskAutoGen", true)
  elseif itemConfig.event == 29 then
    GetInst("BoatFestivalManager"):OpenShareView({c_index = 2, code = ""})
    GetInst("MiniUIManager"):CloseUI("boat_festival_taskAutoGen", true)
  else
    threadpool:work(function()
      local mapId = itemConfig.mapId
      if mapId == GetInst("BoatFestivalManager").config_parse.rank[1].id then
        standReportEvent("9812", "BOAT_FESTIVAL_HOMEPAGE", "RnterButton", "click")
      elseif mapId == GetInst("BoatFestivalManager").config_parse.rank[2].id then
        standReportEvent("9812", "BOAT_FESTIVAL_HOMEPAGE", "JoinButton", "click")
      end
      local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(mapId, {forceQuickUpCSRoom = true}, nil, nil, 8)
      if not ret then
        ShowGameTips(tips or GetS(35888))
      else
        GetInst("MiniUIManager"):CloseUI("boat_festival_mainAutoGen", true)
        GetInst("MiniUIManager"):CloseUI("boat_festival_taskAutoGen", true)
        GetInst("BoatFestivalManager"):SetBackUI(75)
      end
    end)
  end
end

function boat_festival_taskCtrl:SortList()
  table.sort(configTask.mission, function(a, b)
    local statusA = 0
    local statusB = 0
    for key, value in pairs(serverMsg.tasks) do
      if key == a.taskId then
        statusA = value.status
      elseif key == b.taskId then
        statusB = value.status
      end
    end
    if statusA == statusB then
      return a.taskId < b.taskId
    elseif statusA == 1 then
      return true
    elseif statusB == 1 then
      return false
    elseif statusA == 2 then
      return false
    elseif statusB == 2 then
      return true
    end
    return false
  end)
end

function boat_festival_taskCtrl:taskDataCalBack(ret)
  if ret and ret.ret and ret.ret == 0 then
    serverMsg = ret.msg
    self:setServerMsgView()
    if serverMsg and serverMsg.bonus then
      local rewardItems = serverMsg.bonus.items or {}
      if serverMsg.bonus.share and 0 < #serverMsg.bonus.share then
        for key, value in pairs(serverMsg.bonus.share) do
          table.insert(rewardItems, value)
        end
      end
      local rewardId = default_item_id
      if 0 < #rewardItems then
        rewardId = rewardItems[1].id == "mis_item_3" and default_item_id or rewardItems[1].id
        GetInst("BoatFestivalManager"):OpenRewardView(rewardId, rewardItems[1].num)
      end
    end
  elseif not ret or ret.msg then
  end
end

function boat_festival_taskCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

local isChecked = false

function boat_festival_taskCtrl:checkGuide(serverMsg)
  if isChecked then
    return
  end
  isChecked = true
  local needGuide = not getkv("boat_festival_guide_finished")
  if needGuide then
    local isOpen = GetInst("BoatFestivalManager"):taskIsOpen()
    local eventType = GetInst("UserTaskInterface").define and GetInst("UserTaskInterface").define.EventType and GetInst("UserTaskInterface").define.EventType.LoginCount or 18
    local can_get_reward = false
    for i = 1, #serverMsg.tasks do
      if serverMsg.tasks[i].event == eventType then
        if serverMsg.tasks[i].status == 1 then
          can_get_reward = true
        end
        break
      end
    end
    if isOpen and can_get_reward then
      local loginTask
      local len = #configTask.mission
      for i = 1, len do
        if configTask.mission[i].event == eventType then
          loginTask = configTask.mission[i]
          break
        end
      end
      self:setListItemView(self.view.widgets.item_task_guie, loginTask)
      self.view.widgets.guide:setVisible(true)
    else
      self.view.widgets.guide:setVisible(false)
    end
  else
    self.view.widgets.guide:setVisible(false)
  end
end

function boat_festival_taskCtrl:btn_get_guieClick()
  setkv("boat_festival_guide_finished", 1)
  self.view.widgets.guide:setVisible(false)
  local eventType = GetInst("UserTaskInterface").define and GetInst("UserTaskInterface").define.EventType and GetInst("UserTaskInterface").define.EventType.LoginCount or 18
  local loginTask
  local len = #configTask.mission
  for i = 1, len do
    if configTask.mission[i].event == eventType then
      loginTask = configTask.mission[i]
    end
  end
  if loginTask then
    GetInst("BoatFestivalManager"):reqMission("share_mission_getaward", "boat_festival", {
      taskId = loginTask.taskId
    }, self:handler(self, self.taskDataCalBack))
  end
end
