local buyActivityTicketCtrl = Class("buyActivityTicketCtrl", ClassList.UIBaseCtrl)

function buyActivityTicketCtrl:Create(param)
  return ClassList.buyActivityTicketCtrl.new(param)
end

function buyActivityTicketCtrl:Init(param)
  self.super:Init(param)
  local fruitItemDef = ItemDefCsv:get(10012)
  local cheapItemDef = ItemDefCsv:get(10010) or {}
  local expensiveItemDef = ItemDefCsv:get(10040) or {}
  local paramCfg = {
    firework_fruit = {
      head_title = GetS(70747),
      center_miniIcon = "items/icon10012.png",
      center_tipsIcon = "items/icon12752.png",
      center_name = fruitItemDef.Name or "",
      center_tips = GetS(70748),
      center_desc = fruitItemDef.Desc or "",
      autobuyText = GetS(30220),
      tips = GetS(30221),
      price = 20,
      buyMoreTimes = param.buyTimes or 1,
      itemid = 12752,
      giftItemid = 10012,
      act = "buy_mount_lotterites"
    },
    cheap_gambling = {
      head_title = GetS(170127),
      center_miniIcon = "items/icon10010.png",
      center_tipsIcon = "items/icon12751.png",
      center_name = cheapItemDef.Name,
      center_tips = GetS(170111),
      center_desc = cheapItemDef.Desc,
      autobuyText = GetS(30213),
      tips = GetS(30221),
      price = 20,
      buyMoreTimes = param.buyTimes or 1,
      itemid = 12751,
      giftItemid = 10010,
      act = "ConvertMiniItem"
    },
    expensive_gambling = {
      head_title = GetS(170128),
      center_miniIcon = "items/icon10040.png",
      center_tipsIcon = "items/icon12751.png",
      center_name = expensiveItemDef.Name,
      center_tips = GetS(170111),
      center_desc = expensiveItemDef.Desc,
      autobuyText = GetS(30213),
      tips = GetS(30221),
      price = 68,
      buyMoreTimes = param.buyTimes or 1,
      itemid = 12751,
      giftItemid = 10040,
      act = "buy_gashapon_lotterites"
    }
  }
  self.paramCfg = paramCfg
  self.frameType = param.frameType or "firework_fruit"
end

function buyActivityTicketCtrl:Start()
  self.super:Start()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(5100)
  self.view.root:makeFullScreen()
end

function buyActivityTicketCtrl:Refresh()
  self.super:Refresh()
  local switchTickVisible = false
  local frameType = self.frameType
  if getkv("autoBuy" .. self.frameType) == 1 then
    switchTickVisible = true
  end
  self.view:RefreshFrame(self.paramCfg[frameType], switchTickVisible, frameType)
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
end

function buyActivityTicketCtrl:Reset()
  self.super:Reset()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function buyActivityTicketCtrl:FGUIHandleEvent(eventName)
end

function buyActivityTicketCtrl:ButtonCloseClick()
  GetInst("MiniUIManager"):CloseUI("buyActivityTicketAutoGen", true)
end

function buyActivityTicketCtrl:Btn_buyClick()
  local frameType = self.frameType
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local cfg = self.paramCfg[frameType]
  local needMini = cfg.price * cfg.buyMoreTimes
  local itemid = cfg.itemid
  local itemName = ItemDefCsv:get(itemid).Name
  local giftItemid = cfg.giftItemid
  local giftName = ItemDefCsv:get(giftItemid).Name
  if minicoinNum >= needMini then
    local function callback(ret)
      ShowLoadLoopFrame(false, "file:buyActivityTicketCtrl -- func:Btn_buyClick")
      
      if ret and ret.ret == 0 or cfg.act == "ConvertMiniItem" then
        ShowGameTips(GetS(30224, itemName .. "\195\151 " .. cfg.buyMoreTimes, giftName .. "\195\151 " .. cfg.buyMoreTimes), 3)
        if frameType == "firework_fruit" then
          ActivityTriggerReportEvent(3002, cfg.buyMoreTimes)
        else
          ActivityTriggerReportEvent(2002, cfg.buyMoreTimes)
        end
      end
    end
    
    if cfg.act == "ConvertMiniItem" then
      threadpool:work(function()
        if AccountManager:getAccountData():notifyServerConvertMiniItem(needMini, itemid) == 0 then
          callback()
        end
      end)
    else
      local url = g_http_root .. "miniw/welfare?"
      local reqParams = {
        act = cfg.act,
        buy_times = cfg.buyMoreTimes
      }
      local paramStr, md5 = http_getParamMD5(reqParams)
      url = table.concat({
        url,
        paramStr,
        "&md5=",
        md5
      })
      ShowLoadLoopFrame(true, "file:buyActivityTicketCtrl -- func:Btn_buyClick")
      ns_http.func.rpc(url, callback, nil, nil, true, true)
    end
  else
    local lackNum = needMini - minicoinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    
    local function callback(btnName, cost)
      print("buyActivityTicketCtrl:Btn_buyClick btnName,cost = ", btnName, cost)
      if btnName == "right" then
        NotEnoughMiniCoinCharge(btnName, cost)
      end
    end
    
    StoreMsgBox(6, text, GetS(456), -1, lackNum, needMini, nil, callback, cost)
    if RechargeSrc ~= nil and RechargeStr ~= nil then
      SetOpenStoreMsgBoxSrc(RechargeSrc, RechargeStr)
      RechargeSrc = nil
      RechargeStr = nil
    end
  end
end

function buyActivityTicketCtrl:Btn_autoBuyClick()
  local tick = self.view.img_check
  if tick:isVisible() then
    tick:setVisible(false)
    setkv("autoBuy" .. self.frameType, 0)
  else
    tick:setVisible(true)
    setkv("autoBuy" .. self.frameType, 1)
  end
end

function buyActivityTicketCtrl:Btn_addClick()
  local buyNum = self.paramCfg[self.frameType].buyMoreTimes
  buyNum = buyNum + 1
  buyNum = 100 < buyNum and 100 or buyNum
  self.paramCfg[self.frameType].buyMoreTimes = buyNum
  self.view:showEditText(self.paramCfg[self.frameType])
end

function buyActivityTicketCtrl:Btn_subClick()
  local buyNum = self.paramCfg[self.frameType].buyMoreTimes
  buyNum = buyNum - 1
  buyNum = buyNum < 1 and 1 or buyNum
  self.paramCfg[self.frameType].buyMoreTimes = buyNum
  self.view:showEditText(self.paramCfg[self.frameType])
end

function buyActivityTicketCtrl:change_buyNum()
  local buyNum = self.view.edit_num:getText()
  local ticketNum = tonumber(buyNum) or 1
  if 100 < ticketNum then
    ticketNum = 100
  elseif ticketNum < 1 then
    ticketNum = 1
  end
  self.paramCfg[self.frameType].buyMoreTimes = ticketNum
  self.view:showEditText(self.paramCfg[self.frameType])
  self.paramCfg[self.frameType].buyMoreTimes = ticketNum
end
