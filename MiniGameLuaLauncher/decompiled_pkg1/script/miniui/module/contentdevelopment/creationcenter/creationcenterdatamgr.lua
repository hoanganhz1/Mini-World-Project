local CreationCenterDataMgr = ClassEx("CreationCenterDataMgr")
TabIndexEnum = {
  CREATIVE_MANAGE = 1,
  CREATIVE_SERVICES = 2,
  DATA_CENTRE = 3,
  TEMPLATE_LIB = 4,
  MATERIAL_LIB = 5,
  COLLEGE = 6
}

function isEnableCreationCenter2()
  return GetInst("CreationCenterDataMgr").isOpenCreationCenter
end

function isEnableCreatorTask()
  return GetInst("CreationCenterDataMgr"):IsShowTask()
end

function isEnableCollege()
  return GetInst("CreationCenterDataMgr"):IsShowCollege()
end

function isEnablePlatform()
  return GetInst("CreationCenterDataMgr"):IsShowPlatform()
end

function isEnableCommunity()
  return GetInst("CreationCenterDataMgr"):IsShowCommunity()
end

function isCheckPlatform()
  if GetInst("CreationCenterDataMgr"):CheckPlatform() == 1 then
    return GetClientInfo():isMobile()
  end
  return true
end

local instance

function CreationCenterDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.CreationCenterDataMgr.instance()
  end
  return instance
end

function CreationCenterDataMgr:Init()
  self.def_cfgKey = "CreationCenter"
  self.tabClassMap = {
    [1] = "CreationCenterHome",
    [2] = "CreationCenterWorks",
    [3] = "DataCenterMain"
  }
  local iconPath = "ui://CreationCenter/"
  self.tabIconMap = {
    [1] = {
      iconPath .. "icon_service_n",
      iconPath .. "icon_service_h"
    },
    [2] = {
      iconPath .. "icon_uimanage_n",
      iconPath .. "icon_uimanage_h"
    },
    [3] = {
      iconPath .. "icon_data_n",
      iconPath .. "icon_data_h"
    },
    [4] = {
      iconPath .. "icon_template_n",
      iconPath .. "icon_template_h"
    },
    [5] = {
      iconPath .. "icon_materiallibrary_n",
      iconPath .. "icon_materiallibrary_h"
    }
  }
  self.isOpenCreationCenter = false
  self.isSetManageTabMenu = false
end

function CreationCenterDataMgr:ReqCreatorCenterCfg(callback)
  if self.hallcfg then
    if callback then
      callback(self.isOpenCreationCenter)
    end
    return
  end
  self.hallcfg = nil
  GetInst("VisualCfgMgr"):ReqCfg(self.def_cfgKey, function(code, ret)
    if code == 0 then
      self:InitCfg()
    end
    if callback then
      callback(self.isOpenCreationCenter)
    end
  end)
end

function CreationCenterDataMgr:InitCfg()
  local tb = GetInst("VisualCfgMgr"):GetCfg(self.def_cfgKey) or {}
  print("---wzlog---cttb:", tb)
  if not tb[self.def_cfgKey] then
    return
  end
  tb = copy_table(tb[self.def_cfgKey])
  local cfg_contents = {}
  if tb.contents and tb.contents.list then
    cfg_contents = tb.contents.list
  end
  local cfg_banners = {}
  if tb.banners and tb.banners.list then
    cfg_banners = tb.banners.list
  end
  local cfg_projects = {}
  if tb.projects and tb.projects.list then
    cfg_projects = tb.projects.list
  end
  local cfg_frames = {}
  if tb.frames and tb.frames.list then
    cfg_frames = tb.frames.list[1].tabs
  end
  local cfg_ABKeys = {}
  if tb.ABKeyList then
    cfg_ABKeys = tb.ABKeyList
  end
  self.isOpenCreationCenter = false
  self.isSetManageTabMenu = false
  self.isOpenCreationCenter = true
  self.isSetManageTabMenu = true
  self.hallcfg = {cfg_frames = cfg_frames, cfg_projects = cfg_projects}
  self.centerDataConfig = tb.dataShows or {}
  self.bannerCfg = cfg_banners
  if cfg_contents[1] and cfg_contents[1].firstPage and cfg_contents[1].firstPage.isShowTask then
    self.isShowTask = cfg_contents[1].firstPage.isShowTask
  else
    self.isShowTask = nil
  end
  if cfg_contents[1] then
    self.college = cfg_contents[1].college
  else
    self.college = nil
  end
  if self.college and self.college.isShowCollege then
    self.isShowCollege = self.college.isShowCollege
  else
    self.isShowCollege = nil
  end
  if cfg_contents[1] then
    self.cplatform = cfg_contents[1].creator_platform
  else
    self.cplatform = nil
  end
  if self.cplatform and self.cplatform.isShowPlatform then
    self.isShowPlatform = self.cplatform.isShowPlatform
  else
    self.isShowPlatform = nil
  end
  if cfg_contents[1] then
    self.ccommunity = cfg_contents[1].creator_community
  else
    self.ccommunity = nil
  end
  if self.ccommunity and self.ccommunity.isShowCommunity then
    self.isShowCommunity = self.ccommunity.isShowCommunity
  else
    self.isShowCommunity = nil
  end
  self.creationGuide = tb.creationGuide and tb.creationGuide.creationGuide or {}
  self.inspiration = tb.inspiration
  local tList = self.inspiration.futureEvts.list or {}
  table.sort(tList, function(a, b)
    if a.dataTime and b.dataTime then
      return a.dataTime < b.dataTime
    end
  end)
  self.inspiration.futureEvts.list = tList
  self.rctActivity = tb.rctActivity
end

function CreationCenterDataMgr:ReqInterestsData(callback)
  if self.itsData and next(self.itsData) ~= nil and callback then
    callback(self.itsData)
    return
  end
  self.itsData = nil
  GetInst("VisualCfgMgr"):ReqCfg("CreatorRightsAwards", function(code, ret)
    if code == 0 then
      self.itsData = ret.list
    elseif callback then
      callback(nil)
    end
    if callback then
      callback(self.itsData)
    end
  end)
end

function CreationCenterDataMgr:GetInterestsData()
  return self.itsData
end

function CreationCenterDataMgr:IsShowTask()
  if not self.isShowTask then
    return false
  end
  return GetInst("VisualCfgMgr"):SwitchCheck(self.isShowTask)
end

function CreationCenterDataMgr:IsShowCollege()
  if not self.isShowCollege then
    return false
  end
  return GetInst("VisualCfgMgr"):SwitchCheck(self.isShowCollege)
end

function CreationCenterDataMgr:IsShowPlatform()
  if not self.isShowPlatform then
    return false
  end
  return GetInst("VisualCfgMgr"):SwitchCheck(self.isShowPlatform)
end

function CreationCenterDataMgr:IsShowCommunity()
  if not self.isShowCommunity then
    return false
  end
  return GetInst("VisualCfgMgr"):SwitchCheck(self.isShowCommunity)
end

function CreationCenterDataMgr:CheckPlatform()
  if self.ccommunity and self.ccommunity.isCheckPlatform then
    return tonumber(self.ccommunity.isCheckPlatform)
  end
  return 0
end

function CreationCenterDataMgr:IsSetManage()
  return self.isSetManageTabMenu
end

function CreationCenterDataMgr:GetTabData()
  return self.hallcfg.cfg_frames
end

function CreationCenterDataMgr:GetTabClassNameCfg()
  return self.tabClassMap
end

function CreationCenterDataMgr:GetTabIconById(iconId)
  return self.tabIconMap[iconId]
end

function CreationCenterDataMgr:GetBannerData()
  return self.bannerCfg
end

function CreationCenterDataMgr:GetCenterDataConfig()
  return self.centerDataConfig
end

function CreationCenterDataMgr:GetCollegeUrlConfig()
  if self.college then
    return self.college.url
  end
  return nil
end

function CreationCenterDataMgr:GetCommunityUrlConfig()
  if self.ccommunity then
    return self.ccommunity.url
  end
  return nil
end

function CreationCenterDataMgr:GetCreationGuideConfig()
  return self.creationGuide
end

function CreationCenterDataMgr:GetInspirationCfg()
  return self.inspiration
end

function CreationCenterDataMgr:GetRctActivityCfg()
  return self.rctActivity
end
