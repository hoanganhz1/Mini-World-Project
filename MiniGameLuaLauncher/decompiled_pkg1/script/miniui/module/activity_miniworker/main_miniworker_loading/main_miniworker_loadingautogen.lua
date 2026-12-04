local main_miniWorker_loadingAutoGen = Class("main_miniWorker_loadingAutoGen", ClassList.MiniUICommonNodeClass)
local main_miniWorker_loadingCtrl, main_miniWorker_loadingModel, main_miniWorker_loadingView = GetInst("MiniUIManager"):GetMVC("main_miniWorker_loadingAutoGen")

function main_miniWorker_loadingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_miniWorker_loadingAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function main_miniWorker_loadingAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_miniWorker_loadingAutoGen:onHide()
  self.ctrl:Reset()
end

function main_miniWorker_loadingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_miniWorker_loadingCtrl:RegisterUIEvents()
end

function main_miniWorker_loadingView:GetHandleNodes()
  self.widgets = {}
end
