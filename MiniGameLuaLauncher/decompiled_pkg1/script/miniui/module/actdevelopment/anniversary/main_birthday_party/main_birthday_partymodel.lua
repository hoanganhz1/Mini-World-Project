local main_birthday_partyModel = Class("main_birthday_partyModel", ClassList.UIBaseModel)

function main_birthday_partyModel:Create(param)
  return ClassList.main_birthday_partyModel.new(param)
end

function main_birthday_partyModel:Init(param)
  self.super:Init(param)
end
