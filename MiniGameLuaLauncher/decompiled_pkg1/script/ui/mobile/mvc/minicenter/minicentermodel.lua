local MiniCenterModel = Class("MiniCenterModel", ClassList.UIBaseModel)

function MiniCenterModel:Create(param)
  return ClassList.MiniCenterModel.new(param)
end

function MiniCenterModel:Init()
  self.data.playerModelRotateParam = {
    isDrag = false,
    isRotate = false,
    x = 0,
    y = 0,
    posX = 0,
    posY = 0,
    isVertical = false,
    firstClick = true,
    initModelViewAngle = nil
  }
  self.data.ativityBtnsReddot = {
    timer = nil,
    numData = nil,
    isHideData = {},
    configNumData = nil
  }
end

function MiniCenterModel:SetActorRotateParamByKey(key, value)
  self.data.playerModelRotateParam[key] = value
end

function MiniCenterModel:GetActorRotateParamByKey(key)
  return self.data.playerModelRotateParam[key]
end

function MiniCenterModel:GetActorRotateParam()
  return self.data.playerModelRotateParam
end

function MiniCenterModel:GetMiniCurrency()
  local currencyData = {
    miniBean = 0,
    miniCoin = 0,
    miniPoint = 0
  }
  if IsStandAloneMode("") then
    return currencyData
  end
  if AccountManager.getAccountData then
    local accData = AccountManager:getAccountData()
    if accData then
      local miniBean = accData:getMiniBean()
      local miniCoin = accData:getMiniCoin()
      local miniPoint = accData:getADPoint()
      if miniBean and 0 < miniBean then
        currencyData.miniBean = miniBean
      end
      if miniCoin and 0 < miniCoin then
        currencyData.miniCoin = miniCoin
      end
      if miniPoint and 0 < miniPoint then
        currencyData.miniPoint = miniPoint
      end
    end
  end
  return currencyData
end

function MiniCenterModel:SetReddotData(data)
  self.data.ativityBtnsReddot.configNumData = data
  local uin = AccountManager:getUin()
  if self.data.ativityBtnsReddot.timer == nil then
    local key = "MiniCenterReddotTimer" .. uin
    local ativityBtnsReddotTimer = getkv(key)
    if ativityBtnsReddotTimer then
      self.data.ativityBtnsReddot.timer = ativityBtnsReddotTimer
    else
      self.data.ativityBtnsReddot.timer = os.time()
      setkv(key, self.data.ativityBtnsReddot.timer)
    end
  end
  if self.data.ativityBtnsReddot.numData == nil then
    local key = "MiniCenterReddotData" .. uin
    local ativityBtnsReddotData = getkv(key)
    if ativityBtnsReddotData then
      self.data.ativityBtnsReddot.numData = ativityBtnsReddotData
    else
      self.data.ativityBtnsReddot.numData = {}
      setkv(key, self.data.ativityBtnsReddot.numData)
    end
  end
end

function MiniCenterModel:SetReddotNum(btnTag)
  self.data.ativityBtnsReddot.isHideData[btnTag] = true
  if not self.data.ativityBtnsReddot.configNumData then
    return
  end
  if self.data.ativityBtnsReddot.configNumData[btnTag] and self.data.ativityBtnsReddot.configNumData[btnTag] > 0 and self.data.ativityBtnsReddot.numData then
    if self.data.ativityBtnsReddot.numData[btnTag] then
      self.data.ativityBtnsReddot.numData[btnTag] = self.data.ativityBtnsReddot.numData[btnTag] + 1
    else
      self.data.ativityBtnsReddot.numData[btnTag] = 1
    end
    local key = "MiniCenterReddotData" .. AccountManager:getUin()
    setkv(key, self.data.ativityBtnsReddot.numData)
  end
end

function MiniCenterModel:GetIsShowRedDot()
  local redDot = {
    false,
    false,
    false,
    false,
    false,
    false,
    false
  }
  for i = 1, 7 do
    redDot[i] = self:IsShowReddot(i)
  end
  return redDot
end

function MiniCenterModel:IsShowReddot(btnTag)
  if not self.data.ativityBtnsReddot.configNumData then
    return false
  end
  if self.data.ativityBtnsReddot.isHideData[btnTag] then
    return false
  end
  local time = os.time()
  local day_s = 86400
  local day_x = time - self.data.ativityBtnsReddot.timer
  if 86400 < day_x then
    self.data.ativityBtnsReddot.numData = {}
  end
  if self.data.ativityBtnsReddot.numData[btnTag] == nil then
    if self.data.ativityBtnsReddot.configNumData[btnTag] and self.data.ativityBtnsReddot.configNumData[btnTag] > 0 then
      return true
    else
      return false
    end
  elseif self.data.ativityBtnsReddot.configNumData[btnTag] and self.data.ativityBtnsReddot.configNumData[btnTag] > self.data.ativityBtnsReddot.numData[btnTag] then
    return true
  else
    return false
  end
end
