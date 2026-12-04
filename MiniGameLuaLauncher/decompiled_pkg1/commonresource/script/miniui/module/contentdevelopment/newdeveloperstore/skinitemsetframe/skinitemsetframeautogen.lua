local SkinItemSetFrameAutoGen = Class("SkinItemSetFrameAutoGen", ClassList.MiniUICommonNodeClass)
local SkinItemSetFrameCtrl, SkinItemSetFrameModel, SkinItemSetFrameView = GetInst("MiniUIManager"):GetMVC("SkinItemSetFrameAutoGen")

function SkinItemSetFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SkinItemSetFrameAutoGen", {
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

function SkinItemSetFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function SkinItemSetFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function SkinItemSetFrameAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SkinItemSetFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_delete, UIEventType_Click, function(obj, context)
    if self.Btn_deleteClick then
      self:Btn_deleteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_ok, UIEventType_Click, function(obj, context)
    if self.Btn_okClick then
      self:Btn_okClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_reelect, UIEventType_Click, function(obj, context)
    if self.Btn_reelectClick then
      self:Btn_reelectClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_expand_costType, UIEventType_Click, function(obj, context)
    if self.Btn_expand_costTypeClick then
      self:Btn_expand_costTypeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_costType, UIEventType_ClickItem, function(obj, context)
    if self.List_costTypeClickItem then
      self:List_costTypeClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_costType, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_costTypeRenderer then
      self:List_costTypeRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_check_tryPrice, UIEventType_Click, function(obj, context)
    if self.Btn_check_tryPriceClick then
      self:Btn_check_tryPriceClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_expand_costType2, UIEventType_Click, function(obj, context)
    if self.Btn_expand2Click then
      self:Btn_expand2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_costType2, UIEventType_ClickItem, function(obj, context)
    if self.List_costType2ClickItem then
      self:List_costType2ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_costType2, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_costType2Renderer then
      self:List_costType2Renderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_expand_activity, UIEventType_Click, function(obj, context)
    if self.Btn_expand_activityClick then
      self:Btn_expand_activityClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_activity_item, UIEventType_ClickItem, function(obj, context)
    if self.List_activity_itemClickItem then
      self:List_activity_itemClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_activity_item, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_activity_itemItemRenderer then
      self:List_activity_itemItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_switch_hideProp, UIEventType_Click, function(obj, context)
    if self.Btn_switch_hidePropClick then
      self:Btn_switch_hidePropClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_switch_upStore, UIEventType_Click, function(obj, context)
    if self.Btn_switch_upStoreClick then
      self:Btn_switch_upStoreClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_scaleMax, UIEventType_Click, function(obj, context)
    if self.Btn_scaleMaxClick then
      self:Btn_scaleMaxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_scaleMin, UIEventType_Click, function(obj, context)
    if self.Btn_scaleMinClick then
      self:Btn_scaleMinClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.model3D, UIEventType_TouchBegin, function(obj, context)
    self:Model3DTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.model3D, UIEventType_TouchMove, function(obj, context)
    self:Model3DTouchMove(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_name, UIEventType_TextChange, function(comp, idx, obj)
    if self.NameInputCheck then
      self:NameInputCheck(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_desc, UIEventType_TextChange, function(comp, idx, obj)
    if self.DescInputCheck then
      self:DescInputCheck(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_price, UIEventType_TextChange, function(comp, idx, obj)
    if self.PriceInputCheck then
      self:PriceInputCheck(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_price2, UIEventType_TextChange, function(comp, idx, obj)
    if self.Price2InputCheck then
      self:Price2InputCheck(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_day, UIEventType_TextChange, function(comp, idx, obj)
    if self.DayInputCheck then
      self:DayInputCheck(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listview_act, UIEventType_ClickItem, function(obj, context)
    if self.Listview_actClickItem then
      self:Listview_actClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listview_act, "GList.itemRenderer", function(comp, idx, obj)
    if self.Listview_actItemRenderer then
      self:Listview_actItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_sellTime, UIEventType_TextChange, function(obj, context)
    local sInput = self.view.input_sellTime:getText()
    if sInput ~= "" then
      local nInput = tonumber(sInput)
      nInput = 90 < nInput and 90 or nInput
      nInput = nInput < 1 and 1 or nInput
      self.view.input_sellTime:setText(nInput)
    end
  end)
end

function SkinItemSetFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChildByPath("n2.btn_close")
  self.widgets.btn_help = self.root:getChildByPath("n2.btn_help")
  self.widgets.btn_delete = self.root:getChildByPath("n2.btn_delete")
  self.widgets.btn_ok = self.root:getChildByPath("n2.btn_ok")
  self.widgets.btn_reelect = self.root:getChildByPath("n2.btn_reelect")
  self.widgets.model3D = self.root:getChildByPath("n2.model_view")
  self.widgets.modelview = self.widgets.model3D:getOrInitModelView()
  self.widgets.list_config_panel = self.root:getChildByPath("n2.list_config_panel")
  self.widgets.panel_config = self.widgets.list_config_panel:getChildAt(0)
  self.widgets.btn_expand_costType = self.widgets.panel_config:getChild("btn_expand")
  self.widgets.list_costType = self.widgets.panel_config:getChild("list_costType")
  self.widgets.btn_check_tryPrice = self.widgets.panel_config:getChild("btn_check_tryPrice")
  self.widgets.btn_expand_costType2 = self.widgets.panel_config:getChild("btn_expand2")
  self.widgets.list_costType2 = self.widgets.panel_config:getChild("list_costType2")
  self.widgets.btn_expand_activity = self.widgets.panel_config:getChild("btn_expand_activity")
  self.widgets.list_activity_item = self.widgets.panel_config:getChild("list_activity_item")
  self.widgets.btn_switch_hideProp = self.widgets.panel_config:getChild("btn_switch_hideProp")
  self.widgets.btn_switch_upStore = self.widgets.panel_config:getChild("btn_switch_upProp")
  self.widgets.btn_scaleMax = self.root:getChildByPath("n2.btn_scaleMax")
  self.widgets.btn_scaleMin = self.root:getChildByPath("n2.btn_scaleMin")
  self.widgets.listview_act = self.root:getChildByPath("n2.listview_act.listview_act")
  self.widgets.listview_act_bg = self.root:getChildByPath("n2.listview_act.listview_act_bg")
  self.input_name = self.widgets.panel_config:getChild("input_name")
  self.input_desc = self.widgets.panel_config:getChild("input_desc")
  self.input_price = self.widgets.panel_config:getChild("input_price")
  self.input_price2 = self.widgets.panel_config:getChild("input_price2")
  self.input_day = self.widgets.panel_config:getChild("input_day")
  self.group_activity_disCount = self.widgets.panel_config:getChild("group_activity_disCount")
  self.group_activity_sellTime = self.widgets.panel_config:getChild("group_activity_sellTime")
  self.input_sellTime = self.widgets.panel_config:getChild("input_sellTime")
  self.input_disCount = self.widgets.panel_config:getChild("input_disCount")
  self.lbl_activity_sellTime = self.widgets.panel_config:getChild("lbl_activity_sellTime")
end
