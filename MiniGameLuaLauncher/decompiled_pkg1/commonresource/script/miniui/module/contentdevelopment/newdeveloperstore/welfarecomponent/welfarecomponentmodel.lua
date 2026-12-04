local WelfareComponentModel = Class("WelfareComponentModel", ClassList.UIBaseModel)

function WelfareComponentModel:Create(param)
  return ClassList.WelfareComponentModel.new(param)
end

function WelfareComponentModel:Init(param)
  self.super:Init(param)
  self.Welfares = {}
end

function WelfareComponentModel:Initdata()
  if self.data.incomingParam.para.WareInfo.Welfareinfo.Welfareinfo.config then
    local ret, result = pcall(JSON.decode, JSON, self.data.incomingParam.para.WareInfo.Welfareinfo.Welfareinfo.config)
    if ret then
      self.Welfares = result
      if not self.Welfares then
        self.Welfares = {}
      end
    end
  else
    self.Welfares = {}
  end
end

function WelfareComponentModel:DataChange()
  local ret, strjson = pcall(JSON.encode, JSON, self.Welfares)
  if ret then
    self.data.incomingParam.para.WareInfo.Welfareinfo.Welfareinfo.config = strjson
  end
end

function WelfareComponentModel:GetWelfares()
  return self.Welfares
end

function WelfareComponentModel:GetWelfares()
  return self.Welfares
end

function WelfareComponentModel:GetWelfareByindex(index)
  return self.Welfares[index]
end

function WelfareComponentModel:WelfareAdd(v)
  table.insert(self.Welfares, v)
end

function WelfareComponentModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function WelfareComponentModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function WelfareComponentModel:GetMapid()
  return self.data.incomingParam.mapid
end

function WelfareComponentModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end
