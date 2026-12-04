local HomelandShopOpenBoxModel = Class("HomelandShopOpenBoxModel", ClassList.UIBaseModel)

function HomelandShopOpenBoxModel:Create(param)
  return ClassList.HomelandShopOpenBoxModel.new(param)
end

function HomelandShopOpenBoxModel:Init(param)
  self.data = {}
  self.define = param.define
  self.data.IsSkipTick = false
  self.data.RewardNum = 0
  self.data.CurResultPage = 1
end

function HomelandShopOpenBoxModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self:SetRewards()
end

function HomelandShopOpenBoxModel:GetIncomingParam()
  return self.data.incomingParam
end

function HomelandShopOpenBoxModel:Get()
  return self.data
end

function HomelandShopOpenBoxModel:GetByKey(key)
  return self.data[key]
end

function HomelandShopOpenBoxModel:SetByKey(key, data)
  self.data[key] = data
end

function HomelandShopOpenBoxModel:SetRewards()
  Log("HomelandShopOpenBoxModel:SetRewards")
  self.data.Rewards = {
    [1] = {
      [1] = {},
      [2] = {},
      [3] = {},
      [4] = {}
    },
    [2] = {
      [1] = {},
      [2] = {},
      [3] = {},
      [4] = {}
    },
    [3] = {
      [1] = {}
    }
  }
  self.data.BestQuality = 1
  self.data.RewardNum = 0
  if self.data.incomingParam.playing_bag_items then
    for k, v in pairs(self.data.incomingParam.playing_bag_items) do
      local tid, tHomeItemDef, tItemDef, tNum
      if v.id then
        tid = v.id
        tNum = v.num
      else
        tid = v.item_id
        tNum = v.goods_num
      end
      tHomeItemDef = DefMgr:getHomeItemDef(tid)
      tItemDef = ItemDefCsv:get(tid)
      if tHomeItemDef and tItemDef then
        table.insert(self.data.Rewards[1][tHomeItemDef.Quality + 1], {
          ItemID = tid,
          HomeItemDef = tHomeItemDef,
          ItemDef = tItemDef,
          ItemNum = tNum,
          isPetUse = v.isPetUse or 0
        })
        self.data.RewardNum = self.data.RewardNum + tNum
        if tHomeItemDef.Quality + 1 > self.data.BestQuality then
          self.data.BestQuality = tHomeItemDef.Quality + 1
        end
      end
    end
  end
  if self.data.incomingParam.building_bag_items then
    for k, v in pairs(self.data.incomingParam.building_bag_items) do
      local tid, tHomeItemDef, tItemDef, tNum
      if v.id then
        tid = v.id
        tNum = v.num
      else
        tid = v.item_id
        tNum = v.goods_num
      end
      tHomeItemDef = DefMgr:getHomeItemDef(tid)
      tItemDef = ItemDefCsv:get(tid)
      if tHomeItemDef and tItemDef then
        table.insert(self.data.Rewards[2][tHomeItemDef.Quality + 1], {
          ItemID = tid,
          HomeItemDef = tHomeItemDef,
          ItemDef = tItemDef,
          ItemNum = tNum,
          isPetUse = v.isPetUse or -1
        })
        self.data.RewardNum = self.data.RewardNum + tNum
        if tHomeItemDef.Quality + 1 > self.data.BestQuality then
          self.data.BestQuality = tHomeItemDef.Quality + 1
        end
      end
    end
  end
  if self.data.incomingParam.coin_items then
    for k, v in pairs(self.data.incomingParam.coin_items) do
      local tid, tHomeItemDef, tItemDef, tNum
      if v.id then
        tid = v.id
        tNum = v.num
      else
        tid = v.item_id
        tNum = v.goods_num
      end
      tHomeItemDef = DefMgr:getHomeItemDef(tid)
      tItemDef = ItemDefCsv:get(tid)
      if tHomeItemDef and tItemDef then
        table.insert(self.data.Rewards[3][1], {
          ItemID = tid,
          HomeItemDef = tHomeItemDef,
          ItemDef = tItemDef,
          ItemNum = tNum,
          isPetUse = v.isPetUse or -1
        })
        self.data.RewardNum = self.data.RewardNum + tNum
      end
    end
  end
end

function HomelandShopOpenBoxModel:GetRewards()
  return self.data.Rewards
end

function HomelandShopOpenBoxModel:SetSkipTick(flag)
  self.data.IsSkipTick = flag
end

function HomelandShopOpenBoxModel:GetSkipTick()
  return self.data.IsSkipTick
end

function HomelandShopOpenBoxModel:SetDetailList()
  Log("HomelandShopOpenBoxModel:SetDetailList")
  self.data.DetailList = {}
  for i = 1, #self.data.Rewards - 1 do
    local v = self.data.Rewards[i]
    for j = 3, 4 do
      local w = v[j]
      for _, u in pairs(w) do
        table.insert(self.data.DetailList, u)
      end
    end
  end
end

function HomelandShopOpenBoxModel:GetDetailList()
  return self.data.DetailList
end

function HomelandShopOpenBoxModel:GetRewardNum()
  return self.data.RewardNum
end

function HomelandShopOpenBoxModel:GetCurResultPage()
  return self.data.CurResultPage
end

function HomelandShopOpenBoxModel:SetCurResultPage(pageId)
  self.data.CurResultPage = pageId
end

function HomelandShopOpenBoxModel:IsDrawPet()
  return #self.data.incomingParam.playing_bag_items > 0 and not self.data.incomingParam.isDunHuang
end

function HomelandShopOpenBoxModel:IsDunHuang()
  return self.data.incomingParam.isDunHuang
end
