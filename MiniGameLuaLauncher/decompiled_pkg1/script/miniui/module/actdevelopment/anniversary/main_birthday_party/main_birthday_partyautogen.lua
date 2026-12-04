local main_birthday_partyAutoGen = Class("main_birthday_partyAutoGen", ClassList.MiniUICommonNodeClass)
local main_birthday_partyCtrl, main_birthday_partyModel, main_birthday_partyView = GetInst("MiniUIManager"):GetMVC("main_birthday_partyAutoGen")

function main_birthday_partyAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_birthday_partyAutoGen", {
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

function main_birthday_partyAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_birthday_partyAutoGen:onHide()
  self.ctrl:Reset()
end

function main_birthday_partyAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_birthday_partyCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tips, UIEventType_Click, function(obj, context)
    if self.Btn_tipsClick then
      self:Btn_tipsClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_make, UIEventType_Click, function(obj, context)
    if self.Btn_makeClick then
      self:Btn_makeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_enter, UIEventType_Click, function(obj, context)
    if self.Btn_enterClick then
      self:Btn_enterClick(obj, context)
    end
  end)
end

function main_birthday_partyView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_tips = self.root:getChild("btn_tips")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_make = self.root:getChild("btn_make")
  self.widgets.btn_enter = self.root:getChild("btn_enter")
end
