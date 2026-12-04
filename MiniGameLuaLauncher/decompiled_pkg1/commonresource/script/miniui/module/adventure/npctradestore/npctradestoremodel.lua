local NpcTradeStoreModel = Class("NpcTradeStoreModel", ClassList.UIBaseModel)

function NpcTradeStoreModel:Create(param)
  return ClassList.NpcTradeStoreModel.new(param)
end

function NpcTradeStoreModel:Init(param)
  self.defDatas = {}
end

function NpcTradeStoreModel:LoadNpcTradeData(needRefresh, terrainID)
  if WorldMgr then
    local groupID = GetInst("NpcTradeStoreMgr"):TerrainID2GroupId(terrainID)
    if needRefresh and terrainID and groupID then
      WorldMgr:loadTravelingTraderGoodsInfo(groupID)
    end
    self:getNpcTradeData()
  end
end

function NpcTradeStoreModel:setNpcTradeData(goodsData)
  self.defDatas = goodsData
end

function NpcTradeStoreModel:GetGoodsNum()
  return #self.defDatas
end

function NpcTradeStoreModel:GetGoodsInfoByIndex(index)
  return self.defDatas[index]
end

function NpcTradeStoreModel:GetCurExpValue()
  local exp = MainPlayerAttrib:getExp()
  self.curExpValue = math.floor(exp / EXP_STAR_RATIO)
  return self.curExpValue
end
