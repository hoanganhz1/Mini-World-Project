local zhongzhongyijiModel = Class("zhongzhongyijiModel", ClassList.UIBaseModel)

function zhongzhongyijiModel:Create(param)
  return ClassList.zhongzhongyijiModel.new(param)
end

function zhongzhongyijiModel:Init(param)
  self.super:Init(param)
end
