local BroadcastMgr = Class("BroadcastMgr")
local instance
local EVENTNAME = {
  DISPATCHER_BROADCAST_FROM_HOST = "DISPATCHER_BROADCAST_FROM_HOST",
  DISPATCHER_BROADCAST_FROM_CLIENT = "DISPATCHER_BROADCAST_FROM_CLIENT"
}

function BroadcastMgr:GetInst()
  if instance == nil then
    instance = ClassList.BroadcastMgr.instance()
  end
  return instance
end

function BroadcastMgr:Init()
  self:InitData()
  self:ReqBroadcastData()
end

function BroadcastMgr:InitData()
  self.data = {}
  self.queueList = {}
  self.roleInfo = {}
  self.handle_host = nil
  self.handle_client = nil
  ns_business_config.broadcast.reorg = nil
  ns_business_config.broadcast.reorgBuy = nil
  ns_business_config.broadcast.reorg_id = nil
end

function BroadcastMgr:SetBroadcastData(ret)
  if ret.data then
    self.data = ret.data
    local VipEntrySell = GetInst("MiniUIManager"):GetCtrl("VipEntrySell")
    if VipEntrySell then
      VipEntrySell:InitListView()
    end
  end
end

function BroadcastMgr:IsBroadcastGet(id)
  local now = getServerTime()
  local bubble_list = self.data.broadcast_list or {}
  local isGet = false
  if bubble_list[id] and (bubble_list[id].timeout == -1 or now < bubble_list[id].timeout) then
    isGet = true
  end
  return isGet
end

function BroadcastMgr:GetExperienceTime(id)
  local now = getServerTime()
  local broadcast_list = self.data.broadcast_list or {}
  local time = 0
  if broadcast_list[id] and now < broadcast_list[id].timeout then
    time = broadcast_list[id].timeout
  end
  local dhmsStr = ""
  if 0 < time - now then
    dhmsStr = GetInst("TimerUtil"):GetDateFormatAutoFix(time - now)
  end
  return time, dhmsStr
end

function BroadcastMgr:GetCurrentUsing()
  self:CheckMembersTimeExpired()
  return self.data.using_broadcast or 0
end

function BroadcastMgr:SetDefaultUsing()
  self.data.using_broadcast = 0
end

function BroadcastMgr:CheckMembersTimeExpired()
  local bVip = GetInst("MembersSysMgr"):IsMember()
  local curBubbleCfg = self:GetBroadcastInfoByID(self.data.using_broadcast)
  if curBubbleCfg.Type == 1 and not bVip then
    self:SetDefaultUsing()
    self:ReqUseBroadcast(0, nil, true)
  end
end

function BroadcastMgr:GetBroadcastData()
  return self.data
end

function BroadcastMgr:GetBroadcastItemCount()
  local tab = self:GetSortBroadcastCfg()
  return #tab
end

function BroadcastMgr:GetBroadcastBuyCount()
  local tab = self:GetSortBuyBroadcastCfg()
  return #tab
end

function BroadcastMgr:GetBroadcastCfg()
  return ns_business_config.broadcast.orig or {}
end

function BroadcastMgr:GetSortBroadcastCfg()
  self:OrganizeData()
  return ns_business_config.broadcast.reorg
end

function BroadcastMgr:GetSortBuyBroadcastCfg()
  self:OrganizeData()
  return ns_business_config.broadcast.reorgBuy
end

function BroadcastMgr:GetBroadcastInfoByID(id)
  self:OrganizeData()
  local source = ns_business_config.broadcast.reorg_id
  return source[id] or {}
end

function BroadcastMgr:OrganizeData()
  local bVip = GetInst("MembersSysMgr"):IsMember()
  local listdata = {}
  local listdataBuy = {}
  local listdata_id = {}
  local source = self:GetBroadcastCfg()
  for i, v in ipairs(source or {}) do
    if not listdata[v.BroadcastID] then
      listdata[v.BroadcastID] = {
        Type = v.Type,
        BroadcastID = v.BroadcastID,
        isGet = false,
        JumpPath = v.JumpPath,
        Items = {}
      }
      if v.Type == 1 then
        listdata[v.BroadcastID].isGet = bVip
      else
        listdata[v.BroadcastID].isGet = self:IsBroadcastGet(v.BroadcastID)
      end
      if listdata[v.BroadcastID].isGet then
        table.insert(listdataBuy, listdata[v.BroadcastID])
      end
      listdata_id[v.BroadcastID] = listdata[v.BroadcastID]
    end
    table.insert(listdata[v.BroadcastID].Items, v)
  end
  table.sort(listdata, function(a, b)
    return a.BroadcastID < b.BroadcastID
  end)
  ns_business_config.broadcast.reorg = listdata
  ns_business_config.broadcast.reorgBuy = listdataBuy
  ns_business_config.broadcast.reorg_id = listdata_id
end

function BroadcastMgr:GetBroadcastCfgItemById(id)
  local tab = self:GetSortBroadcastCfg()
  return tab[id]
end

function BroadcastMgr:GetBroadcastItemDefs(itemData)
  local defs = {}
  for i, v in ipairs(itemData.Items) do
    if v.ItemID > 0 then
      local def = DefMgr:getItemDef(v.ItemID)
      if def then
        table.insert(defs, def)
      end
    end
  end
  return defs
end

function BroadcastMgr:ReqBroadcastData(call)
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "broadcast_get_data"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, function(ret)
    self:SetBroadcastData(ret)
    if call then
      call(ret)
    end
  end, nil, nil, true, true)
end

function BroadcastMgr:ReqUseBroadcastItem(item_id, count, call)
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "broadcast_use_item",
    item_id = item_id,
    item_num = count or 1
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "BroadcastMgr:ReqUseBroadcast business?act=broadcast_use_item")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    self:SetBroadcastData(ret)
    if call then
      call(ret)
    end
  end, nil, nil, true, true)
end

function BroadcastMgr:ReqUseBroadcast(item_id, call, bSilence)
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "broadcast_use_record",
    param_id = item_id
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  if not bSilence then
    ShowLoadLoopFrame(true, "BroadcastMgr:ReqUseBroadcast business?act=broadcast_use_record")
  end
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    self:SetBroadcastData(ret)
    if call then
      call(ret)
    end
  end, nil, nil, true, true)
end

function BroadcastMgr:ReqBuyBroadcast(item_id, call)
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "broadcast_buy",
    item_id = item_id
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowNoTransparentLoadLoop()
  ns_http.func.rpc(url, function(ret)
    HideNoTransparentLoadLoop()
    self:SetBroadcastData(ret)
    if call then
      call(ret)
    end
  end, nil, nil, true, true)
end

function BroadcastMgr:OnEnterGameSuccess()
  self:InitInGame()
  self:OnSelfEnterGame()
end

function BroadcastMgr:OnQuitGameSuccess()
  self.bOnExcute = false
  self.queueList = {}
end

function BroadcastMgr:InitInGame()
  self.bOnExcute = false
  self.queueList = {}
  self:InitInGameUI()
end

function BroadcastMgr:CloseInGameUI()
  GetInst("MiniUIManager"):CloseUI("InGameCastAutoGen")
end

function BroadcastMgr:InitInGameUI()
  if self:GetInGameCastCtrl() then
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    return
  end
  GetInst("MiniUIManager"):OpenUI("InGameCast", "miniui/miniworld/t_shop", "InGameCastAutoGen", {
    fullScreen = {Type = "Normal"},
    disableOperateUI = true
  })
end

function BroadcastMgr:GetInGameCastCtrl()
  return GetInst("MiniUIManager"):GetCtrl("InGameCast")
end

function BroadcastMgr:SetOnExcute(bOn)
  self.bOnExcute = bOn
end

function BroadcastMgr:AnimationPlayEnabled()
  local enabled = true
  if not CurWorld then
    enabled = false
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    enabled = false
  end
  if not self:GetInGameCastCtrl() then
    enabled = false
  end
  if #self.queueList <= 0 then
    enabled = false
  end
  return enabled
end

function BroadcastMgr:ExcutePlayAnimation()
  if not self:AnimationPlayEnabled() then
    return
  end
  if self.bOnExcute then
    return
  end
  self:SetOnExcute(true)
  local data = self.queueList[1]
  local delayTime = tonumber(data.uin) == tonumber(AccountManager:getUin()) and 3 or 0.5
  threadpool:delay(delayTime, function()
    if not self:AnimationPlayEnabled() then
      return
    end
    self:GetRoleInfo(data.uin, function(userinfo)
      self:PlayAnimation(data, userinfo)
    end)
  end)
end

function BroadcastMgr:PlayAnimation(data, userInfo)
  if data and next(userInfo) then
    table.remove(self.queueList, 1)
    local ctrl = self:GetInGameCastCtrl()
    if ctrl and ctrl.PlayAnimation then
      GetInst("MiniUIManager"):ShowUI("InGameCastAutoGen")
      ctrl:PlayAnimation(data, userInfo)
    else
      self:SetOnExcute(false)
    end
  else
    self:SetOnExcute(false)
  end
end

function BroadcastMgr:ResetAnimation()
  local ctrl = self:GetInGameCastCtrl()
  if ctrl and ctrl.SetCasterSelectIdx then
    ctrl:SetCasterSelectIdx(0)
  end
  self:SetOnExcute(false)
end

function BroadcastMgr:QueueMessage(msg)
  if IsInHomeLandMap and IsInHomeLandMap() then
    return
  end
  if not _G.IsServerBuild then
    GetInst("MembersSysMgr"):SynchronizeUinTime(msg.uin, msg.vipTime)
  end
  if msg.id <= 0 then
    return
  end
  table.insert(self.queueList, msg)
end

function BroadcastMgr:OnSelfEnterGame()
  if not CurWorld then
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    return
  end
  local msg = {
    id = self:GetCurrentUsing(),
    uin = AccountManager:getUin(),
    vipTime = GetInst("MembersSysMgr"):GetMembersRepiredtime()
  }
  if not CurWorld:isRemoteMode() then
    SandboxLuaMsg.sendBroadCast(EVENTNAME.DISPATCHER_BROADCAST_FROM_HOST, msg)
    self:QueueMessage(msg)
  else
    SandboxLuaMsg.sendToHost(EVENTNAME.DISPATCHER_BROADCAST_FROM_CLIENT, msg)
  end
end

function BroadcastMgr:GetRoleInfo(uin, call)
  if not self.roleInfo[uin] then
    ns_playercenter.func.WWW_get_player_profile(uin, function(ret_)
      if ret_ and ret_.ret == 0 and ret_.profile and ret_.profile.RoleInfo then
        self.roleInfo[uin] = {
          name = ret_.profile.RoleInfo.NickName,
          uin = uin,
          model = ret_.profile.RoleInfo.Model,
          skin = ret_.profile.RoleInfo.SkinID,
          frameid = ret_.profile.RoleInfo.head_id
        }
        if call then
          call(self.roleInfo[uin])
        end
        return
      end
      if call then
        call({})
      end
    end)
  elseif call then
    call(self.roleInfo[uin])
  end
end

function BroadcastMgr:GetBagItemExist(item_id)
  local count = AccountManager:getAccountData():getBagSize()
  for i = 1, count do
    local accountItem = AccountManager:getAccountData():getAccountItem(i - 1)
    if accountItem ~= nil and accountItem.itemId == item_id then
      return true, accountItem.num
    end
  end
  return false, 0
end
