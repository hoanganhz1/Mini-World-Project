local TimeLimitAddUpRechargeAutoGen = Class("TimeLimitAddUpRechargeAutoGen", ClassList.MiniUICommonNodeClass)
F12_RELOAD("TimeLimitAddUpRechargeAutoGen")
local TimeLimitAddUpRechargeCtrl, TimeLimitAddUpRechargeModel, TimeLimitAddUpRechargeView = GetInst("MiniUIManager"):GetMVC("TimeLimitAddUpRechargeAutoGen")

local function handler(obj, method)
  return function(...)
    if method then
      return method(obj, ...)
    else
      return function()
        DebugRechargeActivityPrint("error TimeLimitAddUpRechargeAutoGen handler function is nil")
      end
    end
  end
end

function TimeLimitAddUpRechargeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TimeLimitAddUpRechargeAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = true
end

function TimeLimitAddUpRechargeAutoGen:onShow()
  self.ctrl:Refresh()
end

function TimeLimitAddUpRechargeAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function TimeLimitAddUpRechargeAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TimeLimitAddUpRechargeAutoGen:OnUpdate(dt)
  if self.ctrl.OnUpdate then
    self.ctrl:OnUpdate()
  end
end

function TimeLimitAddUpRechargeView:GetHandleNodes()
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeView:GetHandleNodes")
  self.root:center(false)
  self.widgets = {}
  self.widgets.leftBtn = self.root:getChild("leftBtn")
  self.widgets.rightBtn = self.root:getChild("rightBtn")
  self.widgets.getAllBtn = self.root:getChild("getAllBtn")
  self.widgets.buttonEffect = self.widgets.getAllBtn:getChild("n6")
  self.widgets.remainCharge = self.root:getChild("remainCharge")
  self.widgets.remainChargeValue = self.root:getChild("remainChargeValue")
  self.widgets.remainIcon = self.root:getChild("remainIcon")
  self.widgets.addupCharge = self.root:getChild("addupCharge")
  self.widgets.addupChargeValue = self.root:getChild("addupChargeValue")
  self.widgets.addupIcon = self.root:getChild("addupIcon")
  self.widgets.addupGiftProgressCover = self.root:getChild("addupGiftProgressCover")
  self.widgets.adImageListComponent = self.widgets.addupGiftProgressCover:getChild("adImageListComponent")
  self.widgets.adImageList = self.widgets.adImageListComponent:getChild("adImageList")
  self.widgets.addupGiftProgress = self.widgets.addupGiftProgressCover:getChild("addupGiftProgress")
  self.widgets.addupGiftProgressScrollArea = self.widgets.addupGiftProgressCover:getChild("addupGiftProgressScrollArea")
end

function TimeLimitAddUpRechargeCtrl:RegisterUIEvents()
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeCtrl:RegisterUIEvents")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  local widgets = self.view.widgets
  MiniUIEventDispatcher:addEventListener(widgets.leftBtn, UIEventType_Click, handler(self, self.onLeftButtonClick))
  MiniUIEventDispatcher:addEventListener(widgets.rightBtn, UIEventType_Click, handler(self, self.onRightButtonClick))
  MiniUIEventDispatcher:addEventListener(widgets.getAllBtn, UIEventType_Click, handler(self, self.onMainButtonClick))
  MiniUIComponents:setCallbackWithCaller(widgets.adImageList, "GList.itemRenderer", self.RefreshADImageItem, self)
  MiniUIEventDispatcher:addEventListener(widgets.adImageList, UIEventType_ClickItem, handler(self, self.OnAdCellClick))
  MiniUIEventDispatcher:addEventListener(widgets.addupGiftProgressScrollArea, UIEventType_Scroll, function(obj, context)
    self.view:ScrollAreaOnScroll(obj, context)
  end)
  MiniUIEventDispatcher:addEventListener(self.view.root, UIEventType_SizeChange, function(obj, context)
    self.view:RefitWinSize()
  end)
  MiniUIEventDispatcher:addEventListener(self.view.root, UIEventType_PositionChange, function(obj, context)
    self.view:RefitWinSize()
  end)
end
