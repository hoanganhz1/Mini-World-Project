local OnlineFriendModel = Class("OnlineFriendModel", ClassList.UIBaseModel)

function OnlineFriendModel:Create(param)
  return ClassList.OnlineFriendModel.new(param)
end

function OnlineFriendModel:Init(param)
  self.super:Init(param)
  self.friends = {}
  self.friendNum = 0
  self.friendTotalNum = 0
end

function OnlineFriendModel:GetFriends()
  if #self.friends == 0 then
    self.friends, self.friendNum, self.friendTotalNum = GetInst("OnlineFriendDataMgr"):GetFriends()
  end
  return self.friends, self.friendNum, self.friendTotalNum
end

function OnlineFriendModel:UpdateFriendsItemData(friData, state)
  local fridUpdateUin
  if state == GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().add then
    self.friendNum = self.friendNum + 1
    table.insert(self.friends, friData)
    return
  elseif state == GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().offline then
    self.friendNum = self.friendNum - 1
    fridUpdateUin = friData.uin
  elseif state == GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().remove then
    self.friendNum = self.friendNum - 1
    self.friendTotalNum = self.friendTotalNum - 1
    fridUpdateUin = friData
  else
    fridUpdateUin = friData.uin
  end
  for i = 1, #self.friends do
    local recordFriData = self.friends[i]
    if fridUpdateUin == recordFriData.uin then
      if state == GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().remove or state == GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().offline then
        table.remove(self.friends, i)
      elseif state == GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().update then
        self.friends[i] = deep_copy_table(friData)
      end
      return
    end
  end
end

function OnlineFriendModel:ReqRoleBattlePass(uin, callBack)
  if "function" ~= type(callBack) then
    function callBack()
    end
  end
  threadpool:work(function()
    local level = ReqBattlePassFriendLevel and ReqBattlePassFriendLevel(uin) or 0
    callBack(level, uin)
  end)
end

function OnlineFriendModel:ReqRoleRoleAchieve(uin, callBack)
  local url_ = g_http_common .. "/miniw/achieve?act=query_others_achieve_task&op_uin=" .. uin .. "&" .. http_getS1()
  if "function" ~= type(callBack) then
    function callBack()
    end
  end
  
  local function cb(ret, uin)
    if ret and ret.ret == 0 then
      local achieveData = ret.data[1].used_achieve
      if achieveData and next(achieveData) ~= nil then
        callBack(achieveData, uin)
      end
    end
  end
  
  ns_http.func.rpc(url_, cb, uin, nil, true)
end

function OnlineFriendModel:ReqRoleBattlePass(uin, callBack)
  if "function" ~= type(callBack) then
    function callBack()
    end
  end
  threadpool:work(function()
    local level = ReqBattlePassFriendLevel and ReqBattlePassFriendLevel(uin) or 0
    callBack(level, uin)
  end)
end

function OnlineFriendModel:CheckInitBestPartnerInfo(uin, callfun)
  if GetInst("BestPartnerDataMgr") then
    GetInst("BestPartnerDataMgr"):GetIsPartnerAndPartnerInfoByUin(function(isPartner, PartnerInfo)
      if callfun then
        callfun(PartnerInfo)
      end
    end, uin)
  end
end

function OnlineFriendModel:ReqRoleProfile(uin, callBack)
  if "function" ~= type(callBack) then
    function callBack()
    end
  end
  t_exhibition:GetPlayerProfileByUin(uin, function(ret)
    bNeedWaiting = false
    local tempCache = {}
    if ret and ret.profile and next(ret.profile) then
      t_exhibition.setRetToPoolByUin(ret, uin)
      local profile = ret.profile
      if profile then
        tempCache.expert = profile.expert
      end
    end
    callBack(tempCache)
  end, nil)
end
