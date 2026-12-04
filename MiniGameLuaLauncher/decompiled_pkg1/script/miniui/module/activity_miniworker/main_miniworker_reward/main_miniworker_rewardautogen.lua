local main_miniWorker_rewardAutoGen = Class("main_miniWorker_rewardAutoGen", ClassList.MiniUICommonNodeClass)
local main_miniWorker_rewardCtrl, main_miniWorker_rewardModel, main_miniWorker_rewardView = GetInst("MiniUIManager"):GetMVC("main_miniWorker_rewardAutoGen")

function main_miniWorker_rewardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_miniWorker_rewardAutoGen", {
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

function main_miniWorker_rewardAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_miniWorker_rewardAutoGen:onHide()
  self.ctrl:Reset()
end

function main_miniWorker_rewardAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_miniWorker_rewardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n12, UIEventType_Click, function(obj, context)
    if self.N12Click then
      self:N12Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_confirm, UIEventType_Click, function(obj, context)
    if self.Btn_confirmClick then
      self:Btn_confirmClick(obj, context)
    end
  end)
end

function main_miniWorker_rewardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n12 = self.root:getChild("n10")
  self.widgets.btn_confirm = self.root:getChild("n11")
  self.widgets.title_name = self.root:getChildByPath("reward.title_name")
  self.widgets.title_no = self.root:getChild("reward.title_no")
end
