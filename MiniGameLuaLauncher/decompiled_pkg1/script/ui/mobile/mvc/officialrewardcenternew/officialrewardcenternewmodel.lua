local OfficialRewardCenterNewModel = Class("OfficialRewardCenterNewModel", ClassList.UIBaseModel)

function OfficialRewardCenterNewModel:Create(param)
  return ClassList.OfficialRewardCenterNewModel.new(param)
end

function OfficialRewardCenterNewModel:Init()
  self.data.reward_info = nil
  self.data.selected_index = 1
  self.data.everyday_gift_title = nil
  self.data.minibox_title = nil
  self.data.developer_server_title = nil
end

function OfficialRewardCenterNewModel:ResetGuanBanFuliData()
  if self.data then
    self.data.reward_info = nil
  end
end

function OfficialRewardCenterNewModel:GetData()
  local wait_count = 0
  if self.data.reward_info == nil or not next(self.data.reward_info) then
    while true do
      wait_count = wait_count + 1
      if ns_ma.server_ma_apiid1 and ns_ma.server_ma_apiid1[1] and ns_ma.reward_list and next(ns_ma.reward_list) or 60 < wait_count then
        break
      end
      threadpool:wait(1)
    end
  end
  self.data.reward_info = ns_ma.server_ma_apiid1
  local vtype = type(self.data.reward_info)
  if vtype == "table" and self.data.reward_info and next(self.data.reward_info) then
    self:SetByKey("everyday_gift_title", self.data.reward_info[1].title)
    self:SetByKey("minibox_title", self.data.reward_info[2].title)
    self:SetByKey("developer_server_title", self.data.reward_info.xianqian.title)
  end
  return self.data.reward_info
end

function OfficialRewardCenterNewModel:SetSelectedIndex(index)
  self.data.selected_index = index
end

function OfficialRewardCenterNewModel:GetSelectedIndex()
  return self.data.selected_index
end

function OfficialRewardCenterNewModel:GetGiftDataByPage(index)
  if 2 < index then
    print("========error page number=======", index)
  end
  return self.data.reward_info[index]
end

function OfficialRewardCenterNewModel:GetGuanBanEveryDayGift()
  return self.data.reward_info[1]
end

function OfficialRewardCenterNewModel:GetMiniBoxGift()
  return self.data.reward_info[2]
end

function OfficialRewardCenterNewModel:DeveloperServerAccesssRequest()
  return self.data.reward_info.xianqian
end

function OfficialRewardCenterNewModel:GetIndexByAction(action)
  if action and self.data.reward_info then
    for k, v in pairs(self.data.reward_info) do
      if v.action and v.action == action then
        if k == "xianqian" then
          return 3
        end
        return k
      end
    end
  end
  return 1
end
