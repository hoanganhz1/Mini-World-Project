SceneEditorResourceDef = {}
SceneEditorResourceDef.itemSelectType = {
  single = "itemSelectTypeChoose",
  multiple = "itemSelectType_manage"
}
SceneEditorResourceDef.showlib = {
  map = "mapLib",
  res = "resLib",
  search = "search",
  store = "store"
}
SceneEditorResourceDef.res = {
  iconItem = "button_Shortcut",
  picItem = "ButtonThumbnail"
}
SceneEditorResourceDef.event = {
  show_map_lib = "eventShowMapResource",
  show_res_lib = "eventShowCommonResouce",
  show_search_result = "eventShowSearchResult",
  close_show_search = "eventCloseSearchResult",
  show_list_page = "eventShowListPage",
  show_first_classify = "eventShowFirstClassify",
  open_shop = "eventClickShopBtn",
  open_manager_model = "eventManagerModelOpen",
  close_manager_model = "eventManagerModelClose",
  manage_select_data = "eventManageSelect",
  manage_select_all = "eventManageSelectAll",
  list_recode_history = "eventRecodeListHistory",
  single_check_item_data = "eventSingleCheckItemData",
  single_check_item = "eventSingleCheckItem",
  single_check_item_preview = "eventSingleCheckItemPreview",
  mouse_enter_item = "eventMouseEnterItem",
  manage_move_folder_close = "eventCloseMoveFolder",
  pc_picked_item = "PCPickedItem",
  pc_throw_item = "PCThrowItem",
  create_folder = "eventCreateFolder",
  modify_folder_name = "eventModifyFolderName",
  delete_folder = "eventDeleteFolder",
  delete_resource_data = "eventDeleteResourceData",
  reload_resource_data = "eventReloadResourceData",
  reload_resource_center_data = "eventReloadResourceCenterData",
  single_model_status_update = "eventModelHasChange",
  single_animation_status_update = "eventAnimationHasChange",
  single_pluginpkg_status_update = "eventPluginPkgHasChange",
  single_blueprint_status_update = "eventBluePrintHasChange",
  down_upload_doing_refresh = "eventResUploadDoing",
  add_items_to_short_cut = "eventAddEventToShortCut",
  refish_single_itemview = "eventRefishSingleView",
  refish_second_listview = "eventRefishSecondListView",
  refresh_listview_data = "eventRefreshListViewData",
  refresh_itemview_banstate = "eventRefreshBanState",
  refresh_listview_red = "eventRefreshListViewRe",
  refresh_modpkg_state = "eventRefreshModPkgState",
  setting_ui_sort = "settingUISort",
  setting_pluginpkg_changed = "settingPluginPkgChanged",
  setting_model_changed = "settingModelChanged",
  setting_action_changed = "settingActionChanged",
  import_model = "ImportModel",
  resource_item_tips_close = "ResourceItemTipsClose",
  update_audio_resource = "update_audio_resource",
  resource_list_scroll_start = "eventResourceListScrollStart",
  resource_list_scroll_end = "eventResourceListScrollENd"
}
SceneEditorResourceDef.resourceSource = {
  OFFICIAL = 1,
  MODIFY_OFFICIAL = 2,
  SELF_CREATE = 3,
  DOWNLOAD = 4
}
SceneEditorResourceDef.statusIconFilePath = {
  "bufficons",
  "itemskillicons",
  "aiicons",
  "animact"
}
SceneEditorResourceDef.firstClassType = {
  block = 1,
  actor = 2,
  item = 3,
  play = 4,
  UI = 5,
  buff = 6,
  npcPlot = 7,
  craft = 8,
  furnace = 9,
  modPackage = 10,
  model = 11,
  motion = 12,
  pic = 13,
  music = 14,
  blueprint = 15,
  object = 16,
  scene = 80
}
SceneEditorResourceDef.firstClassName = {
  [SceneEditorResourceDef.firstClassType.block] = GetS(3931),
  [SceneEditorResourceDef.firstClassType.actor] = GetS(3932),
  [SceneEditorResourceDef.firstClassType.item] = GetS(3933),
  [SceneEditorResourceDef.firstClassType.play] = GetS(3806),
  [SceneEditorResourceDef.firstClassType.UI] = GetS(101000),
  [SceneEditorResourceDef.firstClassType.buff] = GetS(34606),
  [SceneEditorResourceDef.firstClassType.npcPlot] = GetS(11006),
  [SceneEditorResourceDef.firstClassType.craft] = GetS(1231),
  [SceneEditorResourceDef.firstClassType.furnace] = GetS(1230),
  [SceneEditorResourceDef.firstClassType.modPackage] = GetS(4058),
  [SceneEditorResourceDef.firstClassType.model] = GetS(16102),
  [SceneEditorResourceDef.firstClassType.motion] = GetS(16408),
  [SceneEditorResourceDef.firstClassType.pic] = GetS(16105),
  [SceneEditorResourceDef.firstClassType.music] = GetS(16107),
  [SceneEditorResourceDef.firstClassType.blueprint] = GetS(16506),
  [SceneEditorResourceDef.firstClassType.object] = GetS(16176)
}
SceneEditorResourceDef.OfficialPrefabSecondClassType = 111
SceneEditorResourceDef.manage = {
  move = 0,
  download = 1,
  delete = 2,
  reduction = 3,
  import = 4,
  sync = 5,
  upload = 6,
  cancelUpload = 7,
  copy = 8,
  active = 9,
  forbidden = 10,
  rename = 11,
  short_cut = 12,
  uploadAttention = 20,
  oldVersionFile = 21,
  cancelUploadAttention = 22,
  deleteAttention = 23,
  limitMove = 24,
  syncUploadAttention = 25,
  importCoverAttention = 26,
  unDelete = 50
}
SceneEditorResourceDef.defaultResPath = {
  OFFICIAL_BUF_ICON_PATH = "ui/bufficons/",
  PLOT_ACTOR_ICON_PATH = "ui/roleicons/",
  PLUGIN_DEFAULT_PIC = "ui/mobile/texture0/bigtex/cjk_tydt02.png",
  MODEL_MOTION_GROUP_DEFAULT_PIC = "ui://c_shop/icon_model_pack",
  MODEL_MOTION_SINGLE_DEFAULT_PIC = "ui://c_shop/icon_bone",
  UNKOWN_DEFAULT_PIC = "items/unknown.png",
  AUDIO_COMMON_DEFAULT_PIC = "ui://ugc_sceneeditor/image/img_resourcelibrary_music_bak",
  AUDIO_MIDI_DEFAULT_PIC = "ui://ugc_sceneeditor/image/img_resourcelibrary_music_bak_midi",
  PICTURE_SUFFIX = ".png"
}

function SceneEditorResourceDef:FirstClassToResType(classify)
  local cfg = {
    [SceneEditorResourceDef.firstClassType.model] = CUSTOM_MODEL_TYPE,
    [SceneEditorResourceDef.firstClassType.motion] = ANIMATION_TYPE,
    [SceneEditorResourceDef.firstClassType.modPackage] = PLUGIN_PACKAGE_TYPE,
    [SceneEditorResourceDef.firstClassType.UI] = CUSTOM_UI_TYPE,
    [SceneEditorResourceDef.firstClassType.pic] = CUSTOM_PIC_TYPE,
    [SceneEditorResourceDef.firstClassType.blueprint] = CUSTOM_BLUE_PRINT
  }
  return cfg[classify]
end

function SceneEditorResourceDef:NewLibToOldLib(newLib)
  return newLib - 1
end

function SceneEditorResourceDef:OldLibToNewLib(oldLib)
  return oldLib + 1
end

function SceneEditorResourceDef:GetManage(itemData, lib)
  if not itemData then
    return {}
  end
  lib = lib or GetInst("ResourceLibDataManager"):GetLibrary()
  local source = itemData.source
  local sourceId = itemData.sourceId
  local colorId = itemData.colorId
  local status = itemData.resourceStatus
  local needDownload = itemData.needDownload
  local isMine = colorId ~= 4
  local forbidden = itemData.isBan
  local shortcutBars = itemData.shortcutBars
  if itemData.firstClassify == SceneEditorResourceDef.firstClassType.modPackage then
    isMine = itemData.resourceAuthor == AccountManager:getUin()
  end
  if sourceId == 1 then
    local ret = {}
    if itemData.shortcutBars == 1 then
    end
    if lib == 2 then
      table.insert(ret, 4)
    end
    if colorId and colorId ~= 1 then
      table.insert(ret, lib == 2 and 2 or 3)
    end
    return ret
  elseif sourceId == 2 or sourceId == 3 or sourceId == 4 then
    if lib == 2 then
      if colorId and colorId ~= 1 then
        return {2, 4}
      else
        return {4}
      end
    elseif colorId and colorId ~= 1 then
      return {
        colorId == 2 and 3 or 2
      }
    else
      return {}
    end
  elseif sourceId == 5 then
    if lib == 1 then
      return {
        2,
        5,
        8,
        11
      }
    else
      return {
        2,
        4,
        11
      }
    end
  elseif sourceId == 6 or sourceId == 8 or sourceId == 10 or sourceId == 12 then
    if lib == 2 then
      if colorId and colorId ~= 1 then
        return {2, 4}
      else
        return {4}
      end
    elseif colorId and colorId ~= 1 then
      return {
        colorId == 2 and 3 or 2
      }
    end
  elseif sourceId == 7 or sourceId == 9 or sourceId == 11 or sourceId == 13 then
    if lib == 2 then
      return {2, 4}
    else
      return {2}
    end
  elseif sourceId == 14 then
    if lib == 1 then
      if forbidden then
        return {
          2,
          9,
          5
        }
      else
        return {
          2,
          10,
          5
        }
      end
    elseif lib == 2 then
      if needDownload then
        return {1}
      elseif PluginPackageFlag.OFFICIAL == status then
        return {3, 4}
      elseif PluginPackageFlag.DOWNLOAD == status then
        return {4, 2}
      elseif PluginPackageFlag.LOCAL == status then
        return {
          4,
          6,
          2
        }
      elseif PluginPackageFlag.UPLOADED == status then
        return {
          4,
          7,
          50
        }
      elseif PluginPackageFlag.PUBLISHED == status then
        return {4, 50}
      end
    end
  elseif sourceId == 15 then
    if lib == 1 then
      if itemData.isModel then
        return {2}
      end
      return {0, 2}
    elseif lib == 2 then
      if not isMine then
        return {0, 2}
      elseif needDownload then
        return {1}
      elseif CAN_UPLOAD_STATUS == status then
        return {
          0,
          6,
          2
        }
      elseif UPLOADED_STATUS == status then
        return {0, 7}
      elseif PUBLISHED_STATUS == status then
        return {0, 50}
      elseif CANNOT_UPLOAD_STATUS == status then
        return {2}
      end
    end
  elseif sourceId == 16 then
    if lib == 1 then
      return {0, 2}
    elseif lib == 2 then
      if not isMine then
        return {0, 2}
      else
        local ret = {2}
        if needDownload then
          table.insert(ret, 1)
        end
        if itemData.canUpload then
          table.insert(ret, 6)
        end
        if itemData.canCancelUpload then
          table.insert(ret, 7)
        end
        if itemData.canMove then
          table.insert(ret, 0)
        end
        return ret
      end
    end
  elseif sourceId == 17 then
    return {0, 2}
  elseif sourceId == 18 or sourceId == 19 then
    return {2}
  elseif sourceId == 99 then
    local ret = {}
    if lib == 2 then
      ret = {2, 4}
      if itemData.canUpload then
        table.insert(ret, 6)
        table.insert(ret, 11)
      end
      if itemData.canCancelUpload then
        table.insert(ret, 7)
      end
    else
      ret = {
        2,
        5,
        11
      }
    end
    return ret
  elseif sourceId == 21 then
    return {2, 8}
  end
  return {}
end
