local SimpleCreateTeamBoxAutoGen = Class("SimpleCreateTeamBoxAutoGen", ClassList.MiniUICommonNodeClass)
local SimpleCreateTeamBoxCtrl, SimpleCreateTeamBoxModel, SimpleCreateTeamBoxView = GetInst("MiniUIManager"):GetMVC("SimpleCreateTeamBoxAutoGen")

function SimpleCreateTeamBoxAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SimpleCreateTeamBoxAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:GetHandleControllers()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function SimpleCreateTeamBoxAutoGen:onShow()
  self.ctrl:Refresh()
end

function SimpleCreateTeamBoxAutoGen:onHide()
  self.ctrl:Reset()
end

function SimpleCreateTeamBoxAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SimpleCreateTeamBoxCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonClose, UIEventType_Click, function(obj, context)
    if self.ButtonCloseClick then
      self:ButtonCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonCancel, UIEventType_Click, function(obj, context)
    if self.ButtonCancelClick then
      self:ButtonCancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonSure, UIEventType_Click, function(obj, context)
    if self.ButtonSureClick then
      self:ButtonSureClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_tabBtn1, UIEventType_Click, function(obj, context)
    if self.CUi_tabBtn1Click then
      self:CUi_tabBtn1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_tabBtn2, UIEventType_Click, function(obj, context)
    if self.CUi_tabBtn2Click then
      self:CUi_tabBtn2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_tabBtn3, UIEventType_Click, function(obj, context)
    if self.CUi_tabBtn3Click then
      self:CUi_tabBtn3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_tabBtn4, UIEventType_Click, function(obj, context)
    if self.CUi_tabBtn4Click then
      self:CUi_tabBtn4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_tabBtn5, UIEventType_Click, function(obj, context)
    if self.CUi_tabBtn5Click then
      self:CUi_tabBtn5Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.comboGameType, UIEventType_Click, function(obj, context)
    if self.ComboGameTypeClick then
      self:ComboGameTypeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.comboGameType, UIEventType_Changed, function(obj, context)
    if self.ComboGameTypeChanged then
      self:ComboGameTypeChanged(obj, context)
    end
  end)
end

function SimpleCreateTeamBoxView:GetHandleNodes()
  self.widgets = {}
  self.widgets.buttonClose = self.root:getChild("m2_buttonClose")
  self.widgets.buttonCancel = self.root:getChild("m2_buttonCancel")
  self.widgets.buttonSure = self.root:getChild("m2_buttonSure")
  self.widgets.cUi_tabBtn1 = self.root:getChild("cUi_tabBtn1")
  self.widgets.cUi_tabBtn2 = self.root:getChild("cUi_tabBtn2")
  self.widgets.cUi_tabBtn3 = self.root:getChild("cUi_tabBtn3")
  self.widgets.cUi_tabBtn4 = self.root:getChild("cUi_tabBtn4")
  self.widgets.cUi_tabBtn5 = self.root:getChild("cUi_tabBtn5")
  self.widgets.comboGameType = self.root:getChild("m2_comboGameType")
end

function SimpleCreateTeamBoxCtrl:GetHandleControllers()
  local controllers = {}
  controllers.tab = self.view.root:getController("tab")
  self.controllers = controllers
  self.view.controllers = controllers
end
