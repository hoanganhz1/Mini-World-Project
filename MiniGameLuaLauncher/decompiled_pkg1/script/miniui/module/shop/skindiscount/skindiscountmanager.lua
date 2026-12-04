local SkinDiscountManager = Class("SkinDiscountManager")
local instance

function SkinDiscountManager:GetInst()
  if instance == nil then
    instance = ClassList.SkinDiscountManager.instance()
  end
  return instance
end

function SkinDiscountManager:Init()
  self.discountData = {}
  self:InitSkinDisCountConfig()
end

function SkinDiscountManager:OpenSkinBuyMsgBox(type, note, title, titleId, costNum, needNum, replaceId, callback, callback_data, from)
  local parm = {}
  parm.type = type
  parm.note = note
  parm.title = title
  parm.titleId = titleId
  parm.costNum = costNum
  parm.needNum = needNum
  parm.replaceId = replaceId
  parm.callback = callback
  parm.callback_data = callback_data
  parm.from = from
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/t_shop",
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("BuySkinMsgBox", "miniui/miniworld/t_shop", "BuySkinMsgBoxAutoGen", {
    parm = parm,
    fullScreen = {Type = "Normal"}
  })
end

function SkinDiscountManager:NeedShowSkinDiscount()
  if GetInst("MiniUIManager"):IsShown("SkinDiscountTips") then
    return
  end
  local uin = AccountManager and AccountManager:getUin() or 0
  local nowTime = getServerTime()
  local lastShowTime = getkv("SkinDiscountTipsShowTime" .. uin) or 0
  local todayShowNum = getkv("SkinDiscountTipsShowCounts" .. uin) or 0
  if IsSameDay(lastShowTime, nowTime) then
    local randomShow = math.random(10)
    if 3 < randomShow or 2 < todayShowNum then
      return
    end
  else
    setkv("SkinDiscountTipsShowCounts" .. uin, 0)
  end
  local needShow = false
  for key, value in pairs(self.discountData or {}) do
    local endTime = value.end_time - nowTime
    if self.discount_config.start_warning_time and endTime <= self.discount_config.start_warning_time * 24 * 60 * 60 then
      needShow = true
      break
    end
  end
  if not needShow then
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/t_shop",
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("SkinDiscountTips", "miniui/miniworld/t_shop", "SkinDiscountTipsAutoGen", {
    fullScreen = {Type = "Normal"}
  })
end

function SkinDiscountManager:InitSkinDisCountConfig()
  self.discount_config = {}
  GetInst("VisualCfgMgr"):ReqCfg("discount_skin", function(code, ret)
    if code == 0 and ret and next(ret) then
      self.discount_config = ret.discount_config
    end
  end)
end

function SkinDiscountManager:IsSkinDiscountOpen()
  local isOpen = self.discount_config.switch and self.discount_config.switch == 1 or false
  return isOpen
end

function SkinDiscountManager:AutoUseSkinDiscount()
  if not self:IsSkinDiscountOpen() then
    return
  end
  
  local function callBack()
    self:NeedShowSkinDiscount()
  end
  
  local hasUse = false
  for key, value in pairs(self.discount_config.discount_info or {}) do
    local itemNum = AccountManager:getAccountData():getAccountItemNum(value.discount_id)
    if 0 < itemNum then
      SetGameRewardFrameInfo(GetS(50690), {
        {
          id = value.discount_id or 0,
          num = itemNum or 1
        }
      })
      GetInst("ShopService"):ReqUseSkinDiscount(value.discount_id, itemNum, callBack)
      hasUse = true
    end
  end
  if not hasUse then
    GetInst("ShopService"):ReqSkinDiscountData(callBack)
  end
end

function SkinDiscountManager:SetSkinDiscountData(data)
  self.discountData = data or {}
end

function SkinDiscountManager:GetSkinDiscountDataByType(costType, costNum, skinId, buySkinType)
  self.SkinDisCountData = {}
  local t_CanUseDiscountData = {}
  local now = AccountManager:getSvrTime()
  for key, value in pairs(self.discountData or {}) do
    local canUse = false
    if costNum >= value.min_limit and now <= value.end_time then
      if value.use_all == 0 then
        for key, value in pairs(value.skin_ids) do
          if value.skin_id == skinId then
            canUse = true
            break
          end
        end
      else
        canUse = true
      end
    end
    canUse = buySkinType == 2 and canUse or false
    local isTypeSupport = costType == 2 and (value.discount_type == 1 or value.discount_type == 3) or costType == 4 and value.discount_type == 2
    canUse = isTypeSupport and canUse or false
    if canUse then
      if t_CanUseDiscountData[value.discount_id] and t_CanUseDiscountData[value.discount_id].end_time > value.end_time then
        t_CanUseDiscountData[value.discount_id] = value
      else
        t_CanUseDiscountData[value.discount_id] = value
      end
    end
  end
  for key, value in pairs(t_CanUseDiscountData) do
    table.insert(self.SkinDisCountData, value)
  end
  self:SortSkinDiscountByCost(costNum)
end

function SkinDiscountManager:SortSkinDiscountByCost(costNum)
  self.SkinDisCountData = self.SkinDisCountData or {}
  table.sort(self.SkinDisCountData, function(a, b)
    local aDiscountNum = a.discount_type ~= 3 and costNum - a.discount_num or costNum * (a.discount_rate / 100)
    local bDiscountNum = b.discount_type ~= 3 and costNum - b.discount_num or costNum * (b.discount_rate / 100)
    return aDiscountNum < bDiscountNum
  end)
end

function SkinDiscountManager:GetSkinDiscountData()
  return self.SkinDisCountData or {}
end

function SkinDiscountManager:GetLowestCost(costType, costNum, skinId, buySkinType)
  self:GetSkinDiscountDataByType(costType, costNum, skinId, buySkinType)
  local finalCost = costNum
  if self.SkinDisCountData and next(self.SkinDisCountData) then
    finalCost = self.SkinDisCountData[1].discount_type ~= 3 and costNum - self.SkinDisCountData[1].discount_num or costNum * (self.SkinDisCountData[1].discount_rate / 100)
  end
  finalCost = math.ceil(finalCost)
  return finalCost
end

function SkinDiscountManager:SetSkinDiscountId(disCountIndex, finalNeedNum)
  self.disCountIndex = disCountIndex
  self.finalNeedNum = finalNeedNum
end

function SkinDiscountManager:GetSkinDiscountId()
  return self.disCountIndex, self.finalNeedNum
end

function SkinDiscountManager:GetSkinDiscountItem()
  local disCountItem = {}
  local nowTime = AccountManager:getSvrTime()
  for key, value in pairs(self.discountData or {}) do
    if nowTime < value.end_time then
      local node = {}
      node.itemId = value.discount_id
      node.num = 1
      node.isSKinDiscount = true
      node.endTime = value.end_time
      table.insert(disCountItem, node)
    end
  end
  return disCountItem
end
