local MembersSysMgr = Class("MembersSysMgr")
local instance

function MembersSysMgr:GetInst()
  if instance == nil then
    instance = ClassList.MembersSysMgr.instance()
  end
  return instance
end

function MembersSysMgr:Init()
  self:InitData()
  if ns_business_config.vip_open_status then
    self:RegistScheduler()
    self:ReqMembersData()
  end
  ActivityRoomRefresh()
end

function MembersSysMgr:InitData()
  self.memberData = {}
  self.memberCache = {}
  self.unMemberCache = {}
  self.bSchedPause = false
  self.timeSched = nil
  self.reqHandler = nil
  self.openReqHandler = nil
  self.reqCoolDown = 600
  self.schedInterval = 10
end

function MembersSysMgr:RegistScheduler()
  self:UnScheduler("timeSched")
  self.timeSched = GetInst("MiniUIScheduler"):regGloabel(function()
    self:Update(self.schedInterval)
  end, self.schedInterval, -1, 0, false)
end

function MembersSysMgr:UnScheduler(schedulerKey)
  if self[schedulerKey] then
    GetInst("MiniUIScheduler"):unreg(self[schedulerKey])
    self[schedulerKey] = nil
  end
end

function MembersSysMgr:Reset()
  self:InitData()
end

function MembersSysMgr:GetStaticCfg()
  return ns_business_config.vip_cfg or {}
end

function MembersSysMgr:GetClientBuyCfg()
  local cfg = self:GetStaticCfg()
  local cardCfg = cfg.VipCardBuy_id or {}
  local clientCardCfg = cardCfg[1001] or {}
  return clientCardCfg
end

function MembersSysMgr:Update(dt)
  if self.bSchedPause then
    return
  end
  self:UnMembersTimerUpdate(dt)
  self:MembersTimerUpdate(dt)
  self:ReqGroupMembersInfo()
end

function MembersSysMgr:InitMembersData(data, bOpenOperate)
  if not self:IsMember() and bOpenOperate then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/UIEditor"
    })
    GetInst("MiniUIManager"):OpenUI("VipPrivilegeUse", "miniui/miniworld/VipContent2", "VipPrivilegeUseAutoGen")
  end
  self.memberData = data
  SetRoleInfo()
  local node = GetInst("MiniUIManager"):GetUI("mainAutoGen")
  if node and node.ctrl and node.ctrl.view then
    node.ctrl.view:RefreshName()
  end
  local VipContent2ctrl = GetInst("MiniUIManager"):GetCtrl("VipContent2")
  if VipContent2ctrl then
    VipContent2ctrl:Refresh()
  end
  local VipPaymentctrl = GetInst("MiniUIManager"):GetCtrl("VipPayment")
  if VipPaymentctrl then
    VipPaymentctrl:Refresh()
  end
  local BubbleSell = GetInst("MiniUIManager"):GetCtrl("BubbleSell")
  if BubbleSell then
    BubbleSell:InitListView()
  end
  if not bOpenOperate then
    return
  end
  local skinLab = GetInst("UIManager"):GetCtrl("ShopSkinLib")
  if skinLab then
    skinLab:SetDataDirty(true)
  end
end

function MembersSysMgr:GetMembersData()
  return self.memberData
end

function MembersSysMgr:GetMembersRepiredtime()
  local time = self.memberData.repiredtime or 0
  local formatDate = os.date("%Y/%m/%d", time)
  return time, formatDate
end

function MembersSysMgr:GetExperLeftTime()
  local bMember, bOnExper = self:IsMember()
  local days = 0
  if bOnExper then
    local repiredTime = self:GetMembersRepiredtime()
    local now = getServerTime()
    local sec = repiredTime - now
    days = GetInst("TimerUtil"):GetDateFormatAutoFix(sec, {color_num = "#cFA7A0F", color_font = "#c626262"})
  end
  return bOnExper, days
end

function MembersSysMgr:IsMember()
  if not ns_business_config.vip_open_status then
    MiniLog("sundy---MembersSysMgr:IsMember--- ns_business_config.vip_open_status--->>>", ns_business_config.vip_open_status)
    return false, false
  end
  local now = getServerTime()
  local bMember = now < (self.memberData.repiredtime or now)
  local bOnExper = false
  if self.memberData.repiredtime and self.memberData.freetime then
    bOnExper = bMember and now >= self.memberData.repiredtime - self.memberData.freetime and self.memberData.freetime > 0
  end
  return bMember, bOnExper
end

function MembersSysMgr:GetAdVoucherCount()
  return self.memberData.ad_voucher or 0
end

function MembersSysMgr:IsMemberByUin(uin)
  if not ns_business_config.vip_open_status then
    return false
  end
  if uin == AccountManager:getUin() then
    return self:IsMember()
  end
  if not self.memberCache[uin] then
    self:SetUnMembersUin(uin)
  else
    local now = getServerTime()
    local ismember = now < self.memberCache[uin]
    if not ismember then
      self.memberCache[uin] = nil
      self:SetUnMembersUin(uin)
    end
    return ismember
  end
  return false
end

function MembersSysMgr:SynchronizeUinTime(uin, time)
  local now = getServerTime()
  if time <= now then
    self:SetUnMembersUin(uin, self.reqCoolDown)
  else
    self.memberCache[uin] = time
  end
end

function MembersSysMgr:SetUnMembersUin(uin, timer)
  if tonumber(uin) ~= nil and tonumber(uin) > 0 then
    local nUin = tonumber(uin)
    local mod = nUin % 1
    if 0 < mod then
      local debugStr = debug.traceback()
      MiniLog("sundy------>uin unformat > ", uin, debugStr)
    end
    nUin = math.floor(nUin)
    if self.unMemberCache[nUin] then
      self.unMemberCache[nUin].weight = self.unMemberCache[nUin].weight + 1
      if timer then
        self.unMemberCache[nUin].timer = timer
      end
      return
    end
    self.unMemberCache[nUin] = {
      uin = nUin,
      timer = timer or 0,
      weight = 1
    }
  end
end

function MembersSysMgr:UnMembersTimerUpdate(dt)
  dt = dt or self.schedInterval
  for k, v in pairs(self.unMemberCache) do
    if v then
      if v.timer >= 0 then
        v.timer = v.timer - dt
      end
      if 0 > v.weight then
        self.unMemberCache[k] = nil
      end
    end
  end
end

function MembersSysMgr:MembersTimerUpdate()
  local now = getServerTime()
  for k, v in pairs(self.memberCache) do
    if v <= now then
      self.memberCache[k] = nil
      self:SetUnMembersUin(k)
    end
  end
end

function MembersSysMgr:SpliteGroupUin()
  local len = 10
  local tUins = {}
  local copyTab = copy_table(self.unMemberCache)
  local tempSortArray = {}
  for k, v in pairs(copyTab) do
    table.insert(tempSortArray, v)
    self.unMemberCache[v.uin].weight = self.unMemberCache[v.uin].weight - 1
  end
  if 1 < #tempSortArray then
    table.sort(tempSortArray, function(a, b)
      return a.weight > b.weight
    end)
  end
  for i, v in ipairs(tempSortArray) do
    if v and v.timer <= 0 and v.weight > 0 then
      table.insert(tUins, v.uin)
      self.unMemberCache[v.uin].weight = self.unMemberCache[v.uin].weight - 1
    end
    if len <= #tUins then
      break
    end
  end
  return tUins
end

function MembersSysMgr:DealGroupInfo(tInfo)
  local now = getServerTime()
  for k, v in pairs(tInfo) do
    if v > now then
      self.memberCache[k] = v
      self.unMemberCache[k] = nil
    else
      self:SetUnMembersUin(k, self.reqCoolDown)
    end
  end
end

function MembersSysMgr:OnMembersTimeExpired()
  if self:IsMember() then
    return
  end
  threadpool:work(function()
    self:OnMembersHeadBoxTimeExpired()
    self:OnMembersSkinTimeExpired()
    if GetInst("ChatBubbleMgr") then
      GetInst("ChatBubbleMgr"):CheckMembersTimeExpired()
    end
    if GetInst("BroadcastMgr") then
      GetInst("BroadcastMgr"):CheckMembersTimeExpired()
    end
  end)
end

function MembersSysMgr:OnMembersHeadBoxTimeExpired()
  if self:IsMember() then
    return
  end
  local curData = self:GetMembersData()
  local curHeadBox = AccountManager:getHeadFrameId()
  if curData.headBox_id == curHeadBox then
    local defaultHeadBox = 1
    HeadFrameCtrl:SetHeadFrameId(defaultHeadBox)
    local url_ = g_http_root_map .. "miniw/profile?act=setProfile&head_frame_id=" .. defaultHeadBox .. "&" .. http_getS1Map()
    ns_http.func.rpc(url_, function(ret_)
      if ret_ and ret_.ret then
        if ret_.ret == 0 then
          setkv("head_frame_id", defaultHeadBox)
          zone_refresh_ui()
          ShowGameTips(GetS(5297))
        else
        end
      else
        Log("ERROR: ret=nil")
      end
    end, nil, nil, true)
  end
end

function MembersSysMgr:OnMembersSkinTimeExpired()
  if self:IsMember() then
    return
  end
  local curData = self:GetMembersData()
  local curUseSkinId = AccountManager:getRoleSkinModel()
  
  local function resetHeadIcon()
    local headPath = getkv("head_pic_cache")
    if headPath and 0 < #headPath and gFunc_isStdioFileExist(headPath) then
      SetMiniLobbyRoleInfoIcon(headPath)
      HeadCtrl:UseNewHead(1, headPath)
    else
      local index = GetHeadIconIndex()
      SetMiniLobbyRoleInfoIcon("ui/roleicons/" .. index .. ".png")
      ns_playercenter.headIndexFile = "ui/roleicons/" .. index .. ".png"
      t_exhibition.playerinfo.headIndexFile = "ui/roleicons/" .. index .. ".png"
      HeadCtrl:UseNewHead(1, "ui/roleicons/" .. index .. ".png")
    end
  end
  
  local function use(skinDef, skinId)
    ShowGameTips(GetS(614))
    GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
    if GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinDef.ID) then
      if skinId == 0 then
        GetInst("ShopService"):UseChangeSkinHeadFrame(1)
      end
    else
      resetHeadIcon()
    end
  end
  
  if curUseSkinId == curData.skin_id then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(curUseSkinId)
    if AccountManager:useRoleSkinModel(0) then
      use(skinDef, 0)
    end
  end
end

function MembersSysMgr:ReqMembersData()
  self:UnScheduler("reqHandler")
  self.reqHandler = GetInst("MiniUIScheduler"):regGloabel(function()
    GetInst("MembersSysService"):ReqMembersSysInfo(function(ret)
      if ret and ret.ret == 0 and ret.data then
        self:InitMembersData(ret.data[1])
        self:OnMembersTimeExpired()
        self:UnScheduler("reqHandler")
      end
    end)
  end, 5, -1, 0, false)
end

function MembersSysMgr:ReqPayForMembers(type, call)
  GetInst("MembersSysService"):ReqPayForMembers(type, function(ret)
    if ret and ret.ret == 0 and ret.data then
      self:UnScheduler("openReqHandler")
      self:InitMembersData(ret.data[1], true)
      if call then
        call(ret)
      end
    elseif ret then
      GetInst("MembersSysService"):DealWithErrorCode(ret)
      self:UnScheduler("openReqHandler")
    end
  end)
  self:OnOpenOperateTimeoutListener(function(ret)
    if ret and ret.ret == 0 and ret.data then
      self:InitMembersData(ret.data[1], true)
      if call then
        call(ret)
      end
    end
  end)
end

function MembersSysMgr:ReqDeveloperStorePayForMembers(viptype, param, call)
  GetInst("MembersSysService"):ReqDeveloperstorePayForMembers(viptype, param, function(ret)
    if ret and ret.ret == 0 and ret.data then
      self:UnScheduler("openReqHandler")
      self:InitMembersData(ret.data[1], true)
      if call then
        call(ret)
      end
    elseif ret then
      GetInst("MembersSysService"):DealWithErrorCode(ret)
      self:UnScheduler("openReqHandler")
    end
  end)
  self:OnOpenOperateTimeoutListener(function(ret)
    if ret and ret.ret == 0 and ret.data then
      self:InitMembersData(ret.data[1], true)
      if call then
        call(ret)
      end
    end
  end)
end

function MembersSysMgr:ReqGroupMembersInfo()
  local tUin = self:SpliteGroupUin()
  if #tUin <= 0 then
    return
  end
  GetInst("MembersSysService"):ReqGroupMembersInfo(tUin, function(ret)
    if ret and ret.ret == 0 and ret.tvip_info then
      self:DealGroupInfo(ret.tvip_info)
    end
  end)
end

function MembersSysMgr:ReqSingleMembersInfo(uin, call)
  local tUin = {uin}
  if #tUin <= 0 then
    return
  end
  GetInst("MembersSysService"):ReqGroupMembersInfo(tUin, function(ret)
    if ret and ret.ret == 0 and ret.tvip_info then
      self:DealGroupInfo(ret.tvip_info)
    end
    if call then
      call(ret)
    end
  end)
end

function MembersSysMgr:ReqSetPrivilege(vip_type, pri_type, value, call)
  GetInst("MembersSysService"):ReqSetPrivilege(vip_type, pri_type, value, function(ret)
    if ret and ret.ret == 0 and ret.data then
      self:InitMembersData(ret.data[1])
    end
    if call then
      call(ret)
    end
  end)
end

function MembersSysMgr:ReqUseAdVoucher(call)
end

function MembersSysMgr:ReqUseAdVoucher(call)
  GetInst("MembersSysService"):ReqAdVoucherDetail(call)
end

function MembersSysMgr:ToMembersPayView(call, onOpenShopCall, onCloseShopCall)
  if getglobal("Shop"):IsShown() then
    if onOpenShopCall then
      onOpenShopCall()
    end
    if onCloseShopCall then
      GetInst("UIManager"):GetCtrl("Shop"):SetShopResetCall(onCloseShopCall)
    end
    GetInst("UIManager"):GetCtrl("Shop"):ChangeTab(13)
    local orderSwitch = GetInst("MiniUIManager"):GetCtrl("OrderSwitch")
    if orderSwitch then
      orderSwitch:ToVipContent(call)
    end
  else
    GetInst("UIManager"):Open("Shop", {
      tabType = 13,
      call = function()
        if onOpenShopCall then
          onOpenShopCall()
        end
        if onCloseShopCall then
          GetInst("UIManager"):GetCtrl("Shop"):SetShopResetCall(onCloseShopCall)
        end
        local orderSwitch = GetInst("MiniUIManager"):GetCtrl("OrderSwitch")
        if orderSwitch then
          orderSwitch:ToVipContent(call)
        end
      end
    })
  end
end

function MembersSysMgr:SetSingleMembersInfo(uin)
  uin = tonumber(uin)
  local isMember = self:IsMemberByUin(uin)
  if isMember then
    self:SetInGameMembersVipIcon(uin)
    return
  end
  if uin <= 0 then
    return
  end
  GetInst("MembersSysMgr"):ReqSingleMembersInfo(uin, function(ret)
    GetInst("MembersSysMgr"):SetInGameMembersVipIcon(uin)
  end)
end

function MembersSysMgr:SetInGameMembersVipIcon(uin)
  local vipColor = {
    r = 209,
    g = 59,
    b = 59
  }
  if GetInst("MembersSysMgr"):IsMemberByUin(uin) then
    if not CurWorld then
      return
    end
    local num = CurWorld:getActorMgr():getNumPlayer()
    if num <= 0 then
      return
    end
    local player
    for i = 0, num - 1 do
      local t_player = CurWorld:getActorMgr():getIthPlayer(i)
      if t_player and t_player:getUin() == uin then
        player = t_player
        break
      end
    end
    local body = player and player:getBody() or nil
    if body then
      body:setVipIconVisible(true)
      body:setVipIconName("ui/mobile/texture0/buzzVip", "icon", 1)
      body:setVipNameColor(vipColor.r, vipColor.g, vipColor.b)
    end
  end
end

function MembersSysMgr:ReqUseMembersExperienceCard(itemid, num, call, timeOutListen)
  timeOutListen = timeOutListen or 1
  GetInst("MembersSysService"):ReqUseMembersExperienceCard(itemid, num, function(ret)
    if ret and ret.ret == 0 and ret.data then
      self:UnScheduler("openReqHandler")
      self:InitMembersData(ret.data[1], true)
      ShowGameTipsWithoutFilter(GetS(70822))
    end
    if call then
      call(ret)
    end
  end)
  if timeOutListen ~= 1 then
    return
  end
  self:OnOpenOperateTimeoutListener(function(ret)
    if ret and ret.ret == 0 and ret.data then
      self:InitMembersData(ret.data[1], true)
      ShowGameTipsWithoutFilter(GetS(70822))
    end
    if call then
      call(ret)
    end
  end)
end

function MembersSysMgr:GetIsVipExpCardId(id, num, use)
  local ids = {
    10027,
    10028,
    10029,
    10030,
    10033,
    10034,
    10035,
    10036
  }
  local idx = -1
  for i, v in ipairs(ids) do
    if id == v then
      idx = i
      break
    end
  end
  if 0 < idx and use then
    self:ReqUseMembersExperienceCard(id, num)
  end
  return 0 < idx
end

function MembersSysMgr:CheckStringFitVipFaceCode(string, bForce)
  if not bForce and self:IsMember() then
    return false
  end
  for i = 1, 18 do
    local faceCode = "#A" .. 300 + i
    if string.find(string, faceCode) then
      if not bForce then
        ShowGameTipsWithoutFilter(GetS(70825))
      end
      return true
    end
  end
  return false
end

function MembersSysMgr:OnOpenOperateTimeoutListener(call)
  self:UnScheduler("openReqHandler")
  self.openReqHandler = GetInst("MiniUIScheduler"):regGloabel(function()
    GetInst("MembersSysService"):ReqMembersSysInfo(function(ret)
      if call then
        call(ret)
      end
      self:UnScheduler("openReqHandler")
    end)
  end, 10, -1, 10, false)
end

function MembersSysMgr:ReqCreatetVipOrder(config)
  local amount = config.cost_num or 0
  local itemid = config.item_id or 0
  local apiId = GetClientInfo():GetAppId()
  local payType = 0
  local payItemName = ""
  local itemDef = ItemDefCsv:get(itemid)
  if itemDef then
    payItemName = itemDef.Name
  end
  if SdkManager:hasTPPay() then
    if apiId == 1 or IsMiniCps(apiId) or apiId == 310 then
      SetPayInfo(payItemName, amount, 0, g_enum_payType.vip, config)
      getglobal("ChoosePayTypeFrame"):Show()
      return
    end
    payType = 1
  elseif apiId ~= 4 and apiId ~= 5 and apiId ~= 6 and not IsIosPlatform() then
    if GetClientInfo():getImsi() == 0 then
      ShowGameTips(GetS(967), 3)
      return
    elseif GetClientInfo():getImsi() == 1 then
      ShowGameTips(GetS(885), 3)
      return
    end
  end
  self:CreatetVipOrder(config, payType)
end

function MembersSysMgr:ReqVipDemand(store_id, targetuin, mailtitle, mailcontent, mailctx, call)
  GetInst("MembersSysService"):ReqVipDemand(store_id, targetuin, mailtitle, mailcontent, mailctx, function(ret)
    if call then
      call(ret)
    end
  end)
end

function MembersSysMgr:ReqVipGet(store_id, targetuin, mail_id, call)
  GetInst("MembersSysService"):ReqVipGet(store_id, targetuin, mail_id, function(ret)
    if ret and ret.ret == 0 and ret.data then
      self:InitMembersData(ret.data[1], true)
    end
    if call then
      call(ret)
    end
  end)
end

function MembersSysMgr:ReqVipDemandReply(store_id, targetuin, mailstern, mailtitle, mailcontent, reply, mailctx, mail_id, call)
  GetInst("MembersSysService"):ReqVipDemandReply(store_id, targetuin, mailstern, mailtitle, mailcontent, reply, mailctx, mail_id, function(ret)
    if call then
      call(ret)
    end
  end)
end

function MembersSysMgr:CreatetVipOrder(config, payType)
  local store_id = config.store_id or 0
  local amount = config.cost_num or 0
  local itemid = config.item_id or 0
  GetInst("MembersSysService"):ReqCreatetVipOrder(store_id, amount, payType, function(ret)
    MiniLog("merciret", ret)
    if ret and ret.ret == 0 and ret.account_orderid then
      local payAmount = amount / 100
      MiniLog("merciext", ret.ext)
      GetInst("ShopMoneyPay"):SetPayExtendParams(ret.ext)
      GetInst("ShopMoneyPay"):MoneyPay(ret.account_orderid, store_id, payAmount, itemid, g_enum_payType.vip, payType)
    end
    if call then
      call(ret)
    end
  end)
end

function MembersSysMgr:UpdateMemberData()
  if self.updateDataScheduler then
    GetInst("MiniUIScheduler"):unreg(self.updateDataScheduler)
    self.updateDataScheduler = nil
  end
  self.updateDataScheduler = GetInst("MiniUIScheduler"):regGloabel(function()
    GetInst("MembersSysService"):ReqMembersSysInfo(function(ret)
      MiniLog("merciret", ret)
      if ret and ret.ret == 0 and ret.data then
        local lasttime, date = self:GetMembersRepiredtime()
        local curtime = ret.data[1].repiredtime or 0
        if 0 < curtime and lasttime < curtime then
          self:InitMembersData(ret.data[1], true)
          if AccountManager.data_update then
            AccountManager:data_update()
          end
          if self.updateDataScheduler then
            GetInst("MiniUIScheduler"):unreg(self.updateDataScheduler)
            self.updateDataScheduler = nil
          end
          local vipPayNode = GetInst("MiniUIManager"):GetUI("VipPaymentAutoGen")
          if vipPayNode and vipPayNode.ctrl then
            vipPayNode.ctrl:OnPaySuc()
          end
        end
      end
    end)
  end, 3, 10, 2, false)
end
