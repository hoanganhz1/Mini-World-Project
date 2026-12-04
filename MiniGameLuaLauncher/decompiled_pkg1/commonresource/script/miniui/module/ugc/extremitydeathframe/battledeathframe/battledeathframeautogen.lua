local BattleDeathFrameAutoGen = Class("BattleDeathFrameAutoGen", ClassList.MiniUICommonNodeClass)
local BattleDeathFrameCtrl, BattleDeathFrameModel, BattleDeathFrameView = GetInst("MiniUIManager"):GetMVC("BattleDeathFrameAutoGen")

function BattleDeathFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BattleDeathFrameAutoGen", {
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

function BattleDeathFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function BattleDeathFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function BattleDeathFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function BattleDeathFrameCtrl:RegisterUIEvents()
end

function BattleDeathFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.battleDeathFrameCause = self.root:getChild("m2_BattleDeathFrameCause")
  self.widgets.battleDeathFrameName = self.root:getChild("m2_BattleDeathFrameName")
  self.widgets.battleDeathFrameTime = self.root:getChild("m2_BattleDeathFrameTime")
end
