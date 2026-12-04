local BlockSetWeatherModel = Class("BlockSetWeatherModel", ClassList.UIBaseModel)

function BlockSetWeatherModel:Create(param)
  return ClassList.BlockSetWeatherModel.new(param)
end

function BlockSetWeatherModel:Init()
  self.data = {NowWeatherType = 60}
end
