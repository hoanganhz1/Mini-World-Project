ActivityMainCtrl = {}
ActivityMainCtrl.__index = ActivityMainCtrl
local baokuStartIdx = 9

function ActivityMainCtrl:Load()
  self.view = ActivityMainFrame
end

function ActivityMainCtrl:Init()
  if GetClientInfo():isEditorMode() and not self.view then
    return
  end
  print("ActivityMainCtrl:Init(): ")
  if not self.def and not self.data then
    self.root = getglobal("ActivityMainFrame")
    self:InitDef()
    self.view:Init()
    self:InitData()
    UITemplateBaseFuncMgr:registerFunc("ActivityMainFrameCloseBtn", ActivityMainFrame.BackBtnOnClick)
  end
end

function ActivityMainCtrl:Active(selectType, isStatistic, defaultType)
  if IsStandAloneMode() then
    return
  end
  local aType = selectType or marketActivityMgr:GetDefaultShowInfo()
  aType = ActivityMainFrame:getShowDefaultType(aType, defaultType)
  local aIsStatistic = isStatistic or true
  if self.view and self.view.frame and not self.view.frame:IsShown() then
    if selectType ~= self.DefaultTabTypet then
      self.loadingSelectType = selectType
    end
    self.view.frame:Show()
  elseif self.loadingSelectType and not selectType then
    aType = self.loadingSelectType
  end
  self.loadingSelectType = nil
  self:SelectType(aType, aIsStatistic)
  if self.def.isConfigWelfareAD and not self.def.isShowWelfareAD then
    threadpool:work(function()
      for i = 1, 3 do
        threadpool:wait(5)
        ActivityMainCtrl:UpdateWelfareConfig()
        if ActivityMainCtrl.def.isShowWelfareAD then
          local index = ActivityMainCtrl.data.curType or 1
          if index ~= 4 then
            ActivityMainCtrl.data.curType = 1
            ActivityMainCtrl:SelectType(index, true)
          end
          return
        end
      end
    end)
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ActivityMainCtrl", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        ActivityMainCtrl:AntiActive()
      end
    }, true, true)
  end
end

function ActivityMainCtrl:AntiActive()
  self:ResetData()
  self.view:Close()
end

function ActivityMainCtrl:InitDef()
  self.def = {}
  self.def.typeCount = 5
  self.def.type = {
    none = 0,
    notice = 1,
    activity = 2,
    welfare = 3,
    sift = 4,
    recommend = 5,
    novicetask = 6
  }
  self.def.typeWelfareCount = 20
  self.def.isShowWelfareAD = false
  self.def.isConfigWelfareAD = true
  self.enableEscapeClose = true
end

function ActivityMainCtrl:InitData()
  print("ActivityMainCtrl:InitData(): ")
  self.data = {}
  self.data.curType = self.def and self.def.type and self.def.type.none or 0
  self.data.developerWelfareBeginTime = 9999999999
  self.data.developerWelfareEndTime = 0
  self:RequestData()
end

function ActivityMainCtrl:AddNoviceTask()
  if self.view then
    self.view:AddNoviceTask()
    self:CheckRedTag()
  end
end

function ActivityMainCtrl:OnLoadNoviceTaskData()
  if self.view then
    self.view:OnLoadNoviceTaskData()
  end
end

function ActivityMainCtrl:ResetData()
  self.data.curType = self.def.type.sift
end

function ActivityMainCtrl:UpdateWelfareConfig()
end

function ActivityMainCtrl:SelectType(selectType, isStatistic)
  if self.data and self.view then
    print("ActivityMainFrame:SelectType(): selectType = ", selectType)
    print("ActivityMainFrame:SelectType(): #self.data = ", #self.data)
    print("ActivityMainFrame:SelectType(): self.data.curType = ", self.data.curType)
    self.data.curType = selectType
    self.view:UpdateTab(self.data.curType)
    self.view:UpdateTitle(self.data)
    self.view:ShowActivityByType(self.data, isStatistic)
  end
end

function ActivityMainCtrl:RequestData()
  print("ActivityMainCtrl:RequestData(): ")
  if not self.data then
    self.data = {}
  end
  self.data.typeData = {}
  self:RequestNoticeData()
  self:SetActivityData()
  CanViewMarketActivityMgr:PullMsg()
end

function ActivityMainCtrl:CheckRedTagForMap()
  if not self.data then
    return
  end
  if not self.data.redTag then
    return
  end
  self.data.redTag[self.def.type.recommend] = {}
  if CheckRedData() then
    self.data.redTag[self.def.type.recommend][1] = true
  end
end

function ActivityMainCtrl:CheckRedTagForNoviceTask()
  if not self.data then
    return
  end
  if not self.data.redTag then
    return
  end
  self.data.redTag[self.def.type.novicetask] = {}
  local bshow, ret = GetInst("UserTaskInterface"):CheckOpenNoviceTask()
  if bshow and ret and ret.hasReward then
    self.data.redTag[self.def.type.novicetask][1] = bshow and ret and ret.hasReward
  end
end

function ActivityMainCtrl:CheckUpdateAfterRequsetData()
  if not self.data or IsStandAloneMode() then
    return
  end
  if self.data.typeData[self.def.type.notice] then
    UpdateCaptainNotice()
    UpdateChatRedTag()
  end
  if self.data.typeData[self.def.type.welfare] and self.data.typeData[self.def.type.welfare].reward_list then
    UpdateVipRewards()
    ChannelRewardPresenter:requestFunctionalButtonState()
  end
  if CanViewNoticeFineNotice and CanViewNoticeFineNotice.fineCfg and #CanViewNoticeFineNotice.fineCfg > 0 then
    local function cb_()
      local canShoPopView = true
      
      canShoPopView = canShoPopView and not ClientCurGame:isInGame()
      canShoPopView = canShoPopView and IsMiniLobbyShown()
      canShoPopView = canShoPopView and GetInst("MiniUIGuideMgr"):CheckGuideIsFinished()
      canShoPopView = canShoPopView and GetIsOldGuideFinish()
      canShoPopView = canShoPopView and not IsUIFrameShown("LoadingFrame")
      if canShoPopView then
        IsNeedShowDeepLink(function(bShow)
          if not bShow then
            local jumpMgr = GetInst("jumpMgr")
            jumpMgr:tryExecuteFineActivity()
          end
        end)
      end
    end
    
    ns_sift.func.check_pop_advert_show(cb_)
  end
  if self.data.typeData[self.def.type.welfare] and self.data.typeData[self.def.type.welfare].server_config then
    GongNengFrame_OnShow()
    UpdateChannelRewardBtn()
  end
  if self.view and self.view.frame and self.view.frame:IsShown() and self.data.curType == self.def.type.welfare and self.view.welfareShowFailByNoCfg then
    self.data.curType = nil
    self:SelectType(self.def.type.welfare, false)
  end
  self:CheckRedTag()
end

function ActivityMainCtrl:RequestNoticeData()
  Log("call RequestNoticeData")
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
    local file_name_, download_ = getLuaConfigFileInfo("advert_config")
    
    local function callback(data)
      self:ResponseNoticeData(data)
    end
    
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.advert_config, callback, "cdn")
  else
    Log("AdvertFrame can not get uin_=" .. (uin_ or "nil"))
  end
end

function ActivityMainCtrl:RequestSiftData()
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
    local file_name_, download_ = getLuaConfigFileInfo("announcement")
    print("announcement name is ", file_name_)
    
    local function callback(data)
      if not data then
        return
      end
      if not CheckIsLoadLocalConfig(get_game_lang()) then
        self:ResponseSiftData(data)
        return
      end
      local localconfigName = "announcement_" .. get_game_lang()
      local localfile_name_, localdownload_ = getLuaConfigFileInfo(localconfigName)
      print("localfile_name_ name is ", localfile_name_)
      
      local function callback1(localdata)
        data.fine_advert_config = Sort_Top_Bottom_Config(data.fine_advert_config or {})
        if not localdata then
          self:ResponseSiftData(data)
          return
        end
        if not data then
          data = {}
        end
        if localdata.fine_advert_config then
          if not data.fine_advert_config then
            data.fine_advert_config = {}
          end
          for i = 1, #data.fine_advert_config do
            table.insert(localdata.fine_advert_config, data.fine_advert_config[i])
          end
          if check_apiid_ver_conditions(localdata) then
            data.count = localdata.count or data.count
            data.cd = localdata.cd or data.cd
            data.pop_advert = localdata.pop_advert or data.pop_advert
          end
          data.fine_advert_config = localdata.fine_advert_config
        end
        self:ResponseSiftData(data)
      end
      
      ns_http.func.downloadLuaConfig(localfile_name_, localdownload_, ns_data.cf_md5s[localconfigName], callback1, "cdn")
    end
    
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.announcement, callback, "cdn")
  else
    Log("SiftFrame can not get uin_=" .. (uin_ or "nil"))
  end
  print("ActivityMainCtrl:RequestSiftData complete")
end

function ActivityMainCtrl:ResponseSiftData(dataTable)
  local pop_advert = {}
  local ret_table_ = deep_copy_table(dataTable) or {}
  local canViewConfig = NoticeMode.fine_advert_config or {}
  for i = #ret_table_.fine_advert_config, 1, -1 do
    if not check_apiid_ver_conditions(ret_table_.fine_advert_config[i]) then
      table.remove(ret_table_.fine_advert_config, i)
    end
  end
  if NoticeMode.noticeType == NoticeType.CanViewNotice and NoticeMode.fine_advert_config and NoticeMode.fine_advert_config.count and NoticeMode.fine_advert_config.count > 0 then
    pop_advert.pop_advert = ret_table_.pop_advert or canViewConfig.pop_advert
    pop_advert.cd = canViewConfig.cd and math.min(tonumber(ret_table_.cd), canViewConfig.cd) or tonumber(ret_table_.cd)
  else
    pop_advert.start_time = ret_table_.start_time
    pop_advert.end_time = ret_table_.end_time
  end
  if ret_table_.count then
    pop_advert.pop_advert = ret_table_.pop_advert
    pop_advert.count = ret_table_.count
    pop_advert.cd = ret_table_.cd
  end
  ret_table_ = ret_table_.fine_advert_config or {}
  ret_table_.pop_advert = pop_advert
  if canViewConfig.fine_advert_config then
    table.sort(canViewConfig.fine_advert_config, function(a, b)
      if a.top ~= b.top then
        return a.top < b.top
      end
      return a.id < b.id
    end)
    for canViewIndex, canViewConfig in ipairs(canViewConfig.fine_advert_config) do
      if ret_table_[canViewConfig.top] then
        table.insert(ret_table_, canViewConfig.top, canViewConfig)
      else
        table.insert(ret_table_, canViewConfig)
      end
    end
  end
  if #ret_table_ <= 0 then
    return
  end
  if 0 < get_game_lang() then
    for i = 1, #ret_table_ do
      resetLangText(ret_table_[i], "title")
      resetLangText(ret_table_[i], "content")
      resetLangText(ret_table_[i], "time")
      resetLangText(ret_table_[i], "action_txt")
    end
  end
  self:SetSiftData(ret_table_)
end

function ActivityMainCtrl:ResponseNoticeData(ret_table_)
  Log("call ResponseNoticeData")
  if not ret_table_ then
    return
  end
  if get_game_lang() > 0 then
    for i = 1, #ret_table_ do
      resetLangText(ret_table_[i], "title")
      for j = 1, #ret_table_[i] do
        resetLangText(ret_table_[i][j], "title")
        resetLangText(ret_table_[i][j], "content")
        resetLangText(ret_table_[i][j], "time")
        resetLangText(ret_table_[i][j], "action_txt")
      end
    end
  end
  self:SetNoticeData(ret_table_)
  if ret_table_ then
    ns_data.server_advert_config = ret_table_
    local npc_list = {}
    if ret_table_.new_npc_list and check_apiid_ver_conditions(ret_table_.new_npc_list) and ret_table_.new_npc_list.npc_list and next(ret_table_.new_npc_list.npc_list) then
      for i = 1, #ret_table_.new_npc_list.npc_list do
        if check_apiid_ver_conditions(ret_table_.new_npc_list.npc_list) then
          table.insert(npc_list, ret_table_.new_npc_list.npc_list[i].npc)
        end
      end
    end
    if npc_list and next(npc_list) then
      local jsonList = JSON:encode(npc_list)
      GetGameInfo():SetGameVar("npc_list", "" .. jsonList)
    elseif ret_table_.npc_list then
      local jsonList = JSON:encode(ret_table_.npc_list)
      GetGameInfo():SetGameVar("npc_list", "" .. jsonList)
    end
    if ret_table_.msg1000 and 0 < #ret_table_.msg1000 then
      Log("ke call UpdateChatRedTag")
      self:CheckUpdateAfterRequsetData()
    else
      Log("ke call no ns_advert.server_config.msg1000")
    end
  end
  if ret_table_.game_start_ads and not ns_advert.game_start_ads_has_set then
    ns_advert.game_start_ads_has_set = true
    local new_ads_ = {}
    for i = 1, #ret_table_.game_start_ads do
      local data_ = ret_table_.game_start_ads[i]
      local ret_ = ns_advert.func.__check_can_show(data_, "game_start_ads")
      if ret_ then
        if data_.pic2 then
          data_.file_name = g_download_root .. ns_advert.func.trimUrlFile(data_.pic2) .. "_"
          ns_http.func.downloadPng(data_.pic2, data_.file_name)
        end
        table.insert(new_ads_, data_)
      end
    end
    setkv("ads", new_ads_, "game_start_ads", 101)
  end
end

function ActivityMainCtrl:SetNoticeData(data)
  if not self.data or not self.def then
    return
  end
  self.data.typeData[self.def.type.notice] = data
  ns_advert.server_config = data
  if getglobal("AdvertFrame"):IsShown() then
    self.data.curType = self.def.type.none
    self:SelectType(self.def.type.notice)
  end
  SkinConfigCtrl.chkCurSkinCanUse()
  if ns_version and ns_version.disable_chkroomtick and tonumber(ns_version.disable_chkroomtick) == 1 then
    GetGameInfo():DisableChkRoomTicks(true)
  else
    GetGameInfo():DisableChkRoomTicks(false)
  end
end

function ActivityMainCtrl:SetSiftData(data)
  if not self.data or not self.def then
    return
  end
  self.data.typeData[self.def.type.sift] = data
  ns_sift.server_config = data
  if getglobal("SiftFrame"):IsShown() then
    self.data.curType = self.def.type.none
    self:SelectType(self.def.type.sift)
  else
    ns_sift.func.resetMAUI()
    self:CheckUpdateAfterRequsetData()
  end
end

function ActivityMainCtrl:SetActivityData()
  print("invoke SetActivityData")
  local data = {
    {
      Name = "Zhishu201803",
      StringId = 944,
      FrameName = "ActivityFrameZhishu201803"
    },
    {
      Name = "SociallyUseful201903",
      StringId = 944,
      FrameName = "ActivityFrameSociallyUseful201903"
    },
    {
      Name = "LoginReward",
      StringId = 3141,
      FrameName = "ActivityFrameLoginReward"
    },
    {
      Name = "LuckSquare",
      StringId = 70658,
      FrameName = "ActivityFrameLuckSquare"
    },
    {
      Name = "GetMiniBeanReward",
      StringId = 3143,
      FrameName = "ActivityFrameGetMiniBeanReward"
    },
    {
      Name = "ActivityReward",
      StringId = 794,
      FrameName = "ActivityFrameActivityReward"
    },
    {
      Name = "ShareReservation",
      StringId = 868,
      FrameName = "ActivityFrameShareReservation"
    },
    {
      Name = "FriendRecall",
      StringId = 941,
      FrameName = "ActivityFrameFriendRecall"
    },
    {
      Name = "MiniTreasury1",
      StringId = 941,
      FrameName = "ActivityFrameTreasury"
    },
    {
      Name = "MiniTreasury2",
      StringId = 941,
      FrameName = "ActivityFrameTreasury"
    },
    {
      Name = "MiniTreasury3",
      StringId = 941,
      FrameName = "ActivityFrameTreasury"
    },
    {
      Name = "MiniTreasury4",
      StringId = 941,
      FrameName = "ActivityFrameTreasury"
    },
    {
      Name = "MiniTreasury5",
      StringId = 941,
      FrameName = "ActivityFrameTreasury"
    },
    {
      Name = "MiniTreasury6",
      StringId = 941,
      FrameName = "ActivityFrameTreasury"
    },
    {
      Name = "ActivationCodeReward",
      StringId = 273,
      FrameName = "ActivityFrameActivationCode"
    },
    {
      Name = "WeekendGift",
      StringId = 75001,
      FrameName = ""
    }
  }
  
  local function findActivity(name, dataList)
    if not (dataList and name) or name == "" then
      return -1, nil
    end
    for i, v in ipairs(dataList) do
      if v.Name and string.find(v.Name, name) then
        return i, v
      end
    end
    return -1, nil
  end
  
  baokuStartIdx, _ = findActivity("MiniTreasury1", data)
  self.data.typeData[self.def.type.activity] = data
  t_ActivityTypeBtnList = data
  if marketActivityMgr then
    marketActivityMgr:DealTagOrder()
  end
end

function ActivityMainCtrl:SetGamePlayTask()
  self.GamePlayList = {}
  for _, configItem in pairs(ns_ma.server_config) do
    for i, v in ipairs(configItem) do
      if v.config_Id == EnumMATaskParam.MulGameTime.task_id then
        self.GamePlayList = v.map_id
        self.GamePlayTime = 60
      end
    end
  end
end

function checkCountry(data_)
  if data_.area then
    if AccountManager.account and AccountManager.account.svrinfo then
      local area
      if AccountManager.account.svrinfo.country then
        area = AccountManager.account.svrinfo.country
      else
        return false
      end
      for k, v in ipairs(data_.area) do
        if v == area then
          return true
        end
      end
      return false
    else
      return false
    end
  end
  return true
end

function ActivityMainCtrl:RequestWelfareData()
  local cc = 0
  while true do
    Log("wait_sign cc=" .. cc)
    cc = cc + 1
    if container and container.conn and container.conn.sign and container.conn.sign and #container.conn.sign > 32 then
      Log("wait_sign cc=" .. cc .. ", sign=" .. container.conn.sign)
      break
    end
    if 10 < cc then
      Log("wait_sign cc=" .. cc .. ", sign=nil")
      break
    end
    threadpool:wait(1)
  end
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
    if g_switch_uin == 0 then
      g_switch_uin = uin_
    elseif g_switch_uin == uin_ then
    else
      ns_ma.first_login_called = false
      local k = "switch_uin"
      local v = g_switch_uin .. "_" .. uin_
      local http_req_url = g_http_root .. "miniw/php_cmd?act=report&" .. http_getS1(uin_) .. "&k=" .. k .. "&v=" .. v
      ns_http.func.rpc(http_req_url, nil, nil, nil, true)
      g_switch_uin = uin_
    end
    self:RequestWelfareRewardData()
  else
    Log("MarketActivityFrame can not get uin_=" .. (uin_ or "nil"))
  end
end

local hit_test_list
LoopReqRewardDataCount = 0

function gClearLoopReqRewardDataCount()
  print("call RequestWelfareRewardData() clear LoopReqRewardDataCount=", LoopReqRewardDataCount)
  LoopReqRewardDataCount = 0
  hit_test_list = nil
  ns_ma.first_login_called = false
end

function ActivityMainCtrl:RequestWelfareRewardData(add_string_)
  if not self.data then
    print("call RequestWelfareRewardData() data is nil")
    return
  end
  local apiId = GetClientInfo():GetAppId()
  local canReq = false
  if add_string_ == "loop=1" then
    LoopReqRewardDataCount = LoopReqRewardDataCount + 1
    if LoopReqRewardDataCount <= 5 then
      canReq = true
    end
  else
    canReq = true
  end
  if not canReq then
    print("call RequestWelfareRewardData() can not req")
    return
  end
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
    local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=get_reward_list&" .. http_getS1(true) .. "&" .. addWWWGrlc()
    if add_string_ then
      reward_list_url_ = reward_list_url_ .. "&" .. add_string_
    end
    if not ns_ma.first_login_called then
      ns_ma.first_login_called = true
      hit_test_list = nil
      reward_list_url_ = reward_list_url_ .. "&lg=1&phe=" .. (ns_data.patch_hotfix_error or 0)
      if apiId == 7 then
        local ctf = Android:GetRealNameResult(7)
        if ctf == true then
          local hw_auth = uin_ % 47737 * 10613 % 49891
          reward_list_url_ = reward_list_url_ .. "&hw_auth=" .. tostring(hw_auth)
          statisticsGameEventNew(55001, uin_)
        end
      elseif apiId == 2 then
        local ctf = Android:GetRealNameResult(2)
        if ctf == true then
          local auth = uin_ % 47730 * 10610 % 49890
          reward_list_url_ = reward_list_url_ .. "&s399_auth=" .. tostring(auth)
        end
      elseif apiId == 13 then
        local ctf = Android:GetRealNameResult(13)
        if ctf == true then
          local auth = uin_ % 47737 * 10613 % 49891
          reward_list_url_ = reward_list_url_ .. "&oppo_auth=" .. tostring(auth)
        end
      elseif apiId == 121 then
        local audit = GetClientInfo():getAudit()
        if audit == 0 or audit == 1 then
          local auth = uin_ % 47730 * 10610 % 49890
          reward_list_url_ = reward_list_url_ .. "&s399_auth=" .. tostring(auth)
        end
      end
      local check_sum_str_ = ""
      if AccountManager.recharge_minicoin_total then
        local minicoin_ = AccountManager:recharge_minicoin_total() or 0
        if 0 < minicoin_ then
          reward_list_url_ = reward_list_url_ .. "&tk1=" .. minicoin_
          check_sum_str_ = check_sum_str_ .. "_" .. minicoin_
        end
      end
      if AccountManager.get_account_create_time then
        local t_ = AccountManager:get_account_create_time() or 0
        if 0 < t_ then
          reward_list_url_ = reward_list_url_ .. "&tk2=" .. t_
          check_sum_str_ = check_sum_str_ .. "_" .. t_
        end
      end
      if 0 < #check_sum_str_ then
        reward_list_url_ = reward_list_url_ .. "&tks=" .. ns_http_sec.get_tk_sum(check_sum_str_)
      end
    else
      if not ActivityMainCtrl.last_call_get_reward_list then
        ActivityMainCtrl.last_call_get_reward_list = 0
      end
      local now_ = getServerNow()
      print("RequestWelfareRewardData(): now_ = ", now_)
      if now_ - ActivityMainCtrl.last_call_get_reward_list > 10 then
        print("RequestWelfareRewardData(): last_call_get_reward_list if")
        ActivityMainCtrl.last_call_get_reward_list = now_
      else
        print("RequestWelfareRewardData(): last_call_get_reward_list else")
        if add_string_ == "continued=1" then
        else
          return
        end
      end
      if ActivityMainCtrl.t_last then
        reward_list_url_ = reward_list_url_ .. "&t_last=" .. ActivityMainCtrl.t_last
      end
    end
    if not hit_test_list then
      reward_list_url_ = reward_list_url_ .. "&get_exp_ids=1"
    end
    
    local function callback(data)
      print("call RequestWelfareRewardData() resp")
      hit_test_list = ABTestMgr.HasABTestDataAccount()
      self:ResponseWelfareRewardData(data)
    end
    
    local area = AccountManager.account and AccountManager.account.svrinfo and AccountManager.account.svrinfo.city or nil
    local param = ""
    if area ~= nil then
      param = "&area=" .. area
    end
    reward_list_url_ = reward_list_url_ .. param
    print("call RequestWelfareRewardData() req reward_list_url_=", reward_list_url_, gDebugTraceback())
    ns_http.func.rpc(reward_list_url_, callback, nil, nil, true)
  else
    print("RequestWelfareRewardData(): can not get uin_=" .. (uin_ or "nil"))
  end
end

function ActivityMainCtrl:RequestAbtestRewardData()
  if not self.data then
    return
  end
  local apiId = GetClientInfo():GetAppId()
  print("RequestWelfareRewardData(): ")
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
    local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=get_reward_list&" .. http_getS1(true) .. "&" .. addWWWGrlc()
    if not ns_ma.first_login_called then
      ns_ma.first_login_called = true
      hit_test_list = nil
      reward_list_url_ = reward_list_url_ .. "&lg=1&phe=" .. (ns_data.patch_hotfix_error or 0)
      if apiId == 7 then
        local ctf = Android:GetRealNameResult(7)
        if ctf == true then
          local hw_auth = uin_ % 47737 * 10613 % 49891
          reward_list_url_ = reward_list_url_ .. "&hw_auth=" .. tostring(hw_auth)
          statisticsGameEventNew(55001, uin_)
        end
      elseif apiId == 2 then
        local ctf = Android:GetRealNameResult(2)
        if ctf == true then
          local auth = uin_ % 47730 * 10610 % 49890
          reward_list_url_ = reward_list_url_ .. "&s399_auth=" .. tostring(auth)
        end
      elseif apiId == 13 then
        local ctf = Android:GetRealNameResult(13)
        if ctf == true then
          local auth = uin_ % 47737 * 10613 % 49891
          reward_list_url_ = reward_list_url_ .. "&oppo_auth=" .. tostring(auth)
        end
      elseif apiId == 121 then
        local audit = GetClientInfo():getAudit()
        if audit == 0 or audit == 1 then
          local auth = uin_ % 47730 * 10610 % 49890
          reward_list_url_ = reward_list_url_ .. "&s399_auth=" .. tostring(auth)
        end
      end
      local check_sum_str_ = ""
      if AccountManager.recharge_minicoin_total then
        local minicoin_ = AccountManager:recharge_minicoin_total() or 0
        if 0 < minicoin_ then
          reward_list_url_ = reward_list_url_ .. "&tk1=" .. minicoin_
          check_sum_str_ = check_sum_str_ .. "_" .. minicoin_
        end
      end
      if AccountManager.get_account_create_time then
        local t_ = AccountManager:get_account_create_time() or 0
        if 0 < t_ then
          reward_list_url_ = reward_list_url_ .. "&tk2=" .. t_
          check_sum_str_ = check_sum_str_ .. "_" .. t_
        end
      end
      if 0 < #check_sum_str_ then
        reward_list_url_ = reward_list_url_ .. "&tks=" .. ns_http_sec.get_tk_sum(check_sum_str_)
      end
    end
    if not hit_test_list then
      reward_list_url_ = reward_list_url_ .. "&get_exp_ids=1"
    end
    
    local function callback(data)
      self:ResponseWelfareRewardData(data)
      if data and data.hit_test_list_info then
        if type(data.hit_test_list_info) == "table" and ReportMgr and ReportMgr.setExpInfo then
          print("test_list123= " .. JSON:encode(data.hit_test_list_info))
          local idTable = {}
          for _, v in ipairs(data.hit_test_list_info) do
            idTable[#idTable + 1] = v.id
          end
          ReportMgr:setExpInfo(JSON:encode(idTable))
          if ABTestMgr.IsABHitExpAccount then
            ABTestMgr.IsABHitExpAccount(nil, data.hit_test_list_info)
          end
        end
        hit_test_list = data.hit_test_list_info
      end
    end
    
    local area = AccountManager.account and AccountManager.account.svrinfo and AccountManager.account.svrinfo.city or nil
    local param = ""
    if area ~= nil then
      param = "&area=" .. area
    end
    reward_list_url_ = reward_list_url_ .. param
    ns_http.func.rpc(reward_list_url_, callback, nil, nil, true)
  else
    print("RequestWelfareRewardData(): can not get uin_=" .. (uin_ or "nil"))
  end
end

function ActivityMainCtrl:ResponseWelfareRewardData(reward_data_)
  print("ext ResponseWelfareRewardData(): ", reward_data_)
  if reward_data_ and type(reward_data_) == "table" and next(reward_data_) ~= nil then
    print("call ResponseWelfareRewardData resp", gDebugTraceback())
  end
  if reward_data_ and type(reward_data_) == "table" and next(reward_data_) then
    if reward_data_.ma_reward == "same" then
      Log("ma_reward same")
      if ns_ma.server_config then
        self:SetWelfareConfigData(ns_ma.server_config)
        self:CheckUpdateAfterRequsetData()
      end
      return
    end
    if reward_data_.s_time then
      local s_time_ = tonumber(reward_data_.s_time) or 0
      if s_time_ and 1000000000 < s_time_ then
        setServerNow(s_time_)
        local st_ = getServerNow()
        Log("server_time=" .. st_ .. ", cnow=" .. os.time() .. ", int=" .. g_server_interval)
        check_clearThumbFile()
      end
    end
    if reward_data_._t_ then
      ActivityMainCtrl.t_last = reward_data_._t_
    end
    ns_ma.reward_list = reward_data_
    GetInst("ShopConfig"):CheckFreeBagConfig(ns_ma.skin_freegift, "skin_freegift")
    GetInst("ShopConfig"):CheckFreeBagConfig(ns_ma.advert_freegift, "advert_freegift")
    print("==============reward_data_===============", reward_data_)
    self:SetWelfareRewardData(reward_data_)
    self:CheckUpdateAfterRequsetData()
    local ctrl = GetMainV2LobbyCtrl()
    if ctrl and ctrl.activityBarCtrl then
      ctrl.activityBarCtrl:onUpdateEmailBinding()
    end
  else
    Log("ret is not a table.")
  end
  if ns_ma.welfare_config and 0 < #ns_ma.welfare_config then
    return
  end
  local configName = "ma_config"
  local file_name_, download_ = getLuaConfigFileInfo(configName)
  print("get bao ku file info is ", file_name_)
  
  local function callback(data)
    if data then
      ActivityMainCtrl.sign_info_old_config = data.sign_info
    end
    if not CheckIsLoadLocalConfig(get_game_lang()) then
      self:ResponseWelfareConfigData(data)
      return
    end
    local localconfigName = "ma_config_" .. get_game_lang()
    local localfile_name_, localdownload_ = getLuaConfigFileInfo(localconfigName)
    print("get bao ku localfile_name_ info is ", localfile_name_)
    
    local function callback1(localdata)
      if not localdata or not next(localdata) then
        if not data then
          return
        end
        self:ResponseWelfareConfigData(data)
        return
      end
      if not data then
        data = {}
      end
      for k, v in ipairs(localdata) do
        for key, value in pairs(v) do
          if type(value) == "table" and value.id then
            value.config_Id = value.id
            value.id = tonumber(get_game_lang() .. value.id)
          end
        end
        table.insert(data, v)
      end
      if localdata.baoku and data.baoku then
        for i, v in pairs(localdata.baoku) do
          if type(i) == "number" then
            table.insert(data.baoku, v)
          end
        end
      end
      if localdata.weekend_gift_v2 then
        data.weekend_gift_v2 = deep_copy_table(localdata.weekend_gift_v2)
      end
      if localdata.content then
        data.content = localdata.content
      end
      if localdata.Tag_order then
        data.Tag_order = localdata.Tag_order
      end
      for k, v in ipairs(data) do
        for key, value in pairs(v) do
          if type(value) == "table" and value.id then
            if value.start_time then
              value.start_time = TimerHelperV2:changeUtcToOsTime_Str(value.start_time)
            end
            if value.end_time then
              value.end_time = TimerHelperV2:changeUtcToOsTime_Str(value.end_time)
            end
            if value.close_time then
              value.close_time = TimerHelperV2:changeUtcToOsTime_Str(value.close_time)
            end
          end
        end
      end
      if data.baoku then
        for i, value in ipairs(data.baoku) do
          if value.start_time then
            value.start_time = TimerHelperV2:changeUtcToOsTime_Str(value.start_time)
          end
          if value.end_time then
            value.end_time = TimerHelperV2:changeUtcToOsTime_Str(value.end_time)
          end
          if value.close_time then
            value.close_time = TimerHelperV2:changeUtcToOsTime_Str(value.close_time)
          end
        end
      end
      self:ResponseWelfareConfigData(data)
    end
    
    local status = xpcall(function()
      ns_http.func.downloadLuaConfig(localfile_name_, localdownload_, ns_data.cf_md5s[localconfigName], callback1, "cdn")
    end, function(s)
      SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeConfig", MNSandbox.SandboxContext())
    end)
    print("Config1 status: ", status)
  end
  
  local status = xpcall(function()
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s[configName], callback, "cdn")
  end, function(s)
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeConfig", MNSandbox.SandboxContext())
  end)
  print("Config status: ", status)
end

function ActivityMainCtrl:ResponseWelfareConfigData(server_data_)
  Log("call ma ResponseWelfareConfigData")
  self.view = ActivityMainFrame
  self:setMarketActivityVersionData(server_data_)
  if not server_data_ then
    return
  end
  local topCount = 0
  local bottomCount = 0
  for i = 1, #server_data_ do
    if server_data_[i].top and server_data_[i].top == 1 then
      local config = server_data_[1 + topCount]
      server_data_[1 + topCount] = server_data_[i]
      server_data_[i] = config
      topCount = topCount + 1
    end
  end
  for i = #server_data_, 1, -1 do
    if server_data_[i].bottom and server_data_[i].bottom == 1 then
      local config = server_data_[#server_data_ - bottomCount]
      server_data_[#server_data_ - bottomCount] = server_data_[i]
      server_data_[i] = config
      bottomCount = bottomCount + 1
    end
  end
  if server_data_.ext_gift then
    ns_ma.ext_gift = server_data_.ext_gift
    Log("ns_ma.ext_gift==========")
    local giftIndex = ns_ma.ext_gift.index
    if giftIndex == "" then
      return
    end
    if ns_ma.reward_list and ns_ma.reward_list[giftIndex] then
      ns_ma.ext_gift.user_data = ns_ma.ext_gift.user_data or {}
      ns_ma.ext_gift.user_data[giftIndex] = ns_ma.reward_list[giftIndex]
    end
    if ns_ma.reward_list then
      ns_ma.ext_gift.user_data = ns_ma.ext_gift.user_data or {}
      if ns_ma.reward_list.trade_score then
        ns_ma.ext_gift.user_data.trade_score = ns_ma.reward_list.trade_score
        if ns_ma.ext_gift.user_data.trade_score[giftIndex] == nil then
          ns_ma.ext_gift.user_data.trade_score[giftIndex] = {
            limit = {}
          }
        end
        if ns_ma.ext_gift.user_data.trade_score[10003] == nil then
          ns_ma.ext_gift.user_data.trade_score[10003] = {score = 0}
        end
        if ns_ma.ext_gift.user_data.trade_score[10004] == nil then
          ns_ma.ext_gift.user_data.trade_score[10004] = {score = 0}
        end
      else
        ns_ma.ext_gift.user_data.trade_score = {}
        ns_ma.ext_gift.user_data.trade_score[10003] = {score = 0}
        ns_ma.ext_gift.user_data.trade_score[10004] = {score = 0}
        ns_ma.ext_gift.user_data.trade_score[giftIndex] = {
          limit = {}
        }
      end
    end
    if 0 < get_game_lang() and ns_ma.ext_gift[giftIndex] then
      resetLangText(ns_ma.ext_gift[giftIndex], "title")
      resetLangText(ns_ma.ext_gift[giftIndex], "txt1")
      resetLangText(ns_ma.ext_gift[giftIndex], "txt2")
    end
  end
  local now_ = getServerNow()
  if 0 < get_game_lang() then
    for i = 1, #server_data_ do
      resetLangText(server_data_[i], "title")
      for j = 1, #server_data_[i] do
        resetLangText(server_data_[i][j], "title")
        resetLangText(server_data_[i][j], "content")
        resetLangText(server_data_[i][j], "time")
        resetLangText(server_data_[i][j], "action_txt")
        resetLangText(server_data_[i][j], "get_txt")
        if server_data_[i][j].gift and server_data_[i][j].gift.txt then
          resetLangText(server_data_[i][j].gift, "txt")
        end
      end
    end
  end
  local can_show_data_ = {}
  local can_show_index = 1
  ns_ma.welfare_config = server_data_
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.Notice_GetLuaActivityComplete)
  for i = 1, #server_data_ do
    local new_page = {}
    for j = 1, #server_data_[i] do
      local task_ = server_data_[i][j]
      if ns_ma.func.check_can_show(task_) then
        table.insert(new_page, task_)
        if self.def and task_.get_btn_action and ns_ma.reward_list and ns_ma.reward_list[task_.id] and (task_.get_btn_action == "ad" or task_.get_btn_action == "ad15" or task_.get_btn_action == "ad26") then
          self.def.isConfigWelfareAD = true
          if ma_check_show_conditions(task_, "ma") then
            if task_.get_btn_action == "ad" and ns_ma.reward_list[task_.id].has_ad and ns_ma.reward_list[task_.id].has_ad == 1 then
              self.def.isShowWelfareAD = true
            elseif task_.get_btn_action == "ad15" and ns_ma.reward_list[task_.id].has_ad15 and ns_ma.reward_list[task_.id].has_ad15 == 1 then
              self.def.isShowWelfareAD = true
            elseif task_.get_btn_action == "ad26" and ns_ma.reward_list[task_.id].has_ad and ns_ma.reward_list[task_.id].has_ad26 == 1 then
              self.def.isShowWelfareAD = true
            else
              self.def.isShowWelfareAD = false
            end
          else
            self.def.isConfigWelfareAD = false
            print("\232\191\153\228\184\170\230\184\160\233\129\147\230\178\161\233\133\141\231\189\174\229\185\191\229\145\138")
          end
        end
      elseif task_.pos then
        if task_.pos == 2 then
          print("2 every day gift ", task_)
          ns_ma.skin_freegift = task_
          GetInst("ShopConfig"):CheckFreeBagConfig(ns_ma.skin_freegift, "skin_freegift")
        elseif task_.pos == 3 then
          print("3 every day gift ", task_)
          ns_ma.advert_freegift = task_
          GetInst("ShopConfig"):CheckFreeBagConfig(ns_ma.advert_freegift, "advert_freegift")
        end
      end
    end
    if 0 < #new_page then
      new_page.title = server_data_[i].title
      new_page.color = server_data_[i].color
      new_page.id = server_data_[i].id
      if new_page.id == ns_ma.firstRechargeId then
        table.insert(can_show_data_, 51, new_page)
        if new_page[1] ~= nil then
          ns_ma.firstRechargeTaskId = new_page[1].id or ns_ma.firstRechargeTaskId
        end
      else
        table.insert(can_show_data_, can_show_index, new_page)
        can_show_index = can_show_index + 1
      end
    end
  end
  self:SetWelfareConfigData(can_show_data_)
  print("kekeke ns_ma.server_config")
  self:RefreshAllRedRepeatRecord()
  sort_table_gift()
  ns_ma.server_task_events = {}
  local sfactivityState = false
  for i = 1, #ns_ma.server_config do
    for j = 1, #ns_ma.server_config[i] do
      local stat_ = 0
      local id_ = ns_ma.server_config[i][j].id
      if ns_ma.server_config[i][j].need_press_action == 1 and not ns_ma.need_press_action_task_id[id_] then
        ns_ma.need_press_action_task_id[id_] = {pressed = 0}
      end
      if id_ and ns_ma.reward_list[id_] then
        stat_ = ns_ma.reward_list[id_].stat or 0
      end
      local task_ = ns_ma.server_config[i][j]
      if task_ and task_.task_conditions and stat_ == 0 then
        for k, v in pairs(task_.task_conditions) do
          if k and task_.start_time and task_.end_time then
            local start_time_ = task_.start_time
            local end_time_ = task_.end_time
            start_time_ = getTimeByString(start_time_)
            end_time_ = getTimeByString(end_time_)
            if now_ >= start_time_ and now_ <= end_time_ then
              Log("add new server_task_events=" .. k .. ", task_id=" .. task_.id)
              if k == "play_map" then
                ns_ma.server_task_events.play_map = ns_ma.server_task_events.play_map or {}
                local ret_, wid_ = check_wid(v)
                if ret_ then
                  ns_ma.server_task_events.play_map[wid_] = 0
                end
              else
                ns_ma.server_task_events[k] = v
              end
            end
          end
        end
      end
      if task_ and task_.risk_activity and task_.risk_activity == 1 then
        sfactivityState = true
      end
    end
  end
  if GetInst("SpringFestivalManager") then
    GetInst("SpringFestivalManager"):SetActivityState(sfactivityState)
  end
  if server_data_.baoku then
    local baokuList = {}
    for i = 1, #server_data_.baoku do
      if 0 < get_game_lang() and server_data_.baoku[i] then
        resetLangText(server_data_.baoku[i], "title")
        resetLangText(server_data_.baoku[i], "txt1")
        resetLangText(server_data_.baoku[i], "txt2")
      end
      local starttime = server_data_.baoku[i].start_time
      local endtime = server_data_.baoku[i].end_time
      local closetime = server_data_.baoku[i].close_time
      starttime = getTimeByString(starttime)
      endtime = getTimeByString(endtime)
      closetime = getTimeByString(closetime)
      local nowtime = AccountManager:getSvrTime()
      if closetime > nowtime and starttime <= nowtime and endtime > nowtime and check_apiid_ver_conditions(server_data_.baoku[i]) and checkCountry(server_data_.baoku[i]) then
        table.insert(baokuList, server_data_.baoku[i])
      end
    end
    print("baoku list is ", table2json(baokuList))
    ns_ma.baoku = baokuList
    local url = g_http_root .. "miniw/mission?act=baoku_main&" .. http_getS1()
    
    local function callback(ret)
      self:ResMiniTreasuryData(ret)
    end
    
    ns_http.func.rpc(url, callback, nil, nil, true)
    print("url = ", url)
  else
    ns_ma.baoku = {}
  end
  if server_data_.weekend_gift_v2 then
    ns_ma.weekend_packagev2 = server_data_.weekend_gift_v2
  end
  if server_data_.playerroom_guide then
    ns_ma.playerroom_guide = server_data_.playerroom_guide
  end
  ns_ma.func.resetMAUI()
  self:CheckUpdateAfterRequsetData()
end

function ActivityMainCtrl:ReqMiniTreasuryData(cb)
  local url = g_http_root .. "miniw/mission?act=baoku_main&" .. http_getS1(true)
  
  local function callback(ret)
    self:ResMiniTreasuryData(ret)
    if cb and type(cb) == "function" then
      cb()
    end
  end
  
  ns_http.func.rpc(url, callback, nil, nil, true)
  print("url = ", url)
end

function ActivityMainCtrl:ResMiniTreasuryData(ret)
  print("ResMiniTreasuryData", ret)
  if ret and ret.ret == 0 and ret.msg then
    ns_ma.record_list = ret.msg
    for i = 1, #ns_ma.baoku do
      local giftIndex = ns_ma.baoku[i].id
      local coin = ns_ma.baoku[i].coin
      ns_ma.baoku[i].user_data = ns_ma.baoku[i].user_data or {}
      if ns_ma.record_list and ns_ma.record_list[giftIndex] then
        ns_ma.baoku[i].user_data[giftIndex] = {
          score = ns_ma.record_list[giftIndex].coin or 0,
          limit = ns_ma.record_list[giftIndex].count or {}
        }
        ns_ma.baoku[i].user_data.trade_score = {}
        if ns_ma.baoku[i].user_data.trade_score[giftIndex] == nil then
          ns_ma.baoku[i].user_data.trade_score[giftIndex] = {
            limit = ns_ma.record_list[giftIndex].count or {}
          }
        end
        if ns_ma.baoku[i].user_data.trade_score[coin] == nil then
          ns_ma.baoku[i].user_data.trade_score[coin] = {
            score = ns_ma.record_list[giftIndex].coin or 0
          }
        end
        if ns_ma.baoku[i].user_data.trade_score.record == nil then
          ns_ma.baoku[i].user_data.trade_score.record = ns_ma.record_list[giftIndex].record or {}
        end
      else
        ns_ma.baoku[i].user_data.trade_score = {}
        ns_ma.baoku[i].user_data.trade_score[coin] = {score = 0}
        ns_ma.baoku[i].user_data.trade_score[giftIndex] = {
          limit = {}
        }
        ns_ma.baoku[i].user_data.trade_score.record = {}
      end
    end
  end
end

function ActivityMainCtrl:SetWelfareRewardData(reward_data_)
  if not self.data or not self.def then
    return
  end
  if not self.data.typeData then
    return
  end
  if not self.data.typeData[self.def.type.welfare] then
    self.data.typeData[self.def.type.welfare] = {}
  end
  self.data.typeData[self.def.type.welfare].reward_list = reward_data_
  print("========ActivityMainCtrl:SetWelfareRewardData=========3", ns_ma.reward_list)
  ns_ma.s2 = reward_data_.s2 or "null"
  ns_ma.s3 = reward_data_.s3 or "null"
end

function ActivityMainCtrl:SetWelfareConfigData(can_show_data_)
  for index, page in ipairs(can_show_data_) do
    if page.id == ns_ma.developer_welfare_id and not ScriptSupportFunc:checkIsDeveloper() then
      table.remove(can_show_data_, index)
      break
    end
  end
  ns_ma.server_config = can_show_data_
  self.ns_ma_server_config_initOK = true
  MATaskInit()
  ShaMoTaskInit()
  self:SetGamePlayTask()
  if not self.data then
    return
  end
  if not self.data.typeData then
    return
  end
  if not self.data.typeData[self.def.type.welfare] then
    self.data.typeData[self.def.type.welfare] = {}
  end
  self.data.typeData[self.def.type.welfare].server_config = can_show_data_
end

function ActivityMainCtrl:GetRedTagCount()
  local count = 0
  if self.data and self.data.redTag and self.def then
    for i = 1, self.def.typeCount do
      local aRedTagData = self.data.redTag[i] or {}
      for k, v in pairs(aRedTagData) do
        if v then
          count = count + 1
        end
      end
    end
  end
  return count
end

function ActivityMainCtrl:CheckRedTag()
  if self.data then
    self.data.redTag = {}
    self:CheckRedTagForNotice()
    self:CheckRedTagForActivity()
    self:CheckRedTagForWelfare()
    self:CheckRedTagForSift()
    self:CheckRedTagForMap()
    self:CheckRedTagForNoviceTask()
    self.view:UpdateRedTag(self.data.redTag, self.data.typeData)
  end
end

function ActivityMainCtrl:CheckRedTagForNotice()
  if not self.data or not self.def then
    return
  end
  if not self.data.redTag then
    return
  end
  self.data.redTag[self.def.type.notice] = {}
end

function ActivityMainCtrl:checkRegTagForPrivilege()
  if not self.data or not self.def then
    return
  end
  if not self.data.redTag then
    return
  end
  self.data.redTag[self.def.type.privilege] = {}
  if IsGuanBanFuliBtnCanShowInFguiMain() then
    for k = 1, 2 do
      local item_data = ns_ma.server_ma_apiid1[k]
      if item_data == nil then
        break
      end
      for kk = 1, #item_data do
        local r_item = ns_ma.reward_list[item_data[kk].id]
        if r_item and r_item.stat == 1 then
          self.data.redTag[self.def.type.privilege][k] = true
          break
        end
      end
    end
  end
end

function ActivityMainCtrl:setMarketActivityVersionData(data)
  local treasureMgr = activityTreasureMgr
  if treasureMgr and treasureMgr:GetUseMiniLobbyTreasure() then
    data.baoku = nil
  end
end

function ActivityMainCtrl:SetSiftData()
  if not self.data then
    return
  end
  self.data.typeData[self.def.type.sift] = CanViewNoticeFineNotice.fineCfg
  if getglobal("SiftFrame"):IsShown() then
    self.data.curType = self.def.type.none
    self:SelectType(self.def.type.sift)
  else
    ns_sift.func.cleanData()
    ns_sift.func.resetMAUI()
    self:CheckUpdateAfterRequsetData()
  end
end

function ActivityMainCtrl:CheckRedTagForSift()
  if not self.data or not self.def then
    return
  end
  if not self.data.redTag then
    return
  end
  self.data.redTag[self.def.type.sift] = ns_sift.unRead or {}
end

function ActivityMainCtrl:getSignInTag()
  if activity_home_patService:getMsgComplete() then
    if activity_home_patService:getCanShowNewUI() then
      self:GetLoginRewardNewTag()
    else
      self:GetLoginRewardOldTag()
    end
  end
end

function ActivityMainCtrl:GetLoginRewardOldTag()
  local signInType = 1
  local firstSevenDayGift = AccountManager:getAccountData():getFirstSeventDayGift()
  local firstSevenDayTimeGift = AccountManager:getAccountData():getFirstSeventDayTimeGift()
  local seventDayGiftFlag = AccountManager:getAccountData():getSevenDayGiftFlag()
  if not AccountManager:isSameWeek(firstSevenDayTimeGift, AccountManager:getSvrTime()) then
    seventDayGiftFlag = 0
  end
  if 7 <= firstSevenDayGift then
    signInType = 2
    if AccountManager:isSameDay(firstSevenDayTimeGift, AccountManager:getSvrTime()) and seventDayGiftFlag == 0 then
      signInType = 1
    end
  end
  for i = 1, LoginRewardListMaxNum do
    local signInDef = DefMgr:getSignInDef(signInType, i)
    if signInDef ~= nil then
      if signInType == 2 then
        local whatDay = 1
        repeat
          whatDay = math.floor(AccountManager:get_time_since_create() / 86400) % 7
          do break end -- pseudo-goto
          whatDay = tonumber(os.date("%w", AccountManager:getSvrTime()))
        until true
        if whatDay == 0 then
          whatDay = 7
        end
        if whatDay == i and AccountManager:check_login_reward() then
          print("activity main ctrl set self.data.redTag[self.def.type.activity][3] = true ")
          local LoginRewardIndex = self:GetActivityIndex("LoginReward")
          self.data.redTag[self.def.type.activity][LoginRewardIndex] = true
        end
      elseif signInType == 1 and i == firstSevenDayGift + 1 and not AccountManager:isSameDay(firstSevenDayTimeGift, AccountManager:getSvrTime()) then
        print("activity main ctrl set self.data.redTag[self.def.type.activity][3] = true 1")
        local LoginRewardIndex = self:GetActivityIndex("LoginReward")
        self.data.redTag[self.def.type.activity][LoginRewardIndex] = true
      end
    end
  end
end

function ActivityMainCtrl:GetLoginRewardNewTag()
  if activity_home_patDataMgr:getRedTagShow() then
    local LoginRewardIndex = self:GetActivityIndex("LoginReward")
    self.data.redTag[self.def.type.activity][LoginRewardIndex] = activity_home_patDataMgr:getRedTagShow()
  end
end

function ActivityMainCtrl:GetActivityIndex(activityName)
  if not self.data.typeData then
    self:SetActivityData()
  end
  for i, v in ipairs(self.data.typeData[self.def.type.activity]) do
    if v.Name == activityName then
      return i
    end
  end
end

function ActivityMainCtrl:CheckRedTagForActivity()
  if not self.data then
    return
  end
  if not self.data.redTag then
    return
  end
  self.data.redTag[self.def.type.activity] = {}
  if not (self.data and self.data.typeData) or not self.data.typeData[self.def.type.activity] then
    return
  end
  if AccountManager.get_time_since_create == nil then
    return
  end
  self:getSignInTag()
  if getLuaFlagForShare() and _G.HasShareReward then
    local ShareRewardIndex = self:GetActivityIndex("GetMiniBeanReward")
    self.data.redTag[self.def.type.activity][ShareRewardIndex] = true
  end
  local activityGiftTime = AccountManager:getAccountData():getActivityGiftTime()
  local activityGift = AccountManager:getAccountData():getActivityGift()
  for i = 1, ActivityRewardListMaxNum do
    if i == activityGift and not AccountManager:isSameDay(activityGiftTime, AccountManager:getSvrTime()) and GetClientInfo():getApiId() == 1 then
      self.data.redTag[self.def.type.activity][5] = true
    end
  end
  if GetInst("WeekendGiftDataMgr").drawTimes > 0 then
    local giftRewardIndex = self:GetActivityIndex("WeekendGift")
    self.data.redTag[self.def.type.activity][giftRewardIndex] = true
  end
end

function ActivityMainCtrl:RefreshAllRedRepeatRecord(...)
  if self.data and self.def and ns_ma.server_config and #ns_ma.server_config > 0 then
    for i = 1, self.def.typeWelfareCount do
      if i <= #ns_ma.server_config then
        for j = 1, #ns_ma.server_config[i] do
          if ns_ma.server_config[i][j].red_repeat then
            self:RefreshSingleRedRepeatRecord(ns_ma.server_config[i][j])
          end
        end
      end
    end
  end
end

function ActivityMainCtrl:RefreshSingleRedRepeatRecord(config)
  local current_time = os.time()
  local red_record = getkv(tostring(config.id), "red_repeat")
  if not red_record then
    red_record = {
      cd = config.red_repeat.cd or 0,
      times = config.red_repeat.times or 0,
      start_time = current_time,
      current_count = 0
    }
    setkv(tostring(config.id), red_record, "red_repeat")
  else
    local end_time = red_record.start_time + 86400 * red_record.cd
    if red_record.cd > 0 and current_time > end_time then
      red_record = {
        cd = config.red_repeat.cd or 0,
        times = config.red_repeat.times or 0,
        start_time = current_time,
        current_count = 0
      }
      setkv(tostring(config.id), red_record, "red_repeat")
    end
  end
end

function ActivityMainCtrl:CheckRedTagForWelfare(isUpdate)
  if not self.data then
    return
  end
  if not self.data.redTag then
    MiniLog("ActivityMainCtrl red tag info is nil")
    self.data.redTag = {}
  end
  if not CanViewMarketActivityMgr.taskStatus then
    return
  end
  self.data.redTag[self.def.type.welfare] = {}
  if CanViewMarketActivityMgr.taskCfg and #CanViewMarketActivityMgr.taskCfg > 0 then
    for i = 1, self.def.typeWelfareCount do
      if i <= #CanViewMarketActivityMgr.taskCfg then
        local cfgTable = CanViewMarketActivityMgr.taskCfg[i]
        for j = 1, #cfgTable do
          local cfg = cfgTable[j]
          local status = TaskApi:GetTasksStatus(cfg.task_id, CanViewMarketActivityMgr.taskStatus)
          if status and status.task_status and status.task_status == TaskStatueTreasureEnum.TaskCompleted then
            self.data.redTag[self.def.type.welfare][i] = true
          else
            self.data.redTag[self.def.type.welfare][i] = false
          end
          if self.data.redTag[self.def.type.welfare][i] then
            break
          end
        end
      end
    end
  end
  UpdateMarketActivityRightBtnState()
  if isUpdate then
    self.view:UpdateRedTag(self.data.redTag, self.data.typeData)
  end
end

function ActivityMainCtrl:CheckDeveloperWelfareOpen(checkTime)
  if not self.data then
    return false
  end
  checkTime = checkTime or getServerNow()
  checkTime = tonumber(checkTime)
  local beginTime = self.data.developerWelfareBeginTime
  local endTime = self.data.developerWelfareEndTime
  if beginTime and endTime and tonumber(beginTime) and tonumber(endTime) then
    return checkTime > tonumber(beginTime) and checkTime < tonumber(endTime)
  end
  return false
end

function ActivityMainCtrl:GetBaokuStartIdx()
  return baokuStartIdx
end
