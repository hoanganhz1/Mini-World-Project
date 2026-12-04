local BlockSetWeatherView = Class("BlockSetWeatherView", ClassList.UIBaseView)

function BlockSetWeatherView:Create(param)
  return ClassList.BlockSetWeatherView.new(param)
end

function BlockSetWeatherView:Init()
  local frameTitle = getglobal("BlockSetWeatherTitleFrameName")
  local definfo = ItemDefCsv:get(1403)
  if definfo then
    frameTitle:SetText(definfo.Name)
  else
    frameTitle:SetText("WeatherStone")
  end
  frameTitle:SetPoint("left", "BlockSetWeatherTitleFrame", "left", 40, 0)
  getglobal("BlockSetWeatherOptionChoiceFrameLeftTitle"):SetText(GetS(6139))
  getglobal("BlockSetWeatherOptionChoiceFrameBtn10Name"):SetText(GetS(6142))
  getglobal("BlockSetWeatherOptionChoiceFrameBtn11Name"):SetText(GetS(6143))
  getglobal("BlockSetWeatherOptionChoiceFrameBtn60Name"):SetText(GetS(6141))
end

function BlockSetWeatherView:OptionTickShow(id)
  getglobal("BlockSetWeatherOptionChoiceFrameBtn10Tick"):Hide()
  getglobal("BlockSetWeatherOptionChoiceFrameBtn11Tick"):Hide()
  getglobal("BlockSetWeatherOptionChoiceFrameBtn60Tick"):Hide()
  getglobal("BlockSetWeatherOptionChoiceFrameBtn" .. id .. "Tick"):Show()
end
