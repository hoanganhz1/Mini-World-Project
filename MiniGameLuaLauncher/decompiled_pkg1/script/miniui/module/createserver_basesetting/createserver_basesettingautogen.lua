local CreateServer_BaseSettingAutoGen = Class("CreateServer_BaseSettingAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServer_BaseSettingCtrl, CreateServer_BaseSettingModel, CreateServer_BaseSettingView = GetInst("MiniUIManager"):GetMVC("CreateServer_BaseSettingAutoGen")

function CreateServer_BaseSettingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServer_BaseSettingAutoGen", {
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

function CreateServer_BaseSettingAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServer_BaseSettingAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServer_BaseSettingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServer_BaseSettingCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.check, UIEventType_Click, function(obj, context)
    if self.CheckClick then
      self:CheckClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_showpw, UIEventType_Click, function(obj, context)
    if self.Btn_showpwClick then
      self:Btn_showpwClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.friendcheck, UIEventType_Click, function(obj, context)
    if self.FriendcheckClick then
      self:FriendcheckClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.whitelistcheck, UIEventType_Click, function(obj, context)
    if self.WhitelistcheckClick then
      self:WhitelistcheckClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_save, UIEventType_Click, function(obj, context)
    if self.Btn_saveClick then
      self:Btn_saveClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.servername, UIEventType_TextChange, function(obj, context)
    if self.Input_ServerName_TextChange then
      self:Input_ServerName_TextChange(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.servername, UIEventType_LostFocus, function(obj, context)
    if self.Input_ServerName_LostFocus then
      self:Input_ServerName_LostFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.serverdesc, UIEventType_TextChange, function(obj, context)
    if self.Input_ServerDesc_TextChange then
      self:Input_ServerDesc_TextChange(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.serverdesc, UIEventType_LostFocus, function(obj, context)
    if self.Input_ServerDesc_LostFocus then
      self:Input_ServerDesc_LostFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_password, UIEventType_LostFocus, function(obj, context)
    if self.Input_Password_LostFocus then
      self:Input_Password_LostFocus(obj, context)
    end
  end)
end

function CreateServer_BaseSettingView:GetHandleNodes()
  self.widgets = {}
  self.widgets.check = self.root:getChild("check")
  self.widgets.btn_showpw = self.root:getChild("btn_showpw")
  self.widgets.friendcheck = self.root:getChild("friendcheck")
  self.widgets.whitelistcheck = self.root:getChild("whitelistcheck")
  self.widgets.btn_save = self.root:getChild("btn_save")
  self.widgets.servername = self.root:getChild("inputname")
  self.widgets.serverdesc = self.root:getChild("inputdesc")
  self.widgets.input_password = self.root:getChild("inputpw")
end
