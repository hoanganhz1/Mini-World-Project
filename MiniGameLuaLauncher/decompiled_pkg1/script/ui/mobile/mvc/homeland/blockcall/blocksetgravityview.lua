local BlockSetGravityView = Class("BlockSetGravityView", ClassList.UIBaseView)

function BlockSetGravityView:Create(param)
  return ClassList.BlockSetGravityView.new(param)
end

function BlockSetGravityView:Init()
  local frameTitle = getglobal("BlockSetGravityTitleFrameName")
  local definfo = ItemDefCsv:get(1402)
  if definfo then
    frameTitle:SetText(definfo.Name)
  else
    frameTitle:SetText("GravitySystem")
  end
  frameTitle:SetPoint("left", "BlockSetGravityTitleFrame", "left", 40, 0)
end
