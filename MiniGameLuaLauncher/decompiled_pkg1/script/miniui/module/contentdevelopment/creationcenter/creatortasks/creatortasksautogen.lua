local CreatorTasksAutoGen = Class("CreatorTasksAutoGen", ClassList.MiniUICommonNodeClass)
local CreatorTasksCtrl, CreatorTasksModel, CreatorTasksView = GetInst("MiniUIManager"):GetMVC("CreatorTasksAutoGen")

function CreatorTasksAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreatorTasksAutoGen", {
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

function CreatorTasksAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreatorTasksAutoGen:onHide()
  self.ctrl:Reset()
end

function CreatorTasksAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreatorTasksCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.descBtn, UIEventType_Click, function(obj, context)
    if self.DescBtnClick then
      self:DescBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.interestsBtn, UIEventType_Click, function(obj, context)
    if self.InterestsBtnClick then
      self:InterestsBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.newGiftBtn, UIEventType_Click, function(obj, context)
    if self.NewGiftBtnClick then
      self:NewGiftBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.newList, UIEventType_ClickItem, function(obj, context)
    if self.NewListClickItem then
      self:NewListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.newList, "GList.itemRenderer", function(comp, idx, obj)
    if self.NewListItemRenderer then
      self:NewListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.creatorList, UIEventType_ClickItem, function(obj, context)
    if self.CreatorListClickItem then
      self:CreatorListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.creatorList, "GList.itemRenderer", function(comp, idx, obj)
    if self.CreatorListItemRenderer then
      self:CreatorListItemRenderer(comp, idx, obj)
    end
  end)
end

function CreatorTasksView:GetHandleNodes()
  self.widgets = {}
  self.widgets.taskModeCtrl = self.root:getController("m2_taskModeCtrl")
  self.widgets.returnBtn = self.root:getChild("m2_returnBtn")
  self.widgets.descBtn = self.root:getChild("m2_descBtn")
  self.widgets.taskInfoCtrl = self.root:getChild("info_panel"):getController("m2_taskInfoCtrl")
  self.widgets.headIcon = self.root:getChildByPath("info_panel.m2_headIcon")
  self.widgets.headBord = self.root:getChildByPath("info_panel.m2_headBord")
  self.widgets.userName = self.root:getChildByPath("info_panel.m2_userName")
  self.widgets.interestsBtn = self.root:getChildByPath("info_panel.m2_interestsBtn")
  self.widgets.newTaskBar = self.root:getChildByPath("info_panel.m2_newTaskBar")
  self.widgets.newGiftBtn = self.root:getChildByPath("info_panel.m2_newGiftBtn")
  self.widgets.creativeValBar = self.root:getChildByPath("info_panel.m2_creativeValBar")
  self.widgets.giftBar = self.root:getChildByPath("info_panel.m2_giftBar")
  self.widgets.lvlLbl = self.root:getChildByPath("info_panel.m2_lvlLbl")
  self.widgets.dayLbl = self.root:getChildByPath("info_panel.m2_dayLbl")
  self.widgets.creativeVal = self.root:getChildByPath("info_panel.m2_creativeVal")
  self.widgets.laskwkLbl = self.root:getChildByPath("info_panel.m2_laskwkLbl")
  self.widgets.curWkActVal = self.root:getChildByPath("info_panel.m2_curWkActVal")
  self.widgets.newList = self.root:getChild("m2_newList")
  self.widgets.creatorList = self.root:getChild("m2_creatorList")
end
