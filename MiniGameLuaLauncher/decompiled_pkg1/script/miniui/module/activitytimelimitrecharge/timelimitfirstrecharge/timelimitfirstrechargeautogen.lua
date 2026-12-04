local TimeLimitFirstRechargeAutoGen = Class("TimeLimitFirstRechargeAutoGen", ClassList.MiniUICommonNodeClass)
F12_RELOAD("TimeLimitFirstRechargeAutoGen")
local TimeLimitFirstRechargeCtrl, TimeLimitFirstRechargeModel, TimeLimitFirstRechargeView = GetInst("MiniUIManager"):GetMVC("TimeLimitFirstRechargeAutoGen")

local function handler(obj, method)
  return function(...)
    if method then
      return method(obj, ...)
    else
      return function()
        DebugRechargeActivityPrint("error TimeLimitFirstRechargeAutoGen handler function is nil")
      end
    end
  end
end

function TimeLimitFirstRechargeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TimeLimitFirstRechargeAutoGen", {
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

function TimeLimitFirstRechargeAutoGen:onShow()
  self.ctrl:Refresh()
end

function TimeLimitFirstRechargeAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function TimeLimitFirstRechargeAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TimeLimitFirstRechargeAutoGen:OnUpdate(dt)
  if self.ctrl.OnUpdate then
    self.ctrl:OnUpdate()
  end
end

function TimeLimitFirstRechargeView:GetHandleNodes()
  self.root:center(false)
  self.widgets = {}
  self.widgets.adImage = self.root:getChild("adImage")
  self.widgets.remainTime = self.root:getChild("remainTime")
  self.widgets.remainTimeValue = self.root:getChild("remainTimeValue")
  self.widgets.gotoRechargeBtn = self.root:getChild("gotoRechargeBtn")
  self.widgets.cornerMark = self.root:getChild("cornerMark")
  self.widgets.text_topup = self.root:getChild("text_topup")
  self.widgets.buttonEffect = self.widgets.gotoRechargeBtn:getChild("n5")
end

function TimeLimitFirstRechargeCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  local widgets = self.view.widgets
  MiniUIEventDispatcher:addEventListener(widgets.gotoRechargeBtn, UIEventType_Click, handler(self, self.onGoRechargeButtonClick))
  MiniUIEventDispatcher:addEventListener(widgets.adImage, UIEventType_Click, handler(self, self.onAdImageClick))
  MiniUIEventDispatcher:addEventListener(self.view.root, UIEventType_SizeChange, function(obj, context)
    self.view:RefitWinSize()
  end)
  MiniUIEventDispatcher:addEventListener(self.view.root, UIEventType_PositionChange, function(obj, context)
    self.view:RefitWinSize()
  end)
end
