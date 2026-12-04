local main_loadingView = Class("main_loadingView", ClassList.UIBaseView)

function main_loadingView:Create(param)
  return ClassList.main_loadingView.new(param)
end

function main_loadingView:Init(param)
  self.super:Init(param)
end

function main_loadingView:InitView()
end
