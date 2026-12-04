local visualState = true

function EditTransferCoreUI(id)
  if not CurWorld or not CurWorld:isGameMakerMode() then
    return
  end
  if CurWorld ~= nil and CurWorld:isGameMakerRunMode() then
    return
  end
  local def = TransferMgr:getTransferDef(id)
  if def then
    Log("CurrentEditTransferCore: " .. tostring(id))
    CurrentTransferDef = def
  else
    Log("Transfer Core not exist: " .. tostring(id))
    return
  end
  if GetInst("MiniUIManager"):IsShown("TransferMainAutoGen") then
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_transferEdit"
  })
  GetInst("MiniUIManager"):OpenUI("transferMain", "miniui/miniworld/ugc_transferEdit", "TransferMainAutoGen", {id = id})
end

function TransferRuleSetDetect(conditionDef)
  local t_item = {}
  local passState = false
  local forbidState = true
  local teamState = true
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = i + BACKPACK_START_INDEX - 1
    local grid_num = ClientBackpack:getGridNum(grid_index)
    local itemId = ClientBackpack:getGridItem(grid_index)
    local isnew = true
    for j = 1, #t_item do
      if t_item[j].id and t_item[j].id == itemId then
        t_item[j].num = t_item[j].num + grid_num
        isnew = false
        break
      end
    end
    if isnew and grid_num ~= 0 and itemId ~= 0 then
      table.insert(t_item, {id = itemId, num = grid_num})
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
    local grid_num = ClientBackpack:getGridNum(grid_index)
    local itemId = ClientBackpack:getGridItem(grid_index)
    local isnew = true
    for j = 1, #t_item do
      if t_item[j].id and t_item[j].id == itemId then
        t_item[j].num = t_item[j].num + grid_num
        isnew = false
        break
      end
    end
    if isnew and grid_num ~= 0 and itemId ~= 0 then
      table.insert(t_item, {id = itemId, num = grid_num})
    end
  end
  for i = 1, EQUIP_GRID_MAX do
    local grid_index = i + EQUIP_START_INDEX - 1
    local grid_num = ClientBackpack:getGridNum(grid_index)
    local itemId = ClientBackpack:getGridItem(grid_index)
    local isnew = true
    for j = 1, #t_item do
      if t_item[j].id and t_item[j].id == itemId then
        t_item[j].num = t_item[j].num + grid_num
        isnew = false
        break
      end
    end
    if isnew and grid_num ~= 0 and itemId ~= 0 then
      table.insert(t_item, {id = itemId, num = grid_num})
    end
  end
  Log("t_item....")
  local ticketOwn = 0
  local ticketNeed = conditionDef.PassItemNum
  if conditionDef.PassItemID ~= 0 then
    for i = 1, #t_item do
      if t_item[i].id == conditionDef.PassItemID then
        ticketOwn = t_item[i].num
        if conditionDef.PassItemNum == 0 or conditionDef.PassItemNum <= t_item[i].num then
          passState = true
        end
        break
      end
    end
  else
    passState = true
  end
  if conditionDef.ForbidItemID ~= 0 then
    for i = 1, #t_item do
      if t_item[i].id == conditionDef.ForbidItemID then
        forbidState = false
        break
      end
    end
  end
  if conditionDef.TeamColor ~= 0 then
    local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
    local myTeam = myBriefInfo.teamid
    local t_team = {
      1,
      2,
      4,
      8,
      16,
      32
    }
    if CurMainPlayer:getSpectatorMode() == 1 or CurMainPlayer:getSpectatorMode() == 2 then
      return true, true, true, ticketOwn, ticketNeed
    elseif myBriefInfo.teamid ~= 0 and LuaInterface:band(t_team[myTeam], conditionDef.TeamColor) ~= 0 then
      teamState = false
    end
  end
  return passState, forbidState, teamState, ticketOwn, ticketNeed
end

function TransferRuleTips(conditionDef)
  local istransfer = true
  if not CurWorld:isGodMode() then
    local passState, forbidState, teamState, ticketOwn, ticketNeed = TransferRuleSetDetect(conditionDef)
    local t_state = {
      passState,
      forbidState,
      teamState
    }
    if CurMainPlayer:getSpectatorMode() == 1 or CurMainPlayer:getSpectatorMode() == 2 then
      return true
    else
      if teamState == false then
        ShowGameTips(GetS(21489))
        istransfer = false
        return istransfer
      end
      if passState == false then
        local itemDef = ItemDefCsv:get(conditionDef.PassItemID)
        local name = itemDef.Name
        if ticketNeed == 0 then
          ShowGameTips(GetS(21488, name, ""))
        else
          ShowGameTips(GetS(21488, name, "(" .. ticketOwn .. "/" .. ticketNeed .. ")"))
        end
        istransfer = false
      end
      if forbidState == false then
        local itemDef = ItemDefCsv:get(conditionDef.ForbidItemID)
        local name = itemDef.Name
        ShowGameTips(GetS(21487, name))
        istransfer = false
      end
    end
  end
  return istransfer
end

function OpenTransferUI_C(id)
  if not CurWorld or not CurWorld:isGameMakerMode() and not CurWorld:isGameMakerRunMode() then
    return
  end
  if GetInst("MiniUIManager"):IsShown("TransferSelectAutoGen") then
    return
  end
  local CurrentTransferDef
  if TransferMgr:getTransferDef(id) then
    Log("CurrentEditTransferCore: " .. tostring(id))
    CurrentTransferDef = TransferMgr:getTransferDef(id)
    if CurrentTransferDef.TransferName == "" then
      TransferMgr:updateTransferCoreInfo(CurrentTransferDef.ID, GetS(21523) .. tostring(id), CurrentTransferDef.TransferTip, CurrentTransferDef.ShowName)
    end
    if LuaInterface:band(CurrentTransferDef.Status, 8) == 0 and CurWorld:isGameMakerRunMode() then
      ShowGameTips(GetS(21490, CurrentTransferDef.TransferName), nil, nil, nil, nil, true)
      return
    end
    if 0 >= CurrentTransferDef:getConditionSize() then
      ShowGameTips(GetS(21497))
      return
    end
    if CurrentTransferDef:getConditionSize() == 1 then
      local conditionDef = CurrentTransferDef:getConditionStruct(0)
      local targetDef = TransferMgr:getTransferDef(conditionDef.TransferID)
      if LuaInterface:band(targetDef.Status, 8) == 0 and CurWorld:isGameMakerRunMode() then
        ShowGameTips(GetS(21687, targetDef.TransferName))
        return
      end
      local isTransfer = TransferRuleTips(conditionDef)
      if not isTransfer then
        return
      else
        local success = TransferMgr:transferToTargetPos(CurrentTransferDef.ID, targetDef.ID)
        if not success then
          ShowGameTips(GetS(21494))
        else
          local text = targetDef.TransferTip
          if text == "" then
            text = GetS(21492, targetDef.TransferName)
          end
          ShowGameTips(text, nil, nil, nil, nil, true)
          if CurMainPlayer:getSpectatorMode() ~= 1 and CurMainPlayer:getSpectatorMode() ~= 2 and conditionDef.PassItemID ~= 0 and 0 < conditionDef.PassItemNum then
            local itemDef = ItemDefCsv:get(conditionDef.PassItemID)
            if itemDef then
              ShowGameTips(GetS(21591, itemDef.Name, "X" .. tostring(conditionDef.PassItemNum)))
            end
          end
        end
        return
      end
    end
  else
    Log("Transfer Core not exist: " .. tostring(id))
    return
  end
  local t_condition = {}
  local num = CurrentTransferDef:getConditionSize()
  for i = 1, num do
    local conditionDef = CurrentTransferDef:getConditionStruct(i - 1)
    if conditionDef then
      local EndDef = TransferMgr:getTransferDef(conditionDef.TransferID)
      if EndDef then
        table.insert(t_condition, conditionDef)
        if EndDef.TransferName == "" then
          TransferMgr:updateTransferCoreInfo(EndDef.ID, GetS(21523) .. tostring(EndDef.ID), EndDef.TransferTip, EndDef.ShowName)
        end
      end
    end
  end
  local t_choosedes = {}
  for i = 1, #t_condition do
    local EndDef = TransferMgr:getTransferDef(t_condition[i].TransferID)
    if EndDef then
      if GetVisualState() then
        table.insert(t_choosedes, {
          id = EndDef.ID,
          name = EndDef.TransferName,
          conditionDef = t_condition[i],
          def = EndDef
        })
      elseif EndDef and LuaInterface:band(EndDef.Status, 8) == 8 then
        table.insert(t_choosedes, {
          id = EndDef.ID,
          name = EndDef.TransferName,
          conditionDef = t_condition[i],
          def = EndDef
        })
      end
    end
  end
  if #t_choosedes == 0 then
    ShowGameTips(GetS(21497))
    return
  end
  GetInst("MiniUIManager"):OpenUI("transferSelect", "miniui/miniworld/ugc_transferEdit", "TransferSelectAutoGen", {
    name = "ReadyTransfer",
    transferData = t_choosedes,
    def = CurrentTransferDef
  })
end

function SetVisualState(state)
  visualState = state
end

function GetVisualState()
  return visualState
end
