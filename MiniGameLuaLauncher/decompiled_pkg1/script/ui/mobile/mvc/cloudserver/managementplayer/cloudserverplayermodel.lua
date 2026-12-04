local CloudServerPlayerModel = Class("CloudServerPlayerModel", ClassList.UIBaseModel)

function CloudServerPlayerModel:Create(param)
  return ClassList.CloudServerPlayerModel.new(param)
end

function CloudServerPlayerModel:Init()
  self.data.curPlayerTab = 1
  self.data.playerPageData = {
    [1] = {
      selectIndex = 1,
      playerList = {}
    },
    [2] = {
      selectIndex = 1,
      playerList = {}
    },
    [3] = {
      selectIndex = 1,
      playerList = {}
    },
    [4] = {
      selectIndex = 1,
      superManagementList = {},
      managementList = {}
    },
    [5] = {
      selectIndex = 1,
      playerList = {}
    }
  }
  self.data.playerInfoData = {}
  self.data.currRoomId = 1
  self.data.playerUinData = {}
end

function CloudServerPlayerModel:ResetAllData()
  self.data.playerPageData = {
    [1] = {
      selectIndex = 1,
      playerList = {}
    },
    [2] = {
      selectIndex = 1,
      playerList = {}
    },
    [3] = {
      selectIndex = 1,
      playerList = {}
    },
    [4] = {
      selectIndex = 1,
      superManagementList = {},
      managementList = {}
    },
    [5] = {
      selectIndex = 1,
      playerList = {}
    }
  }
end

function CloudServerPlayerModel:SetCurrRoomId(id)
  self.data.currRoomId = id
end

function CloudServerPlayerModel:GetCurrRoomId()
  return self.data.currRoomId
end

function CloudServerPlayerModel:GetPlayerDetailInfoByUin(uin)
  print("CloudServerPlayerModel:GetPlayerDetailInfoByUin1", uin)
  if uin == nil or uin == "" then
    return
  end
  uin = tonumber(uin)
  local retData = deep_copy_table(self.data.playerInfoData[uin])
  return retData
end

function CloudServerPlayerModel:SetPlayerDetailInfo(uin, data)
  print("CloudServerPlayerModel:SetPlayerDetailInfo1", uin, data)
  if data == nil then
    return
  end
  if data == nil then
    table.remove(self.data.playerInfoData, uin)
    return
  end
  local cellInfo = {}
  cellInfo.name = data.NickName
  cellInfo.uin = uin
  cellInfo.online = false
  cellInfo.model = data.Model
  cellInfo.skinId = data.SkinID
  cellInfo.headId = data.head_id
  self.data.playerInfoData[uin] = cellInfo
end

function CloudServerPlayerModel:SetSearchPlayerInfo(data)
  if data == nil or #data <= 0 then
    return
  end
  local playerList = self.data.playerPageData[self.define.playerTabType.SearchTab].playerList
  for i = 1, #data do
    playerList[i] = {}
    playerList[i].name = data[i].name
    playerList[i].uin = data[i].uin
    playerList[i].icon = data[i].icon
    playerList[i].type = data[i].type
  end
end

function CloudServerPlayerModel:SetPlayerListInfo(playerType, dataList)
  print("CloudServerPlayerModel:SetPlayerListInfo", playerType, dataList)
  if playerType == nil or dataList == nil then
    return
  end
  local playerList = {}
  for k, v in ipairs(dataList) do
    local cellInfo = {}
    if self.define.playerType.Normal == playerType then
      cellInfo.uin = v.uin
      cellInfo.recentLoginTime = v.t1
    else
      cellInfo.uin = v
    end
    cellInfo.type = playerType
    table.insert(playerList, cellInfo)
  end
  self:SetPlayerListByPlayerType(playerType, playerList)
end

function CloudServerPlayerModel:GetPlayerListByPlayerType(playerType)
  local playerList
  if playerType == self.define.playerType.Normal then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.PlayerTab)
    playerList = dataList.playerList
  elseif playerType == self.define.playerType.Black then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.BlackListTab)
    playerList = dataList.playerList
  elseif playerType == self.define.playerType.White then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.WhiteListTab)
    playerList = dataList.playerList
  elseif playerType == self.define.playerType.SuperManagement then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.PermissionTab)
    playerList = dataList.superManagementList
  elseif playerType == self.define.playerType.Management then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.PermissionTab)
    playerList = dataList.managementList
  end
  return playerList
end

function CloudServerPlayerModel:SetPlayerListByPlayerType(playerType, data)
  print("CloudServerPlayerModel:SetPlayerListByPlayerType1", playerType, data)
  if playerType == nil or data == nil then
    return
  end
  if playerType == self.define.playerType.Normal then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.PlayerTab)
    local data2 = {}
    for _, v in ipairs(data) do
      if v.uin and tonumber(v.uin) ~= AccountManager:getUin() then
        table.insert(data2, v)
      end
    end
    dataList.playerList = data2
  elseif playerType == self.define.playerType.Black then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.BlackListTab)
    dataList.playerList = data
  elseif playerType == self.define.playerType.White then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.WhiteListTab)
    dataList.playerList = data
  elseif playerType == self.define.playerType.SuperManagement then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.PermissionTab)
    dataList.superManagementList = data
  elseif playerType == self.define.playerType.Management then
    local dataList = self:GetPlayerSubPageData(self.define.playerTabType.PermissionTab)
    dataList.managementList = data
  end
  print("CloudServerPlayerModel:SetPlayerListByPlayerType3", self.data.playerPageData[playerType])
end

function CloudServerPlayerModel:GetCurPlayerTabIndex()
  return self.data.curPlayerTab
end

function CloudServerPlayerModel:SetPlayerPageSubTabIndex(subIndex)
  self.data.curPlayerTab = subIndex
end

function CloudServerPlayerModel:SetPlayerPagePlayerInfoSelected(playerInfoIndex, Index)
  local t_playerInfoIndex = playerInfoIndex
  local t_Index = Index
  if t_Index == nil then
    t_Index = self:GetCurPlayerTabIndex()
  end
  local playerData = self.data.playerPageData
  if playerData[t_Index].selectIndex then
    playerData[t_Index].selectIndex = t_playerInfoIndex
  end
end

function CloudServerPlayerModel:GetPlayerSubPageData(Index)
  local t_subIndex = Index
  if t_subIndex == nil then
    t_subIndex = self:GetCurPlayerTabIndex()
  end
  if self.data.playerPageData[t_subIndex] == nil then
    print("\230\149\176\230\141\174\232\142\183\229\143\150\229\164\177\232\180\165")
  end
  local playerList = self.data.playerPageData[t_subIndex]
  local tempList_final = {}
  if t_subIndex == self.define.playerTabType.PermissionTab then
    local tempList = playerList.superManagementList
    if 0 < #tempList then
      for k, v in pairs(tempList) do
        local playerInfo = self:GetPlayerDetailInfoByUin(v.uin)
        if playerInfo ~= nil then
          v.name = playerInfo.name
          v.online = playerInfo.online
          v.headId = playerInfo.headId
          v.model = playerInfo.model
          v.skinId = playerInfo.skinId
        else
          v.name = "???"
          v.online = false
          v.icon = "???"
        end
        table.insert(tempList_final, v)
      end
      playerList.superManagementList = tempList_final
    end
    tempList = {}
    tempList_final = {}
    tempList = playerList.managementList
    if 0 < #tempList then
      for k, v in pairs(tempList) do
        local playerInfo = self:GetPlayerDetailInfoByUin(v.uin)
        if playerInfo ~= nil then
          v.name = playerInfo.name
          v.online = playerInfo.online
          v.headId = playerInfo.headId
          v.model = playerInfo.model
          v.skinId = playerInfo.skinId
        else
          v.name = "???"
          v.online = false
          v.icon = "???"
        end
        table.insert(tempList_final, v)
      end
      playerList.managementList = tempList_final
    end
  else
    local tempList = playerList.playerList
    if 0 < #tempList then
      for k, v in pairs(tempList) do
        local playerInfo = self:GetPlayerDetailInfoByUin(v.uin)
        if playerInfo ~= nil then
          v.name = playerInfo.name
          v.online = playerInfo.online
          v.headId = playerInfo.headId
          v.model = playerInfo.model
          v.skinId = playerInfo.skinId
        else
          v.name = "???"
          v.online = false
          v.icon = "???"
        end
        table.insert(tempList_final, v)
      end
      playerList.playerList = tempList_final
    end
  end
  self:PlayerPageDataSerialize(t_subIndex)
  return self.data.playerPageData[t_subIndex]
end

function CloudServerPlayerModel:PlayerPageDataSerialize(index)
  local data = self.data.playerPageData[index].playerList
  if data and 1 < #data then
    for i = 1, #data do
      for j = 1, #data - 1 do
        if data[j].recentLoginTime and data[j + 1].recentLoginTime and data[j].recentLoginTime < data[j + 1].recentLoginTime then
          local temp = data[j]
          data[j] = data[j + 1]
          data[j + 1] = temp
        end
      end
    end
  end
end

function CloudServerPlayerModel:GetPlayerPageSubPageCurSelectedIndex(Index)
  local t_Index = Index
  if t_Index == nil then
    t_Index = self:GetCurPlayerTabIndex()
  end
  local playerPageData = self.data.playerPageData[t_Index]
  if playerPageData == nil then
    return
  end
  local curSelectIndex = playerPageData.selectIndex
  return curSelectIndex
end

function CloudServerPlayerModel:ClearData(tab_type, player_type)
  local t_index = tab_type
  if t_index == nil then
    t_index = self.data.curPlayerTab
  end
  self.data.playerPageData[t_index].selectIndex = -1
  if self.data.curPlayerTab == self.define.playerTabType.PermissionTab then
    if player_type == nil then
      self.data.playerPageData[t_index].superManagementList = {}
      self.data.playerPageData[t_index].managementList = {}
    elseif player_type == self.define.playerType.SuperManagement then
      self.data.playerPageData[t_index].superManagementList = {}
    elseif player_type == self.define.playerType.Management then
      self.data.playerPageData[t_index].managementList = {}
    end
  else
    self.data.playerPageData[t_index].playerList = {}
  end
end

function CloudServerPlayerModel:SetPlayerToBlackOrWhiteList(formType, toType, isCopy)
  if formType == nil or toType == nil or formType == toType then
    return
  end
  if toType == self.define.playerTabType.PermissionTab then
    return
  end
  local formData = self.data.playerPageData[formType].playerList[self.data.playerPageData[formType].selectIndex]
  if formData == nil then
    return
  end
  local data = self.data.playerPageData[toType].playerList
  if formType == self.define.playerTabType.PlayerTab then
    local otherType = self.define.playerTabType.BlackListTab
    if toType == self.define.playerTabType.BlackListTab then
      otherType = self.define.playerTabType.WhiteListTab
    elseif toType == self.define.playerTabType.WhiteListTab then
      otherType = self.define.playerTabType.BlackListTab
    end
    local temp = self.data.playerPageData[otherType].playerList
    for i = 1, #temp do
      if temp[i].uin == formData.uin then
        table.remove(temp, i)
        break
      end
    end
  end
  table.insert(data, formData)
  if isCopy == false then
    self:ClearPlayerByIndex(formType, self.data.playerPageData[formType].selectIndex)
  end
end

function CloudServerPlayerModel:SetSearchPlayerToOther(data)
  if data == nil or data.id == nil then
    return
  end
  local userData = self.data.playerPageData[self.define.playerTabType.SearchTab].playerList
  if userData == nil or userData[1] == nil then
    return
  end
  local uin = userData[1].uin
  self:ClearDataByUin(uin)
  local id = data.id
  self:SetPlayerData(userData[1], id)
  userData = {}
  self:SetPlayerPageSubTabIndex(self.define.playerTabType.PlayerTab)
end

function CloudServerPlayerModel:ClearDataByUin(uin)
  for k1, v1 in pairs(self.define.playerTabType) do
    local i = v1
    if i ~= self.define.playerTabType.SearchTab and i ~= self.define.playerTabType.PlayerTab then
      if i == self.define.playerTabType.PermissionTab then
        for k, v in pairs(self.data.playerPageData[i].superManagementList) do
          if v.uin == uin then
            table.remove(self.data.playerPageData[i].superManagementList, k)
            break
          end
        end
        for k, v in pairs(self.data.playerPageData[i].managementList) do
          if v.uin == uin then
            table.remove(self.data.playerPageData[i].managementList, k)
            break
          end
        end
      else
        for k, v in pairs(self.data.playerPageData[i].playerList) do
          if v.uin == uin then
            table.remove(self.data.playerPageData[i].playerList, k)
            break
          end
        end
      end
    end
  end
end

function CloudServerPlayerModel:SetPlayerData(data, type)
  print("CloudServerPlayerModel:SetPlayerData")
  local playerList
  if type == self.define.playerType.SuperManagement then
    playerList = self.data.playerPageData[self.define.playerTabType.PermissionTab].superManagementList
  elseif type == self.define.playerType.Management then
    playerList = self.data.playerPageData[self.define.playerTabType.PermissionTab].managementList
  elseif type == self.define.playerType.Black then
    playerList = self.data.playerPageData[self.define.playerTabType.BlackListTab].playerList
  elseif type == self.define.playerType.White then
    playerList = self.data.playerPageData[self.define.playerTabType.WhiteListTab].playerList
  end
  if playerList == nil then
    print("\230\144\156\231\180\162\231\142\169\229\174\182\230\149\176\230\141\174\232\189\172\231\167\187\229\164\177\232\180\165")
    return
  end
  local t1 = {
    uin = data.uin,
    type = type
  }
  local t2 = {
    uin = data.uin,
    type = type,
    name = data.name,
    icon = data.icon
  }
  table.insert(playerList, t1)
  self.data.playerInfoData[t2.uin] = t2
end

function CloudServerPlayerModel:SetPlayerToManagement(formPlayerType, toPlayerType, isCopy)
  if formPlayerType == nil or toPlayerType == nil then
    return
  end
  if formPlayerType == toPlayerType then
    return
  end
  local formData, toDataList, otherType, otherData
  if formPlayerType == self.define.playerType.Normal then
    local playerTab = self.define.playerTabType.PlayerTab
    local formDataIndex = self.data.playerPageData[playerTab].selectIndex
    formData = self.data.playerPageData[playerTab].playerList[formDataIndex]
  elseif formPlayerType == self.define.playerType.SuperManagement or formPlayerType == self.define.playerType.Management then
    formData = self:GetPermissionPagePlayerInfoByIndex()
  else
    return
  end
  if toPlayerType == self.define.playerType.SuperManagement then
    otherType = self.define.playerType.Management
    otherData = self.data.playerPageData[self.define.playerTabType.PermissionTab].managementList
    toDataList = self.data.playerPageData[self.define.playerTabType.PermissionTab].superManagementList
  elseif toPlayerType == self.define.playerType.Management then
    otherType = self.define.playerType.SuperManagement
    otherData = self.data.playerPageData[self.define.playerTabType.PermissionTab].superManagementList
    toDataList = self.data.playerPageData[self.define.playerTabType.PermissionTab].managementList
  end
  if formPlayerType == self.define.playerType.Normal and otherData and otherType then
    for i = 1, #otherData do
      if tonumber(otherData[i].uin) == tonumber(formData.uin) then
        table.remove(otherData, i)
        break
      end
    end
  end
  if isCopy == false then
    self:ClearPlayerByIndex(self.define.playerTabType.PermissionTab)
  end
  table.insert(toDataList, formData)
end

function CloudServerPlayerModel:ClearPlayerByIndex(tabIndex, playerIndex)
  local t_tabIndex = tabIndex
  local t_playerIndex = playerIndex
  if t_tabIndex == nil then
    t_tabIndex = self.data.curPlayerTab
  end
  if t_playerIndex == nil then
    t_playerIndex = self.data.playerPageData[t_tabIndex].selectIndex
  end
  if t_tabIndex <= 0 or t_playerIndex <= 0 then
    return
  end
  if t_tabIndex == self.define.playerTabType.PermissionTab then
    self:ClearPermissionPlayerByIndex(t_playerIndex)
  else
    local data = self.data.playerPageData[t_tabIndex].playerList
    table.remove(data, t_playerIndex)
  end
end

function CloudServerPlayerModel:ClearPermissionPlayerByIndex(index)
  if index == nil or index <= 0 then
    return
  end
  local superManagement = self.data.playerPageData[self.define.playerTabType.PermissionTab].superManagementList
  local management = self.data.playerPageData[self.define.playerTabType.PermissionTab].managementList
  if superManagement == nil or management == nil then
    print("\229\136\160\233\153\164\230\157\131\233\153\144\231\149\140\233\157\162\230\149\176\230\141\174\229\164\177\232\180\165")
  end
  local superNum = #superManagement
  if index <= superNum then
    table.remove(superManagement, index)
  else
    table.remove(management, index - superNum)
  end
end

function CloudServerPlayerModel:ClearPermissionPlayerByIndexUin(uin)
  if uin == nil then
    return
  end
  local superManagement = self.data.playerPageData[self.define.playerTabType.PermissionTab].superManagementList
  local management = self.data.playerPageData[self.define.playerTabType.PermissionTab].managementList
  if superManagement == nil or management == nil then
    print("\229\136\160\233\153\164\230\157\131\233\153\144\231\149\140\233\157\162\230\149\176\230\141\174\229\164\177\232\180\165")
  end
  print("CloudServerPlayerModel:ClearPermissionPlayerByIndexUin1", superManagement, management, uin)
  for i = 1, #superManagement do
    if superManagement[i].uin == uin then
      table.remove(superManagement, i)
    end
  end
  for i = 1, #management do
    if management[i].uin == uin then
      table.remove(management, i)
    end
  end
end

function CloudServerPlayerModel:GetPermissionPagePlayerInfoByIndex(index)
  local t_index = index
  if t_index == nil then
    t_index = self.data.playerPageData[self.define.playerTabType.PermissionTab].selectIndex
  end
  local superManagement = self.data.playerPageData[self.define.playerTabType.PermissionTab].superManagementList
  local management = self.data.playerPageData[self.define.playerTabType.PermissionTab].managementList
  if superManagement == nil or management == nil then
    print("\229\136\160\233\153\164\230\157\131\233\153\144\231\149\140\233\157\162\230\149\176\230\141\174\229\164\177\232\180\165")
  end
  local superNum = #superManagement
  if t_index <= superNum then
    return superManagement[t_index]
  else
    return management[t_index - superNum]
  end
end

function CloudServerPlayerModel:JudgePlayerState(uin, playerType)
  if uin == nil or playerType == nil then
    return false
  end
  if AccountManager:getUin() == uin then
    return true
  end
  local playerList
  if playerType == self.define.playerType.Normal then
    playerList = self.data.playerPageData[self.define.playerTabType.PlayerTab].playerList
  elseif playerType == self.define.playerType.Black then
    playerList = self.data.playerPageData[self.define.playerTabType.BlackListTab].playerList
  elseif playerType == self.define.playerType.White then
    playerList = self.data.playerPageData[self.define.playerTabType.WhiteListTab].playerList
  elseif playerType == self.define.playerType.SuperManagement then
    playerList = self.data.playerPageData[self.define.playerTabType.PermissionTab].superManagementList
  elseif playerType == self.define.playerType.Management then
    playerList = self.data.playerPageData[self.define.playerTabType.PermissionTab].managementList
  end
  if playerList then
    for k, v in pairs(playerList) do
      if tonumber(v.uin) == tonumber(uin) then
        return true
      end
    end
  end
  return false
end

function CloudServerPlayerModel:GetPlayerInfoByData(index)
  if index == nil then
    return
  end
  local playerTab = self.data.curPlayerTab
  if playerTab == self.define.playerTabType.PermissionTab then
    local data = self.data.playerPageData[playerTab].superManagementList
    if index <= #data then
      return self.data.playerPageData[playerTab].superManagementList[index]
    else
      return self.data.playerPageData[playerTab].managementList[index - #data]
    end
  else
    return self.data.playerPageData[playerTab].playerList[index]
  end
  return nil
end

function CloudServerPlayerModel:GetAllUins()
  local uins = {}
  print("CloudServerPlayerModel:GetAllUins1", self.data.playerPageData[4])
  for k, v in pairs(self.define.playerTabType) do
    if v == self.define.playerTabType.PermissionTab then
      local temp = self.data.playerPageData[v].superManagementList
      for k1, v1 in pairs(temp) do
        table.insert(uins, v1.uin)
      end
      local temp = self.data.playerPageData[v].managementList
      for k1, v1 in pairs(temp) do
        table.insert(uins, v1.uin)
      end
    elseif v ~= self.define.playerTabType.SearchTab then
      local temp = self.data.playerPageData[v].playerList
      for k1, v1 in pairs(temp) do
        table.insert(uins, v1.uin)
      end
    end
  end
  print("CloudServerPlayerModel:GetAllUins2", uins)
  return uins
end

function CloudServerPlayerModel:CheckIsManagement(uin)
  if not uin then
    return 0
  end
  local dataList = self:GetPlayerSubPageData(self.define.playerTabType.PermissionTab)
  print("CloudServerPlayerModel:CheckIsManagement", dataList)
  local playerList = dataList.superManagementList
  for i = 1, #playerList do
    if playerList[i].uin and tostring(playerList[i].uin) == tostring(uin) then
      return 1
    end
  end
  playerList = dataList.managementList
  for i = 1, #playerList do
    if playerList[i].uin and tostring(playerList[i].uin) == tostring(uin) then
      return 2
    end
  end
  return 0
end
