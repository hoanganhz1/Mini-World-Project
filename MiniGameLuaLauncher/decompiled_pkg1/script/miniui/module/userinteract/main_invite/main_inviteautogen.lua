local main_inviteAutoGen = Class("main_inviteAutoGen", ClassList.MiniUICommonNodeClass)
local main_inviteCtrl, main_inviteModel, main_inviteView = GetInst("MiniUIManager"):GetMVC("main_inviteAutoGen")

function main_inviteAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_inviteAutoGen", {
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

function main_inviteAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_inviteAutoGen:onHide()
  self.ctrl:Reset()
end

function main_inviteAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_inviteCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_agree, UIEventType_Click, function(obj, context)
    if self.Btn_agreeClick then
      self:Btn_agreeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel, UIEventType_Click, function(obj, context)
    if self.Btn_cancelClick then
      self:Btn_cancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.checkbox01, UIEventType_Click, function(obj, context)
    if self.Checkbox01Click then
      self:Checkbox01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_name, UIEventType_Click, function(obj, context)
    if self.Btn_nameClick then
      self:Btn_nameClick(obj, context)
    end
  end)
end

function main_inviteView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_agree = self.root:getChild("btn_agree")
  self.widgets.btn_cancel = self.root:getChild("btn_cancel")
  self.widgets.checkbox01 = self.root:getChild("checkbox01")
  self.widgets.btn_name = self.root:getChild("btn_name")
end
