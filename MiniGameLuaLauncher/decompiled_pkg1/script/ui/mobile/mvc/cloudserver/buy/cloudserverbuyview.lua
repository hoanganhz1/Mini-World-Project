local CloudServerBuyView = Class("CloudServerBuyView", ClassList.UIBaseView)

function CloudServerBuyView:Create(param)
  return ClassList.CloudServerBuyView.new(param)
end

function CloudServerBuyView:Init()
  self.minicoin = getglobal("CloudServerBuyInfoGold")
  self.sumprice = getglobal("CloudServerBuyInfoSumPrice")
  self.agreecontract = getglobal("CloudServerBuyInfoAgreeContract")
  self.autofee = getglobal("CloudServerBuyInfoDateFee")
  self.feetip = getglobal("CloudServerBuyInfoFeeTip")
  self.contractagree = getglobal("CloudServerBuyContractAgree")
  self.contracttip = getglobal("CloudServerBuyContractTip")
  self.contractagree:SetText(GetS(9217), 1, 194, 16)
  local width = self.contractagree:GetTextExtentWidth(GetS(9217))
  self.contractagree:SetWidth(width)
  self.contracttip:SetText(GetS(9521), 83, 95, 97)
  local width = self.contracttip:GetTextExtentWidth(GetS(9521))
  self.contracttip:SetWidth(width)
end

function CloudServerBuyView:UpdateHaveGold_UI(minicoin)
  local coinfont = self:GetChild("Number", self.minicoin)
  coinfont:SetText(minicoin)
end

function CloudServerBuyView:UpdateBuyInfo_UI()
  for i = 1, 4 do
    local LevelConfig = self.define.t_LevelConfig[i]
    local buttonui = "CloudServerBuyInfoLevel" .. i
    local icon = getglobal(buttonui .. "Icon")
    local name = getglobal(buttonui .. "Name")
    local desc = getglobal(buttonui .. "Desc")
    icon:SetTexUV(LevelConfig.texture)
    name:SetText(GetS(LevelConfig.name))
    desc:SetText(GetS(LevelConfig.desc))
  end
  for i = 1, 4 do
    local timeConfig = self.define.t_TimeConfig[i]
    local timeui = "CloudServerBuyInfoDateTime" .. i
    local timefont = getglobal(timeui .. "Font")
    timefont:SetText(GetS(9526, timeConfig))
  end
end

function CloudServerBuyView:UpdateBuyCost_UI(number)
  local pricefont = self:GetChild("Price", self.sumprice)
  pricefont:SetText(number)
  local priceicon = self:GetChild("Icon2", self.sumprice)
  print("loudServerBuyView:UpdateBuyCost_UI", pricefont:GetTextExtentWidth(tostring(number)))
  priceicon:SetPoint("left", "CloudServerBuyInfoSumPricePrefix", "right", pricefont:GetTextExtentWidth(tostring(number)) + 15, -3)
end

function CloudServerBuyView:UpdataAllTick_UI(agree, autofee)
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

function CloudServerBuyView:ShowAutoFeeTips(isshow)
  self.feetip:Hide()
end

function CloudServerBuyView:LevelAndDaysBtn_UI(buylevel, buydays, minicoin)
  for i = 1, 4 do
    local levelui = "CloudServerBuyInfoLevel" .. i
    local check = getglobal(levelui .. "Check")
    if buylevel == i then
      check:Show()
    else
      check:Hide()
    end
  end
  for i = 1, 4 do
    local dayui = "CloudServerBuyInfoDateTime" .. i
    local check = getglobal(dayui .. "Checked")
    local normal = getglobal(dayui .. "Normal")
    if buydays == i then
      normal:Hide()
      check:Show()
    else
      normal:Show()
      check:Hide()
    end
  end
  self:UpdateBuyCost_UI(minicoin)
end
