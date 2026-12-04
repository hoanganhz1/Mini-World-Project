local main_anniversary_rulesView = Class("main_anniversary_rulesView", ClassList.UIBaseView)

function main_anniversary_rulesView:Create(param)
  return ClassList.main_anniversary_rulesView.new(param)
end

function main_anniversary_rulesView:Init(param)
  self.super:Init(param)
end

function main_anniversary_rulesView:InitView()
  self.widgets.frameTitleTitle = self.root:getChildByPath("frame.title.title")
  self.widgets.frameTitleTitle:setText(GetS(102613))
  self.widgets.title_content = self.root:getChild("title_content")
end
