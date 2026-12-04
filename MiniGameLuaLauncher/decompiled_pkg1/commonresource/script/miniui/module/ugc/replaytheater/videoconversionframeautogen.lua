local VideoConversionFrameAutoGen = Class("VideoConversionFrameAutoGen", ClassList.MiniUICommonNodeClass)
local VideoConversionFrameCtrl, VideoConversionFrameModel, VideoConversionFrameView = GetInst("MiniUIManager"):GetMVC("VideoConversionFrameAutoGen")

function VideoConversionFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VideoConversionFrameAutoGen", {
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

function VideoConversionFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function VideoConversionFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function VideoConversionFrameAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VideoConversionFrameCtrl:RegisterUIEvents()
end

function VideoConversionFrameView:GetHandleNodes()
end
