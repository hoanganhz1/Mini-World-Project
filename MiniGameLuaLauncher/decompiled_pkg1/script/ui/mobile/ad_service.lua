local AdService = Class("AdService")
local instance

function AdService:GetInst()
  if instance == nil then
    instance = ClassList.AdService.instance()
  end
  return instance
end

function AdService:Init()
end

function AdService:InitAllAdConfig()
  local function callback(ret)
    if ret and ret.ret == 0 then
      if ret.data and ret.data.config and ret.data.bouns and ret.data.web_update_config then
        if not self.web_update_config or self.web_update_config < ret.data.web_update_config then
          print("InitAllAdConfig callback web_update_config = " .. ret.data.web_update_config .. ", config = ", ret.data.config)
          
          self.config = ret.data.config
          self.bouns = ret.data.bouns
          self.web_update_config = ret.data.web_update_config
          ad_data_new.refreshAllPriorityAdInfo()
        else
          print("InitAllAdConfig callback config time error = ", ret.data.web_update_config, self.web_update_conf)
        end
      end
    else
      print("InitAllAdConfig callback config is nil")
    end
  end
  
  local url = g_http_root .. "miniw/business_advert?"
  local params = {
    act = "ad_config_business"
  }
  local paramsStr, md5 = http_getParamMD5(params)
  url = url .. paramsStr .. "&md5=" .. md5
  print("AdService InitAllAdConfig url = ", url)
  ns_http.func.rpc(url, callback, nil, nil, true, true)
end

function AdService:GetAllAdConfig()
  return self.config
end

function AdService:GetAdPlatformIdList()
  local l, m = {}, {}
  if self.config then
    for k, v in pairs(self.config) do
      if type(v) == "table" and v.platform_id then
        m[v.platform_id] = {
          cycling_range = v.cycling_range or 0,
          cycling_range_count = v.cycling_range_count or 0
        }
      end
    end
    for k, v in pairs(m) do
      table.insert(l, k)
    end
  end
  return l, m
end

function AdService:GetAdConfig(position_id)
  if position_id and self.config and self.config[position_id] then
    print("AdService:GetAdConfig position_id = ", position_id, ", config = ", self.config[position_id])
    return self.config[position_id]
  end
  print("AdService:GetAdConfig position_id = ", position_id, ", config = nil")
  return nil
end

function AdService:GetAdTypeByAdId(position_id)
  if position_id and self.config then
    if self.config[position_id] then
      print("AdService:GetAdTypeByAdId, position_id = " .. position_id .. ", ad_type = " .. self.config[position_id].ad_type .. ", advert_platform_id = " .. self.config[position_id].advert_platform_id)
      return self.config[position_id].ad_type, self.config[position_id].advert_platform_id
    else
      print("AdService:GetAdTypeByAdId, position_id = " .. position_id .. ", config[" .. position_id .. "] is nil")
    end
  end
  print("AdService:GetAdTypeByAdId position_id = ", position_id, " failed, config is nil")
  return nil, nil
end

function AdService:GetAdTriggerPriority(position_id)
  if position_id and self.config and self.config[position_id] then
    print("AdService:GetAdTriggerPriority position_id = ", position_id, ", trigger_priority = ", self.config[position_id].trigger_priority)
    return self.config[position_id].trigger_priority
  end
  print("AdService:GetAdTriggerPriority position_id = ", position_id, " failed")
  return nil, nil
end

function AdService:GetAdInfo(position_id, cb)
  if not position_id then
    return
  end
  local ad_id = position_id
  local _, platform_id
  if type(position_id) == "table" then
    ad_id = position_id[1]
    local ad, count = "", #position_id
    for i = 1, count do
      if not platform_id then
        _, platform_id = self:GetAdTypeByAdId(position_id[i])
      end
      if self:GetAdTypeByAdId(position_id[i]) then
        if i < count then
          ad = ad .. position_id[i] .. "_"
        else
          ad = ad .. position_id[i]
        end
      end
    end
    position_id = ad
  else
    _, platform_id = self:GetAdTypeByAdId(position_id)
  end
  
  local function callback(ret)
    if ret and ret.ret == 0 and ret.data then
      print("AdService GetAdInfo callback ad_info = ", ret.data)
      if cb and type(cb) == "function" then
        if type(position_id) == "table" then
          cb(ret.data)
        else
          cb(ret.data and (ret.data[position_id] or ret.data) or nil)
          ad_data_new.SetAdInfoByPosId(position_id, ret.data and (ret.data[position_id] or ret.data) or nil)
        end
      end
      if ret.data[ad_id] and ret.data[ad_id].web_update_config ~= self.web_update_config then
        GetInst("AdService"):InitAllAdConfig()
      end
      NewBPAdvertMgr:PreloadAdvert()
    else
      print("AdService GetAdInfo callback failed")
      if cb and type(cb) == "function" then
        cb()
      end
    end
  end
  
  if position_id and platform_id then
    local url = g_http_root .. "miniw/business_advert?"
    local params = {
      act = "ad_position_info_business",
      position_id = position_id,
      platform_id = platform_id
    }
    local paramsStr, md5 = http_getParamMD5(params)
    url = url .. paramsStr .. "&md5=" .. md5
    print("AdService GetAdInfo position_id = ", position_id, " url = ", url)
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  end
end

function AdService:IsAdCanShow(position_id, cb, extraInfo, bIgnoreAdLoad)
  local function callback(ad_info)
    local result = ad_data_new.canShow(position_id, ad_info, extraInfo, bIgnoreAdLoad) or false
    
    print("AdService IsAdCanShow position_id = ", position_id, ", result = ", result)
    if cb and type(cb) == "function" then
      cb(result, ad_info)
    end
  end
  
  local _, platform_id = self:GetAdTypeByAdId(position_id)
  if not platform_id and cb and type(cb) == "function" then
    cb(false)
  end
  print("AdService IsAdCanShow position_id = ", position_id)
  self:GetAdInfo(position_id, callback)
end

function AdService:Ad_Show(position_id, cb)
  if not position_id or position_id <= 0 then
    return
  end
  
  local function callback(ret)
    if ret and ret.ret == 0 then
      print("AdService Ad_Show position_id = ", position_id, "result = success")
      if cb and type(cb) == "function" then
        cb()
      end
    else
      print("AdService Ad_Show position_id = ", position_id, "result = failed")
    end
  end
  
  local _, platform_id = self:GetAdTypeByAdId(position_id)
  if platform_id then
    local url = g_http_root .. "miniw/business_advert?"
    local params = {
      act = "ad_show_business",
      position_id = position_id,
      platform_id = platform_id
    }
    local paramsStr, md5 = http_getParamMD5(params)
    url = url .. paramsStr .. "&md5=" .. md5
    print("AdService Ad_Show position_id = ", position_id, " url = ", url)
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  end
end

function AdService:Ad_StartPlay(position_id, cb)
  if not position_id or position_id <= 0 then
    return
  end
  
  local function callback(ret)
    if ret and ret.ret == 0 then
      print("AdService:Ad_StartPlay position_id = ", position_id, " success")
      if cb and type(cb) then
        cb()
      end
      if ret.data and ret.data.web_update_config ~= self.web_update_config then
        GetInst("AdService"):InitAllAdConfig()
      end
    else
      print("AdService:Ad_StartPlay position_id = ", position_id, " failed")
    end
  end
  
  local _, platform_id = self:GetAdTypeByAdId(position_id)
  if platform_id then
    local url = g_http_root .. "miniw/business_advert?"
    local params = {
      act = "ad_start",
      position_id = position_id,
      platform_id = platform_id
    }
    local paramsStr, md5 = http_getParamMD5(params)
    url = url .. paramsStr .. "&md5=" .. md5
    print("AdService Ad_StartPlay position_id = ", position_id, " url = ", url)
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  end
end

function AdService:Ad_Finish(position_id, cb)
  if not position_id or position_id <= 0 then
    return
  end
  
  local function callback(ret)
    if ret and ret.ret == 0 then
      print("AdService Ad_Finish position_id = ", position_id, " result = success, ad_info = ", ret.data)
      if cb and type(cb) then
        cb(ret.data and (ret.data[position_id] or ret.data) or nil)
        ad_data_new.SetAdInfoByPosId(position_id, ret.data and (ret.data[position_id] or ret.data) or nil)
      end
    else
      print("AdService Ad_Finish position_id = ", position_id, " result = failed")
    end
  end
  
  local _, platform_id = self:GetAdTypeByAdId(position_id)
  if platform_id then
    local url = g_http_root .. "miniw/business_advert?"
    local params = {
      act = "ad_finish_business",
      position_id = position_id,
      platform_id = platform_id
    }
    local paramsStr, md5 = http_getParamMD5(params)
    url = url .. paramsStr .. "&md5=" .. md5
    print("AdService Ad_Finish position_id = ", position_id, " url = ", url)
    ns_http.func.rpc(url, callback, nil, nil, true, true)
  end
end
