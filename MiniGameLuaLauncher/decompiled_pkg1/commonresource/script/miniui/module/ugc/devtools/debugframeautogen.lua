local DebugFrameAutoGen = Class("DebugFrameAutoGen", ClassList.MiniUICommonNodeClass)
local DebugFrameCtrl, DebugFrameModel, DebugFrameView = GetInst("MiniUIManager"):GetMVC("DebugFrameAutoGen")

function DebugFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DebugFrameAutoGen", {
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

function DebugFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function DebugFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function DebugFrameAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DebugFrameCtrl:RegisterUIEvents()
end

function DebugFrameView:GetHandleNodes()
end
