local LuckSquareGameOverView = Class("LuckSquareGameOverView", ClassList.UIBaseView)

function LuckSquareGameOverView:Create(param)
  return ClassList.LuckSquareGameOverView.new(param)
end

function LuckSquareGameOverView:Init()
end

function LuckSquareGameOverView:UpdateView(data)
  local title = getglobal("LuckSquareGameOverTitle")
  title:SetText(GetS(70690))
end

return LuckSquareGameOverView
