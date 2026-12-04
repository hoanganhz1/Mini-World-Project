local Member_groupModel = Class("Member_groupModel", ClassList.UIBaseModel)

function Member_groupModel:Create(param)
  return ClassList.Member_groupModel.new(param)
end

function Member_groupModel:Init(param)
  self.super:Init(param)
  self:ResetGroupAddFriendList()
  self:ResetGroupAddFriendSelList()
  self.groupAddMaxNum = 0
end

function Member_groupModel:GetFriendListData()
  local data = {}
  if friendservice and friendservice.myfriends then
    local addList = {}
    for k, v in pairs(self.groupAddFriendList) do
      addList[v.uin] = true
    end
    for i, v in ipairs(friendservice.myfriends or {}) do
      local bAdd = true
      if v.uin == 1000 or addList[v.uin] then
        bAdd = false
      end
      if bAdd then
        table.insert(data, v)
      end
    end
  end
  return data
end

function Member_groupModel:SetGroupAddMaxNum(num)
  self.groupAddMaxNum = num
end

function Member_groupModel:GetGroupAddMaxNum()
  return self.groupAddMaxNum
end

function Member_groupModel:ResetGroupAddFriendList()
  self.groupAddFriendList = {}
end

function Member_groupModel:GetGroupAddFriendList()
  return self.groupAddFriendList
end

function Member_groupModel:AddGroupAddFriendListMember(i, data)
  if i then
    self.groupAddFriendList[i] = data
  else
    for n = 1, self:GetGroupAddMaxNum() do
      if not self.groupAddFriendList[n] then
        self.groupAddFriendList[n] = data
        break
      end
    end
  end
end

function Member_groupModel:RemoveGroupAddFriendListMember(i)
  self.groupAddFriendList[i] = nil
end

function Member_groupModel:ResetGroupAddFriendSelList()
  self.groupAddFriendSelList = {}
end

function Member_groupModel:GetGroupAddFriendSelList()
  return self.groupAddFriendSelList
end

function Member_groupModel:AddGroupAddFriendSelListMember(i, data)
  self.groupAddFriendSelList[i] = data
end

function Member_groupModel:RemoveGroupAddFriendSelListMember(i)
  self.groupAddFriendSelList[i] = nil
end

return Member_groupModel
