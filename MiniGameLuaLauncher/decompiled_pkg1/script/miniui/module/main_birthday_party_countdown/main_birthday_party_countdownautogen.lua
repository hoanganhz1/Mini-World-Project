local main_birthday_party_countdownAutoGen = Class("main_birthday_party_countdownAutoGen", ClassList.MiniUICommonNodeClass)
local main_birthday_party_countdownCtrl, main_birthday_party_countdownModel, main_birthday_party_countdownView = GetInst("MiniUIManager"):GetMVC("main_birthday_party_countdownAutoGen")

function main_birthday_party_countdownAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_birthday_party_countdownAutoGen", {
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

function main_birthday_party_countdownAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_birthday_party_countdownAutoGen:onHide()
  self.ctrl:Reset()
end

function main_birthday_party_countdownAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_birthday_party_countdownCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_detail, UIEventType_Click, function(obj, context)
    if self.Btn_detailClick then
      self:Btn_detailClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_remind, UIEventType_Click, function(obj, context)
    if self.Btn_remindClick then
      self:Btn_remindClick(obj, context)
    end
  end)
end

function main_birthday_party_countdownView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_detail = self.root:getChild("btn_detail")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_remind = self.root:getChild("btn_remind")
  self.widgets.tips = self.root:getChild("tips")
end

return main_birthday_party_countdownAutoGen
