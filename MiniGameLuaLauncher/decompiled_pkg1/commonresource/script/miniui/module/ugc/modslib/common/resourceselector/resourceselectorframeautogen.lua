local ResourceSelectorFrameAutoGen = ClassEx("ResourceSelectorFrameAutoGen", ClassList.MiniUICommonNodeClass)
local ResourceSelectorFrameCtrl, ResourceSelectorFrameModel, ResourceSelectorFrameView = GetInst("MiniUIManager"):GetMVC("ResourceSelectorFrameAutoGen")

function ResourceSelectorFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResourceSelectorFrameAutoGen", {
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

function ResourceSelectorFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResourceSelectorFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function ResourceSelectorFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResourceSelectorFrameAutoGen:onAccelKey_Escape()
  self.ctrl:CloseBtnClicked()
end

function ResourceSelectorFrameCtrl:RegisterUIEvents()
  self.view.widgets.mask:addEventListener(UIEventType_Click, function(context)
    if self.OnBgMaskClicked then
      self:OnBgMaskClicked()
    end
  end)
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.view.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    if self.OKBtnClicked then
      self:OKBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.TabListItemRenderer then
      self.view:TabListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.tabList:addEventListener(UIEventType_ClickItem, function(context)
    if self.TabListClickItem then
      self:TabListClickItem(context)
    end
  end)
  self.view.widgets.tabList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.TabListClickItem then
      self:TabListClickItem(context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.ListItemRenderer then
      self.view:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.itemList:addEventListener(UIEventType_ClickItem, function(context)
    if self.ItemListClickItem then
      self:ItemListClickItem(context)
    end
  end)
  self.view.widgets.itemList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.ItemListClickItem then
      self:ItemListClickItem(context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.resultList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.ResultListItemRenderer then
      self.view:ResultListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.resultList:addEventListener(UIEventType_ClickItem, function(context)
    if self.ResultListClickItem then
      self:ResultListClickItem(context)
    end
  end)
  self.view.widgets.resultList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.ResultListClickItem then
      self:ResultListClickItem(context)
    end
  end)
  self.view.widgets.searchBtn:addEventListener(UIEventType_Click, function(context)
    if self.SearchBtnClicked then
      self:SearchBtnClicked()
    end
  end)
  self.view.widgets.searchIlb:addEventListener(UIEventType_LostFocus, function(context)
    if self.SearchIlbLostFocus then
      self:SearchIlbLostFocus(context)
    end
  end)
  self.view.widgets.searchIlb:addEventListener(UIEventType_KeyReturn, function(context)
    if self.SearchIlbKeyReturn then
      self:SearchIlbKeyReturn(context)
    end
  end)
  self.view.widgets.searchIlb:addEventListener(UIEventType_TextChange, function(context)
    if self.SearchIlbTextChange then
      self:SearchIlbTextChange(context)
    end
  end)
  self.view.widgets.backBtn:addEventListener(UIEventType_Click, function(context)
    if self.SearchBackBtnClicked then
      self:SearchBackBtnClicked()
    end
  end)
end

function ResourceSelectorFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  local main = self.widgets.main
  self.mainController = main:getController("c1")
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.titleTxt = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("btn")
  self.widgets.tabList = main:getChild("tabList")
  self.widgets.itemList = main:getChild("itemList")
  self.widgets.okBtn = main:getChild("okBtn")
  self.widgets.searchNode = main:getChild("searchNode")
  self.widgets.searchBtn = self.widgets.searchNode:getChild("searchBtn")
  self.widgets.searchIlb = self.widgets.searchNode:getChild("ilb")
  self.widgets.infoNode = main:getChild("infoNode")
  local infoNode = self.widgets.infoNode
  self.widgets.infoIcon = infoNode:getChild("icon")
  self.widgets.infoName = infoNode:getChild("name")
  self.widgets.infoDesc = infoNode:getChild("desc")
  self.widgets.resultNode = main:getChild("resultNode")
  local resultNode = self.widgets.resultNode
  self.widgets.resultTitle = resultNode:getChild("resultTitle")
  self.widgets.backBtn = resultNode:getChild("backBtn")
  self.widgets.resultList = resultNode:getChild("resultList")
  self.widgets.nullImg = resultNode:getChild("nullImg")
  self.widgets.nullTitle = resultNode:getChild("nullTitle")
end
