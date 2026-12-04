local activity_home_patAutoGen = Class("activity_home_patAutoGen", ClassList.MiniUICommonNodeClass)
local activity_home_patCtrl, activity_home_patModel, activity_home_patView = GetInst("MiniUIManager"):GetMVC("activity_home_patAutoGen")

function activity_home_patAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_home_patAutoGen", {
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
  local standby = 0
  if param and param.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Exposure", "view", {standby1 = standby})
end

function activity_home_patAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_home_patAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_home_patAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_home_patCtrl:RegisterUIEvents()
  if self.view.widgets.btnClose then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
      if self.BtnCloseClick then
        self:BtnCloseClick(obj, context)
      end
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRuleY, UIEventType_Click, function(obj, context)
    if self.BtnRuleYClick then
      self:BtnRuleYClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRule, UIEventType_Click, function(obj, context)
    if self.BtnRuleClick then
      self:BtnRuleClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnHelpSure, UIEventType_Click, function(obj, context)
    if self.BtnHelpSureClick then
      self:BtnHelpSureClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnSundaySign, UIEventType_Click, function(obj, context)
    if self.BtnSundaySignClick then
      self:BtnSundaySignClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.day7N3, UIEventType_Click, function(obj, context)
    if self.Day7N3Click then
      self:Day7N3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnSundayReSign, UIEventType_Click, function(obj, context)
    if self.BtnSundayReSignClick then
      self:BtnSundayReSignClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dayList, UIEventType_ClickItem, function(obj, context)
    if self.DayListClickItem then
      self:DayListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.dayList, "GList.itemRenderer", function(comp, idx, obj)
    if self.DayListItemRenderer then
      self:DayListItemRenderer(comp, idx, obj)
    end
  end)
end

function activity_home_patView:GetHandleNodes()
  self.widgets = {}
  self.widgets.typeCtrl = self.root:getController("m1_typeCtrl")
  self.widgets.langCtrl = self.root:getController("lang_ctrl")
  self.widgets.mask = self.root:getChild("n0")
  self.widgets.boaed_front_page = self.root:getChild("m1_boaed_front_page")
  self.widgets.board_activity_background = self.root:getChild("m1_board_activity_background")
  self.widgets.btnClose = self.root:getChild("m1_btnClose")
  self.widgets.btnRuleY = self.root:getChild("btnRuleY")
  self.widgets.btnRule = self.root:getChild("btnRule")
  self.widgets.signText = self.root:getChild("m1_SignText")
  self.widgets.signImg = self.root:getChild("n5")
  self.widgets.actTimeTxt = self.root:getChild("m2_ActTimeTxt")
  self.widgets.sundayBtnCtrl = self.root:getChild("day7"):getController("m1_sundayBtnCtrl")
  self.widgets.btnSundaySign = self.root:getChildByPath("day7.m2_btnSundaySign")
  self.widgets.day7N3 = self.root:getChildByPath("day7.n3")
  self.widgets.btnSundayReSign = self.root:getChildByPath("day7.m2_btnSundayReSign")
  self.widgets.sundayIcon = self.root:getChildByPath("day7.m2_SundayIcon")
  self.widgets.sundayText = self.root:getChildByPath("day7.m2_SundayText")
  self.widgets.sunDayNum = self.root:getChildByPath("day7.m2_SunDayNum")
  self.widgets.dayList = self.root:getChild("dayList")
  self.widgets.group = self.root:getChild("m1_group")
  self.widgets.titleLoder = self.root:getChild("title_loder")
  self.widgets.btnHelpSure = self.root:getChild("btn_help_sure")
end
