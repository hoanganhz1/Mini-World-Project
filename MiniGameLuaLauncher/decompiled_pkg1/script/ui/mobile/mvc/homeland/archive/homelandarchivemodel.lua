local HomelandArchiveModel = Class("HomelandArchiveModel", ClassList.UIBaseModel)

function HomelandArchiveModel:Create(param)
  return ClassList.HomelandArchiveModel.new(param)
end

function HomelandArchiveModel:Init()
  self.data.curSelectTab = 1
  self.data.curSelectSub = 1
  self.data.curSelectIdx = 1
  self.data.curNameID = -1
  self.data.curSelectLv = -1
  self.data.curSelectExtraID = -1
  self.data.curSelectQuality = -1
  self.data.sortType = 1
  self.data.archiveData = {}
  self.data.sortData = {}
end

function HomelandArchiveModel:Reset()
  self.data.curSelectTab = 1
  self.data.curSelectSub = 1
  self.data.curSelectIdx = 1
  self.data.curNameID = -1
  self.data.curSelectLv = -1
  self.data.curSelectExtraID = -1
  self.data.curSelectQuality = -1
  self.data.sortType = 1
  self.data.archiveData = {}
  self.data.sortData = {}
end
