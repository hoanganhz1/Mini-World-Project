local cmdJumpShop = ClassEx("cmdJumpShop", ClassList.cmdBase)

function cmdJumpShop:onInit()
  self.waitTime = 0
  self.schedulerKey = nil
end

function cmdJumpShop:onEnter()
  GetInst("jumpMgr"):skipAnyGuide()
  if GetInst("ShopConfig"):GetCfgByKey("giftConfig") then
    self:_doLogic()
  else
    local cdTime = 0.5
    local repeatCount = 9999999999999
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self.waitTime = self.waitTime + cdTime
      self:_doLogic()
    end, cdTime, repeatCount, nil, false)
  end
end

function cmdJumpShop:onExit()
  self:_stopSchedule()
end

function cmdJumpShop:_doLogic()
  if self.waitTime >= GameEnum.DeeplinkCfg.maxWaitTime then
    self:_stopSchedule()
    self:endSelf()
    ShowGameTips(GetS(3752), 3)
    return
  end
  if GetInst("ShopConfig"):GetCfgByKey("giftConfig") then
    self.mParam.callBack(self.mParam.param)
    self:_stopSchedule()
    self:endSelf()
  end
end

function cmdJumpShop:_stopSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end
