local IsResCenterLuaLoaded = false
local tbResourcesLuas = {
  "ui/mobile/mvc/resource/resourceCenter/selectFolder/ResourceCenterSelectFolderModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/selectFolder/ResourceCenterSelectFolderView.lua",
  "ui/mobile/mvc/resource/resourceCenter/selectFolder/ResourceCenterSelectFolderCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/moveFile/ResourceCenterMoveFileModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/moveFile/ResourceCenterMoveFileView.lua",
  "ui/mobile/mvc/resource/resourceCenter/moveFile/ResourceCenterMoveFileCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/addFolder/ResourceCenterAddFolderModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/addFolder/ResourceCenterAddFolderView.lua",
  "ui/mobile/mvc/resource/resourceCenter/addFolder/ResourceCenterAddFolderCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/createBoard/ResourceCenterCreateBoardModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/createBoard/ResourceCenterCreateBoardView.lua",
  "ui/mobile/mvc/resource/resourceCenter/createBoard/ResourceCenterCreateBoardCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/pluginPkgMgr/ResourceCenterPluginPkgMgrCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/pluginPkgMgr/ResourceCenterPluginPkgMgrModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/pluginPkgMgr/ResourceCenterPluginPkgMgrView.lua",
  "ui/mobile/mvc/resource/resourceCenter/pluginPkgMgr/ResourceCenterPluginPkgMgrInterface.lua",
  "ui/mobile/mvc/resource/resourceCenter/pluginPkgImportSelect/ResourceCenterPluginPkgImportSelectCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/pluginPkgImportSelect/ResourceCenterPluginPkgImportSelectModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/pluginPkgImportSelect/ResourceCenterPluginPkgImportSelectView.lua",
  "ui/mobile/mvc/resource/resourceCenter/uiPkgMgr/ResourceCenterUIPkgMgrCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/uiPkgMgr/ResourceCenterUIPkgMgrModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/uiPkgMgr/ResourceCenterUIPkgMgrView.lua",
  "ui/mobile/mvc/resource/resourceCenter/uiPkgMgr/ResourceCenterUIPkgMgrInterface.lua",
  "ui/mobile/mvc/resource/resourceCenter/soundLib/ResourceCenterSoundLibCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/soundLib/ResourceCenterSoundLibModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/soundLib/ResourceCenterSoundLibView.lua",
  "ui/mobile/mvc/resource/resourceCenter/customPicMgr/ResourceCenterCustomPicMgrCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/customPicMgr/ResourceCenterCustomPicMgrModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/customPicMgr/ResourceCenterCustomPicMgrView.lua",
  "ui/mobile/mvc/resource/resourceCenter/customPicMgr/ResourceCenterCustomPicMgrInterface.lua",
  "ui/mobile/mvc/resource/resourceCenter/addPic/ResourceCenterAddPicModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/addPic/ResourceCenterAddPicView.lua",
  "ui/mobile/mvc/resource/resourceCenter/addPic/ResourceCenterAddPicCtrl.lua",
  "ui/mobile/mvc/resource/resourceCenter/uploadFailed/ResourceCenterUploadFailedModel.lua",
  "ui/mobile/mvc/resource/resourceCenter/uploadFailed/ResourceCenterUploadFailedView.lua",
  "ui/mobile/mvc/resource/resourceCenter/uploadFailed/ResourceCenterUploadFailedCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/ResourceShopModel.lua",
  "ui/mobile/mvc/resource/resourceShop/ResourceShopView.lua",
  "ui/mobile/mvc/resource/resourceShop/ResourceShopCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/firstPage/ResourceShopFirstPageModel.lua",
  "ui/mobile/mvc/resource/resourceShop/firstPage/ResourceShopFirstPageView.lua",
  "ui/mobile/mvc/resource/resourceShop/firstPage/ResourceShopFirstPageCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/kind/ResourceShopKindModel.lua",
  "ui/mobile/mvc/resource/resourceShop/kind/ResourceShopKindView.lua",
  "ui/mobile/mvc/resource/resourceShop/kind/ResourceShopKindCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/search/ResourceShopSearchModel.lua",
  "ui/mobile/mvc/resource/resourceShop/search/ResourceShopSearchView.lua",
  "ui/mobile/mvc/resource/resourceShop/search/ResourceShopSearchCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/specialTopic/ResourceShopTopicModel.lua",
  "ui/mobile/mvc/resource/resourceShop/specialTopic/ResourceShopTopicView.lua",
  "ui/mobile/mvc/resource/resourceShop/specialTopic/ResourceShopTopicCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/mine/ResourceShopMineModel.lua",
  "ui/mobile/mvc/resource/resourceShop/mine/ResourceShopMineView.lua",
  "ui/mobile/mvc/resource/resourceShop/mine/ResourceShopMineCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/itemDetail/ResourceShopItemDetailModel.lua",
  "ui/mobile/mvc/resource/resourceShop/itemDetail/ResourceShopItemDetailView.lua",
  "ui/mobile/mvc/resource/resourceShop/itemDetail/ResourceShopItemDetailCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/model/ResourceShopModelModel.lua",
  "ui/mobile/mvc/resource/resourceShop/model/ResourceShopModelView.lua",
  "ui/mobile/mvc/resource/resourceShop/model/ResourceShopModelCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/kindSelect/ResourceShopKindSelectModel.lua",
  "ui/mobile/mvc/resource/resourceShop/kindSelect/ResourceShopKindSelectView.lua",
  "ui/mobile/mvc/resource/resourceShop/kindSelect/ResourceShopKindSelectCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/pluginSelect/ResourceShopPluginSelectModel.lua",
  "ui/mobile/mvc/resource/resourceShop/pluginSelect/ResourceShopPluginSelectView.lua",
  "ui/mobile/mvc/resource/resourceShop/pluginSelect/ResourceShopPluginSelectCtrl.lua",
  "ui/mobile/mvc/resource/resourceShop/itemTips/ResourceShopItemTipsModel.lua",
  "ui/mobile/mvc/resource/resourceShop/itemTips/ResourceShopItemTipsView.lua",
  "ui/mobile/mvc/resource/resourceShop/itemTips/ResourceShopItemTipsCtrl.lua",
  "miniui/module/ugc/resourceCenterImportModel/ResourceCenterImportModelCtrl.lua",
  "miniui/module/ugc/resourceCenterImportModel/ResourceCenterImportModelModel.lua",
  "miniui/module/ugc/resourceCenterImportModel/ResourceCenterImportModelView.lua",
  "miniui/module/ugc/resourceCenterImportModel/ResourceCenterImportModelAutoGen.lua"
}

function OpenResShop(tbParam)
  CheckLoadingResCenterToc()
  if isAbroadEvn() and not GetInst("UIManager"):CheckUINeedPkg("ResourceShop") then
    return false
  end
  return GetInst("UIManager"):Open("ResourceShop", tbParam)
end

function CheckLoadingResCenterToc(noHot)
  if not IsResCenterLuaLoaded then
    pcall(gFunc_LogTimeStamp, "CheckLoadingResCenterToc start")
    for i, luapath in ipairs(tbResourcesLuas) do
      g_LuaPreLoadMgr:LoadALuaFile(luapath)
    end
    IsResCenterLuaLoaded = true
    pcall(gFunc_LogTimeStamp, "CheckLoadingResCenterToc end")
    if not noHot then
      RedoHotfixFile()
    end
  end
end

function CheckLoadingCommonResourceToc()
  CheckLoadingResCenterToc(1)
  threadpool:wait(0)
end
