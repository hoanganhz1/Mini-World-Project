local NationalCreateFestivalAutoGen = Class("NationalCreateFestivalAutoGen", ClassList.MiniUICommonNodeClass)
local NationalCreateFestivalCtrl, NationalCreateFestivalModel, NationalCreateFestivalView = GetInst("MiniUIManager"):GetMVC("NationalCreateFestivalAutoGen")

function NationalCreateFestivalAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NationalCreateFestivalAutoGen", {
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

function NationalCreateFestivalAutoGen:onShow()
  self.ctrl:Refresh()
end

function NationalCreateFestivalAutoGen:onHide()
  self.ctrl:Reset()
end

function NationalCreateFestivalAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NationalCreateFestivalCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRule, UIEventType_Click, function(obj, context)
    if self.BtnRuleClick then
      self:BtnRuleClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnChannel1, UIEventType_Click, function(obj, context)
    if self.BtnChannel1Click then
      self:BtnChannel1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnChannel2, UIEventType_Click, function(obj, context)
    if self.BtnChannel2Click then
      self:BtnChannel2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnContribute, UIEventType_Click, function(obj, context)
    if self.BtnContributeClick then
      self:BtnContributeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnToHall, UIEventType_Click, function(obj, context)
    if self.BtnToHallClick then
      self:BtnToHallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGoToHall, UIEventType_Click, function(obj, context)
    if self.BtnGoToHallClick then
      self:BtnGoToHallClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnEnter, UIEventType_Click, function(obj, context)
    if self.BtnEnterClick then
      self:BtnEnterClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnBroad, UIEventType_Click, function(obj, context)
    if self.BtnBroadClick then
      self:BtnBroadClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.timePanelN28, UIEventType_Click, function(obj, context)
    if self.TimePanelN28Click then
      self:TimePanelN28Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.timePanelN29, UIEventType_Click, function(obj, context)
    if self.TimePanelN29Click then
      self:TimePanelN29Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.timePanelN30, UIEventType_Click, function(obj, context)
    if self.TimePanelN30Click then
      self:TimePanelN30Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.timePanelN31, UIEventType_Click, function(obj, context)
    if self.TimePanelN31Click then
      self:TimePanelN31Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.timePanelN32, UIEventType_Click, function(obj, context)
    if self.TimePanelN32Click then
      self:TimePanelN32Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.taskList, UIEventType_ClickItem, function(obj, context)
    if self.TaskListClickItem then
      self:TaskListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.taskList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TaskListItemRenderer then
      self:TaskListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.goodsList, UIEventType_ClickItem, function(obj, context)
    if self.GoodsListClickItem then
      self:GoodsListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.goodsList, "GList.itemRenderer", function(comp, idx, obj)
    if self.GoodsListItemRenderer then
      self:GoodsListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabTask, UIEventType_Click, function(obj, context)
    if self.TabTaskClick then
      self:TabTaskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabShop, UIEventType_Click, function(obj, context)
    if self.TabShopClick then
      self:TabShopClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.spreadBtn, UIEventType_Click, function(obj, context)
    if self.SpreadBtnClick then
      self:SpreadBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRuleClose, UIEventType_Click, function(obj, context)
    if self.BtnRuleCloseClick then
      self:BtnRuleCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_confirm, UIEventType_Click, function(obj, context)
    if self.Btn_confirmClick then
      self:Btn_confirmClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_CloseGainAward, UIEventType_Click, function(obj, context)
    if self.Btn_CloseGainAwardClick then
      self:Btn_CloseGainAwardClick(obj, context)
    end
  end)
end

function NationalCreateFestivalView:GetHandleNodes()
  self.widgets = {}
  self.widgets.loader_bg = self.root:getChild("m2_loader_bg")
  self.widgets.activityTime = self.root:getChildByPath("topPanel.m2_activityTime")
  self.widgets.btnRule = self.root:getChildByPath("topPanel.m2_btnRule")
  self.widgets.btnClose = self.root:getChildByPath("topPanel.m2_btnClose")
  self.widgets.btnChannel1 = self.root:getChildByPath("m2_partPanel1.m2_btnChannel1")
  self.widgets.btnChannel2 = self.root:getChildByPath("m2_partPanel1.m2_btnChannel2")
  self.widgets.btnContribute = self.root:getChildByPath("m2_partPanel1.m2_BtnContribute")
  self.widgets.btnToHall = self.root:getChildByPath("m2_partPanel1.m2_btnToHall")
  self.widgets.partPanel1 = self.root:getChild("m2_partPanel1")
  self.widgets.btnGoToHall = self.root:getChildByPath("m2_partPanel2.m2_btnGoToHall")
  self.widgets.btnEnter = self.root:getChildByPath("m2_partPanel2.m2_resultPanel.m2_btnEnter")
  self.widgets.resultPanel = self.root:getChildByPath("m2_partPanel2.m2_resultPanel")
  self.widgets.btnBroad = self.root:getChildByPath("m2_partPanel2.m2_broadcastPanel.m2_btnBroad")
  self.widgets.describe = self.root:getChildByPath("m2_partPanel2.m2_broadcastPanel.m2_describe")
  self.widgets.broadcastPanel = self.root:getChildByPath("m2_partPanel2.m2_broadcastPanel")
  self.widgets.partPanel2 = self.root:getChild("m2_partPanel2")
  self.widgets.timeCtrl = self.root:getChild("m2_timePanel"):getController("m2_timeCtrl")
  self.widgets.timePanelN28 = self.root:getChildByPath("m2_timePanel.n28")
  self.widgets.timePanelN29 = self.root:getChildByPath("m2_timePanel.n29")
  self.widgets.timePanelN30 = self.root:getChildByPath("m2_timePanel.n30")
  self.widgets.timePanelN31 = self.root:getChildByPath("m2_timePanel.n31")
  self.widgets.timePanelN32 = self.root:getChildByPath("m2_timePanel.n32")
  self.widgets.timePanel = self.root:getChild("m2_timePanel")
  self.widgets.spreadTabCtrl = self.root:getChild("m2_spreadPanel"):getController("m2_SpreadTabCtrl")
  self.widgets.loader_spBg = self.root:getChildByPath("m2_spreadPanel.m2_loader_spBg")
  self.widgets.txtPay = self.root:getChildByPath("m2_spreadPanel.m2_txtPay")
  self.widgets.taskList = self.root:getChildByPath("m2_spreadPanel.m2_taskList")
  self.widgets.goodsList = self.root:getChildByPath("m2_spreadPanel.m2_goodsList")
  self.widgets.tabTask = self.root:getChildByPath("m2_spreadPanel.m2_tabTask")
  self.widgets.tabShop = self.root:getChildByPath("m2_spreadPanel.m2_tabShop")
  self.widgets.spreadPanel = self.root:getChild("m2_spreadPanel")
  self.widgets.spreadBtn = self.root:getChild("m2_spreadBtn")
  self.widgets.role = self.root:getChild("m2_role")
  self.widgets.btnRuleClose = self.root:getChildByPath("m2_rulePanel.m2_btnRuleClose")
  self.widgets.rulePanel = self.root:getChild("m2_rulePanel")
  self.widgets.loader_reward = self.root:getChildByPath("m2_gainAwardPanel.m2_loader_reward")
  self.widgets.icon_money = self.root:getChildByPath("m2_gainAwardPanel.m2_icon_money")
  self.widgets.title_name = self.root:getChildByPath("m2_gainAwardPanel.m2_title_name")
  self.widgets.title_no = self.root:getChildByPath("m2_gainAwardPanel.m2_title_no")
  self.widgets.btn_confirm = self.root:getChildByPath("m2_gainAwardPanel.m2_btn_confirm")
  self.widgets.btn_CloseGainAward = self.root:getChildByPath("m2_gainAwardPanel.m2_btn_CloseGainAward")
  self.widgets.gainAwardPanel = self.root:getChild("m2_gainAwardPanel")
end
