local GuideChooseAutoGen = Class("GuideChooseAutoGen", ClassList.MiniUICommonNodeClass)
local GuideChooseCtrl, GuideChooseModel, GuideChooseView = GetInst("MiniUIManager"):GetMVC("GuideChooseAutoGen")

function GuideChooseAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GuideChooseAutoGen", {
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

function GuideChooseAutoGen:onShow()
  self.ctrl:Refresh()
end

function GuideChooseAutoGen:onHide()
  self.ctrl:Reset()
end

function GuideChooseAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GuideChooseCtrl:RegisterUIEvents()
end

function GuideChooseView:GetHandleNodes()
  self.widgets = {}
end
