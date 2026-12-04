local AREnginePresenter = {}
_G.AREnginePresenter = AREnginePresenter

function AREnginePresenter:init()
  MVPUtils:registerSelfViewModel(self, _G.AREngineView, _G.AbsAREngineModel)
  _G.AbsAREngineModel = nil
  _G.AREngineView = nil
  _G.AbsAREngineView = nil
  _G.AbsAREngineModelTestingView = nil
end

AREnginePresenter:init()
