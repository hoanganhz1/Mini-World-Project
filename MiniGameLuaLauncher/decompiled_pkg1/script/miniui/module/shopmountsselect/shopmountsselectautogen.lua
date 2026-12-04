local shopMountsSelectAutoGen = Class("shopMountsSelectAutoGen", ClassList.MiniUICommonNodeClass)
local shopMountsSelectCtrl, shopMountsSelectModel, shopMountsSelectView = GetInst("MiniUIManager"):GetMVC("shopMountsSelectAutoGen")

function shopMountsSelectAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("shopMountsSelectAutoGen", {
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

function shopMountsSelectAutoGen:onShow()
  self.ctrl:Refresh()
end

function shopMountsSelectAutoGen:onHide()
  self.ctrl:Reset()
end

function shopMountsSelectAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function shopMountsSelectCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.okBtn, UIEventType_Click, function(obj, context)
    if self.OkBtnClick then
      self:OkBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fream_selectMountsList, UIEventType_ClickItem, function(obj, context)
    if self.Fream_selectMountsListClickItem then
      self:Fream_selectMountsListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.fream_selectMountsList, "GList.itemRenderer", function(comp, idx, obj)
    if self.Fream_selectMountsListItemRenderer then
      self:Fream_selectMountsListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fream_selectFream_sortBtn_selectNum, UIEventType_Click, function(obj, context)
    if self.Fream_selectFream_sortBtn_selectNumClick then
      self:Fream_selectFream_sortBtn_selectNumClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fream_selectFream_sortBtn_selectTime, UIEventType_Click, function(obj, context)
    if self.Fream_selectFream_sortBtn_selectTimeClick then
      self:Fream_selectFream_sortBtn_selectTimeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fream_selectBtn_showSort, UIEventType_Click, function(obj, context)
    if self.Fream_selectBtn_showSortClick then
      self:Fream_selectBtn_showSortClick(obj, context)
    end
  end)
end

function shopMountsSelectView:GetHandleNodes()
  self.widgets = {}
  self.widgets.okBtn = self.root:getChild("okBtn")
  self.widgets.fream_selectMountsList = self.root:getChildByPath("fream_select.mountsList")
  self.widgets.fream_selectFream_sortBtn_selectNum = self.root:getChildByPath("fream_select.fream_sort.btn_selectNum")
  self.widgets.fream_selectFream_sortBtn_selectTime = self.root:getChildByPath("fream_select.fream_sort.btn_selectTime")
  self.widgets.fream_selectBtn_showSort = self.root:getChildByPath("fream_select.btn_showSort")
end
