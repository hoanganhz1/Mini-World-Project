local buyActivityTicketModel = Class("buyActivityTicketModel", ClassList.UIBaseModel)

function buyActivityTicketModel:Create(param)
  return ClassList.buyActivityTicketModel.new(param)
end

function buyActivityTicketModel:Init(param)
  self.super:Init(param)
end
