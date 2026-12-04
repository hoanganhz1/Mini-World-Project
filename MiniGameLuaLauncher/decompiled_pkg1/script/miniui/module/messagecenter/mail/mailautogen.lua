local MailAutoGen = Class("MailAutoGen", ClassList.MiniUICommonNodeClass)
local MailCtrl, MailModel, MailView = GetInst("MiniUIManager"):GetMVC("MailAutoGen")

function MailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MailAutoGen", {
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

function MailAutoGen:onShow()
  self.ctrl:Refresh()
end

function MailAutoGen:onHide()
  self.ctrl:Reset()
end

function MailAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listview_mail, UIEventType_ClickItem, function(obj, context)
    if self.Listview_mailTabOnItemClick then
      self:Listview_mailTabOnItemClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listview_mail, "GList.itemRenderer", function(comp, idx, obj)
    if self.Listview_mailItemRenderer then
      self:Listview_mailItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listview_mail, UIEventType_PullUpRelease, function(obj, context)
    if self.MailListPullUpRelease then
      self:MailListPullUpRelease(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listview_mail, UIEventType_PullDownRelease, function(obj, context)
    if self.MailListPullDownRelease then
      self:MailListPullDownRelease(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_oneKeyTake, UIEventType_Click, function(obj, context)
    if self.Btn_oneKeyTakeClick then
      self:Btn_oneKeyTakeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_oneKeyRead, UIEventType_Click, function(obj, context)
    if self.Btn_oneKeyReadClick then
      self:Btn_oneKeyReadClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_oneKeyDel, UIEventType_Click, function(obj, context)
    if self.Btn_oneKeyDelClick then
      self:Btn_oneKeyDelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tabSystem, UIEventType_Click, function(obj, context)
    if self.Btn_tabSystemClick then
      self:Btn_tabSystemClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tabFriend, UIEventType_Click, function(obj, context)
    if self.Btn_tabFriendClick then
      self:Btn_tabFriendClick(obj, context)
    end
  end)
end

function MailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.listview_mail = self.root:getChild("listview_mail")
  self.widgets.btn_oneKeyTake = self.root:getChild("btn_oneKeyTake")
  self.widgets.btn_oneKeyRead = self.root:getChild("btn_oneKeyRead")
  self.widgets.btn_oneKeyDel = self.root:getChild("btn_oneKeyDel")
  self.widgets.btn_tabSystem = self.root:getChild("btnTab_system")
  self.widgets.btn_tabFriend = self.root:getChild("btnTab_friend")
end
