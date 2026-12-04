local main_miniWorker_loadingView = Class("main_miniWorker_loadingView", ClassList.UIBaseView)

function main_miniWorker_loadingView:Create(param)
  return ClassList.main_miniWorker_loadingView.new(param)
end

function main_miniWorker_loadingView:Init(param)
  self.super:Init(param)
end

function main_miniWorker_loadingView:InitView()
  local effect_loading = self.root:getChild("effect_loading")
  local _trans = effect_loading:getTransition("t0")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play")
end
