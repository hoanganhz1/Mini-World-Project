local HomelandFodderModel = Class("HomelandFodderModel", ClassList.UIBaseModel)

function HomelandFodderModel:Create(param)
  return ClassList.HomelandFodderModel.new(param)
end

function HomelandFodderModel:Init()
  self.data.curSelectType = 1
  self.data.curSelectIndex = -1
  self.data.isGetLock = {}
  self.data.batchNum = 1
end

function HomelandFodderModel:Reset()
  self.data.curSelectType = 1
  self.data.curSelectIndex = -1
  self.data.isGetLock = {}
  self.data.batchNum = 1
end

function HomelandFodderModel:getSelectGoodsData()
  if self.define.CreateGoodsInfo and self.define.CreateGoodsInfo[self.data.curSelectType] then
    return self.define.CreateGoodsInfo[self.data.curSelectType]
  end
  return {}
end

function HomelandFodderModel:setGetLockStatus(id)
  self.data.isGetLock[id] = true
end

function HomelandFodderModel:isGetLockStatus(id)
  return self.data.isGetLock[id]
end
