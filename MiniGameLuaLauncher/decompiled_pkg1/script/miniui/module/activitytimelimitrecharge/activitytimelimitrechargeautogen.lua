local ActivityTimeLimitRechargeAutoGen = Class("ActivityTimeLimitRechargeAutoGen", ClassList.MiniUICommonNodeClass)
local ActivityTimeLimitRechargeCtrl, ActivityTimeLimitRechargeModel, ActivityTimeLimitRechargeView = GetInst("MiniUIManager"):GetMVC("ActivityTimeLimitRechargeAutoGen")

function ActivityTimeLimitRechargeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ActivityTimeLimitRechargeAutoGen", {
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

function ActivityTimeLimitRechargeAutoGen:onShow()
  self.ctrl:Refresh()
end

function ActivityTimeLimitRechargeAutoGen:onHide()
  self.ctrl:Reset()
end

function ActivityTimeLimitRechargeAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ActivityTimeLimitRechargeCtrl:RegisterUIEvents()
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeCtrl:RegisterUIEvents")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.onCloseBtnClick then
      self:onCloseBtnClick(obj, context)
    end
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.smallTitleList, UIEventType_ClickItem, function(obj, context)
    if self.onActivityTitleClick then
      self:onActivityTitleClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.smallTitleList, "GList.itemRenderer", function(comp, idx, obj)
    self:RefreshActivityTitleButton(idx, obj)
  end)
end

function ActivityTimeLimitRechargeView:GetHandleNodes()
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeView:GetHandleNodes start")
  self.widgets = {}
  self.widgets.touchMask = self.root:getChild("touchMask")
  self.widgets.bigTitleText = self.root:getChild("bigTitleText")
  self.widgets.bigTitleKeepTime = self.root:getChild("bigTitleKeepTime")
  self.widgets.bigTitleKeepTimeValue = self.root:getChild("bigTitleKeepTimeValue")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.contentArea = self.root:getChild("contentArea")
  self.widgets.smallTitleList = self.root:getChild("smallTitleList")
  for name, value in pairs(self.widgets) do
    DebugRechargeActivityPrint("ActivityTimeLimitRechargeView:GetHandleNodes self.widgets name = ", name)
  end
end
