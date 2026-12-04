local CreateServer_ManagementAutoGen = Class("CreateServer_ManagementAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServer_ManagementCtrl, CreateServer_ManagementModel, CreateServer_ManagementView = GetInst("MiniUIManager"):GetMVC("CreateServer_ManagementAutoGen")

function CreateServer_ManagementAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServer_ManagementAutoGen", {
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

function CreateServer_ManagementAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServer_ManagementAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServer_ManagementAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServer_ManagementCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_serverinfo, UIEventType_Click, function(obj, context)
    if self.Btn_serverinfoClick then
      self:Btn_serverinfoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_basesetting, UIEventType_Click, function(obj, context)
    if self.Btn_basesettingClick then
      self:Btn_basesettingClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_playersetting, UIEventType_Click, function(obj, context)
    if self.Btn_playersettingClick then
      self:Btn_playersettingClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_backup, UIEventType_Click, function(obj, context)
    if self.Btn_backupClick then
      self:Btn_backupClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_status, UIEventType_Click, function(obj, context)
    if self.Btn_statusClick then
      self:Btn_statusClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function CreateServer_ManagementView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_serverinfo = self.root:getChild("btn_serverinfo")
  self.widgets.btn_basesetting = self.root:getChild("btn_basesetting")
  self.widgets.btn_playersetting = self.root:getChild("btn_playersetting")
  self.widgets.btn_backup = self.root:getChild("btn_backup")
  self.widgets.btn_status = self.root:getChild("btn_status")
  self.widgets.btn_close = self.root:getChild("btn_close")
end
