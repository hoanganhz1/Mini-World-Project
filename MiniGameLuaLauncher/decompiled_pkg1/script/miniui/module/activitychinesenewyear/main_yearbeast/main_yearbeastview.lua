local main_yearbeastView = Class("main_yearbeastView", ClassList.UIBaseView)

function main_yearbeastView:Create(param)
  return ClassList.main_yearbeastView.new(param)
end

function main_yearbeastView:Init(param)
  local loader_bg = self.root:getChild("loader_bg")
  loader_bg:setURL("ui/mobile/texture0/bigtex/img_bg_yearbeast.png")
end
