local CloudServerBuyCtrl = Class("CloudServerBuyCtrl", ClassList.UIBaseCtrl)

function CloudServerBuyCtrl:Create(param)
  return ClassList.CloudServerBuyCtrl.new(param)
end

function CloudServerBuyCtrl:Init(param)
  self.define.t_LevelConfig = {
    [1] = {
      name = 9513,
      maxplayer = 10,
      texture = "icon_server_1",
      desc = 9517
    },
    [2] = {
      name = 9514,
      maxplayer = 20,
      texture = "icon_server_2",
      desc = 9518
    },
    [3] = {
      name = 9515,
      maxplayer = 30,
      texture = "icon_server_3",
      desc = 9519
    },
    [4] = {
      name = 9516,
      maxplayer = 40,
      texture = "icon_server_4",
      desc = 9520
    }
  }
  self.define.t_TimeConfig = {
    30,
    60,
    90,
    180
  }
end

function CloudServerBuyCtrl:Start()
  self:UpdateHaveGold()
end

function CloudServerBuyCtrl:Refresh()
  self:UpdateHaveGold()
  self.view:UpdateBuyInfo_UI()
  self:CaculateMiniCoin()
  self.view:UpdataAllTick_UI(self.model:GetByKey("IsAgreed"), self.model:GetByKey("IsAutoFee"))
  self.view:ShowAutoFeeTips(false)
  ShowFrameTitle_UI(self.define.uiName .. "InfoTitleName", 9522)
end

function CloudServerBuyCtrl:Reset()
  self.view:ShowAutoFeeTips(false)
  self.model:SetByKey("BuyLevel", 1)
  self.model:SetByKey("BuyDays", 1)
  self.model:SetByKey("IsAgreed", false)
  self.model:SetByKey("IsAutoFee", false)
  print("CloudServerBuyCtrl:Reset()")
  local param = {}
  GetInst("UIManager"):Open("CloudServerLobby", param)
end

function CloudServerBuyCtrl:UpdateHaveGold()
  local minicoin = AccountManager:getAccountData():getMiniCoin()
  self.view:UpdateHaveGold_UI(minicoin)
end

function CloudServerBuyCtrl:AddMiniCoin()
  if if_check_bind_email_recharge() and AccountManager.hasBindedEmail then
    local result = AccountManager:hasBindedEmail()
    if result == 0 then
      print("luoshun BindingPhoneEmailFrame hasBindedEmail: ", result)
      OpenNewAlertPhoneBindPanel("Email", "Bind")
    elseif result == -1 then
      print("BindingPhoneEmailFrame hasBindedEmail: ", result)
    elseif result == 1 then
      print("BindingPhoneEmailFrame hasBindedEmail: ", result)
    end
  end
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "CloudServerBuyInfoGold")
end

function CloudServerBuyCtrl:CloudServerLevel_OnClick()
  local id = this:GetClientID()
  if id == self.model:GetByKey("BuyLevel") then
    return
  end
  self.model:SetByKey("BuyLevel", id)
  self:CaculateMiniCoin()
end

function CloudServerBuyCtrl:CloudServerTime_OnClick()
  local id = this:GetClientID()
  if id == self.model:GetByKey("BuyDays") then
    return
  end
  self.model:SetByKey("BuyDays", id)
  self:CaculateMiniCoin()
end

function CloudServerBuyCtrl:CaculateMiniCoin()
  local buylevel = self.model:GetByKey("BuyLevel")
  local buydays = self.model:GetByKey("BuyDays")
  if t_BuyCloudServerCache[buylevel] == nil or t_BuyCloudServerCache[buylevel][buydays] == nil then
    local datas = self.define.t_TimeConfig[buydays]
    local rent_server = GetRentServerByCountryCode()
    if rent_server then
      local url = rent_server .. "/miniw/rent_server?act=buy_room&room_type=" .. buylevel .. "&duration_day=" .. datas .. "&get_cost=1&" .. http_getS1Map()
      
      local function callback(result, userdata)
        self:RespCloudServerBuyGetCost(result, userdata)
      end
      
      ns_http.func.rpc(url, callback, {buylevel = buylevel, buydays = buydays}, nil, true)
    end
  else
    self:UpdateLevelDaysBtn(buylevel, buydays)
  end
end

function CloudServerBuyCtrl:RespCloudServerBuyGetCost(result, userdata)
  print("RespCloudServerBuyGetCost", result)
  print("RespCloudServerBuyGetCost", userdata)
  if result.ret and result.ret == 0 then
    if t_BuyCloudServerCache[userdata.buylevel] == nil then
      t_BuyCloudServerCache[userdata.buylevel] = {}
    end
    t_BuyCloudServerCache[userdata.buylevel][userdata.buydays] = result.cost
    self:UpdateLevelDaysBtn(userdata.buylevel, userdata.buydays)
  end
end

function CloudServerBuyCtrl:UpdateLevelDaysBtn(buylevel, buydays)
  local minicoin = t_BuyCloudServerCache[buylevel][buydays]
  self.model:SetByKey("BuyCost", minicoin)
  self.view:LevelAndDaysBtn_UI(buylevel, buydays, minicoin)
end

function CloudServerBuyCtrl:CloudServerAgreeContract_OnClick()
  local agreed = not self.model:GetByKey("IsAgreed")
  self.model:SetByKey("IsAgreed", agreed)
  self.view:UpdataAllTick_UI(agreed, self.model:GetByKey("IsAutoFee"))
end

function CloudServerBuyCtrl:CloudServerAutoFee_OnClick()
  local autofee = not self.model:GetByKey("IsAutoFee")
  self.model:SetByKey("IsAutoFee", autofee)
  self.view:UpdataAllTick_UI(self.model:GetByKey("IsAgreed"), autofee)
end

function CloudServerBuyCtrl:CloudServerBuy_OnClick()
  if not self.model:GetByKey("IsAgreed") then
    return ShowGameTips(GetS(9536))
  end
  local buylevel = self.model:GetByKey("BuyLevel")
  local cost = self.model:GetByKey("BuyCost")
  local text = GetS(3801, GetS(74), cost, GetS(self.define.t_LevelConfig[buylevel].name))
  StoreMsgBox(5, text, GetS(3802), -4, cost, cost, 10002)
  getglobal("StoreMsgboxFrame"):SetClientString("CloudServerBuy")
end

function CloudServerBuyCtrl:BuyCloudServerConfirm()
  local datas = self.define.t_TimeConfig[self.model:GetByKey("BuyDays")]
  local autofee = self.model:GetByKey("IsAutoFee") and 1 or 0
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=buy_room&room_type=" .. self.model:GetByKey("BuyLevel") .. "&duration_day=" .. datas .. "&platform=" .. GetCurrentCSPlatform() .. "&auto_pay=" .. autofee .. "&" .. http_getS1Map()
    print("BuyCloudServerConfirm", url)
    
    local function callback(ret)
      self:RespCloudServerBuy(ret)
    end
    
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function CloudServerBuyCtrl:RespCloudServerBuy(result)
  print("RespCloudServerBuy", result)
  if result.ret == 0 then
    local function callback(btn, callbackdata)
      if btn == "right" then
        local param = {
          roomid = callbackdata.roomid,
          
          createtype = 1
        }
        GetInst("UIManager"):Open("CloudServerCreateRoom", param)
      end
      GetInst("UIManager"):GetCtrl("CloudServerLobby"):ShowCloudServer()
    end
    
    MessageBox(31, GetS(9540), callback, {
      roomid = result.room_id
    })
    GetInst("UIManager"):Close(self.define.uiName)
  else
    ns_error_msg.show(result, 3)
  end
end

function CloudServerBuyCtrl:CloudServerContractTip_OnClick()
  local url = "https://www.mini1.cn/article/20200119/1235.html"
  SdkManager:BrowserShowWebpage(url)
end
