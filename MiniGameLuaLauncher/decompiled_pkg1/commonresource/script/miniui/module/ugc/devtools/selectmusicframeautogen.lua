local SelectMusicFrameAutoGen = Class("SelectMusicFrameAutoGen", ClassList.MiniUICommonNodeClass)
local SelectMusicFrameCtrl, SelectMusicFrameModel, SelectMusicFrameView = GetInst("MiniUIManager"):GetMVC("SelectMusicFrameAutoGen")

function SelectMusicFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SelectMusicFrameAutoGen", {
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

function SelectMusicFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function SelectMusicFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function SelectMusicFrameAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SelectMusicFrameCtrl:RegisterUIEvents()
end

function SelectMusicFrameView:GetHandleNodes()
end
