local VipFromCommentAutoGen = Class("VipFromCommentAutoGen", ClassList.MiniUICommonNodeClass)
local VipFromCommentCtrl, VipFromCommentModel, VipFromCommentView = GetInst("MiniUIManager"):GetMVC("VipFromCommentAutoGen")

function VipFromCommentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VipFromCommentAutoGen", {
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

function VipFromCommentAutoGen:onShow()
  self.ctrl:Refresh()
end

function VipFromCommentAutoGen:onHide()
  self.ctrl:Reset()
end

function VipFromCommentAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VipFromCommentCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.viptab, UIEventType_Click, function(obj, context)
    if self.ViptabClick then
      self:ViptabClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addButton, UIEventType_Click, function(obj, context)
    if self.AddButtonClick then
      self:AddButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.vipitem, UIEventType_Click, function(obj, context)
    if self.VipitemClick then
      self:VipitemClick(obj, context)
    end
  end)
end

function VipFromCommentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.viptab = self.root:getChildByPath("n0.m2_viptab")
  self.widgets.addButton = self.root:getChildByPath("n0.m2_AddButton")
  self.widgets.vipitem = self.root:getChildByPath("n0.m2_vipitem")
end
