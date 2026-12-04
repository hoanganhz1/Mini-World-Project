local YinxiangCardManager = Class("YinxiangCardManager")
local instance

function YinxiangCardManager:GetInst()
  if instance == nil then
    instance = ClassList.YinxiangCardManager.instance()
  end
  return instance
end

function YinxiangCardManager:SetCardConfigDataList()
  self.YXCardConfiList = {}
  if ns_business_config.gift_mall then
    local cardConfig = ns_business_config.gift_mall.yin_xiang_card
    if cardConfig then
      self.YXCardConfiList = cardConfig
    end
  end
end

function YinxiangCardManager:GetCardConfigDataList()
  if not self.YXCardConfiList or next(self.YXCardConfiList) == nil then
    self:SetCardConfigDataList()
  end
  return self.YXCardConfiList
end

function YinxiangCardManager:RequestYXCardInfo(callBack)
  local function callback(ret)
    if ret and ret.ret == 0 and ret.data then
      self:SetYinXiangCardStatus(ret.data)
      
      if callBack then
        callBack()
      end
    end
  end
  
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "welfare_get_yxcdata"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, callback, nil, nil, false, true)
end

function YinxiangCardManager:OpenYXCardView(jumpType)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/shop_yinxiangCard",
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("main_yinxiangCard", "miniui/miniworld/shop_yinxiangCard", "main_yinxiangCardAutoGen", {
    activeType = jumpType or 1,
    fullScreen = {Type = "Normal"}
  })
end

function YinxiangCardManager:RequestYXCardReward(cardType, rewardCall)
  local function callback(ret)
    if ret and ret.ret == 0 and ret.data then
      self:SetYinXiangCardStatus(ret.data.cardlst)
      
      if rewardCall then
        rewardCall(ret.data)
      end
    end
  end
  
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "welfare_get_prize",
    card_type = cardType
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, callback, nil, nil, false, true)
end

function YinxiangCardManager:SetYinXiangCardStatus(data)
  self.YXCradData = {
    [1] = {},
    [2] = {},
    [3] = {}
  }
  for key, value in pairs(data or {}) do
    if value and next(value) ~= nil then
      table.insert(self.YXCradData[value.card_type], value)
    end
  end
  for key, value in pairs(self.YXCradData or {}) do
    if value and next(value) ~= nil then
      table.sort(value, function(a, b)
        return a.active_time > b.active_time
      end)
    end
  end
end

function YinxiangCardManager:GetYinXiangCardStatus()
  return self.YXCradData
end

function YinxiangCardManager:GetBuyBtnStatus(btnTYpe)
  local isOpen = false
  local openUrl = ""
  if ns_shop_config2 and ns_shop_config2.mini_yinxiang and check_apiid_ver_conditions(ns_shop_config2.mini_yinxiang) then
    isOpen = ns_shop_config2.mini_yinxiang[btnTYpe].open == 1 and true or false
    openUrl = ns_shop_config2.mini_yinxiang[btnTYpe].url
  end
  return isOpen, openUrl
end

function YinxiangCardManager:CanGetYinXiangCardReward()
  local canGet = false
  for k, value in pairs(self.YXCradData or {}) do
    for j, data in pairs(value or {}) do
      if data.next_begintime == 0 then
        canGet = true
        break
      end
    end
  end
  return canGet
end
