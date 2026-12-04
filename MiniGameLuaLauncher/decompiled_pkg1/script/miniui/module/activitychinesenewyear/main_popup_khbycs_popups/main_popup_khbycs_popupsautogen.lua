local main_popup_khbycs_popupsAutoGen = Class("main_popup_khbycs_popupsAutoGen", ClassList.MiniUICommonNodeClass)
local main_popup_khbycs_popupsCtrl, main_popup_khbycs_popupsModel, main_popup_khbycs_popupsView = GetInst("MiniUIManager"):GetMVC("main_popup_khbycs_popupsAutoGen")

function main_popup_khbycs_popupsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_popup_khbycs_popupsAutoGen", {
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

function main_popup_khbycs_popupsAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_popup_khbycs_popupsAutoGen:onHide()
  self.ctrl:Reset()
end

function main_popup_khbycs_popupsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_popup_khbycs_popupsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_receive1, UIEventType_Click, function(obj, context)
    if self.Btn_receive1Click then
      self:Btn_receive1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_receive2, UIEventType_Click, function(obj, context)
    if self.Btn_receive2Click then
      self:Btn_receive2Click(obj, context)
    end
  end)
end

function main_popup_khbycs_popupsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_receive1 = self.root:getChild("btn_receive1")
  self.widgets.btn_receive2 = self.root:getChild("btn_receive2")
end
