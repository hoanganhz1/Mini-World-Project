local ParentsGuardTipsCtrl = Class("ParentsGuardTipsCtrl", ClassList.UIBaseCtrl)

function ParentsGuardTipsCtrl:Create(param)
  return ClassList.ParentsGuardTipsCtrl.new(param)
end

function ParentsGuardTipsCtrl:Init(param)
  self.define.frameHight = 75
end

function ParentsGuardTipsCtrl:Start()
end

function ParentsGuardTipsCtrl:Refresh()
  local param = self.model:GetIncomingParam() or {}
  self.isShowCloseBtn = param.isShowCloseBtn or false
  self.msgTextFormat = param.msgTextFormat or ""
  self.timeNum = param.timeNum or 10
  self.tickNum = self.timeNum
  self.isTick = param.isTick or false
  local tips = string.format(self.msgTextFormat, self.tickNum)
  self.view:UpdateUI(tips, self.isShowCloseBtn)
  if self.isTick then
    self:beginTick()
  end
end

function ParentsGuardTipsCtrl:Reset()
end

function ParentsGuardTipsCtrl:beginTick()
  local function tick_func()
    self.tickNum = self.tickNum - 1
    
    local tips = string.format(self.msgTextFormat, self.tickNum)
    if self.tickNum < 30 then
      tips = string.format(self.msgTextFormat, "#cfa7a0f" .. self.tickNum .. "#n")
    end
    self.view:tick(tips)
  end
  
  local function finish_func()
    if self.tickHandle then
      threadpool:kick(self.tickHandle)
      self.tickHandle = nil
    end
    GetInst("UIManager"):Close(self.define.uiName)
    g_returnToLoginFrame()
  end
  
  self.tickHandle = threadpool:timer(self.timeNum, 1, tick_func, finish_func)
end

function ParentsGuardTipsCtrl:CloseBtnClicked()
  if not self.isShowCloseBtn then
    return
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function OpenParentsGuardTips(msgTextFormat, timeNum, isShowCloseBtn, isTick)
  GetInst("UIManager"):Open("ParentsGuardTips", {
    msgTextFormat = msgTextFormat,
    timeNum = timeNum,
    isShowCloseBtn = isShowCloseBtn,
    isTick = isTick
  })
end
