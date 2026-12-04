local main_songbookView = Class("main_songbookView", ClassList.UIBaseView)

function main_songbookView:Create(param)
  return ClassList.main_songbookView.new(param)
end

function main_songbookView:Init(param)
end

function main_songbookView:setView()
  self.widgets.title:setText(GetS(130001))
  self.widgets.n7:setText(GetS(130004))
  self.widgets.n9:setText(GetS(130005))
  self.widgets.n10:setText(GetS(130006))
  self.widgets.n11:setText(GetS(130008))
  self.widgets.n12:setText(GetS(130007))
  self.widgets.btn29:setTitle(GetS(130010))
  self.widgets.btn0:setTitle(GetS(130011))
  self.widgets.btn1:setTitle(GetS(130012))
  self.widgets.n31:setText(GetS(130009))
end
