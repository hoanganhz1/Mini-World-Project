local CommonUIRequire = Class("CommonUIRequire")

function CommonUIRequire:Init()
end

function CommonUIRequire:GetStartUpRequires()
  local list = {
    "miniui/manager/MiniUISceneMgr.lua",
    "miniui/manager/MiniUIFunction.lua",
    "miniui/manager/MiniUIEventDispatcher.lua",
    "miniui/manager/MiniUIScheduler.lua",
    "miniui/manager/MiniUIComponents.lua",
    "miniui/manager/MiniUICommonScene.lua",
    "miniui/manager/MiniUIManager.lua",
    "miniui/manager/MiniUICommonNodeClass.lua",
    "miniui/manager/MiniUIInterface.lua",
    "miniui/module/cleancache/CleanCacheMain.lua",
    "miniui/module/cleancache/CleanCacheView.lua",
    "miniui/module/cleancache/CleanCacheModel.lua",
    "miniui/module/cleancache/CleanCacheMsgBox.lua",
    "miniui/module/cleancache/CleanCacheService.lua",
    "miniui/module/cleancache/CleanCacheMgr.lua"
  }
  return list
end

function CommonUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/manager/convert_token_mall_mgr.lua",
    "miniui/manager/convert_token_mall_service.lua",
    "miniui/module/MembersSystem/MembersSysMgr.lua",
    "miniui/module/MembersSystem/MembersSysService.lua",
    "miniui/module/Broadcast/BroadcastMgr.lua",
    "miniui/module/commonShare/MiniUICommonShareConfig.lua",
    "miniui/module/commonShare/MiniUICommonShareMgr.lua"
  }
  return list
end

function CommonUIRequire:GetEnterLobbyRequires()
  return nil
end

function CommonUIRequire:GetMapLoadingRequires()
  return nil
end

function CommonUIRequire:GetUIModuleRequires()
  local list = {
    InGameCast = "miniui/module/InGameCast",
    module_res = "miniui/module/module_res",
    MiniUICommonShare = "miniui/module/commonShare"
  }
  return list
end

function CommonUIRequire:GetUIModuleExtraRequires()
  local list = {
    MiniUIJumpToMapPageMain = {
      "miniui/module/deeplink/jumpToMapPage/MiniUIJumpToMapPageMain.lua",
      "miniui/module/deeplink/jumpToMapPage/MiniUIJumpToMapPageModel.lua",
      "miniui/module/deeplink/jumpToMapPage/MiniUIJumpToMapPageView.lua"
    },
    CleanCacheMain = {
      "miniui/module/cleancache/CleanCacheMain.lua",
      "miniui/module/cleancache/CleanCacheView.lua",
      "miniui/module/cleancache/CleanCacheModel.lua"
    }
  }
  return list
end
