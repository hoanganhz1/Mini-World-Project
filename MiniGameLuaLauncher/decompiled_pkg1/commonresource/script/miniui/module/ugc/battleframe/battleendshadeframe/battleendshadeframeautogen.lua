local BattleEndShadeFrameAutoGen = Class("BattleEndShadeFrameAutoGen", ClassList.MiniUICommonNodeClass)
local BattleEndShadeFrameCtrl, BattleEndShadeFrameModel, BattleEndShadeFrameView = GetInst("MiniUIManager"):GetMVC("BattleEndShadeFrameAutoGen")

function BattleEndShadeFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BattleEndShadeFrameAutoGen", {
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

function BattleEndShadeFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function BattleEndShadeFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function BattleEndShadeFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function BattleEndShadeFrameCtrl:RegisterUIEvents()
end

function BattleEndShadeFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg = self.root:getChild("bg")
  self.widgets.result = self.root:getChild("resultTips")
  self.widgets.loaderModelView3D = self.root:getChild("modelView")
  self.widgets.modelview = self.widgets.loaderModelView3D:getOrInitModelView()
end
