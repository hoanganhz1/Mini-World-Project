local boat_festival_mainAutoGen = Class("boat_festival_mainAutoGen", ClassList.MiniUICommonNodeClass)
local boat_festival_mainCtrl, boat_festival_mainModel, boat_festival_mainView = GetInst("MiniUIManager"):GetMVC("boat_festival_mainAutoGen")

function boat_festival_mainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("boat_festival_mainAutoGen", {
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

function boat_festival_mainAutoGen:onShow()
  self.ctrl:Refresh()
end

function boat_festival_mainAutoGen:onHide()
  self.ctrl:Reset()
end

function boat_festival_mainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function boat_festival_mainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_task, UIEventType_Click, function(obj, context)
    if self.Btn_taskClick then
      self:Btn_taskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_task_guie, UIEventType_Click, function(obj, context)
    if self.Btn_task_guideClick then
      self:Btn_task_guideClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sort, UIEventType_Click, function(obj, context)
    if self.Btn_sortClick then
      self:Btn_sortClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_shop, UIEventType_Click, function(obj, context)
    if self.Btn_shopClick then
      self:Btn_shopClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_bind, UIEventType_Click, function(obj, context)
    if self.Btn_bindClick then
      self:Btn_bindClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_goto_1, UIEventType_Click, function(obj, context)
    if self.Btn_goto_1Click then
      self:Btn_goto_1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_goto_2, UIEventType_Click, function(obj, context)
    if self.Btn_goto_2Click then
      self:Btn_goto_2Click(obj, context)
    end
  end)
end

function boat_festival_mainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.guide = self.root:getChild("guide")
  self.widgets.btn_task_guie = self.root:getChild("btn_task_guie")
  self.widgets.btn_help = self.root:getChild("btn_help")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.lable_title = self.root:getChild("lable_title")
  self.widgets.lable_desc = self.root:getChild("lable_desc")
  self.widgets.lable_time = self.root:getChild("lable_time")
  self.widgets.btn_coin = self.root:getChild("btn_coin")
  self.widgets.buy_price = self.root:getChildByPath("btn_coin.buy_price")
  self.widgets.buy_icon = self.root:getChildByPath("btn_coin.buy_icon")
  self.widgets.btn_task = self.root:getChild("btn_task")
  self.widgets.btn_sort = self.root:getChild("btn_sort")
  self.widgets.btn_shop = self.root:getChild("btn_shop")
  self.widgets.btn_bind = self.root:getChild("btn_bind")
  self.widgets.btn_goto_1 = self.root:getChild("btn_goto_1")
  self.widgets.btn_goto_2 = self.root:getChild("btn_goto_2")
  self.widgets.loader_bg = self.root:getChild("loader_bg")
  self.widgets.loader_map_1 = self.root:getChildByPath("btn_goto_1.loader_map_1")
  self.widgets.loader_photo01 = self.root:getChildByPath("btn_goto_1.loader_photo01")
  self.widgets.loader_map_2 = self.root:getChildByPath("btn_goto_2.loader_map_2")
  self.widgets.loader_photo02 = self.root:getChildByPath("btn_goto_2.loader_photo02")
  self.widgets.taskRedFlag = self.root:getChildByPath("btn_task.n4")
  self.widgets.bindRedFlag = self.root:getChildByPath("btn_bind.redFlag")
  self.widgets.group_bind = self.root:getChild("group_bind")
  self.widgets.title_tips = self.root:getChild("title_tips")
end
