local GameRuleAutoGen = Class("GameRuleAutoGen", ClassList.MiniUICommonNodeClass)
local GameRuleCtrl, GameRuleModel, GameRuleView = GetInst("MiniUIManager"):GetMVC("GameRuleAutoGen")

function GameRuleAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GameRuleAutoGen", {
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

function GameRuleAutoGen:onShow()
  self.ctrl:Refresh()
end

function GameRuleAutoGen:onHide()
  self.ctrl:Reset()
end

function GameRuleAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GameRuleCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n2BtnClose, UIEventType_Click, function(obj, context)
    if self.N2BtnCloseClick then
      self:N2BtnCloseClick(obj, context)
    end
  end)
end

function GameRuleView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n2BtnClose = self.root:getChildByPath("n2.btnClose")
  self.widgets.ruleText = self.root:getChild("m1_RuleText")
end
