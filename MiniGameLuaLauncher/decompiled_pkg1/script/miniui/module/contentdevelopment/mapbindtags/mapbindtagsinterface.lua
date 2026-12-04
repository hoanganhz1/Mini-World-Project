local MapBindTagsInterface = Class("MapBindTagsInterface")
local instance

function MapBindTagsInterface:GetInst()
  if instance == nil then
    instance = ClassList.MapBindTagsInterface.instance()
    instance:AfterInit()
  end
  return instance
end

function MapBindTagsInterface:Init()
end

function MapBindTagsInterface:AfterInit()
  self.maxSelectedCnt = 7
end

function MapBindTagsInterface:ParseNode(node, mappingTab, infoTab)
  local parseRet = {}
  for subKey, subMappingTab in pairs(mappingTab) do
    parseRet[subKey] = {}
    if "controllers" == subKey then
      for _, value in ipairs(subMappingTab) do
        parseRet[subKey][value] = node:getController(value)
      end
    else
      for _, value in ipairs(subMappingTab) do
        if "table" == type(value) then
          parseRet[subKey][value[1]] = tolua.cast(node:getChild(value[1]), value[2] or "miniui.GComponent")
        else
          parseRet[subKey][value] = node:getChild(value)
        end
      end
    end
  end
  if infoTab then
    for key, value in pairs(parseRet) do
      infoTab[key] = value
    end
  end
  return parseRet
end

function MapBindTagsInterface:ReAddEventListener(obj, evtType, callBack)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  local evtListens = safe_string2table(customData.ReAddEventListeners or "") or {}
  local key = tostring(evtType)
  if evtListens[key] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, customData[key])
  end
  evtListens[key] = nil
  if callBack then
    evtListens[key] = GetInst("MiniUIEventDispatcher"):addEventListener(obj, evtType, callBack)
  end
  customData.ReAddEventListeners = table_tostring(evtListens)
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

function MapBindTagsInterface:IsTagCanShow(tag)
  if tag then
    local text = tag.content
    if (tag.status == 0 or tag.status == 2) and "string" == type(text) and text ~= "" then
      if self:IsOfficial(tag) or self:IsActivity(tag) then
        if DefMgr:checkFilterString(text) then
          return false
        else
          return true
        end
      elseif DefMgr:checkFilterString(text) or FilterMgr.GetFilterScore(text) then
        return false
      else
        return true
      end
    end
  end
  return false
end

function MapBindTagsInterface:OpenShareMapSelectTag(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/c_hpm_common_big0",
    "miniui/miniworld/c_hpm_commonicon",
    "miniui/miniworld/MapBindTag"
  })
  GetInst("MiniUIManager"):OpenUI("ShareMapSelectTag", "miniui/miniworld/MapBindTag", "ShareMapSelectTagAutoGen", param)
end

function MapBindTagsInterface:ReqContentByTagIds(taglist, userdata, callback)
  local callback = callback or function()
  end
  if taglist and next(taglist) then
    local url = mapservice.getserver()
    if 0 < #url and string.sub(url, -1) ~= "/" then
      url = url .. "/"
    end
    url = url .. "miniw/map_tag/?act=get_content_by_tagids&id_list="
    url = url .. table.concat(taglist, ",")
    url = UrlAddAuth(url)
    
    local function rsp(ret, userdata)
      callback(ret, userdata)
    end
    
    ns_http.func.rpc(url, rsp, userdata, nil, true)
  end
end

function MapBindTagsInterface:ReqTagOpList(userdata, callback)
  local url = mapservice.getserver()
  if 0 < #url and string.sub(url, -1) ~= "/" then
    url = url .. "/"
  end
  url = url .. "miniw/map_tag/?act=get_operation_list"
  url = UrlAddAuth(url)
  callback = callback or function()
  end
  
  local function rsp(ret, userdata)
    if ret and ret.code == 0 and ret.data then
      self.maxSelectedCnt = tonumber(ret.data.tag_max_count) or 7
    end
    callback(ret, userdata)
  end
  
  ns_http.func.rpc(url, rsp, userdata, nil, true)
end

function MapBindTagsInterface:SyncReqTagMaps(tag_id, rank_type, page, page_size, showLoadLoop)
  local url = mapservice.getserver() .. "/miniw/map_tag?&act=get_map_list_by_tagid"
  url = url .. "&tag_id=" .. tag_id
  url = url .. "&rank_type=" .. rank_type
  url = url .. "&page=" .. page
  url = url .. "&page_size=" .. page_size
  url = UrlAddAuth(url)
  showLoadLoop = showLoadLoop or false
  local reqRet = GetInst("GameHallDataManager"):SyncRpc(url, nil, true, showLoadLoop) or {}
  return reqRet
end

function MapBindTagsInterface:CheckHock(tag)
  local cfgkey = "mapTags"
  local tb = GetInst("VisualCfgMgr"):GetCfg(cfgkey, true) or {}
  tb = tb[cfgkey] or {}
  tb = tb.clickHock or {}
  tb = tb.list or {}
  for index, cfg in ipairs(tb) do
    while true do
      if "table" ~= type(cfg) then
        break
      end
      if not GetInst("GameHallToolInterface"):CheckTimeValidity(cfg.timeRange) then
        break
      end
      local matchValue = string_trim(cfg.matchV or "")
      if matchValue == "" then
        break
      end
      if cfg.matchT == "id" then
        if matchValue ~= tostring(tag.id) then
          break
        end
      elseif cfg.matchT ~= "word" or matchValue ~= tag.content then
        if true then
          break
        else
          break
        end
      end
      local matchLevels = {
        activity = false,
        official = false,
        custom = false
      }
      for index, value in ipairs(cfg.levels or {}) do
        matchLevels[value] = true
      end
      local levelMatched = false
      if self:IsActivity(tag) and matchLevels.activity then
        levelMatched = true
      elseif self:IsOfficial(tag) and matchLevels.official then
        levelMatched = true
      elseif matchLevels.custom then
        levelMatched = true
      end
      if not levelMatched then
        break
      end
      if type(cfg.matchAB) == "string" then
        local matchAB = string.gsub(cfg.matchAB, "%s+", "")
        if matchAB ~= "" then
          local abMatched = false
          local keys = string.split(matchAB, ",")
          for _, abkey in ipairs(keys) do
            abMatched = abMatched or ABTestMgr.IsABHitExpAccount(abkey)
          end
          if not abMatched then
            break
          end
        end
      end
      local jumpInfo = cfg.jumpInfo
      if "table" == type(jumpInfo) and jumpInfo.action ~= 0 then
        pcall(function()
          global_jump_ui(jumpInfo.action, jumpInfo.params, jumpInfo.string_code)
        end)
        return true, jumpInfo.closeBase
      end
      do break end
      break
    end
  end
  return false, false
end

function MapBindTagsInterface:DealwithTagInfo(data)
  if data then
    tag = table.clone(data)
    tag.id = data.tag_id
    return tag
  end
end

function MapBindTagsInterface:AsyncOpenTagMapsUI(tag, showedCb, closeCb)
  if not tag then
    return false
  end
  tag = table.clone(tag)
  tag.rptInfo = nil
  local hocked, closebase = self:CheckHock(tag)
  if hocked then
    return closebase
  end
  threadpool:work(function()
    local ret = self:SyncReqTagMaps(tag.id, 1, 0, 1, true)
    if ret.code == 0 and ret.data then
      tag.map_count = math.max(0, tonumber(ret.data.num) or 0)
      if not tag.play_count then
        tag.play_count = math.max(0, tonumber(ret.data.play_count) or 0)
      end
      local param = {
        tag = tag,
        exInfo = {
          closeCb = closeCb or function()
          end
        }
      }
      if ClientCurGame and ClientCurGame:isInGame() then
        return
      end
      self:CloseTagMapsUI()
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_hpm_common",
        "miniui/miniworld/c_hpm_common_big0",
        "miniui/miniworld/c_hpm_commonicon",
        "miniui/miniworld/MapBindTag"
      })
      GetInst("MiniUIManager"):OpenUI("TagMaps", "miniui/miniworld/MapBindTag", "TagMapsAutoGen", param)
      if "function" == type(showedCb) then
        showedCb()
      end
    else
      ShowGameTips(GetS(25262))
    end
  end)
  return false
end

function MapBindTagsInterface:ReqIsCollectTag(tag_id, userdata, callback)
  local callback = callback or function()
  end
  local url = mapservice.getserver() .. "miniw/map_tag?&act=is_collect_tag"
  url = url .. "&tag_id=" .. tag_id
  url = UrlAddAuth(url)
  
  local function rsp(ret, userdata)
    callback(ret, userdata)
  end
  
  ns_http.func.rpc(url, rsp, userdata, nil, true)
end

function MapBindTagsInterface:ReqCollectTag(tag_id, userdata, callback)
  local callback = callback or function()
  end
  local url = mapservice.getserver() .. "miniw/map_tag?&act=collect_map_tag"
  url = url .. "&tag_id=" .. tag_id
  url = UrlAddAuth(url)
  
  local function rsp(ret, userdata)
    callback(ret, userdata)
  end
  
  ns_http.func.rpc(url, rsp, userdata, nil, true)
end

function MapBindTagsInterface:ReqCancelCollectTag(tag_id, userdata, callback)
  local callback = callback or function()
  end
  local url = mapservice.getserver() .. "miniw/map_tag?&act=cancel_collect_map_tag"
  url = url .. "&tag_id=" .. tag_id
  url = UrlAddAuth(url)
  
  local function rsp(ret, userdata)
    callback(ret, userdata)
  end
  
  ns_http.func.rpc(url, rsp, userdata, nil, true)
end

function MapBindTagsInterface:ReqRelationCollectTag(tag_id, userdata, callback)
  local callback = callback or function()
  end
  local url = mapservice.getserver() .. "miniw/map_tag?&act=get_relation_tag_list"
  url = url .. "&tag_id=" .. tag_id
  url = UrlAddAuth(url)
  
  local function rsp(ret, userdata)
    callback(ret, userdata)
  end
  
  ns_http.func.rpc(url, rsp, userdata, nil, true)
end

function MapBindTagsInterface:ReqGetCollectTagList(param, callback)
  local callback = callback or function()
  end
  local page, page_size = param.page, param.size
  local url = mapservice.getserver() .. "miniw/map_tag?&act=get_collect_tag_list"
  url = url .. "&page=" .. page
  url = url .. "&page_size=" .. page_size
  url = UrlAddAuth(url)
  
  local function rsp(ret, page)
    callback(ret, page)
  end
  
  ns_http.func.rpc(url, rsp, page, nil, true)
end

function MapBindTagsInterface:SyncReqSearchTag(content)
  local url = mapservice.getserver() .. "miniw/map_tag?&act=search_tag"
  url = url .. "&content=" .. content
  url = UrlAddAuth(url)
  local reqRet = GetInst("GameHallDataManager"):SyncRpc(url, 10, true, true) or {}
  return reqRet
end

function MapBindTagsInterface:ReqCheckContentList(data, callback)
  local callback = callback or function()
  end
  local url = mapservice.getserver() .. "miniw/map_tag?&act=check_content_list"
  url = url .. "&content_list=" .. data.content
  url = url .. "&world_type=" .. data.worldtype
  url = url .. "&map_create_time=" .. data.createtime
  url = UrlAddAuth(url)
  
  local function rsp(ret)
    callback(ret)
  end
  
  ns_http.func.rpc(url, rsp, nil, nil, true)
end

function MapBindTagsInterface:CloseTagMapsUI()
  GetInst("MiniUIManager"):CloseUI("TagMapsAutoGen")
end

function MapBindTagsInterface:IsOfficial(tag)
  if "table" == type(tag) then
    return tag.level == 1
  end
  return false
end

function MapBindTagsInterface:IsActivity(tag)
  if "table" == type(tag) then
    return tag.level == 2
  end
  return false
end

function MapBindTagsInterface:GetTagSortValue(tag)
  if self:IsActivity(tag) then
    return 20
  elseif self:IsOfficial(tag) then
    return 10
  end
  return 0
end

function MapBindTagsInterface:GetTagRptBy2(tag)
  if self:IsActivity(tag) then
    return 2
  elseif self:IsOfficial(tag) then
    return 0
  end
  return 1
end
