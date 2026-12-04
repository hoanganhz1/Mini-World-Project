local importFromMapAutoGen = Class("importFromMapAutoGen", ClassList.MiniUICommonNodeClass)
local importFromMapCtrl, importFromMapModel, importFromMapView = GetInst("MiniUIManager"):GetMVC("importFromMapAutoGen")

function importFromMapAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("importFromMapAutoGen", {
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

function importFromMapAutoGen:onShow()
  self.ctrl:Refresh()
end

function importFromMapAutoGen:onHide()
  self.ctrl:Reset()
end

function importFromMapAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function importFromMapCtrl:RegisterUIEvents()
  self.view.widgets.detailClose:addEventListener(UIEventType_Click, function(context)
    if self.DetailCloseClick then
      self:DetailCloseClick(context)
    end
  end)
  self.view.widgets.detailClearInputBtn:addEventListener(UIEventType_Click, function(context)
    if self.DetailClearInputBtnClick then
      self:DetailClearInputBtnClick(context)
    end
  end)
  self.view.widgets.detailSearchBtn:addEventListener(UIEventType_Click, function(context)
    if self.DetailSearchBtnClick then
      self:DetailSearchBtnClick(context)
    end
  end)
  self.view.widgets.detailBtnQuary:addEventListener(UIEventType_Click, function(context)
    if self.DetailBtnQuaryClick then
      self:DetailBtnQuaryClick(context)
    end
  end)
  self.view.widgets.detailLeftList:addEventListener(UIEventType_ClickItem, function(context)
    if self.DetailLeftListClickItem then
      self:DetailLeftListClickItem(context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.detailLeftList, "GList.itemRenderer", function(comp, idx, obj)
    if self.DetailLeftListItemRenderer then
      self:DetailLeftListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.detailRightList:addEventListener(UIEventType_ClickItem, function(context)
    if self.DetailRightListClickItem then
      self:DetailRightListClickItem(context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.detailRightList, "GList.itemRenderer", function(comp, idx, obj)
    if self.DetailRightListItemRenderer then
      self:DetailRightListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.detailChooseMapBtn:addEventListener(UIEventType_Click, function(context)
    if self.DetailChooseMapBtnClick then
      self:DetailChooseMapBtnClick(context)
    end
  end)
  self.view.widgets.detailMapllistList:addEventListener(UIEventType_ClickItem, function(context)
    if self.DetailMapllistListClickItem then
      self:DetailMapllistListClickItem(context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.detailMapllistList, "GList.itemRenderer", function(comp, idx, obj)
    if self.DetailMapllistListItemRenderer then
      self:DetailMapllistListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.mask:addEventListener(UIEventType_Click, function(context)
    self:ClickMask()
  end)
  self.view.widgets.inputBar:addEventListener(UIEventType_LostFocus, function(context)
    self:RefreshInputUI(context)
  end, 101)
  self.view.widgets.inputBar:addEventListener(UIEventType_KeyReturn, function(context)
    self:DetailSearchBtnClick(context)
  end)
  self.view.root:addEventListener(UIEventType_RollOver, function(context)
    context:stopPropagation()
  end, 101)
  self.view.root:addEventListener(UIEventType_RollOut, function(context)
    context:stopPropagation()
  end, 101)
end

function importFromMapView:GetHandleNodes()
  self.widgets = {}
  self.widgets.detailClose = self.root:getChildByPath("detail.close")
  self.widgets.detailClearInputBtn = self.root:getChildByPath("detail.clearInputBtn")
  self.widgets.detailSearchBtn = self.root:getChildByPath("detail.searchBtn")
  self.widgets.detailBtnQuary = self.root:getChildByPath("detail.btnQuary")
  self.widgets.detailLeftList = self.root:getChildByPath("detail.leftList")
  self.widgets.detailRightList = self.root:getChildByPath("detail.rightList")
  self.widgets.detailChooseMapBtn = self.root:getChildByPath("detail.chooseMapBtn")
  self.widgets.detailMapllistList = self.root:getChildByPath("detail.mapllist.list")
  self.widgets.inputBar = self.root:getChildByPath("detail.inputBar")
  setNeedFilterText(self.widgets.inputBar)
  self.widgets.mapNameText = self.root:getChildByPath("detail.mapNameText")
  self.widgets.mask = self.root:getChildByPath("detail.mask")
  self.widgets.detailMapllist = self.root:getChildByPath("detail.mapllist")
end
