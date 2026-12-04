local SelectRaceAutoGen = Class("SelectRaceAutoGen", ClassList.MiniUICommonNodeClass)
local SelectRaceCtrl, SelectRaceModel, SelectRaceView = GetInst("MiniUIManager"):GetMVC("SelectRaceAutoGen")

function SelectRaceAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SelectRaceAutoGen", {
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

function SelectRaceAutoGen:onShow()
  self.ctrl:Refresh()
end

function SelectRaceAutoGen:onHide()
  self.ctrl:Reset()
end

function SelectRaceAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SelectRaceCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.ConfirmBtnClick then
      self:ConfirmBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.raceList, UIEventType_ClickItem, function(obj, context)
    if self.RaceListClickItem then
      self:RaceListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.raceList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RaceListItemRenderer then
      self:RaceListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.traceList, UIEventType_ClickItem, function(obj, context)
    if self.TraceListClickItem then
      self:TraceListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.traceList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TraceListItemRenderer then
      self:TraceListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.workimgList, UIEventType_ClickItem, function(obj, context)
    if self.WorkimgListClickItem then
      self:WorkimgListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.workimgList, "GList.itemRenderer", function(comp, idx, obj)
    if self.WorkimgListItemRenderer then
      self:WorkimgListItemRenderer(comp, idx, obj)
    end
  end)
end

function SelectRaceView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("m2_closeBtn")
  self.widgets.confirmBtn = self.root:getChild("m2_confirmBtn")
  self.widgets.traceCtrl = self.root:getChild("panel"):getController("m2_traceCtrl")
  self.widgets.workimgCtrl = self.root:getChild("panel"):getController("m2_workimgCtrl")
  self.widgets.raceRowCtrl = self.root:getChild("panel"):getController("m2_raceRowCtrl")
  self.widgets.raceList = self.root:getChildByPath("panel.m2_raceList")
  self.widgets.traceList = self.root:getChildByPath("panel.m2_traceList")
  self.widgets.worksNum = self.root:getChildByPath("panel.m2_worksNum")
  self.widgets.workimgList = self.root:getChildByPath("panel.m2_workimgList")
  self.widgets.worksDescInput = self.root:getChildByPath("panel.m2_worksDescInput")
  self.widgets.descInputTips = self.root:getChildByPath("panel.m2_descInputTips")
  self.widgets.desNumLbl = self.root:getChildByPath("panel.m2_desNumLbl")
  self.widgets.qqNumInput = self.root:getChildByPath("panel.m2_qqNumInput")
  self.widgets.qqInputTips = self.root:getChildByPath("panel.m2_qqInputTips")
end
