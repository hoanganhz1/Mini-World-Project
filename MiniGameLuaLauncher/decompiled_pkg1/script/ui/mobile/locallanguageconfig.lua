local LocalLanguageConfig = Class("LocalLanguageConfig")
local instance
local isDownload = false

function LocalLanguageConfig:GetInst()
  if instance == nil then
    instance = ClassList.LocalLanguageConfig.instance()
  end
  return instance
end

function LocalLanguageConfig:Init()
  self.configData = {}
  self.configData.rollingCommendSkins = {}
  self.configData.loading_room_list = {}
  self.configData.StrongBullet_Pop_New = {}
end

function LocalLanguageConfig:SetByKey(key, value)
  self.configData[key] = value
  if false == isDownload and key == "rollingCommendSkins" then
    isDownload = true
    GetInst("ShopService"):DownloadCommendRollingPic()
  end
end

function LocalLanguageConfig:GetByKey(key)
  return self.configData[key]
end
