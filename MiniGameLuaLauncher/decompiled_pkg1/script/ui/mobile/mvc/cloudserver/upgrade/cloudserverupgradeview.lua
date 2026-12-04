local CloudServerUpgradeView = Class("CloudServerUpgradeView", ClassList.UIBaseView)

function CloudServerUpgradeView:Create(param)
  return ClassList.CloudServerUpgradeView.new(param)
end

function CloudServerUpgradeView:Init()
  self.minicoin = getglobal("CloudServerUpgradeInfoGold")
  self.agreecontract = getglobal("CloudServerUpgradeInfoAgreeContract")
  self.autofee = getglobal("CloudServerUpgradeInfoDateFee")
  self.feetip = getglobal("CloudServerUpgradeInfoFeeTip")
  self.sumprice = getglobal("CloudServerUpgradeInfoSumPrice")
  self.desc = getglobal("CloudServerUpgradeInfoDesc")
  self.contractagree = getglobal("CloudServerUpgradeContractAgree")
  self.contracttip = getglobal("CloudServerUpgradeContractTip")
  self.contractagree:SetText(GetS(9217), 1, 194, 16)
  local width = self.contractagree:GetTextExtentWidth(GetS(9217))
  self.contractagree:SetWidth(width)
  self.contracttip:SetText(GetS(9521), 83, 95, 97)
  local width = self.contracttip:GetTextExtentWidth(GetS(9521))
  self.contracttip:SetWidth(width)
end

function CloudServerUpgradeView:UpdateHaveGold_UI(minicoin)
  local coinfont = self:GetChild("Number", self.minicoin)
  coinfont:SetText(minicoin)
end

function CloudServerUpgradeView:UpdateUpgradeInfo_UI()
  for i = 1, 4 do
    local LevelConfig = self.define.t_LevelConfig[i]
    local buttonui = "CloudServerUpgradeInfoLevel" .. i
    local icon = getglobal(buttonui .. "Icon")
    local name = getglobal(buttonui .. "Name")
    local desc = getglobal(buttonui .. "Desc")
    icon:SetTexUV(LevelConfig.texture)
    name:SetText(GetS(LevelConfig.name))
    desc:SetText(GetS(LevelConfig.desc))
  end
  for i = 1, 5 do
    local timeConfig = self.define.t_TimeConfig[i]
    local timeui = "CloudServerUpgradeInfoDateTime" .. i
    local timefont = getglobal(timeui .. "Font")
    if i == 1 then
      timefont:SetText(GetS(timeConfig))
    else
      timefont:SetText(GetS(9526, timeConfig))
    end
  end
end

function CloudServerUpgradeView:UpdataAllTick_UI(agree, autofee)
  print("CloudServerBuyView:UpdataAllTick_UI", agree, autofee)
  local agreeTick = self:GetChild("Tick", self.agreecontract)
  if agree then
    agreeTick:Show()
  else
    agreeTick:Hide()
  end
  local autofeeTick = self:GetChild("Tick", self.autofee)
  if autofee then
    autofeeTick:Show()
  else
    autofeeTick:Hide()
  end
end

function CloudServerUpgradeView:ShowAutoFeeTips(isshow)
  self.feetip:Hide()
end

function CloudServerUpgradeView:InitLevelAndDaysBtn_UI(upgradelevel, incomingdata)
  local lefttime = incomingdata.expiretime - getServerTime()
  for i = 1, 4 do
    local levelui = "CloudServerUpgradeInfoLevel" .. i
    local check = getglobal(levelui .. "Check")
    local check1 = getglobal(levelui .. "Check1")
    local bkg = getglobal(levelui .. "Bkg")
    if i < upgradelevel and 0 < lefttime then
      bkg:SetGray(true)
    else
      bkg:SetGray(false)
    end
    if i == upgradelevel then
      check:Show()
      check1:Show()
    else
      check:Hide()
      check1:Hide()
    end
  end
  local dayui = "CloudServerUpgradeInfoDateTime" .. 1
  local check = getglobal(dayui .. "Checked")
  local normal = getglobal(dayui .. "Normal")
  check:Show()
  normal:Hide()
end

function CloudServerUpgradeView:LevelAndDaysBtn_UI(upgradelevel, upgradedays, incomingdata)
  local lefttime = incomingdata.expiretime - getServerTime()
  for i = 1, 4 do
    local levelui = "CloudServerUpgradeInfoLevel" .. i
    local check = getglobal(levelui .. "Check")
    local icon = getglobal(levelui .. "Icon")
    if upgradelevel == i then
      check:Show()
    else
      check:Hide()
    end
    if i < upgradelevel and 0 < lefttime then
      icon:SetGray(true)
    else
      icon:SetGray(false)
    end
  end
  local dayui = "CloudServerUpgradeInfoDateTime" .. 1
  local check = getglobal(dayui .. "Checked")
  local normal = getglobal(dayui .. "Normal")
  if lefttime <= 0 then
    check:SetTexUV("btn_mini_gray_p")
    normal:SetTexUV("btn_mini_gray_p")
    if upgradedays == 1 then
      return
    end
  else
    check:SetTexUV("btn_mini_gray")
    normal:SetTexUV("btn_mini_gray_n")
  end
  for i = 1, 5 do
    local dayui = "CloudServerUpgradeInfoDateTime" .. i
    local check = getglobal(dayui .. "Checked")
    local normal = getglobal(dayui .. "Normal")
    if upgradedays == i then
      normal:Hide()
      check:Show()
    else
      normal:Show()
      check:Hide()
    end
  end
  self:UpdateUpgradeCost_UI(upgradelevel, upgradedays, incomingdata)
end

function CloudServerUpgradeView:UpdateUpgradeCost_UI(upgradelevel, upgradedays, incomingdata)
  print("UpdateUpgradeCost_UI", upgradelevel, upgradedays, incomingdata)
  local index = incomingdata.roomtype .. "-" .. upgradelevel
  local lefttime = incomingdata.expiretime - getServerTime()
  local days = math.ceil(lefttime / 86400)
  days = 0 < days and days or 0
  local upTime = self:GetChild("UpTime", self.desc)
  local upTimePrice = self:GetChild("UpTimePrice", self.desc)
  local daysfuture = 1 < upgradedays and self.define.t_TimeConfig[upgradedays] or 0
  local string1 = 1 < upgradedays and GetS(9526, daysfuture) or GetS(9532)
  upTime:SetText(GetS(9534, string1, daysfuture + days))
  local timeprice = 0
  if t_UpgradeCloudServerCache.upgradeday[upgradelevel] and t_UpgradeCloudServerCache.upgradeday[upgradelevel][upgradedays] then
    timeprice = t_UpgradeCloudServerCache.upgradeday[upgradelevel][upgradedays]
  end
  upTimePrice:SetText(GetS(9535, GetS(74), tostring(timeprice)))
  local upLevel = self:GetChild("UpLevel", self.desc)
  local upLevelPrice = self:GetChild("UpLevelPrice", self.desc)
  local string2 = GetS(self.define.t_LevelConfig[upgradelevel].name)
  upLevel:SetText(GetS(9533, string2, days))
  local levelprice = 0
  if t_UpgradeCloudServerCache.upgradelevel[incomingdata.roomid] then
    if t_UpgradeCloudServerCache.upgradelevel[incomingdata.roomid][index] == nil then
      levelprice = 0
    else
      levelprice = t_UpgradeCloudServerCache.upgradelevel[incomingdata.roomid][index]
    end
  end
  upLevelPrice:SetText(GetS(9535, GetS(74), tostring(levelprice)))
  local sumPrice = timeprice + levelprice
  local pricefont = self:GetChild("Price", self.sumprice)
  pricefont:SetText(sumPrice)
  local priceicon = self:GetChild("Icon2", self.sumprice)
  priceicon:SetPoint("left", "CloudServerUpgradeInfoSumPricePrefix", "right", pricefont:GetTextExtentWidth(tostring(sumPrice)) + 15, 0)
end

function CloudServerUpgradeView:ShowFeeTips()
  local feeTip = getglobal("CloudServerUpgradeInfoFeeTip")
  feeTip:Show()
end

function CloudServerUpgradeView:HideFeeTips()
  local feeTip = getglobal("CloudServerUpgradeInfoFeeTip")
  feeTip:Hide()
end
