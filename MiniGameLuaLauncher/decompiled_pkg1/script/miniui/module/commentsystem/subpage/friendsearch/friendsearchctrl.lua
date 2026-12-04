local FriendSearchCtrl = Class("FriendSearchCtrl", ClassList.UIBaseCtrl)

function FriendSearchCtrl:Create(param)
  return ClassList.FriendSearchCtrl.new(param)
end

function FriendSearchCtrl:Init(param)
  self.super:Init(param)
end

function FriendSearchCtrl:Start()
  self.worldid = 0
  if ArchiveWorldDesc then
    self.worldid = ArchiveWorldDesc.fromowid
    if self.worldid == nil or self.worldid == 0 then
      self.worldid = ArchiveWorldDesc.worldid
    end
  end
  standReportEvent("417", "AT_TOP", "-", "view", {
    cid = tostring(self.worldid)
  })
  standReportEvent("417", "AT_TOP", "Back", "view", {
    cid = tostring(self.worldid)
  })
  self.super:Start()
  
  local function func()
    ReqMyFriendList(true)
  end
  
  if not threadpool.running then
    threadpool:work(func)
  else
    func()
  end
  print("---wzlog---friendsdata:", friendservice.myfriends)
  print("---wzlog---followingPlayers:", friendservice.followingPlayers)
  self.model:SetFriendsData(friendservice.myfriends)
  self.model:SetFollowingPlayers(friendservice.followingPlayers)
  self.view:InitUI()
  self:ShowAllFriend()
  self:AddEvent()
end

function FriendSearchCtrl:Refresh()
  self.super:Refresh()
end

function FriendSearchCtrl:Reset()
  self.super:Reset()
end

function FriendSearchCtrl:AddEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.searchInput, UIEventType_GainFocus, function(obj, context)
    self.view.widgets.searchInput:setText("")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.searchInput, UIEventType_LostFocus, function(obj, context)
    self.view.widgets.searchInput:setText(GetS(1001002))
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.searchInput, UIEventType_TextChange, function(obj, context)
    local skey = self.view.widgets.searchInput:getText()
    if skey == "" then
      self:ShowAllFriend()
      return
    end
    if skey == self.searchKey then
      return
    end
    self.searchKey = skey
    self:ShowSearchFriend()
  end)
end

function FriendSearchCtrl:ReturnBtnClick(obj, context, fInfo)
  local searchCb = self.model:GetSearchCallback()
  local name, uin
  if fInfo then
    name = fInfo.name
    uin = fInfo.uin
    standReportEvent("417", "AT_CONTENT", "Input", "click", {
      cid = tostring(self.worldid)
    })
  else
    standReportEvent("417", "AT_TOP", "Back", "click", {
      cid = tostring(self.worldid)
    })
  end
  if searchCb then
    searchCb(name, uin)
  else
    GetInst("CommentSystemInterface"):InformSelectCallBack(name, uin)
  end
  GetInst("MiniUIManager"):CloseUI("FriendSearchAutoGen")
end

function FriendSearchCtrl:ListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if self.isSearch then
    index = self.searchList[index]
  end
  local fInfo = self.model:GetFriendInfoById(index)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if not self.isSearch then
    local param = {
      cid = tostring(self.worldid),
      slot = tostring(idx + 1),
      standby1 = tostring(fInfo.uin)
    }
    standReportEvent("417", "AT_CONTENT", "FriendCard", "view", param)
  end
  self.view:RenderListItem(idx, itemObj, fInfo)
end

function FriendSearchCtrl:ListClickItem(obj, context)
  GetInst("MiniUIManager"):HideUI("FriendSearchAutoGen")
  local sIdx = self.view.widgets.list:getSelectedIndex()
  local index = sIdx + 1
  if self.isSearch then
    index = self.searchList[index]
  end
  local fInfo = self.model:GetFriendInfoById(index)
  local param = {
    cid = tostring(self.worldid),
    slot = tostring(index),
    standby1 = tostring(fInfo.uin)
  }
  standReportEvent("417", "AT_CONTENT", "FriendCard", "click", param)
  self:ReturnBtnClick(nil, nil, fInfo)
end

function FriendSearchCtrl:ShowAllFriend()
  self.isSearch = false
  local num = #self.model:GetAllFriend()
  self.view.widgets.list:setNumItems(num)
  self.view:ShowNoResult(num == 0)
end

function FriendSearchCtrl:ShowSearchFriend()
  self.searchList = {}
  local friends = self.model:GetAllFriend()
  for index, value in ipairs(friends) do
    if string.find(value.name, self.searchKey) or string.find(value.uin, self.searchKey) then
      table.insert(self.searchList, index)
    end
  end
  self.isSearch = true
  local num = #self.searchList
  self.view.widgets.list:setNumItems(num)
  self.view:ShowNoResult(num == 0)
end
