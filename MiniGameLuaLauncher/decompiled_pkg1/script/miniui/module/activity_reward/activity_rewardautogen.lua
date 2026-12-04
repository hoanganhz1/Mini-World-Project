local activity_rewardAutoGen = Class("activity_rewardAutoGen", ClassList.MiniUICommonNodeClass)
local activity_rewardCtrl, activity_rewardModel, activity_rewardView = GetInst("MiniUIManager"):GetMVC("activity_rewardAutoGen")

function activity_rewardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_rewardAutoGen", {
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

function activity_rewardAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_rewardAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_rewardAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_rewardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.closeBtnClick then
      self:closeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.centerList, UIEventType_ClickItem, function(obj, context)
    if self.centerListClickItem then
      self:centerListClickItem(obj, context)
    end
  end)
end

function activity_rewardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.centerList = self.root:getChild("centerList")
  self.widgets.awardTxt = self.root:getChild("awardTxt")
  self.widgets.iconloader = self.root:getChild("icon")
  self.widgets.langCtrl = self.root:getController("lang_ctrl")
end
