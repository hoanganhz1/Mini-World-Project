local boat_festival_shopCtrl = Class("boat_festival_shopCtrl", ClassList.UIBaseCtrl)

function boat_festival_shopCtrl:Create(param)
  return ClassList.boat_festival_shopCtrl.new(param)
end

function boat_festival_shopCtrl:Init(param)
  self.super:Init(param)
end

function boat_festival_shopCtrl:Start()
  self.super:Start()
end

function boat_festival_shopCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("9812", "BOAT_FESTIVAL_EXCHANGE_SHOP", "-", "view")
  self.view:SetBg()
  self:RefreshData()
  self:SetTime()
end

function boat_festival_shopCtrl:Reset()
  self.super:Reset()
end

function boat_festival_shopCtrl:FGUIHandleEvent(eventName)
end

function boat_festival_shopCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("boat_festival_shopAutoGen", true)
end

function boat_festival_shopCtrl:ListItemRenderer(comp, idx, obj)
  local config_store = GetInst("BoatFestivalManager").config_store
  if config_store then
    local config = config_store[idx + 1]
    local item = tolua.cast(obj, "miniui.GComponent")
    local label_name = item:getChild("label_name")
    local label_remain = item:getChild("label_remain")
    local label_count = item:getChild("label_count")
    local icon_loader = item:getChild("icon_loader")
    local btn_buy = item:getChild("btn_buy")
    local btn_grey = item:getChild("btn_grey")
    local c1 = item:getController("c1")
    self:RemoveListener(btn_buy)
    local itemDef = ItemDefCsv:get(config.id)
    label_count:setText("x" .. config.num)
    label_name:setText(itemDef.Name)
    icon_loader:setTexture(MiniuiGetItemIconTexture(config.id))
    btn_buy:setTitle(config.price)
    label_remain:setText(GetS(103147, self.shopData.t_remain[idx + 1].num))
    
    local function enableBtnBuy()
      if tolua.isnull(btn_buy) then
        return
      end
      if self.shopData.t_remain[idx + 1].num <= 0 then
        btn_grey:setTitle(GetS(103148))
        c1:setSelectedIndex(1)
        return
      end
      c1:setSelectedIndex(0)
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_buy, UIEventType_Click, function(obj, context)
        local param = {}
        param.itemId = idx + 1
        param.itemNum = 1
        local strStartTime = GetInst("BoatFestivalManager").config_parse.store.startTime
        local strEndTime = GetInst("BoatFestivalManager").config_parse.store.endTime
        if GetInst("TimerUtil"):IsNowTimeInRange(strStartTime, strEndTime) ~= 1 then
          ShowGameTips(GetS(103151))
        elseif self.shopData.exchange_num < config.price then
          ShowGameTips(GetS(103139))
        else
          GetInst("BoatFestivalService"):ReqExchange(param, function(ret)
            if ret and ret.ret == 0 then
              for k, v in ipairs(ret.msg.t_goods) do
                GetInst("BoatFestivalManager"):OpenRewardView(v.id, v.num)
              end
              self:RefreshData()
            elseif ret and ret.msg then
              ShowGameTips(ret.msg)
            end
          end)
        end
      end)
      btn_buy:setCustomData({
        key = tonumber(key)
      })
    end
    
    btn_grey:setTitle(GetS(103149))
    c1:setSelectedIndex(1)
    if itemDef.ShowType == 8 then
      local count = AccountManager:getAccountData():getBagSize()
      for i = 1, count do
        local accountItem = AccountManager:getAccountData():getAccountItem(i - 1)
        if accountItem.itemId == config.id then
          return
        end
      end
      if t_exhibition.playerinfo and t_exhibition.playerinfo.head_frames then
        if not t_exhibition.playerinfo.head_frames[config.id] then
          enableBtnBuy()
        end
      else
        t_exhibition.init(AccountManager:getUin())
        t_exhibition:GetPlayerProfileByUin(AccountManager:getUin(), function(ret)
          if ret and ret.ret then
            local profile = ret.profile
            if profile and (not profile.head_frames or not profile.head_frames[config.id]) then
              enableBtnBuy()
            end
          end
        end)
      end
      return
    elseif itemDef.ShowType == 3 and itemDef.ShowQuality ~= 5 and ItemUseSkinDefTools:isAvatarItem(itemDef.ID) and ItemUseSkinDefTools:checkAvatarOwned(itemDef.ID, true) then
      return
    end
    enableBtnBuy()
  end
end

function boat_festival_shopCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function boat_festival_shopCtrl:SetListNum()
  if not tolua.isnull(self.view.widgets.list) then
    local num = #GetInst("BoatFestivalManager").config_store
    self.view.widgets.list:setNumItems(num)
  end
end

function boat_festival_shopCtrl:RefreshData()
  GetInst("BoatFestivalService"):ReqShopData(nil, function(ret)
    self.shopData = ret.msg
    self.view.widgets.coinNum:setText(self.shopData.exchange_num)
    self:SetListNum()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("boat_festival_main")
    if ctrl then
      ctrl:refreshCoinNum(self.shopData.exchange_num)
    end
  end)
end

function boat_festival_shopCtrl:SetTime()
  local config_store = GetInst("BoatFestivalManager").config_parse.store
  local startTime = GetInst("TimerUtil"):TimeStr2TimeStamp(config_store.startTime)
  local endTime = GetInst("TimerUtil"):TimeStr2TimeStamp(config_store.endTime)
  local str = string.format(GetS(102746), os.date("%m", startTime), os.date("%d", startTime), os.date("%m", endTime), os.date("%d", endTime))
  self.view.widgets.title_time:setText(str)
end
