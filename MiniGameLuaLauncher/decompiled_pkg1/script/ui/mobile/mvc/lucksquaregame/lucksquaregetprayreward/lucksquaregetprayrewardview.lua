local LuckSquareGetPrayRewardView = Class("LuckSquareGetPrayRewardView", ClassList.UIBaseView)

function LuckSquareGetPrayRewardView:Create(param)
  return ClassList.LuckSquareGetPrayRewardView.new(param)
end

function LuckSquareGetPrayRewardView:Init()
end

function LuckSquareGetPrayRewardView:UpdateView(data)
  local title = getglobal("LuckSquareGetPrayRewardTitle")
  title:SetText(GetS(70678))
  local title2 = getglobal("LuckSquareGetPrayRewardTitle2")
  title2:SetText(GetS(70679))
  local title3 = getglobal("LuckSquareGetPrayRewardTitle3")
  title3:SetText(GetS(70680))
  local itemdata = data.itemdata
  self:UpdateItem(itemdata)
  local light = getglobal("LuckSquareGetPrayRewardMoneyHead")
  if light then
    light:Show()
    light:SetUVAnimation(100, true)
  end
  local light2 = getglobal("LuckSquareGetPrayRewardItemItemLight")
  if light2 then
    light2:Show()
    light2:SetUVAnimation(100, true)
  end
end

function LuckSquareGetPrayRewardView:UpdateItem(itemdata)
  local item = getglobal("LuckSquareGetPrayRewardItem")
  local iconBtn = self:GetChild("IconBtn", item)
  local icon = self:GetChild("IconBtnIcon", item)
  local num = self:GetChild("IconBtnNum", item)
  iconBtn:SetClientUserData(0, itemdata.id)
  SetItemIcon(icon, itemdata.id)
  num:SetText("x" .. itemdata.num)
end

return LuckSquareGetPrayRewardView
