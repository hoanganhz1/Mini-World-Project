local CraftSelectMenuView = Class("CraftSelectMenuView", ClassList.UIBaseView)

function CraftSelectMenuView:Create(param)
  return ClassList.CraftSelectMenuView.new(param)
end

function CraftSelectMenuView:Init()
  self.typeBtns = {}
  for index = 1, 5 do
    table.insert(self.typeBtns, getglobal("CraftSelectMenuTypeBtn" .. index))
  end
end
