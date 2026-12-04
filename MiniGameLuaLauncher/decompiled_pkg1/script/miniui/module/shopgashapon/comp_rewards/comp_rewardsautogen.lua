local Comp_rewardsAutoGen = Class("Comp_rewardsAutoGen", ClassList.MiniUICommonNodeClass)
local Comp_rewardsCtrl, Comp_rewardsModel, Comp_rewardsView = GetInst("MiniUIManager"):GetMVC("Comp_rewardsAutoGen")

function Comp_rewardsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Comp_rewardsAutoGen", {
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

function Comp_rewardsAutoGen:onShow()
  self.ctrl:Refresh()
end

function Comp_rewardsAutoGen:onHide()
  self.ctrl:Reset()
end

function Comp_rewardsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Comp_rewardsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lottery5_2, UIEventType_Click, function(obj, context)
    if self.Btn_lottery5_2Click then
      self:Btn_lottery5_2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_green, UIEventType_Click, function(obj, context)
    if self.Btn_greenClick then
      self:Btn_greenClick(obj, context)
    end
  end)
end

function Comp_rewardsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_lottery5_2 = self.root:getChild("btn_lottery5_2")
  self.widgets.btn_green = self.root:getChild("btn_green")
  self.widgets.loader_rewardsbg = self.root:getChild("loader_rewardsbg")
  self.widgets.lottery_controller = self.root:getController("c1")
  self.widgets.img_bg02 = self.root:getChild("img_bg02")
  self.widgets.price_icon = self.root:getChild("loader_money06")
  self.widgets.price_num = self.root:getChild("title_info17")
  self.widgets.comp_rewards = {}
  for i = 1, 5 do
    self.widgets.comp_rewards[i] = self.root:getChild("comp_rewards0" .. i)
  end
  self.widgets.title_loader = self.root:getChild("title_loader")
end
