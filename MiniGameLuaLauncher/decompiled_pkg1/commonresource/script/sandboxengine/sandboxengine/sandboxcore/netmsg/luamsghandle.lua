local tbGlobalMsg = SANDBOX_LUAMSG_NAME.GLOBAL
LuaMsgHandler = {}

function LuaMsgHandler:SubscribeLuaMsg()
  print("LuaMsgHandler:SubscribeLuaMsg")
  self:SubscribeClientHandle()
  self:SubscribeHostHandle()
  self:SubscribeTrackingPlayersHandle()
  self:SubscribeDisplayboardHandle()
end

function handleMultiMapTeleport(content, pcallback, useNewThread)
  print("handleMultiMapTeleport", content)
  local members = content.members
  
  local function callback(retCode, mapInfo)
    if pcallback then
      pcallback(retCode, mapInfo)
    end
    print("handleMultiMapTeleport call back", retCode, mapInfo)
    if retCode ~= 0 then
      return
    end
    local selfUin = 0
    if GetGameInfo():GetRoomHostType() ~= ROOM_SERVER_RENT and WorldMgr then
      selfUin = WorldMgr:getWorldOwnerUin()
    end
    local telContent = {ret = retCode, mapinfo = mapInfo}
    for i, uin in ipairs(members) do
      if uin == selfUin then
        startMapTeleport(telContent)
      else
        SandboxLuaMsg.sendToClient(uin, tbGlobalMsg.MULTI_MAP_TELEPORT_TOCLIENT, telContent)
      end
    end
  end
  
  if useNewThread then
    threadpool:work(function()
      GetInst("RoomService"):ReqJoinQuickupCSRoomByMultiTeleport(content, callback)
    end)
  else
    GetInst("RoomService"):ReqJoinQuickupCSRoomByMultiTeleport(content, callback)
  end
end

function ReqMultiMapTeleport(mapId, members, targetPos, callback)
  print("ReqMultiMapTeleport", mapId, members, targetPos)
  local content = {
    mapid = mapId,
    members = members,
    pos = targetPos
  }
  content.body = GetInst("RoomService"):GetAppendQuickupPostData("")
  content.country = gFunc_getCountry()
  if CurWorld and not CurWorld:isRemoteMode() then
    print("ReqMultiMapTeleport host or single")
    handleMultiMapTeleport(content, callback)
  else
    print("ReqMultiMapTeleport client or rent", content.body)
    SandboxLuaMsg.sendToHost(tbGlobalMsg.MULTI_MAP_TELEPORT_TOHOST, content)
  end
end

function SyncStudioParam2Client(uin, paramstr)
  SandboxLuaMsg.sendToClient(uin, tbGlobalMsg.SYNC_STUDIO_PARAM_2_CLIENT, {params = paramstr})
end

function ReqOperaMatchingTeleport(mapId, opera, type, sceneId, appId)
  local content = {
    type = type,
    detail = {
      opera = opera,
      mapid = mapId,
      scene = sceneId,
      appid = appId
    }
  }
  if CurWorld and CurWorld:isRemoteMode() then
    SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.CLOUD.TELEPORT_REGISTER_TOHOST, content)
  end
end

function BPMathStartSingleGameNotify()
  print("BPMathStartSingleGameNotify")
  SandboxLuaMsg.sendBroadCast(_G.SANDBOX_LUAMSG_NAME.GLOBAL.BPMATH_START_SINGLE_GAME_NOTIFY_TOCLIENT, {})
end

function BPMathSingleResultNotify(uin, data)
  print("BPMathSingleResultNotify", uin, data)
  SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.GLOBAL.BPMATH_SINGLE_BATTLE_RESULT_NOTIFY_TOCLIENT, {data = data})
end

function LuaMsgHandler.luaOnMapTeleportClient(content)
  print("call LuaMsgHandler.luaOnMapTeleportClient on client")
  startMapTeleport(content)
end

function LuaMsgHandler.luaOnTeleportInvitedToHost(content)
  if not content then
    return
  end
  local selfUin = 0
  if GetGameInfo():GetRoomHostType() ~= ROOM_SERVER_RENT and WorldMgr then
    selfUin = WorldMgr:getWorldOwnerUin()
  end
  if selfUin == content.beInvitedUin then
    LuaMsgHandler.luaOnTeleportInvitedToClient(content)
  else
    local eventname = tbGlobalMsg.TELEPORT_SEND_INVITE_TOCLIENT
    SandboxLuaMsg.sendToClient(content.beInvitedUin, eventname, content)
  end
end

function LuaMsgHandler.luaOnTeleportInvitedToClient(content)
  if content then
    content.keep = true
  end
  if content then
    content.disableOperateUI = true
  end
  GetInst("MiniUIManager"):OpenUI("BeInvitePanel", "miniui/miniworld/cloudportal", "BeInvitePanelAutoGen", content)
end

function LuaMsgHandler.luaOnTpInviteConfirmToHost(content)
  if not content then
    return
  end
  local selfUin = 0
  if GetGameInfo():GetRoomHostType() ~= ROOM_SERVER_RENT and WorldMgr then
    selfUin = WorldMgr:getWorldOwnerUin()
  end
  if selfUin == content.inviterUin then
    LuaMsgHandler.luaOnTpInviteConfirmToClient(content)
  else
    local eventname = tbGlobalMsg.TELEPORT_INVITE_CONFIRM_TOCLIENT
    SandboxLuaMsg.sendToClient(content.inviterUin, eventname, content)
  end
end

function LuaMsgHandler.luaOnTpInviteConfirmToClient(content)
  local listCtrl = GetInst("MiniUIManager"):GetCtrl("MemberList")
  if listCtrl then
    local status = content.status
    local beInvited = content.beInvitedUin
    listCtrl:SetMemberStatus(beInvited, status)
  end
end

function LuaMsgHandler.luaOnHostAskClientReportCheat(content)
  if content and content.errCode then
    RoomCheatReport(content.errCode)
  end
end

function SendClientReprotCheat(uin, error_code)
  SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.REPORT_CHEAT_INFO_TOCLIENT, {errCode = error_code})
end

function LuaMsgHandler.luaMultiMapTeleportHost(content)
  print("call LuaMsgHandler.luaMultiMapTeleportHost on host")
  handleMultiMapTeleport(content, nil, true)
end

function LuaMsgHandler.luaShopAdNpcHost_RewardHandle(info)
  print("call LuaMsgHandler.luaShopAdNpcHost_ExtralReward on host", info)
  if not (info and info.player_uin) or info.player_uin == 0 then
    return
  end
  if not info.order_id or info.order_id == 0 then
    return
  end
  local uin = info.player_uin
  
  local function callback(ret)
    print("LuaMsgHandler.luaShopAdNpcHost_RewardHandle callback = ", ret)
    if ret and ret.ret == 0 and ret.data then
      local itemId = ret.data[1] and ret.data[1].id or 0
      local itemNum = ret.data[1] and ret.data[1].num or 0
      local player
      if WorldMgr and WorldMgr.getPlayerByUin then
        player = WorldMgr:getPlayerByUin(uin)
      elseif CurWorld and CurWorld:getActorMgr() then
        player = CurWorld:getActorMgr():findPlayerByUin(uin)
      end
      if player and ClientCurGame and ClientCurGame:isInGame() then
        player:gainItems(itemId, itemNum, 1, true)
      end
    end
  end
  
  local url = g_http_root .. "miniw/business?"
  local reqParams = {
    act = "take_cargo_order",
    id = info.order_id,
    user = uin
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("luaShopAdNpcHost_RewardHandle", url)
  ns_http.func.rpc(url, callback, nil, nil, true, true)
end

function LuaMsgHandler.luaShopExtraStoreItem_RewardHandle(info)
  print("call LuaMsgHandler.luaShopExtraStoreItem_RewardHandle on host")
  if not (info and info.player_uin) or info.player_uin == 0 then
    return
  end
  if not info.order_id or info.order_id == 0 then
    return
  end
  local uin = info.player_uin
  
  local function callback(ret)
    print("LuaMsgHandler.luaShopExtraStoreItem_RewardHandle callback ret = ", ret)
    if ret and ret.ret == 0 and ret.data then
      local itemId = ret.data and ret.data.id or 0
      local itemNum = ret.data and ret.data.num or 0
      local player
      if WorldMgr and WorldMgr.getPlayerByUin then
        player = WorldMgr:getPlayerByUin(uin)
      elseif CurWorld and CurWorld:getActorMgr() then
        player = CurWorld:getActorMgr():findPlayerByUin(uin)
      end
      if player and ClientCurGame and ClientCurGame:isInGame() then
        local addnum = player:gainItems(itemId, itemNum, 1, true)
        local code = addnum and 0 <= addnum and ErrorCode.OK or ErrorCode.FAILED
        print("SHOP_EXTRASTOREITEM_TOCLIENT uin =", uin, ", code = ", code, ", itemId = ", itemId, ", itemNum = ", itemNum)
        SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.GLOBAL.SHOP_EXTRASTOREITEM_TOCLIENT, {
          code = code,
          itemId = itemId,
          itemNum = itemNum
        })
      end
    end
  end
  
  local url = g_http_root .. "miniw/mall?"
  local reqParams = {
    act = "verify_bag_item",
    token = info.order_id,
    role_id = uin
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, callback, nil, nil, true, true)
end

function LuaMsgHandler.ShopExtraStoreItemState_ToClient(info)
  print("call LuaMsgHandler.ShopExtraStoreItemState_ToClient info = ", info)
  if not info or not info.code then
    return
  end
  threadpool:work(function()
    if info.code == ErrorCode.OK then
      threadpool:wait(3)
      if GetInst("UIManager"):GetCtrl("ShopWareInfo") then
        GetInst("UIManager"):GetCtrl("ShopWareInfo"):ExtractItem_callback(info.code, info.itemId, info.itemNum)
      end
    else
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[info.code]), 3)
    end
  end)
end

function _report_action_log(uin, key, tab)
  if type(uin) ~= "number" and type(uin) ~= "string" then
    gFunc_SLOG("_report_action_log error type of uin is " .. type(uin))
    return
  end
  if type(key) ~= "string" then
    gFunc_SLOG("_report_action_log error type of key is " .. type(key))
    return
  end
  if gFunc_ActionLog then
    local ok, err = pcall(function()
      local s = JSON:encode(tab)
      gFunc_ActionLog(uin, key, s)
    end)
    if not ok then
      gFunc_SLOG("_report_action_log error uin=" .. uin .. " key=" .. key .. " err=" .. table.tostring(err))
      return
    end
  end
end

function LuaMsgHandler.luaDeveloperstoreExtraStoreItemToHost(info)
  if isAbroadEvn() then
    local uin = info.role_id
    if not info.itemid or info.itemid == 0 then
      return
    end
    if not info.itemnum or info.itemnum == 0 then
      return
    end
    local player
    if WorldMgr and WorldMgr.getPlayerByUin then
      player = WorldMgr:getPlayerByUin(uin)
    elseif CurWorld and CurWorld:getActorMgr() then
      player = CurWorld:getActorMgr():findPlayerByUin(uin)
    end
    if player and ClientCurGame and ClientCurGame:isInGame() then
      player:gainItems(info.itemid, info.itemnum, 1, true)
      OnDeveloperBuyItemTriggerEventHost(info.itemid, uin, info.itemnum)
    end
    return
  end
  print("hx luaDeveloperstoreExtraStoreItemToHost info", info)
  gFunc_SLOG("developer_store extra start info=" .. table.tostring(info))
  if not (info and info.role_id) or info.role_id == 0 then
    return
  end
  if not info.order_id or info.order_id == 0 then
    return
  end
  if not info.mapid or info.mapid == 0 then
    return
  end
  if not info.itemid or info.itemid == 0 then
    return
  end
  if not info.itemnum or info.itemnum == 0 then
    return
  end
  if not info.authoruin or info.authoruin == 0 then
    return
  end
  if not info.version then
    return
  end
  if not info.seq then
    return
  end
  if not WorldMgr or tonumber(info.mapid) ~= WorldMgr:getFromWorldID() then
    gFunc_SLOG("luaDeveloperstoreExtraStoreItemToHost mapid not match info.mapid=" .. info.mapid .. ",room map id= " .. WorldMgr:getFromWorldID())
    print("mapid not match info.mapid=" .. info.mapid .. "WorldMgr.FromWorldID=" .. WorldMgr:getFromWorldID())
    return
  end
  print("hx luaDeveloperstoreExtraStoreItemToHost", 1)
  local role_id = info.role_id
  local order_id = info.order_id
  local mapid = info.mapid
  local itemid = info.itemid
  local itemnum = info.itemnum
  local authoruin = info.authoruin
  local version = info.version
  local seq = info.seq
  print("hx luaDeveloperstoreExtraStoreItemToHost", 2)
  local uin = info.role_id
  local url = g_http_root .. "miniw/mall?"
  local reqParams = {
    act = "verify_bag_item",
    token = order_id,
    role_id = role_id,
    HostUin = 0,
    AuthorUin = authoruin,
    MapID = mapid,
    ItemID = itemid,
    ItemNum = itemnum,
    MapBagVersion = version
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("hx luaDeveloperstoreExtraStoreItemToHost", 3)
  
  local function callback(ret)
    print("hx luaDeveloperstoreExtraStoreItemToHost ret", ret)
    gFunc_SLOG("developer_store callback uin=" .. uin .. " ret=" .. table.tostring(ret) .. " info=" .. table.tostring(info))
    if not ret then
      SandboxLuaMsg.sendToClient(role_id, _G.SANDBOX_LUAMSG_NAME.GLOBAL.DEVELOPERSTORE_EXTRASTOREITEM_TOCLIENT, {code = -1})
      _report_action_log(uin, "developer_store_order_failed", {reason = "no ret", info = info})
      return
    end
    if ret.ret == ErrorCode.DEV_MAPSTORE_NEED_REFRESH or ret.ret == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
      if seq < 3 then
        SandboxLuaMsg.sendToClient(role_id, _G.SANDBOX_LUAMSG_NAME.GLOBAL.DEVELOPERSTORE_EXTRASTOREITEM_TOCLIENT, {
          code = 0,
          itemid = itemid,
          itemnum = itemnum,
          reshtypepe = ret.ret,
          role_id = role_id,
          order_id = order_id,
          mapid = mapid,
          authoruin = authoruin,
          seq = seq
        })
      end
      _report_action_log(uin, "developer_store_order_failed", {
        reason = "need refresh",
        info = info
      })
    elseif ret.ret == 0 and ret.data then
      local itemId = ret.data and ret.data.id or 0
      local itemNum = ret.data and ret.data.num or 0
      local player
      if WorldMgr and WorldMgr.getPlayerByUin then
        player = WorldMgr:getPlayerByUin(uin)
      elseif CurWorld and CurWorld:getActorMgr() then
        player = CurWorld:getActorMgr():findPlayerByUin(uin)
      end
      local ok, err = pcall(function()
        local s = JSON:encode({
          extra_1 = order_id,
          extra_2 = "" .. itemid,
          extra_3 = "" .. itemnum
        })
        gFunc_ActionLog(uin, "developer_store_gain_item", s)
        if gFunc_ActionLoggerClientReport then
          gFunc_ActionLoggerClientReport(uin, 64003, "developer_store_gain_item", s)
        end
      end)
      if not ok then
        print("gFunc_ActionLog DeveloperStoreItem error: " .. table.tostring(err))
        gFunc_SLOG("gFunc_ActionLog DeveloperStoreItem error: " .. table.tostring(err))
      end
      if player and ClientCurGame and ClientCurGame:isInGame() then
        SandboxLuaMsg.sendToClient(role_id, _G.SANDBOX_LUAMSG_NAME.GLOBAL.DEVELOPERSTORE_EXTRASTOREITEM_TOCLIENT, {
          code = 0,
          itemid = itemid,
          itemnum = itemnum
        })
        player:gainItems(itemId, itemNum, 1, true)
        OnDeveloperBuyItemTriggerEventHost(itemId, uin, itemnum)
      end
    elseif ret.ret then
      SandboxLuaMsg.sendToClient(role_id, _G.SANDBOX_LUAMSG_NAME.GLOBAL.DEVELOPERSTORE_EXTRASTOREITEM_TOCLIENT, {
        code = ret.ret
      })
      _report_action_log(uin, "developer_store_order_failed", {
        reason = "ret code " .. ret.ret,
        info = info
      })
    else
      print("hx LuaMsgHandler.luaDeveloperstoreExtraStoreItem_RewardHandle2 callback ret = ", ret)
      SandboxLuaMsg.sendToClient(role_id, _G.SANDBOX_LUAMSG_NAME.GLOBAL.DEVELOPERSTORE_EXTRASTOREITEM_TOCLIENT, {code = ret})
      _report_action_log(uin, "developer_store_order_failed", {reason = "default", info = info})
    end
  end
  
  ns_http.func.rpc(url, callback, nil, nil, true, true)
  print("hx luaDeveloperstoreExtraStoreItemToHost url", url)
end

function LuaMsgHandler.luaDeveloperstoreExtraStoreItemToClient(info)
  if not info or not info.code then
    SetItemCanBuyAgain(true)
    return
  end
  threadpool:work(function()
    if info.code == ErrorCode.OK then
      if info.reshtypepe then
        DeveloperStoreResh(info.seq, info.reshtypepe, info.role_id, info.authoruin, info.mapid, info.itemid, info.itemnum, info.order_id)
        return
      else
        DeveloperExtraStoreSuccess(info.itemid, info.num)
      end
    else
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[info.code]), 3)
    end
    SetItemCanBuyAgain(true)
  end)
end

function LuaMsgHandler.luaOnCoinConvertStar(content)
  MiniLog("call luaOnCoinConvertStar ", FormatPrint(2, content, "content"))
  
  local function verifyStarCallback(ret)
    MiniLog("call verifyStarCallback", FormatPrint(2, ret, "content"))
    if ret and ret.ret == 0 and ret.data then
      local itemNum = ret.data.num
      if WorldMgr and WorldMgr.getPlayerByUin then
        local player = WorldMgr:getPlayerByUin(content.player_uin)
        if player then
          player:starConvert(itemNum * MiniCoin_Star_Ratio)
          SandboxLuaMsg.sendToClient(content.player_uin, _G.SANDBOX_LUAMSG_NAME.GLOBAL.COIN_CONVERT_STAR_TOCLIENT, {success = true})
          return
        end
      else
        MiniLog("[ERROR]verifyStarCallback failed! worldmgr is nil!!")
      end
    else
      gFunc_ActionLog(content.player_uin, "coin_converter_star_failed", FormatPrint(2, content, "content"))
    end
    MiniLog("[ERROR]luaOnCoinConvertStar failed! ", ret and FormatPrint(2, ret, "ret") or "")
    SandboxLuaMsg.sendToClient(content.player_uin, _G.SANDBOX_LUAMSG_NAME.GLOBAL.COIN_CONVERT_STAR_TOCLIENT, {success = false})
  end
  
  if not (content and content.order_id) or not content.player_uin then
    verifyStarCallback(nil)
  end
  local url = g_http_root .. "miniw/mall?"
  local reqParams = {
    act = "verify_convert_star",
    token = content.order_id,
    role_id = content.player_uin
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  MiniLog("luaOnCoinConvertStar call url", url)
  ns_http.func.rpc(url, verifyStarCallback, nil, nil, true, true)
end

function LuaMsgHandler.luaOnStarPunishToHost(content)
  local player
  content.uin = tonumber(content.uin)
  MiniLog("luaOnStarPunishToHost content.uin=" .. content.uin)
  if content.uin then
    if WorldMgr and WorldMgr.getPlayerByUin then
      player = WorldMgr:getPlayerByUin(content.uin)
      MiniLog("luaOnStarPunishToHost1")
    elseif CurWorld then
      player = CurWorld:getActorMgr():findPlayerByUin(content.uin)
      MiniLog("luaOnStarPunishToHost2")
    end
  end
  if player then
    local attrib = player:getAttrib()
    attrib = tolua.cast(attrib, "PlayerAttrib")
    MiniLog("luaOnStarPunishToHost3")
    if attrib then
      local Remove_Need_Star_New = 1
      local StarDebuffTime = attrib:getStarDebuffTime()
      local tick2sec = 20
      local unitSec = LuaConstants:get().revive_in_place_consume_buff_clear_unit * tick2sec
      local starNum = math.floor(attrib:getExp() / EXP_STAR_RATIO)
      Remove_Need_Star_New = math.ceil(LuaConstants:get().revive_in_place_consume_buff_clear_consume * math.ceil(StarDebuffTime) / unitSec)
      local starNum = math.floor(attrib:getExp() / EXP_STAR_RATIO)
      if Remove_Need_Star_New <= starNum then
        attrib:addExp(-Remove_Need_Star_New * EXP_STAR_RATIO)
        attrib:setStarDebuffTime(0)
        attrib:setStarDebuffStage(0)
        MiniLog("luaOnStarPunishToHost addExp")
      end
      MiniLog("luaOnStarPunishToHost4")
    end
  end
end

function LuaMsgHandler.luaOnCoinConvertStarToClient(content)
  MiniLog("call luaOnCoinConvertStarToClient", FormatPrint(2, content, "ret"))
  AccountManager:onConvertStartRet(content.success)
end

function LuaMsgHandler.luaOnMultNorRoomInfoChangedToClient(content)
  print("call LuaMsgHandler.luaOnMultNorRoomInfoChangedToClient on client")
  if PlatformUtility:isPureServer() then
    return
  end
  if handleMultNorRoomInfoChangedNotify then
    handleMultNorRoomInfoChangedNotify(content)
  end
end

function LuaMsgHandler.luaOnMultCloudRoomInfoChangedToClient(content)
  print("call LuaMsgHandler.luaOnMultCloudRoomInfoChangedToClient on client")
  if PlatformUtility:isPureServer() then
    return
  end
  if handleMultCloudRoomInfoChangedNotify then
    handleMultCloudRoomInfoChangedNotify(content)
  end
end

function LuaMsgHandler.luaOnCloudKickOffPlayerToClient(content)
  print("call LuaMsgHandler.luaOnCloudKickOffPlayerToClient on client")
  if GetInst("CloudVipKickoffDataMgr") then
    GetInst("CloudVipKickoffDataMgr"):OnClientReceiveVoteRequest(content)
  end
end

function LuaMsgHandler.luaOnCloudOtherPlayerVoteKickOffPlayerToClient(content)
  if GetInst("CloudVipKickoffDataMgr") then
    GetInst("CloudVipKickoffDataMgr"):OnClientReceiveOtherVoteRequest(content)
  end
end

function LuaMsgHandler.luaOnCloudKickOffPlayerEndToClient(content)
  if GetInst("CloudVipKickoffDataMgr") then
    GetInst("CloudVipKickoffDataMgr"):OnClientReceiveVoteEnd(content)
  end
end

function LuaMsgHandler.luaOnMultCloudRoomInfoChangedToHost(content)
  print("call LuaMsgHandler.luaOnMultCloudRoomInfoChangedToHost on client")
  if PlatformUtility:isPureServer() and handleRentCloudRoomInfoChangedNotify then
    handleRentCloudRoomInfoChangedNotify(content)
  end
end

function LuaMsgHandler.luaOnMultCloudNotifyMemberTeamDescToHost(content)
  print("call LuaMsgHandler.luaOnMultCloudNotifyMemberTeamDescToHost on client")
  if PlatformUtility:isPureServer() and handleRentCloudMemberTeamDescNotify then
    handleRentCloudMemberTeamDescNotify(content)
  end
end

function LuaMsgHandler.luaOnMultCloudNotifyMemberTeamDescToClient(content)
  print("call LuaMsgHandler.luaOnMultCloudNotifyMemberTeamDescToClient on client")
  if not PlatformUtility:isPureServer() and handleClientCloudMemberTeamDescNotify then
    handleClientCloudMemberTeamDescNotify(content)
  end
end

function LuaMsgHandler.luaOnRegisterNpcTraderOpenUI(content)
  GetInst("NpcTradeStoreMgr"):OpenNpcTraderStore(content)
end

function LuaMsgHandler.luaOnRegisterNpcTradeBuyRespone(content)
  if GetInst("NpcTradeStoreMgr"):IsShown() then
    GetInst("NpcTradeStoreMgr"):npcTradeRespone(content)
  end
end

function LuaMsgHandler.luaOnRegisterToolboxHistory(content)
  AddItemHistoryToClient(content.itemID, content.objID)
end

function LuaMsgHandler.luaOnShowScreenUIToClient(content)
  ShowScreenEffect(content.type, content.isloop, content.incspeed)
end

function LuaMsgHandler.luaOnCloudTriggerDebugInfoToClient(content)
  print("call LuaMsgHandler.luaOnCloudTriggerDebugInfoToClient on client " .. content.key)
  if content.key == "trigger_config_info" then
    if ScriptSupportDebug then
      ScriptSupportDebug:clearTriggerConfig()
      ScriptSupportDebug:clearTriggerInfo()
      for _, groups in pairs(content.config_list) do
        local t = {}
        for _key, _val in pairs(groups) do
          if string.match(_key, "[0-9]+") then
            if type(_val) == "table" then
              local in_val = {}
              for __key, __val in pairs(_val) do
                if string.match(__key, "[0-9]+") then
                  in_val[tonumber(__key)] = __val
                else
                  in_val[__key] = __val
                end
              end
              t[tonumber(_key)] = in_val
            else
              t[tonumber(_key)] = _val
            end
          else
            t[_key] = _val
          end
        end
        ScriptSupportDebug:setTriggerConfig(groups.sstype, t)
      end
      for _, data in pairs(content.info_list) do
        ScriptSupportDebug:setTriggerInfo(data)
      end
    end
  elseif content.key == "trigger_info" then
    if ScriptSupportDebug then
      if content.first_page then
        ScriptSupportDebug:clearTriggerInfo()
      end
      for _, _info in pairs(content.data) do
        ScriptSupportDebug:setTriggerInfo(_info)
      end
    end
  elseif content.key == "trigger_config" then
    if ScriptSupportDebug then
      if content.first_page then
        ScriptSupportDebug:clearTriggerConfig()
      end
      for _, groups in pairs(content.data) do
        local t = {}
        for _key, _val in pairs(groups) do
          if string.match(_key, "[0-9]+") then
            if type(_val) == "table" then
              local in_val = {}
              for __key, __val in pairs(_val) do
                if string.match(__key, "[0-9]+") then
                  in_val[tonumber(__key)] = __val
                else
                  in_val[__key] = __val
                end
              end
              t[tonumber(_key)] = in_val
            else
              t[tonumber(_key)] = _val
            end
          else
            t[_key] = _val
          end
        end
        ScriptSupportDebug:setTriggerConfig(groups.sstype, t)
      end
    end
  elseif content.key == "trigger_log" then
    if ScriptSupportDebug then
      local tab = content.data or {}
      for _, tab in pairs(content.data or {}) do
        ScriptSupportDebug:addLog(tab.logidx or 0, tab or {})
      end
    end
  elseif content.key == "init_trigger_log" then
  elseif content.key == "init_script_log" then
    if scriptprintDataMgr then
      scriptprintDataMgr:ClearLog()
    end
  elseif content.key == "script_log" then
    if scriptprintDataMgr then
      scriptprintDataMgr:AddLogNodes(content.data)
    end
  elseif content.key == "open" then
    if ScriptSupportDebug then
      ScriptSupportDebug:setDebugOnOff(true)
      ScriptSupportDebug:setCloudClientDebug(true)
      ScriptSupportDebug:startLog()
    end
  elseif content.key == "block_info" then
    if ScriptSupportDebug then
      if content.first_page then
        ScriptSupportDebug:clearBlockInfo()
      end
      for _, _info in pairs(content.data) do
        local t = {}
        for _key, _val in pairs(_info) do
          if string.match(_key, "[0-9]+") then
            if type(_val) == "table" then
              local in_val = {}
              for __key, __val in pairs(_val) do
                if string.match(__key, "[0-9]+") then
                  in_val[tonumber(__key)] = __val
                else
                  in_val[__key] = __val
                end
              end
              t[tonumber(_key)] = in_val
            else
              t[tonumber(_key)] = _val
            end
          else
            t[_key] = _val
          end
        end
        ScriptSupportDebug:addBlockInfo(t)
      end
    end
  elseif content.key == "init_block_log" then
    ScriptSupportDebug:clearBlockLog()
  elseif content.key == "block_log" then
    if ScriptSupportDebug then
      local tab = content.data or {}
      for _, v in pairs(tab) do
        ScriptSupportDebug:addBlockLog(tab.logidx or 0, v)
      end
    end
  elseif content.key == "block_info" then
    if ScriptSupportDebug then
      if content.first_page then
        ScriptSupportDebug:clearBlockInfo()
      end
      for _, _info in pairs(content.data) do
        local t = {}
        for _key, _val in pairs(_info) do
          if string.match(_key, "[0-9]+") then
            if type(_val) == "table" then
              local in_val = {}
              for __key, __val in pairs(_val) do
                if string.match(__key, "[0-9]+") then
                  in_val[tonumber(__key)] = __val
                else
                  in_val[__key] = __val
                end
              end
              t[tonumber(_key)] = in_val
            else
              t[tonumber(_key)] = _val
            end
          else
            t[_key] = _val
          end
        end
        ScriptSupportDebug:addBlockInfo(t)
      end
    end
  elseif content.key == "init_block_log" then
    ScriptSupportDebug:clearBlockLog()
  elseif content.key == "block_log" and ScriptSupportDebug then
    local tab = content.data or {}
    for _, v in pairs(tab) do
      ScriptSupportDebug:addBlockLog(tab.logidx or 0, v)
    end
  end
end

function LuaMsgHandler.luaOnTriggerStandReportEventInfoToClient(content)
  if GameVmReport then
    _G.GameVmReport:Handle2Client(content)
  end
end

function LuaMsgHandler.luaOnCloudRequestStartTriggerDebugInfoToHost(content)
  print("call LuaMsgHandler.luaOnCloudRequestStartTriggerDebugInfoToHost on client")
  if content and content.uin then
    SyncServerLog:InitNewTracker(content.uin)
  end
end

function LuaMsgHandler.luaOnCloudRequestStartKickOffPlayerToHost(content)
  print("call LuaMsgHandler.luaOnCloudRequestStartKickOffPlayerToHost ", content)
  if GetInst("CloudVipKickoffDataMgr") then
    GetInst("CloudVipKickoffDataMgr"):OnReceiveStartVoteRequest(content)
  end
end

function LuaMsgHandler.luaOnCloudRequestVoteKickOffPlayerToHost(content)
  print("call LuaMsgHandler.luaOnCloudRequestVoteKickOffPlayerToHost ", content)
  if GetInst("CloudVipKickoffDataMgr") then
    GetInst("CloudVipKickoffDataMgr"):OnReceiveVoteRequest(content)
  end
end

function LuaMsgHandler.luaOnActorAttrSetChange(content)
  print("call LuaMsgHandler.luaOnActorAttrSetChange on client")
  if not (content and content.objid and content.attrtype) or not content.val then
    return
  end
  if not CurWorld then
    return
  end
  local actor = CurWorld:getActorMgr():findActorByWID(content.objid)
  if not actor then
    return
  end
  local att = actor:getAttrib()
  if not att then
    return
  end
  if content.attrtype == ATTRT_MAX_HP then
    att:setMaxHP(content.val)
  elseif content.attrtype == ATTRT_VACANT_ENERGY then
    ActorComponentCallModule(actor, "VacantComponent", "setCurVacantEnergy", content.val)
  end
end

function LuaMsgHandler.luaOnMobChangeSaddleToTrackingPlayers(content)
  print("call LuaMsgHandler.luaOnMobChangeSaddle on TrackingPlayers")
  if not (content and content.objid) or not content.SaddleID then
    return
  end
  if not CurWorld then
    return
  end
  local mob = CurWorld:getActorMgr():findMobByWID(content.objid)
  if not mob or not mob:getBody() then
    return
  end
  mob:getBody():showSaddle(content.SaddleID)
end

function LuaMsgHandler.luaOnMobChangeScorpionNecklace(content)
  if not content or not content.objid then
    return
  end
  if CurWorld then
    local mob = CurWorld:getActorMgr():findMobByWID(content.objid)
    if not mob or not mob:getBody() then
      return
    end
    mob:getBody():showNecklace(content.NecklaceID)
  end
end

function LuaMsgHandler.luaOnMobChangeScorpionHideStatus(content)
  if not content or not content.objid then
    return
  end
  if not CurWorld then
    return
  end
  local actor = CurWorld:getActorMgr():findMobByWID(content.objid)
  if not actor then
    return
  end
  local actorBody = actor:getBody()
  if not actorBody then
    return
  end
  if content.playAnim == 0 then
    if actorBody:getIsShow() then
      return
    end
    threadpool:work(function()
      local time = 0
      while actorBody.getModel and not actorBody:getModel() do
        time = time + 2
        if 10 <= time then
          return
        end
        threadpool:wait(2)
        if not CurWorld then
          return
        end
        actor = CurWorld:getActorMgr():findMobByWID(content.objid)
        if not actor then
          return
        end
        actorBody = actor:getBody()
        if not actorBody then
          return
        end
      end
      actorBody:playAnim(SEQ_SCORPION_DIRLLOUT)
      actorBody:show(true, true)
      threadpool:delay(0.3, function()
        actorBody:stopAnim(SEQ_SCORPION_DIRLLOUT)
      end)
    end)
  elseif content.playAnim == 1 then
    if not actorBody:getIsShow() then
      return
    end
    threadpool:work(function()
      local time = 0
      while actorBody.getModel and not actorBody:getModel() do
        time = time + 2
        if 10 <= time then
          return
        end
        threadpool:wait(2)
        if not CurWorld then
          return
        end
        actor = CurWorld:getActorMgr():findMobByWID(content.objid)
        if not actor then
          return
        end
        actorBody = actor:getBody()
        if not actorBody then
          return
        end
      end
      actorBody:playAnim(SEQ_SCORPION_HIDE)
      threadpool:delay(0.5, function()
        actorBody:stopAnim(SEQ_SCORPION_HIDE)
        actorBody:show(false)
        actorBody:setHPVisible(false)
      end)
    end)
  end
end

function LuaMsgHandler.luaOnHorsePlayEffectToHost(content)
  if not CurWorld then
    return
  end
  if not content or not content.objid then
    return
  end
  local actorHorse = CurWorld:getActorMgr():findActorHorsebByWID(content.objid)
  if actorHorse then
    if content.isplay and content.isplay == 1 then
      ActorComponentCallModule(actorHorse, "EffectComponent", "playBodyEffect", content.effect or "")
    else
      ActorComponentCallModule(actorHorse, "EffectComponent", "stopBodyEffect", content.effect or "")
    end
  end
end

function LuaMsgHandler.luaOnHorseSkillErrorCode(content)
  if not CurWorld then
    return
  end
  if content.strid then
  elseif content.countdown and tonumber(content.countdown) then
    ShowGameTips(content.countdown)
  end
end

function LuaMsgHandler.desertBuinessmanDealHandle(content)
  if content.special and content.uin > 0 and content.sucess ~= nil then
    if not CurWorld then
      return
    end
    local worldDesc = AccountManager:findWorldDesc(WorldMgr:getWorldId())
    local serMapInfo
    if not worldDesc then
      serMapInfo = GetMapInfoFromCache and GetMapInfoFromCache(WorldMgr:getWorldId()) or mapservice.mapInfoCache[WorldMgr:getWorldId()]
    end
    local trueId, worldtype, realOwner
    if worldDesc then
      if worldDesc.fromowid and worldDesc.fromowid ~= 0 then
        trueId = worldDesc.fromowid
      else
        trueId = worldDesc.worldid
      end
      worldtype = worldDesc.worldtype
      realOwner = worldDesc.realowneruin
    elseif serMapInfo then
      worldtype = serMapInfo.worldtype
      trueId = serMapInfo.owid
      realOwner = serMapInfo.author_uin
    else
      worldtype = WorldMgr:getGameMode()
      trueId = WorldMgr:getFromWorldID()
      realOwner = WorldMgr:getRealOwnerUin()
    end
    local playType = 0
    local since_create = AccountManager:get_time_since_create() or 0
    if since_create < 86400 then
      playType = 1
    end
    local multiPlayer = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      multiPlayer = "multi"
    end
    local isOwner = realOwner == AccountManager:getUin() and 1 or 0
    local stringType
    if worldtype == 0 then
      stringType = "_adventure"
    elseif worldtype == 2 then
      stringType = "_extreme-adventure"
    elseif worldtype == 6 then
      stringType = "_advanced-adventure"
    end
    if stringType then
      local standby1 = content.sucess and 1 or 0
      local standby2 = string.format("%s_%s_%d_%d", multiPlayer, stringType, isOwner, playType)
      standReportEvent(405, "ADVENTURE_NPC_3212", "-", "click", {
        cid = trueId,
        standby1 = standby1,
        standby2 = standby2
      })
    end
  end
  if not content.special and CurWorld and not CurWorld:isRemoteMode() then
    local objid = content.objId
    local itemid = content.itemId
    if itemid == nil or itemid < 0 then
      return
    end
    local mob = CurWorld:getActorMgr():findMobByWID(objid)
    mob = tolua.cast(mob, "ActorDesertBusInessMan")
    if mob then
      mob:setShouldPlayDealAnim(itemid)
    end
  end
end

function LuaMsgHandler.userTaskReport(content)
  if content and content.type and content.id1 and content.id2 and content.id3 then
    userTaskReportedGlobal(-1, content.type, content.id1, content.id2, content.id3)
  end
end

function LuaMsgHandler.luaOnRecvStudioParam(content)
  local params = content.params
  MiniLog("luaOnRecvStudioParam ", params)
end

function LuaMsgHandler.luaGetDriftBottleHandleHost(content)
  if not content.spawnType then
    return
  end
  if content.spawnType == 1 then
    if not content or not content.uin then
      return
    end
    local player
    if WorldMgr and WorldMgr.getPlayerByUin then
      player = WorldMgr:getPlayerByUin(content.uin)
    elseif CurWorld and CurWorld:getActorMgr() then
      player = CurWorld:getActorMgr():findPlayerByUin(content.uin)
    end
    if player then
      player:gainItemsUserdata(11806, 1, content.str, 1)
    end
  else
    if not (content and content.str and content.x and content.y) or not content.z then
      return
    end
    local grid = BackPackGrid:new_local()
    grid:setItem(11806, 1)
    grid:setUserdataStr(content.str)
    local wcoord = WCoord:new_local()
    wcoord.x = content.x
    wcoord.y = content.y
    wcoord.z = content.z
    CurWorld:getActorMgr():spawnItem(wcoord, grid)
  end
end

function LuaMsgHandler.luaOnRegisterTeleportToHost(content)
  print("luaOnRegisterTeleportToHost data=" .. (content and table.tostring(content) or "nil"))
  if not (content and content.player_uin and content.type and content.detail) or not content.detail.opera then
    print("luaOnRegisterTeleportToHost param err")
    return
  end
  if not TeleportRegisterManager then
    print("luaOnRegisterTeleportToHost mgr not exists")
    return
  end
  if content.detail.opera == 1 then
    if not content.detail.mapid then
      print("luaOnRegisterTeleportToHost mapid not set")
      return
    end
    if not TeleportRegisterManager.playerRegister then
      print("luaOnRegisterTeleportToHost playerRegister not support")
      return
    end
    TeleportRegisterManager:playerRegister(content.player_uin, content.detail.mapid, content.detail.scene or 0, content.detail.appid or 0)
  elseif content.detail.opera == 2 then
    if not TeleportRegisterManager.playerCancel then
      print("luaOnRegisterTeleportToHost playerCancel not support")
      return
    end
    TeleportRegisterManager:playerCancel(content.player_uin)
  else
    print("luaOnRegisterTeleportToHost unknown opera " .. content.detail.opera)
    return
  end
end

function LuaMsgHandler.luaOnRegisterNpcTraderBuy(content)
  local ret = GetInst("NpcTradeStoreMgr"):GoodsTrade(content)
  if ret ~= 0 then
  end
  local param = {
    code = ret,
    goodsData = GetInst("NpcTradeStoreMgr"):GetNpcTradeData(),
    reqParam = content
  }
  SandboxLuaMsg.sendToClient(content.objID, SANDBOX_LUAMSG_NAME.Survive.NPC_TRADE_BUY_RESPONE, param)
end

function LuaMsgHandler.luaReplaceGridWithUserdataStr(content)
  if not (content and content.playerid and content.itemid and content.itemnum and content.userdata) or not content.index then
    return
  end
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(content.playerid)
  elseif CurWorld and CurWorld:getActorMgr() then
    player = CurWorld:getActorMgr():findPlayerByUin(content.playerid)
  end
  if player then
    local toolId = player:getCurToolID()
    if not IsDyeableBlockLua(toolId) or not IsDyeableBlockLua(content.itemid) then
      gFunc_ActionLog(content.playerid, "cheat_replace_item", "luaReplaceGridWithUserdataStr toolid:" .. tostring(toolId) .. " target itemid:" .. tostring(content.itemid) .. " num:" .. tostring(content.itemnum))
      return
    end
    local bp = player:getBackPack()
    if bp then
      local data = GridCopyData()
      data.resid = content.itemid
      data.num = content.itemnum
      data.userdata_str = content.userdata
      bp:replaceItem_byGridCopyData(data, content.index)
    end
  end
end

function LuaMsgHandler.luaOnTriggerStandReportToHost(content)
  if GameVmReport and content.data then
    GameVmReport:Handle2Host(content.data)
  end
end

function LuaMsgHandler.luaOperaMatchingMapTeleportToClient(content)
end

function LuaMsgHandler.luaOnAvatarSummonToHost(content)
  if not CurWorld then
    return
  end
  if not content or not content.objid then
    return
  end
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(content.objid)
  elseif CurWorld and CurWorld:getActorMgr() then
    player = CurWorld:getActorMgr():findPlayerByUin(content.objid)
  end
  if player and content.summonid then
    player:avatarSummon(content.summonid)
  end
end

function LuaMsgHandler.luaMultiGameMemberOnResumeHandleHost(content)
  if not content or not content.player_uin then
    return
  end
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(content.player_uin)
  elseif CurWorld and CurWorld:getActorMgr() then
    player = CurWorld:getActorMgr():findPlayerByUin(content.player_uin)
  end
  if player and player.setAttribDirty then
    player:setAttribDirty(true)
  end
end

function LuaMsgHandler.luaOnBattleReportDataToClient(content)
  if content.data and type(content.data) == "string" then
    local tempdata = safe_string2table(content.data)
    GetInst("BattleReportDataSys"):SetReportData(tempdata)
  end
end

function LuaMsgHandler.luaOnGiftShowOnMapToHost(content)
  GetInst("GiftShowOnMapManager"):receivedGiftMsgAsHost(content)
end

function LuaMsgHandler.luaOnGiftShowOnMapFromHost(content)
  GetInst("GiftShowOnMapManager"):receivedGiftMsgAsClient(content)
end

function LuaMsgHandler.luaOnBPMathStartSingleGameNotifyToClient(content)
  MiniLog("call LuaMsgHandler.luaOnBPMathStartSingleGameNotifyToClient on client")
  GetInst("BPCompetitionInterface"):ReportEnterMapTaskEvt()
  GetInst("ActCenterTaskReport"):ReportBPRaceMapEvent(81)
end

function LuaMsgHandler.luaOnBPMathSingleResultNotifyToClient(content)
  MiniLog("call LuaMsgHandler.luaOnBPMathSingleResultNotifyToClient on client")
  if content.data and type(content.data) == "string" then
    MiniLog(content.data)
    local result_data = safe_string2table(content.data)
    GetInst("BPCompetitionInterface"):SetBPMathSingleResult(result_data)
    if result_data.result == 1 then
      GetInst("ActCenterTaskReport"):ReportBPRaceMapEvent(82)
    end
  end
end

function LuaMsgHandler.luaOnActionChangeOnMap(content)
  if GetInst("PlayerExpressionManager") then
    GetInst("PlayerExpressionManager"):ChangeCurActorMotionToHost(content)
  end
end

function LuaMsgHandler.luaOnActionChangeOnMapToClient(content)
  if GetInst("PlayerExpressionManager") then
    GetInst("PlayerExpressionManager"):ChangeCurActorMotion(content)
  end
end

function LuaMsgHandler.luaOnActionInvite(content)
  if GetInst("PlayerExpressionManager") then
    GetInst("PlayerExpressionManager"):NoticeActionInvite(content)
  end
end

function LuaMsgHandler.luaOnActionInviteHost(content)
  if GetInst("PlayerExpressionManager") then
    GetInst("PlayerExpressionManager"):NoticeOtherActionInvite(content)
  end
end

function LuaMsgHandler:SubscribeClientHandle()
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.MULTI_MAP_TELEPORT_TOCLIENT, LuaMsgHandler.luaOnMapTeleportClient)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.TELEPORT_SEND_INVITE_TOCLIENT, LuaMsgHandler.luaOnTeleportInvitedToClient)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.TELEPORT_INVITE_CONFIRM_TOCLIENT, LuaMsgHandler.luaOnTpInviteConfirmToClient)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.DEVELOPERSTORE_EXTRASTOREITEM_TOCLIENT, LuaMsgHandler.luaDeveloperstoreExtraStoreItemToClient)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.SHOP_EXTRASTOREITEM_TOCLIENT, LuaMsgHandler.ShopExtraStoreItemState_ToClient)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.MULTII_NOR_ROOM_INFO_CHANGED_TOCLIENT, LuaMsgHandler.luaOnMultNorRoomInfoChangedToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, LuaMsgHandler.luaOnCloudTriggerDebugInfoToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.CLOUD.REPORT_CHEAT_INFO_TOCLIENT, LuaMsgHandler.luaOnHostAskClientReportCheat)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.MULTII_CLOUD_ROOM_INFO_CHANGED_TOCLIENT, LuaMsgHandler.luaOnMultCloudRoomInfoChangedToClient)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.MULTII_CLOUD_ROOM_INFO_CHANGED_TOHOST, LuaMsgHandler.luaOnMultCloudRoomInfoChangedToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.ROOM.OTHER_VOTE_KICK_OFF_PLAYER_TOCLIENT, LuaMsgHandler.luaOnCloudOtherPlayerVoteKickOffPlayerToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.ROOM.VOTE_KICK_OFF_PLAYER_TOCLIENT, LuaMsgHandler.luaOnCloudKickOffPlayerToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.ROOM.VOTE_KICK_OFF_PLAYER_END_TOCLIENT, LuaMsgHandler.luaOnCloudKickOffPlayerEndToClient)
  SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.PLAYER_REPORT_TASK, LuaMsgHandler.userTaskReport)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.MOB_SCORPION_HIDE_CHANGE, LuaMsgHandler.luaOnMobChangeScorpionHideStatus)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.UGC.TRIGGER_STANDREPORTT_TOCLIENT, LuaMsgHandler.luaOnTriggerStandReportEventInfoToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.ACTOR_SET_ATTR_CHANCE, LuaMsgHandler.luaOnActorAttrSetChange)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.SYNC_STUDIO_PARAM_2_CLIENT, LuaMsgHandler.luaOnRecvStudioParam)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.COIN_CONVERT_STAR_TOCLIENT, LuaMsgHandler.luaOnCoinConvertStarToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.CLOUD.TELEPORT_REGISTER_TOCLIENT, LuaMsgHandler.luaOperaMatchingMapTeleportToClient)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.BATTLE_REPORT_DATA_TOCLIENT, LuaMsgHandler.luaOnBattleReportDataToClient)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.MULTII_CLOUD_NOTFIY_MEMBER_TEAM_DESC_TOHOST, LuaMsgHandler.luaOnMultCloudNotifyMemberTeamDescToHost)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.MULTII_CLOUD_NOTFIY_MEMBER_TEAM_DESC_TOCLIENT, LuaMsgHandler.luaOnMultCloudNotifyMemberTeamDescToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.Survive.NPC_TRADE_OPENUI, LuaMsgHandler.luaOnRegisterNpcTraderOpenUI)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.Survive.NPC_TRADE_BUY_RESPONE, LuaMsgHandler.luaOnRegisterNpcTradeBuyRespone)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.BPMATH_START_SINGLE_GAME_NOTIFY_TOCLIENT, LuaMsgHandler.luaOnBPMathStartSingleGameNotifyToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.BPMATH_SINGLE_BATTLE_RESULT_NOTIFY_TOCLIENT, LuaMsgHandler.luaOnBPMathSingleResultNotifyToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.Survive.BLOCK_TOOLBOX_HISTORY, LuaMsgHandler.luaOnRegisterToolboxHistory)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.Survive.SKILL_TIMELINE_SHOWUI_TOCLIENT, LuaMsgHandler.luaOnShowScreenUIToClient)
end

function LuaMsgHandler:SubscribeHostHandle()
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.MULTI_MAP_TELEPORT_TOHOST, LuaMsgHandler.luaMultiMapTeleportHost)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.TELEPORT_SEND_INVITE_TOHOST, LuaMsgHandler.luaOnTeleportInvitedToHost)
  SandboxLuaMsg:SubscibeMsgHandle(tbGlobalMsg.TELEPORT_INVITE_CONFIRM_TOHOST, LuaMsgHandler.luaOnTpInviteConfirmToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.SHOP_ADNPC_REWARD_TOHOST, LuaMsgHandler.luaShopAdNpcHost_RewardHandle)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.SHOP_EXTRASTOREITEM_TOHOST, LuaMsgHandler.luaShopExtraStoreItem_RewardHandle)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.DEVELOPERSTORE_EXTRASTOREITEM_TOHOST, LuaMsgHandler.luaDeveloperstoreExtraStoreItemToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.CLOUD.OPEN_TRIGGER_LOG_TOHOST, LuaMsgHandler.luaOnCloudRequestStartTriggerDebugInfoToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.COIN_CONVERT_STAR_TOHOST, LuaMsgHandler.luaOnCoinConvertStar)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.ROOM.VOTE_KICK_OFF_PLAYER_START_TOHOST, LuaMsgHandler.luaOnCloudRequestStartKickOffPlayerToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.ROOM.VOTE_KICK_OFF_PLAYER_TOHOST, LuaMsgHandler.luaOnCloudRequestVoteKickOffPlayerToHost)
  SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.DESERT_BUSSINESSMAN_DEAL, LuaMsgHandler.desertBuinessmanDealHandle)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.BUZZ.GIFT_SHOW_ON_MAP_TOHOST, LuaMsgHandler.luaOnGiftShowOnMapToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.BUZZ.GIFT_SHOW_ON_MAP_FROMHOST, LuaMsgHandler.luaOnGiftShowOnMapFromHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.BUZZ.HORSE_SKILL_PLAY_EFFECT_TOHOST, LuaMsgHandler.luaOnHorsePlayEffectToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.UGC.TRIGGER_STANDREPORTT_TOHOST, LuaMsgHandler.luaOnTriggerStandReportToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.Survive.DRIFTBOTTLE_GETHOST, LuaMsgHandler.luaGetDriftBottleHandleHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.REPLACE_GRID_WITH_USERDATASTR, LuaMsgHandler.luaReplaceGridWithUserdataStr)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.BUZZ.HORSE_SKILL_ERROR_CODE_TOCLIENT, LuaMsgHandler.luaOnHorseSkillErrorCode)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.BUZZ.AVATAR_SUMMON_TOHOST, LuaMsgHandler.luaOnAvatarSummonToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_GAME_MEMBER_ON_RESUME_TOHOST, LuaMsgHandler.luaMultiGameMemberOnResumeHandleHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.CLOUD.TELEPORT_REGISTER_TOHOST, LuaMsgHandler.luaOnRegisterTeleportToHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.BUZZ.ACTION_CHANGE_ON_MAP_TOHOST, LuaMsgHandler.luaOnActionChangeOnMap)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.BUZZ.ACTION_CHANGE_ON_MAP_FROMHOST, LuaMsgHandler.luaOnActionChangeOnMapToClient)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.BUZZ.ACTION_INVITE_TOHOST, LuaMsgHandler.luaOnActionInvite)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.BUZZ.ACTION_INVITE_FROMHOST, LuaMsgHandler.luaOnActionInviteHost)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.Survive.NPC_TRADE_BUY, LuaMsgHandler.luaOnRegisterNpcTraderBuy)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.SET_STAR_PINISH, LuaMsgHandler.luaOnStarPunishToHost)
end

function LuaMsgHandler:SubscribeTrackingPlayersHandle()
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.MOB_SADDLE_CHANGE_TOTRACKINGPLAYERS, LuaMsgHandler.luaOnMobChangeSaddleToTrackingPlayers)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.GLOBAL.MOB_SCORPION_NECKLACE_CHANGE, LuaMsgHandler.luaOnMobChangeScorpionNecklace)
end

function LuaMsgHandler:SubscribeDisplayboardHandle()
  print("LuaMsgHandler:SubscribeDisplayboardHandle~~~~~~~~~~~~~~~~~~~~~~~~~~~")
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.UGC.CONST_NET_EVENT_H2C_RSP_VIDEO_TIME, function(...)
    print("LuaMsgHandler:SubscribeDisplayboardHandle~~~~~~~~~~~~~~~~~~~~~~~~~~~111")
    GetInst("DisplayBoardNetManager"):Host2ClientVideoTime(...)
  end)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.UGC.CONST_NET_EVENT_C2H_REQ_VIDEO_TIME, function(...)
    GetInst("DisplayBoardNetManager"):Client2HostVideoTime(...)
  end)
end
