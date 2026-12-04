local IceFieldPlayGuideModel = Class("IceFieldPlayGuideModel", ClassList.UIBaseModel)

function IceFieldPlayGuideModel:Create(param)
  return ClassList.IceFieldPlayGuideModel.new(param)
end

function IceFieldPlayGuideModel:Init(param)
  self.super:Init(param)
end

function IceFieldPlayGuideModel:GetFilePath()
  local income = self:GetIncomingParam() or {}
  return income.filePath or {}
end

function IceFieldPlayGuideModel:GetAssetList()
  local cfg = self:GetGuideCfg()
  return cfg.assetList or {}
end

function IceFieldPlayGuideModel:GetGuideCfg()
  local income = self:GetIncomingParam() or {}
  return income.guideCfg or {}
end

function IceFieldPlayGuideModel:GetSelectIndex()
  return self.selectIndex
end

function IceFieldPlayGuideModel:SetMaxIndex(max)
  self.maxIndex = max
end

function IceFieldPlayGuideModel:SetSelectIndex(index)
  self.selectIndex = index
end

function IceFieldPlayGuideModel:SetSelectLeft()
  self.selectIndex = self.selectIndex - 1
  if self.selectIndex < 1 then
    self.selectIndex = self.startIndex
  end
  return self.selectIndex
end

function IceFieldPlayGuideModel:SetSelectRight(circle)
  self.selectIndex = self.selectIndex + 1
  if self.selectIndex > self.maxIndex then
    if circle then
      self.selectIndex = self.startIndex
    else
      self.selectIndex = self.maxIndex
    end
  end
  return self.selectIndex
end

function IceFieldPlayGuideModel:GetCurSelect()
  return self.select
end

function IceFieldPlayGuideModel:SetCurSelect(index)
  self.select = index
end

function IceFieldPlayGuideModel:GetRealFilePathData(filePath)
  local realPath = "ui/snap_empty.png"
  local tipsShow = false
  local tipsText = GetS(25263)
  if filePath then
    if type(filePath) == "number" then
      tipsShow = true
      if filePath == -1 then
        realPath = "ui/snap_jubao.png"
        tipsText = GetS(20309)
      elseif filePath == -2 then
        realPath = "ui/snap_jubao.png"
        tipsText = GetS(3635)
      elseif filePath == -3 then
        realPath = "ui/snap_jubao.png"
        tipsText = GetS(25237)
      else
        realPath = "ui/snap_empty.png"
        tipsText = GetS(25263)
      end
    elseif type(filePath) == "string" then
      if "ui/snap_empty.png" == filePath then
        tipsText = GetS(25263)
        tipsShow = true
      else
        tipsShow = false
      end
      realPath = filePath
      tipsShow = false
    else
      realPath = "ui/snap_empty.png"
      tipsText = GetS(25263)
      tipsShow = true
    end
  else
    realPath = "ui/snap_empty.png"
    tipsText = GetS(25263)
    tipsShow = true
  end
  return {realPath = realPath}
end
