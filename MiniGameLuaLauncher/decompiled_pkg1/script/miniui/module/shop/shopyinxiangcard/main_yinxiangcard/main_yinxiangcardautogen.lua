local main_yinxiangCardAutoGen = Class("main_yinxiangCardAutoGen", ClassList.MiniUICommonNodeClass)
local main_yinxiangCardCtrl, main_yinxiangCardModel, main_yinxiangCardView = GetInst("MiniUIManager"):GetMVC("main_yinxiangCardAutoGen")

function main_yinxiangCardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_yinxiangCardAutoGen", {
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

function main_yinxiangCardAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_yinxiangCardAutoGen:onHide()
  self.ctrl:Reset()
end

function main_yinxiangCardAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_yinxiangCardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_receive, UIEventType_Click, function(obj, context)
    if self.Btn_receiveClick then
      self:Btn_receiveClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_right, UIEventType_Click, function(obj, context)
    if self.Btn_rightClick then
      self:Btn_rightClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_left, UIEventType_Click, function(obj, context)
    if self.Btn_leftClick then
      self:Btn_leftClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_rule, UIEventType_Click, function(obj, context)
    if self.Btn_ruleClick then
      self:Btn_ruleClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab_seasonCard, UIEventType_Click, function(obj, context)
    if self.Tab_seasonCardClick then
      self:Tab_seasonCardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab_addCard, UIEventType_Click, function(obj, context)
    if self.Tab_addCardClick then
      self:Tab_addCardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab_halfYearCard, UIEventType_Click, function(obj, context)
    if self.Tab_halfYearCardClick then
      self:Tab_halfYearCardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_scanner, UIEventType_Click, function(obj, context)
    if self.Btn_scannerClick then
      self:Btn_scannerClick(obj, context)
    end
  end)
end

function main_yinxiangCardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_receive = self.root:getChild("btn_receive")
  self.widgets.btn_right = self.root:getChild("btn_right")
  self.widgets.btn_left = self.root:getChild("btn_left")
  self.widgets.btn_rule = self.root:getChild("btn_rule")
  self.widgets.tab_seasonCard = self.root:getChild("tab_seasonCard")
  self.widgets.tab_addCard = self.root:getChild("tab_addCard")
  self.widgets.tab_halfYearCard = self.root:getChild("tab_halfYearCard")
  self.widgets.btn_scanner = self.root:getChild("btn_scanner")
  self.widgets.loader_bg = self.root:getChild("loader_bg")
  self.widgets.loader_frame = self.root:getChild("loader_frame")
  self.widgets.txt_tips = self.root:getChild("txt_tips")
  self.widgets.amount = self.root:getChild("amount")
  self.widgets.label_count = self.root:getChildByPath("amount.label_count")
  self.widgets.txt_season_check = self.root:getChildByPath("tab_seasonCard.txt_check")
  self.widgets.txt_season = self.root:getChildByPath("tab_seasonCard.txt_uncheck")
  self.widgets.txt_addCard_check = self.root:getChildByPath("tab_addCard.txt_check")
  self.widgets.txt_addCard = self.root:getChildByPath("tab_addCard.txt_uncheck")
  self.widgets.txt_halfYearCard_check = self.root:getChildByPath("tab_halfYearCard.txt_check")
  self.widgets.txt_halfYearCard = self.root:getChildByPath("tab_halfYearCard.txt_uncheck")
  self.widgets.content = self.root:getChild("content")
  self.widgets.txt_lockTips = self.root:getChildByPath("content.txt_lockTips")
  self.widgets.txt_unlockTime = self.root:getChildByPath("content.txt_unlockTime")
  self.widgets.txt_lastTimes = self.root:getChildByPath("content.txt_lastTimes")
  self.widgets.curAwardTips = self.root:getChildByPath("content.curAwardTips")
  self.widgets.nextAwardTips = self.root:getChildByPath("content.nextAwardTips")
  self.widgets.nextAwardTime = self.root:getChildByPath("content.nextAwardTime")
  self.widgets.award_bg_1 = self.root:getChildByPath("content.award_1.loader_bg")
  self.widgets.award_icon_1 = self.root:getChildByPath("content.award_1.loader_icon")
  self.widgets.award_num_1 = self.root:getChildByPath("content.award_1.label_count")
  self.widgets.award_bg_2 = self.root:getChildByPath("content.award_2.loader_bg")
  self.widgets.award_icon_2 = self.root:getChildByPath("content.award_2.loader_icon")
  self.widgets.award_num_2 = self.root:getChildByPath("content.award_2.label_count")
  self.widgets.rootNode = self.root
end
