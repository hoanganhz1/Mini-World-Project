local TaskAwardAutoGen = Class("TaskAwardAutoGen", ClassList.MiniUICommonNodeClass)
local TaskAwardCtrl, TaskAwardModel, TaskAwardView = GetInst("MiniUIManager"):GetMVC("TaskAwardAutoGen")

function TaskAwardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TaskAwardAutoGen", {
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

function TaskAwardAutoGen:onShow()
  self.ctrl:Refresh()
end

function TaskAwardAutoGen:onHide()
  self.ctrl:Reset()
end

function TaskAwardAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TaskAwardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.okBtn, UIEventType_Click, function(obj, context)
    if self.OkBtnClick then
      self:OkBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.awardList, UIEventType_ClickItem, function(obj, context)
    if self.AwardListClickItem then
      self:AwardListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.awardList, "GList.itemRenderer", function(comp, idx, obj)
    if self.AwardListItemRenderer then
      self:AwardListItemRenderer(comp, idx, obj)
    end
  end)
end

function TaskAwardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.awardTypeCtrl = self.root:getController("m2_awardTypeCtrl")
  self.widgets.titleLbl = self.root:getChild("m2_titleLbl")
  self.widgets.closeBtn = self.root:getChild("m2_closeBtn")
  self.widgets.okBtn = self.root:getChild("m2_okBtn")
  self.widgets.awardList = self.root:getChild("m2_awardList")
end
