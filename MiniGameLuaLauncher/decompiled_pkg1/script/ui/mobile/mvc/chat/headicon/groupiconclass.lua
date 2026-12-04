GroupIconClass = {
  MembersData = {},
  UpWaitListState = false,
  WaitUpList = {},
  UpGroupMembersIconList = {}
}

function GroupIconClass:InitMembersData()
  local data = getkv("group_memIcon_data", "group_data")
  if data and type(data) == "table" then
    self.MembersData = data
  else
    self.MembersData = {}
  end
end

function GroupIconClass:GetMembersData(uin)
  if not uin then
    return
  end
  if self.MembersData and self.MembersData[uin] and os.time() - self.MembersData[uin].UpTime < self:GetHeadUpTime() then
    return self.MembersData[uin]
  end
  self.MembersData[uin] = nil
  return nil
end

function GroupIconClass:SetMemberData(uin, data)
  if uin then
    if not self.MembersData then
      self.MembersData = {}
    end
    data.UpTime = os.time()
    self.MembersData[uin] = data
  end
end

function GroupIconClass:SaveMembersData()
  if self.MembersData then
    setkv("group_memIcon_data", self.MembersData, "group_data")
  end
end

function GroupIconClass:InsertUpList(uin)
  print("GroupIconClass:InsertUpList", uin)
  if not uin then
    return
  end
  if self.MembersData and self.MembersData[uin] and self.MembersData[uin].UpTime and os.time() - self.MembersData[uin].UpTime < self:GetHeadUpTime() * 6 then
    return
  end
  table.insert(self.WaitUpList, uin)
  if not self.UpWaitListState then
    self:UpWaitList()
  end
end

function GroupIconClass:UpWaitList()
  print("GroupIconClass:UpWaitList")
  if self.WaitUpList then
    self.UpWaitListState = true
    threadpool:work(function()
      while true do
        for k, v in pairs(self.WaitUpList) do
          local code, ret = BuddyManager:query_friend_info(v)
          if code == ErrorCode.OK then
            print("GroupIconClass:UpWaitList", v, ret)
            local tempData = self:CreateMemberData(v, ret)
            self:SetMemberData(v, tempData)
            self:RunUpGroupMembersIcon(v)
          end
          self.WaitUpList[k] = nil
          break
        end
        if #self.WaitUpList <= 0 then
          self.UpWaitListState = false
          self:SaveMembersData()
          return
        end
        threadpool:wait(2)
      end
    end)
  end
end

function GroupIconClass:CreateMemberData(uin, data)
  local tempData = {}
  tempData.RoleID = data.baseinfo and data.baseinfo.RoleInfo and data.baseinfo.RoleInfo.Model or 1
  tempData.SkinID = data.baseinfo and data.baseinfo.RoleInfo and data.baseinfo.RoleInfo.SkinID or 0
  tempData.Path = data.profile and data.profile.header and data.profile.header.url or nil
  tempData.AvtSeatInfo = nil
  if not tempData.Path and tempData.SkinID == 0 then
    local acode, aret = AccountManager:avatar_other_seat_info(uin, 0)
    if acode == ErrorCode.OK then
      tempData.AvtSeatInfo = aret
    end
  end
  tempData.HeadFrame = data.profile and data.profile.head_frame_id or 1
  return tempData
end

function GroupIconClass:AddUpGroupMembersIconList(uin, func, frameName)
  local data = {}
  data.Uin = uin
  data.FunctionName = func
  data.FrameName = frameName
  table.insert(self.UpGroupMembersIconList, data)
end

function GroupIconClass:RunUpGroupMembersIcon(uin)
  for k, v in pairs(self.UpGroupMembersIconList) do
    if v.Uin == uin then
      v.FunctionName(uin, v.FrameName)
      self.UpGroupMembersIconList[k] = nil
    end
  end
end

function GroupIconClass:GetHeadUpTime()
  if ns_version and ns_version.gchat and ns_version.gchat.update_time then
    return ns_version.gchat.update_time * 60 * 60
  end
  return 36000
end
