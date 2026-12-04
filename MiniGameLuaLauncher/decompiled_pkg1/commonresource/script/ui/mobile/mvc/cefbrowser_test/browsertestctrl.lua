local BrowserTestCtrl = Class("BrowserTestCtrl", ClassList.UIBaseCtrl)

function BrowserTestCtrl:Create(param)
  return ClassList.BrowserTestCtrl.new(param)
end

function BrowserTestCtrl:Init(param)
end

function BrowserTestCtrl:Start()
end

function BrowserTestCtrl:Refresh()
end

function BrowserTestCtrl:Reset()
end

function BrowserTestCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function BrowserTestCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  if self.view.webView then
    self.view.webView:Hide()
  end
end

function BrowserTestCtrl:OnShow(...)
  if self.view.webView then
    self.view.webView:Show()
  end
end

function BrowserTestCtrl:OnHide(...)
  if self.view.webView then
    self.view.webView:Hide()
  end
end
