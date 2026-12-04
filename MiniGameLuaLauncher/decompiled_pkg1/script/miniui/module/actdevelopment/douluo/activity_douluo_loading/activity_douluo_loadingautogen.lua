local activity_douluo_loadingAutoGen = Class("activity_douluo_loadingAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_loadingCtrl, activity_douluo_loadingModel, activity_douluo_loadingView = GetInst("MiniUIManager"):GetMVC("activity_douluo_loadingAutoGen")

function activity_douluo_loadingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_loadingAutoGen", {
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

function activity_douluo_loadingAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_loadingAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_loadingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_loadingCtrl:RegisterUIEvents()
end

function activity_douluo_loadingView:GetHandleNodes()
  self.widgets = {}
end
