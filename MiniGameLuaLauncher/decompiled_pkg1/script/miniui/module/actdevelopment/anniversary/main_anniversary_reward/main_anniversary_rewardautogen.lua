local main_anniversary_rewardAutoGen = Class("main_anniversary_rewardAutoGen", ClassList.MiniUICommonNodeClass)
local main_anniversary_rewardCtrl, main_anniversary_rewardModel, main_anniversary_rewardView = GetInst("MiniUIManager"):GetMVC("main_anniversary_rewardAutoGen")

function main_anniversary_rewardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_anniversary_rewardAutoGen", {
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

function main_anniversary_rewardAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_anniversary_rewardAutoGen:onHide()
  self.ctrl:Reset()
end

function main_anniversary_rewardAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_anniversary_rewardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameN3, UIEventType_Click, function(obj, context)
    if self.FrameN3Click then
      self:FrameN3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rewardBtn_award, UIEventType_Click, function(obj, context)
    if self.RewardBtn_awardClick then
      self:RewardBtn_awardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_determine, UIEventType_Click, function(obj, context)
    if self.Btn_determineClick then
      self:Btn_determineClick(obj, context)
    end
  end)
end

function main_anniversary_rewardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameN3 = self.root:getChildByPath("frame.n3")
  self.widgets.rewardBtn_award = self.root:getChildByPath("reward.btn_award")
  self.widgets.btn_determine = self.root:getChild("btn_determine")
  self.widgets.frameBg = self.root:getChildByPath("frame.n2")
  self.widgets.loader = self.root:getChildByPath("reward.loader_reward")
  self.widgets.itemNum = self.root:getChildByPath("reward.title_name")
  self.widgets.label_title = self.root:getChild("title")
end
