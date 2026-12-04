local CreationCenterGuideAutoGen = Class("CreationCenterGuideAutoGen", ClassList.MiniUICommonNodeClass)
local CreationCenterGuideCtrl, CreationCenterGuideModel, CreationCenterGuideView = GetInst("MiniUIManager"):GetMVC("CreationCenterGuideAutoGen")

function CreationCenterGuideAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreationCenterGuideAutoGen", {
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

function CreationCenterGuideAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreationCenterGuideAutoGen:onHide()
  self.ctrl:Reset()
end

function CreationCenterGuideAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreationCenterGuideCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bubbleUIBubbleBtn, UIEventType_Click, function(obj, context)
    if self.BubbleUIBubbleBtnClick then
      self:BubbleUIBubbleBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bubbleUIBubble1GoBtn, UIEventType_Click, function(obj, context)
    if self.BubbleUIBubble1GoBtnClick then
      self:BubbleUIBubble1GoBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.toConditionIconBtn, UIEventType_Click, function(obj, context)
    if self.ToConditionIconBtnClick then
      self:ToConditionIconBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.toConditionCloseBtn, UIEventType_Click, function(obj, context)
    if self.ToConditionCloseBtnClick then
      self:ToConditionCloseBtnClick(obj, context)
    end
  end)
end

function CreationCenterGuideView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bubbleUIBubbleBtn = self.root:getChildByPath("BubbleUI.BubbleBtn")
  self.widgets.bubbleUIBubble1GoBtn = self.root:getChildByPath("BubbleUI.Bubble1.GoBtn")
  self.widgets.toConditionIconBtn = self.root:getChildByPath("ToCondition.IconBtn")
  self.widgets.toConditionCloseBtn = self.root:getChildByPath("ToCondition.CloseBtn")
end
