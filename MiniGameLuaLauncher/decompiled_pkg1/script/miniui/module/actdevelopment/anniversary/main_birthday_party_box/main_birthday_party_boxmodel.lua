local main_birthday_party_boxModel = Class("main_birthday_party_boxModel", ClassList.UIBaseModel)

function main_birthday_party_boxModel:Create(param)
  return ClassList.main_birthday_party_boxModel.new(param)
end

function main_birthday_party_boxModel:Init(param)
  self.super:Init(param)
end
