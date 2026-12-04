local TeamupMinAutoGen = Class("TeamupMinAutoGen", ClassList.MiniUICommonNodeClass)
local TeamupMinCtrl, TeamupMinModel, TeamupMinView = GetInst("MiniUIManager"):GetMVC("TeamupMinAutoGen")

function TeamupMinAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeamupMinAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 1
end

function TeamupMinAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeamupMinAutoGen:onHide()
  self.ctrl:Reset()
end

function TeamupMinAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TeamupMinCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Min, UIEventType_Click, function(obj, context)
    if self.Btn_MinClick then
      self:Btn_MinClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Min_guide, UIEventType_Click, function(obj, context)
    if self.Btn_MinClick then
      self:Btn_MinClick(obj, context)
    end
  end)
end

function TeamupMinView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_Min = self.root:getChild("btn_Min")
  self.widgets.guideStep7 = self.root:getChild("GuideStep7")
  self.widgets.btn_Min_guide = self.root:getChildByPath("GuideStep7.root.btn_min")
end
