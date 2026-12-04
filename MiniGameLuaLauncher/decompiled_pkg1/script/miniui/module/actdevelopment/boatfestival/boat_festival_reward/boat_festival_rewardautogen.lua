local boat_festival_rewardAutoGen = Class("boat_festival_rewardAutoGen", ClassList.MiniUICommonNodeClass)
local boat_festival_rewardCtrl, boat_festival_rewardModel, boat_festival_rewardView = GetInst("MiniUIManager"):GetMVC("boat_festival_rewardAutoGen")

function boat_festival_rewardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("boat_festival_rewardAutoGen", {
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

function boat_festival_rewardAutoGen:onShow()
  self.ctrl:Refresh()
end

function boat_festival_rewardAutoGen:onHide()
  self.ctrl:Reset()
end

function boat_festival_rewardAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function boat_festival_rewardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_confirm, UIEventType_Click, function(obj, context)
    if self.Btn_confirmClick then
      self:Btn_confirmClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function boat_festival_rewardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_confirm = self.root:getChild("btn_define")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.title_name = self.root:getChildByPath("reward.title_name")
  self.widgets.title_no = self.root:getChildByPath("reward.title_no")
  self.widgets.loader_reward = self.root:getChildByPath("reward.loader_reward")
end
