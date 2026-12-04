local BlockSetWeatherCtrl = Class("BlockSetWeatherCtrl", ClassList.UIBaseCtrl)

function BlockSetWeatherCtrl:Create(param)
  return ClassList.BlockSetWeatherCtrl.new(param)
end

function BlockSetWeatherCtrl:Init(param)
end

function BlockSetWeatherCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function BlockSetWeatherCtrl:Refresh()
  if CurWorld then
    local curOpId = 0
    local val = 0
    curOpId, val = CurWorld:getRuleOptionID(GMRULE_WEATHER, curOpId, val)
    self.model:SetByKey("NowWeatherType", curOpId)
    self.view:OptionTickShow(curOpId)
  end
end

function BlockSetWeatherCtrl:CloseBtnClicked()
  self:Close()
end

function BlockSetWeatherCtrl:Close()
  GetInst("UIManager"):Close("BlockSetWeather")
end

function BlockSetWeatherCtrl:Confirm()
  if CurWorld ~= nil then
    local selectOpId = self.model:GetByKey("NowWeatherType")
    CurWorld:setGameRule(GMRULE_WEATHER, selectOpId, 0)
    local pos = self.model:GetIncomingParam()
    local data = CurWorld:getBlockData(pos.posX, pos.posY, pos.posZ)
    local bit = require("bit")
    CurWorld:setBlockData(pos.posX, pos.posY, pos.posZ, bit.bxor(data, 8))
  end
  self:Close()
end

function BlockSetWeatherCtrl:OptionBtnClicked()
  local id = this:GetClientID()
  self.model:SetByKey("NowWeatherType", id)
  self.view:OptionTickShow(id)
end
