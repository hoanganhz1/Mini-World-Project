local buyActivityTicketManger = Class("buyActivityTicketManger")
local instance

function buyActivityTicketManger:GetInst()
  if instance == nil then
    instance = ClassList.buyActivityTicketManger.instance()
  end
  return instance
end

function buyActivityTicketManger:OpenBuyActivityTicketView(buyNum, buyType)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("buyActivityTicket", "miniui/miniworld/shopMounts", "buyActivityTicketAutoGen", {buyTimes = buyNum, frameType = buyType})
end
