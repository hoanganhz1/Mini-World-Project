local LuckSquareReviveView = Class("LuckSquareReviveView", ClassList.UIBaseView)

function LuckSquareReviveView:Create(param)
  return ClassList.LuckSquareReviveView.new(param)
end

function LuckSquareReviveView:Init()
  self.rewardList = getglobal("LuckSquareReviveRewardList")
end

function LuckSquareReviveView:getRewardList()
  return self.rewardList
end

function LuckSquareReviveView:UpdateView(data, isAdCanShow)
  local title = getglobal("LuckSquareReviveTitle")
  title:SetText(GetS(70666))
  local title2 = getglobal("LuckSquareReviveTitle2")
  title2:SetText(GetS(70725))
  if data.minibean_resurrection_times > 0 or 0 < data.ad_resurrection_times then
    getglobal("LuckSquareReviveLayer1"):Show()
  end
  if data.minibean_resurrection_times > 0 then
    getglobal("LuckSquareReviveLayer1CostReviveBtn"):Show()
    local restNum = getglobal("LuckSquareReviveLayer1CostReviveBtnRestNum")
    restNum:SetText(data.minibean_resurrection_times)
  else
    getglobal("LuckSquareReviveLayer1CostReviveBtn"):Hide()
  end
  if 0 < data.ad_resurrection_times and isAdCanShow and not GetClientInfo():isPC() then
    getglobal("LuckSquareReviveLayer1WatchAdReviveBtn"):Show()
    local adrestNum = getglobal("LuckSquareReviveLayer1WatchAdReviveBtnRestNum")
    adrestNum:SetText(data.ad_resurrection_times)
    if data.minibean_resurrection_times == 0 then
      getglobal("LuckSquareReviveLayer1WatchAdReviveBtn"):SetPoint("center", "LuckSquareReviveLayer1", "center", 279, 168)
    else
      getglobal("LuckSquareReviveLayer1WatchAdReviveBtn"):SetPoint("center", "LuckSquareReviveLayer1", "center", 59, 177)
    end
  else
    getglobal("LuckSquareReviveLayer1WatchAdReviveBtn"):Hide()
  end
  local costNum = getglobal("LuckSquareReviveLayer1CostReviveBtnCostNum")
  costNum:SetText(ns_luck_square_config.resurrection_item_num)
end

function LuckSquareReviveView:UpdateCell(cell, itemdata)
  local iconBtn = self:GetChild("IconBtn", cell)
  local icon = self:GetChild("IconBtnIcon", cell)
  local num = self:GetChild("IconBtnNum", cell)
  iconBtn:SetClientUserData(0, itemdata.id)
  SetItemIcon(icon, itemdata.id)
  num:SetText("x" .. itemdata.num)
end

return LuckSquareReviveView
