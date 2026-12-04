local ChooseMapAutoGen = Class("ChooseMapAutoGen", ClassList.MiniUICommonNodeClass)
local ChooseMapCtrl, ChooseMapModel, ChooseMapView = GetInst("MiniUIManager"):GetMVC("ChooseMapAutoGen")

function ChooseMapAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ChooseMapAutoGen", {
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

function ChooseMapAutoGen:onShow()
  self.ctrl:Refresh()
end

function ChooseMapAutoGen:onHide()
  self.ctrl:Reset()
end

function ChooseMapAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ChooseMapCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapList, UIEventType_ClickItem, function(obj, context)
    if self.MapListClickItem then
      self:MapListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mapList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MapListItemRenderer then
      self:MapListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.saveBtn, UIEventType_Click, function(obj, context)
    if self.SaveBtnClick then
      self:SaveBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.backBtn, UIEventType_Click, function(obj, context)
    if self.BackBtnClick then
      self:BackBtnClick(obj, context)
    end
  end)
end

function ChooseMapView:GetHandleNodes()
  self.widgets = {}
  self.widgets.title = self.root:getChildByPath("mainframe.m2_title")
  self.widgets.mapList = self.root:getChildByPath("mainframe.m2_mapList")
  self.widgets.saveBtn = self.root:getChildByPath("mainframe.m2_saveBtn")
  self.widgets.backBtn = self.root:getChildByPath("mainframe.m2_backBtn")
end
