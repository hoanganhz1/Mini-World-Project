local main_popup_boxAutoGen = Class("main_popup_boxAutoGen", ClassList.MiniUICommonNodeClass)
local main_popup_boxCtrl, main_popup_boxModel, main_popup_boxView = GetInst("MiniUIManager"):GetMVC("main_popup_boxAutoGen")

function main_popup_boxAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_popup_boxAutoGen", {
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

function main_popup_boxAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_popup_boxAutoGen:onHide()
  self.ctrl:Reset()
end

function main_popup_boxAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_popup_boxCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tipsClosebtn, UIEventType_Click, function(obj, context)
    if self.tipsClosebtnClick then
      self:tipsClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_reward, UIEventType_ClickItem, function(obj, context)
    if self.List_rewardClickItem then
      self:List_rewardClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_reward, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_rewardItemRenderer then
      self:List_rewardItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_award_rate, UIEventType_Click, function(obj, context)
    if self.btn_award_rateClick then
      self:btn_award_rateClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_probability, UIEventType_ClickItem, function(obj, context)
    if self.List_probabilityClickItem then
      self:List_probabilityClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_probability, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_probabilityItemRenderer then
      self:List_probabilityItemRenderer(comp, idx, obj)
    end
  end)
end

function main_popup_boxView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.tipsClosebtn = self.root:getChildByPath("closeTips")
  self.widgets.list_reward = self.root:getChild("list_reward")
  self.widgets.btn_award_rate = self.root:getChild("btn_award_rate")
  self.widgets.list_probability = self.root:getChild("list_probability")
end
