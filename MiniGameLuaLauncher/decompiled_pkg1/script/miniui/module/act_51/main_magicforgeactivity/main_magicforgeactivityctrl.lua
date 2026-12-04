local main_magicForgeActivityCtrl = Class("main_magicForgeActivityCtrl", ClassList.UIBaseCtrl)

function main_magicForgeActivityCtrl:Create(param)
  return ClassList.main_magicForgeActivityCtrl.new(param)
end

function main_magicForgeActivityCtrl:Init(param)
  self.super:Init(param)
  self.define.Angle = {
    [-1] = {min = -160, max = -120},
    [-2] = {min = 55, max = 95},
    [1] = {min = -20, max = 20},
    [2] = {min = -95, max = -45},
    [3] = {min = 125, max = 170}
  }
  self.define.ItemType = {
    Skin = 1,
    Horse = 2,
    Avatar = 3,
    Weapon = 6,
    Paint = 9
  }
  self.eventHandlers = {}
end

function main_magicForgeActivityCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.eventHandlers[GameEventType.MiniCoinChange] = SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    self:FGUIHandleEvent(GameEventType.MiniCoinChange)
  end)
  self.eventHandlers[GameEventType.PayResult] = SubscribeGameEvent(nil, GameEventType.PayResult, function(context)
    self:FGUIHandleEvent(GameEventType.PayResult)
  end)
  self.eventHandlers[GameEventType.PokedexChange] = SubscribeGameEvent(nil, GameEventType.PokedexChange, function(context)
    self:FGUIHandleEvent(GameEventType.PokedexChange)
  end)
end

function main_magicForgeActivityCtrl:Refresh()
  self.super:Refresh()
  self.state, self.level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  self.lastLevel = self.level
  self.curTarget = 0
  self.enterIdx = 0
  self.enterEnd = self.state == 1 and self.level + 1 or 7
  self.schedulerEnter = GetInst("MiniUIScheduler"):regGloabel(function()
    self.view:SetShowRewardByLevel(4, self.enterIdx)
    self.enterIdx = self.enterIdx + 1
    if self.enterIdx == self.enterEnd then
      self.schedulerEnd = GetInst("MiniUIScheduler"):regGloabel(function()
        self.view:SetForgeData(self.state, self.level)
        GetInst("MiniUIScheduler"):unreg(self.schedulerEnd)
        self.schedulerEnd = nil
      end, 0.5, nil, 0, false)
      GetInst("MiniUIScheduler"):unreg(self.schedulerEnter)
      self.schedulerEnter = nil
    end
  end, 0.25, 7, 0.1, false)
  standReportEvent("93", "MAIN_PAGE", "-", "view", {act_id = 51})
end

function main_magicForgeActivityCtrl:ShowForgingTips()
  if GetInst("MagicForgeActInterface"):GetCurForgeType() then
    self.view.root:getController("c2"):setSelectedIndex(4)
    local t = self.view.root:getTransition("t3")
    GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    end)
  else
    self.view.root:getController("c2"):setSelectedIndex(1)
    local t = self.view.root:getTransition("t0")
    GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    end)
  end
end

function main_magicForgeActivityCtrl:ShowResultTips(target)
  if 0 < target then
    self.view.widgets.title_jhcg:setText(GetS(30809, target))
    self.view.root:getController("c2"):setSelectedIndex(3)
    local t = self.view.root:getTransition("t4")
    GetInst("MiniUIComponents"):run(t, "Transition.play", function()
      self.schedulerKey1 = GetInst("MiniUIScheduler"):regGloabel(function()
        self:ShowResultEnd()
      end, 1, 0, 0, false)
    end)
  elseif GetInst("MagicForgeActInterface"):GetCurForgeType() then
    self.view.root:getController("c2"):setSelectedIndex(2)
    local t = self.view.root:getTransition("t2")
    GetInst("MiniUIComponents"):run(t, "Transition.play", function()
      self.schedulerKey1 = GetInst("MiniUIScheduler"):regGloabel(function()
        self:Btn_lqjlClick(true)
        self:ShowResultEnd()
      end, 1, 0, 0, false)
    end)
  else
    self.view.root:getController("c2"):setSelectedIndex(5)
    local t = self.view.root:getTransition("t0")
    GetInst("MiniUIComponents"):run(t, "Transition.play", function()
      self.schedulerKey1 = GetInst("MiniUIScheduler"):regGloabel(function()
        self:ShowResultEnd()
      end, 1, 0, 0, false)
    end)
  end
end

function main_magicForgeActivityCtrl:PlayLotteryAnim()
  self.running = true
  self.state, self.level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  local target = self.level - self.lastLevel
  if target == 0 then
    target = math.random(-2, -1)
  end
  self.lastLevel = self.level
  self.curTarget = target
  self.targetAngle = 2160 + math.random(self.define.Angle[target].min, self.define.Angle[target].max)
  self.count, self.angle, self.speed = 0, 0, 10
  self.view:PlayZPEffect(0)
  self:unregScheduler()
  self:ShowForgingTips()
  self.view.root:getController("c4"):setSelectedIndex(0)
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:UpdateShow()
  end, 0.02, nil, 0, false)
end

function main_magicForgeActivityCtrl:ShowResultEnd()
  self.view.root:getController("c2"):setSelectedIndex(0)
  self.view.root:getController("c4"):setSelectedIndex(1)
  GetInst("MiniUIScheduler"):unreg(self.schedulerKey1)
  self.schedulerKey1 = nil
  self.running = false
  self.state, self.level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  self.view:SetForgeData(self.state, self.level)
end

function main_magicForgeActivityCtrl:OnResDownLoad()
  self.state, self.level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  self.view:SetForgeData(self.state, self.level)
end

function main_magicForgeActivityCtrl:UpdateShow()
  self.count = self.count + 1
  local nextAngle = self.angle + self.speed
  if nextAngle >= self.targetAngle then
    self:unregScheduler()
    self.angle = self.targetAngle % 360
    self.view:PlayZPEffect(self.curTarget)
    self:ShowResultTips(self.curTarget)
  else
    self.angle = nextAngle
  end
  self.view.widgets.zp:setRotation(self.angle)
  if self.count <= 10 then
    self.speed = 10
  elseif self.count <= 50 then
    self.speed = 28
  elseif self.count <= 70 then
    self.speed = 22
  elseif self.count <= 85 then
    self.speed = 16
  elseif self.count <= 100 then
    self.speed = 10
  elseif self.count <= 110 then
    self.speed = 8
  else
    self.speed = 6
  end
end

function main_magicForgeActivityCtrl:Reset()
  self.super:Reset()
end

function main_magicForgeActivityCtrl:Remove()
  self.super:Reset()
  self.view:CloseUI()
  UnsubscribeGameEvent(nil, GameEventType.MiniCoinChange, self.eventHandlers[GameEventType.MiniCoinChange])
  UnsubscribeGameEvent(nil, GameEventType.PayResult, self.eventHandlers[GameEventType.PayResult])
  UnsubscribeGameEvent(nil, GameEventType.PokedexChange, self.eventHandlers[GameEventType.PokedexChange])
  self:unregScheduler()
end

function main_magicForgeActivityCtrl:unregScheduler()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if self.schedulerKey1 then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey1)
    self.schedulerKey1 = nil
  end
  if self.schedulerEnter then
    GetInst("MiniUIScheduler"):unreg(self.schedulerEnter)
    self.schedulerEnter = nil
  end
  if self.schedulerEnd then
    GetInst("MiniUIScheduler"):unreg(self.schedulerEnd)
    self.schedulerEnd = nil
  end
end

function main_magicForgeActivityCtrl:FGUIHandleEvent(eventName)
  local node = GetInst("MiniUIManager"):GetUI("main_magicForgeActivityAutoGen")
  if not node or not node.ctrl then
    return
  end
  node.ctrl:RefreshCoin()
  if eventName == "GIE_PAY_RESULT" and GetInst("MiniUIManager"):GetCtrl("main_magicPopup") then
    GetInst("MiniUIManager"):GetCtrl("main_magicPopup"):Btn_close_starClick()
  end
end

function main_magicForgeActivityCtrl:RefreshCoin()
  self.view:RefreshCoin()
end

function main_magicForgeActivityCtrl:Btn_closeClick()
  if self.running then
    return
  end
  GetInst("MiniUIManager"):CloseUI("main_magicForgeActivityAutoGen", true)
end

function main_magicForgeActivityCtrl:Btn_kqdzClick()
  if self.running then
    return
  end
  standReportEvent("93", "MAIN_PAGE", "Draw", "click", {
    act_id = 51,
    standby1 = self.level,
    standby2 = 1,
    standby3 = 2
  })
  local price = GetInst("MagicForgeActInterface"):GetForgePriceByLevel(self.level)
  if price > GetInst("MagicForgeActInterface"):GetLotteryCoin() then
    local param = {}
    param.lottery = price - GetInst("MagicForgeActInterface"):GetLotteryCoin()
    param.type = 8
    GetInst("MagicForgeActInterface"):OpenPopupView(param)
    return
  end
  if GetInst("MagicForgeActInterface"):IsAllItemOwned() then
    local param = {}
    param.type = 1
    
    function param.callback()
      self:PlayLotteryAnim()
    end
    
    GetInst("MagicForgeActInterface"):OpenPopupView(param)
    return
  end
  GetInst("MagicForgeActService"):ReqInitForge(function(ret)
    if ret and ret.ret == 0 and ret.msg then
      GetInst("MagicForgeActInterface"):OrganizeActivityData(ret.msg)
      local state, curLevel = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
      standReportEvent("93", "MAIN_PAGE", "success", "click", {
        act_id = 51,
        standby1 = curLevel,
        standby2 = 1,
        standby3 = 2,
        standby4 = tostring(curLevel - self.lastLevel)
      })
      self:PlayLotteryAnim()
    elseif t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end)
end

function main_magicForgeActivityCtrl:Btn_lqjlClick(auto)
  if not auto and self.running then
    return
  end
  local param = {}
  
  function param.callback()
    self.state, self.level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
    self.lastLevel = self.level
    self.view:SetForgeData(self.state, self.level)
    self:RefreshCoin()
  end
  
  self.state, self.level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  local items = GetInst("MagicForgeActInterface"):GetRewardByLevel(self.level)
  if self.state == 1 and self.level < 6 then
    param.type = 3
    GetInst("MagicForgeActInterface"):OpenPopupView(param)
  elseif 1 < #items then
    if GetInst("MagicForgeActInterface"):IsItemOwnedById(items[1].id) then
      items = {
        [1] = GetInst("MagicForgeActInterface"):GetRewardByLevel(self.level)[2]
      }
      self:ReqForgeGetReward(2, items)
    else
      param.type = 6
      GetInst("MagicForgeActInterface"):OpenPopupView(param)
    end
  else
    self:ReqForgeGetReward(1, items)
  end
end

function main_magicForgeActivityCtrl:ReqForgeGetReward(index, items)
  ShowNoTransparentLoadLoop()
  GetInst("MagicForgeActService"):ReqForgeGetReward(index, function(ret)
    HideNoTransparentLoadLoop()
    if ret and ret.ret == 0 and ret.msg then
      standReportEvent("93", "MAIN_PAGE", "RecieveReward", "click", {
        act_id = 51,
        extra_id = items[1].id,
        extra_id_type = "item",
        standby1 = self.level,
        standby2 = 1
      })
      GetInst("MagicForgeActInterface"):OrganizeActivityData(ret.msg)
      GetInst("MiniUIManager"):OpenUI("main_magicReward", "miniui/miniworld/act_51_magic", "main_magicRewardAutoGen", {items = items})
      self.state, self.level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
      self.lastLevel = self.level
      self.view:SetForgeData(self.state, self.level)
      self:RefreshCoin()
    elseif t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end)
end

function main_magicForgeActivityCtrl:Btn_dz_ptClick()
  if self.running then
    return
  end
  local param = {}
  param.type = 2
  
  function param.callback()
    self:PlayLotteryAnim()
  end
  
  standReportEvent("93", "MAIN_PAGE", "Draw", "click", {
    act_id = 51,
    standby1 = self.level,
    standby2 = 2,
    standby3 = 1
  })
  GetInst("MagicForgeActInterface"):OpenPopupView(param)
end

function main_magicForgeActivityCtrl:Btn_dz_xjClick()
  if self.running then
    return
  end
  standReportEvent("93", "MAIN_PAGE", "Draw", "click", {
    act_id = 51,
    standby1 = self.level,
    standby2 = 2,
    standby3 = 2
  })
  local price = GetInst("MagicForgeActInterface"):GetForgePriceByLevel(self.level)
  if price > GetInst("MagicForgeActInterface"):GetLotteryCoin() then
    local param = {}
    param.lottery = price - GetInst("MagicForgeActInterface"):GetLotteryCoin()
    param.type = 8
    GetInst("MagicForgeActInterface"):OpenPopupView(param)
    return
  end
  GetInst("MagicForgeActService"):ReqRandForge(false, function(ret)
    if ret and ret.ret == 0 and ret.msg then
      GetInst("MagicForgeActInterface"):SetCurForgeType(false)
      GetInst("MagicForgeActInterface"):OrganizeActivityData(ret.msg)
      local state, curLevel = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
      standReportEvent("93", "MAIN_PAGE", "success", "click", {
        act_id = 51,
        standby1 = curLevel,
        standby2 = 2,
        standby3 = 2,
        standby4 = tostring(curLevel - self.lastLevel)
      })
      self:PlayLotteryAnim()
    elseif t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end)
end

function main_magicForgeActivityCtrl:Btn_dhClick()
  standReportEvent("93", "MAIN_PAGE", "MallEntrance", "click", {act_id = 51})
  if self.running then
    return
  end
  local param = {
    type = 0,
    callback = function()
      local level = GetInst("MagicForgeActInterface"):GetCurModelLevel()
      self.view:SetShowRewardByLevel(0, level)
    end
  }
  GetInst("MagicForgeActInterface"):OpenExchangeView(param)
end

function main_magicForgeActivityCtrl:Btn_helpClick()
  standReportEvent("93", "MAIN_PAGE", "Rule", "click", {act_id = 51})
  local param = {}
  param.type = 4
  GetInst("MagicForgeActInterface"):OpenPopupView(param)
end

function main_magicForgeActivityCtrl:Btn_jlylClick()
  standReportEvent("93", "MAIN_PAGE", "RewardEntrance", "click", {act_id = 51})
  if self.running then
    return
  end
  local param = {
    type = 1,
    callback = function()
      local level = GetInst("MagicForgeActInterface"):GetCurModelLevel()
      self.view:SetShowRewardByLevel(0, level)
    end
  }
  GetInst("MagicForgeActInterface"):OpenExchangeView(param)
end

function main_magicForgeActivityCtrl:Btn_hdglClick()
  standReportEvent("93", "MAIN_PAGE", "StrategyButton", "click", {act_id = 51})
  if self.running then
    return
  end
  local param = {}
  param.type = 5
  GetInst("MagicForgeActInterface"):OpenPopupView(param)
end

function main_magicForgeActivityCtrl:Btn_tab6Click()
  self.view:SetShowRewardByLevel(self.state, 6)
  standReportEvent("93", "MAIN_PAGE", "RewardSwitch", "click", {act_id = 51, standby1 = 6})
end

function main_magicForgeActivityCtrl:Btn_tab5Click()
  self.view:SetShowRewardByLevel(self.state, 5)
  standReportEvent("93", "MAIN_PAGE", "RewardSwitch", "click", {act_id = 51, standby1 = 5})
end

function main_magicForgeActivityCtrl:Btn_tab4Click()
  self.view:SetShowRewardByLevel(self.state, 4)
  standReportEvent("93", "MAIN_PAGE", "RewardSwitch", "click", {act_id = 51, standby1 = 4})
end

function main_magicForgeActivityCtrl:Btn_tab3Click()
  self.view:SetShowRewardByLevel(self.state, 3)
  standReportEvent("93", "MAIN_PAGE", "RewardSwitch", "click", {act_id = 51, standby1 = 3})
end

function main_magicForgeActivityCtrl:Btn_tab2Click()
  self.view:SetShowRewardByLevel(self.state, 2)
  standReportEvent("93", "MAIN_PAGE", "RewardSwitch", "click", {act_id = 51, standby1 = 2})
end

function main_magicForgeActivityCtrl:Btn_tab1Click()
  self.view:SetShowRewardByLevel(self.state, 1)
  standReportEvent("93", "MAIN_PAGE", "RewardSwitch", "click", {act_id = 51, standby1 = 1})
end

function main_magicForgeActivityCtrl:Btn_tab0Click()
  self.view:SetShowRewardByLevel(self.state, 0)
  standReportEvent("93", "MAIN_PAGE", "RewardSwitch", "click", {act_id = 51, standby1 = 0})
end

function main_magicForgeActivityCtrl:Btn_shopClick()
  GetInst("MagicForgeActInterface"):OpenPopupView({type = 8})
end
