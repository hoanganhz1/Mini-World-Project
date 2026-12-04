local main_player_freeView = Class("main_player_freeView", ClassList.UIBaseView)

function main_player_freeView:Create(param)
  return ClassList.main_player_freeView.new(param)
end

function main_player_freeView:Init(param)
end

function main_player_freeView:setTipTxt(str)
  self.widgets.tipTxt:setText(str)
end

function main_player_freeView:setView()
  self.widgets.n11:setText(GetS(130013))
  self.widgets.n6:setText(GetS(130014))
  self.widgets.n7:setText(GetS(130015))
  self.widgets.n8:setText(GetS(130016))
end
