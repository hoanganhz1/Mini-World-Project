local TimeLimitAddUpConsumeAutoGen = Class("TimeLimitAddUpConsumeAutoGen", ClassList.MiniUICommonNodeClass)
F12_RELOAD("TimeLimitAddUpConsumeAutoGen")
local TimeLimitAddUpConsumeCtrl, TimeLimitAddUpConsumeModel, TimeLimitAddUpConsumeView = GetInst("MiniUIManager"):GetMVC("TimeLimitAddUpConsumeAutoGen")

local function handler(obj, method)
  return function(...)
    if method then
      return method(obj, ...)
    else
      return function()
        DebugRechargeActivityPrint("error TimeLimitAddUpConsumeAutoGen handler function is nil")
      end
    end
  end
end

function TimeLimitAddUpConsumeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TimeLimitAddUpConsumeAutoGen", {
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

function TimeLimitAddUpConsumeAutoGen:onShow()
  self.ctrl:Refresh()
end

function TimeLimitAddUpConsumeAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function TimeLimitAddUpConsumeAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TimeLimitAddUpConsumeAutoGen:OnUpdate(dt)
  if self.ctrl.OnUpdate then
    self.ctrl:OnUpdate()
  end
end

function TimeLimitAddUpConsumeView:GetHandleNodes()
  self.root:center(false)
  self.widgets = {}
  self.widgets.taskList = self.root:getChild("taskList")
  self.widgets.getAllBtn = self.root:getChild("getAllBtn")
  self.widgets.remainTime = self.root:getChild("remainTime")
  self.widgets.remainTimeValue = self.root:getChild("remainTimeValue")
  self.widgets.buttonEffect = self.widgets.getAllBtn:getChild("n6")
end

function TimeLimitAddUpConsumeCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  local widgets = self.view.widgets
  MiniUIEventDispatcher:addEventListener(widgets.getAllBtn, UIEventType_Click, handler(self, self.onMainButtonClick))
  MiniUIComponents:setCallbackWithCaller(widgets.taskList, "GList.itemRenderer", self.RefreshSingleLineTask, self)
  MiniUIEventDispatcher:addEventListener(self.view.root, UIEventType_SizeChange, function(obj, context)
    self.view:RefitWinSize()
  end)
  MiniUIEventDispatcher:addEventListener(self.view.root, UIEventType_PositionChange, function(obj, context)
    self.view:RefitWinSize()
  end)
end
