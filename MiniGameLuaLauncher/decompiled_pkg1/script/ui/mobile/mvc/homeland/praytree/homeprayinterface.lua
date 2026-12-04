function ReqPrayInfo()
  threadpool:work(function()
    threadpool:wait(2)
    
    GetInst("HomeLandService"):ReqPrayInfo()
  end)
end

function UpdateTreeData(tree, isInit)
  if tree then
    print("UpdateTreeData", tree)
    InitPrayInfo()
    TreeInfo = tree
    local stage = HomelandCallModuleScript("HomelandPrayModule", "GetPrayStage")
    if stage < tree.stage or isInit then
      if not isInit then
        HomelandCallModuleScript("HomelandPrayModule", "SyncPrayStageToClient", tree.stage)
      end
      if tree.stage == 0 or tree.stage == 1 or tree.stage == 2 then
        UpdateStageTime()
      elseif tree.stage == 3 then
      elseif tree.stage == 4 then
        UpdateStageTime()
      elseif tree.stage == 5 then
      end
    else
      threadpool:delay(1, function()
        SendUpdateStage()
      end)
    end
  end
end

function CleanPrayInfo()
  InitPrayInfo()
  HomelandCallModuleScript("HomelandPrayModule", "CleanPrayData")
end

function SendTreeDataToClinet(stage, id, owner)
  CleanPrayInfo()
  HomelandCallModuleScript("HomelandPrayModule", "SyncPrayTreeInfoToClient", stage, id, owner)
end

function NotifyReqPray(treeId, opuin)
  GetInst("HomeLandService"):ReqPrayOp(treeId, opuin)
end

function NotifyOpenPray(treeId)
  GetInst("HomeLandService"):ReqPrayTreeOpen(TreeInfo.tree_server_id)
end

function NotifyRipeTime(uin)
  local time = TreeInfo.start_time + TreeInfo.RiseTime + TreeInfo.GrowthTime - getServerNow() - 1
  if 0 < time then
    HomelandCallModuleScript("HomelandPrayModule", "SyncPrayTreeTimeToClient", uin, time)
  end
end

function NotifyFinishTime(uin)
  local time = 0
  time = TreeInfo.PrayTime
  if 0 < time then
    HomelandCallModuleScript("HomelandPrayModule", "SyncPrayTreeTimeToClient", uin, time)
  end
end

function ShowPrayTimeTip(stage, time)
  if stage < 2 then
    ShowGameTips(GetS(41300, time), 3)
  elseif stage == 2 then
    ShowGameTips(GetS(41301, time), 3)
  end
end

function OnPrayMsg(msg)
  print("OnPrayMsgOnPrayMsgOnPrayMsg==", msg)
  if not msg or not msg.extend_data then
    return
  end
  local ok, json = pcall(JSON.decode, JSON, msg.extend_data)
  if ok and json and json.ret == 0 then
    local data = json.data
    GetInst("HomeLandService"):ProcessNetworkRespData(json)
    local t_GetItems = {}
    for k, v in pairs(data.building_bag_items) do
      local def = DefMgr:getHomeItemDef(v.id)
      table.insert(t_GetItems, {
        id = v.id,
        num = v.num
      })
    end
    for k, v in pairs(data.playing_bag_items) do
      local def = DefMgr:getHomeItemDef(v.item_id)
      table.insert(t_GetItems, {
        id = v.item_id,
        num = v.goods_num
      })
    end
    local itemDef
    if 0 < #t_GetItems then
      itemDef = ItemDefCsv:get(t_GetItems[1].id)
      SetGameRewardFrameInfo(GetS(3403), t_GetItems, "")
    end
  end
end

PrayTreeTimerId = 0
TreeInfo = {}

function SendUpdateStage()
  if TreeInfo.stage == 4 then
    if TreeInfo.tree_server_id then
      GetInst("HomeLandService"):ReqPrayTreeClose(TreeInfo.tree_server_id)
    end
  elseif TreeInfo.tree_server_id then
    GetInst("HomeLandService"):ReqPrayUpdate(TreeInfo.tree_server_id)
  end
end

function UpdateStageTime()
  if not TreeInfo then
    threadpool:kick(PrayTreeTimerId)
    ShowGameTips("UpdateStageTime error" .. TreeInfo.stage, 3)
  end
  local interval_time = getServerNow() - TreeInfo.sow_time
  local time = 0
  if TreeInfo.stage == 0 then
    time = TreeInfo.RiseTime - interval_time - 3
  elseif TreeInfo.stage == 1 then
    time = TreeInfo.GrowthTime - interval_time - 3
  elseif TreeInfo.stage == 2 then
    time = TreeInfo.MatureTime - interval_time - 3
  elseif TreeInfo.stage == 4 then
    time = TreeInfo.PrayTime - interval_time + 5
  end
  if 0 < time then
    PrayTreeTimerId = threadpool:timer(time, 1, function()
      time = time - 1
      if time == 0 then
        SendUpdateStage()
      end
    end, nil)
  else
    SendUpdateStage()
    threadpool:kick(PrayTreeTimerId)
  end
end

function InitPrayInfo()
  TreeInfo = {}
  if PrayTreeTimerId > 0 then
    threadpool:kick(PrayTreeTimerId)
  end
  PrayTreeTimerId = 0
end
