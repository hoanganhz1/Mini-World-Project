local CreateTeamUiAutoGen = Class("CreateTeamUiAutoGen", ClassList.MiniUICommonNodeClass)
local CreateTeamUiCtrl, CreateTeamUiModel, CreateTeamUiView = GetInst("MiniUIManager"):GetMVC("CreateTeamUiAutoGen")

function CreateTeamUiAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateTeamUiAutoGen", {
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

function CreateTeamUiAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateTeamUiAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateTeamUiAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateTeamUiCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_backBtn, UIEventType_Click, function(obj, context)
    if self.CUi_backBtnClick then
      self:CUi_backBtnClick(obj, context)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_publicBtn, UIEventType_Click, function(obj, context)
    if self.CUi_publicBtnClick then
      self:CUi_publicBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_createBtn, UIEventType_Click, function(obj, context)
    if self.CUi_createBtnClick then
      self:CUi_createBtnClick(obj, context)
    end
  end)
end

function CreateTeamUiView:GetHandleNodes()
  self.widgets = {}
  self.widgets.cUi_backBtn = self.root:getChild("cUi_backBtn")
  self.widgets.cUi_tabBtn1 = self.root:getChild("cUi_tabBtn1")
  self.widgets.cUi_tabBtn2 = self.root:getChild("cUi_tabBtn2")
  self.widgets.cUi_tabBtn3 = self.root:getChild("cUi_tabBtn3")
  self.widgets.cUi_tabBtn4 = self.root:getChild("cUi_tabBtn4")
  self.widgets.cUi_tabBtn5 = self.root:getChild("cUi_tabBtn5")
  self.widgets.cUi_publicBtn = self.root:getChild("cUi_publicBtn")
  self.widgets.cUi_createBtn = self.root:getChild("cUi_createBtn")
  self.widgets.cUi_tabctr = self.root:getController("tab")
  self.widgets.cUi_teamName = self.root:getChild("cUi_teamName")
end
