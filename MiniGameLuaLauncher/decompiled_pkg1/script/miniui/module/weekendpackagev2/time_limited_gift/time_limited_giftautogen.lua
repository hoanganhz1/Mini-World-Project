local Time_limited_giftAutoGen = Class("Time_limited_giftAutoGen", ClassList.MiniUICommonNodeClass)
local Time_limited_giftCtrl, Time_limited_giftModel, Time_limited_giftView = GetInst("MiniUIManager"):GetMVC("Time_limited_giftAutoGen")

function Time_limited_giftAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Time_limited_giftAutoGen", {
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

function Time_limited_giftAutoGen:onShow()
  self.ctrl:Refresh()
  local activityMainFrame = getglobal("ActivityMainFrame")
  if activityMainFrame and activityMainFrame:IsShown() == false then
    GetInst("MiniUIManager"):CloseUI("Time_limited_giftAutoGen")
  end
end

function Time_limited_giftAutoGen:onHide()
  self.ctrl:Reset()
end

function Time_limited_giftAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Time_limited_giftCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_help, UIEventType_Click, function(obj, context)
    if self.Btn_weekend_helpClick then
      self:Btn_weekend_helpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_check01, UIEventType_Click, function(obj, context)
    if self.Btn_weekend_check01Click then
      self:Btn_weekend_check01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_check02, UIEventType_Click, function(obj, context)
    if self.Btn_weekend_check02Click then
      self:Btn_weekend_check02Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_check03, UIEventType_Click, function(obj, context)
    if self.Btn_weekend_check03Click then
      self:Btn_weekend_check03Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_Inspection, UIEventType_Click, function(obj, context)
    if self.Btn_weekend_InspectionClick then
      self:Btn_weekend_InspectionClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_open, UIEventType_Click, function(obj, context)
    if self.Btn_weekend_openClick then
      self:Btn_weekend_openClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_debug_help, UIEventType_Click, function(obj, context)
    if self.Btn_debug_help_openClick then
      self:Btn_debug_help_openClick(obj, context)
    end
  end)
end

function Time_limited_giftView:GetHandleNodes()
  self.widgets = {}
  self.widgets.loader_bg = self.root:getChild("m1_loader_bg")
  self.widgets.btn_weekend_help = self.root:getChild("btn_weekend_help")
  self.widgets.down_reward01Icon_loader = self.root:getChildByPath("down_reward01.m1_icon_loader")
  self.widgets.down_reward02Icon_loader = self.root:getChildByPath("down_reward02.m1_icon_loader")
  self.widgets.down_reward03Icon_loader = self.root:getChildByPath("down_reward03.m1_icon_loader")
  self.widgets.up_reward01Icon_loader = self.root:getChildByPath("up_reward01.m1_icon_loader")
  self.widgets.up_reward02Icon_loader = self.root:getChildByPath("up_reward02.m1_icon_loader")
  self.widgets.up_reward03Icon_loader = self.root:getChildByPath("up_reward03.m1_icon_loader")
  self.widgets.btn_weekend_check01 = self.root:getChild("Btn_weekend_check01")
  self.widgets.btn_weekend_check02 = self.root:getChild("Btn_weekend_check02")
  self.widgets.btn_weekend_check03 = self.root:getChild("Btn_weekend_check03")
  self.widgets.btn_weekend_Inspection = self.root:getChild("btn_weekend_Inspection")
  self.widgets.title_Time = self.root:getChild("m1_Title_Time")
  self.widgets.up_reward04Icon_loader = self.root:getChildByPath("up_reward04.m1_icon_loader")
  self.widgets.up_reward05Icon_loader = self.root:getChildByPath("up_reward05.m1_icon_loader")
  self.widgets.up_reward06Icon_loader = self.root:getChildByPath("up_reward06.m1_icon_loader")
  self.widgets.btn_weekend_open = self.root:getChild("btn_weekend_open")
  self.widgets.frame_Tips = self.root:getChild("m1_Frame_Tips")
  self.widgets.btn_debug_help = self.root:getChild("btn_debug_help")
  self.widgets.n_img_weekend_title = self.root:getChild("n_img_weekend_title")
  self.widgets.text_weekend_open = self.widgets.btn_weekend_open:getChild("n1")
  self.widgets.Title_info06_1 = self.root:getChild("Title_info06_1")
  self.widgets.Title_info06_2 = self.root:getChild("Title_info06_2")
end
