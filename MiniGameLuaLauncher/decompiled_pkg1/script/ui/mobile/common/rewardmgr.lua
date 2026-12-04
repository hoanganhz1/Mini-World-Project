local RewardMgr = ClassEx("RewardMgr")

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

local instance

function RewardMgr:GetInst()
  if instance == nil then
    instance = ClassList.RewardMgr:instance()
    instance:AfterInit()
  end
  return instance
end

function RewardMgr:Init()
end

function RewardMgr:AfterInit()
  print("lwtaoP RewardMgr afterInit begin")
  self.data = {}
  self.data.showing = false
  self.data.rewardQueue = {}
  self.define = {}
  self.define.ShowTypeEnum = {
    SKIN = 1,
    HORSE = 2,
    AVATAR = 3,
    SKIN_CHIP = 4,
    HORSE_CHIP = 5,
    WEAPON_SKIN = 6,
    WEAPON_SKIN_CHIP = 7,
    HEAD_FRAME = 8,
    SPRAY_PAINT = 9,
    SPRAY_PAINT_CHIP = 10,
    BUBBLE = 11,
    BROADCAST = 12,
    TITLE = 13,
    MEMBER = 14,
    COUPON = 15,
    HEAD = 16,
    ACCOUNT_ITEM = 1000
  }
  self.define.DataTypeEnum = {
    mail_items = 1,
    task_reward = 2,
    autouse_update = 1000
  }
  self.define.PARSE_DATA_LIST = {
    [self.define.DataTypeEnum.mail_items] = {
      func = self.ParseMailItemsData
    },
    [self.define.DataTypeEnum.task_reward] = {
      func = self.ParseWelfareData
    },
    [self.define.DataTypeEnum.autouse_update] = {
      func = self.ParseAutoUseUpdateData
    }
  }
  self.define.DATA_UPDATE_LIST = {
    [self.define.ShowTypeEnum.WEAPON_SKIN] = {
      func = self.DataUpdateForWeaponSkin
    },
    [self.define.ShowTypeEnum.SPRAY_PAINT] = {
      func = self.DataUpdateForSprayPaint
    },
    [self.define.ShowTypeEnum.COUPON] = {
      func = self.DataUpdateForCoupon
    },
    [self.define.ShowTypeEnum.HEAD_FRAME] = {
      func = self.DataUpdateForHeadFrame
    },
    [self.define.ShowTypeEnum.MEMBER] = {
      func = self.DataUpdateForMember
    },
    [self.define.ShowTypeEnum.BROADCAST] = {
      func = self.DataUpdateForBroadcast
    },
    [self.define.ShowTypeEnum.TITLE] = {
      func = self.DataUpdateForTitle
    },
    [self.define.ShowTypeEnum.BUBBLE] = {
      func = self.DataUpdateForBubble
    },
    [self.define.ShowTypeEnum.HEAD] = {
      func = self.DataUpdateForHead
    }
  }
  self.define.REWARD_DISPLAY_LIST = {
    [self.define.ShowTypeEnum.WEAPON_SKIN] = {
      func = self.DisplayRewardForWeaponSkin
    },
    [self.define.ShowTypeEnum.SPRAY_PAINT] = {
      func = self.DisplayRewardForSprayPaint
    },
    [self.define.ShowTypeEnum.COUPON] = {
      func = self.DisplayRewardForCoupon
    },
    [self.define.ShowTypeEnum.HEAD_FRAME] = {
      func = self.DisplayRewardForHeadFrame
    },
    [self.define.ShowTypeEnum.MEMBER] = {
      func = self.DisplayRewardForMember
    },
    [self.define.ShowTypeEnum.BROADCAST] = {
      func = self.DisplayRewardForBroadcast
    },
    [self.define.ShowTypeEnum.TITLE] = {
      func = self.DisplayRewardForTitle
    },
    [self.define.ShowTypeEnum.BUBBLE] = {
      func = self.DisplayRewardForBubble
    },
    [self.define.ShowTypeEnum.ACCOUNT_ITEM] = {
      func = self.DisplayRewardForAccountItem
    },
    [self.define.ShowTypeEnum.HEAD] = {
      func = self.DisplayRewardForHead
    }
  }
  self.define.EVENT_NAME_LIST = {
    {
      eventName = "RewardMgr_ShowReward",
      handler = function()
        self:ShowReward()
      end
    },
    {
      eventName = "RewardMgr_CleanReward",
      handler = function()
        self:CleanReward()
      end
    }
  }
  self.eventHandlers = {}
  self:RegisterEvents()
  print("lwtaoP RewardMgr afterInit end")
end

function RewardMgr:RegisterEvents()
  self:UnregisterEvents()
  for k, eventItem in pairs(self.define.EVENT_NAME_LIST) do
    local eventName = eventItem.eventName
    local eventCall = eventItem.handler
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      if eventCall and type(eventCall) == "function" then
        eventCall()
      end
    end)
    self.eventHandlers[eventName] = handler
  end
  print("LwtaoP RewardMgr RegisterEvents", type(AccountManager.service))
  if AccountManager and type(AccountManager.service) == "table" then
    print("LwtaoP RewardMgr RegisterEvents do")
    AccountManager.service:listento("autouse_update", handler(self, self.OnItemAutoUseNotify))
  end
end

function RewardMgr:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function RewardMgr:OnItemAutoUseNotify(msg)
  print("lwtaoP OnItemAutoUseNotify", msg)
  if not msg or type(msg) ~= "table" then
    return
  end
  print("lwtaoP OnItemAutoUseNotify", msg.cmd)
  local cmd = msg.cmd
  if cmd == "autouse_update" then
    local ok, json = pcall(JSON.decode, JSON, msg.useinfo)
    if ok and type(json) == "table" then
      print("lwtaoP OnItemAutoUseNotify json", json)
      self:PushReward(json, self.define.DataTypeEnum.autouse_update, true)
    end
  end
end

function RewardMgr:SetShowing(show)
  self.data.showing = show
end

function RewardMgr:GetShowing()
  return self.data.showing
end

function RewardMgr:ParseRewardData(ret, dataType, doDataUpdate)
  if not ret or type(ret) ~= "table" or not dataType then
    return nil
  end
  local reward
  local t = self.define.PARSE_DATA_LIST[dataType]
  if t and type(t.func) == "function" then
    reward = t.func(self, ret, doDataUpdate)
  end
  return reward
end

function RewardMgr:ParseMailItemsData(rewardList, doDataUpdate)
  if type(rewardList) ~= "table" or type(rewardList.data) ~= "table" or not next(rewardList.data) then
    return nil
  end
  local data = {}
  local t = {}
  t.showType = self.define.ShowTypeEnum.ACCOUNT_ITEM
  t.title = rewardList.title or GetS(4090)
  t.desc = rewardList.desc or ""
  t.bUseOverSeasTemp = rewardList.bUseOverSeasTemp
  t.itemList = rewardList.data
  table.insert(data, t)
  if doDataUpdate then
    self:DataUpdate(data)
  end
  return data
end

function RewardMgr:ParseWelfareData(rewardList, doDataUpdate)
  if type(rewardList) ~= "table" or type(rewardList.data) ~= "table" or not next(rewardList.data) then
    return nil
  end
  local data = {}
  local t = {}
  t.showType = self.define.ShowTypeEnum.ACCOUNT_ITEM
  t.title = rewardList.title or GetS(4090)
  t.itemList = rewardList.data
  table.insert(data, t)
  if doDataUpdate then
    self:DataUpdate(data)
  end
  return data
end

function RewardMgr:ParseAutoUseUpdateData(ret, doDataUpdate)
  local data = {}
  for k, v in pairs(ret or {}) do
    for kk, vv in pairs(v) do
      vv.showType = tonumber(k)
      vv.itemnum = math.max(vv.itemnum or 0, 1)
      table.insert(data, vv)
    end
  end
  if doDataUpdate then
    self:DataUpdate(data)
  end
  return data
end

function RewardMgr:DataUpdate(data)
  if not data or type(data) ~= "table" or not next(data) then
    return
  end
  for k, v in pairs(data) do
    local t = self.define.DATA_UPDATE_LIST[v.showType]
    if t and type(t.func) == "function" then
      t.func(self, v)
    end
  end
end

function RewardMgr:DataUpdateForWeaponSkin(data)
  print("LwtaoP RewardMgr:DataUpdateForWeaponSkin ", data)
  local itemId = data.itemid or 0
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef then
    local skinID = itemDef.ShowId or 0
    local expired = data.expiredtime or 0
    GetInst("ShopDataManager"):UpdateWeaponSkin(skinID, expired)
  end
end

function RewardMgr:DataUpdateForSprayPaint(data)
  print("LwtaoP RewardMgr:DataUpdateForSprayPaint ", data)
  GetInst("ShopPaintDataManager"):RequestOwnedInfo(true)
end

function RewardMgr:DataUpdateForCoupon(data)
  print("LwtaoP RewardMgr:DataUpdateForCoupon ", data)
end

function RewardMgr:DataUpdateForHeadFrame(data)
  print("LwtaoP RewardMgr:DataUpdateForHeadFrame ", data)
end

function RewardMgr:DataUpdateForMember(data)
  print("LwtaoP RewardMgr:DataUpdateForMember ", data)
  local expired = data.expiredtime or 0
  GetInst("MembersSysMgr"):UpdateMembersRepiredtime(expired)
end

function RewardMgr:DataUpdateForBroadcast(data)
  print("LwtaoP RewardMgr:DataUpdateForBroadcast ", data)
  GetInst("BroadcastMgr"):ReqBroadcastData()
end

function RewardMgr:DataUpdateForTitle(data)
  print("LwtaoP RewardMgr:DataUpdateForTitle ", data)
end

function RewardMgr:DataUpdateForBubble(data)
  print("LwtaoP RewardMgr:DataUpdateForBubble ", data)
  local itemId = data.itemid or 0
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef then
    local id = itemDef.ShowId or 0
    local timeout = data.expiredtime or 0
    GetInst("ChatBubbleMgr"):UpdateBubbleDataById(id, timeout)
  end
end

function RewardMgr:DataUpdateForHead(data)
  print("LwtaoP RewardMgr:DataUpdateForBubble ", data)
  GetInst("HeadInfoSysMgr"):SetPlayerRoleHeadInfo()
end

function RewardMgr:DisplayReward(data)
  print("lwtaoP DisplayReward", data)
  if not data or not data.showType then
    return false
  end
  local t = self.define.REWARD_DISPLAY_LIST[data.showType]
  local realShow = false
  if t and type(t.func) == "function" then
    realShow = t.func(self, data)
  end
  return realShow
end

function RewardMgr:DisplayRewardForWeaponSkin(data)
  print("LwtaoP RewardMgr:DisplayRewardForWeaponSkin ", data)
  local itemId = data.itemid or 0
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef then
    local skinID = itemDef.ShowId or 0
    local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(skinID)
    if weaponDef then
      local _weaponDef = weaponDef
      _weaponDef.Name = itemDef and itemDef.Name or "NULL"
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/c_shop",
        "miniui/miniworld/UIEditor"
      })
      GetInst("MiniUIManager"):OpenUI("weaponGain", "miniui/miniworld/weaponGain", "weaponGainAutoGen", {weaponDef = _weaponDef})
      return true
    end
  end
  return false
end

function RewardMgr:DisplayRewardForSprayPaint(data)
  print("LwtaoP RewardMgr:DisplayRewardForSprayPaint ", data)
  GetInst("UIManager"):Open("ShopGain", {
    gainType = 7,
    id = data.itemid or 0
  })
  return true
end

function RewardMgr:DisplayRewardForCoupon(data)
  print("LwtaoP RewardMgr:DisplayRewardForCoupon ", data)
  
  local function callback()
    SandboxLua.eventDispatcher:Emit(nil, "RewardMgr_ShowReward", MNSandbox.SandboxContext())
  end
  
  SetGameRewardFrameInfo(GetS(170200), {
    {
      id = data.itemid or 0,
      num = data.itemnum or 1
    }
  }, "", callback)
  return true
end

function RewardMgr:DisplayRewardForHeadFrame(data)
  print("LwtaoP RewardMgr:DisplayRewardForHeadFrame ", data)
  
  local function callback()
    SandboxLua.eventDispatcher:Emit(nil, "RewardMgr_ShowReward", MNSandbox.SandboxContext())
  end
  
  SetGameRewardFrameInfo(GetS(170201), {
    {
      id = data.itemid or 0,
      num = data.itemnum or 1
    }
  }, "", callback)
  return true
end

function RewardMgr:DisplayRewardForMember(data)
  print("LwtaoP RewardMgr:DisplayRewardForMember ", data)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_OrderSwitch"
  })
  GetInst("MiniUIManager"):OpenUI("VipAward", "miniui/miniworld/OrderSwitch", "VipAwardAutoGen")
  return true
end

function RewardMgr:DisplayRewardForBroadcast(data)
  print("LwtaoP RewardMgr:DisplayRewardForBroadcast ", data)
  GetInst("UIManager"):Open("ShopGain", {
    gainType = 10,
    id = data.itemid
  })
  return true
end

function RewardMgr:DisplayRewardForTitle(data)
  print("LwtaoP RewardMgr:DisplayRewardForTitle ", data)
  return fasle
end

function RewardMgr:DisplayRewardForBubble(data)
  print("LwtaoP RewardMgr:DisplayRewardForBubble ", data)
  GetInst("UIManager"):Open("ShopGain", {
    gainType = 9,
    id = data.itemid or 0
  })
  return true
end

function RewardMgr:DisplayRewardForHead(data)
  print("LwtaoP RewardMgr:DisplayRewardForBubble ", data)
  
  local function callback()
    SandboxLua.eventDispatcher:Emit(nil, "RewardMgr_ShowReward", MNSandbox.SandboxContext())
  end
  
  SetGameRewardFrameInfo(GetS(170201), {
    {
      id = data.itemid or 0,
      num = data.itemnum or 1
    }
  }, "", callback)
  return true
end

function RewardMgr:DisplayRewardForAccountItem(data)
  print("LwtaoP RewardMgr:DisplayRewardForAccountItem ", data)
  if not data or data.showType ~= self.define.ShowTypeEnum.ACCOUNT_ITEM then
    return
  end
  local list = data.itemList or {}
  local title = data.title or GetS(4090)
  local desc = data.desc or ""
  local bUseOverSeasTemp = data.bUseOverSeasTemp
  
  local function callback()
    SandboxLua.eventDispatcher:Emit(nil, "RewardMgr_ShowReward", MNSandbox.SandboxContext())
  end
  
  SetGameRewardFrameInfo(title, list, desc, callback, nil, bUseOverSeasTemp)
  return true
end

function RewardMgr:SortQueueReward()
  local ShowTypeEnum = self.define.ShowTypeEnum
  local sortIdxTab = {
    [ShowTypeEnum.SKIN] = 1,
    [ShowTypeEnum.AVATAR] = 2,
    [ShowTypeEnum.WEAPON_SKIN] = 3,
    [ShowTypeEnum.SPRAY_PAINT] = 4,
    [ShowTypeEnum.BUBBLE] = 5,
    [ShowTypeEnum.BROADCAST] = 6,
    [ShowTypeEnum.HEAD_FRAME] = 7,
    [ShowTypeEnum.MEMBER] = 8,
    [ShowTypeEnum.COUPON] = 9,
    [ShowTypeEnum.ACCOUNT_ITEM] = 1000
  }
  print("LwtaoP SortQueueReward before", self.data.rewardQueue)
  table.sort(self.data.rewardQueue, function(a, b)
    local sortIdxA = sortIdxTab[a.showType] or 1001
    local sortIdxB = sortIdxTab[b.showType] or 1001
    return sortIdxA < sortIdxB
  end)
  print("LwtaoP SortQueueReward after", self.data.rewardQueue)
end

function RewardMgr:PushReward(ret, dataType, doDataUpdate)
  local reward = self:ParseRewardData(ret, dataType, doDataUpdate)
  if reward and next(reward) then
    print("lwtaoP PushReward", reward)
    for k, v in pairs(reward) do
      table.insert(self.data.rewardQueue, v)
    end
    print("lwtaoP PushReward", self.data.rewardQueue)
  end
  self:SortQueueReward()
  self:ShowReward(true)
end

function RewardMgr:ShowReward(checkIsShowing)
  print("lwtaoP ShowReward")
  local isEmpty = self:IsRewardQueueEmpty()
  local isShowing = self:GetShowing()
  if isEmpty then
    self:SetShowing(false)
    return
  end
  if not checkIsShowing or checkIsShowing and not isShowing then
    local rewardData = self:PopReward()
    print("lwtaoP ShowReward data ", rewardData)
    if rewardData then
      local realShow = self:DisplayReward(rewardData)
      if realShow then
        self:SetShowing(true)
      else
        self:ShowReward(checkIsShowing)
      end
    end
  end
end

function RewardMgr:CleanReward()
  self.data.rewardQueue = {}
end

function RewardMgr:PopReward()
  if not self.data.rewardQueue or not next(self.data.rewardQueue) then
    return nil
  end
  local reward = table.remove(self.data.rewardQueue, 1)
  return reward
end

function RewardMgr:IsRewardQueueEmpty()
  if self.data.rewardQueue and next(self.data.rewardQueue) then
    return false
  end
  return true
end

function RewardMgr:GetDataTypeEnum()
  return self.define.DataTypeEnum
end

RewardMgr:GetInst()
