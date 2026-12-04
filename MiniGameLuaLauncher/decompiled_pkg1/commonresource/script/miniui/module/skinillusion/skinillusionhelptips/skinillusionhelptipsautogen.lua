local SkinIllusionHelpTipsAutoGen = Class("SkinIllusionHelpTipsAutoGen", ClassList.MiniUICommonNodeClass)
local SkinIllusionHelpTipsCtrl, SkinIllusionHelpTipsModel, SkinIllusionHelpTipsView = GetInst("MiniUIManager"):GetMVC("SkinIllusionHelpTipsAutoGen")

function SkinIllusionHelpTipsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SkinIllusionHelpTipsAutoGen", {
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

function SkinIllusionHelpTipsAutoGen:onShow()
  self.ctrl:Refresh()
end

function SkinIllusionHelpTipsAutoGen:onHide()
  self.ctrl:Reset()
end

function SkinIllusionHelpTipsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SkinIllusionHelpTipsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
end

function SkinIllusionHelpTipsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("closeBtn")
end
