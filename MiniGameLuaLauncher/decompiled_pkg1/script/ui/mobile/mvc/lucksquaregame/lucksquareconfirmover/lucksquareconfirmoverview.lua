local LuckSquareConfirmOverView = Class("LuckSquareConfirmOverView", ClassList.UIBaseView)

function LuckSquareConfirmOverView:Create(param)
  return ClassList.LuckSquareConfirmOverView.new(param)
end

function LuckSquareConfirmOverView:Init()
end

function LuckSquareConfirmOverView:UpdateView(data)
  local title = getglobal("LuckSquareConfirmOverTitle")
  title:SetText(GetS(70682))
  local title1 = getglobal("LuckSquareConfirmOverLeftTitle")
  title1:SetText(GetS(70683))
  local title2 = getglobal("LuckSquareConfirmOverCenterTitle")
  title2:SetText(data.num)
  title2:SetScale(1.6)
  local title3 = getglobal("LuckSquareConfirmOverRightTitle")
  title3:SetText(GetS(70684))
  local centerTitle2 = getglobal("LuckSquareConfirmOverCenterTitle2")
  centerTitle2:SetText(GetS(70727))
  if data.bLast then
    centerTitle2:Show()
    title1:Hide()
    title2:Hide()
    title3:Hide()
  else
    title1:Show()
    title2:Show()
    title3:Show()
    centerTitle2:Hide()
  end
end

return LuckSquareConfirmOverView
