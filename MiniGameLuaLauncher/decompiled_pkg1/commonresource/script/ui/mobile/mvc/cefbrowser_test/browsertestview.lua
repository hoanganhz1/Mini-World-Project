local BrowserTestView = Class("BrowserTestView", ClassList.UIBaseView)

function BrowserTestView:Create(param)
  return ClassList.BrowserTestView.new(param)
end

function BrowserTestView:Init()
  self.webView = self:GetChild("WebComponent", self.root)
end
