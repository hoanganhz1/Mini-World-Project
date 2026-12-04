local NewbieSocialDataMgr = Class("NewbieSocialDataMgr")
local instance

function NewbieSocialDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.NewbieSocialDataMgr.instance()
  end
  return instance
end

function NewbieSocialDataMgr:Init()
  self.uin = AccountManager:getUin()
  self.init = true
  self.data = {}
  self.data.popTimes = getkv("newbiesocialpoptimes") or 0
  self.data.dayPop = getkv("newbiesocialdaypoptimes") or {lastTime = 0, popTimes = 0}
  self.data.playTimes = 0
  self.initAb = false
end

function NewbieSocialDataMgr:Reset()
  self:Init()
end

function NewbieSocialDataMgr:OnDataCallback(data)
  self.data = data
end

function NewbieSocialDataMgr:GetData()
  return self.data
end

function NewbieSocialDataMgr:GetPopTimes()
  if not self.init or self.uin ~= AccountManager:getUin() then
    self:Init()
  end
  return self.data.popTimes
end

function NewbieSocialDataMgr:SavePopTimes()
  setkv("newbiesocialpoptimes", self:GetPopTimes())
end

function NewbieSocialDataMgr:GetDayPopTimes()
  if not self.init or self.uin ~= AccountManager:getUin() then
    self:Init()
  end
  return self.data.dayPop
end

function NewbieSocialDataMgr:SaveDayPopTimes()
  setkv("newbiesocialdaypoptimes", self:GetDayPopTimes())
end

function NewbieSocialDataMgr:GetAccountCreateTime()
  local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  return createTime
end

function NewbieSocialDataMgr:GetPlayTimes()
  if not self.init or self.uin ~= AccountManager:getUin() then
    self:Init()
  end
  return self.data.playTimes or 0
end

function NewbieSocialDataMgr:IncPlayTimes()
  if not self.init or self.uin ~= AccountManager:getUin() then
    self:Init()
  end
  self.data.playTimes = self.data.playTimes + 1
end

function NewbieSocialDataMgr:GetSwitch()
  if not self.conf or self.conf.onoff == 0 then
    return false
  end
  return true
end

function NewbieSocialDataMgr:CanPopUi()
  if not self:GetSwitch() then
    return false
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    return false
  end
  local times = self:GetPopTimes()
  if 4 <= times then
    return false
  end
  local dayPop = self:GetDayPopTimes()
  if not IsSameDay(dayPop.lastTime, getServerTime()) then
    dayPop.popTimes = 0
    self:SaveDayPopTimes()
  end
  if IsSameDay(self:GetAccountCreateTime(), getServerTime()) then
    if dayPop.popTimes == 0 then
      return true
    end
    if dayPop.popTimes >= 2 then
      return false
    end
    if dayPop.popTimes ~= 0 and self:GetPlayTimes() < 3 then
      return false
    end
    return true
  end
  if dayPop.popTimes >= 1 then
    return false
  end
  if 2 > self:GetPlayTimes() then
    return false
  end
  return true
end

function NewbieSocialDataMgr:ReqRecommendData()
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local now_ = os.time()
  local url = mapservice.getserver() .. "/miniw/social_proxy?cmd=get_recommend_user"
  threadpool:work(function()
    local md5 = gFunc_getmd5(now_ .. s2 .. uin_)
    local token = gFunc_getmd5(now_ .. s2t .. uin_)
    url = url .. s2t .. "&time=" .. now_ .. "&token=" .. token .. "&ver=" .. (GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil") .. "&uin=" .. uin_ .. "&game_section=" .. GetInst("GameHallDataManager"):SyncGetRoomConfig() .. "&auth=" .. md5
    ns_http.func.rpc_string_raw(url, function(retstr)
      local ret = JSON:decode(retstr)
      print(" NewbieSocialDataMgr get_recommend_user ", ret)
      if not ret or not ret.user_list then
        return
      end
      if ret.result == 0 then
        local uin
        for i, v in ipairs(ret.user_list) do
          if string.len(v.room_id) > 20 then
            uin = v.uin
          end
        end
        if get_game_env() == 1 then
          uin = 1000068290
        end
        if not uin then
          return
        end
        threadpool:work(function()
          local csroomdesc = GetInst("RoomService"):ReqQuickUpPlayerRoomInfo(uin)
          print(" cs room desc ", uin, csroomdesc)
          if not csroomdesc then
            return
          end
          local url = g_http_root_map .. "miniw/profile/?act=getProfile&op_uin=" .. uin .. "&fast=10&" .. http_getS1Map()
          local ret = GetInst("RoomService"):SyncRpc(url)
          print(" get profile ret ", ret)
          if not ret or not ret.profile then
            return
          end
          local data = {
            title1 = GetS(500084),
            title2 = ret.profile.RoleInfo.NickName,
            playerProfile = ret.profile.RoleInfo,
            uin = uin,
            title4 = csroomdesc.room_name,
            confirmFunc = function()
              threadpool:work(function()
                csroomdesc.lcl_outTime = os.time() + 1
                GetInst("RoomService"):EnterRoomByDesc(0, false, csroomdesc)
                if not IsMyFriend(uin) then
                  AddUinAsFriend(uin)
                end
              end)
            end
          }
          self:PopUI(data)
        end)
      end
    end, nil, nil, false)
  end)
end

function NewbieSocialDataMgr:OnNewbieGuideEnd()
  threadpool:work(function()
    local delay = self.conf.show_guide_delay or 16
    threadpool:wait(delay)
    if self:GetABTest() and self:CanPopUi() then
      self:ReqRecommendData()
    end
  end)
end

function NewbieSocialDataMgr:PopUI(data)
  if ClientCurGame and ClientCurGame:isInGame() then
    return
  end
  local dayPop = self:GetDayPopTimes()
  dayPop.lastTime = getServerTime()
  dayPop.popTimes = dayPop.popTimes + 1
  self:SaveDayPopTimes()
  self.data.popTimes = self.data.popTimes + 1
  self:SavePopTimes()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_Novicesocial",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("Comp_Popup", "miniui/miniworld/c_Novicesocial", "Comp_PopupAutoGen", data)
end

function NewbieSocialDataMgr:OnGameEnd()
  self:IncPlayTimes()
  threadpool:work(function()
    threadpool:wait(2)
    if self:GetABTest() and self:CanPopUi() then
      self:ReqRecommendData()
    end
  end)
end

function NewbieSocialDataMgr:OnGuideEnd()
  if IsSameDay(self:GetAccountCreateTime(), getServerTime()) and self:GetDayPopTimes().popTimes == 0 then
    threadpool:work(function()
      threadpool:wait(5)
      if self:GetABTest() and self:CanPopUi() then
        self:ReqRecommendData()
      end
    end)
  end
end

function NewbieSocialDataMgr:GetABTest()
  if self.initAb then
    return self.bitAb
  end
  local code, ret = self:ReqABTestResult()
  local retC = JSON:decode(ret)
  if retC and retC.code == ErrorCode.OK then
    self.data.abTestCfg = retC.data
  end
  local bHit = self:AB_Test_Hit("exp_growth_new_user_match_01", self.data.abTestCfg)
  local bHit2 = self:AB_Test_Hit("exp_growth_new_user_match_02", self.data.abTestCfg)
  self.bitAb = bHit or bHit2
  if GetClientInfo():getApiId() == 999 or get_game_env() == 1 then
    self.bitAb = true
  end
  self.initAb = true
  return self.bitAb
end

function NewbieSocialDataMgr:ReqABTestResult()
  local url = g_http_root .. "miniw/ab_test?act=ab_test_all&" .. http_getS1GuardMap("ab_test_all")
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = 3
  local seq = gen_gid()
  ns_http.func.rpc_string_raw(url, function(ret)
    threadpool:notify(seq, ErrorCode.OK, ret)
  end, nil, nil, true)
  return threadpool:wait(seq, timeout)
end

function NewbieSocialDataMgr:AB_Test_Hit(key, cfg)
  local hitTable = cfg or {}
  for _, v in ipairs(hitTable) do
    if v.type == "exp" and v.key == key then
      return true
    end
  end
  return false
end

function NewbieSocialDataMgr:SetConfig(config)
  self.conf = config.newbie_social
end
