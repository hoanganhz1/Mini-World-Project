local MagicForgeActService = ClassEx("MagicForgeActService")
local instance

function MagicForgeActService:GetInst()
  if instance == nil then
    instance = ClassList.MagicForgeActService.instance()
  end
  return instance
end

function MagicForgeActService:Init()
end

function MagicForgeActService:ReqGetForgeStatus(callback)
  threadpool:work(function()
    local url = self:getUrl("forge_get_status")
    ns_http.func.rpc(url, callback, nil, nil, 2, true)
  end)
end

function MagicForgeActService:ReqForgeItemExchange(count, callback)
  threadpool:work(function()
    local url = self:getUrl("forge_item_exchange", {count = count})
    ns_http.func.rpc(url, callback, nil, nil, 2, true)
  end)
end

function MagicForgeActService:ReqInitForge(callback)
  threadpool:work(function()
    local url = self:getUrl("forge_init_forge")
    ns_http.func.rpc(url, callback, nil, nil, 2, true)
  end)
end

function MagicForgeActService:ReqRandForge(isFree, callback)
  threadpool:work(function()
    local url = self:getUrl("forge_rand_forge", {
      type = isFree and 0 or 1
    })
    ns_http.func.rpc(url, callback, nil, nil, 2, true)
  end)
end

function MagicForgeActService:ReqForgeGetReward(index, callback)
  threadpool:work(function()
    local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
    local reward = GetInst("MagicForgeActInterface"):GetRewardByLevel(level)
    local param = {}
    param.item_index = index
    param.item_id = reward[index].id
    param.item_num = reward[index].num
    local url = self:getUrl("forge_get_reward", param)
    ns_http.func.rpc(url, callback, nil, nil, 2, true)
  end)
end

function MagicForgeActService:ReqForgeExchangeReward(id, count, callback)
  threadpool:work(function()
    local goods, index = GetInst("MagicForgeActInterface"):GetShopGoodsById(id)
    local param = {}
    param.item_index = index
    param.item_id = goods.id
    param.item_num = goods.num
    param.count = count
    local url = self:getUrl("forge_exchange_reward", param)
    ns_http.func.rpc(url, callback, nil, nil, 2, true)
  end)
end

local function urlEncode(s)
  s = string.gsub(s, "([^%w%.%- _])", function(c)
    return string.format("%%%02X", string.byte(c))
  end)
  return string.gsub(s, " ", "+")
end

function MagicForgeActService:getUrl(act, param)
  local url = mapservice.getserver() .. "miniw/mission?"
  local reqParams = {act = act}
  if param then
    for key, value in pairs(param) do
      reqParams[key] = urlEncode(value)
    end
  end
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  return url
end
