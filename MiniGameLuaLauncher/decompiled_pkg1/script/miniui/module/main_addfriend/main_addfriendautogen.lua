local main_addfriendAutoGen = Class("main_addfriendAutoGen", ClassList.MiniUICommonNodeClass)
local main_addfriendCtrl, main_addfriendModel, main_addfriendView = GetInst("MiniUIManager"):GetMVC("main_addfriendAutoGen")

function main_addfriendAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_addfriendAutoGen", {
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

function main_addfriendAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_addfriendAutoGen:onHide()
  self.ctrl:Reset()
end

function main_addfriendAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_addfriendCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_agree, UIEventType_Click, function(obj, context)
    if self.Btn_agreeClick then
      self:Btn_agreeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_ignore, UIEventType_Click, function(obj, context)
    if self.Btn_ignoreClick then
      self:Btn_ignoreClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_check, UIEventType_Click, function(obj, context)
    if self.Btn_checkClick then
      self:Btn_checkClick(obj, context)
    end
  end)
end

function main_addfriendView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_agree = self.root:getChild("btn_agree")
  self.widgets.btn_ignore = self.root:getChild("btn_ignore")
  self.widgets.btn_check = self.root:getChild("btn_check")
end
