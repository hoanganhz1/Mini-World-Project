local main_miniWorkerAutoGen = Class("main_miniWorkerAutoGen", ClassList.MiniUICommonNodeClass)
local main_miniWorkerCtrl, main_miniWorkerModel, main_miniWorkerView = GetInst("MiniUIManager"):GetMVC("main_miniWorkerAutoGen")

function main_miniWorkerAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_miniWorkerAutoGen", {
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

function main_miniWorkerAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_miniWorkerAutoGen:onHide()
  self.ctrl:Reset()
end

function main_miniWorkerAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_miniWorkerCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_goto, UIEventType_Click, function(obj, context)
    if self.Btn_gotoClick then
      self:Btn_gotoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_task, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_taskItemRenderer then
      self:List_taskItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_shop, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_shopItemRenderer then
      self:List_shopItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_taskTab, UIEventType_Click, function(obj, context)
    if self.Btn_taskTabClick then
      self:Btn_taskTabClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_shopTab, UIEventType_Click, function(obj, context)
    if self.Btn_shopTabClick then
      self:Btn_shopTabClick(obj, context)
    end
  end)
end

function main_miniWorkerView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_help = self.root:getChild("btn_help")
  self.widgets.btn_goto = self.root:getChild("btn_goto")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.list_task = self.root:getChild("list_task")
  self.widgets.list_shop = self.root:getChild("list_shop")
  self.widgets.btn_taskTab = self.root:getChild("btn_taskTab")
  self.widgets.btn_shopTab = self.root:getChild("btn_shopTab")
  self.widgets.ctrl_tap = self.root:getController("c1")
  self.widgets.coinNum = self.root:getChildByPath("currency.r_title_number")
  self.widgets.coinIcon = self.root:getChildByPath("currency.icon_coin")
  self.widgets.title_time = self.root:getChild("title_time")
  self.widgets.loader_bg = self.root:getChild("loader_bg")
  self.widgets.loader_ground = self.root:getChild("loader_ground")
  self.widgets.loader_townground = self.root:getChild("loader_townground")
  self.widgets.loader_titleback = self.root:getChild("loader_titleback")
  self.widgets.loader_map = self.root:getChild("loader_map")
  self.widgets.loader_upimg = self.root:getChild("loader_upimg")
  self.widgets.loader_avatar = self.root:getChild("loader_avatar")
  self.widgets.title_infp = self.root:getChild("title_infp")
  self.widgets.guide = self.root:getChild("guide")
  self.widgets.guide_task_item = self.root:getChild("n64")
end
