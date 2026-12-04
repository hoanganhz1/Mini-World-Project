local NewMiniWorksMainAutoGen = Class("NewMiniWorksMainAutoGen", ClassList.MiniUICommonNodeClass)
local NewMiniWorksMainCtrl, NewMiniWorksMainModel, NewMiniWorksMainView = GetInst("MiniUIManager"):GetMVC("NewMiniWorksMainAutoGen")

function NewMiniWorksMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewMiniWorksMainAutoGen", {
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

function NewMiniWorksMainAutoGen:onShow()
  self.ctrl:Refresh()
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(1)
  end
end

function NewMiniWorksMainAutoGen:onHide()
  self.ctrl:Reset()
end

function NewMiniWorksMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewMiniWorksMainCtrl:RegisterUIEvents()
end

function NewMiniWorksMainView:GetHandleNodes()
  self.widgets = {}
end
