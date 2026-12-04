local boat_festival_mainCtrl = Class("boat_festival_mainCtrl", ClassList.UIBaseCtrl)
local serverMsg
local bGetReward = false
local default_item_id = 12945

function boat_festival_mainCtrl:Create(param)
  return ClassList.boat_festival_mainCtrl.new(param)
end

function boat_festival_mainCtrl:Init(param)
  self.super:Init(param)
end

function boat_festival_mainCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function boat_festival_mainCtrl:Refresh()
  standReportEvent("9812", "BOAT_FESTIVAL_HOMEPAGE", "-", "view")
  self.super:Refresh()
  self.config = GetInst("BoatFestivalManager").config_parse
  if self.config then
    self:RefreshActivityTime()
    GetInst("RoomService"):ReqMapSupportQuickupRent(self.config.rank[1].id)
    GetInst("RoomService"):ReqMapSupportQuickupRent(self.config.rank[2].id)
  end
  self:getServerData()
end

function boat_festival_mainCtrl:RefreshActivityTime()
  if self.config then
    local startTime = GetInst("TimerUtil"):TimeStr2TimeStamp(self.config.startTime)
    local endTime = GetInst("TimerUtil"):TimeStr2TimeStamp(self.config.endTime)
    local str = GetS(102751) .. string.format(GetS(102746), os.date("%m", startTime), os.date("%d", startTime), os.date("%m", endTime), os.date("%d", endTime))
    self.view.widgets.lable_time:setText(str)
    str = string.format(GetS(103138), self.config.bind_phone.rewards.num)
    self.view.widgets.title_tips:setText(str)
    self.view.widgets.buy_icon:setTexture(MiniuiGetItemIconTexture(default_item_id))
  end
end

function boat_festival_mainCtrl:Reset()
  self.super:Reset()
  self.config = nil
end

function boat_festival_mainCtrl:FGUIHandleEvent(eventName)
end

function boat_festival_mainCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

local isChecked = false

function boat_festival_mainCtrl:checkGuide()
  if isChecked then
    return
  end
  isChecked = true
  local needGuide = not getkv("boat_festival_guide_finished")
  if needGuide then
    local isOpen = GetInst("BoatFestivalManager"):taskIsOpen()
    local eventType = GetInst("UserTaskInterface").define and GetInst("UserTaskInterface").define.EventType and GetInst("UserTaskInterface").define.EventType.LoginCount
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
      self.view.widgets.guide:setVisible(true)
    else
      self.view.widgets.guide:setVisible(false)
    end
  else
    self.view.widgets.guide:setVisible(false)
  end
end

function boat_festival_mainCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("boat_festival_mainAutoGen", true)
end

function boat_festival_mainCtrl:Btn_helpClick()
  GetInst("BoatFestivalManager"):OpenRulesView(string.gsub(GetS(103101), "\\n", "\n"))
end

function boat_festival_mainCtrl:Btn_taskClick()
  standReportEvent("9812", "BOAT_FESTIVAL_HOMEPAGE", "ReceiveZongziButton", "click")
  GetInst("BoatFestivalManager"):OpenTaskView()
end

function boat_festival_mainCtrl:Btn_task_guideClick()
  self.view.widgets.guide:setVisible(false)
  self:Btn_taskClick()
end

function boat_festival_mainCtrl:Btn_sortClick()
  GetInst("BoatFestivalManager"):OpenRankingView()
end

function boat_festival_mainCtrl:Btn_shopClick()
  GetInst("BoatFestivalManager"):OpenShopView()
end

function boat_festival_mainCtrl:Btn_bindClick()
  if not GetInst("BoatFestivalManager"):bindPhoneIsOpen() then
    return
  end
  local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
  if serverMsg and serverMsg.pick_phone_rewards then
    bGetReward = serverMsg.pick_phone_rewards == 1
  end
  if not bBindPhone then
    GetInst("BoatFestivalManager"):OpenBindView()
    standReportEvent("9812", "BOAT_FESTIVAL_HOMEPAGE", "BindPhoneButton", "click", {standby1 = 1})
  elseif not bGetReward then
    GetInst("BoatFestivalManager"):reqBindPhoneReward(self:handler(self, self.bindPhoneCalBack))
    standReportEvent("9812", "BOAT_FESTIVAL_HOMEPAGE", "BindPhoneButton", "click", {standby1 = 0})
  else
    ShowGameTips(GetS(103137))
  end
end

function boat_festival_mainCtrl:Btn_goto_1Click()
  standReportEvent("9812", "BOAT_FESTIVAL_HOMEPAGE", "RnterButton", "click")
  self:gotoGameByIndex(1)
end

function boat_festival_mainCtrl:Btn_goto_2Click()
  standReportEvent("9812", "BOAT_FESTIVAL_HOMEPAGE", "JoinButton", "click")
  self:gotoGameByIndex(2)
end

function boat_festival_mainCtrl:gotoGameByIndex(param)
  if self.config then
    if GetInst("BoatFestivalManager"):isEnd() then
      return
    end
    threadpool:work(function()
      local ret, tips, failCode = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(self.config.rank[param].id, {forceQuickUpCSRoom = true}, nil, nil, 8)
      if not ret then
        ShowGameTips(tips or GetS(35888))
      else
        GetInst("MiniUIManager"):CloseUI("boat_festival_mainAutoGen", true)
        GetInst("BoatFestivalManager"):SetBackUI(75)
      end
    end)
  end
end

function boat_festival_mainCtrl:refreshViewByData(param)
  if not serverMsg then
    serverMsg = param
  else
    serverMsg.award_num = param.award_num or serverMsg.award_num
    serverMsg.exchange_num = param.exchange_num or serverMsg.exchange_num
    serverMsg.tasks = param.tasks or serverMsg.tasks
    serverMsg.pick_phone_rewards = param.pick_phone_rewards or serverMsg.pick_phone_rewards
  end
  if not serverMsg or not serverMsg.tasks then
    return
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("boat_festival_main")
  if not ctrl then
    return
  end
  local isShow = false
  for i = 1, #serverMsg.tasks do
    if serverMsg.tasks[i].status == 1 then
      isShow = true
      break
    end
  end
  self.view.widgets.taskRedFlag:setVisible(isShow)
  self:refreshCoinNum(tostring(serverMsg.exchange_num))
  self:checkGuide()
  self:checkBindPhone()
end

function boat_festival_mainCtrl:refreshCoinNum(val)
  if self.view then
    self.view.widgets.buy_price:setText(val)
  end
end

function boat_festival_mainCtrl:checkBindPhone()
  local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
  if serverMsg and serverMsg.pick_phone_rewards then
    bGetReward = serverMsg.pick_phone_rewards == 1
  end
  local hideByApiId = false
  local apiId = GetClientInfo():getApiId()
  local no_appids = self.config.bind_phone.no_appids or {}
  for key, value in pairs(no_appids) do
    if value == apiId then
      hideByApiId = true
      break
    end
  end
  self.view.widgets.group_bind:setVisible(not bGetReward and not hideByApiId and GetInst("BoatFestivalManager"):bindPhoneIsOpen())
  self.view.widgets.bindRedFlag:setVisible(bBindPhone and not bGetReward)
end

function boat_festival_mainCtrl:getServerData()
  GetInst("BoatFestivalManager"):reqMission("share_mission_status", "boat_festival", nil, self:handler(self, self.taskDataCalBack))
end

function boat_festival_mainCtrl:bindPhoneCalBack(ret)
  if ret and ret.ret and ret.ret == 0 then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("boat_festival_main")
    if not ctrl then
      return
    end
    if serverMsg then
      serverMsg.pick_phone_rewards = 1
    end
    bGetReward = true
    self:checkBindPhone()
    if self.config then
      local itemId = self.config.bind_phone.rewards.itemId == "mis_item_3" and default_item_id or self.config.bind_phone.rewards.itemId
      GetInst("BoatFestivalManager"):OpenRewardView(itemId, self.config.bind_phone.rewards.num)
      serverMsg.exchange_num = serverMsg.exchange_num + self.config.bind_phone.rewards.num
      self:refreshCoinNum(tostring(serverMsg.exchange_num))
    end
  elseif not ret or ret.msg then
  end
end

function boat_festival_mainCtrl:taskDataCalBack(ret)
  if ret and ret.ret and ret.ret == 0 then
    self:refreshViewByData(ret.msg)
  elseif not ret or ret.msg then
  end
end

function boat_festival_mainCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end
