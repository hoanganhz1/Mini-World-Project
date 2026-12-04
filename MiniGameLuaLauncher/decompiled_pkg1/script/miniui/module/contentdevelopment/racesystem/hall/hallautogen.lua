local hallAutoGen = Class("hallAutoGen", ClassList.MiniUICommonNodeClass)
local hallCtrl, hallModel, hallView = GetInst("MiniUIManager"):GetMVC("hallAutoGen")

function hallAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("hallAutoGen", {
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

function hallAutoGen:onShow()
  self.ctrl:Refresh()
end

function hallAutoGen:onHide()
  self.ctrl:Reset()
end

function hallAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function hallCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.developerButton, UIEventType_Click, function(obj, context)
    if self.DeveloperButtonClick then
      self:DeveloperButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addMax, UIEventType_Click, function(obj, context)
    if self.AddMaxClick then
      self:AddMaxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.add, UIEventType_Click, function(obj, context)
    if self.AddClick then
      self:AddClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.personalMaplist, UIEventType_ClickItem, function(obj, context)
    if self.PersonalMaplistClickItem then
      self:PersonalMaplistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.personalMaplist, "GList.itemRenderer", function(comp, idx, obj)
    if self.PersonalMaplistItemRenderer then
      self:PersonalMaplistItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.help, UIEventType_Click, function(obj, context)
    if self.HelpClick then
      self:HelpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.recommemdMaplist, UIEventType_ClickItem, function(obj, context)
    if self.RecommemdMaplistClickItem then
      self:RecommemdMaplistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.recommemdMaplist, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecommemdMaplistItemRenderer then
      self:RecommemdMaplistItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.banel, UIEventType_Click, function(obj, context)
    if self.BanelClick then
      self:BanelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.message1, UIEventType_Click, function(obj, context)
    if self.Message1Click then
      self:Message1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.message2, UIEventType_Click, function(obj, context)
    if self.Message2Click then
      self:Message2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.comtent1, UIEventType_Click, function(obj, context)
    if self.Comtent1Click then
      self:Comtent1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.comtent2, UIEventType_Click, function(obj, context)
    if self.Comtent2Click then
      self:Comtent2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.worksN2, UIEventType_ClickItem, function(obj, context)
    if self.WorksN2ClickItem then
      self:WorksN2ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.worksN2, "GList.itemRenderer", function(comp, idx, obj)
    if self.WorksN2ItemRenderer then
      self:WorksN2ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.event1, UIEventType_Click, function(obj, context)
    if self.Event1Click then
      self:Event1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.event2, UIEventType_Click, function(obj, context)
    if self.Event2Click then
      self:Event2Click(obj, context)
    end
  end)
end

function hallView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mapCountCtrl = self.root:getChild("personal"):getController("m2_mapCountCtrl")
  self.widgets.deverCtrl = self.root:getChild("personal"):getController("m2_deverCtrl")
  self.widgets.personalN0Ico = self.root:getChildByPath("personal.n0.m1_Ico")
  self.widgets.personalN0IcoFrame = self.root:getChildByPath("personal.n0.m1_IcoFrame")
  self.widgets.personalName = self.root:getChildByPath("personal.m1_name")
  self.widgets.lv = self.root:getChildByPath("personal.m2_lv")
  self.widgets.win = self.root:getChildByPath("personal.m2_win")
  self.widgets.contribute = self.root:getChildByPath("personal.m2_Contribute")
  self.widgets.developerButton = self.root:getChildByPath("personal.m2_developerButton")
  self.widgets.addMax = self.root:getChildByPath("personal.m2_addMax")
  self.widgets.add = self.root:getChildByPath("personal.m2_add")
  self.widgets.personalMaplist = self.root:getChildByPath("personal.m1_maplist")
  self.widgets.help = self.root:getChildByPath("personal.m2_help")
  self.widgets.recommemdMaplist = self.root:getChildByPath("recommemd.m1_maplist")
  self.widgets.recommemdTitle = self.root:getChildByPath("recommemd.m1_title")
  self.widgets.recommemdRecommendedname = self.root:getChildByPath("recommemd.m1_recommendedname")
  self.widgets.recommemdN5Ico = self.root:getChildByPath("recommemd.n5.m1_Ico")
  self.widgets.recommemdN5IcoFrame = self.root:getChildByPath("recommemd.n5.m1_IcoFrame")
  self.widgets.typectrl = self.root:getChild("n11"):getController("m1_typectrl")
  self.widgets.banel = self.root:getChildByPath("n11.m2_banel")
  self.widgets.message1 = self.root:getChildByPath("n11.m2_message.m2_message1")
  self.widgets.message2 = self.root:getChildByPath("n11.m2_message.m2_message2")
  self.widgets.message = self.root:getChildByPath("n11.m2_message")
  self.widgets.comtent1 = self.root:getChild("comtent1")
  self.widgets.comtent2 = self.root:getChild("comtent2")
  self.widgets.type = self.root:getChild("works"):getController("m1_type")
  self.widgets.worksTitle = self.root:getChildByPath("works.m1_title")
  self.widgets.worksN2 = self.root:getChildByPath("works.n2")
  self.widgets.event1 = self.root:getChild("event1")
  self.widgets.event2 = self.root:getChild("event2")
  self.widgets.tip = self.root:getChild("m2_tip")
end
