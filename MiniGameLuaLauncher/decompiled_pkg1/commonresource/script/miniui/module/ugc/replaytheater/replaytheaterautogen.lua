local ReplayTheaterAutoGen = Class("ReplayTheaterAutoGen", ClassList.MiniUICommonNodeClass)
local ReplayTheaterCtrl, ReplayTheaterModel, ReplayTheaterView = GetInst("MiniUIManager"):GetMVC("ReplayTheaterAutoGen")

function ReplayTheaterAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ReplayTheaterAutoGen", {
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

function ReplayTheaterAutoGen:onShow()
  self.ctrl:Refresh()
end

function ReplayTheaterAutoGen:onHide()
  self.ctrl:Reset()
end

function ReplayTheaterAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ReplayTheaterCtrl:RegisterUIEvents()
end

function ReplayTheaterView:GetHandleNodes()
end
