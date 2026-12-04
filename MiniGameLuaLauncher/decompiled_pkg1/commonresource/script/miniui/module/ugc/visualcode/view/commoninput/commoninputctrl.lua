local commonInputCtrl = Class("commonInputCtrl", ClassList.UIBaseCtrl)

function commonInputCtrl:Create(param)
  return ClassList.commonInputCtrl.new(param)
end

function commonInputCtrl:Init(param)
  self.super:Init(param)
end

function commonInputCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisterEvent()
  if self.model.data.oldText then
    self.view.widgets.inputBar:setText("" .. self.model.data.oldText)
  end
  self.view.widgets.inputBar:setPrompt("" .. self.model.data.prompt)
  if not self.model.data.notFocus then
    self.view.widgets.inputBar:setFocus(true)
  end
end

function commonInputCtrl:Refresh()
  self.super:Refresh()
end

function commonInputCtrl:Reset()
  self.super:Reset()
end

function commonInputCtrl:FGUIHandleEvent(eventName)
end

function commonInputCtrl:InputBarKeyReturn(context)
  threadpool:work(function()
    threadpool:wait(0.01)
    self:OkbtnClick()
  end)
end

function commonInputCtrl:InputBarTextChange(context)
  local text = self.view.widgets.inputBar:getText()
  local clampedText = GetInst("UGCCommon"):ClampString(text, self.model.data.maxCharLen, self.model.data.chineseCount)
  if clampedText ~= text then
    self.view.widgets.inputBar:setText(clampedText)
  end
  self:ChangeBtnStatus(clampedText ~= "")
  if clampedText == "" then
    self.view.widgets.inputBar:setPrompt("" .. self.model.data.prompt)
  end
end

function commonInputCtrl:InputBarLostFocus(context)
  local text = self.view.widgets.inputBar:getText()
  text = DefMgr:filterString(text, false)
  self.view.widgets.inputBar:setText(text)
  if text == "" then
    self.view.widgets.inputBar:setPrompt("" .. self.model.data.prompt)
  end
end

function commonInputCtrl:ChangeBtnStatus(isOk)
  self.view:ChangeBtnStatus(isOk)
end

function commonInputCtrl:OkbtnClick()
  local text = self.view.widgets.inputBar:getText()
  text = DefMgr:filterString(text, false)
  if not self.model.data.isNeedEmpty and text == "" then
    ShowGameTips(self.model.data.emptyTips or GetS(12563))
    return
  end
  if self.model.data.callBack then
    if self.model.data.callBack(text) then
      self:Close()
    end
  else
    self:Close()
  end
end

function commonInputCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("commonInputAutoGen")
  GetInst("UGCCommon"):AddComonPackage(true)
end

function commonInputCtrl:RegisterEvent()
  FuiRegEventAutoRecycle(self.view.widgets.backBtn, UIEventType_Click, cc.handler(self, function(this)
    self:Close()
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.okBtn, UIEventType_Click, cc.handler(self, function(this)
    self:OkbtnClick()
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.inputBar, UIEventType_KeyReturn, cc.handler(self, function(this, context)
    this:InputBarKeyReturn(context)
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.inputBar, UIEventType_TextChange, cc.handler(self, function(this, context)
    this:InputBarTextChange(context)
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.inputBar, UIEventType_LostFocus, cc.handler(self, function(this, context)
    this:InputBarLostFocus(context)
  end), 101)
end
