local NewMiniWorksMainV2AutoGen = Class("NewMiniWorksMainV2AutoGen", ClassList.MiniUICommonNodeClass)
local NewMiniWorksMainV2Ctrl, NewMiniWorksMainV2Model, NewMiniWorksMainV2View = GetInst("MiniUIManager"):GetMVC("NewMiniWorksMainV2AutoGen")

function NewMiniWorksMainV2AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewMiniWorksMainV2AutoGen", {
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

function NewMiniWorksMainV2AutoGen:onShow()
  self.ctrl:Refresh()
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(1)
  end
end

function NewMiniWorksMainV2AutoGen:onHide()
  self.ctrl:Reset()
end

function NewMiniWorksMainV2AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewMiniWorksMainV2Ctrl:RegisterUIEvents()
end

function NewMiniWorksMainV2View:GetHandleNodes()
  self.widgets = {}
end
