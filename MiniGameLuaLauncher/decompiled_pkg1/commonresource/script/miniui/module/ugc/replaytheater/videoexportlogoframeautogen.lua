local VideoExportLogoFrameAutoGen = Class("VideoExportLogoFrameAutoGen", ClassList.MiniUICommonNodeClass)
local VideoExportLogoFrameCtrl, VideoExportLogoFrameModel, VideoExportLogoFrameView = GetInst("MiniUIManager"):GetMVC("VideoExportLogoFrameAutoGen")

function VideoExportLogoFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VideoExportLogoFrameAutoGen", {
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

function VideoExportLogoFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function VideoExportLogoFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function VideoExportLogoFrameAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VideoExportLogoFrameCtrl:RegisterUIEvents()
end

function VideoExportLogoFrameView:GetHandleNodes()
end
