local activity_base_loadingAutoGen = Class("activity_base_loadingAutoGen", ClassList.MiniUICommonNodeClass)
local activity_base_loadingCtrl, activity_base_loadingModel, activity_base_loadingView = GetInst("MiniUIManager"):GetMVC("activity_base_loadingAutoGen")

function activity_base_loadingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_base_loadingAutoGen", {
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

function activity_base_loadingAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_base_loadingAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_base_loadingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_base_loadingCtrl:RegisterUIEvents()
end

function activity_base_loadingView:GetHandleNodes()
  self.widgets = {}
end
