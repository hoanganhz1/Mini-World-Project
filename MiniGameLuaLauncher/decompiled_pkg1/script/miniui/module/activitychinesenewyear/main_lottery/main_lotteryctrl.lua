local main_lotteryCtrl = Class("main_lotteryCtrl", ClassList.UIBaseCtrl)

function main_lotteryCtrl:Create(param)
  return ClassList.main_lotteryCtrl.new(param)
end

function main_lotteryCtrl:Init(param)
  self.super:Init(param)
end

function main_lotteryCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:initView()
  self.isAniming = true
  self.isReqing = false
end

function main_lotteryCtrl:initView()
  for i = 0, 7 do
    local playIcon = self.view.widgets["n" .. i]:getChild("n15")
    playIcon:setVisible(false)
    playIcon:setPlaying(false)
  end
  for i = 0, 7 do
    self.view.widgets["n" .. i]:setTouchable(false)
  end
end

function main_lotteryCtrl:Refresh()
  self.super:Refresh()
  self:RefreshView()
  self:showCard(true)
  local tran1 = self.view.root:getTransition("t1")
  GetInst("MiniUIComponents"):run(tran1, "Transition.play", function()
    local delay = 1.5
    local repeatNum = 1
    GetInst("MiniUIScheduler"):regGloabel(function()
      self:showCard(false)
      local tran2 = self.view.root:getTransition("t0")
      GetInst("MiniUIComponents"):run(tran2, "Transition.play", function()
        self.isAniming = false
        for i = 0, 7 do
          self.view.widgets["n" .. i]:setTouchable(true)
        end
      end)
    end, delay, 0, nil, false)
  end)
end

function main_lotteryCtrl:showCard(r)
  for i = 0, 7 do
    if r then
      self.view.widgets["n" .. i]:getController("button"):setSelectedIndex(1)
    else
      self.view.widgets["n" .. i]:getController("button"):setSelectedIndex(0)
    end
  end
end

function main_lotteryCtrl:RefreshView()
  local awardCfgs = GetInst("ActivityMoneyGodManager"):getAwardPool()
  for i = 0, 7 do
    if awardCfgs[i + 1] then
      local icon = self.view.widgets["n" .. i]:getChild("n10")
      local itemDef
      if awardCfgs[i + 1].money then
        itemDef = DefMgr:getItemDef(10002)
        self.view.widgets["n" .. i]:getChild("n9"):setText(itemDef.Name .. "x" .. awardCfgs[i + 1].money)
        icon:setTexture(MiniuiGetItemIconTexture(10002))
        icon:setScale(0.7, 0.7)
      else
        itemDef = DefMgr:getItemDef(12934)
        self.view.widgets["n" .. i]:getChild("n9"):setText(itemDef.Name .. "x" .. awardCfgs[i + 1].envelope)
        icon:setTexture(MiniuiGetItemIconTexture(12934))
        icon:setScale(1, 1)
      end
    end
  end
end

function main_lotteryCtrl:RefreshAwardItemView(index, msg)
  if msg and msg.awards then
    local type = msg.awards[1].type
    local count = 0
    for i, award in pairs(msg.awards) do
      count = award.count + count
    end
    local icon = self.view.widgets["n" .. index]:getChild("n10")
    local itemDef
    if type == 1 then
      itemDef = DefMgr:getItemDef(10002)
      icon:setTexture(MiniuiGetItemIconTexture(10002))
    else
      itemDef = DefMgr:getItemDef(12934)
      icon:setTexture(MiniuiGetItemIconTexture(12934))
    end
    self.view.widgets["n" .. index]:getChild("n9"):setText(itemDef.Name .. "x" .. count)
    self.view.widgets["n" .. index]:getController("button"):setSelectedIndex(1)
    local playIcon = self.view.widgets["n" .. index]:getChild("n15")
    playIcon:setVisible(true)
    playIcon:setPlaying(true)
    GetInst("MiniUIScheduler"):regGloabel(function()
      playIcon:setVisible(false)
      playIcon:setPlaying(false)
    end, 1, 0, nil, false)
    GetInst("MiniUIScheduler"):regGloabel(function()
      self.isReqing = false
      GetInst("MiniUIManager"):CloseUI("main_lotteryAutoGen")
    end, 3, 0, nil, false)
    self.view.widgets["n" .. index]:setVisible(true)
  else
    self.isReqing = false
    GetInst("MiniUIManager"):CloseUI("main_lotteryAutoGen")
  end
end

function main_lotteryCtrl:Reset()
  self.super:Reset()
end

function main_lotteryCtrl:FGUIHandleEvent(eventName)
end

function main_lotteryCtrl:awardItemClick(index)
  if self.isAniming then
    return
  end
  if self.isReqing then
    return
  end
  self.isReqing = true
  self.view.widgets["n" .. index]:setVisible(false)
  for i = 0, 7 do
    self.view.widgets["n" .. i]:setTouchable(false)
  end
  GetInst("ActivityMoneyGodService"):ReqCarveUpAward(nil, function(msg)
    if msg then
      self:RefreshAwardItemView(index, msg)
    else
      self.isReqing = false
      GetInst("MiniUIManager"):CloseUI("main_lotteryAutoGen")
    end
  end)
end

function main_lotteryCtrl:N0Click(obj, context)
  self:awardItemClick(0)
end

function main_lotteryCtrl:N1Click(obj, context)
  self:awardItemClick(1)
end

function main_lotteryCtrl:N2Click(obj, context)
  self:awardItemClick(2)
end

function main_lotteryCtrl:N3Click(obj, context)
  self:awardItemClick(3)
end

function main_lotteryCtrl:N4Click(obj, context)
  self:awardItemClick(4)
end

function main_lotteryCtrl:N5Click(obj, context)
  self:awardItemClick(5)
end

function main_lotteryCtrl:N6Click(obj, context)
  self:awardItemClick(6)
end

function main_lotteryCtrl:N7Click(obj, context)
  self:awardItemClick(7)
end
