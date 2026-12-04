local FriendMgr = Class("FriendMgr")
local G_FriendTable = _G
FriendMgr.DlgType_FriendFrame = "FriendFrame"
FriendMgr.DlgType_MyFriends = "MyFriends"
FriendMgr.DlgType_MyQQFriends = "MyQQFriends"
FriendMgr.DlgType_MyGroups = "MyGroups"
FriendMgr.DlgType_RecentPlaymate = "RecentPlaymate"
FriendMgr.DlgType_NearbyFriends = "NearbyFriends"
FriendMgr.DlgType_FollowingPlayers = "FollowingPlayers"
FriendMgr.DlgType_BlackListPanel = "BlackListPanel"
FriendMgr.DlgType_AddingFriends = "AddingFriends"
FriendMgr.DlgType_QQAuthorizeBox = "QQAuthorizeBox"
FriendMgr.DlgType_SearchFriendFrame = "SearchFriendFrame"
FriendMgr.Add_Apply_Friends = 0
FriendMgr.Add_Apply_Groups = 1
FriendMgr.Following_Friends_Focus = 1
FriendMgr.Following_Friends_Fans = 2
FriendMgr.Search_Friends_Recommend = 1
FriendMgr.Search_Friends_Search = 2

function FriendMgr:GetInst()
  if not G_FriendTable.FriendMgr then
    G_FriendTable.FriendMgr = ClassList.FriendMgr.instance()
  end
  return G_FriendTable.FriendMgr
end

local lastReportUin

function clearLastReportUin()
  lastReportUin = nil
end

function FriendMgr:Init()
  print("=======FriendMgr:Init()=======")
  self.define = {}
  self.define.list = {
    [FriendMgr.DlgType_MyFriends] = {
      col = 1,
      headout = true,
      tabID = 1,
      itemSize = {
        0,
        2,
        1038,
        105
      },
      size = {width = 1038, height = 566}
    },
    [FriendMgr.DlgType_MyQQFriends] = {
      col = 1,
      headout = true,
      tabID = 7,
      itemSize = {
        0,
        2,
        1038,
        105
      }
    },
    [FriendMgr.DlgType_MyGroups] = {
      col = 1,
      headout = false,
      tabID = 2,
      itemSize = {
        0,
        2,
        1038,
        105
      }
    },
    [FriendMgr.DlgType_RecentPlaymate] = {
      col = 1,
      headout = true,
      tabID = 3,
      itemSize = {
        0,
        2,
        1038,
        105
      }
    },
    [FriendMgr.DlgType_NearbyFriends] = {
      col = 1,
      headout = true,
      tabID = 4,
      itemSize = {
        0,
        2,
        1038,
        105
      }
    },
    [FriendMgr.DlgType_FollowingPlayers] = {
      col = 1,
      headout = true,
      tabID = 5,
      itemSize = {
        0,
        2,
        1038,
        105
      }
    },
    [FriendMgr.DlgType_BlackListPanel] = {
      col = 1,
      headout = false,
      tabID = 6,
      itemSize = {
        0,
        2,
        1038,
        105
      }
    },
    [FriendMgr.DlgType_AddingFriends] = {
      col = 1,
      headout = false,
      tabID = nil,
      itemSize = {
        0,
        2,
        904,
        109
      }
    },
    [FriendMgr.DlgType_QQAuthorizeBox] = {
      col = 1,
      headout = false,
      tabID = nil,
      itemSize = {
        0,
        2,
        1038,
        110
      }
    },
    [FriendMgr.DlgType_SearchFriendFrame] = {
      col = 2,
      headout = false,
      tabID = nil,
      itemSize = {
        0,
        2,
        933,
        125
      }
    }
  }
  self.define.const_time_hide_friend_bubble = 30
  self.define.null_name = "???"
  self.define.pull_friend_cfg = {
    search_pull_page_num = 12,
    search_max_num = 100,
    recommend_max_num = 100
  }
  self.define.defineBtnTraceStateType = {
    normal = 1,
    normalVersion = 2,
    diffVersion = 3,
    fobridenJoinInPlaying = 4,
    forbidenInSettle = 5,
    forbidenFullRoom = 6,
    single = 7,
    inGame = 8,
    forbidenTrack = 9,
    inTeamGame = 10
  }
  self.data = {}
  self.data.test = false
  self.data.followingTag = {}
  self.data.friend_bubble_handle = nil
  self.data.refreshTime = {0, 0}
  self.data.search_cur_tab = FriendMgr.Search_Friends_Recommend
  self.data.search_page_uins = {}
  self.data.search_cur_page = 1
  self.data.searching = false
  self.data.friendInviteCountDownTime = {}
  self.data.friendInviteTimeStamp = {}
  self.data.myFriendSeq = nil
  self.data.mGroupChatCell = {}
  self:SetFollowingTag()
  self:RegistTableViewFunc()
  self:InitData()
end

function FriendMgr:AddFriendRedDotListeners()
  if self.friendRedDotListeners then
    for dataType, key in pairs(self.friendRedDotListeners) do
      NewRedDotMgr:UnRegRedDotRefresh(dataType, key)
      self.friendRedDotListeners[dataType] = nil
    end
  end
  self.friendRedDotListeners = {}
  local keyMyFriend = NewRedDotMgr:RegRedDotRefresh(NewRedDotConst.E_DataType.FriendChat, cc.handler(self, self.OnUpdateRedDotMyFriend))
  self.friendRedDotListeners[NewRedDotConst.E_DataType.FriendChat] = keyMyFriend
end

function FriendMgr:Log(key, value)
  print(self.className .. " " .. key, value)
end

function FriendMgr:GetNullName()
  return self.define.null_name
end

function FriendMgr:InitData()
  self.data.listData = {}
  self.data.items = {}
  self.data.listViewCache = {}
  for k, v in pairs(self.define.list) do
    self.data.listData[k] = {}
    self.data.items[k] = {}
    self.data.listViewCache[k] = {}
  end
  if not self.friendChatCellList then
    self.friendChatCellList = {}
  end
end

function FriendMgr:GetSearchPullCfg()
  if ns_version and ns_version.new_friend_cfg and next(ns_version.new_friend_cfg) then
    return ns_version.new_friend_cfg
  end
  return self.define.pull_friend_cfg
end

function FriendMgr:GetCurTabDefine()
  for k, v in pairs(self.define.list) do
    if v.tabID and FriendFrame_CurTabIndex == v.tabID then
      return k, v
    end
  end
end

function FriendMgr:IsTest()
  return self.data.test
end

function FriendMgr:InitTestData()
  if not self:IsTest() then
    return
  end
end

function FriendMgr:GetTabIDWithDlgType(dlgType)
  return self.define.list[dlgType] and self.define.list[dlgType].tabID
end

function FriendMgr:GetListViewColNum(dlgType)
  return self.define.list[dlgType] and self.define.list[dlgType].col or 1
end

function FriendMgr:GetDlgTypeWithTabID(tabID)
  for k, v in pairs(self.define.list) do
    if v.tabID and v.tabID == tabID then
      return k, v
    end
  end
  return
end

function FriendMgr:SetFollowingTag(flag)
  self.data.followingTag = flag or {
    TabMaxNum = 2,
    FirstShow = true,
    ActionUin = -1,
    SelIndex = FriendMgr.Following_Friends_Focus
  }
end

function FriendMgr:GetFollowingTag()
  return self.data.followingTag
end

function FriendMgr:GetChildByIns(parent, name)
  if not parent then
    return
  end
  return getglobal(parent:GetName() .. (name or ""))
end

function FriendMgr:GetChildByName(parentName, name)
  if not parentName then
    return
  end
  return getglobal(parentName .. (name or ""))
end

function FriendMgr:IsDlgShow(dlgType)
  local dlg = self:GetChildByName(dlgType)
  if dlg then
    return dlg:IsShown()
  end
  return false
end

function FriendMgr:GetListViewName(dlgType)
  return dlgType .. "Entry"
end

function FriendMgr:GetListViewType(listName)
  if not listName then
    return false, listName
  end
  if not string.match(listName, "Entry$") then
    return false, listName
  end
  return true, string.sub(listName, 1, -6)
end

function FriendMgr:SetListViewReset(dlgType, bReSet)
  self.data.listViewCache[dlgType].Reset = bReSet or false
end

function FriendMgr:GetListViewReset(dlgType, bReSet)
  return self.data.listViewCache[dlgType].Reset
end

function FriendMgr:SetListViewPanelTotalSize(dlgType, num)
  num = num or 0
  local x, y, width, height = self:GetCellSize(dlgType)
  local PanelSize = {
    width = width,
    height = height * num + y * (1 < num and num - 1 or 0)
  }
  self.data.listViewCache[dlgType].PanelSize = PanelSize
  return PanelSize
end

function FriendMgr:GetListViewPanelTotalSize(dlgType)
  return self.data.listViewCache[dlgType].PanelSize or {width = 0, height = 0}
end

function FriendMgr:RegistTableViewFunc()
  local listViewName = ""
  for k, v in pairs(self.define.list) do
    listViewName = self:GetListViewName(k)
    G_FriendTable[listViewName .. "_tableCellAtIndex"] = function(tableView, index)
      return FriendMgr:TableCellAtIndex(tableView, index, k)
    end
    G_FriendTable[listViewName .. "_numberOfCellsInTableView"] = function(tableView)
      return FriendMgr:NumberOfCellsInTableView(tableView, k)
    end
    G_FriendTable[listViewName .. "_tableCellSizeForIndex"] = function(tableView, index)
      return FriendMgr:TableCellSizeForIndex(tableView, index, k)
    end
    G_FriendTable[listViewName .. "_tableCellWillRecycle"] = function(tableView, cell)
      FriendMgr:TableCellWillRecycle(tableView, cell, k)
    end
  end
end

function FriendMgr:AddShowItemIndex(dlgType, idx, ids)
  if not dlgType then
    return
  end
  if not self.data.items[dlgType] then
    self.data.items[dlgType] = {}
  end
  self.data.items[dlgType][idx] = ids or {}
end

function FriendMgr:RemoveShowItemIndex(dlgType, idx)
  if not self.data.items[dlgType] then
    self.data.items[dlgType] = {}
  end
  self.data.items[dlgType][idx] = nil
end

function FriendMgr:GetShowItems(dlgType)
  return self.data.items[dlgType] or {}
end

function FriendMgr:CleanShowItem(dlgType)
  self.data.items[dlgType] = {}
end

function FriendMgr:GetItem(dlgType, idx)
  local item
  if not idx or idx < 0 then
    return item
  end
  local listView = self:GetListView(dlgType)
  if listView then
    item = listView:cellAtIndex(idx)
  end
  return item
end

function FriendMgr:GetApplyingTotalNum()
  return self:GetApplyingNum(FriendMgr.Add_Apply_Groups) + self:GetApplyingNum(FriendMgr.Add_Apply_Friends)
end

function FriendMgr:GetApplyingNum(apply_type)
  return #self:GetOriginDataWithType(FriendMgr.DlgType_AddingFriends, apply_type)
end

function FriendMgr:GetApplyViewNumData(dlgType)
  local tempData
  local applyGroupNum = self:GetApplyingNum(FriendMgr.Add_Apply_Groups)
  local applyFriendNum = self:GetApplyingNum(FriendMgr.Add_Apply_Friends)
  local totalNum = applyGroupNum + applyFriendNum
  if dlgType == FriendMgr.DlgType_MyFriends then
    if 0 < totalNum then
      tempData = CreateFriendData(0)
    end
  elseif dlgType == FriendMgr.DlgType_MyGroups and 0 < totalNum then
    tempData = CreateGroupData(0, "")
  end
  if tempData then
    tempData.apply_num = totalNum
    tempData.apply_friend = false
    tempData.apply_group = false
    if 0 < applyFriendNum then
      tempData.apply_friend = true
    end
    if 0 < applyGroupNum then
      tempData.apply_group = true
    end
  end
  return tempData
end

function FriendMgr:GetOriginDataWithType(dlgType, subType)
  local originData = {}
  local tempOriginData = {}
  if dlgType == FriendMgr.DlgType_MyFriends then
    tempOriginData = GetFriendList()
    for index = 1, #tempOriginData do
      originData[#originData + 1] = tempOriginData[index]
    end
    RemoveMyFriend(0)
    local applyViewData = self:GetApplyViewNumData(dlgType)
    if applyViewData then
      table.insert(originData, 1, applyViewData)
    end
  elseif dlgType == FriendMgr.DlgType_MyQQFriends then
    originData = GetQQFriendList()
    if self:IsTest() then
      originData = GetFriendList()
    end
  elseif dlgType == FriendMgr.DlgType_MyGroups then
    tempOriginData = friendservice.group
    for index = 1, #tempOriginData do
      originData[#originData + 1] = tempOriginData[index]
    end
    RemoveGroupData(0)
    local applyViewData = self:GetApplyViewNumData(dlgType)
    if applyViewData then
      table.insert(originData, 1, applyViewData)
    end
  elseif dlgType == FriendMgr.DlgType_RecentPlaymate then
    local allUins = recentPlaymate.playerUins
    local num = #allUins
    local allPlayerData = recentPlaymate.playersData
    for i = 1, num do
      originData[i] = allPlayerData[allUins[i]]
    end
    if self:IsTest() then
      originData = GetFriendList()
    end
  elseif dlgType == FriendMgr.DlgType_NearbyFriends then
    originData = friendservice.nearbyFriends
  elseif dlgType == FriendMgr.DlgType_FollowingPlayers then
    originData = friendservice.followingPlayers
    if self:IsTest() then
      originData = GetFriendList()
    end
  elseif dlgType == FriendMgr.DlgType_BlackListPanel then
    originData = friendservice.blacklist
    if self:IsTest() then
      originData = GetFriendList()
    end
  elseif dlgType == FriendMgr.DlgType_AddingFriends then
    if subType == FriendMgr.Add_Apply_Groups then
      originData = friendservice.groupApply or {}
    else
      originData = friendservice.askingAddFriendUsers
    end
  elseif dlgType == FriendMgr.DlgType_QQAuthorizeBox then
    originData = friendservice.qq_authorize
  elseif dlgType == FriendMgr.DlgType_SearchFriendFrame then
  end
  return originData
end

function FriendMgr:FriendRefreshWithRelation(uinToRelation, dlgType, subType)
  self:Log("FriendRefreshWithRelation", uinToRelation)
  if not uinToRelation then
    return
  end
  local refreshTable = {
    [FriendMgr.DlgType_MyFriends] = function()
      for i = #friendservice.myfriends, 1, -1 do
        local fridData = friendservice.myfriends[i]
        local relation = uinToRelation[fridData.uin]
        if relation and relation.is_myfriend or fridData.uin == GetMiniCaptainUin() then
          fridData.relation = relation
        else
          RemoveMyFriend(fridData.uin)
        end
      end
    end,
    [FriendMgr.DlgType_AddingFriends] = function()
      for i = #friendservice.askingAddFriendUsers, 1, -1 do
        local fridData = friendservice.askingAddFriendUsers[i]
        local relation = uinToRelation[fridData.uin]
        if relation and relation.is_beapply and not relation.is_myfriend then
          fridData.relation = relation
        else
          RemoveAskingAddFriendUsers(fridData.uin)
        end
      end
    end,
    [FriendMgr.DlgType_FollowingPlayers] = function(subType)
      if subType then
        for i = #friendservice.fansPlayers, 1, -1 do
          local fridData = friendservice.fansPlayers[i]
          local relation = uinToRelation[fridData.uin]
          if relation and relation.is_beattention then
            fridData.relation = relation
          else
            RemoveMyFansPlayer(fridData.uin)
          end
        end
      else
        for i = #friendservice.followingPlayers, 1, -1 do
          local fridData = friendservice.followingPlayers[i]
          local relation = uinToRelation[fridData.uin]
          if relation and relation.is_toattention then
            fridData.relation = relation
          else
            RemoveMyFollowPlayer(fridData.uin)
          end
        end
      end
    end
  }
  local tableFunc = refreshTable[dlgType]
  if tableFunc then
    tableFunc(subType)
  else
    for k, v in pairs(refreshTable) do
      v(subType)
    end
  end
end

function FriendMgr:RefreshDataRelation(dlgType)
  local datas = self:GetDataWithType(dlgType)
  local uinToRelation = {}
  for index = 1, #datas do
    if datas[index].relation then
      uinToRelation[datas[index].uin] = datas[index].relation
    end
  end
  self:FriendRefreshWithRelation(uinToRelation, dlgType)
end

function FriendMgr:FriendRefreshWithOnline(uinToOnline, dlgType, subType)
  self:Log("FriendRefreshWithOnline", uinToOnline)
  if not uinToOnline then
    return
  end
  local refreshTable = {
    [FriendMgr.DlgType_MyFriends] = function()
      for i = #friendservice.myfriends, 1, -1 do
        local fridData = friendservice.myfriends[i]
        if uinToOnline[fridData.uin] ~= nil then
          fridData.is_online = uinToOnline[fridData.uin]
        end
      end
    end
  }
  local tableFunc = refreshTable[dlgType]
  if tableFunc then
    tableFunc(subType)
  else
    for k, v in pairs(refreshTable) do
      v(subType)
    end
  end
end

function FriendMgr:SetDataWithType(dlgType, data)
  local temp = {}
  if data then
    for i = 1, #data do
      local isSame = false
      for j = i + 1, #data do
        if IsTableEqual(data[i], data[j]) then
          isSame = true
          break
        end
      end
      if not isSame then
        table.insert(temp, data[i])
      end
    end
  end
  self.data.listData[dlgType] = temp
end

function FriendMgr:GetDataWithType(dlgType)
  local data = {}
  if self.data.listData[dlgType] then
    data = self.data.listData[dlgType]
  end
  return data
end

function FriendMgr:GetUinsWithDatas(datas)
  local uins = {}
  if not datas or not next(datas) then
    return uins
  end
  for k, v in pairs(datas) do
    if v and v.uin and v.uin > 0 and v.uin ~= GetMiniCaptainUin() then
      uins[#uins + 1] = v.uin
    end
  end
  return uins
end

function FriendMgr:UpdateDatas(srcDatas, datas)
  if not datas or next(datas) == nil then
    return false, srcDatas
  end
  if not srcDatas or next(srcDatas) == nil then
    srcDatas = datas
    return true, srcDatas
  end
  for k, v in pairs(srcDatas) do
    for k2, v2 in pairs(datas) do
      if v.uin == v2.uin then
        table.merge(v, v2)
        break
      end
    end
  end
  return true, srcDatas
end

function FriendMgr:GetDataWithTypeIndex(dlgType, index)
  local data = {}
  if self.data.listData[dlgType] and self.data.listData[dlgType][index] then
    data = self.data.listData[dlgType][index]
  end
  return data
end

function FriendMgr:UpdateDataWithTypeIndex(dlgType, index, data)
  if self.data.listData[dlgType] then
    self.data.listData[dlgType][index] = data or {}
  end
end

function FriendMgr:GetTemplateWithType(dlgType, data)
  local templateName = "MyFriendEntryTemplate"
  if dlgType == FriendMgr.DlgType_MyFriends then
    templateName = "MyFriendEntryTemplate"
  elseif dlgType == FriendMgr.DlgType_MyQQFriends then
    templateName = "MyFriendEntryTemplate"
  elseif dlgType == FriendMgr.DlgType_MyGroups then
    templateName = "MyGroupEntryTemplate"
  elseif dlgType == FriendMgr.DlgType_RecentPlaymate then
    templateName = "PhoneFriendEntryTemplate"
  elseif dlgType == FriendMgr.DlgType_NearbyFriends then
    templateName = "NearbyFriendEntryTemplate"
  elseif dlgType == FriendMgr.DlgType_FollowingPlayers then
    templateName = "FollowingPlayerEntryTemplate"
  elseif dlgType == FriendMgr.DlgType_BlackListPanel then
    templateName = "BlackListEntryTemplate"
  elseif dlgType == FriendMgr.DlgType_AddingFriends then
    templateName = "AddingFriendEntryTemplate"
  elseif dlgType == FriendMgr.DlgType_QQAuthorizeBox then
    templateName = "QQAuthorizeEntryTemplate"
  elseif dlgType == FriendMgr.DlgType_SearchFriendFrame then
    if next(data) then
      templateName = "SearchFriendEntryGroupTemplate"
    else
      templateName = "SearchFriendEntryMoreTemplate"
    end
  end
  return templateName
end

function FriendMgr:UpdateItemWithType(dlgType, cell, data)
  local bMoveUpdateFriend = true
  local clientStringIds
  if dlgType == FriendMgr.DlgType_MyFriends then
    self:UpdateFriendItem(cell, data)
  elseif dlgType == FriendMgr.DlgType_MyQQFriends then
    self:UpdateFriendItem(cell, data)
  elseif dlgType == FriendMgr.DlgType_MyGroups then
    self:UpdateGroupItem(cell, data)
    bMoveUpdateFriend = false
  elseif dlgType == FriendMgr.DlgType_RecentPlaymate then
    self:UpdatePlaymateItem(cell, data)
  elseif dlgType == FriendMgr.DlgType_NearbyFriends then
    self:UpdateNearbyFriendItem(cell, data)
  elseif dlgType == FriendMgr.DlgType_FollowingPlayers then
    self:UpdateFollowingFriendItem(cell, data)
  elseif dlgType == FriendMgr.DlgType_BlackListPanel then
    self:UpdateBlackItem(cell, data)
  elseif dlgType == FriendMgr.DlgType_AddingFriends then
    bMoveUpdateFriend = self:UpdateAddApplyItem(cell, data)
  elseif dlgType == FriendMgr.DlgType_QQAuthorizeBox then
    self:UpdateQQAuthItem(cell, data)
  elseif dlgType == FriendMgr.DlgType_SearchFriendFrame then
    if next(data) then
      clientStringIds = self:UpdateSearchFriendGroup(cell, data)
    elseif not self.data.searching then
      self.data.searching = true
      self:PullNextFriendData(dlgType)
    end
    bMoveUpdateFriend = false
  end
  local idx = self:GetItemClientUserDataID(cell)
  if not clientStringIds then
    clientStringIds = {}
    clientStringIds[#clientStringIds + 1] = self:GetItemStringID(cell)
  end
  self:AddShowItemIndex(dlgType, idx, clientStringIds)
  if bMoveUpdateFriend then
    self:UpdateFriendItemData(dlgType, idx)
  end
end

function FriendMgr:TableCellAtIndex(tableView, index, dlgType)
  local listName = tableView:GetName()
  local listData = self:GetDataWithType(dlgType)
  if #listData == 0 then
    return nil
  end
  local tempIdx = index + 1
  local templateName = self:GetTemplateWithType(dlgType, listData[tempIdx])
  local cell, index = tableView:dequeueCell(0, templateName)
  if not cell then
    local parentName = listName
    local cell_name = parentName .. tostring(index)
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, templateName, parentName)
  end
  cell:Show()
  self:SetItemClientUserDataID(cell, tempIdx)
  self:UpdateItemWithType(dlgType, cell, listData[tempIdx])
  self:CacheListViewCell(listName, listData[tempIdx], cell)
  return cell
end

function FriendMgr:CacheListViewCell(listName, friendData, cell)
  if listName ~= "MyFriendsEntry" then
    return
  end
  if not friendData then
    return
  end
  if not cell then
    return
  end
  if self.friendChatCellList and self.friendChatCellList[listName] then
    self.friendChatCellList[listName][friendData.uin] = cell
    print("\230\155\180\230\150\176cell uin=", friendData.uin, friendData)
  end
end

function FriendMgr:OnUpdateRedDotMyFriend(dataType, redDotType, redDotNum, userData)
  if not (self.friendChatCellList.MyFriendsEntry and userData) or not userData.opId then
    return
  end
  local cell = self.friendChatCellList.MyFriendsEntry[userData.opId]
  if not cell then
    return
  end
  local chatBtn = self:GetChildByIns(cell, "ChatBtn")
  self:doUpdateRedDotMyFriendCell(chatBtn, userData.opId)
end

function FriendMgr:doUpdateRedDotMyFriendCell(cell, uin)
  if not cell then
    return
  end
  local redDot_friendAccept = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.FriendAccept, uin)
  local redDot_friendChat = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.FriendChat, uin)
  local totalRedDot = redDot_friendAccept.redDotNum + redDot_friendChat.redDotNum
  NewRedDotMgr:UpdateOldUI(cell, redDot_friendChat.redDotType, totalRedDot)
  LogRedDot("\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\229\136\183\230\150\176\231\186\162\231\130\185\230\149\176 total=", totalRedDot, "apply=", redDot_friendAccept.redDotNum, ",chat=", redDot_friendChat.redDotNum)
end

function FriendMgr:NumberOfCellsInTableView(tableView, dlgType)
  return #self:GetDataWithType(dlgType)
end

function FriendMgr:GetCellSize(dlgType)
  local list = self.define.list[dlgType]
  if list and list.itemSize and #list.itemSize == 4 then
    return list.itemSize[1], list.itemSize[2], list.itemSize[3], list.itemSize[4]
  end
  return 0, 0, 0, 0
end

function FriendMgr:TableCellSizeForIndex(tableView, index, dlgType)
  local listData = self:GetDataWithType(dlgType)
  local tempIdx = index + 1
  if listData and listData[tempIdx] and next(listData[tempIdx]) then
    return self:GetCellSize(dlgType)
  end
  return 0, 8, 933, 20
end

function FriendMgr:TableCellWillRecycle(tableView, cell, dlgType)
  if cell then
    local index = self:GetItemClientUserDataID(cell)
    self:RemoveShowItemIndex(dlgType, index)
    cell:Hide()
  end
end

function FriendMgr:GetListView(dlgType)
  local listName = self:GetListViewName(dlgType)
  return self:GetChildByName(listName)
end

function FriendMgr:SetListViewSize(listView, size)
  self:Log("SetListViewSize size", size)
  local listWidth = 0
  local listHeight = 0
  if listView then
    listWidth = listView:GetWidth()
    listHeight = listView:GetHeight()
    if size.width and listWidth ~= size.width then
      listView:SetWidth(size.width)
    end
    if size.height and listHeight ~= size.height then
      listView:SetHeight(size.height)
    end
  end
end

function FriendMgr:RefreshListView(dlgType, params)
  self:AddFriendRedDotListeners()
  self:Log("RefreshListView dlgType", dlgType)
  self:Log("RefreshListView params", params)
  params = params or {}
  local clean = params.clean
  local row = 0
  local area_refresh = true
  if params.area_refresh ~= nil then
    area_refresh = params.area_refresh
  end
  if not clean then
    row = #self:GetDataWithType(dlgType)
  end
  local prePanelTotalSize = self:GetListViewPanelTotalSize(dlgType)
  local curPanelTotalSize = self:SetListViewPanelTotalSize(dlgType, row)
  if prePanelTotalSize.width ~= curPanelTotalSize.width or prePanelTotalSize.height ~= curPanelTotalSize.height then
    area_refresh = false
  end
  local listView = self:GetListView(dlgType)
  if listView then
    self:CleanShowItem(dlgType)
    local listWidth = listView:GetRealWidth2()
    local listHeight = listView:GetRealHeight2()
    self.friendChatCellList[listView:GetName()] = {}
    listView:initData(listWidth, listHeight, row, 1, area_refresh)
  end
  self:SetListViewReset(dlgType, false)
  self:SetHeadOutFameHide()
end

function FriendMgr:GetListViewSize(dlgType)
  return self.define.list[dlgType].size
end

function FriendMgr:GetListShowItems(dlgType)
  local listView = self:GetListView(dlgType)
  local item = {}
  if listView then
    item = self.data.items[dlgType]
  end
  return item
end

function FriendMgr:GetItemStringID(item)
  local id
  if item then
    id = tonumber(item:GetClientString())
  end
  return id
end

function FriendMgr:SetItemClientUserDataID(item, id, index)
  index = index or 0
  id = id or 0
  if item then
    item:SetClientUserData(index, id)
  end
end

function FriendMgr:GetItemClientUserDataID(item, index)
  local id
  index = index or 0
  if item then
    id = tonumber(item:GetClientUserData(index))
  end
  return id
end

function FriendMgr:GetDataID(dlgType, data)
  local id
  if not data then
    return id
  end
  if dlgType == FriendMgr.DlgType_MyGroups then
    id = data.groupid
  else
    id = data.uin
  end
  return id
end

function FriendMgr:GetDataWithID(dlgType, id)
  local idx = 0
  local data = {}
  id = tonumber(id)
  local colNum = self:GetListViewColNum(dlgType)
  
  local function findFunc(data, id)
    if id and self:GetDataID(dlgType, data) == id then
      return true
    end
    return false
  end
  
  local listData = self:GetDataWithType(dlgType)
  local bFind = false
  if listData and next(listData) then
    for index = 1, #listData do
      if colNum ~= 1 then
        for j = 1, #listData[index] do
          if findFunc(listData[index][j], id) then
            data = listData[index][j]
            idx = index
            bFind = true
            break
          end
        end
      elseif findFunc(listData[index], id) then
        data = listData[index]
        idx = index
        bFind = true
        break
      end
      if bFind then
        break
      end
    end
  end
  return data, idx
end

function FriendMgr:UpdateItemWithIndex(dlgType, index)
  local listView = self:GetListView(dlgType)
  local bRefresh = false
  if not listView then
    return bRefresh
  end
  listView:updateCellAtIndex(index)
  bRefresh = true
  return bRefresh
end

function FriendMgr:UpdateViewInItems(dlgType)
  if IsUIFrameShown(dlgType) then
    local showItems = self:GetShowItems(dlgType)
    for k, v in pairs(showItems) do
      self:UpdateItemWithIndex(dlgType, k - 1)
    end
  end
end

function FriendMgr:RefreshListEmptyView(dlgType, bShow)
  local EmptyBkg = self:GetChildByName(dlgType, "EmptyBkg")
  local EmptyTxt = self:GetChildByName(dlgType, "EmptyTxt")
  local searchBtn = self:GetChildByName(dlgType, "EmptySearchFriendBtn")
  if EmptyBkg then
    if bShow then
      EmptyBkg:Show()
    else
      EmptyBkg:Hide()
    end
  end
  if EmptyTxt then
    if bShow then
      EmptyTxt:Show()
    else
      EmptyTxt:Hide()
    end
  end
  if searchBtn then
    if bShow then
      searchBtn:Show()
    else
      searchBtn:Hide()
    end
  end
end

function FriendMgr:RefreshListEmptyTxt(dlgType, desc)
  local EmptyTxt = self:GetChildByName(dlgType, "EmptyTxt")
  if EmptyTxt then
    EmptyTxt:SetText(desc or "")
  end
end

function FriendMgr:SetFriendFlagId(uin, flagID)
  if not uin then
    return
  end
  friendservice.flagIds[uin] = flagID
end

function FriendMgr:GetFriendFlagId(uin)
  if not uin then
    return 1
  end
  return friendservice.flagIds[uin]
end

function FriendMgr:ParseSearchFriendInitData(uins, num)
  if not num or num < 1 then
    num = 1
  end
  local datas = {}
  if not uins then
    return datas
  end
  local tempData = {}
  for index = 1, #uins do
    local fridData = GetFriendDataByUin(uins[index])
    if fridData == nil then
      fridData = friendservice.playerdataCache[uins[index]]
    end
    if fridData == nil then
      fridData = CreateFriendData(uins[index])
      fridData.name = self:GetNullName()
      fridData.uin = uins[index]
      fridData.gender = 0
      fridData.is_online = false
      fridData.is_ingame = false
      fridData.is_inteam = false
      fridData.headurl = nil
      fridData.headskin = nil
      fridData.headmodel = 2
      fridData.headframe = nil
      fridData.relation = DecodeRelation()
      fridData.needpull = 1
    else
      fridData.needpull = 2
    end
    if num == 1 then
      datas[#datas + 1] = fridData
    else
      tempData[#tempData + 1] = fridData
      if #tempData == num then
        datas[#datas + 1] = tempData
        tempData = {}
      end
    end
  end
  if 1 < num and next(tempData) then
    datas[#datas + 1] = tempData
  end
  return datas
end

function FriendMgr:ArrangeMultiDatas(datas, num)
  if not num or num < 1 then
    num = 1
  end
  local multiRowDatas = {}
  local tempData = {}
  for k, v in pairs(datas) do
    if v then
      if num == 1 then
        multiRowDatas[#multiRowDatas + 1] = v
      else
        tempData[#tempData + 1] = v
        if #tempData == num then
          multiRowDatas[#multiRowDatas + 1] = tempData
          tempData = {}
        end
      end
    end
  end
  if 1 < num and next(tempData) then
    multiRowDatas[#multiRowDatas + 1] = tempData
  end
  return multiRowDatas
end

function FriendMgr:ArrangeSingleDatas(datas)
  local singleDatas = {}
  for index = 1, #datas do
    for j = 1, #datas[index] do
      singleDatas[#singleDatas + 1] = datas[index][j]
    end
  end
  return singleDatas
end

function FriendMgr:ParseSearchFriendData(ret, num, bSimple)
  local uin_datas = {}
  if CheckHttpRpcRet(ret) then
    for k, v in pairs(ret) do
      local fridData
      if bSimple then
        fridData = self:ParseSpecailFriendData(k, v)
      else
        fridData = ParseFriendData(v)
      end
      if fridData then
        uin_datas[#uin_datas + 1] = fridData
        if fridData and fridData.uin and friendservice.playerdataCache[fridData.uin] == nil then
          friendservice.playerdataCache[fridData.uin] = fridData
        end
      end
    end
  end
  return self:ArrangeMultiDatas(uin_datas, num)
end

function FriendMgr:ParseSpecailFriendData(uin, data)
  if not data then
    return nil
  end
  uin = tonumber(uin)
  local destData = {uin = uin}
  if data.online ~= nil then
    destData.online = data.online
  end
  if data.relation then
    destData.relation = DecodeRelation(data.relation)
  end
  if data.statusinfo and "table" == type(data.statusinfo) then
    if data.statusinfo[1] == "ingame" then
      destData.is_ingame = true
      destData.ingame_exdata = safe_string2table(data.statusinfo[3])
    elseif data.statusinfo[1] == "inteam" then
      destData.is_inteam = true
      destData.inteam_exdata = FriendMgr:UnpackFriendInteamExdata(data.statusinfo[2], data.statusinfo[3])
    end
  end
  return destData
end

function FriendMgr:UnpackFriendInteamExdata(statusinfo, members)
  local inteam_exdata = safe_string2table(statusinfo)
  if "table" == type(inteam_exdata) then
    inteam_exdata.curMembersNum = 1
    if "table" == type(members) then
      inteam_exdata.curMembersNum = #members
    end
  end
  return inteam_exdata
end

function FriendMgr:UpdateFriendItemData(dlgType, idx)
  local fridData = self:GetDataWithTypeIndex(dlgType, idx)
  if not (fridData and next(fridData) and fridData.needpull) or not (fridData.needpull < 3) then
    return
  end
  threadpool:work(function()
    fridData.needpull = fridData.needpull + 1
    local tartgetUin = fridData.uin
    local code, ret = friendservice:respSearchFriendUins({tartgetUin})
    if code == ErrorCode.OK and ret and next(ret) then
      local data = OnFriendInfo(ret[1], true)
      if data and next(data) then
        data.needpull = nil
        self:ReportFriendShowStandData(dlgType, data.uin)
      end
    elseif code == ErrorCode.ACCOUNT_DB_NOT_FOUND then
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
    if not getglobal(dlgType):IsShown() then
      return
    end
    local friendShowItems = self:GetListShowItems(dlgType)
    for k, v in pairs(friendShowItems) do
      if k == idx then
        self:UpdateItemWithIndex(dlgType, k - 1)
        break
      end
    end
  end)
end

function FriendMgr:respSearchFriendUins(uin, bIgnoreRelation, bTips)
  threadpool:work(function()
    local code, ret = friendservice:respSearchFriendUins({uin}, bIgnoreRelation)
    if code == ErrorCode.OK and ret and next(ret) then
      local data = OnFriendInfo(ret[1], true)
      if data and next(data) then
        data.needpull = nil
      end
    else
      if bTips then
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
      end
      MiniLog("sundy----->>>respSearchFriendUins---->>>>", uin, code, table.tostring(ret))
    end
  end)
end

function FriendMgr:ReportFriendShowStandData(dlgType, uin)
  if dlgType == FriendMgr.DlgType_SearchFriendFrame then
    local reportData = {
      standby1 = self:GetFriendFlagId(uin),
      standby3 = uin
    }
    if self.data.search_cur_tab == FriendMgr.Search_Friends_Recommend then
      self:ReportFriendStandData("FRIEND_ADDFRIENDS_CONTENT", "Playmate", "view", reportData)
    elseif self.data.search_cur_tab == FriendMgr.Search_Friends_Search then
      self:ReportFriendStandData("FRIEND_ADDFRIENDS_CONTENT", "SearchResult", "view", reportData)
    end
  end
end

function FriendMgr:UpdateApplyItem(dlgType, item, data)
  if item then
    local desc = self:GetChildByIns(item, "Desc")
    if desc then
      if data.apply_friend and data.apply_group then
        desc:SetText(string.format(GetS(1112926), tostring(data.apply_num or 0)))
      elseif data.apply_friend then
        desc:SetText(string.format(GetS(1112905), tostring(data.apply_num or 0)))
      elseif data.apply_group then
        desc:SetText(string.format(GetS(1112925), tostring(data.apply_num or 0)))
      end
    end
  end
end

function FriendMgr:UpdateFriendCommonItem(cell, fridData)
  local fridUi = cell
  local BasicInfo = self:GetChildByIns(fridUi, "BasicInfo")
  if BasicInfo then
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetPoint("topleft", fridUi:GetName(), "topleft", 109, 26)
    self:GetChildByName(BasicInfo:GetName() .. "Name"):SetPoint("left", fridUi:GetName(), "topleft", 144, 39)
  end
end

function FriendMgr:UpdateFriendItem(cell, fridData)
  local fridUi = cell
  self:UpdateFriendCommonItem(fridUi, fridData)
  local BasicInfo = self:GetChildByIns(fridUi, "BasicInfo")
  local ChatBtn = self:GetChildByIns(fridUi, "ChatBtn")
  local TrackBtn = self:GetChildByIns(fridUi, "TrackBtn")
  local TeamupBtn = self:GetChildByIns(fridUi, "TeamupBtn")
  local WateringBtn = self:GetChildByIns(fridUi, "WateringBtn")
  local DeleteBtn = self:GetChildByIns(fridUi, "DeleteBtn")
  local HomeLandBtn = self:GetChildByIns(fridUi, "HomeLandBtn")
  local CloudArchiveListBtn = self:GetChildByIns(fridUi, "CloudArchiveListBtn")
  local Apply = self:GetChildByIns(fridUi, "Apply")
  local TraceStatus1 = self:GetChildByIns(BasicInfo, "TraceStatus1")
  local TraceStatus2 = self:GetChildByIns(BasicInfo, "TraceStatus2")
  local PlayerCurNum = self:GetChildByIns(BasicInfo, "Num")
  local PlayerMaxNum = self:GetChildByIns(BasicInfo, "Num2")
  local NumIcon = self:GetChildByIns(BasicInfo, "NumIcon")
  BasicInfo:Hide()
  ChatBtn:Hide()
  TrackBtn:Hide()
  TeamupBtn:Hide()
  WateringBtn:Hide()
  DeleteBtn:Hide()
  HomeLandBtn:Hide()
  Apply:Hide()
  TraceStatus1:Hide()
  TraceStatus2:Hide()
  PlayerCurNum:Hide()
  PlayerMaxNum:Hide()
  NumIcon:Hide()
  CloudArchiveListBtn:Hide()
  self:GetChildByName(BasicInfo:GetName() .. "GroupEntryText"):Hide()
  self:GetChildByName(BasicInfo:GetName() .. "Name"):Show()
  self:GetChildByName(BasicInfo:GetName() .. "Uin"):Hide()
  self:GetChildByName(BasicInfo:GetName() .. "Status"):Show()
  self:GetChildByName(BasicInfo:GetName() .. "Status"):SetPoint("bottomleft", fridUi:GetName(), "bottomleft", 109, -20)
  WateringBtn:SetPoint("right", fridUi:GetName(), "left", -170, 0)
  TrackBtn:SetPoint("left", fridUi:GetName(), "left", 395, 0)
  TeamupBtn:SetPoint("left", fridUi:GetName(), "left", 395, 0)
  if fridData and fridData.apply_num then
    self:UpdateApplyItem(FriendMgr.DlgType_MyFriends, Apply, fridData)
    Apply:Show()
    if fridData.uin ~= lastReportUin then
      self:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "FriendApply", "view")
    end
    lastReportUin = fridData.uin
    return
  end
  BasicInfo:Show()
  local tartgetUin = fridData.uin
  fridUi:SetClientString(tostring(tartgetUin))
  if not fridData or fridData.needpull == 1 then
    UpdateFriendEntry(fridUi, nil)
  else
    ChatBtn:Show()
    local unReadChat = friendservice.myfriendsUnreadUinSet[tartgetUin]
    UpdateFriendEntry(fridUi, fridData)
    if not fridData.is_online and tartgetUin ~= GetMiniCaptainUin() then
      self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetGray(true)
      self:GetChildByName(BasicInfo:GetName() .. "HeadIcon"):SetGray(true)
      self:GetChildByName(BasicInfo:GetName() .. "HeadFrameNormal"):SetGray(true)
      self:GetChildByName(BasicInfo:GetName() .. "HeadFramePushedBG"):SetGray(true)
      self:GetChildByName(BasicInfo:GetName() .. "HeadBkg"):SetGray(true)
      self:GetChildByName(BasicInfo:GetName() .. "Status"):SetTextColor(135, 132, 122)
      self:GetChildByName(BasicInfo:GetName() .. "Uin"):SetTextColor(135, 132, 122)
      self:GetChildByName(BasicInfo:GetName() .. "Bkg"):SetTextureTemplate("TemplateBigBkg12")
      self:GetChildByName(BasicInfo:GetName() .. "BkgMask"):Hide()
    else
      self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetGray(false)
      self:GetChildByName(BasicInfo:GetName() .. "HeadIcon"):SetGray(false)
      self:GetChildByName(BasicInfo:GetName() .. "HeadFrameNormal"):SetGray(false)
      self:GetChildByName(BasicInfo:GetName() .. "HeadFramePushedBG"):SetGray(false)
      self:GetChildByName(BasicInfo:GetName() .. "HeadBkg"):SetGray(false)
      self:GetChildByName(BasicInfo:GetName() .. "Status"):SetTextColor(18, 162, 76)
      self:GetChildByName(BasicInfo:GetName() .. "Uin"):SetTextColor(73, 70, 63)
      self:GetChildByName(BasicInfo:GetName() .. "Bkg"):SetTextureTemplate("TemplateBigBkg6")
      self:GetChildByName(BasicInfo:GetName() .. "BkgMask"):Show()
    end
    local ignoreIcon = self:GetChildByName(ChatBtn:GetName() .. "IgnoreIcon")
    ignoreIcon:Hide()
    if tartgetUin ~= GetMiniCaptainUin() and FriendFrame_GetIgnoreState(tartgetUin) then
      ignoreIcon:Show()
    end
    local showChatBtn = true
    local showStatus = true
    local homeLandStatus = true
    local waterStatus = false
    local genderIconStatus = true
    local trackBtnStatus = false
    local bInGaming = fridData.is_ingame or false
    local bOnline = fridData.is_online or false
    local ingame_exdata = fridData.ingame_exdata
    if tartgetUin == GetMiniCaptainUin() then
      bOnline = true
      homeLandStatus = false
      waterStatus = false
      trackBtnStatus = false
    else
      if AccountManager:can_water(tartgetUin) or AccountManager:can_bug(tartgetUin) then
        local waterNum = AccountManager:getWater(tartgetUin)
        local wormsNum = AccountManager:getWorms(tartgetUin)
        if 0 < waterNum or 0 < wormsNum then
          waterStatus = true
        end
      end
      if not bOnline then
        bInGaming = false
      end
      if bInGaming then
        trackBtnStatus = true
      end
    end
    threadpool:work(function()
      self:UpdateInRoomStatus(fridUi, fridData, trackBtnStatus)
    end)
    if showStatus then
      self:GetChildByName(BasicInfo:GetName() .. "Status"):Show()
      if not bOnline then
        local offlineStr = self:GetOfflineLoginTimeStr(fridData.lastLoginTime)
        getglobal(BasicInfo:GetName() .. "Status"):SetText(offlineStr)
      else
        getglobal(BasicInfo:GetName() .. "Status"):SetText(GetS(4715))
      end
    else
      self:GetChildByName(BasicInfo:GetName() .. "Status"):Hide()
    end
    if genderIconStatus then
      self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):Show()
    else
      self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):Hide()
    end
    if self:GetChildByName(BasicInfo:GetName() .. "RedTag"):IsShown() then
      self:GetChildByName(BasicInfo:GetName() .. "RedTag"):Hide()
    end
    if showChatBtn then
      ChatBtn:Show()
      if tartgetUin ~= GetMiniCaptainUin() and not FriendFrame_GetIgnoreState(tartgetUin) then
        self:doUpdateRedDotMyFriendCell(ChatBtn, fridData.uin)
      else
        NewRedDotMgr:UpdateOldUI(ChatBtn, -1, 0)
      end
    else
      ChatBtn:Hide()
    end
    if homeLandStatus then
      HomeLandBtn:Show()
    else
      HomeLandBtn:Hide()
    end
    if waterStatus then
      WateringBtn:Show()
    else
      WateringBtn:Hide()
    end
    CloudArchiveListBtn:Hide()
    if homeLandStatus and not GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.Survival) and CheckIsOverseaCloudArchiveEnable() then
      local inputParam = {op_uin = tartgetUin}
      local inputUserData = {op_uin = tartgetUin}
      local judgeUin = tartgetUin
      fridUi:SetClientString(tartgetUin)
      GetInst("CloudArchiveInterface"):GetUinRoomList(inputParam, inputUserData, function(callbackData, userData)
        if tolua.isnull(fridUi) then
          return
        end
        if tostring(judgeUin) ~= fridUi:GetClientString() then
          return
        end
        if callbackData and callbackData.ret == ErrorCode.OK and callbackData.data then
          local size = 0
          for index, info in ipairs(callbackData.data) do
            if info.auth and info.auth.af == 1 and info.stat == 1 then
              size = size + 1
            end
          end
          if 0 < size then
            CloudArchiveListBtn:Show()
          else
            MiniLog("CloudArchiveInterface #callbackData.data not ok", #callbackData.data)
          end
        end
      end)
    end
    self:GetChildByName(BasicInfo:GetName() .. "Checked"):Hide()
  end
  local cloudArchiveSwitch = GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable()
  if cloudArchiveSwitch == false then
    CloudArchiveListBtn:Hide()
  end
end

function FriendMgr:UpdateInRoomStatus(fridUi, fridData, trackBtnStatus)
  local ingame_exdata = fridData.ingame_exdata
  local BasicInfo = self:GetChildByIns(fridUi, "BasicInfo")
  local TraceStatus1 = self:GetChildByIns(BasicInfo, "TraceStatus1")
  local TraceStatus2 = self:GetChildByIns(BasicInfo, "TraceStatus2")
  local PlayerCurNum = self:GetChildByIns(BasicInfo, "Num")
  local PlayerMaxNum = self:GetChildByIns(BasicInfo, "Num2")
  local NumIcon = self:GetChildByIns(BasicInfo, "NumIcon")
  local TrackBtn = self:GetChildByIns(fridUi, "TrackBtn")
  local TeamupBtn = self:GetChildByIns(fridUi, "TeamupBtn")
  local tartgetUin = fridData.uin
  local bOnline = fridData.is_online or false
  local bInteam = fridData.is_inteam or false
  if tartgetUin == GetMiniCaptainUin() then
    bOnline = true
    bInteam = false
  end
  if ingame_exdata and next(ingame_exdata) and ingame_exdata.isCloudArchive then
    TrackBtn:Hide()
    local ouin, orid = getRoomUinAndRoomID(ingame_exdata.roomID)
    local friendIsTheOwnner = false
    if fridData.uin == ouin then
      friendIsTheOwnner = true
    end
    if ingame_exdata.auth_af ~= 1 and ingame_exdata.auth_awl ~= 1 then
      return
    else
      if ingame_exdata.auth_af == 1 and ingame_exdata.auth_awl ~= 1 then
        local ouin, orid = getRoomUinAndRoomID(ingame_exdata.roomID)
        if friendIsTheOwnner then
        else
          return
        end
      else
      end
    end
  end
  if trackBtnStatus then
    TraceStatus1:Show()
    TraceStatus2:Show()
    TraceStatus1:SetTextColor(101, 116, 118)
    TraceStatus2:SetTextColor(101, 116, 118)
    if ingame_exdata and next(ingame_exdata) and ingame_exdata.canFriendTrace and not friend_getInGarden(fridData) then
      PlayerCurNum:Show()
      PlayerMaxNum:Show()
      NumIcon:Show()
      TrackBtn:Show()
      if not isAbroadEvn() then
        self:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "Card", "view")
      end
      if ingame_exdata.roomlabel then
        TraceStatus1:SetPoint("topleft", BasicInfo:GetName(), "topleft", 460, 15)
        TraceStatus2:SetPoint("bottomleft", BasicInfo:GetName(), "bottomleft", 460, -48)
        if not ingame_exdata.roomname or ingame_exdata.roomname == "" then
          local roomId = ingame_exdata.roomID or ""
          if string.len(roomId) >= 36 then
            roomId = string.sub(roomId, 1, 10)
          end
          local igData = GetFriendDataByUin(tonumber(roomId))
          if igData and igData.ingame_exdata then
            TraceStatus2:SetText(igData.ingame_exdata.roomname or "")
            self:SetRoomLabel(TraceStatus1, igData.ingame_exdata.roomlabel)
          end
        else
          if ingame_exdata.isSocialHallRoom then
            TraceStatus2:SetText("")
            TraceStatus2:SetPoint("bottomleft", BasicInfo:GetName(), "bottomleft", 460, -63)
            TraceStatus1:SetPoint("topleft", BasicInfo:GetName(), "topleft", 460, 30)
          else
            TraceStatus2:SetText(ingame_exdata.roomname or "")
          end
          local gameLabel = tonumber(ingame_exdata.roomlabel) or 0
          if gameLabel == 0 then
            gameLabel = GetLabel2Owtype(ingame_exdata.roomtype or 0)
          end
          self:SetRoomLabel(TraceStatus1, gameLabel)
        end
        local maxNum = ingame_exdata.maxPlayerNum
        local curNum = ingame_exdata.curPlayer or 1
        PlayerMaxNum:SetText("/" .. maxNum)
        PlayerMaxNum:SetWidth(10 <= maxNum and 30 or 20)
        PlayerCurNum:SetWidth(10 <= curNum and 20 or 10)
        if maxNum == curNum then
          PlayerCurNum:SetTextColor(255, 0, 0)
          PlayerCurNum:SetText(curNum)
        else
          local roomLocked = GetRoomLocked(ingame_exdata.roomID)
          if roomLocked and 0 < #roomLocked then
            local uinlist = utils.split(roomLocked.uinlist, ",")
            curNum = #uinlist
          end
          PlayerCurNum:SetTextColor(1, 194, 16)
          PlayerCurNum:SetText(curNum)
        end
      else
        TraceStatus1:SetText(GetS(1112919))
        TraceStatus1:SetPoint("left", BasicInfo:GetName(), "left", 460, 0)
        TraceStatus2:Hide()
        PlayerCurNum:Hide()
        PlayerMaxNum:Hide()
        NumIcon:Hide()
      end
      if ingame_exdata.isSocialHallRoom then
        TraceStatus1:SetText(GetS(28850))
      end
    elseif fridData and fridData.ingame_exdata and fridData.ingame_exdata.teamMode then
      TraceStatus1:SetText(GetS(111366))
      TraceStatus1:SetPoint("left", BasicInfo:GetName(), "left", 460, 0)
      TraceStatus2:SetPoint("left", BasicInfo:GetName(), "left", 460, 0)
      TraceStatus2:Hide()
      PlayerCurNum:Hide()
      PlayerMaxNum:Hide()
      NumIcon:Hide()
    else
      TraceStatus1:SetText(GetS(1112918))
      TraceStatus1:SetPoint("left", BasicInfo:GetName(), "left", 460, 0)
      TraceStatus2:Hide()
      PlayerCurNum:Hide()
      PlayerMaxNum:Hide()
      NumIcon:Hide()
    end
  elseif bOnline and tartgetUin ~= GetMiniCaptainUin() then
    self:ShowOrHide(TeamupBtn, true)
    TeamupBtn:Enable(false)
    self:ShowOrHide(TraceStatus1, true)
    self:ShowOrHide(TraceStatus2, true)
    TraceStatus1:SetTextColor(101, 116, 118)
    TraceStatus2:SetTextColor(101, 116, 118)
    local enterIcon = getglobal(TeamupBtn:GetName() .. "BkgEnter")
    local teamupIcon = getglobal(TeamupBtn:GetName() .. "BkgTeamup")
    local tickText = getglobal(TeamupBtn:GetName() .. "TickText")
    enterIcon:Hide()
    teamupIcon:Hide()
    tickText:Hide()
    if bInteam then
      if fridData and fridData.inteam_exdata and type(fridData.inteam_exdata) == "table" and fridData.inteam_exdata.isPublicTeam then
        local teamName = fridData.inteam_exdata.teamName or ""
        local curMembersNum = tonumber(fridData.inteam_exdata.curMembersNum) or 1
        local teamNum = tonumber(fridData.inteam_exdata.teamNum) or 4
        local teamDesc = teamName .. "(" .. curMembersNum .. "/" .. teamNum .. ")"
        local bolDisableTeamupBtn = false
        local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
        if myVer ~= math.floor(fridData.clt_ver / 256) then
          bolDisableTeamupBtn = true
        end
        if teamNum == curMembersNum then
          bolDisableTeamupBtn = true
        end
        if bolDisableTeamupBtn == true then
          TeamupBtn:SetGray(true)
          TraceStatus1:SetPoint("left", BasicInfo:GetName(), "left", 460, 0)
          TraceStatus1:SetText(GetS(111368))
          TraceStatus2:Hide()
        else
          TraceStatus1:SetPoint("topleft", BasicInfo:GetName(), "topleft", 460, 28)
          TraceStatus1:SetText(GetS(26059))
          TraceStatus2:SetPoint("bottomleft", BasicInfo:GetName(), "bottomleft", 460, -28)
          TraceStatus2:SetText(teamDesc)
        end
        enterIcon:Show()
      else
        TeamupBtn:Hide()
        TraceStatus1:SetPoint("left", BasicInfo:GetName(), "left", 460, 0)
        TraceStatus1:SetText(GetS(111366))
        TraceStatus2:Hide()
      end
    else
      TraceStatus1:SetPoint("left", BasicInfo:GetName(), "left", 460, 0)
      TraceStatus2:Hide()
      local bolDisableInviteBtn = false
      local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
      if myVer ~= math.floor(fridData.clt_ver / 256) then
        bolDisableInviteBtn = true
      end
      if bolDisableInviteBtn == true then
        teamupIcon:Show()
        TeamupBtn:SetGray(true)
        TraceStatus1:SetText(GetS(111369))
      else
        local leftTime = self:GetFriendInviteCountDownTimeByUin(tartgetUin)
        if leftTime and 0 < leftTime then
          TeamupBtn:Disable(true)
          TraceStatus1:SetText(GetS(111365))
          tickText:Show()
          tickText:SetText(leftTime)
        else
          TraceStatus1:SetText(GetS(111364))
          teamupIcon:Show()
        end
      end
    end
  end
end

function FriendMgr:SetRoomLabel(TraceStatus1, gameLabel)
  SetRoomTag(nil, TraceStatus1, gameLabel)
  local tempText = TraceStatus1:GetText()
  tempText = string.format(GetS(1112920), tempText)
  TraceStatus1:SetText(tempText)
end

function FriendMgr:CheckBtnTraceStateCondition(ingameExdata)
  local defStateType = self.define.defineBtnTraceStateType
  local cur = ingameExdata.curPlayerNum or 1
  local max = ingameExdata.maxPlayerNum or 1
  if ClientCurGame and ClientCurGame:isInGame() and RoomInteractiveData:IsSocialHallRoom() == false then
    return self.define.defineBtnTraceStateType.inGame, GetS(111360), GetS(111358)
  end
  if "table" ~= type(ingameExdata) then
    return self.define.defineBtnTraceStateType.single, GetS(1112918), GetS(1112918)
  end
  local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
  local diffResult = FriendMgr:DiffTwoVersionFunc(myVer, ingameExdata.roomHostClientVer)
  if diffResult ~= 0 then
    return self.define.defineBtnTraceStateType.diffVersion, GetS(111359), GetS(diffResult)
  end
  if ingameExdata.teamMode then
    return self.define.defineBtnTraceStateType.inTeamGame, GetS(111366), GetS(111366)
  elseif ingameExdata.bolJoinWhenPlaying == false then
    return self.define.defineBtnTraceStateType.fobridenJoinInPlaying, GetS(111360), GetS(111355)
  elseif ingameExdata.bolSettlement then
    return self.define.defineBtnTraceStateType.forbidenInSettle, GetS(111360), GetS(111354)
  elseif ingameExdata.canFriendTrace == false and 1 < max then
    return self.define.defineBtnTraceStateType.forbidenTrack, GetS(1112940), GetS(1112940)
  elseif cur >= max then
    return self.define.defineBtnTraceStateType.forbidenFullRoom, GetS(111360), GetS(111353)
  else
    return self.define.defineBtnTraceStateType.normal, "", ""
  end
end

function FriendMgr:ParseFriendTrackInfo(uin)
  local roomTrackInfo = {
    inRoom = false,
    trackSupport = false,
    trackCondition = false,
    trackState = nil,
    confirmStep = nil,
    isSocial = false,
    contentDesc = "",
    tips = "",
    roomContent = {
      id = "",
      name = "",
      lable = "",
      cur = 1,
      max = 1
    }
  }
  local trackState, confirmStep, ingameExdata = FriendTraceMgr:GetFridTrackState(uin)
  if ingameExdata then
    if trackState == FriendTraceMgr.define.trackType.Confirm and confirmStep == FriendTraceMgr.define.traceConfirmStep.Allow then
      roomTrackInfo.inRoom = true
      roomTrackInfo.trackSupport = true
      roomTrackInfo.trackState = trackState
      roomTrackInfo.confirmStep = confirmStep
      roomTrackInfo.roomContent.id = ingame_exdata.roomID
      local btnTraceState, contentTxt, contentTip = FriendMgr:CheckBtnTraceStateCondition(ingameExdata)
      if btnTraceState == FriendMgr.define.defineBtnTraceStateType.normal then
        roomTrackInfo.trackCondition = true
      elseif btnTraceState == define.defineBtnTraceStateType.inGame then
        roomTrackInfo.contentDesc = contentTxt
        roomTrackInfo.tips = contentTip
      else
        roomTrackInfo.tips = contentTip
      end
      roomTrackInfo.roomContent.cur = ingameExdata.maxPlayerNum or 1
      roomTrackInfo.roomContent.max = ingameExdata.curPlayerNum or 1
      if ingameExdata.roomname then
        roomTrackInfo.roomContent.name = ingameExdata.roomname
      end
      if ingameExdata.isSocialHallRoom then
        roomTrackInfo.roomContent.name = GetS(28850)
        roomTrackInfo.isSocial = true
      end
      if ingameExdata.roomlabel then
        local labelStr = GetInst("MapKindMgr"):GetKindName(tonumber(ingameExdata.roomlabel) or 0, GetLabel2Owtype(ingameExdata.roomtype or 0))
        if labelStr then
          roomTrackInfo.roomContent.lable = string.format(GetS(1112920), labelStr or "")
        else
          roomTrackInfo.roomContent.lable = GetS(1112919)
        end
      else
        roomTrackInfo.roomContent.lable = GetS(1112919)
      end
    elseif trackState == FriendTraceMgr.define.trackType.SingleGame then
      roomTrackInfo.inRoom = true
      roomTrackInfo.trackSupport = false
      roomTrackInfo.contentDesc = GetS(1112918)
    elseif trackState == FriendTraceMgr.define.trackType.Forbidden then
      roomTrackInfo.inRoom = true
      roomTrackInfo.trackSupport = false
      roomTrackInfo.contentDesc = GetS(1112940)
    elseif trackState == FriendTraceMgr.define.trackType.InTeamGame then
      roomTrackInfo.inRoom = true
      roomTrackInfo.trackSupport = false
      roomTrackInfo.contentDesc = GetS(111366)
    else
      roomTrackInfo.inRoom = false
    end
  end
  local teamTrackInfo = {
    inTeam = false,
    trackCondition = false,
    contentDesc = "",
    tips = "",
    teamContent = {
      name = "",
      cur = 1,
      max = 1
    }
  }
  local fridData = GetFriendDataByUin(uin)
  if fridData and fridData.is_inteam and fridData.inteam_exdata and type(fridData.inteam_exdata) == "table" and fridData.inteam_exdata.isPublicTeam then
    teamTrackInfo.inTeam = true
    teamTrackInfo.teamContent.name = fridData.inteam_exdata.teamName or ""
    teamTrackInfo.teamContent.cur = tonumber(fridData.inteam_exdata.curMembersNum) or 1
    teamTrackInfo.teamContent.max = tonumber(fridData.inteam_exdata.teamNum) or 4
    local myVer = math.floor(GetClientInfo():clientVersion() / 256)
    local friendVer = math.floor(fridData.clt_ver / 256)
    local diffResult = FriendMgr:DiffTwoVersionFunc(myVer, friendVer)
    teamTrackInfo.trackCondition = true
    if diffResult ~= 0 then
      teamTrackInfo.trackCondition = false
      teamTrackInfo.contentDesc = GetS(111359)
      teamTrackInfo.tips = GetS(diffResult)
    elseif teamTrackInfo.teamContent.cur >= teamTrackInfo.teamContent.max then
      teamTrackInfo.trackCondition = false
      teamTrackInfo.contentDesc = GetS(111360)
      teamTrackInfo.tips = GetS(111353)
    elseif roomTrackInfo.inRoom and not roomTrackInfo.isSocial then
      teamTrackInfo.trackCondition = false
      teamTrackInfo.contentDesc = GetS(111366)
      teamTrackInfo.tips = GetS(111362)
    end
  end
  return roomTrackInfo, teamTrackInfo
end

function FriendMgr:UpdateGroupItem(cell, groupData)
  local groupui = cell
  groupui:SetClientString(tostring(groupData.groupid))
  local ChatBtn = self:GetChildByIns(groupui, "ChatBtn")
  local Apply = self:GetChildByIns(groupui, "Apply")
  ChatBtn:Hide()
  Apply:Hide()
  if groupData and groupData.apply_num then
    self:UpdateApplyItem(FriendMgr.DlgType_MyGroups, Apply, groupData)
    Apply:Show()
    return
  end
  ChatBtn:Show()
  local BasicInfo = self:GetChildByIns(groupui, "BasicInfo")
  local ChatBtn = self:GetChildByIns(groupui, "ChatBtn")
  self:GetChildByName(BasicInfo:GetName() .. "Name"):Show()
  self:GetChildByName(BasicInfo:GetName() .. "Number"):Show()
  self:GetChildByName(BasicInfo:GetName() .. "Head"):Show()
  self:GetChildByName(BasicInfo:GetName() .. "Name"):SetText(ReplaceFilterString(groupData.groupname), 73, 70, 63)
  self:GetChildByName(BasicInfo:GetName() .. "Number"):SetText("#c01C210" .. #groupData.members .. "/" .. Max_Group_Member_Number)
  self:GetChildByName(BasicInfo:GetName() .. "Checked"):Hide()
  local lordindex = self:findGroupLordIndex(groupData)
  if lordindex == 0 then
    if groupui:IsShown() then
      groupui:Hide()
    end
  else
    if not groupui:IsShown() then
      groupui:Show()
    end
    local headiconPath = GetGroupIconPath(groupData)
    if headiconPath then
      self:GetChildByName(BasicInfo:GetName() .. "HeadIcon"):SetTexture(headiconPath)
    end
    if groupData.ignoreAll then
      self:GetChildByName(ChatBtn:GetName() .. "IgnoreIcon"):Show()
    else
      self:GetChildByName(ChatBtn:GetName() .. "IgnoreIcon"):Hide()
    end
    if groupData.top == 1 then
      self:GetChildByName(BasicInfo:GetName() .. "TopTagBkg"):Show()
      self:GetChildByName(BasicInfo:GetName() .. "TopTagIcon"):Show()
    else
      self:GetChildByName(BasicInfo:GetName() .. "TopTagBkg"):Hide()
      self:GetChildByName(BasicInfo:GetName() .. "TopTagIcon"):Hide()
    end
  end
  self.data.mGroupChatCell[groupData.groupid] = cell
  local redDot_groupAccept = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.FriendGroupAccept, groupData.groupid)
  local redDot_groupChat = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.FriendGroupChat, groupData.groupid)
  local totalRedDot = redDot_groupAccept.redDotNum + redDot_groupChat.redDotNum
  NewRedDotMgr:UpdateOldUI(ChatBtn, redDot_groupChat.redDotType, totalRedDot)
  LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\152\190\231\164\186\231\186\162\231\130\185=", totalRedDot, ",accept=", redDot_groupAccept.redDotNum, ",chat=", redDot_groupChat.redDotNum)
end

function FriendMgr:UpdateMyGroupCell(groupId)
  if not getglobal("FriendFrame") or not getglobal("FriendFrame"):IsShown() then
    return
  end
  local cell = self.data.mGroupChatCell[groupId]
  if not cell then
    return
  end
  local chatBtn = self:GetChildByIns(cell, "ChatBtn")
  if not chatBtn then
    return
  end
  local redDotData = NewRedDotMgr:GetMergeRedDotItemData(NewRedDotConst.E_MergeDataType.FriendMyGroup)
  LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\229\136\183\230\150\176\231\186\162\231\130\185 groupId=", groupId, ",num=", redDotData.redDotNum, ",from UpdateMyGroupCell")
  NewRedDotMgr:UpdateOldUI(chatBtn, redDotData.redDotType, redDotData.redDotNum)
end

function FriendMgr:findGroupLordIndex(groupData)
  if groupData and groupData.members then
    for i = 1, #groupData.members do
      if groupData.lord == tonumber(groupData.members[i]) then
        return i
      end
    end
  end
  return 0
end

function FriendMgr:UpdatePlaymateItem(cell, playmateData)
  self:UpdateFriendCommonItem(cell, playmateData)
  local itemName = cell:GetName()
  local targetUin = playmateData.uin or 0
  cell:SetClientString(tostring(targetUin))
  local BasicInfo = self:GetChildByIns(cell, "BasicInfo")
  local usingNewVersion = friendservice.UserVersionList[targetUin] == 2
  G_VipNamePreFixEntrency(self:GetChildByName(BasicInfo:GetName() .. "Name"), playmateData.uin, ReplaceFilterString(playmateData.name), {
    r = 73,
    g = 70,
    b = 63
  })
  self:GetChildByName(BasicInfo:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(playmateData.uin or 0)))
  local roomName
  if playmateData.l_recentInfo and playmateData.l_recentInfo.roomName then
    roomName = playmateData.l_recentInfo.roomName
  end
  if roomName then
    if usingNewVersion then
      self:GetChildByName(BasicInfo:GetName() .. "Status"):SetText(GetS(110110, roomName))
    else
      self:GetChildByName(BasicInfo:GetName() .. "Status"):SetText(GetS(9321, roomName))
    end
  else
    self:GetChildByName(BasicInfo:GetName() .. "Status"):SetText("\228\185\139\229\137\141\228\184\142\228\189\160\228\184\128\232\181\183\231\142\169\232\128\141")
  end
  local gender = playmateData.gender or 0
  if gender == 1 then
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetSize(25, 25)
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_male")
  elseif gender == 2 then
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetSize(25, 25)
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_female")
  else
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetSize(28, 10)
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_sex")
  end
  local headUI = BasicInfo:GetName() .. "Head"
  UpdateFriendHeadButton(headUI, playmateData)
  local inviteBtn = self:GetChildByName(itemName .. "InviteBtn")
  local gotoDownloadBtn = self:GetChildByName(itemName .. "GotoDownloadBtn")
  if usingNewVersion then
    inviteBtn:Hide()
    gotoDownloadBtn:Show()
    self:ReportFriendStandData("FRIEND_RECENTLY_CONTENT", "Update", "view", {standby3 = targetUin})
  else
    inviteBtn:Show()
    gotoDownloadBtn:Hide()
  end
  self:GetChildByName(itemName):Show()
end

function FriendMgr:UpdateNearbyFriendItem(cell, fridData)
  local fridUi = cell
  self:UpdateFriendCommonItem(fridUi, fridData)
  fridUi:SetClientString(tostring(fridData.uin))
  UpdateFriendEntry(fridUi, fridData)
  local distance = fridData.distance or 9999
  if distance <= 100 then
    self:GetChildByName(fridUi:GetName() .. "ContDistance"):SetText(GetS(5226, 100))
  elseif distance <= 500 then
    self:GetChildByName(fridUi:GetName() .. "ContDistance"):SetText(GetS(5226, 500))
  elseif distance <= 1000 then
    self:GetChildByName(fridUi:GetName() .. "ContDistance"):SetText(GetS(5226, "1k"))
  elseif distance <= 5000 then
    self:GetChildByName(fridUi:GetName() .. "ContDistance"):SetText(GetS(5226, "5k"))
  elseif distance <= 10000 then
    self:GetChildByName(fridUi:GetName() .. "ContDistance"):SetText(GetS(5226, "10k"))
  else
    self:GetChildByName(fridUi:GetName() .. "ContDistance"):SetText(GetS(5227, "10k"))
  end
  local BasicInfo = self:GetChildByIns(fridUi, "BasicInfo")
  self:GetChildByName(BasicInfo:GetName() .. "Status"):Hide()
  self:GetChildByName(BasicInfo:GetName() .. "Checked"):Hide()
end

function FriendMgr:UpdateFollowingFriendItem(cell, fridData)
  local fridUi = cell
  self:UpdateFriendCommonItem(fridUi, fridData)
  fridUi:SetClientString(tostring(fridData.uin))
  local BasicInfo = self:GetChildByIns(fridUi, "BasicInfo")
  self:GetChildByName(BasicInfo:GetName() .. "Status"):Hide()
  self:GetChildByName(BasicInfo:GetName() .. "Checked"):Hide()
  local ActionBtn = self:GetChildByIns(fridUi, "ActionBtn")
  local ActionText = self:GetChildByIns(ActionBtn, "Text")
  local Normal = self:GetChildByIns(ActionBtn, "Normal")
  local PushedBG = self:GetChildByIns(ActionBtn, "PushedBG")
  Normal:SetTextureTemplate("TemplateBkg88")
  PushedBG:SetTextureTemplate("TemplateBkg88")
  UpdateFriendEntry(fridUi, fridData, {n_bcolor = false})
  if fridData.relation.is_toattention and fridData.relation.is_beattention then
    ActionText:SetText(GetS(1112909))
  elseif fridData.relation.is_toattention then
    ActionText:SetText(GetS(25238))
  else
    Normal:SetTextureTemplate("TemplateBkg15")
    PushedBG:SetTextureTemplate("TemplateBkg15")
    ActionText:SetText(GetS(4738))
  end
end

function FriendMgr:FollowingPlayerEntryTemplateActionBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local uin = self:GetItemStringID(parentFrame)
  local fridData = self:GetDataWithID(FriendMgr.DlgType_FollowingPlayers, uin)
  if fridData == nil then
    return
  end
  local tags = self:GetFollowingTag()
  tags.ActionUin = uin
  self:SetFollowingTag(tags)
  local bCanReqFollow = false
  if fridData.relation.is_toattention and fridData.relation.is_beattention then
  elseif fridData.relation.is_toattention then
  else
    bCanReqFollow = true
  end
  local standby1 = 1
  if not bCanReqFollow then
    standby1 = 1
    self:CustomMessageBox(string.format(GetS(1112912), ReplaceFilterString(fridData.name)), GetS(3018), GetS(1112913), nil, function()
      ReqFollowPlayer(uin, false, {bLockView = true})
    end)
  else
    standby1 = 2
    ReqFollowPlayer(uin, true)
  end
  self:ReportFriendStandData("FRIEND_FOLLOW_CONTENT", "Operation", "click", {standby1 = standby1, standby3 = uin})
end

function FriendMgr:UpdateBlackItem(cell, blackData)
  cell:SetClientString(tostring(blackData.uin))
  self:UpdateFriendCommonItem(cell, blackData)
  local BasicInfo = self:GetChildByIns(cell, "BasicInfo")
  G_VipNamePreFixEntrency(self:GetChildByName(BasicInfo:GetName() .. "Name"), blackData.uin, ReplaceFilterString(blackData.name), {
    r = 73,
    g = 70,
    b = 63
  })
  self:GetChildByName(BasicInfo:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(blackData.uin or 0)))
  if blackData.is_online then
    if blackData.is_ingame then
      self:GetChildByName(BasicInfo:GetName() .. "Status"):SetText(GetS(4711))
    else
      self:GetChildByName(BasicInfo:GetName() .. "Status"):SetText(GetS(4715))
    end
  else
    self:GetChildByName(BasicInfo:GetName() .. "Status"):SetText(GetS(4716))
  end
  local gender = blackData.gender or 0
  if gender == 1 then
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetSize(25, 25)
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_male")
  elseif gender == 2 then
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetSize(25, 25)
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_female")
  else
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetSize(28, 10)
    self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_sex")
  end
  local headUI = BasicInfo:GetName() .. "Head"
  UpdateFriendHeadButton(headUI, blackData)
end

function FriendMgr:UpdateAddApplyItem(cell, data)
  local bFriend = false
  if data.GroupName or data.group_name then
    self:UpdateAddApplyGroupItem(cell, data)
  else
    self:UpdateAddApplyFriendItem(cell, data)
    bFriend = true
  end
  return bFriend
end

function FriendMgr:UpdateAddApplyFriendItem(cell, data)
  local fridUi = cell
  local fridData = data
  local targetUin = fridData.uin or 0
  fridUi:SetClientString(tostring(targetUin))
  local BasicInfo = self:GetChildByIns(fridUi, "BasicInfo")
  self:GetChildByName(BasicInfo:GetName() .. "Status"):Hide()
  local inviteName = self:GetChildByName(BasicInfo:GetName() .. "GroupEntryText")
  local groupName = self:GetChildByName(BasicInfo:GetName() .. "GroupName")
  local hostName = self:GetChildByName(BasicInfo:GetName() .. "GroupInviteName")
  inviteName:Hide()
  groupName:Hide()
  hostName:Hide()
  self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):Show()
  self:GetChildByName(BasicInfo:GetName() .. "Status"):Show()
  self:GetChildByName(BasicInfo:GetName() .. "Uin"):Show()
  self:GetChildByName(BasicInfo:GetName() .. "Name"):Show()
  local yesBtn = self:GetChildByName(fridUi:GetName() .. "YesBtn")
  local noBtn = self:GetChildByName(fridUi:GetName() .. "NoBtn")
  yesBtn:Show()
  yesBtn:SetPoint("RIGHT", fridUi:GetName(), "RIGHT", -27, 0)
  noBtn:Show()
  noBtn:SetPoint("RIGHT", fridUi:GetName(), "RIGHT", -95, 0)
  UpdateFriendEntry(fridUi, fridData, {n_bcolor = false})
  self:GetChildByName(BasicInfo:GetName() .. "Status"):Hide()
  standReportEvent("3101", "FRIENDAPPLY_FRIEND", "User_id", "view", {
    standby3 = data.uin
  })
end

function FriendMgr:UpdateAddApplyGroupItem(cell, data)
  local groupUi = cell
  local groupData = data
  local BasicInfo = self:GetChildByIns(groupUi, "BasicInfo")
  local inviteName = self:GetChildByName(BasicInfo:GetName() .. "GroupEntryText")
  local groupName = self:GetChildByName(BasicInfo:GetName() .. "GroupName")
  local hostName = self:GetChildByName(BasicInfo:GetName() .. "GroupInviteName")
  local yesBtn = self:GetChildByName(groupUi:GetName() .. "YesBtn")
  local noBtn = self:GetChildByName(groupUi:GetName() .. "NoBtn")
  local headIcon = self:GetChildByName(BasicInfo:GetName() .. "HeadIcon")
  local groupNameText = groupData.GroupName or groupData.group_name
  groupNameText = ReplaceFilterString(groupNameText or "")
  if groupData.Type and groupData.Type == "KickGroup" then
    groupUi:SetClientString("123456")
    inviteName:SetText(GetS(31014, groupNameText))
    inviteName:Show()
    groupName:Hide()
    hostName:Hide()
    yesBtn:Hide()
    noBtn:Show()
    noBtn:SetPoint("RIGHT", groupUi:GetName(), "RIGHT", -27, 0)
  elseif groupData.Type and groupData.Type == "DissolveGroup" then
    groupUi:SetClientString("123456")
    inviteName:SetText(GetS(31015, groupNameText))
    inviteName:Show()
    groupName:Hide()
    hostName:Hide()
    yesBtn:Hide()
    noBtn:Show()
    noBtn:SetPoint("RIGHT", groupUi:GetName(), "RIGHT", -27, 0)
  else
    groupUi:SetClientString(tostring(groupData.GroupID))
    inviteName:Show()
    groupName:Show()
    hostName:Show()
    if groupData.Invitor then
      local memberData = GetGroupMemberData(groupData.Invitor)
      print("UpdateGroupApplyList2", memberData)
      if memberData then
        inviteName:SetText(GetS(31012, ReplaceFilterString(memberData.name), groupData.Invitor))
      else
        inviteName:Hide()
      end
    end
    if groupData.MemberNum and groupNameText then
      groupName:SetText(GetS(31011, groupNameText, groupData.MemberNum))
    end
    if groupData.Creator then
      local memberData = GetGroupMemberData(groupData.Creator)
      print("UpdateGroupApplyList3", memberData)
      if memberData then
        hostName:SetText(GetS(31013, ReplaceFilterString(memberData.name), groupData.Creator))
      else
        hostName:Hide()
      end
    end
    yesBtn:Show()
    yesBtn:SetPoint("RIGHT", groupUi:GetName(), "RIGHT", -27, 0)
    noBtn:Show()
    noBtn:SetPoint("RIGHT", groupUi:GetName(), "RIGHT", -95, 0)
  end
  local headiconPath = IDTypeGetGroupIconPath(groupData.IconId, groupData.IconType)
  if headiconPath then
    headIcon:SetTexture(headiconPath, true)
  end
  self:GetChildByName(BasicInfo:GetName() .. "GenderIcon"):Hide()
  self:GetChildByName(BasicInfo:GetName() .. "Status"):Hide()
  self:GetChildByName(BasicInfo:GetName() .. "Uin"):Hide()
  self:GetChildByName(BasicInfo:GetName() .. "Name"):Hide()
  standReportEvent("3101", "FRIENDAPPLY_GROUP", "Group_id", "view", {
    standby3 = data.GroupName
  })
end

function FriendMgr:UpdateQQAuthItem(cell, authData)
  local ui = cell
  local t_data = authData.msg
  local BasicInfo = self:GetChildByIns(ui, "BasicInfo")
  local nameUi = self:GetChildByName(BasicInfo:GetName() .. "Name")
  local uinUi = self:GetChildByName(BasicInfo:GetName() .. "Uin")
  local targetUin = getShortUin(t_data.uin or 0)
  ui:SetClientString(tostring(targetUin))
  uinUi:SetText(GetS(4714, targetUin))
  nameUi:SetText(t_data.nickName or "")
  GetProductionPageIntroduce(t_data.uin, RespPersonalMsgByQQAuthorize, BasicInfo:GetName())
end

function FriendMgr:UpdateSearchFriendGroup(cell, data)
  local fridUi = cell
  local clientStringIds = {}
  local fridUiLeft = self:GetChildByName(fridUi:GetName() .. "Left")
  if data[1] then
    fridUiLeft:Show()
    self:UpdateSearchFriendItem(fridUiLeft, data[1])
    clientStringIds[#clientStringIds + 1] = self:GetItemStringID(fridUiLeft)
  else
    fridUiLeft:Hide()
  end
  local fridUiRight = self:GetChildByName(fridUi:GetName() .. "Right")
  if data[2] then
    fridUiRight:Show()
    self:UpdateSearchFriendItem(fridUiRight, data[2])
    clientStringIds[#clientStringIds + 1] = self:GetItemStringID(fridUiRight)
  else
    fridUiRight:Hide()
  end
  return clientStringIds
end

function FriendMgr:UpdateSearchFriendItem(fridUi, data)
  local name = self:GetChildByName(fridUi:GetName() .. "Name")
  local uin = self:GetChildByName(fridUi:GetName() .. "Uin")
  local addFriend = self:GetChildByName(fridUi:GetName() .. "AddFriend")
  local applyedFriend = self:GetChildByName(fridUi:GetName() .. "ApplyedFriend")
  local chatBtn = self:GetChildByName(fridUi:GetName() .. "ChatBtn")
  local originUin = data.uin
  local targetUin = getShortUin(originUin or 0)
  fridUi:SetClientString(tostring(originUin))
  uin:SetText(GetS(4714, targetUin))
  name:SetText(ReplaceFilterString(data.name or ""))
  addFriend:Hide()
  applyedFriend:Hide()
  chatBtn:Hide()
  if data.name ~= self:GetNullName() and originUin ~= AccountManager:getUin() then
    if data.relation.is_toapply then
      addFriend:Hide()
      applyedFriend:Show()
    elseif not IsMyFriend(originUin) then
      addFriend:Show()
      applyedFriend:Hide()
    else
      addFriend:Hide()
      applyedFriend:Hide()
    end
  end
  if IsMyFriend(originUin) then
    chatBtn:Show()
    if originUin ~= GetMiniCaptainUin() and not FriendFrame_GetIgnoreState(originUin) then
      self:doUpdateRedDotMyFriendCell(chatBtn, data.uin)
    else
      NewRedDotMgr:UpdateOldUI(chatBtn, -1, 0)
      LogRedDot("\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\232\191\183\228\189\160\233\152\159\233\149\191\229\146\140\229\177\143\232\148\189\229\165\189\229\143\139\228\184\141\230\152\190\231\164\186\231\186\162\231\130\1851")
    end
  end
  local headUI = fridUi:GetName() .. "Head"
  UpdateFriendHeadButton(headUI, data)
end

function FriendMgr:FriendFrameTabsSearchEdit_OnFocusLost()
  local searchText = self:GetChildByName("FriendFrameTabsSearchEdit"):GetText()
  self:StartSearchLocalData(FriendMgr.DlgType_MyFriends, searchText)
end

function FriendMgr:FriendFrameTabsSearchEdit_OnEnterPressed()
  local searchText = self:GetChildByName("FriendFrameTabsSearchEdit"):GetText()
  self:StartSearchLocalData(FriendMgr.DlgType_MyFriends, searchText)
end

function FriendMgr:FriendFrameTabsSearchBtn_OnClick()
  local searchText = self:GetChildByName("FriendFrameTabsSearchEdit"):GetText()
  self:StartSearchLocalData(FriendMgr.DlgType_MyFriends, searchText)
end

function FriendMgr:StartSearchLocalData(dlgType, searchText)
  self:Log("StartSearchLocalData dlgType", dlgType)
  self:ReportFriendStandData("FRIEND_TOP", "SearchFriend", "click")
  searchText = NewAccountHelper:StringStrim(searchText)
  print("StartSearchLocalData searchText", searchText)
  local resultDatas = {}
  if not searchText or searchText == "" then
    resultDatas = self:GetOriginDataWithType(dlgType)
  else
    local listData = self:GetOriginDataWithType(dlgType)
    for index = 1, #listData do
      if string.match(listData[index].name, searchText) then
        resultDatas[#resultDatas + 1] = listData[index]
      elseif listData[index].uin > 0 and string.match(listData[index].uin, searchText) then
        resultDatas[#resultDatas + 1] = listData[index]
      end
    end
  end
  self:SetDataWithType(dlgType, resultDatas)
  self:RefreshListView(dlgType, {area_refresh = false})
  SetMyFriendGo2TopBtnState(true)
  local count = #resultDatas
  self:RefreshListEmptyView(dlgType, count <= 0)
end

function FriendMgr:RefreshAllStatusBtn_OnClick()
  self:ReportFriendStandData("FRIEND_TOP", "Refresh", "click")
  if not self:CheckRefreshLimit(1, 10, GetS(170129)) then
    return
  end
  ShowNoTransparentLoadLoop()
  local dlgType, _ = self:GetCurTabDefine()
  local datas = self:GetDataWithType(dlgType)
  local rowNum = self:GetListViewColNum(dlgType)
  self:GetFriendBaseInfo(datas, rowNum)
  self:RefreshListView(dlgType)
  local count = #datas
  self:RefreshListEmptyView(dlgType, count <= 0)
  HideNoTransparentLoadLoop()
end

function FriendMgr:GetFriendBaseInfo(datas, rowNum)
  local uins = self:GetUinsWithDatas(datas)
  local code, ret = friendservice:searchBatchFriends(uins, true)
  self:Log("GetFriendBaseInfo code", code)
  if code == ErrorCode.OK then
    local resultDatas = self:ParseSearchFriendData(ret, rowNum, true)
    local bResult, _ = self:UpdateDatas(datas, resultDatas)
    self:Log("GetFriendBaseInfo bResult", bResult)
  end
end

function FriendMgr:MyFriendEntryTemplateCloudArchiveListBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local uin = self:GetItemStringID(this:GetParentFrame())
  standReportEvent("31", "FRIEND_FRIEND_CONTENT", "CloudSaveButton", "click", {standby3 = uin})
  local dlgTabID = parentFrame:GetClientID()
  local dlgType = self:GetDlgTypeWithTabID(dlgTabID)
  local fridData, index = self:GetDataWithID(self.DlgType_MyFriends, uin)
  local nickName = ""
  if fridData and fridData.name then
    nickName = fridData.name
  end
  UIPackage:addPackage("miniui/miniworld/common_universe")
  UIPackage:addPackage("miniui/miniworld/guideu1")
  GetInst("MiniUIManager"):OpenUI("FriendCloudArchive", "miniui/miniworld/CloudArchive", "FriendCloudArchiveAutoGen", {
    friendUin = uin,
    friendNickname = nickName,
    frameLevel = 2000
  })
end

function FriendMgr:MyFriendEntryTemplateHomeLandBtn_OnClick()
  setReportParamsCache("31", "FRIEND_FRIEND_CONTENT", "MiniHome", g_stat_game_src.friend_to_home)
  local uin = self:GetItemStringID(this:GetParentFrame())
  self:GoHomeLand(uin)
  local mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwnDefine().otherMap
  local gameNetType = GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singleMode
  local gameMapMode = GetInst("ReportGameDataManager"):GetDefineGameModeType().homeland
  local standby1 = mapOwn .. gameNetType .. gameMapMode
  InsertStandReportGameOpenParamArg({
    cid = tostring(uin),
    standby1 = tostring(standby1),
    sceneid = "31",
    cardid = "FRIEND_FRIEND_CONTENT",
    compid = "MiniHome"
  })
  GetInst("ReportGameDataManager"):NewGameLoadParam("31", "FRIEND_FRIEND_CONTENT", "MiniHome")
  GetInst("ReportGameDataManager"):SetGameMapMode(GetInst("ReportGameDataManager"):GetDefineGameModeType().homeland)
  self:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "MiniHome", "click", {standby3 = uin})
end

function FriendMgr:GoHomeLand(Uin)
  if not NewAccountHelper:CheckUinValid(Uin) then
    return
  end
  if IsEnableHomeLand and IsEnableHomeLand() then
    if ClientCurGame and ClientCurGame:isInGame() and not IsInHomeLandMap() then
      ShowGameTips(GetS(1204), 3)
      return
    end
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
    OpenHomeLandByUin(Uin)
    local uiName = t_exhibition:getUiName()
    if IsUIFrameShown(uiName) then
      self:GetChildByName(uiName):Hide()
    end
    if IsUIFrameShown(FriendMgr.DlgType_FriendFrame) then
      self:GetChildByName(FriendMgr.DlgType_FriendFrame):Hide()
    end
    if IsLobbyShown() then
      HideLobby()
    end
    local ResourceShopCtrl = GetInst("UIManager"):GetCtrl("ResourceShop", "uiCtrlOpenList")
    if ResourceShopCtrl then
      ResourceShopCtrl:CloseBtnClicked()
    end
    if IsUIFrameShown("GroupFriendFrame") then
      self:GetChildByName("GroupFriendFrame"):Hide()
    end
  end
end

function FriendMgr:SetSearchCenterTitleVisible(bVisible)
  local title = self:GetChildByName("SearchFriendFrameCenterTitle")
  if title then
    if bVisible then
      title:Show()
    else
      title:Hide()
    end
  end
end

function FriendMgr:SearchUinsSort(uins)
  if not uins or not next(uins) then
    return uins
  end
  local playermateUins = {}
  for k, v in pairs(recentPlaymate.playerUins) do
    playermateUins[v] = true
  end
  local tempMateUinsLen = 0
  local tempUins = {}
  for index = 1, #uins do
    if playermateUins[uins[index]] then
      tempMateUinsLen = tempMateUinsLen + 1
      table.insert(tempUins, tempMateUinsLen, uins[index])
    else
      tempUins[#tempUins + 1] = uins[index]
    end
  end
  return tempUins
end

function FriendMgr:SetUinsPage(uins)
  self.data.search_page_uins = self:ArrangeMultiDatas(uins, self:GetSearchPullCfg().search_pull_page_num)
end

function FriendMgr:GetUinsPage()
  return self.data.search_page_uins
end

function FriendMgr:PullFilterHeadUinsData()
  local tryTime = 3
  local resultDatas = {}
  if next(self.data.search_page_uins) then
    local searchUins = self.data.search_page_uins[1]
    while 0 < tryTime do
      local code, filterDatas = friendservice:filterValidFriends(searchUins)
      tryTime = tryTime - 1
      if code == ErrorCode.OK then
        tryTime = 0
        resultDatas = filterDatas
        break
      end
    end
    table.remove(self.data.search_page_uins, 1)
    return ErrorCode.OK, resultDatas
  end
  return ErrorCode.FAILED, resultDatas
end

function FriendMgr:StartPullFilterData(dlgType)
  local code, filterDatas = self:PullFilterHeadUinsData()
  local data = self:GetDataWithType(dlgType)
  local curPageIndex = self.data.search_cur_page
  local onePageNum = self:GetSearchPullCfg().search_pull_page_num
  local colLen = self:GetListViewColNum(dlgType)
  local fullNum = curPageIndex * onePageNum
  local allDatas = self:ArrangeSingleDatas(data)
  local curDataLen = #allDatas
  local cutIndex = 0
  for index = 1, #filterDatas do
    curDataLen = #allDatas
    if fullNum > curDataLen then
      allDatas[#allDatas + 1] = filterDatas[index]
    else
      cutIndex = index
      break
    end
  end
  local uins = self:GetUinsPage()
  if 0 < cutIndex then
    uins = self:ArrangeSingleDatas(uins)
    for index = #filterDatas, cutIndex, -1 do
      table.insert(uins, 1, filterDatas[index].uin)
    end
    self:SetUinsPage(uins)
    uins = self:GetUinsPage()
  end
  curDataLen = #allDatas
  allDatas = self:ArrangeMultiDatas(allDatas, colLen)
  local bNoUinsPull = false
  if uins and next(uins) then
    allDatas[#allDatas + 1] = {}
  else
    bNoUinsPull = true
  end
  self:SetDataWithType(dlgType, allDatas)
  if code == ErrorCode.FAILED then
    self.data.searching = false
    return code, data
  end
  if fullNum > curDataLen and not bNoUinsPull then
    return self:StartPullFilterData(dlgType)
  else
    curPageIndex = curPageIndex + 1
  end
  self.data.searching = false
  self.data.search_cur_page = curPageIndex
  return code, allDatas
end

function FriendMgr:PullNextFriendData(dlgType)
  LoginManager:RunnInThread(function()
    ShowNoTransparentLoadLoop()
    local code, allResultDatas = self:StartPullFilterData(dlgType)
    if code == ErrorCode.OK then
    end
    self:RefreshListView(dlgType, {area_refresh = false})
    local count = #allResultDatas
    self:SetSearchCenterTitleVisible(0 < count)
    self:RefreshListEmptyView(dlgType, count <= 0)
    if self.data.search_cur_tab == FriendMgr.Search_Friends_Recommend then
      self:RefreshListEmptyTxt(dlgType, GetS(1112921))
    elseif self.data.search_cur_tab == FriendMgr.Search_Friends_Search then
      self:RefreshListEmptyTxt(dlgType, GetS(1112922))
    end
    HideNoTransparentLoadLoop()
  end)
end

function FriendMgr:StartPullRecommendData(dlgType)
  if self.data.search_cur_tab == FriendMgr.Search_Friends_Recommend then
    self:RefreshListEmptyTxt(dlgType, GetS(1112921))
  elseif self.data.search_cur_tab == FriendMgr.Search_Friends_Search then
    self:RefreshListEmptyTxt(dlgType, GetS(1112922))
  end
  ShowNoTransparentLoadLoop()
  self:SetDataWithType(dlgType, {})
  local code, resultDatas = friendservice:reqRecommendFriend()
  resultDatas = resultDatas or {}
  HideNoTransparentLoadLoop()
  self.data.search_cur_page = 1
  if code == ErrorCode.OK then
    resultDatas = self:SearchUinsSort(resultDatas)
    self:SetUinsPage(resultDatas)
  end
  self.data.searching = false
  self.data.search_cur_tab = FriendMgr.Search_Friends_Recommend
  self:PullNextFriendData(dlgType)
end

function FriendMgr:StringStrim(str)
  if not str then
    return str
  end
  return string.gsub(str, "%s*(.-)%s*", "%1")
end

function FriendMgr:StartSearchFuzzyData(dlgType, searchTxt)
  self:Log("StartSearchFuzzyData dlgType", dlgType)
  self:ReportFriendStandData("FRIEND_ADDFRIENDS_CONTENT", "Search", "click", {standby2 = searchTxt})
  if not self:CheckRefreshLimit(2, 3) then
    return
  end
  searchTxt = NewAccountHelper:StringStrim(searchTxt)
  print("StartSearchFuzzyData searchTxt", searchTxt)
  self:SetDataWithType(dlgType, {})
  if not searchTxt or searchTxt == "" then
    self:StartPullRecommendData(FriendMgr.DlgType_SearchFriendFrame)
    return
  else
    ShowNoTransparentLoadLoop()
    local code, resultDatas = friendservice:searchFuzzyFriend(searchTxt)
    resultDatas = resultDatas or {}
    self.data.search_cur_page = 1
    HideNoTransparentLoadLoop()
    if code == ErrorCode.OK then
      resultDatas = self:SearchUinsSort(resultDatas)
      self:SetUinsPage(resultDatas)
    end
    self.data.searching = false
    self.data.search_cur_tab = FriendMgr.Search_Friends_Search
    self:PullNextFriendData(dlgType)
  end
end

function FriendMgr:SearchFriendAddTemplateBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local uin = self:GetItemStringID(parentFrame)
  local index = self:GetItemClientUserDataID(parentFrame:GetParentFrame())
  local dlgType = FriendMgr.DlgType_SearchFriendFrame
  local result = addFriendLogic(uin, function()
    standReportEvent("31", "FRIEND_ADDFRIENDS_CONTENT", "AddFriends", "friend_add", {
      object_uin = uin,
      cid = G_GetFromMapid(),
      game_session_id = get_game_session_id() or "nil",
      standby1 = 1
    })
  end)
  if result then
    local data = self:GetDataWithTypeIndex(dlgType, index)
    for i = 1, #data do
      if data[i].uin == uin then
        data[i].relation.is_toapply = true
        friendservice.playerdataCache[uin] = nil
        self:UpdateSearchFriendItem(parentFrame, data[i])
        local reportData = {
          standby1 = self:GetFriendFlagId(uin),
          standby3 = uin
        }
        if self.data.search_cur_tab == FriendMgr.Search_Friends_Recommend then
          self:ReportFriendStandData("FRIEND_ADDFRIENDS_CONTENT", "Playmate", "click", reportData)
          break
        end
        if self.data.search_cur_tab == FriendMgr.Search_Friends_Search then
          self:ReportFriendStandData("FRIEND_ADDFRIENDS_CONTENT", "SearchResult", "click", reportData)
        end
        break
      end
    end
  end
end

function FriendMgr:SearchFriendAddTemplateChatBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local uin = self:GetItemStringID(parentFrame)
  local _, index = self:GetDataWithID(FriendMgr.DlgType_MyFriends, uin)
  self:Log("SearchFriendAddTemplateChatBtn_OnClick uin", uin)
  self:Log("SearchFriendAddTemplateChatBtn_OnClick index", index)
  if MyFriendEntryTemplateChatBtn_OnClick then
    MyFriendEntryTemplateChatBtn_OnClick(index)
  end
end

function FriendMgr:GoToPlayerCenter(uin)
  if uin and uin ~= GetMiniCaptainUin() then
    SearchPlayerByUin(uin)
  end
end

function FriendMgr:SearchFriendHeadTemplateBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local uin = self:GetItemStringID(parentFrame)
  self:GoToPlayerCenter(uin)
end

function FriendMgr:FriendApplyViewTemplateViewBtn_OnClick()
  local id = this:GetParentFrame():GetClientID()
  if id then
    friendservice.clientType = id - 1
  end
  local applyNum = self:GetApplyingNum(friendservice.clientType)
  if applyNum < 0 then
    if friendservice.clientType == FriendMgr.Add_Apply_Friends then
      local applyGroupNum = self:GetApplyingNum(FriendMgr.Add_Apply_Groups)
      if applyGroupNum then
        friendservice.clientType = FriendMgr.Add_Apply_Groups
      end
    elseif friendservice.clientType == FriendMgr.Add_Apply_Groups then
      local applyFriendNum = self:GetApplyingNum(FriendMgr.Add_Apply_Friends)
      if applyFriendNum then
        friendservice.clientType = FriendMgr.Add_Apply_Friends
      end
    end
  end
  getglobal("ApplyAddFrame"):Show()
  self:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "FriendApply", "click")
  NeedUpdateAddingFriends = true
end

function FriendMgr:FriendListViewTemplate_OnMouseWheel(pName)
  local parentFrame = this and this:GetParentFrame() or pName
  if string.find(parentFrame:GetName(), FriendMgr.DlgType_MyFriends) then
    SetMyFriendGo2TopBtnState(false)
  elseif string.find(parentFrame:GetName(), FriendMgr.DlgType_MyQQFriends) then
    if isShouQPlatform() and IsShowQQFriendView() then
      MyQQFriendDropDownRefresh()
    end
  elseif string.find(parentFrame:GetName(), FriendMgr.DlgType_NearbyFriends) then
  elseif string.find(parentFrame:GetName(), FriendMgr.DlgType_RecentPlaymate) then
  elseif string.find(parentFrame:GetName(), FriendMgr.DlgType_FollowingPlayers) then
  end
  self:SetHeadOutFameHide()
end

function FriendMgr:FriendListViewTemplate_OnMouseMove()
  local parentFrame = this:GetParentFrame()
  if string.find(parentFrame:GetName(), FriendMgr.DlgType_MyFriends) then
    SetMyFriendGo2TopBtnState(false)
  elseif string.find(parentFrame:GetName(), FriendMgr.DlgType_MyQQFriends) then
    self:FriendListViewTemplate_OnMouseWheel(parentFrame)
  elseif string.find(parentFrame:GetName(), FriendMgr.DlgType_NearbyFriends) then
  elseif string.find(parentFrame:GetName(), FriendMgr.DlgType_RecentPlaymate) then
  elseif string.find(parentFrame:GetName(), FriendMgr.DlgType_FollowingPlayers) then
  end
  self:SetHeadOutFameHide()
end

function FriendMgr:GetHeadFrameName()
  return FriendMgr.DlgType_FriendFrame .. "HeadOutFrame"
end

function FriendMgr:CheckHeadOutFrame(itemName)
  for k, v in pairs(self.define.list) do
    if self:IsDlgShow(k) and string.find(itemName, k) and v.headout then
      return k, v
    end
  end
end

function FriendMgr:SetHeadOutFameShow(itemName, clientStr)
  local bSet = false
  if not itemName then
    return bSet
  end
  local showDlg, dlgDefine = self:CheckHeadOutFrame(itemName)
  if not showDlg then
    return bSet
  end
  local listView = self:GetChildByName(self:GetListViewName(showDlg))
  local headOutFrameName = self:GetHeadFrameName()
  local headOutFrame = self:GetChildByName(headOutFrameName)
  local headOutFrameContent = self:GetChildByIns(headOutFrame, "Content")
  if headOutFrame and headOutFrameContent then
    local preClientStrlientStr = self:GetItemStringID(headOutFrame)
    bSet = true
    if preClientStrlientStr == clientStr or self:GetDataWithID(showDlg, clientStr).uin == GetMiniCaptainUin() then
      self:SetHeadOutFameHide()
    else
      headOutFrame:SetClientID(dlgDefine.tabID)
      headOutFrame:SetClientString(clientStr or "0")
      headOutFrameContent:SetPoint("topleft", itemName, "topleft", 95, 20)
      headOutFrameContent:CalAbsRect()
      listView:CalAbsRect()
      local rectHeadOutFrameContent = headOutFrameContent:GetAbsRect()
      local rectListView = listView:GetAbsRect()
      if rectHeadOutFrameContent:GetTop() < rectListView:GetTop() then
        headOutFrameContent:SetPoint("topleft", itemName, "topleft", 95, 20 + (rectListView:GetTop() - rectHeadOutFrameContent:GetTop()))
      elseif rectHeadOutFrameContent:GetBottom() > rectListView:GetBottom() then
        headOutFrameContent:SetPoint("topleft", itemName, "topleft", 95, 20 - (rectHeadOutFrameContent:GetBottom() - rectListView:GetBottom()))
      end
      self:RefreshHeadOutFrameContent(headOutFrameContent, showDlg, tonumber(clientStr))
      headOutFrame:Show()
      getglobal("MyFriendsEntry"):setDealMsg(false)
      local reportData = {standby1 = 1}
      if showDlg == FriendMgr.DlgType_MyFriends then
        reportData.standby1 = 1
      elseif showDlg == FriendMgr.DlgType_RecentPlaymate then
        reportData.standby1 = 2
      elseif showDlg == FriendMgr.DlgType_NearbyFriends then
        reportData.standby1 = 3
      elseif showDlg == FriendMgr.DlgType_FollowingPlayers then
        reportData.standby1 = 4
      elseif showDlg == FriendMgr.DlgType_BlackListPanel then
        reportData.standby1 = 6
      end
      self:ReportFriendStandData("FRIEND_OPERATION_CONTENT", "-", "view", reportData)
    end
  end
  return bSet
end

function FriendMgr:RefreshHeadOutFrameContent(content, dlgType, uin)
  if not content or not dlgType then
    return
  end
  local tab2Text = self:GetChildByName(content:GetName(), "Bt2Text")
  if tab2Text and self:IsDlgShow(dlgType) then
    local tags = self:GetFollowingTag()
    if dlgType == FriendMgr.DlgType_FollowingPlayers and tags.SelIndex == FriendMgr.Following_Friends_Fans then
      if not isAbroadEvn() then
        self:ReportFriendStandData("FRIEND_OPERATION_CONTENT", "RemoveFans", "view")
      end
      tab2Text:SetText(GetS(1112907))
    elseif IsMyFriend(uin) then
      if not isAbroadEvn() then
        self:ReportFriendStandData("FRIEND_OPERATION_CONTENT", "RemoveFriends", "view")
      end
      tab2Text:SetText(GetS(63))
    else
      if not isAbroadEvn() then
        self:ReportFriendStandData("FRIEND_OPERATION_CONTENT", "ADDfriend", "view")
      end
      tab2Text:SetText(GetS(3035))
    end
  end
end

function FriendMgr:SetHeadOutFameHide()
  local headOutFrameName = self:GetHeadFrameName()
  local headOutFrame = self:GetChildByName(headOutFrameName)
  local headOutFrameContent = self:GetChildByIns(headOutFrame, "Content")
  if headOutFrame:IsShown() then
    if headOutFrameContent then
      headOutFrameContent:SetClientID(0)
      headOutFrameContent:SetClientString("0")
    end
    headOutFrame:Hide()
    getglobal("MyFriendsEntry"):setDealMsg(true)
  end
end

function FriendMgr:HeadOutFrame_OnShow()
end

function FriendMgr:HeadOutFrame_OnClick()
  if not isPointInFrame(self:GetHeadFrameName() .. "Content") then
    self:SetHeadOutFameHide()
  end
end

function FriendMgr:HeadOutFrameBtn1Template_OnClick()
  local parentFrame = this:GetParentFrame():GetParentFrame()
  local uin = self:GetItemStringID(parentFrame)
  self:GoToPlayerCenter(uin)
  self:SetHeadOutFameHide()
  self:ReportFriendStandData("FRIEND_OPERATION_CONTENT", "Information", "click", {standby3 = uin})
end

function FriendMgr:HeadOutFrameBtn2Template_OnClick()
  local parentFrame = this:GetParentFrame():GetParentFrame()
  local uin = self:GetItemStringID(parentFrame)
  local dlgTabID = parentFrame:GetClientID()
  local dlgType = self:GetDlgTypeWithTabID(dlgTabID)
  if self:IsDlgShow(dlgType) then
    local tags = self:GetFollowingTag()
    if dlgType == FriendMgr.DlgType_FollowingPlayers and tags.SelIndex == FriendMgr.Following_Friends_Fans then
      self:ReportFriendStandData("FRIEND_OPERATION_CONTENT", "RemoveFans", "click", {standby3 = uin})
      local fridData = self:GetDataWithID(FriendMgr.DlgType_FollowingPlayers, uin)
      self:CustomMessageBox(string.format(GetS(1112911), ReplaceFilterString(fridData.name)), GetS(3018), GetS(1112907), nil, function()
      end)
    elseif IsMyFriend(uin) then
      self:ReportFriendStandData("FRIEND_OPERATION_CONTENT", "RemoveFriends", "click", {standby3 = uin})
      if MyFriend_DeleteFriendByUin then
        MyFriend_DeleteFriendByUin(uin)
      end
    else
      self:ReportFriendStandData("FRIEND_OPERATION_CONTENT", "ADDfriend", "click", {standby3 = uin})
      if PEC_AddFriendBtn_OnClcik then
        PEC_AddFriendBtn_OnClcik(uin)
      end
    end
  end
  self:SetHeadOutFameHide()
end

function FriendMgr:HeadOutFrameBtn3Template_OnClick()
  local parentFrame = this:GetParentFrame():GetParentFrame()
  local uin = self:GetItemStringID(parentFrame)
  local dlgTabID = parentFrame:GetClientID()
  local dlgType = self:GetDlgTypeWithTabID(dlgTabID)
  local data, _ = self:GetDataWithID(dlgType, uin)
  local nickName = ""
  if data and data.name then
    nickName = data.name
  end
  InformControl:AddInformInfo(102, uin, nickName, 0, GetS(10517) .. "#c1ec832" .. nickName .. "(" .. uin .. ")"):Enqueue()
  self:SetHeadOutFameHide()
  self:ReportFriendStandData("FRIEND_OPERATION_CONTENT", "Report", "click")
end

function FriendMgr:GetFriendFollowingTabName()
  return FriendMgr.DlgType_FriendFrame .. "TabsFollowingTab"
end

function FriendMgr:FriendFollowingBtnDesc(id)
  local desc = ""
  local num = #self:GetOriginDataWithType(FriendMgr.DlgType_FollowingPlayers, id)
  if id == FriendMgr.Following_Friends_Focus then
    desc = GetS(4738)
  elseif id == FriendMgr.Following_Friends_Fans then
    desc = GetS(210)
  end
  if 0 < num then
    desc = desc .. "(" .. tostring(num) .. ")"
  end
  return desc
end

function FriendMgr:RefreshFollowingTabs()
  local tags = self:GetFollowingTag()
  local friendName = self:GetFriendFollowingTabName() .. "Btn"
  local tab, tabName
  local desc = ""
  for index = 1, tags.TabMaxNum do
    tab = self:GetChildByName(friendName .. index)
    desc = self:FriendFollowingBtnDesc(index)
    if tab then
      tabName = self:GetChildByIns(tab, "Name")
      tabName:SetText(desc or "")
    end
  end
end

function FriendMgr:FriendFollowingBtnTemplate_OnClick(selIndex)
  selIndex = selIndex or this:GetClientID()
  local dlgType = FriendMgr.DlgType_FollowingPlayers
  self:RefreshFollowingTabs()
  local tags = self:GetFollowingTag()
  tags.SelIndex = selIndex
  self:SetFollowingTag(tags)
  self:RefreshFollowingTabViewShow(tags.TabMaxNum, selIndex)
  local resultData = self:GetOriginDataWithType(dlgType, selIndex)
  self:SetDataWithType(dlgType, resultData)
  self:RefreshFollowingListViewShow()
end

function FriendMgr:RefreshFollowingTabViewShow(maxTabNum, selIndex)
  selIndex = selIndex or 1
  maxTabNum = maxTabNum or 2
  local friendName = self:GetFriendFollowingTabName() .. "Btn"
  local tab, tabName, tabChecked
  for index = 1, maxTabNum do
    tab = self:GetChildByName(friendName .. index)
    if tab then
      tabName = self:GetChildByIns(tab, "Name")
      tabChecked = self:GetChildByIns(tab, "Checked")
      if index == selIndex then
        tabName:SetTextColor(76, 76, 76)
        tabChecked:Show()
      else
        tabName:SetTextColor(191, 228, 227)
        tabChecked:Hide()
      end
    end
  end
end

function FriendMgr:RefreshFollowingListViewShow()
  local dlgType = FriendMgr.DlgType_FollowingPlayers
  local resultDatas = self:GetDataWithType(FriendMgr.DlgType_FollowingPlayers)
  self:RefreshListView(FriendMgr.DlgType_FollowingPlayers)
  local count = #resultDatas
  self:RefreshListEmptyView(dlgType, count <= 0)
end

function FriendMgr:CustomMessageBox(note, leftStr, rightStr, leftCallback, rightCallback)
  MessageBox(1, note, function(btn)
    if btn == "right" then
      if rightCallback then
        rightCallback()
      end
    elseif btn == "left" and leftCallback then
      leftCallback()
    end
  end)
  local messageBoxFrame = self:GetChildByName("MessageBoxFrame")
  self:GetChildByIns(messageBoxFrame, "LeftBtnName"):SetText(leftStr)
  self:GetChildByIns(messageBoxFrame, "RightBtnName"):SetText(rightStr)
end

function FriendMgr:GetOfflineLoginTimeStr(loginTime)
  local offlingStr = ""
  local svrTime = AccountManager:getSvrTime()
  if not loginTime then
    loginTime = 0
  elseif svrTime < loginTime then
    loginTime = svrTime
  end
  if loginTime <= 0 then
  else
    local loginDayTime = os.date("*t", loginTime)
    local svrDayTime = os.date("*t", svrTime)
    if svrDayTime.year > loginDayTime.year then
      offlingStr = string.format(GetS(1112917), tostring(svrDayTime.year - loginDayTime.year))
    elseif svrDayTime.month > loginDayTime.month then
      offlingStr = string.format(GetS(1112916), tostring(svrDayTime.month - loginDayTime.month))
    elseif svrDayTime.day > loginDayTime.day then
      offlingStr = string.format(GetS(1112915), tostring(svrDayTime.day - loginDayTime.day))
    else
      offlingStr = GetS(1112914)
    end
  end
  return offlingStr
end

function FriendMgr:ShowFriendBubble()
  local txt = self:GetFriendCommonBubbleTxt()
  if txt then
    GetInst("MinilobbyPupTextMgr"):ShowBuddyBubble(txt)
    self.data.friend_bubble_handle = self:StartBubbleHandle(self.data.friend_bubble_handle, function()
      RemoveTipsForOldFriendBubble()
    end)
  else
    RemoveTipsForOldFriendBubble()
  end
end

function FriendMgr:HideFriendBubble()
  self.data.friend_bubble_handle = self:ClearBubbleHandle(self.data.friend_bubble_handle)
  GetInst("MinilobbyPupTextMgr"):HideBuddyBubble()
end

function FriendMgr:GetFriendCommonBubbleTxt()
  local tab = {
    1100017,
    1100018,
    1100019
  }
  local txt = ""
  local show = false
  local index = 0
  for i, v in pairs(friendservice.friendBubbleInfo or {}) do
    if 0 < v and friendservice.friendBubbleDisplayFlag[i] then
      show = true
      index = i
      break
    end
  end
  if show and 0 < index and index <= #tab then
    local cnt = tostring(friendservice.friendBubbleInfo[index])
    if friendservice.friendBubbleInfo[index] > 99 then
      cnt = "99+"
    end
    txt = GetS(tab[index], cnt)
    return txt
  else
    return nil
  end
end

function FriendMgr:ClearBubbleHandle(handle)
  local tempHandle = handle
  if tempHandle then
    threadpool:kick(tempHandle)
    tempHandle = nil
  end
  return tempHandle
end

function FriendMgr:StartBubbleHandle(handle, delayFunc)
  local tempHandle = handle
  tempHandle = self:ClearBubbleHandle(tempHandle)
  tempHandle = threadpool:delay(FriendMgr.define.const_time_hide_friend_bubble, function()
    friendservice.friendBubbleDisplayFlag = friendservice.friendBubbleDisplayFlag or {
      false,
      false,
      false
    }
    friendservice.friendBubbleDisplayFlag[1] = false
    if delayFunc then
      delayFunc()
    end
  end)
  return tempHandle
end

function FriendMgr:CheckRefreshLimit(index, limitTime, tipsStr)
  if index > #self.data.refreshTime then
    return true
  end
  limitTime = limitTime or 10
  if self.data.refreshTime[index] == 0 then
    self.data.refreshTime[index] = os.time()
  else
    local spaceTime = os.time() - self.data.refreshTime[index]
    if limitTime > spaceTime then
      if 0 < spaceTime then
        if type(tipsStr) == "string" then
          ShowGameTips(tipsStr, 3)
        else
          local content = GetS(9320, limitTime - spaceTime)
          ShowGameTips(content, 3)
        end
      end
      return false
    else
      self.data.refreshTime[index] = os.time()
    end
  end
  return true
end

function FriendMgr:UpdateAddingFriendListView()
  local dlgType = FriendMgr.DlgType_AddingFriends
  if not self:IsDlgShow(dlgType) then
    return
  end
  NeedUpdateAddingFriends = false
  local subType = friendservice.clientType
  self:Log("UpdateAddingFriendListView subType", subType)
  self:SetDataWithType(dlgType, self:GetOriginDataWithType(dlgType, subType))
  self:RefreshListView(dlgType)
  local count = #self:GetDataWithType(dlgType)
  self:RefreshListEmptyView(dlgType, count <= 0)
end

function FriendMgr:MyFriendSearchFriendBt_OnClick()
  if AddFriendBtn_OnClick then
    AddFriendBtn_OnClick()
  end
end

function FriendMgr:MyFriend_OnShow()
  local data = self:GetOriginDataWithType(FriendMgr.DlgType_MyFriends) or {}
  local dataLen = #data
  local onlineLen = 0
  for index = 1, dataLen do
    if data[index].is_online then
      onlineLen = onlineLen + 1
    end
  end
  local reportData = {standby1 = dataLen, standby2 = onlineLen}
  self:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "-", "view", reportData)
  
  local function doUpdate()
    local times = FriendMgr:GetFriendInviteCountDownTime()
    if times and next(times) then
      local fridData = self:GetDataWithType(FriendMgr.DlgType_MyFriends) or {}
      local listView = self:GetListView(FriendMgr.DlgType_MyFriends)
      if listView and listView:IsShown() then
        for index, data in ipairs(fridData) do
          local cell = listView:cellAtIndex(index - 1)
          if times[data.uin or 0] and cell then
            self:UpdateFriendItem(cell, data)
          end
        end
      end
    end
  end
  
  if not self.data.myFriendSeq then
    self.data.myFriendSeq = threadpool:timer(2592000, 1, doUpdate)
  end
end

function FriendMgr:MyFriend_OnHide()
  self:KickMyFriendSeq()
end

function FriendMgr:KickMyFriendSeq()
  if self.data.myFriendSeq then
    threadpool:kick(self.data.myFriendSeq)
    self.data.myFriendSeq = nil
  end
end

function FriendMgr:ClearFriendInvitedCountDown()
  self.data.friendInviteCountDownTime = {}
  self.data.friendInviteTimeStamp = {}
end

function FriendMgr:SetFriendInvitedUin(uin)
  if not uin then
    return
  end
  if self.data.friendInviteTimeStamp[uin] then
    local lefttime = self.data.friendInviteTimeStamp[uin] - os.time()
    if 0 < lefttime then
      return
    end
  end
  self.data.friendInviteCountDownTime[uin] = 60
  self.data.friendInviteTimeStamp[uin] = os.time() + 60
end

function FriendMgr:UpdateFriendInvitedCountDownByUin(uin)
  if uin and self.data.friendInviteTimeStamp[uin] then
    local lefttime = self.data.friendInviteTimeStamp[uin] - os.time()
    if lefttime < 0 then
      self.data.friendInviteCountDownTime[uin] = nil
      self.data.friendInviteTimeStamp[uin] = nil
    else
      self.data.friendInviteCountDownTime[uin] = lefttime
    end
  end
end

function FriendMgr:UpdateFriendInvitedCountDown()
  for key, value in pairs(self.data.friendInviteTimeStamp) do
    self:UpdateFriendInvitedCountDownByUin(key)
  end
end

function FriendMgr:GetFriendInviteCountDownTime()
  self:UpdateFriendInvitedCountDown()
  return deep_copy_table(self.data.friendInviteCountDownTime)
end

function FriendMgr:GetFriendInviteCountDownTimeByUin(uin)
  if not uin then
    return
  end
  self:UpdateFriendInvitedCountDownByUin(uin)
  return self.data.friendInviteCountDownTime[uin]
end

function FriendMgr:GetFriendInviteTickInfo()
  return deep_copy_table(self.data.friendInviteCountDownTime), deep_copy_table(self.data.friendInviteTimeStamp)
end

function FriendMgr:IsMemberInvitedToTeam(uin)
  if uin and self.data.friendInviteTimeStamp[uin] then
    local lefttime = self.data.friendInviteTimeStamp[uin] - os.time()
    if lefttime < 0 then
      self.data.friendInviteCountDownTime[uin] = nil
      self.data.friendInviteTimeStamp[uin] = nil
      return false
    else
      self.data.friendInviteCountDownTime[uin] = lefttime
      return true
    end
  end
  return false
end

function FriendMgr:DiffTwoVersionFunc(myVer, diffVer)
  if myVer == nil or diffVer == nil then
    return 111359
  elseif myVer == diffVer then
    return 0
  elseif myVer < diffVer then
    return 111210
  else
    return 111356
  end
end

function FriendMgr:ShowOrHide(node, bShow)
  if node then
    if bShow then
      if not node:IsShownSelf() then
        node:Show()
      end
    elseif node:IsShownSelf() then
      node:Hide()
    end
  end
end

function FriendMgr:AddSelfInviteMsg(data)
  if not data or not next(data) then
    return
  end
  local msg = {
    uin = AccountManager:getUin(),
    text = data.chat_msg,
    time = tonumber(data.send_time)
  }
  if data.extend_data then
    msg.extend_data = data.extend_data
  end
  AddChatMessage(data.src_uin, msg)
  NeedUpdateChatMessages = true
  UpdateChatMessages(true)
  if HomeLandChatCall then
    data.cmd = "chat_notify"
    data.des_uin = AccountManager:getUin()
    HomeLandChatCall("DoRefresh", "on_friend_msg", data)
  end
end

function FriendMgr:ReportFriendStandData(cID, oID, evCode, evTable)
  standReportEvent("31", cID, oID, evCode, evTable)
end

function FriendMgr:ReportInterStandData(edata, standby1, standby2)
  local transCID = {
    ["@IMFC&1"] = "MINI_CHAT_DICE",
    ["@IMFC&2"] = "MINI_CHAT_ROCK_PAPER_SCISSORS"
  }
  local cID = transCID[edata.code]
  local evTab = {standby1 = standby1, standby2 = standby2}
  if standby1 == 1 then
    evTab.cid = tostring(G_GetFromMapid())
  end
  standReportEvent("61", cID, "SendOut", "click", evTab)
end

FriendMgr:GetInst()
