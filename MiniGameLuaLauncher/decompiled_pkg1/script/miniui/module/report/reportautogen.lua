local ReportAutoGen = Class("ReportAutoGen", ClassList.MiniUICommonNodeClass)
local ReportCtrl, ReportModel, ReportView = GetInst("MiniUIManager"):GetMVC("ReportAutoGen")

function ReportAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ReportAutoGen", {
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

function ReportAutoGen:onShow()
  self.ctrl:Refresh()
end

function ReportAutoGen:onHide()
  self.ctrl:Reset()
end

function ReportAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ReportCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.top_titleBtn, UIEventType_Click, function(obj, context)
    if self.Top_titleBtnClick then
      self:Top_titleBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.top_titleN16, UIEventType_Click, function(obj, context)
    if self.Top_titleN16Click then
      self:Top_titleN16Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_ok, UIEventType_Click, function(obj, context)
    if self.Btn_okClick then
      self:Btn_okClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close02, UIEventType_Click, function(obj, context)
    if self.Btn_close02Click then
      self:Btn_close02Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_pre, UIEventType_Click, function(obj, context)
    if self.Btn_preClick then
      self:Btn_preClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel, UIEventType_Click, function(obj, context)
    if self.Btn_cancelClick then
      self:Btn_cancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_next, UIEventType_Click, function(obj, context)
    if self.Btn_nextClick then
      self:Btn_nextClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_empty_takephoto, UIEventType_Click, function(obj, context)
    if self.Btn_takephoto_Click then
      self:Btn_takephoto_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_takephoto, UIEventType_Click, function(obj, context)
    if self.Btn_takephoto_Click then
      self:Btn_takephoto_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_get_map_id_close, UIEventType_Click, function(obj, context)
    if self.Btn_GetMapIdCloseClick then
      self:Btn_GetMapIdCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_get_map_id_tip, UIEventType_Click, function(obj, context)
    if self.Btn_GetMapIdTipClick then
      self:Btn_GetMapIdTipClick(obj, context)
    end
  end)
end

function ReportView:GetHandleNodes()
  self.widgets = {}
  self.widgets.top_titleBtn = self.root:getChildByPath("top_title.btn")
  self.widgets.top_titleN16 = self.root:getChildByPath("top_title.n16")
  self.widgets.btn_ok = self.root:getChild("btn_ok")
  self.widgets.btn_close = self.root:getChildByPath("top_title.btn")
  self.widgets.btn_close02 = self.root:getChild("btn_close02")
  self.widgets.btn_pre = self.root:getChild("btn_pre")
  self.widgets.btn_cancel = self.root:getChild("btn_cancel")
  self.widgets.btn_next = self.root:getChild("btn_next")
  self.widgets.btn_empty_takephoto = self.root:getChild("btn_empty_takephoto")
  self.widgets.btn_takephoto = self.root:getChild("btn_takephoto")
  self.widgets.btn_get_map_id_close = self.root:getChild("map_detail_get_map_id_btn_close")
  self.widgets.btn_get_map_id_tip = self.root:getChild("map_detail_btn_get_map_id")
end

return ReportAutoGen
