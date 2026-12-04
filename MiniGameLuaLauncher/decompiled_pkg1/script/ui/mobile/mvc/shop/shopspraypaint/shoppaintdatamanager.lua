local ShopPaintDataManager = Class("ShopPaintDataManager")
local instance

function ShopPaintDataManager:GetInst()
  if instance == nil then
    instance = ClassList.ShopPaintDataManager.instance()
  end
  return instance
end

function ShopPaintDataManager:InitData(param)
  self.sortTypeTbl = self.sortTypeTbl or {
    timeAscend = 1,
    tiemDescend = 2,
    priceAscend = 3,
    priceDescend = 4
  }
  if not self.allPaintTbl then
    self.allPaintTbl = {}
    local curTime = AccountManager:getSvrTime()
    for i, v in ipairs(ns_paint_config.painting_shop or {}) do
      local condition1 = v.begintime == 0 and v.endTime == 0
      local condition2 = curTime >= v.begintime and curTime <= v.endTime
      local condition3 = GetClientInfo():clientVersion() >= GetClientInfo():clientVersionFromStr(v.clt_version)
      if (condition1 or condition2) and condition3 then
        local value = table.clone(v)
        local expired_time = -1
        for m, n in pairs(ns_paint_config.painting_time or {}) do
          if value.item_id == n.item_id then
            value.expired_time = n.expired_time
            break
          end
        end
        local itemData = DefMgr:getItemDef(value.item_id)
        if itemData then
          value.name = itemData.Name
          self.allPaintTbl[#self.allPaintTbl + 1] = value
        end
      end
    end
  end
  for spray_id, v in pairs(param.ownedPaintInfo or {}) do
    local data = v
    v.spray_id = spray_id
    self:addOwnedPaint(data)
  end
end

function ShopPaintDataManager:RequestOwnedInfo(bFirst)
  if bFirst then
    self.allPaintTbl = nil
  end
  
  local function callback(ret)
    if ret and ret.ret == 0 and ret.data then
      GetInst("ShopPaintDataManager"):InitData({
        ownedPaintInfo = ret.data
      })
    end
  end
  
  local temp_url = g_http_root .. "miniw/business?"
  local reqParams = {
    act = "painting_pic_data"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, callback, nil, nil, false, true)
end

function ShopPaintDataManager:GetSortTypeTbl()
  return self.sortTypeTbl
end

function ShopPaintDataManager:GetSortPartTbl()
  self.sortPartTbl = self.sortPartTbl or {
    {
      name = GetS(30031)
    },
    {
      name = GetS(30032)
    },
    {
      name = GetS(30033)
    },
    {
      name = GetS(30034)
    }
  }
  return self.sortPartTbl
end

function ShopPaintDataManager:addOwnedPaint(data)
  for k, v in pairs(self.allPaintTbl or {}) do
    if v.spray_id == data.spray_id then
      v.ownedTime = data.ownedTime
    end
  end
end

function ShopPaintDataManager:GetDataBySortType(sortTbl, sortType)
  local data = copy_table(sortTbl)
  table.sort(data, function(v1, v2)
    if sortType == self.sortTypeTbl.timeAscend then
      return GetClientInfo():clientVersionFromStr(v1.clt_version) > GetClientInfo():clientVersionFromStr(v2.clt_version)
    elseif sortType == self.sortTypeTbl.tiemDescend then
      return GetClientInfo():clientVersionFromStr(v1.clt_version) < GetClientInfo():clientVersionFromStr(v2.clt_version)
    elseif sortType == self.sortTypeTbl.priceAscend or sortType == self.sortTypeTbl.priceDescend then
      local costNum1 = v1.cost_num
      local costNum2 = v2.cost_num
      if v1.cost_type == 2 then
        costNum1 = costNum1 * 100
      end
      if v2.cost_type == 2 then
        costNum2 = costNum2 * 100
      end
      if sortType == self.sortTypeTbl.priceAscend then
        return costNum1 > costNum2
      elseif sortType == self.sortTypeTbl.priceDescend then
        return costNum1 < costNum2
      end
    else
      return false
    end
  end)
  return data
end

function ShopPaintDataManager:GetAllShopSprayPaintTbl(sortType)
  if sortType then
    return self:GetDataBySortType(self.allPaintTbl or {}, sortType)
  else
    return self.allPaintTbl
  end
end

function ShopPaintDataManager:GetNotBuyShopSprayPaintTbl(sortType)
  local notBuyPaintTbl = {}
  for k, v in ipairs(self.allPaintTbl or {}) do
    if not v.ownedTime or v.ownedTime and v.ownedTime ~= -1 then
      notBuyPaintTbl[#notBuyPaintTbl + 1] = v
    end
  end
  if sortType then
    return self:GetDataBySortType(notBuyPaintTbl, sortType)
  else
    return notBuyPaintTbl
  end
end

function ShopPaintDataManager:GetOwnedShopSprayPaintTbl()
  local ownedPaintTbl = {}
  for k, v in ipairs(self.allPaintTbl or {}) do
    if v.ownedTime and v.expired_time == -1 then
      local bFind = false
      for m, n in ipairs(ownedPaintTbl) do
        if v.spray_id == n.spray_id then
          bFind = true
          break
        end
      end
      if not bFind then
        ownedPaintTbl[#ownedPaintTbl + 1] = v
      end
    end
  end
  return ownedPaintTbl
end

function ShopPaintDataManager:CheckOwnedData()
  for k, v in ipairs(self.allPaintTbl or {}) do
    if v.ownedTime and v.ownedTime ~= -1 and v.ownedTime - AccountManager:getSvrTime() <= 0 then
      v.ownedTime = nil
    end
  end
end
