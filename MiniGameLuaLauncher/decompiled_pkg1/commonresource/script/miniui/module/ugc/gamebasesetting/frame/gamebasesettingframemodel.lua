local GameBaseSettingFrameModel = ClassEx("GameBaseSettingFrameModel")

function GameBaseSettingFrameModel:Create(param)
  return ClassList.GameBaseSettingFrameModel.new(param)
end

function GameBaseSettingFrameModel:Init(param)
  self.data = {}
  self.data.curSelectIndex = 1
  self.data.configList = {}
  self.data.branchConfig = {}
  self.data.branchName = nil
  self.data.branchParam = nil
  self.data.lastBranchName = {}
  self.data.lastBranchParam = nil
  self.data.hasLoad = false
  self.data.layer = GameBaseSettingUtils.Layer.ROOT
end

function GameBaseSettingFrameModel:LoadLeftListConfig()
  if self.data.hasLoad then
    return
  end
  self.data.hasLoad = true
  self.data.configList = UGCGetInst("GameBaseSetLoad"):GetAllTitle()
  for i = 1, #self.data.configList do
    local title = self.data.configList[i]
    UGCGetInst("GameBaseSetLoad"):AddClass2URL(title.child)
  end
end

function GameBaseSettingFrameModel:GetLeftListConfig()
  self:LoadLeftListConfig()
  return self.data.configList
end

function GameBaseSettingFrameModel:GetLeftListConfigByIndex(index)
  self:LoadLeftListConfig()
  if self.data.configList[index] then
    local titleId = self.data.configList[index].titleId
    if not titleId then
      MiniLog("not titleId Error:", index)
    end
    return UGCGetInst("GameBaseSetLoad"):GetTitleCfg(titleId)
  end
  return nil
end

function GameBaseSettingFrameModel:GetCurSelectIndex()
  return self.data.curSelectIndex
end

function GameBaseSettingFrameModel:SetCurSelectIndex(index)
  if type(index) == "number" and 0 < index then
    self.data.curSelectIndex = index
  end
end

function GameBaseSettingFrameModel:GetContentList(index)
  self:LoadLeftListConfig()
  local childs = self.data.configList[index] and self.data.configList[index].child
  if childs then
    return self.data.configList[index].child
  end
  return nil
end

function GameBaseSettingFrameModel:GetCurContentList()
  local index = self:GetCurSelectIndex()
  return self:GetContentList(index)
end

function GameBaseSettingFrameModel:GetCurTitleId()
  local index = self:GetCurSelectIndex()
  return self.data.configList[index] and self.data.configList[index].titleId or ""
end

function GameBaseSettingFrameModel:GetCurContentConfigByIndex(index)
  local list = self:GetCurContentList()
  if list and list[index] then
    local class2Id = list[index].class2Id
    if not class2Id then
      MiniLog("not class2Id Error:", self:GetCurSelectIndex(), index)
    end
    return UGCGetInst("GameBaseSetLoad"):GetClass2Cfg(class2Id)
  end
  return nil
end

function GameBaseSettingFrameModel:GetClass2NavigationByIndex(index)
  local list = self:GetCurContentList()
  if list and list[index] then
    return list[index]
  end
  return nil
end

function GameBaseSettingFrameModel:SetCurBranchConfig(name)
  self.data.branchName = name
  local config = UGCGetInst("GameBaseSetLoad"):GetNavigationSettingByName(name)
  if config then
    self.data.branchConfig = config
    UGCGetInst("GameBaseSetLoad"):AddClass2URL(self.data.branchConfig.child)
  end
end

function GameBaseSettingFrameModel:GetCurBranchConfig()
  return self.data.branchConfig
end

function GameBaseSettingFrameModel:SetLastBranchConfig()
  self.data.lastBranchName = self.data.branchName
end

function GameBaseSettingFrameModel:GetLastBranchConfig()
  return self.data.lastBranchName
end

function GameBaseSettingFrameModel:SetCurBranchParam(param)
  self.data.branchParam = param
end

function GameBaseSettingFrameModel:GetCurBranchParam()
  return self.data.branchParam
end

function GameBaseSettingFrameModel:SetLastBranchParam()
  self.data.lastBranchParam = self.data.branchParam
end

function GameBaseSettingFrameModel:GetLastBranchParam()
  return self.data.lastBranchParam
end

function GameBaseSettingFrameModel:GetCurBranchList()
  if self.data.branchConfig and self.data.branchConfig.child then
    return self.data.branchConfig.child
  end
  return nil
end

function GameBaseSettingFrameModel:GetCurBranchConfigByIndex(index)
  local list = self:GetCurBranchList()
  if list and list[index] then
    local class2Id = list[index].class2Id
    if not class2Id then
      MiniLog("not class2Id Error:", self:GetCurSelectIndex(), index)
    end
    return UGCGetInst("GameBaseSetLoad"):GetClass2Cfg(class2Id)
  end
  return nil
end

function GameBaseSettingFrameModel:GetBranchNavigationByIndex(index)
  local list = self:GetCurBranchList()
  if list and list[index] then
    return list[index]
  end
  return nil
end

function GameBaseSettingFrameModel:SetCurLayer(layer)
  self.data.layer = layer
end

function GameBaseSettingFrameModel:GetCurLayer()
  return self.data.layer
end
