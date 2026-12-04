local MiNiMusicFestivalService = Class("MiNiMusicFestivalService")
local instance

function MiNiMusicFestivalService:GetInst()
  if instance == nil then
    instance = ClassList.MiNiMusicFestivalService.instance()
  end
  return instance
end

function MiNiMusicFestivalService:getRequireUrl(act, param, disable_param_key)
  local web = mapservice.getserver() .. "/miniw/mission"
  local url = string.format("%s?act=%s", web, act or "")
  local uin_ = AccountManager:getUin() or get_default_uin()
  local createTime_ = CSMgr:getAccountCreateTime()
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local apiid_ = GetClientInfo():GetAppId() or "nil"
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local default_param = {
    uin = uin_,
    createTime = createTime_,
    country = cnty_,
    apiid = apiid_,
    ver = ver_,
    lang = lang_
  }
  for k, v in pairs(default_param) do
    if not disable_param_key or not disable_param_key[k] then
      url = url .. "&" .. k .. "=" .. v
    end
  end
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  url = url .. "&" .. http_getS1(true)
  print("[MiNiMusicFestivalService:getRequireUrl] url:", url)
  return url
end

function MiNiMusicFestivalService:ReqMissionLuaConfig(call_back)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end

function MiNiMusicFestivalService:GetMusicTaskStatus(callback)
  local url = GetInst("UserTaskService"):getRequireUrl("concert_status")
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function MiNiMusicFestivalService:OpenUI(startIdx)
  if self.uin and self.uin == AccountManager:getUin() and IsSameDay(self.lastUpdateTime, getServerTime()) then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/MusicFestival",
      "miniui/miniworld/c_musicfestival"
    })
    GetInst("MiniUIManager"):OpenUI("MiNiMusicFestival", "miniui/miniworld/MusicFestival", "MiNiMusicFestivalAutoGen", {startIdx = startIdx})
    return
  end
  ShowLoadLoopFrame(true, "MiNiMusicFestivalService:OpenUI")
  self:GetMusicTaskStatus(function(retstr)
    local ret = safe_string2table(retstr)
    print("self:GetMusicTaskStatus ", ret)
    ShowLoadLoopFrame(false)
    threadpool:work(function()
      local dataMgr = GetInst("MiNiMusicFestivalDataMgr")
      while true do
        if not dataMgr.mengYuanMissionList then
          threadpool:wait(0.1)
        else
          if ret.ret ~= 0 then
            ShowGameTips(ret.msg)
            return
          end
          dataMgr:SetMusicItemNum(ret.msg.note_num)
          dataMgr:InitTaskStatus(ret.msg)
          dataMgr:CheckOwnSkinTask()
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/MusicFestival",
            "miniui/miniworld/c_musicfestival"
          })
          GetInst("MiniUIManager"):OpenUI("MiNiMusicFestival", "miniui/miniworld/MusicFestival", "MiNiMusicFestivalAutoGen", {startIdx = startIdx})
          self.uin = AccountManager:getUin()
          self.lastUpdateTime = getServerTime()
          return
        end
      end
    end)
  end)
end

function MiNiMusicFestivalService:UpdateTaskStatus(callback)
  self:GetMusicTaskStatus(function(retstr)
    local ret = safe_string2table(retstr)
    print("self:InitTaskStatus ", ret)
    if ret.ret ~= 0 then
      return
    end
    local dataMgr = GetInst("MiNiMusicFestivalDataMgr")
    dataMgr:SetMusicItemNum(ret.msg.note_num)
    dataMgr:InitTaskStatus(ret.msg)
    dataMgr:CheckOwnSkinTask()
    if callback then
      callback()
    end
  end)
end
