local CloudServerManagementModel = Class("CloudServerManagementModel", ClassList.UIBaseModel)

function CloudServerManagementModel:Create(param)
  return ClassList.CloudServerManagementModel.new(param)
end

function CloudServerManagementModel:Init()
  self.data.curLeftTab = 1
  self.data.pageData = {
    [1] = {
      name = "haha\231\154\132\230\136\191\233\151\180",
      introduce = "\232\191\153\228\184\170\230\136\191\233\151\180\233\157\158\229\184\184\231\154\132\229\165\189\231\142\169",
      password = "",
      permission = {canFriendEnter = 0, canWhitelistEnter = 1}
    },
    [4] = {
      serverState = {
        {
          name = 21742,
          otherName = 21743,
          state = true
        },
        {
          name = "\229\188\128\229\144\175",
          otherName = "\229\133\179\233\151\173",
          state = true
        }
      },
      notice = "\232\175\183\232\190\147\229\133\165\228\186\145\230\156\141\229\133\172\229\145\138"
    }
  }
  self.data.currRoomId = 1
  self.data.key = nil
  self.data.isNeedSave = false
  self.data.setRoomInfoTba = {}
  self.data.roomPartCellIndex = nil
end

function CloudServerManagementModel:SetRoomNotice(notice)
  if notice == nil then
    return
  end
  self.data.pageData[4].notice = notice
end

function CloudServerManagementModel:GetRoomNotice()
  return self.data.pageData[4].notice
end

function CloudServerManagementModel:SetRoomKey(key)
  self.data.key = key
end

function CloudServerManagementModel:GetRoomKey()
  return self.data.key
end

function CloudServerManagementModel:SetCurrRoomId(id)
  self.data.currRoomId = id
end

function CloudServerManagementModel:SetRoomPartCellIndex(index)
  self.data.roomPartCellIndex = index
end

function CloudServerManagementModel:GetRoomPartCellIndex()
  return self.data.roomPartCellIndex
end

function CloudServerManagementModel:GetCurrRoomId()
  return self.data.currRoomId
end

function CloudServerManagementModel:GetCurLeftTab()
  return self.data.curLeftTab
end

function CloudServerManagementModel:SetCurLeftTab(index)
  self.data.curLeftTab = index
end

function CloudServerManagementModel:GetRightPageData(index)
  if self.data.pageData[index] == nil then
    return
  end
  return self.data.pageData[index]
end

function CloudServerManagementModel:SetSwitchState(index, state)
  local param = self.data.pageData[self.define.tabType.ServerTab].serverState[index]
  param.state = state
end

function CloudServerManagementModel:SetRoomName(index, name)
  self.data.pageData[index].name = name
end

function CloudServerManagementModel:SetRoomIntroduction(index, introduction)
  self.data.pageData[index].introduce = introduction
end

function CloudServerManagementModel:SetRoomPassword(index, password)
  self.data.pageData[index].password = password
end

function CloudServerManagementModel:SetRoomFriendEnterState(index, state)
  self.data.pageData[index].permission.canFriendEnter = state
end

function CloudServerManagementModel:SetRoomWhitelistEnterState(index, state)
  self.data.pageData[index].permission.canWhitelistEnter = state
end

function CloudServerManagementModel:SetRoomInfo(data)
  if data == nil then
    return
  end
  local infoData = self:GetRightPageData(self.define.tabType.RoomTab)
  local permitData = self:GetRightPageData(self.define.tabType.ServerTab)
  if infoData ~= nil then
    infoData.name = data.name
    infoData.introduce = data.room_memo
    infoData.password = data.password
    infoData.permission.canFriendEnter = data.friend_enter
    infoData.permission.canWhitelistEnter = data.whitelist_enter
  end
  if permitData ~= nil and permitData.serverState ~= nil then
    permitData.serverState[1].state = data.stat == 1 and true or false
    permitData.serverState[2].state = data.maintain == 1 and true or false
    permitData.notice = data.notice
  end
end
