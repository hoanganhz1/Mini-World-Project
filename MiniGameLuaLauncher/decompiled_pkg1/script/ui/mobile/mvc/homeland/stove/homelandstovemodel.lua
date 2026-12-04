local HomelandStoveModel = Class("HomelandStoveModel", ClassList.UIBaseModel)

function HomelandStoveModel:Create(param)
  return ClassList.HomelandStoveModel.new(param)
end

function HomelandStoveModel:Init()
  self.data.curSelectType = 1
  self.data.curSelectIndex = -1
  self.data.isGetLock = {}
  self.data.batchNum = 1
end

function HomelandStoveModel:Reset()
  self.data.curSelectType = 1
  self.data.curSelectIndex = -1
  self.data.isGetLock = {}
  self.data.batchNum = 1
end

function HomelandStoveModel:getSelectGoodsData()
  if self.define.CreateGoodsInfo and self.define.CreateGoodsInfo[self.data.curSelectType] then
    return self.define.CreateGoodsInfo[self.data.curSelectType]
  end
  return {}
end

function HomelandStoveModel:setGetLockStatus(id)
  self.data.isGetLock[id] = true
end

function HomelandStoveModel:isGetLockStatus(id)
  return self.data.isGetLock[id]
end
