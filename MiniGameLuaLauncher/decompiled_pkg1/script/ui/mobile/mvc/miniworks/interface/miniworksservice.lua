local MiniWorksService = Class("MiniWorksService")
local instance

function MiniWorksService:GetInst()
  if instance == nil then
    instance = ClassList.MiniWorksService.instance()
  end
  return instance
end

function MiniWorksService:Init()
  self.define = {}
  self.data = {}
  self.define.rollingPicPath = "data/http/thumbs/%s"
  self.define.mainCommend = {
    choice = 1,
    toyou = 2,
    connoisseur = 3
  }
  self.define.commendDetail = {}
  self.define.commendDetail.orderNames = {
    GetS(25204),
    GetS(25205),
    GetS(25206),
    GetS(25207),
    GetS(25208)
  }
  self.define.commendDetail.typeNames = {
    [1] = "select",
    [2] = "creator",
    [3] = "expect"
  }
  self.data.picInfoData = {}
  self.data.picInfoData.loadStatus = 0
  self.data.picInfoData.picList = {}
  self.data.mainInfo = {}
  self.data.mainInfo.loadStatus = 0
  self.data.mainInfo.svrdata = {
    ids = {}
  }
  self.data.mainInfo.userdata = {
    [1] = {
      size = 12,
      size2 = 0,
      index = 1,
      onshow = {},
      hidelist = {}
    },
    [2] = {
      size = 8,
      size2 = 4,
      index = 1,
      onshow = {},
      hidelist = {}
    },
    [3] = {
      size = 4,
      size2 = 4,
      index = 1,
      onshow = {},
      hidelist = {}
    }
  }
  self.data.templateMaps = {}
  self.data.mapTemplatesData = {}
  self.data.commendData = {}
  self.data.ab_test = {}
  self:InitCommendDetailData()
end

function MiniWorksService:GetDef()
  return self.define
end

function MiniWorksService:GetDetailDef(tab, key)
  if not tab or not key then
    return {}
  end
  local table = self.define[tab]
  if not key then
    return table
  end
  return table[key]
end

function MiniWorksService:GetDetailOrderNames(commendType)
  if commendType == self.define.mainCommend.choice then
    self.define.commendDetail.orderNames[5] = GetS(25208)
  else
    self.define.commendDetail.orderNames[5] = GetS(25209)
  end
  return self.define.commendDetail.orderNames
end

function MiniWorksService:GetDataWithKey(tab)
  if not tab then
    return {}
  end
  return self.data[tab]
end

function MiniWorksService:GetDetailDataInfo(tab, key)
  if not key then
    return {}
  end
  local table = self:GetDataWithKey(tab)
  return table[key]
end

function MiniWorksService:ResetServiceStatus()
  if self.data.picInfoData.loadStatus ~= 2 then
    self.data.picInfoData.loadStatus = 0
  end
  if self.data.mainInfo.loadStatus ~= 2 then
    self.data.mainInfo.loadStatus = 0
  end
end

function MiniWorksService:DoMainCommendRandom(commendType)
  local commendData = self.data.mainInfo.userdata[commendType]
  if not commendData then
    return
  end
  local isOversea = get_game_env() >= 10
  local size, size2, datalist, svrdata, svrdata2 = commendData.size, commendData.size2, {}, {}, {}
  commendData.onshow = {}
  if commendType == self.define.mainCommend.choice then
    svrdata = self.data.mainInfo.svrdata.ids.select
    if not svrdata or type(svrdata) ~= "table" then
      return
    end
    local owid = 1
    while true do
      if not (size > #commendData.onshow) or #svrdata < 1 then
        break
      end
      if #svrdata < commendData.index then
        commendData.index = 1
      end
      owid = tonumber(svrdata[commendData.index])
      if commendData.hidelist[owid] or self:IsShieldMap(owid) then
        table.remove(svrdata, commendData.index)
        commendData.hidelist[owid] = nil
      else
        table.insert(commendData.onshow, owid)
        commendData.index = commendData.index + 1
      end
    end
    return
  elseif commendType == self.define.mainCommend.toyou then
    if self.data.mainInfo.svrdata.ids.creator_ai then
      svrdata = self.data.mainInfo.svrdata.ids.creator_ai
      size = commendData.size + commendData.size2
      local owid = 1
      while true do
        if not (size > #commendData.onshow) or #svrdata < 1 then
          break
        end
        if #svrdata < commendData.index then
          commendData.index = 1
        end
        owid = tonumber(svrdata[commendData.index])
        if commendData.hidelist[owid] or self:IsShieldMap(owid) then
          table.remove(svrdata, commendData.index)
          commendData.hidelist[owid] = nil
        else
          table.insert(commendData.onshow, owid)
          commendData.index = commendData.index + 1
        end
      end
      return
    end
    self:RemoveNoDetailIds(self.data.mainInfo.svrdata.ids.creator_top3, commendData.hidelist)
    self:RemoveNoDetailIds(self.data.mainInfo.svrdata.ids.creator, commendData.hidelist)
    svrdata = deep_copy_table(self.data.mainInfo.svrdata.ids.creator_top3)
    svrdata2 = deep_copy_table(self.data.mainInfo.svrdata.ids.creator)
    if not svrdata and not svrdata2 then
      return
    end
  elseif commendType == self.define.mainCommend.connoisseur then
    if self.data.mainInfo.svrdata.ids.expect_ai then
      svrdata = self.data.mainInfo.svrdata.ids.expect_ai
      size = commendData.size + commendData.size2
      local owid = 1
      while true do
        if not (size > #commendData.onshow) or #svrdata < 1 then
          break
        end
        if #svrdata < commendData.index then
          commendData.index = 1
        end
        owid = tonumber(svrdata[commendData.index])
        if commendData.hidelist[owid] or self:IsShieldMap(owid) then
          table.remove(svrdata, commendData.index)
          commendData.hidelist[owid] = nil
        else
          table.insert(commendData.onshow, owid)
          commendData.index = commendData.index + 1
        end
      end
      return
    end
    self:RemoveNoDetailIds(self.data.mainInfo.svrdata.ids.expect1, commendData.hidelist)
    self:RemoveNoDetailIds(self.data.mainInfo.svrdata.ids.expect2, commendData.hidelist)
    svrdata = deep_copy_table(self.data.mainInfo.svrdata.ids.expect1)
    svrdata2 = deep_copy_table(self.data.mainInfo.svrdata.ids.expect2)
    if not svrdata and not svrdata2 then
      return
    end
  end
  local index = 1
  for i = 1, size do
    if 0 < #svrdata then
      math.randomseed(tonumber(tostring(os.time()):reverse():sub(1, 6)))
      index = math.random(1, #svrdata)
      table.insert(commendData.onshow, tonumber(svrdata[index]))
      table.remove(svrdata, index)
    end
  end
  if size > #commendData.onshow then
    size2 = size2 + (size - #commendData.onshow)
  end
  for i = 1, size2 do
    if 0 < #svrdata2 then
      math.randomseed(tonumber(tostring(os.time()):reverse():sub(1, 6)))
      index = math.random(1, #svrdata2)
      table.insert(commendData.onshow, tonumber(svrdata2[index]))
      table.remove(svrdata2, index)
    end
  end
  print("enter here commendData.onshow = ", commendData.onshow)
end

function MiniWorksService:GetMainCommendRandom(commendType)
  if commendType < 1 or commendType > #self.data.mainInfo.userdata then
    return {}
  end
  return self.data.mainInfo.userdata[commendType].onshow
end

function MiniWorksService:RemoveNoDetailIds(datalist, hidelist)
  if not (datalist and hidelist) or type(datalist) ~= "table" or type(hidelist) ~= "table" then
    return
  end
  local hidenum = 0
  for k, v in pairs(hidelist) do
    if v then
      hidenum = hidenum + 1
    end
  end
  if hidenum <= 0 then
    return
  end
  local owid = 1
  for i = #datalist, 1, -1 do
    if hidenum <= 0 then
      return
    end
    owid = tonumber(datalist[i])
    if hidelist[owid] then
      table.remove(datalist, i)
      hidelist[owid] = nil
      hidenum = hidenum - 1
    end
  end
end

function MiniWorksService:InitCommendDetailData()
  for i = 1, 3 do
    local commendData = {}
    for j = 1, 9 do
      local typedata = {}
      for k = 1, 5 do
        local orderdata = {}
        for h = 1, 2 do
          local ascdes = {
            index = 0,
            data = {}
          }
          table.insert(orderdata, ascdes)
        end
        table.insert(typedata, orderdata)
      end
      table.insert(commendData, typedata)
    end
    table.insert(self.data.commendData, commendData)
  end
end

function MiniWorksService:GetCommendDetailData(commendType, label, order, ascdes)
  if commendType < 1 or 3 < commendType or label < 1 or 9 < label or order < 1 or 5 < order or ascdes < 1 or 2 < ascdes then
    return {}
  end
  return self.data.commendData[commendType][label][order][ascdes]
end

function MiniWorksService:RemoveCommendDetailEmptyIds(commendType, label, order, ascdes, owid)
  if commendType < 1 or 3 < commendType or label < 1 or 9 < label or order < 1 or 5 < order or ascdes < 1 or 2 < ascdes then
    return -1
  end
  if not self.data.commendData[commendType][label][order][ascdes].data then
    return -1
  end
  local data = self.data.commendData[commendType][label][order][ascdes].data
  for i = 1, #data do
    if owid == tonumber(data[i]) then
      if self.data.commendData[commendType][label][order][ascdes].index > 0 then
        self.data.commendData[commendType][label][order][ascdes].index = self.data.commendData[commendType][label][order][ascdes].index - 1
      end
      table.remove(self.data.commendData[commendType][label][order][ascdes].data, i)
      return i - 1
    end
  end
  return -1
end

function MiniWorksService:GetNeedLoadCommendDetailIds(commendType, label, order, ascdes)
  local commendData = self:GetCommendDetailData(commendType, label, order, ascdes)
  if not commendData or #commendData.data < commendData.index then
    return {}
  end
  local totalSize = #commendData.data
  local ids, wid = {}
  local maps = mapservice.mapInfoCache
  for i = 1, 20 do
    if totalSize <= commendData.index then
      break
    end
    commendData.index = commendData.index + 1
    wid = tonumber(commendData.data[commendData.index])
    if not maps[wid] then
      table.insert(ids, wid)
    end
  end
  return ids
end

function MiniWorksService:CheckIfMainIdsEmpty()
  if not self.data.mainInfo.svrdata.ids.select or #self.data.mainInfo.svrdata.ids.select == 0 then
    return true
  end
  return false
end

function MiniWorksService:CheckIfCacheOverTime()
  local now_ = getServerTime()
  self.data.mainInfo.idsLoadTime = self.data.mainInfo.idsLoadTime or 0
  local pastTime = ns_version and ns_version.first_page_cache_time or 300
  if now_ > self.data.mainInfo.idsLoadTime and pastTime < now_ - self.data.mainInfo.idsLoadTime then
    return true
  end
  return false
end

function MiniWorksService:ReqTopInfo()
  threadpool:work(function()
    if self.data.picInfoData.loadStatus == 0 then
      self.data.picInfoData.loadStatus = 1
      local file_name_, download_ = getLuaConfigFileInfo("homepage")
      
      local function resp(ret)
        self:RespMainPicInfo(ret)
      end
      
      ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.homepage, resp, "cdn")
    end
  end)
end

local requestid

function MiniWorksService:ReqMainInfo()
  if not self.data.mainInfo.svrdata.ids then
    self.data.mainInfo.svrdata.ids = {}
  end
  if self:CheckIfCacheOverTime() or self:CheckIfMainIdsEmpty() then
    if ReportMgr and ReportMgr.setExpInfo and generateRequestID then
      requestid = generateRequestID()
      ReportMgr:setExpInfo(nil, nil, requestid)
    end
    local top3_map_type = "0,0,0"
    if ns_advert and ns_advert.user_tag and ns_advert.user_tag.top3_map_type then
      top3_map_type = ns_advert.user_tag.top3_map_type
    end
    local url = mapservice.getserver() .. "/miniw/map/?act=get_fp_list&top3_map_type=" .. top3_map_type
    url = UrlAddAuth(url)
    local tbInfo = {}
    do
      local infoJson = GetClientInfo():getMobilePhoneInfo()
      if infoJson then
        local t_info = JSON:decode(infoJson)
        if t_info then
          tbInfo.device_type = ns_http.func.url_encode(t_info.Model or "")
          tbInfo.screen_res = t_info.WindowWidth .. "*" .. t_info.WindowHeigh
        end
      end
    end
    tbInfo.os_type = GetClientInfo():getPlatformStr() or ""
    tbInfo.net_type = GetClientInfo():getNetworkState() or ""
    if AccountManager.get_outer_ip_and_delay then
      local ip, accountDelay = AccountManager:get_outer_ip_and_delay()
      tbInfo.ipv4_code = ip or ""
    end
    if requestid then
      tbInfo.requestid = requestid
    end
    local str = ""
    for key, value in pairs(tbInfo) do
      str = str .. "&" .. key .. "=" .. value
    end
    url = url .. "&is_first=1&device_id=" .. (GetClientInfo():getDeviceID() or "") .. str
    local is_finish = false
    
    local function response(ret)
      is_finish = true
      self:RespMainInfo(ret)
      self:ReqTopInfo()
    end
    
    ns_http.func.rpc(url, response, nil, nil, true)
    if ns_data.alone_tips_show == false then
      threadpool:delay(5, function()
        if is_finish == false then
          ShowStandAloneTips(function()
            MiniWorksFrame_OnHide()
          end)
        end
      end)
    end
  elseif requestid and ReportMgr and ReportMgr.setExpInfo then
    ReportMgr:setExpInfo(nil, nil, requestid)
  end
end

function MiniWorksService:RespMainInfo(ret)
  if not (ret and ret.select) or #ret.select == 0 then
    if GetInst("UIManager"):GetCtrl("MiniWorksMain") then
      GetInst("UIManager"):GetCtrl("MiniWorksMain"):OnNotifyLoadError(true)
    end
    if GetInst("UIManager"):GetCtrl("HotMap") then
      GetInst("UIManager"):GetCtrl("HotMap"):OnNotifyLoadError(true)
    end
    if GetInst("UIManager"):GetCtrl("NewHotMap") then
      GetInst("UIManager"):GetCtrl("NewHotMap"):OnNotifyLoadError(true)
    end
    return
  end
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") and ret.map_type then
    self.data.mainInfo.mapType = {}
    local temp = self.data.mainInfo.mapType
    for k, v in ipairs(ret.creator_ai) do
      temp[v] = ret.map_type[k]
    end
  end
  self.data.mainInfo.svrdata.ids = ret
  self.data.mainInfo.idsLoadTime = getServerTime()
  if GetInst("UIManager"):GetCtrl("MiniWorksMain") then
    GetInst("UIManager"):GetCtrl("MiniWorksMain"):OnNotifyLoadError(false)
  end
  if GetInst("UIManager"):GetCtrl("HotMap") then
    GetInst("UIManager"):GetCtrl("HotMap"):OnNotifyLoadError(false)
  end
  if GetInst("UIManager"):GetCtrl("NewHotMap") then
    GetInst("UIManager"):GetCtrl("NewHotMap"):OnNotifyLoadError(false)
  end
  local commendType = self.define.mainCommend.choice
  for i = 1, 3 do
    commendType = i
    self:DoMainCommendRandom(commendType)
    self:ReqMainMaps(commendType, self:GetMainCommendRandom(commendType), {justRefresh = false, firstLoad = true})
  end
end

function MiniWorksService:RespMainPicInfo(ret)
  if ret and ret.pic_list and ret.recomment then
    self.data.picInfoData.loadStatus = 2
    ns_data.server_map_homepage = ret
    if ns_data.server_map_homepage and type(ns_data.server_map_homepage.creator) == "table" then
      resetLangText(ns_data.server_map_homepage.creator, "title")
    end
  else
    self.data.picInfoData.loadStatus = 3
    return
  end
  local picListTmp = {}
  local picList = ret.pic_list or {}
  for i = 1, #picList do
    if IsCheck_IPAndLangs(picList[i]) then
      local picture_data = {
        url = picList[i].pic,
        staytime = picList[i].staytime or 10,
        jump_type = picList[i].tp or 0,
        jump_id = picList[i].id or 0,
        action = picList[i].action,
        action_url = picList[i].action_url
      }
      table.insert(picListTmp, picture_data)
    end
  end
  if 0 < #picListTmp then
    self.data.picInfoData.picList = picListTmp
    if GetInst("UIManager"):GetCtrl("MiniWorksMain") then
      GetInst("UIManager"):GetCtrl("MiniWorksMain"):RefreshLunBoFrame(1, true)
    end
  end
end

function MiniWorksService:ReqMainMaps(commendType, owids, otherInfo)
  local isExpert = commendType == 3
  
  local function resp(maps, userdata)
    self:RespMainMaps(maps, userdata)
  end
  
  ReqMapInfo(owids, resp, {commendType = commendType, otherInfo = otherInfo}, {"normal", "select"}, isExpert)
end

function MiniWorksService:RespMainMaps(maps, userdata)
  if IsStandAloneMode() then
    return
  end
  local loadnum = type(maps) == "table" and #maps or 0
  if userdata.otherInfo.isDetail then
    if not userdata.otherInfo.notShowTips then
      if 0 < loadnum then
        ShowGameTips(GetS(25213, loadnum), 3)
      end
      if GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail") then
        GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):OnNotifyUpdateCell(userdata.otherInfo.ids)
      end
    end
  else
    if 0 < loadnum then
      local commendData = self.data.mainInfo.userdata[userdata.commendType]
      if commendData and commendData.onshow and commendData.hidelist then
        local mapsCache = mapservice.mapInfoCache
        local listdata, owid = commendData.onshow
        for i = #listdata, 1, -1 do
          owid = listdata[i]
          if not mapsCache[owid] then
            commendData.hidelist[owid] = owid
            table.remove(listdata, i)
          end
        end
      end
      if GetInst("UIManager"):GetCtrl("MiniWorksMain") then
        GetInst("UIManager"):GetCtrl("MiniWorksMain"):OnNotifyLoadDetailComplete(userdata.commendType)
      end
      if GetInst("UIManager"):GetCtrl("HotMap") then
        GetInst("UIManager"):GetCtrl("HotMap"):OnNotifyLoadDetailComplete(userdata.commendType)
      end
      if GetInst("UIManager"):GetCtrl("NewHotMap") then
        GetInst("UIManager"):GetCtrl("NewHotMap"):OnNotifyLoadDetailComplete(userdata.commendType)
      end
      if GetInst("MiniUIGuideMgr") then
        GetInst("MiniUIGuideMgr"):UpdateGuideRecommendMaps(maps)
      end
      if getglobal("RecommendMapFrame"):IsShown() then
        RecommendMapFrameUpDateList()
      end
      if getglobal("PopularRecommend"):IsShown() then
        GetInst("UIManager"):GetCtrl("PopularRecommend"):UpDateList()
      end
    end
    if not userdata.otherInfo.justRefresh and userdata.otherInfo.firstLoad then
      if self.data.loadnum == nil then
        self.data.loadnum = 0
      end
      self.data.loadnum = self.data.loadnum + 1
      if self.data.loadnum == 3 then
        threadpool:work(function()
          threadpool:wait(1)
          ReqTopicList()
          ReqCollectMaps()
          MiniworksGetSubscribeList(0)
        end)
      end
    end
  end
end

function MiniWorksService:ReqCommendDetailInfo(commendType, label, order)
  local url = mapservice.getserver() .. "/miniw/map/?act=getGFSecondPage&pType=" .. self.define.commendDetail.typeNames[commendType] .. "&order=" .. order .. "&label=" .. label
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    self:RespCommendDetailInfo(ret, userdata)
  end
  
  ns_http.func.rpc(url, response, {
    commendType = commendType,
    label = label,
    order = order
  }, nil, true)
end

function MiniWorksService:RespCommendDetailInfo(ret, userdata)
  if not ret then
    return
  end
  self:FilterShieldMaps(ret)
  for i = 1, 2 do
    local commendData = self.data.commendData[userdata.commendType][userdata.label][userdata.order][i]
    commendData.index = 0
    if i == 1 then
      commendData.data = ret
    else
      commendData.data = {}
      for j = #ret, 1, -1 do
        table.insert(commendData.data, ret[j])
      end
    end
  end
  if GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail") then
    GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):buildList()
  end
end

function MiniWorksService:ReqTemplateData(label, order)
  local url = mapservice.getserver() .. "/miniw/map/?act=get_minicode_map_list&order=" .. order .. "&label=" .. label
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    self:RespTemplateData(ret, userdata)
  end
  
  ns_http.func.rpc(url, response, {label = label, order = order}, nil, true)
end

function MiniWorksService:RespTemplateData(ret, userdata)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  self.data.templateMaps = {}
  for i = 1, #ret do
    local src = ret[i] or {}
    local map = CreateMapInfoFromHttpResp(src, nil, src.push_up3)
    if src.open_code then
      map.open_code = src.open_code
    end
    UpdateMapInfoFromHttpRespComment(map, src.comment)
    table.insert(self.data.templateMaps, map)
  end
  if GetInst("UIManager"):GetCtrl("MiniWorksTemplate") then
    GetInst("UIManager"):GetCtrl("MiniWorksTemplate"):RespMapList()
  end
end

function MiniWorksService:GetMapTemplateData()
  return self.data.mapTemplatesData
end

function MiniWorksService:ReqMapTemplateData(label, order, temp, callback, offset)
  local temp = temp or 1
  local newOrder = order
  if newOrder == 1 then
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=get_rank_template_list&order=" .. newOrder
  if temp == 3 then
    url = mapservice.getserver() .. "/miniw/map/?act=get_rank_template_list"
  end
  if label ~= nil and 1 < label then
    url = url .. "&label=" .. label
  end
  if temp ~= nil and 0 < temp then
    url = url .. "&temptype=" .. temp
  end
  if offset ~= nil and 0 <= offset then
    url = url .. "&offset=" .. offset
  end
  url = UrlAddAuth(url)
  
  local function response(ret, userdata)
    self:RespMapTemplateData(ret, userdata)
  end
  
  ns_http.func.rpc(url, response, {
    label = label,
    order = order,
    buyType = temp,
    offset = offset,
    callback = callback
  }, nil, true)
end

function MiniWorksService:RespMapTemplateData(ret, userdata)
  if not CheckHttpRpcRet(ret) then
    return
  end
  self.data.mapTemplatesData = {}
  local filter = {}
  if userdata.buyType == 3 and (not userdata.params or not userdata.params.isFromTemplete) then
    local inst = UGCGetInst("UGCRemoteConfig")
    local cfgs = inst:GetConfigByKey(inst.createWorldTemplete_1) or {}
    for i = 1, #cfgs do
      local cfg = cfgs[i]
      if cfg.mapId and type(cfg.mapId) == "number" and cfg.mapId > 0 then
        filter[cfg.mapId] = true
      end
    end
  end
  for i = 1, #ret do
    local src = ret[i] or {}
    local map = CreateMapInfoFromHttpResp(src, nil, src.push_up3)
    if src.open_code then
      map.open_code = src.open_code
    end
    UpdateMapInfoFromHttpRespComment(map, src.comment)
    if not filter[map.owid] then
      table.insert(self.data.mapTemplatesData, map)
    end
  end
  local mainCtrl = GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate")
  if mainCtrl then
    mainCtrl.mNeedCreateMapCount_r = #self.data.mapTemplatesData
  end
  if userdata.callback then
    userdata.callback(self.data.mapTemplatesData, userdata)
  end
end

function MiniWorksService:getMapType(id)
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") and self.data.mainInfo.mapType then
    return self.data.mainInfo.mapType[id]
  end
end

function MiniWorksService:IsShieldMap(mapID)
  local shieldMaps = getkv("MapShield") or {}
  for i = 1, #shieldMaps do
    if tostring(mapID) == tostring(shieldMaps[i].value) then
      return true
    end
  end
end

function MiniWorksService:FilterShieldMaps(roomMaps)
  local shieldMaps = getkv("MapShield") or {}
  for i = #roomMaps, 1, -1 do
    for j = 1, #shieldMaps do
      if tostring(roomMaps[i]) == tostring(shieldMaps[j].value) then
        table.remove(roomMaps, i)
        break
      end
    end
  end
end
