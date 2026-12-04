local NewBattlePassAdvertModel = Class("NewBattlePassAdvertModel")

local function _LogBPAdvert(...)
  print("Model-", ...)
end

function NewBattlePassAdvertModel:init(_params)
  self.data = {
    maxPlayCnt = 0,
    addExpPerPlay = 0,
    advertPos = 0,
    curPlayerCount = 0,
    isCanPlay = false,
    isInit = false
  }
  if _params and _params.config then
    local _config = _params.config
    self.data.maxPlayCnt = _config.maxPlayCnt
    self.data.addExpPerPlay = _config.addExpPerPlay
    self.data.advertPos = _config.advertPos
  end
end

function NewBattlePassAdvertModel:setCanPlay(isCanPlay)
  self.data.isCanPlay = isCanPlay
end

function NewBattlePassAdvertModel:refreshAdvertData(data)
  self.data.isCanPlay = data.isCanPlay
end

function NewBattlePassAdvertModel:getExp()
  return self.data.addExpPerPlay
end

function NewBattlePassAdvertModel:isCanPlay()
  return self.data.isCanPlay
end

function NewBattlePassAdvertModel:getAdvertPos()
  return self.data.advertPos
end

function NewBattlePassAdvertModel:isPlayMaxCount()
  return self.data.curPlayerCount >= self.data.maxPlayCnt
end

function NewBattlePassAdvertModel:getCurPlayCnt()
  return self.data.curPlayerCount
end

function NewBattlePassAdvertModel:setCurPlayCnt(cnt)
  self.data.isInit = true
  self.data.curPlayerCount = cnt
end

function NewBattlePassAdvertModel:getRemainPlayCnt(cnt)
  if self.data.isInit then
    return self.data.maxPlayCnt - self.data.curPlayerCount
  else
    return 0
  end
end

function NewBattlePassAdvertModel:clearRemainPlayCnt()
  self:setCurPlayCnt(self.data.maxPlayCnt)
end

function NewBattlePassAdvertModel:getMaxPlayCnt()
  return self.data.maxPlayCnt
end
