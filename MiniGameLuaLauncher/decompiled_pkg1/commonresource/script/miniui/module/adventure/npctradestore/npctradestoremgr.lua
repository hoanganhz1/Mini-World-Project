local NpcTradeStoreMgr = ClassEx("NpcTradeStoreMgr")
_G.NPC_TRADE_DEFINE = {TERRAINID = 12627, STARID = 14001}

function NpcTradeStoreMgr:Init()
  self.terrainIDMap = {
    [1039] = 2,
    [1002] = 3,
    [1013] = 3,
    [1008] = 4,
    [1056] = 4,
    [1057] = 4,
    [1058] = 4,
    [1059] = 4,
    [1060] = 4,
    [1061] = 4,
    [1062] = 4,
    [1063] = 4,
    [1010] = 4,
    [1016] = 4,
    [1019] = 5
  }
  self.TraderErrorCode = {
    OK = 0,
    NoPlayer = 1000,
    NoGoods = 1001,
    NotEnoughGoods = 1002,
    NotEnough = 1003,
    NotFound = 1004,
    UnknowErr = 4000
  }
end

local instance

function NpcTradeStoreMgr:GetInst()
  if instance == nil then
    instance = ClassList.NpcTradeStoreMgr.instance()
  end
  return instance
end

function NpcTradeStoreMgr:GetCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("NpcTradeStoreAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end

function NpcTradeStoreMgr:OpenUI(param)
  if not param then
    return
  end
  self:CloseUI()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/adventure",
    "miniui/miniworld/common",
    "miniui/miniworld/c_ingame",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("NpcTradeStore", "miniui/miniworld/adventure/", "NpcTradeStoreAutoGen", param)
end

function NpcTradeStoreMgr:CloseUI()
  local autogen = GetInst("MiniUIManager"):GetUI("NpcTradeStoreAutoGen")
  if autogen and autogen.ctrl then
    GetInst("MiniUIManager"):CloseUI("NpcTradeStoreAutoGen")
  end
end

function NpcTradeStoreMgr:IsShown()
  return GetInst("MiniUIManager"):IsShown("NpcTradeStoreAutoGen")
end

function NpcTradeStoreMgr:getPlayerByUin(objid)
  local player
  objid = tonumber(objid)
  if objid then
    if objid == 0 then
      player = CurMainPlayer
    elseif WorldMgr and WorldMgr.getPlayerByUin then
      player = WorldMgr:getPlayerByUin(objid)
    elseif CurWorld then
      player = CurWorld:getActorMgr():findPlayerByUin(objid)
    end
  end
  return player
end

function NpcTradeStoreMgr:OpenNpcTraderStore(param)
  if not param then
    return
  end
  self:OpenUI(param)
end

function NpcTradeStoreMgr:TerrainID2GroupId(terrainID)
  return self.terrainIDMap[terrainID] or 1
end

function NpcTradeStoreMgr:GetNpcTradeData()
  local goodsList = {}
  local goodsNum = WorldMgr:getTravelingTraderGoodsNum()
  if goodsNum and 0 < goodsNum then
    for i = 1, goodsNum do
      local goodsData = WorldMgr:getTravelingTraderGoodsInfo(i - 1)
      table.insert(goodsList, {
        index = goodsData.index,
        itemId = goodsData.itemId,
        payItemId = goodsData.payItemId,
        price = goodsData.price,
        num = goodsData.num,
        leftcount = goodsData.leftcount,
        enchants = goodsData.enchants
      })
    end
  end
  return goodsList
end

function NpcTradeStoreMgr:GoodsTrade(tradeItem)
  local objID = tradeItem.objID
  local index = tradeItem.index
  local gianItemID = tradeItem.itemID
  local payItemID = tradeItem.payItemID
  local num = tradeItem.num
  local cost = tradeItem.price
  local userData = tradeItem.userData
  local player = self:getPlayerByUin(objID)
  if not player then
    return self.TraderErrorCode.NoPlayer
  end
  local goodsData = WorldMgr:getTravelingTraderGoodsInfo(index - 1)
  if not goodsData then
    return self.TraderErrorCode.NoGoods
  end
  if goodsData.itemId ~= gianItemID then
    return self.TraderErrorCode.NotFound
  end
  if goodsData.leftcount - 1 < 0 then
    return self.TraderErrorCode.NotEnoughGoods
  end
  local attrib = player:getAttrib()
  attrib = tolua.cast(attrib, "PlayerAttrib")
  if not attrib then
    return self.TraderErrorCode.UnknowErr
  end
  local ownNum = math.floor(attrib:getExp() / EXP_STAR_RATIO)
  local addNum = 0
  if payItemID == NPC_TRADE_DEFINE.STARID then
    if cost > ownNum or cost < 0 then
      return self.TraderErrorCode.NotEnough
    end
    attrib:addExp(-cost * EXP_STAR_RATIO)
    if gianItemID == NPC_TRADE_DEFINE.TERRAINID then
      addNum = player:gainItemsUserdata(gianItemID, num, userData)
      if num > addNum then
        player:throwItemUserData(gianItemID, num - addNum, userData)
      end
    else
      player:gainItems(gianItemID, num, 1)
    end
  elseif gianItemID == NPC_TRADE_DEFINE.STARID then
    player:removeBackpackItem(payItemID, cost)
    attrib:addExp(num * EXP_STAR_RATIO)
  else
    player:removeBackpackItem(payItemID, cost)
    if gianItemID == 12627 then
      addNum = player:gainItemsUserdata(gianItemID, num, userData)
      if num > addNum then
        player:throwItemUserData(gianItemID, num - addNum, userData)
      end
    else
      player:gainItems(gianItemID, num, 1)
    end
  end
  local leftCount = goodsData.leftcount - 1
  if leftCount < 0 then
    leftCount = 0
  end
  WorldMgr:setTraderGoodsLeftCount(index - 1, leftCount)
  return self.TraderErrorCode.OK
end

function NpcTradeStoreMgr:npcTradeRespone(param)
  local autogen = GetInst("MiniUIManager"):GetUI("NpcTradeStoreAutoGen")
  if autogen and autogen.ctrl then
    autogen.ctrl:BuyResulthandle(param.code, param.reqParam, param.goodsData)
  end
end

function G_TerrainID2GroupId(terrainID)
  return GetInst("NpcTradeStoreMgr"):TerrainID2GroupId(terrainID)
end
