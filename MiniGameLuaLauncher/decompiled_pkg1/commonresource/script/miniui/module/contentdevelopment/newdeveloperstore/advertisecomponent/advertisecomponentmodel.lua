local AdvertiseComponentModel = Class("AdvertiseComponentModel", ClassList.UIBaseModel)

function AdvertiseComponentModel:Create(param)
  return ClassList.AdvertiseComponentModel.new(param)
end

function AdvertiseComponentModel:Init(param)
  self.super:Init(param)
  self.ads = {}
end

function AdvertiseComponentModel:Initdata()
  if self.data.incomingParam.para.adInfo.Adinfo.Adinfo.config then
    local ret, result = pcall(JSON.decode, JSON, self.data.incomingParam.para.adInfo.Adinfo.Adinfo.config)
    if ret then
      self.ads = result
      if not self.ads then
        self.ads = {}
      end
    end
  else
    self.ads = {}
  end
end

function AdvertiseComponentModel:DataChange()
  local ret, strjson = pcall(JSON.encode, JSON, self.ads)
  if ret then
    self.data.incomingParam.para.adInfo.Adinfo.Adinfo.config = strjson
  end
end

function AdvertiseComponentModel:GetAds()
  return self.ads
end

function AdvertiseComponentModel:AdsAdd(v)
  table.insert(self.ads, v)
end

function AdvertiseComponentModel:GetAdByindex(index)
  return self.ads[index]
end

function AdvertiseComponentModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function AdvertiseComponentModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function AdvertiseComponentModel:GetMapid()
  return self.data.incomingParam.mapid
end

function AdvertiseComponentModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end

function AdvertiseComponentModel:GetAdInfo()
  return self.data.incomingParam.para.adInfo.Adinfo
end
