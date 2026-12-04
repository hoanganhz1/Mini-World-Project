local DiscountMallInterface = Class("DiscountMallInterface")
local instance

function DiscountMallInterface:GetInst()
  if instance == nil then
    instance = ClassList.DiscountMallInterface.instance()
    instance:Init()
  end
  return instance
end

local convertErrorCode = {
  [0] = {msgId = 0, desc = "\230\136\144\229\138\159"},
  [-1] = {msgId = 55295, desc = "\229\164\177\232\180\165"},
  [-2] = {
    msgId = 55296,
    desc = "\232\182\133\229\135\186\230\151\182\233\151\180"
  },
  [-3] = {
    msgId = 55297,
    desc = "\232\167\163\230\158\144\229\164\177\232\180\165"
  },
  [-4] = {
    msgId = 55298,
    desc = "\230\156\170\232\131\189\230\139\165\230\156\137"
  },
  [-5] = {
    msgId = 55299,
    desc = "\230\149\176\230\141\174\229\186\147\233\148\153\232\175\175"
  },
  [-6] = {
    msgId = 55300,
    desc = "\233\133\141\231\189\174\233\148\153\232\175\175"
  },
  [-7] = {
    msgId = 55301,
    desc = "\229\143\130\230\149\176\233\148\153\232\175\175"
  },
  [-8] = {
    msgId = 55302,
    desc = "\229\140\186\229\159\159\233\148\153\232\175\175"
  },
  [-10001] = {
    msgId = 55303,
    desc = "\230\180\187\229\138\168\230\156\170\229\188\128\230\148\190"
  },
  [-10002] = {
    msgId = 55304,
    desc = "\232\182\133\232\191\135\230\180\187\229\138\168\233\153\144\229\136\182\230\172\161\230\149\176"
  },
  [-10003] = {
    msgId = 55305,
    desc = "\230\183\187\229\138\160\233\129\147\229\133\183\229\164\177\232\180\165"
  },
  [-10004] = {
    msgId = 55306,
    desc = "\229\141\161\231\137\135\228\184\141\229\173\152\229\156\168"
  },
  [-10005] = {
    msgId = 55403,
    desc = "\233\129\147\229\133\183\228\184\141\229\173\152\229\156\168"
  },
  [-10006] = {
    msgId = 55308,
    desc = "\229\165\150\229\138\177\233\135\141\229\164\141\233\162\134\229\143\150"
  },
  [-10007] = {
    msgId = 55309,
    desc = "\230\142\137\232\144\189\231\187\132\233\133\141\231\189\174\233\148\153\232\175\175"
  },
  [-10008] = {
    msgId = 55310,
    desc = "\233\135\145\229\184\129\228\184\141\232\182\179"
  },
  [-10009] = {
    msgId = 55311,
    desc = "\233\146\187\231\159\179\228\184\141\232\182\179"
  },
  [-10010] = {
    msgId = 55312,
    desc = "\230\180\187\229\138\168\233\152\159\228\188\141\233\148\153\232\175\175"
  },
  [-10011] = {
    msgId = 55313,
    desc = "\230\180\187\229\138\168\229\155\189\229\174\182\229\140\186\229\159\159\233\148\153\232\175\175"
  },
  [-10012] = {
    msgId = 120295,
    desc = "\233\130\174\228\187\182\229\165\150\229\138\177\229\143\145\230\148\190\229\164\177\232\180\165"
  },
  [-10013] = {
    msgId = 55315,
    desc = "\233\129\147\229\133\183\228\184\141\229\133\129\232\174\184\232\162\171\232\181\160\233\128\129"
  },
  [-10014] = {
    msgId = 385,
    desc = " \232\191\183\228\189\160\232\177\134\228\184\141\232\182\179"
  },
  [-10015] = {
    msgId = 456,
    desc = "\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179"
  },
  [-10016] = {
    msgId = 55681,
    desc = "\230\172\161\230\149\176\228\184\141\232\182\179"
  },
  [-10017] = {
    msgId = 55688,
    desc = "\230\172\161\230\149\176\229\183\178\232\190\190\228\184\138\233\153\144"
  },
  [-10018] = {
    msgId = 55687,
    desc = "\229\189\147\229\137\141\232\191\152\230\156\137\231\155\178\231\155\146\230\156\170\230\137\147\229\188\128\229\147\166"
  },
  [-10088] = {
    msgId = 55689,
    desc = "\229\138\159\232\131\189\230\156\170\229\188\128\230\148\190"
  }
}

function DiscountMallInterface:Init()
  RegistMsgCode(SystemEnum.MisraDiscountMallService, nil, convertErrorCode)
end

function DiscountMallInterface:SendHttp(data, callback, userdata)
  local key = IModuleConf:getString("", "MarketActivity.TokenMallConvertKey")
  local https_header = "Content-Type: application/json;charset:utf-8"
  local jsonstr = table2json(data)
  local url = ClientUrl:GetUrlString("MisraDiscountMallService")
  ns_http.func.rpc_sort_md5_do_post(url, callback, key, jsonstr, true, userdata, nil, nil, https_header)
end

function DiscountMallInterface:getCommonParam()
  local _, common = url_addParams("")
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  local zone = zoneInfo and zoneInfo.Zone or ""
  common.zone = zone
  return common
end

function DiscountMallInterface:getDiscountRecords()
  local function resultCallBack(ret, code)
    MiniLog("getDiscountRecords", ret)
    
    local data = JSON:decode(ret)
    if data then
      if data.code == 0 and data.data.msl_get_status.code == 0 then
        local context = MNSandbox.SandboxContext()
        context:SetData_Bool("getRecord", true)
        GetInst("DiscountMallDataManager"):setDiscountMallDatas(data.data.msl_get_status.data)
        SandboxLua.eventDispatcher:Emit(nil, "get_discountmall_records", context)
      else
        ShowMsgCodeTips(SystemEnum.MisraDiscountMallService, data.data.msl_get_status.code, {addCode = true})
      end
    end
  end
  
  local data = {
    common_param = self:getCommonParam(),
    actions = {
      msl_get_status = {
        group_id = 1,
        shop_id = {
          GetInst("DiscountMallDataManager"):getMisraDiscountShopId()
        }
      }
    }
  }
  self:SendHttp(data, resultCallBack)
end

function DiscountMallInterface:addDiscountGroup(isAdvert)
  local function resultCallBack(ret, code)
    local data = JSON:decode(ret)
    
    if data then
      if data.code == 0 and data.data.msl_add_group.code == 0 then
        GetInst("DiscountMallDataManager"):setDiscountMallData(data.data.msl_add_group.data)
        local context = MNSandbox.SandboxContext()
        local dataMgr = GetInst("DiscountMallDataManager")
        local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
        local curGroupIndex = #data.data.msl_add_group.data.msl_data.card_group_list
        local conSumeConfig = dataMgr:getMisraDiscountGroupConsumeByGroupId(curGroupIndex)
        standReportEvent("93", "MALL_PAGE", "SwitchGroup", "success", {
          act_id = actid,
          extra_id = curGroupIndex,
          extra_id_type = "groupid",
          standby1 = isAdvert and 1 or conSumeConfig.currency_id == E_TokenMallCoinId.MiniCoin and 2 or 3,
          standby2 = conSumeConfig.currency_num
        })
        SandboxLua.eventDispatcher:Emit(nil, "get_discountmall_records", context)
      else
        local dataMgr = GetInst("DiscountMallDataManager")
        local data = dataMgr:getDiscountMallData()
        local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
        local curGroupIndex = #data.msl_data.card_group_list + 1
        local conSumeConfig = dataMgr:getMisraDiscountGroupConsumeByGroupId(curGroupIndex)
        standReportEvent("93", "MALL_PAGE", "SwitchGroup", "failed", {
          act_id = actid,
          extra_id = curGroupIndex,
          extra_id_type = "groupid",
          standby1 = isAdvert and 1 or conSumeConfig.currency_id == E_TokenMallCoinId.MiniCoin and 2 or 3,
          standby2 = conSumeConfig.currency_num,
          standby3 = data.data.msl_add_group.code
        })
        ShowMsgCodeTips(SystemEnum.MisraDiscountMallService, data.data.msl_add_group.code, {addCode = true})
      end
    end
  end
  
  local data = {
    common_param = self:getCommonParam(),
    actions = {
      msl_add_group = {
        is_advert = isAdvert and 1 or 0,
        shop_id = GetInst("DiscountMallDataManager"):getMisraDiscountShopId()
      }
    }
  }
  self:SendHttp(data, resultCallBack)
end

function DiscountMallInterface:randomDiscount(isGroup, groupId, index)
  local function resultCallBack(ret, code, userdata)
    local data = JSON:decode(ret)
    
    if data then
      if data.code == 0 and data.data.msl_random_skin.code == 0 then
        if userdata.is_group then
          local dataMgr = GetInst("DiscountMallDataManager")
          local oldData = dataMgr:getDiscountMallData().msl_data.card_group_list
          local newData = data.data.msl_random_skin.data.msl_data.card_group_list
          local curGroupIndex = #newData
          for key, value in pairs(oldData[curGroupIndex].group_list) do
            if value.skin_id == 0 then
              local cardData = newData[curGroupIndex].group_list[key]
              cardData.new_open = true
              local goodsConfig = dataMgr:getMisraDiscountGoodsByGoodsId(cardData.skin_id)
              if goodsConfig then
                local price = goodsConfig.goods_price - math.floor(cardData.discount / 100 * goodsConfig.goods_price)
                local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
                standReportEvent("93", "MALL_PAGE", "OpenBox", "success", {
                  act_id = actid,
                  extra_id = curGroupIndex,
                  extra_id_type = "groupid",
                  slot = key,
                  standby1 = cardData.skin_id,
                  standby2 = cardData.quality,
                  standby3 = cardData.discount,
                  standby4 = price
                })
              end
            end
          end
          dataMgr:setDiscountMallData(data.data.msl_random_skin.data)
          local context = MNSandbox.SandboxContext()
          context:SetData_Bool("allOpen", true)
          SandboxLua.eventDispatcher:Emit(nil, "get_discountmall_records", context)
        else
          local index = userdata.group_index
          local id = userdata.group_id
          local shopId = userdata.shop_id
          local mallData = GetInst("DiscountMallDataManager"):getDiscountMallData(shopId)
          local groupData = mallData.msl_data.card_group_list
          groupData[id].group_list[index].skin_id = data.data.msl_random_skin.data.skin_id
          groupData[id].group_list[index].discount = data.data.msl_random_skin.data.discount
          groupData[id].group_list[index].is_buy = data.data.msl_random_skin.data.is_buy
          groupData[id].group_list[index].new_open = true
          local context = MNSandbox.SandboxContext()
          context:SetData_Number("index", index)
          context:SetData_Number("id", id)
          SandboxLua.eventDispatcher:Emit(nil, "fresh_discountmall_record", context)
        end
      else
        ShowMsgCodeTips(SystemEnum.MisraDiscountMallService, data.data.msl_random_skin.code, {addCode = true})
      end
    end
  end
  
  local skinList = {}
  local skinDefs = GetInst("ShopDataManager"):GetSkinDefs()
  for i = 1, #skinDefs do
    local skinDef = skinDefs[i]
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    local flag = false
    if skinTime == -1 then
      if skinDef.ShowType then
        if skinDef.ShowType == 0 then
          flag = true
        end
      else
        flag = true
      end
    end
    if flag then
      table.insert(skinList, skinDef.UnlockItem)
    end
  end
  local shopId = GetInst("DiscountMallDataManager"):getMisraDiscountShopId()
  local data = {
    common_param = self:getCommonParam(),
    actions = {
      msl_random_skin = {
        skin_list = skinList,
        group_id = groupId - 1,
        seat_id = isGroup and -1 or index - 1,
        shop_id = shopId
      }
    }
  }
  local userdata = {
    is_group = isGroup,
    group_id = groupId,
    group_index = index,
    shop_id = shopId
  }
  self:SendHttp(data, resultCallBack, userdata)
end

function DiscountMallInterface:buyDiscountGoods(groupId, index, standreportdata)
  local function resultCallBack(ret, code, userdata)
    MiniLog("buyDiscountGoods ret is", ret)
    
    local data = JSON:decode(ret)
    if data then
      if data.code == 0 and data.data.msl_buy_seat.code == 0 then
        local index = userdata.group_index
        local id = userdata.group_id
        local shopId = userdata.shop_id
        local mallData = GetInst("DiscountMallDataManager"):getDiscountMallData(shopId)
        local groupData = mallData.msl_data.card_group_list
        if mallData.msl_data.index == -1 then
          mallData.msl_data.index = id - 1
        end
        for key, value in ipairs(groupData[id].group_list) do
          if value.skin_id == groupData[id].group_list[index].skin_id then
            value.is_buy = true
          end
        end
        local itemDef = ItemDefCsv:get(groupData[id].group_list[index].skin_id)
        local skinId = itemDef.ShowId
        local skinDef = RoleSkinCsv:get(skinId)
        standReportEvent("93", "BUY_POP_UP", "Confirm", "success", standreportdata)
        local context = MNSandbox.SandboxContext()
        context:SetData_Bool("buyItem", true)
        SandboxLua.eventDispatcher:Emit(nil, "get_discountmall_records", context)
        GetInst("UIManager"):Open("ShopGain", {
          gainType = 3,
          id = skinDef.ID,
          days = -1,
          num = 1
        })
      else
        standreportdata.standby4 = data.data.msl_buy_seat.code
        standReportEvent("93", "BUY_POP_UP", "Confirm", "failed", standreportdata)
        ShowMsgCodeTips(SystemEnum.MisraDiscountMallService, data.data.msl_buy_seat.code, {addCode = true})
      end
    end
  end
  
  local dataMgr = GetInst("DiscountMallDataManager")
  local shopId = dataMgr:getMisraDiscountShopId()
  local mallData = dataMgr:getDiscountMallData(shopId)
  local groupData = mallData.msl_data.card_group_list
  local cardData = groupData[groupId].group_list[index]
  local goodsConfig = dataMgr:getMisraDiscountGoodsByGoodsId(cardData.skin_id)
  local price = goodsConfig.goods_price - math.floor(cardData.discount / 100 * goodsConfig.goods_price)
  local data = {
    common_param = self:getCommonParam(),
    actions = {
      msl_buy_seat = {
        group_id = groupId - 1,
        seat_id = index - 1,
        shop_id = shopId,
        skin_id = cardData.skin_id,
        price = price
      }
    }
  }
  local userdata = {
    group_id = groupId,
    group_index = index,
    shop_id = shopId
  }
  self:SendHttp(data, resultCallBack, userdata)
end

function DiscountMallInterface:ReqDisCountMallConfig()
  local dynamicConfig = ConfigLoaderMgr:GetConfig(DynamicConfigName.discount_mall)
  local config = {}
  for key, value in pairs(dynamicConfig) do
    if self:CheckCanAdd(value) then
      config[value.id] = value
    end
  end
  GetInst("DiscountMallDataManager"):setConfig(config)
  local context = MNSandbox.SandboxContext()
  SandboxLua.eventDispatcher:Emit(nil, "get_discountmall_config", context)
  self:getDiscountRecords()
end

function DiscountMallInterface:CheckCanAdd(cfg)
  if not CanViewNoticeService:checkCanAdd2(cfg.conditions) then
    return false
  end
  if not CanViewNoticeService:checkCountryAndZone2(cfg.conditions) then
    return false
  end
  return true
end
