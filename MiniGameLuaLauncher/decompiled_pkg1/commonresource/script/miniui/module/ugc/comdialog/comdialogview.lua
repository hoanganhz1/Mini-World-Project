local ComDiaLogView = Class("ComDiaLogView", ClassList.UIBaseView)

function ComDiaLogView:Create(param)
  return ClassList.ComDiaLogView.new(param)
end

function ComDiaLogView:Init(param)
  self.root:makeFullScreen()
end
