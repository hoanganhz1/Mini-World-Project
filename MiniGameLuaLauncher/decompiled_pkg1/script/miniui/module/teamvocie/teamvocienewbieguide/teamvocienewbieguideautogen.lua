local TeamVocieNewbieGuideAutoGen = Class("TeamVocieNewbieGuideAutoGen", ClassList.MiniUICommonNodeClass)
local TeamVocieNewbieGuideCtrl, TeamVocieNewbieGuideModel, TeamVocieNewbieGuideView = GetInst("MiniUIManager"):GetMVC("TeamVocieNewbieGuideAutoGen")

function TeamVocieNewbieGuideAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeamVocieNewbieGuideAutoGen", {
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

function TeamVocieNewbieGuideAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeamVocieNewbieGuideAutoGen:onHide()
  self.ctrl:Reset()
end

function TeamVocieNewbieGuideAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TeamVocieNewbieGuideCtrl:RegisterUIEvents()
end

function TeamVocieNewbieGuideView:GetHandleNodes()
  self.widgets = {}
  self.widgets.click = self.root:getChildByPath("n9.m2_click")
end
