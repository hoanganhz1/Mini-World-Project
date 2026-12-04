local LuckSquarePlayDescView = Class("LuckSquarePlayDescView", ClassList.UIBaseView)

function LuckSquarePlayDescView:Create(param)
  return ClassList.LuckSquarePlayDescView.new(param)
end

function LuckSquarePlayDescView:Init()
end

function LuckSquarePlayDescView:UpdateView(data)
  local title = getglobal("LuckSquarePlayDescTitleIconTitle")
  title:SetText(GetS(70699))
  local title2 = getglobal("LuckSquarePlayDescTitleIconTitle2")
  title2:SetText(GetS(70700))
  local topRightTitle = getglobal("LuckSquarePlayDescTopRightTitle")
  topRightTitle:SetText(GetS(70701))
  local topRightTitle2 = getglobal("LuckSquarePlayDescTopRightTitle2")
  topRightTitle2:SetText(GetS(70702))
  local topRightTitle3 = getglobal("LuckSquarePlayDescTopRightTitle3")
  topRightTitle3:SetText(GetS(70703))
  local bottomRightTitle2 = getglobal("LuckSquarePlayDescBottomRightTitle2")
  bottomRightTitle2:SetText(GetS(70704))
  local bottomRightTitle3 = getglobal("LuckSquarePlayDescBottomRightTitle3")
  bottomRightTitle3:SetText(GetS(70705))
end

return LuckSquarePlayDescView
