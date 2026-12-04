MapRewardClass = {
  RewardWidCache = {},
  RequestRewardCallBack,
  SetMapsReward = function(self, owid, uin, nickName, frameId)
  end,
  RequestCheckMapsReward = function(self, owid)
  end,
  RespCheckMapsReward = function(self, t_ret)
  end,
  UpWidIntoCache = function(self, wid, state)
  end,
  GetRewardState = function(self, wid)
  end,
  MapTotlaScore = {},
  SetMapTotlaScore = function(self, wid, score)
  end,
  GetMapTotlaScore = function(self, wid)
  end,
  ElectBlockIndex = 0,
  GetElectBlockIndex = function(self)
  end,
  SetElectBlockIndex = function(self, index)
  end,
  PlayWid = 0,
  GetPlayWid = function(self)
  end,
  SetPlayWid = function(self, wid)
  end,
  ReqMapAuthorInfo = function(self, wid)
  end,
  SetAuthorUin = function(slef, uin)
  end,
  GetAuthorUin = function(slef, uin)
  end,
  SetNickName = function(self, nickName)
  end,
  GetNickName = function(self)
  end,
  SetHeadIcon = function(self, path)
  end,
  GetHeadIcon = function(self)
  end,
  SetHeadFrameId = function(self, id)
  end,
  GetHeadFrameId = function(self)
  end,
  AuthorClass = 1,
  DeveloperConfig = {},
  GetDeveloperConfig = function(self)
  end,
  GetDevRewardItemID = function(self, devGrade)
  end,
  GetDevRewardItemInfo = function(self, itemID)
  end,
  DeveloperInfo = {},
  UpDeveloperInfo = function(self, uin, info)
  end,
  GetDeveloperInfo = function(self, uin)
  end,
  RequestDeveloperClass = function(self, uin)
  end,
  GetAuthorClass = function(self)
  end,
  SetAuthorClass = function(self, class)
  end,
  RewardItemInfo = {
    ItemID = 0,
    Name = "",
    CostType = 0,
    CostNum = 0,
    PresentList = "",
    PresentNumList = "",
    BlockValue = 0
  },
  SetRewardItemInfo = function(self)
  end,
  GetRewardItemInfo = function(self)
  end,
  RequestRewardMaps = function(self)
  end,
  ResetRewardData = function(self)
  end
}

function MapRewardClass:IsOpen()
  return if_open_reward()
end

function MapRewardClass:UpWidIntoCache(state, wid)
  wid = wid or self:GetPlayWid()
  if wid and state then
    print("MapRewardClass:UpWidIntoCache1", self.RewardWidCache, wid, self.RewardWidCache[wid])
    if not self.RewardWidCache[wid] then
      self.RewardWidCache[wid] = {}
      print("MapRewardClass:UpWidIntoCache2")
    end
    self.RewardWidCache[wid].state = state
    print("MapRewardClass:UpWidIntoCache3", self.RewardWidCache[wid])
  end
end

function MapRewardClass:GetRewardState(wid)
  wid = wid or self:GetPlayWid()
  print("MapRewardClass:GetRewardState", wid, self.RewardWidCache[wid])
  if self.RewardWidCache[wid] then
    return self.RewardWidCache[wid].state
  end
  return 2
end

function MapRewardClass:SetMapsReward(owid, uin, nickName, frameId)
  print("MapRewardClass:SetMapsReward", owid, uin, nickName)
  self:SetPlayWid(owid)
  self:SetAuthorUin(uin)
  self:SetNickName(nickName)
  self:SetHeadFrameId(frameId)
  print("MapRewardClass:SetMapsReward2", MapRewardClass.RewardWidCache)
  if uin == AccountManager:getUin() then
    self:UpWidIntoCache(2, owid)
    if self.RequestRewardCallBack then
      self.RequestRewardCallBack()
      self.RequestRewardCallBack = nil
    end
  else
    self:RequestCheckMapsReward(owid)
  end
end

function MapRewardClass:SetMapTotlaScore(score, wid)
  wid = wid or self:GetPlayWid()
  if wid and score then
    self.MapTotlaScore[wid] = score
  end
end

function MapRewardClass:GetMapTotlaScore(wid)
  wid = wid or self:GetPlayWid()
  if self.MapTotlaScore[wid] then
    return self.MapTotlaScore[wid]
  end
  return 0
end

function MapRewardClass:GetElectBlockIndex()
  return self.ElectBlockIndex
end

function MapRewardClass:SetElectBlockIndex(index)
  self.ElectBlockIndex = index
end

function MapRewardClass:UpDeveloperInfo(uin, info)
  self.DeveloperInfo[uin] = info
end

function MapRewardClass:GetDeveloperInfo(uin)
  return self.DeveloperInfo[uin]
end

function MapRewardClass:RequestDeveloperClass(uin)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = 10
  local seq = gen_gid()
  
  function call_back(ret_)
    local class = 0
    if ret_ and ret_.ret == 0 and ret_.data and ret_.data.creator then
      local creator = ret_.data.creator
      class = creator.level
    end
    threadpool:notify(seq, ErrorCode.OK, class)
  end
  
  local url_ = g_http_root_map .. "miniw/profile?act=getCreatorInfo&op_uin=" .. uin .. "&" .. http_getS1Map()
  ns_http.func.rpc(url_, call_back, nil, nil, true)
  return threadpool:wait(seq, timeout)
end

function MapRewardClass:SetAuthorUin(uin, wid)
  wid = wid or self:GetPlayWid()
  if uin and wid then
    if not self.RewardWidCache[wid] then
      self.RewardWidCache[wid] = {}
    end
    self.RewardWidCache[wid].uin = uin
  end
end

function MapRewardClass:GetAuthorUin(wid)
  wid = wid or self:GetPlayWid()
  if wid and self.RewardWidCache[wid] then
    return self.RewardWidCache[wid].uin
  end
  return nil
end

function MapRewardClass:SetNickName(nickName, wid)
  wid = wid or self:GetPlayWid()
  if nickName and wid then
    if not self.RewardWidCache[wid] then
      self.RewardWidCache[wid] = {}
    end
    self.RewardWidCache[wid].nickName = nickName
  end
end

function MapRewardClass:GetNickName(wid)
  wid = wid or self:GetPlayWid()
  if wid and self.RewardWidCache[wid] then
    return self.RewardWidCache[wid].nickName
  end
  return nil
end

function MapRewardClass:SetHeadIcon(path, wid)
  wid = wid or self:GetPlayWid()
  if path and wid then
    if not self.RewardWidCache[wid] then
      self.RewardWidCache[wid] = {}
    end
    self.RewardWidCache[wid].headIcon = path
  end
end

function MapRewardClass:GetHeadIcon(wid)
  wid = wid or self:GetPlayWid()
  if wid and self.RewardWidCache[wid] then
    return self.RewardWidCache[wid].headIcon
  end
  return nil
end

function MapRewardClass:SetHeadFrameId(id, wid)
  wid = wid or self:GetPlayWid()
  if id and wid then
    if not self.RewardWidCache[wid] then
      self.RewardWidCache[wid] = {}
    end
    self.RewardWidCache[wid].headFrameId = id
  end
end

function MapRewardClass:GetHeadFrameId(wid)
  wid = wid or self:GetPlayWid()
  if wid and self.RewardWidCache[wid] then
    return self.RewardWidCache[wid].headFrameId
  end
  return nil
end

function MapRewardClass:GetAuthorClass(uin)
  uin = uin or self:GetAuthorUin()
  if self.DeveloperInfo[uin] then
    return self.DeveloperInfo[uin].Class
  end
  getglobal("ArchiveGradeFrameRewardBtn"):Disable()
  local code, class = self:RequestDeveloperClass(uin)
  class = class or 0
  getglobal("ArchiveGradeFrameRewardBtn"):Enable()
  local info = {}
  info.Class = class
  self:UpDeveloperInfo(uin, info)
  return self.DeveloperInfo[uin].Class
end

function MapRewardClass:SetAuthorClass(class)
  self.AuthorClass = class
end

function MapRewardClass:RequestCheckMapsReward(owid)
  local ret, wid = check_wid2(owid)
  print("MapRewardModel:RequestCheckMapsReward1", owid, ret, wid)
  if ret then
    self:SetPlayWid(wid)
    if self:GetRewardState(wid) == 0 or self:GetRewardState(wid) == 1 then
      if self.RequestRewardCallBack then
        self.RequestRewardCallBack()
        self.RequestRewardCallBack = nil
      end
    else
      local url = mapservice.getserver() .. "/miniw/map/?act=check_if_tipped"
      url = url .. "&wid=w" .. wid
      url = UrlAddAuth(url)
      print("MapRewardModel:RequestCheckMapsReward2", url)
      
      local function Reward_CallBack(t_ret)
        print("MapRewardModel:RequestCheckMapsReward3", t_ret)
        MapRewardClass:RespCheckMapsReward(t_ret)
        return
      end
      
      ns_http.func.rpc(url, Reward_CallBack, nil, nil, true)
    end
  end
end

function MapRewardClass:RespCheckMapsReward(t_ret)
  if type(t_ret) ~= "table" then
    return
  end
  if t_ret.ret == 0 then
    self:UpWidIntoCache(0)
  elseif t_ret.ret == 1 then
    self:UpWidIntoCache(1)
  else
    self:UpWidIntoCache(2)
  end
  print("RespCheckMapsReward2", self.RequestRewardCallBack)
  if self.RequestRewardCallBack then
    self.RequestRewardCallBack()
    self.RequestRewardCallBack = nil
  end
end

function MapRewardClass:RequestRewardMaps()
  local wid = self:GetPlayWid()
  local tip = self:GetElectBlockIndex()
  local itemID = self:GetRewardItemInfo().ItemID
  local itemNum = 1
  local url = mapservice.getserver() .. "/miniw/map/?act=tip_map"
  url = url .. "&wid=" .. wid .. "&tip=" .. tip .. "&item_id=" .. itemID .. "&item_num=" .. itemNum
  url = UrlAddAuth(url)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  ns_http.func.rpc(url, function(ret)
    threadpool:notify(seq, ErrorCode.OK, ret)
  end, nil, nil, true)
  return threadpool:wait(seq, timeout)
end

function MapRewardClass:GetPlayWid()
  return self.PlayWid
end

function MapRewardClass:SetPlayWid(wid)
  self.PlayWid = wid
end

function MapRewardClass:ReqMapAuthorInfo(wid)
  wid = wid or self:GetPlayWid()
  if MapRewardClass:GetNickName(wid) then
    return 0
  end
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  local url = mapservice.getserver() .. "/miniw/map/?act=get_map_list_info&fn_list=" .. wid
  if ns_SRR and ns_SRR.cloud_mode == 1 then
    url = url .. "&cloud=1"
  end
  url = UrlAddAuth(url)
  
  local function call_back(ret)
    local code = 1
    print("MapRewardClass:ReqMapAuthorInfo1", ret)
    if ret and ret[wid] and ret[wid].select then
      code = 0
      local info = ret[wid].select
      print("MapRewardClass:ReqMapAuthorInfo", wid, info.uin, info.uin_name, info.uin_icon)
      self:SetAuthorUin(info.uin, wid)
      self:SetNickName(info.uin_name, wid)
      self:SetHeadIcon("ui/roleicons/" .. info.uin_icon .. ".png", wid)
    end
    threadpool:notify(seq, ErrorCode.OK, code)
  end
  
  ns_http.func.rpc(url, call_back, nil, nil, true)
  return threadpool:wait(seq, timeout)
end

function MapRewardClass:GetDeveloperConfig()
  return loadwwwcache("res.Developer")
end

function MapRewardClass:GetDevRewardItemID(devGrade)
  local itemIDTab = {}
  local limit = self:GetDeveloperConfig().LimitGoods
  print("MapRewardClass:GetDevRewardItemID2", #limit, limit)
  for k, v in pairs(limit) do
    if devGrade >= v.LevelLimit then
      table.insert(itemIDTab, v.ItemID)
    end
  end
  print("MapRewardClass:GetDevRewardItemID3", itemIDTab)
  return itemIDTab
end

function MapRewardClass:GetDevRewardItemInfo(itemID)
  local limit = self:GetDeveloperConfig().LimitGoods
  for k, v in pairs(limit) do
    if v.ItemID == itemID then
      return v
    end
  end
end

function MapRewardClass:SetRewardItemInfo(itemID)
  local devConfig = self:GetDevRewardItemInfo(itemID)
  if devConfig then
    self.RewardItemInfo.ItemID = tonumber(itemID)
    self.RewardItemInfo.Name = ItemDefCsv:get(tonumber(itemID)).Name
    self.RewardItemInfo.CostType = tonumber(devConfig.CostType)
    self.RewardItemInfo.CostNum = tonumber(devConfig.CostNum)
    self.RewardItemInfo.PresentList = devConfig.PresentList
    self.RewardItemInfo.PresentNumList = devConfig.PresentNumList
    self.RewardItemInfo.BlockValue = devConfig.BlockValue
  end
end

function MapRewardClass:GetRewardItemInfo()
  return self.RewardItemInfo
end

function MapRewardClass:RewardMap()
  local code, result = MapRewardClass:RequestRewardMaps()
  print("MapRewardClass:RewardMap", result)
  if result then
    if result.ret == 0 then
      ShowGameTips(GetS(21790), 3)
      MapRewardClass:UpWidIntoCache(1)
      getglobal("ArchiveGradeFrameRewardBtn"):Hide()
      getglobal("ArchiveGradeFrameRewardedTex"):Show()
      getglobal("ArchiveGradeFrameRewardedTxt"):Show()
      local itemInfo = MapRewardClass:GetRewardItemInfo()
      local score = self:GetMapTotlaScore()
      print("MapRewardClass:RewardMap2", score, itemInfo.BlockValue)
      if itemInfo.BlockValue then
        score = score + itemInfo.BlockValue
        self:SetMapTotlaScore(score)
      end
      MapRewardClass:SetMapTotlaScore(score)
      getglobal("ArchiveGradeFrameRewardedNumNum"):SetText(score)
      OpenMapRewardMessageBox()
      if itemInfo.PresentList and 0 < string.len(itemInfo.PresentList) then
        local presentId = itemInfo.PresentList
        local presentNum = itemInfo.PresentNumList
        local itemInfo = {}
        itemInfo[1] = {}
        itemInfo[1].id = tonumber(presentId)
        itemInfo[1].num = tonumber(presentNum)
        SetGameRewardFrameInfo(GetS(21789), itemInfo, GetS(21811))
      end
      GetInst("UIManager"):GetCtrl("MapReward"):RewardSelectFrameCloseBtnClicked()
      NewBattlePassEventOnTrigger("deliverchunk")
    elseif result.ret == 5 then
      ShowGameTips(GetS(21830))
    else
      ShowGameTipsWithoutFilter(GetS(4729) .. result.ret)
    end
  else
    ShowGameTipsWithoutFilter(GetS(4729) .. result.ret)
  end
end

function MapRewardClass:ResetRewardData()
  self.RewardWidCache = nil
  self.RewardWidCache = {}
  self.PlayWid = 0
  self.AuthorUin = 0
  self.NickName = ""
  self.AuthorClass = 1
  self.DeveloperInfo = nil
  self.DeveloperInfo = {}
end
