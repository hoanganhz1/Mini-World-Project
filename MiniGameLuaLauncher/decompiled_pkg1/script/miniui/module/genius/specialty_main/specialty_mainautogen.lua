local Specialty_mainAutoGen = Class("Specialty_mainAutoGen", ClassList.MiniUICommonNodeClass)
local Specialty_mainCtrl, Specialty_mainModel, Specialty_mainView = GetInst("MiniUIManager"):GetMVC("Specialty_mainAutoGen")

function Specialty_mainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Specialty_mainAutoGen", {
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

function Specialty_mainAutoGen:onShow()
  self.ctrl:Refresh()
end

function Specialty_mainAutoGen:onHide()
  self.ctrl:Reset()
end

function Specialty_mainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Specialty_mainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameTitleBtn, UIEventType_Click, function(obj, context)
    if self.FrameTitleBtnClick then
      self:FrameTitleBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_Specialty, UIEventType_ClickItem, function(obj, context)
    if self.List_SpecialtyClickItem then
      self:List_SpecialtyClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_Specialty, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_SpecialtyItemRenderer then
      self:List_SpecialtyItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_active, UIEventType_Click, function(obj, context)
    if self.btn_upgrade_OnClicked then
      self:btn_upgrade_OnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_upgrade, UIEventType_Click, function(obj, context)
    if self.btn_upgrade_OnClicked then
      self:btn_upgrade_OnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Operate, UIEventType_Click, function(obj, context)
    if self.btn_Operate_OnClicked then
      self:btn_Operate_OnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_exchange, UIEventType_Click, function(obj, context)
    if self.btn_exchange_OnClicked then
      self:btn_exchange_OnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_exchange2, UIEventType_Click, function(obj, context)
    if self.btn_exchange_OnClicked then
      self:btn_exchange_OnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mask, UIEventType_Click, function(obj, context)
    if self.GuideMask_OnClicked then
      self:GuideMask_OnClicked(obj, context)
    end
  end)
end

function Specialty_mainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.ani = self.root:getChild("n81")
  self.widgets.frameTitleBtn = self.root:getChildByPath("frame.title.btn")
  self.widgets.list_Specialty = self.root:getChild("list_Specialty")
  self.widgets.geniusController = self.root:getController("c1")
  self.widgets.geniusGuideController = self.root:getController("c2")
  self.widgets.geniusCostController = self.root:getController("c3")
  self.widgets.handguideController = self.root:getController("c4")
  self.widgets.loader_specialty = self.root:getChild("loader_specialty")
  self.widgets.geniusIcon = self.root:getChild("loader_specialty")
  self.widgets.geniusName = self.root:getChild("title_info01")
  self.widgets.geniusLv = self.root:getChild("title_info02")
  self.widgets.curLvDesc = self.root:getChild("title_info05")
  self.widgets.nextLvDesc = self.root:getChild("title_info06")
  self.widgets.upgradeCostIcon = self.root:getChild("loader_icon01")
  self.widgets.upgradeCostNum = self.root:getChild("title_info08")
  self.widgets.btn_active = self.root:getChild("btn_yellow04")
  self.widgets.btn_fullLevel = self.root:getChild("btn_yellow03")
  self.widgets.btn_upgrade = self.root:getChild("btn_yellow05")
  self.widgets.btn_Operate = self.root:getChild("btn_blue05")
  self.widgets.btn_OperateTitle = self.widgets.btn_Operate:getChild("title")
  self.widgets.btn_exchange = self.root:getChild("btn_exchange04")
  self.widgets.btn_exchange2 = self.root:getChild("btn_exchange05")
  self.widgets.costTitle = self.root:getChild("title_info07")
  self.widgets.costIcon1 = self.root:getChild("loader_icon04")
  self.widgets.costNum1 = self.root:getChild("title_info09")
  self.widgets.costIcon2_1 = self.root:getChild("loader_icon05_01")
  self.widgets.costNum2_1 = self.root:getChild("title_info12")
  self.widgets.costIcon2_2 = self.root:getChild("loader_icon05_02")
  self.widgets.costNum2_2 = self.root:getChild("title_info13")
  self.widgets.btn_mask = self.root:getChild("btn_mask")
end
