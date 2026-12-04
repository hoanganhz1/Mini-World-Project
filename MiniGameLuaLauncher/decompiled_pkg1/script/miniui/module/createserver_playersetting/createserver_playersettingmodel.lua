local CreateServer_PlayerSettingModel = Class("CreateServer_PlayerSettingModel", ClassList.UIBaseModel)

function CreateServer_PlayerSettingModel:Create(param)
  return ClassList.CreateServer_PlayerSettingModel.new(param)
end

function CreateServer_PlayerSettingModel:Init(param)
  self.super:Init(param)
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
  self.data.tempPlayerInfo = nil
end

function CreateServer_PlayerSettingModel:SetPlayerListInfo(playerType, dataList)
  MiniLog("CloudServerPlayerModel:SetPlayerListInfo", playerType, table_tostring(dataList))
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

function CreateServer_PlayerSettingModel:SetPlayerListByPlayerType(playerType, data)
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
end

function CreateServer_PlayerSettingModel:GetPlayerSubPageData(Index)
  local t_subIndex = Index
  if t_subIndex == nil then
    t_subIndex = self:GetCurPlayerTabIndex()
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
          v.headId = playerInfo.headId
          v.model = playerInfo.model
          v.skinId = playerInfo.skinId
          v.HasAvatar = playerInfo.HasAvatar or 0
        else
          v.name = "???"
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
          v.headId = playerInfo.headId
          v.model = playerInfo.model
          v.skinId = playerInfo.skinId
          v.HasAvatar = playerInfo.HasAvatar or 0
        else
          v.name = "???"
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
          v.headId = playerInfo.headId
          v.model = playerInfo.model
          v.skinId = playerInfo.skinId
          v.HasAvatar = playerInfo.HasAvatar or 0
        else
          v.name = "???"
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

function CreateServer_PlayerSettingModel:PlayerPageDataSerialize(index)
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

function CreateServer_PlayerSettingModel:GetPlayerDetailInfoByUin(uin)
  if uin == nil or uin == "" then
    return
  end
  uin = tonumber(uin)
  local retData = deep_copy_table(self.data.playerInfoData[uin])
  return retData
end

function CreateServer_PlayerSettingModel:SetPlayerDetailInfo(uin, data)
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
  cellInfo.model = data.Model
  cellInfo.skinId = data.SkinID
  cellInfo.headId = data.head_id
  cellInfo.HasAvatar = data.HasAvatar or 0
  self.data.playerInfoData[uin] = cellInfo
end

function CreateServer_PlayerSettingModel:GetCurPlayerTabIndex()
  return self.data.curPlayerTab
end

function CreateServer_PlayerSettingModel:SetPlayerPageSubTabIndex(subIndex)
  self.data.curPlayerTab = subIndex
end

function CreateServer_PlayerSettingModel:ResetAllData()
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
  self.data.tempPlayerInfo = nil
end

function CreateServer_PlayerSettingModel:SetSearchPlayerInfo(data)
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

function CreateServer_PlayerSettingModel:JudgePlayerState(uin, playerType)
  if uin == nil or playerType == nil then
    return false
  end
  if AccountManager:getUin() == tonumber(uin) then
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

function CreateServer_PlayerSettingModel:GetPlayerInfoByData(index)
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

function CreateServer_PlayerSettingModel:GetPlayerPageSubPageCurSelectedIndex(Index)
  local t_Index = Index
  if t_Index == nil then
    t_Index = self:GetCurPlayerTabIndex()
  end
  local playerPageData = self.data.playerPageData[t_Index]
  if playerPageData == nil then
    return
  end
  return playerPageData.selectIndex
end

function CreateServer_PlayerSettingModel:SetPlayerPagePlayerInfoSelected(playerInfoIndex, Index)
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

function CreateServer_PlayerSettingModel:ClearPlayerByUin(playerType, tabType, uin)
  if uin == nil then
    return
  end
  if tabType == nil then
    return
  end
  if tabType == self.define.playerTabType.PermissionTab then
    if playerType == self.define.playerType.SuperManagement then
      local superManagement = self.data.playerPageData[self.define.playerTabType.PermissionTab].superManagementList
      if superManagement then
        for i = 1, #superManagement do
          if tonumber(superManagement[i].uin) == tonumber(uin) then
            self.data.tempPlayerInfo = deep_copy_table(superManagement)
            table.remove(superManagement, i)
            break
          end
        end
      end
    end
    if playerType == self.define.playerType.Management then
      local management = self.data.playerPageData[self.define.playerTabType.PermissionTab].managementList
      if management then
        for i = 1, #management do
          if tonumber(management[i].uin) == tonumber(uin) then
            self.data.tempPlayerInfo = deep_copy_table(management)
            table.remove(management, i)
            break
          end
        end
      end
    end
  else
    local temp = self.data.playerPageData[playerType].playerList
    for i = 1, #temp do
      if tonumber(temp[i].uin) == tonumber(uin) then
        table.remove(temp, i)
        break
      end
    end
  end
end

function CreateServer_PlayerSettingModel:AddPlayerByUin(playerType, tabType, uin)
  if uin == nil then
    return
  end
  local formData, temp
  if tabType == self.define.playerTabType.SearchTab then
    temp = self.data.playerPageData[self.define.playerTabType.SearchTab].playerList
  elseif tabType == self.define.playerTabType.PermissionTab then
    temp = self.data.tempPlayerInfo
  else
    temp = self.data.playerPageData[self.define.playerTabType.PlayerTab].playerList
  end
  if temp == nil then
    return
  end
  for i = 1, #temp do
    if tonumber(temp[i].uin) == tonumber(uin) then
      formData = temp[i]
      break
    end
  end
  if formData == nil then
    return
  end
  if playerType == self.define.playerType.SuperManagement then
    local superManagement = self.data.playerPageData[self.define.playerTabType.PermissionTab].superManagementList
    table.insert(superManagement, formData)
  elseif playerType == self.define.playerType.Management then
    local management = self.data.playerPageData[self.define.playerTabType.PermissionTab].managementList
    table.insert(management, formData)
  else
    local temp = self.data.playerPageData[playerType].playerList
    table.insert(temp, formData)
  end
end

function CreateServer_PlayerSettingModel:ClearData(tab_type, player_type)
  self.data.playerPageData[tab_type].selectIndex = 1
  if tab_type == self.define.playerTabType.PermissionTab then
    if player_type and player_type == self.define.playerType.SuperManagement then
      self.data.playerPageData[tab_type].superManagementList = {}
    elseif player_type and player_type == self.define.playerType.Management then
      self.data.playerPageData[tab_type].managementList = {}
    end
  else
    self.data.playerPageData[tab_type].playerList = {}
  end
end
