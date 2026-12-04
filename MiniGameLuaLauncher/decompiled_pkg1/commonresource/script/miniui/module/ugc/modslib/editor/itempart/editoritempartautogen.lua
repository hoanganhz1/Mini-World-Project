local EditorItemPartAutoGen = ClassEx("EditorItemPartAutoGen", ClassList.MiniUICommonNodeClass)
local EditorItemPartCtrl, EditorItemPartModel, EditorItemPartView = GetInst("MiniUIManager"):GetMVC("EditorItemPartAutoGen")

function EditorItemPartAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("EditorItemPartAutoGen", {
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

function EditorItemPartAutoGen:onShow()
  self.ctrl:Refresh()
end

function EditorItemPartAutoGen:onHide()
  self.ctrl:Reset()
end

function EditorItemPartAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function EditorItemPartAutoGen:onAccelKey_Escape()
  self.ctrl:CloseBtnClicked()
end

function EditorItemPartCtrl:RegisterUIEvents()
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.TabListItemRenderer then
      self.view:TabListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.tabList:addEventListener(UIEventType_ClickItem, function(context)
    if self.ActionItemClicked then
      self:ActionItemClicked(context)
    end
  end)
  self.view.widgets.tabList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.TabItemClicked then
      self:ActionItemClicked(context)
    end
  end)
  self.view.widgets.actionEntryBtn:addEventListener(UIEventType_Click, function(context)
    if self.ActionEntryClicked then
      self:ActionEntryClicked()
    end
  end)
  self.view.widgets.modelView:addEventListener(UIEventType_TouchBegin, function(context)
    if self.ModelViewTouchBegin then
      self:ModelViewTouchBegin(context)
    end
  end)
  self.view.widgets.modelView:addEventListener(UIEventType_TouchMove, function(context)
    if self.ModelViewTouchMove then
      self:ModelViewTouchMove(context)
    end
  end)
  self.view.widgets.resetBtn:addEventListener(UIEventType_Click, function(context)
    if self.ResetBtnClicked then
      self:ResetBtnClicked()
    end
  end)
  for i = 1, #self.define.PartTabBtnCfg do
    self.view.widgets["topPartBtn" .. i]:addEventListener(UIEventType_Click, function(context)
      if self.PartTabBtnClicked then
        self:PartTabBtnClicked(i)
      end
    end)
  end
  self.view.widgets.iconBtn:addEventListener(UIEventType_Click, function(context)
    if self.ModelSelectBtnClicked then
      self:ModelSelectBtnClicked()
    end
  end)
  self.view.widgets.delBtn:addEventListener(UIEventType_Click, function(context)
    context:stopPropagation()
    if self.ModelDelBtnClicked then
      self:ModelDelBtnClicked()
    end
  end)
  self.view.widgets.optionBtn:addEventListener(UIEventType_Click, function(context)
    if self.AnchorOptionBtnClicked then
      self:AnchorOptionBtnClicked()
    end
  end)
  for i = 1, self.define.FuncBtnCount do
    self.view.widgets["funcBtn" .. i]:addEventListener(UIEventType_Click, function(context)
      if self.FuncBtnClicked then
        self:FuncBtnClicked(i)
      end
    end)
  end
  for i = 1, #self.define.SliderCfg do
    self.view.widgets["sliderLeftBtn" .. i]:addEventListener(UIEventType_Click, function(context)
      if self.SliderLeftRightBtnClicked then
        self:SliderLeftRightBtnClicked(i, 1)
      end
    end)
    self.view.widgets["sliderRightBtn" .. i]:addEventListener(UIEventType_Click, function(context)
      if self.SliderLeftRightBtnClicked then
        self:SliderLeftRightBtnClicked(i, 2)
      end
    end)
    self.view.widgets["slider" .. i]:addEventListener(UIEventType_Changed, function(context)
      self:SliderValueChanged(i)
    end)
  end
end

function EditorItemPartView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  local main = self.widgets.main
  self.mainController = main:getController("c1")
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.title = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("btn")
  self.widgets.actionPnl = main:getChild("actionPnl")
  self.widgets.tabList = self.widgets.actionPnl:getChild("tabList")
  self.widgets.actionEntry = main:getChild("actionEntry")
  self.widgets.actionEntryBtn = self.widgets.actionEntry:getChild("btn")
  self.widgets.modelPnl = main:getChild("modelPnl")
  self.widgets.modelView = self.widgets.modelPnl:getChild("modelView")
  self.widgets.rotateBtn = self.widgets.modelPnl:getChild("rotateBtn")
  self.widgets.resetBtn = self.widgets.modelPnl:getChild("resetBtn")
  self.widgets.toolPnl = main:getChild("toolPnl")
  self.widgets.toolTop = self.widgets.toolPnl:getChild("toolTop")
  self.widgets.topPartBtn1 = self.widgets.toolTop:getChild("topPartBtn1")
  self.widgets.topPartBtn2 = self.widgets.toolTop:getChild("topPartBtn2")
  self.widgets.topPartBtn3 = self.widgets.toolTop:getChild("topPartBtn3")
  self.widgets.toolCenter = self.widgets.toolPnl:getChild("toolCenter")
  self.widgets.modelTitle = self.widgets.toolCenter:getChild("modelTitle")
  self.widgets.anchorTitle = self.widgets.toolCenter:getChild("anchorTitle")
  self.widgets.optionBtn = self.widgets.toolCenter:getChild("optionBtn")
  self.widgets.iconBtn = self.widgets.toolCenter:getChild("iconBtn")
  self.widgets.addIcon = self.widgets.iconBtn:getChild("addIcon")
  self.widgets.icon = self.widgets.iconBtn:getChild("icon")
  self.widgets.delBtn = self.widgets.iconBtn:getChild("delBtn")
  self.widgets.toolBtns = self.widgets.toolPnl:getChild("toolButton")
  self.widgets.funcBtnPnl = self.widgets.toolBtns:getChild("funcBtnPnl")
  self.widgets.funcBtn1 = self.widgets.funcBtnPnl:getChild("funcBtn1")
  self.widgets.funcBtn2 = self.widgets.funcBtnPnl:getChild("funcBtn2")
  self.widgets.funcBtn3 = self.widgets.funcBtnPnl:getChild("funcBtn3")
  self.widgets.sliderPnl = self.widgets.toolBtns:getChild("sliderPnl")
  for i = 1, 3 do
    local pnl = self.widgets.sliderPnl:getChild("sliderPnl" .. i)
    self.widgets["sliderTitle" .. i] = pnl:getChild("title")
    self.widgets["sliderLeftBtn" .. i] = pnl:getChild("leftBtn")
    self.widgets["sliderRightBtn" .. i] = pnl:getChild("rightBtn")
    self.widgets["slider" .. i] = pnl:getChild("slider")
    self.widgets["slider" .. i]:setMouseWheelEnabled(false)
    self.widgets["sliderValue" .. i] = pnl:getChild("value")
  end
end
