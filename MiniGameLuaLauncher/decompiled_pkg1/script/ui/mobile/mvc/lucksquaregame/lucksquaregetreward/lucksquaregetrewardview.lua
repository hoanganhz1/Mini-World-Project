local LuckSquareGetRewardView = Class("LuckSquareGetRewardView", ClassList.UIBaseView)

function LuckSquareGetRewardView:Create(param)
  return ClassList.LuckSquareGetRewardView.new(param)
end

function LuckSquareGetRewardView:Init()
  self.rewardList = getglobal("LuckSquareGetRewardRewardList")
end

function LuckSquareGetRewardView:getRewardList()
  return self.rewardList
end

function LuckSquareGetRewardView:UpdateView(data)
  local title = getglobal("LuckSquareGetRewardTitle")
  local showStr = string.format("%s%s", GetS(70692), GetS(70693))
  print("ShowStrxx = ", showStr)
  title:SetText(showStr)
  local title3 = getglobal("LuckSquareGetRewardTitle3")
  title3:SetText(GetS(70694))
  local light = getglobal("LuckSquareGetRewardEffectLayerLight")
  if light then
    light:Show()
    light:SetUVAnimation(100, false)
  end
end

function LuckSquareGetRewardView:UpdateCell(cell, itemdata)
  local iconBtn = self:GetChild("IconBtn", cell)
  local icon = self:GetChild("IconBtnIcon", cell)
  local num = self:GetChild("IconBtnNum", cell)
  iconBtn:SetClientUserData(0, itemdata.id)
  SetItemIcon(icon, itemdata.id)
  num:SetText("x" .. itemdata.num)
end

return LuckSquareGetRewardView
