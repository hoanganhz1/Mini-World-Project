local LuckSquareReviveRewardView = Class("LuckSquareReviveRewardView", ClassList.UIBaseView)

function LuckSquareReviveRewardView:Create(param)
  return ClassList.LuckSquareReviveRewardView.new(param)
end

function LuckSquareReviveRewardView:Init()
end

function LuckSquareReviveRewardView:UpdateView(data)
  local title = getglobal("LuckSquareReviveRewardTitle")
  title:SetText(GetS(70672))
  local title2 = getglobal("LuckSquareReviveRewardTitle2")
  title2:SetText(GetS(70673))
  local itemdata = data.itemdata
  self:UpdateItem(itemdata)
end

function LuckSquareReviveRewardView:UpdateItem(itemdata)
  local item = getglobal("LuckSquareReviveRewardItem")
  local iconBtn = self:GetChild("IconBtn", item)
  local icon = self:GetChild("IconBtnIcon", item)
  local num = self:GetChild("IconBtnNum", item)
  iconBtn:SetClientUserData(0, itemdata.id)
  SetItemIcon(icon, itemdata.id)
  num:SetText("x" .. itemdata.num)
end

return LuckSquareReviveRewardView
