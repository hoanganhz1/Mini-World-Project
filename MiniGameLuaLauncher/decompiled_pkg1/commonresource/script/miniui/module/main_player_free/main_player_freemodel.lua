local main_player_freeModel = Class("main_player_freeModel", ClassList.UIBaseModel)
local keyboard_map = {
  "Q",
  "W",
  "E",
  "R",
  "T",
  "Y",
  "U",
  "A",
  "S",
  "D",
  "F",
  "G",
  "H",
  "J",
  "Z",
  "X",
  "C",
  "V",
  "B",
  "N",
  "M"
}

function main_player_freeModel:Create(param)
  return ClassList.main_player_freeModel.new(param)
end

function main_player_freeModel:Init(param)
  print("aaaaaaa")
end
