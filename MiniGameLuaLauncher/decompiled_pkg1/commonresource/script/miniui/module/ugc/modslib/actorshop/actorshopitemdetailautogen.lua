local ActorShopItemDetailAutoGen = ClassEx("ActorShopItemDetailAutoGen", ClassList.MiniUICommonNodeClass)
local ActorShopItemDetailCtrl, ActorShopItemDetailModel, ActorShopItemDetailView = GetInst("MiniUIManager"):GetMVC("ActorShopItemDetailAutoGen")

function ActorShopItemDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ActorShopItemDetailAutoGen", {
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
  self.enableEscapeClose = true
end

function ActorShopItemDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function ActorShopItemDetailAutoGen:onHide()
  self.ctrl:Reset()
end

function ActorShopItemDetailAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ActorShopItemDetailAutoGen:onAccelKey_Escape()
  self.ctrl:CloseBtnClicked()
end

function ActorShopItemDetailCtrl:RegisterUIEvents()
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  for i = 1, self.define.config.SliderPnlCount do
    if self.view.widgets["sliderPnl_" .. i] then
      self.view.widgets["sliderLeftBtn_" .. i]:addEventListener(UIEventType_Click, function(context)
        if self.SliderLeftBtnClicked then
          self:SliderLeftBtnClicked(i)
        end
      end)
      self.view.widgets["sliderRightBtn_" .. i]:addEventListener(UIEventType_Click, function(context)
        if self.SliderRightBtnClicked then
          self:SliderRightBtnClicked(i)
        end
      end)
      self.view.widgets["slider_" .. i]:addEventListener(UIEventType_Changed, function(context)
        if self.SliderRightBtnClicked then
          self:SliderValueChanged(i)
        end
      end)
    end
  end
  for i = 1, self.define.config.SelectIconCount do
    if self.view.widgets["selectIconNode_" .. i] then
      self.view.widgets["selectIconLeftBtn_" .. i]:addEventListener(UIEventType_Click, function(context)
        if self.SelBtnNumLeftBtnClicked then
          self:SelBtnNumLeftBtnClicked(i)
        end
      end)
      self.view.widgets["selectIconRightBtn_" .. i]:addEventListener(UIEventType_Click, function(context)
        if self.SelBtnNumRightBtnClicked then
          self:SelBtnNumRightBtnClicked(i)
        end
      end)
      self.view.widgets["selectIconBtn_" .. i]:addEventListener(UIEventType_Click, function(context)
        if self.SelBtnClicked then
          self:SelBtnClicked(i)
        end
      end)
      self.view.widgets["selectIconDelBtn_" .. i]:addEventListener(UIEventType_Click, function(context)
        if self.SelBtnDelBtnClicked then
          self:SelBtnDelBtnClicked(context, i)
        end
      end)
    end
  end
  for i = 1, self.define.config.SwitchPnlCount do
    if self.view.widgets["switchPnl_" .. i] then
      self.view.widgets["switchBtn_" .. i]:addEventListener(UIEventType_Click, function(context)
        if self.SwitchBtnClicked then
          self:SwitchBtnClicked(i)
        end
      end)
      self.view.widgets["switchTitleBtn_" .. i]:addEventListener(UIEventType_Click, function(context)
        if self.SwitchTitleBtnClicked then
          self:SwitchTitleBtnClicked(i)
        end
      end)
    end
  end
  self.view.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    if self.OkBtnClicked then
      self:OkBtnClicked()
    end
  end)
  self.view.widgets.delBtn:addEventListener(UIEventType_Click, function(context)
    if self.DelBtnClicked then
      self:DelBtnClicked()
    end
  end)
  self.view.widgets.tipsMask:addEventListener(UIEventType_Click, function(context)
    if self.TipsMaskClicked then
      self:TipsMaskClicked()
    end
  end)
end

function ActorShopItemDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  local main = self.widgets.main
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.title = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("btn")
  self.widgets.leftNode = main:getChild("leftNode")
  local leftNode = self.widgets.leftNode
  self.widgets.infoIcon = leftNode:getChild("icon")
  self.widgets.infoTitle = leftNode:getChild("title")
  self.widgets.infoDesc = leftNode:getChild("desc")
  self.widgets.itemIcon1 = leftNode:getChild("itemIcon1")
  self.widgets.itemIcon1:setIcon("items/icon14001.png")
  self.widgets.itemDesc1 = leftNode:getChild("itemDesc1")
  self.widgets.itemIcon2 = leftNode:getChild("itemIcon2")
  self.widgets.itemDesc2 = leftNode:getChild("itemDesc2")
  self.widgets.itemIcon3 = leftNode:getChild("itemIcon3")
  self.widgets.itemDesc3 = leftNode:getChild("itemDesc3")
  self.widgets.rightNode = main:getChild("rightNode")
  local rightNode = self.widgets.rightNode
  local titleStr = {
    GetS(21712),
    GetS(21717)
  }
  for i = 1, self.define.config.TitlePnlCount do
    self.widgets["titlePnl_" .. i] = rightNode:getChild("titlePnl_" .. i)
    self.widgets["detailTitle_" .. i] = self.widgets["titlePnl_" .. i]:getChild("title")
    self.widgets["detailTitle_" .. i]:setText(titleStr[i])
  end
  for i = 1, self.define.config.SliderPnlCount do
    local sliderPnl = rightNode:getChild("sliderPnl_" .. i)
    self.widgets["sliderPnl_" .. i] = sliderPnl
    self.widgets["slider_" .. i] = sliderPnl:getChild("slider")
    self.widgets["slider_" .. i]:setMouseWheelEnabled(false)
    self.widgets["sliderTitle_" .. i] = sliderPnl:getChild("title")
    self.widgets["sliderLeftBtn_" .. i] = sliderPnl:getChild("leftBtn")
    self.widgets["sliderRightBtn_" .. i] = sliderPnl:getChild("rightBtn")
    self.widgets["sliderValue_" .. i] = sliderPnl:getChild("value")
  end
  self.widgets.selectIconPnl = rightNode:getChild("selectIconPnl")
  for i = 1, self.define.config.SelectIconCount do
    local selectIconNode = self.widgets.selectIconPnl:getChild("selectNode_" .. i)
    self.widgets["selectIconNode_" .. i] = selectIconNode
    self.widgets["selectIconTxt_" .. i] = selectIconNode:getChild("txt")
    self.widgets["selectIconLeftBtn_" .. i] = selectIconNode:getChild("leftBtn")
    self.widgets["selectIconRightBtn_" .. i] = selectIconNode:getChild("rightBtn")
    local btn = selectIconNode:getChild("btn")
    self.widgets["selectIconBtn_" .. i] = btn
    self.widgets["selectIconSetIcon_" .. i] = btn:getChild("icon")
    self.widgets["selectIconAddIcon_" .. i] = btn:getChild("addIcon")
    self.widgets["selectIconDelBtn_" .. i] = btn:getChild("delBtn")
  end
  local switchTitleStr = {
    GetS(21641),
    GetS(21717)
  }
  for i = 1, self.define.config.SwitchPnlCount do
    local switchPnl = rightNode:getChild("switchPnl_" .. i)
    self.widgets["switchPnl_" .. i] = switchPnl
    self.widgets["switchTitleBtn_" .. i] = switchPnl:getChild("titleBtn")
    self.widgets["switchTitle_" .. i] = self.widgets["switchTitleBtn_" .. i]:getChild("title")
    self.widgets["switchTitle_" .. i]:setText(GenerateUBBStr(switchTitleStr[i]))
    self.widgets["switchUnderlineTitle_" .. i] = self.widgets["switchTitleBtn_" .. i]:getChild("underlineTitle")
    self.widgets["switchUnderlineTitle_" .. i]:setText(GenerateUBBStr(switchTitleStr[i]))
    if i == 1 then
      self.widgets["switchTitle_" .. i]:setVisible(false)
      self.widgets["switchUnderlineTitle_" .. i]:setVisible(true)
    end
    self.widgets["switchBtn_" .. i] = switchPnl:getChild("btn")
  end
  self.widgets.switchTips = rightNode:getChild("switchTips")
  self.widgets.switchTipsTxt = self.widgets.switchTips:getChild("txt")
  self.widgets.okBtn = main:getChild("okBtn")
  self.widgets.delBtn = main:getChild("delBtn")
  self.widgets.tipsMask = self.root:getChild("tipsMask")
end
