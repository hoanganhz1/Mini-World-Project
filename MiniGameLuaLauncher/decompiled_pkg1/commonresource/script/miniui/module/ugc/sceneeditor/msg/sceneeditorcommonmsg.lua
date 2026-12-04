local SceneEditorCommonMsg = ClassEx("SceneEditorCommonMsg")

function SceneEditorCommonMsg:Init()
  self.msghandler = GetInst("SceneEditorMsgHandler")
  self.callFuncTab = self:MsgHandlerList()
  self.lastToolType = nil
  self.msghandler:regByEventTab(self.callFuncTab)
end

function SceneEditorCommonMsg:OnExit()
  self.msghandler:unregByEventTab(self.callFuncTab)
end

function SceneEditorCommonMsg:GetUGCCurShortcutPageStartIndex()
  local curShortcutPage = 0
  if CurMainPlayer then
    curShortcutPage = CurMainPlayer:getCurShortcut()
    curShortcutPage = clamp(curShortcutPage / 8, 0, 2)
  end
  return SHORTCUT_START_INDEX_EDIT + curShortcutPage * 8
end

function SceneEditorCommonMsg:MsgHandlerList()
  local switch = {
    [SceneEditorUIDef.common.select_area] = function(...)
      ShowGameTips("\233\128\137\230\139\169\229\140\186\229\159\159")
      GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_SELECTAREA)
    end,
    [SceneEditorUIDef.common.select_block] = function(...)
      ShowGameTips("\233\128\137\230\139\169\230\150\185\229\157\151")
      GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_SELECTBLOCK)
    end,
    [SceneEditorUIDef.common.select_actor] = function(...)
      ShowGameTips("\233\128\137\230\139\169\231\148\159\231\137\169")
      GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_SELECTACTOR)
    end,
    [SceneEditorUIDef.common.operate_block] = function(...)
      GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_PLACEBLOCK)
    end,
    [SceneEditorUIDef.common.change_game_to_run] = function(eventName, param)
      if not GetInst("UGCCommon"):turnModel(1) then
        return
      end
      local handler = GetInst("SceneEditorMsgHandler")
      if handler then
        handler:dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
      end
      local flag = false
      if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
        flag = true
        if not param or not param.visualCodeHasExit then
          GetInst("VisualCodeUIHelper"):WorkSapceEventAndBlockCount()
          GetInst("VCActorMgr"):ExitSelect()
          GetInst("VisualCodeInterface"):ExitVisualCode(true)
          GetInst("CodeActorMgr"):ExitVisualCode()
        end
      end
      GetInst("VisualCodeInterface"):SetResumeFlag(flag)
      if (not param or not param.fromGameToRunMsg) and g_developerUI and g_developerUI.uiEditorNode and not tolua.isnull(g_developerUI.uiEditorNode.rootNode) then
        UIEditorDef:SetResumeFlag(true)
        GetInst("UgcMsgHandler"):GetUIEditor():dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_exit_clicked, {ok = false, fromGameToRunMsg = true})
        return
      end
      if GetInst("MiniUIManager"):IsShown("AIEditorMainAutoGen") then
        GetInst("AIEditorInterface"):SetResumeFlag(true)
        GetInst("MiniUIManager"):CloseUI("AIEditorMainAutoGen")
      end
      if GetInst("MiniUIManager"):IsShown("SingleEditorFrameAutoGen") then
        GetInst("MiniUIManager"):CloseUI("SingleEditorFrameAutoGen")
      end
      if GetInst("MiniUIManager"):IsShown("SceneEditorToolModeAutoGen") then
        GetInst("MiniUIManager"):CloseUI("SceneEditorToolModeAutoGen")
      end
      if GetInst("MiniUIManager"):IsShown("TeachingAutoGen") then
        GetInst("TeachingEventHandler"):dispatcher(TeachingDef.data_event.save_teaching_data)
      end
      if GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
        GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_recover, true)
      end
      ChangeGameModeBtn_OnClick()
      getglobal("GongNengFrame"):Show()
    end,
    [SceneEditorUIDef.common.open_developer_center] = function(...)
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/commonTexture"
      })
      GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
    end,
    [SceneEditorUIDef.common.open_resource_pool] = function(eventName, param)
      GetInst("ResourceLibDataManager"):DealDataOnOpenResourcePool()
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame)
      SceneEditorUIInterface:OpenResourcePool(param)
    end,
    [SceneEditorUIDef.common.close_resource_pool] = function(...)
      CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
      GetInst("SceneEditorResourceUIHelp"):StopManage()
      SceneEditorUIInterface:HideResourcePool()
    end,
    [SceneEditorUIDef.common.switch_resource_pool] = function(eventName, param)
      if GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_resource_pool)
        SceneEditorUIInterface:ShowBagByModel()
      else
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool)
        SceneEditorUIInterface:HideBagByModel()
      end
    end,
    [SceneEditorUIDef.common.switch_visual_code] = function(eventName, param)
      if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.PLAY_FROM_VISUALCODE_VIEW)
      else
        local param = {
          fromId = 1,
          actorType = VisualCodeDef.ActorType.Global,
          callback = function()
          end
        }
        GetInst("VisualCodeInterface"):OpenVisualCode(param)
        SceneEditorUIInterface:HideBagByModel()
        GetInst("VisualCodeInterface"):SetOperateObjParam({type = "Global", id = 0})
        GetInst("UGCCommon"):SendTeachingCourseMsg(24001)
      end
    end,
    [SceneEditorUIDef.common.switch_ui_view] = function(eventName, param)
      if GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_resource_pool)
        SceneEditorUIInterface:ShowBagByModel()
      else
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool, {
          lib = 1,
          pageIndex = 1,
          firstClassifyID = 5
        })
        SceneEditorUIInterface:HideBagByModel()
        GetInst("VisualCodeInterface"):SetOperateObjParam({type = "UI", id = 0})
      end
    end,
    [SceneEditorUIDef.common.open_storage] = function(...)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_bag)
      ShopJumpTabView(8)
    end,
    [SceneEditorUIDef.common.open_survive] = function(...)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_bag)
      if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
        GetInst("RoleAttrManager"):OpenRoleAttrFrame()
      else
        getglobal("RoleAttrFrame"):Show()
      end
    end,
    [SceneEditorUIDef.common.open_model_introduction] = function(eventName, param)
      SceneEditorUIInterface:OpenModelIntroduction(param)
    end,
    [SceneEditorUIDef.common.close_model_introduction] = function(...)
      SceneEditorUIInterface:CloseModelIntroduction()
    end,
    [SceneEditorUIDef.frame.show] = function(eventName, param)
      if not UGCModeMgr or not UGCModeMgr:IsEditing() then
        return
      end
      local name = param.name
      MiniLog("SceneEditorUIDef.frame.show", name)
      if (name == "RoleAttrFrame" or name == "ResourceCenterShortcut" or name == "MobInteractBackpack") and ClientBackpack then
        local grid_idx = self:GetUGCCurShortcutPageStartIndex()
        ClientBackpack:setTmpShortcutMode(true)
        ClientBackpack:copyCurShotcutToOldEdit(grid_idx, grid_idx + 7)
      end
    end,
    [SceneEditorUIDef.frame.hide] = function(eventName, param)
      if not UGCModeMgr or not UGCModeMgr:IsEditing() then
        return
      end
      local name = param.name
      MiniLog("SceneEditorUIDef.frame.hide", name)
      if name == "RoleAttrFrame" or name == "ResourceCenterShortcut" or name == "MobInteractBackpack" then
        if ClientBackpack and ClientBackpack:isTmpShortcutMode() then
          ClientBackpack:setTmpShortcutMode(false)
          local grid_idx = self:GetUGCCurShortcutPageStartIndex()
          ClientBackpack:copyOldEditToCurShotcut(grid_idx, grid_idx + 7)
        else
          ClientBackpack:setTmpShortcutMode(false)
        end
      end
    end,
    [SceneEditorUIDef.common.switch_game_type_ok] = function(evetName, param)
      local spec = GetInst("SceneEditorUIDataCenter"):IsVisualEnterHigh()
      local gameType = param or GetInst("SceneEditorUIDataCenter"):GetGameType()
      if spec or gameType == SceneEditorUIDef.GAME_TYPE.CREATE or gameType == SceneEditorUIDef.GAME_TYPE.OBJECT then
        GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_NULL)
      end
      if spec then
        UGCToolConfimityVisible(false)
      else
        UGCToolConfimityVisible(true)
      end
    end,
    [SceneEditorUIDef.common.sidebar_select_typeid] = function(eventName, param)
      if param.type == SceneEditorUIDef.FUNCTION_BTN.BUILD then
        local isVisualHight = GetInst("SceneEditorUIDataCenter"):IsVisualEnterHigh()
        if isVisualHight then
          return
        end
        if type(param.isReplace) == "boolean" and param.isReplace then
          GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_REPLACEBLOCK)
          return
        end
        GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_PLACEBLOCK)
      elseif param.type == SceneEditorUIDef.FUNCTION_BTN.BRUSH then
        GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_TERRAINBRUSH)
      elseif param.type == SceneEditorUIDef.FUNCTION_BTN.REGION then
        if ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().setSelectAreaPlaceBlockId then
          local blockId = GetInst("SceneEditorUIDataCenter"):GetSelectAreaFillID()
          if blockId and 0 < blockId then
            ClientGameMgr:getCurGame():setSelectAreaPlaceBlockId(blockId)
          end
        end
        GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_TERRAINAREA)
        UGCOperateBlockViewVisible(false)
        ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_NONE)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_show_gesture, SceneEditorUIDef.GESTURE.AREA)
      elseif param.type == SceneEditorUIDef.FUNCTION_BTN.DELETE then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT)
      else
        GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_NULL)
      end
    end,
    [SceneEditorUIDef.common.flybtn_changed_type] = function(eventName, param)
      if param and IsUGCEditMode() and ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().SetFlyBtnPos then
        local scaleX = UIFrameMgr:GetScreenScaleX()
        if scaleX == 0 then
          scaleX = 1
        end
        local scaleY = UIFrameMgr:GetScreenScaleY()
        local basewidth = 109
        local reswidth = 610
        local shrinkwidth = 380
        local baseheight = 450
        local lowheight = 226
        local edge = UIFrameMgr:GetScreenEdge() / scaleX
        if param == SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT then
          ClientGameMgr:getCurGame():SetFlyBtnPos(basewidth - edge, baseheight)
        elseif param == SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_RES then
          ClientGameMgr:getCurGame():SetFlyBtnPos(reswidth - edge, baseheight)
        elseif param == SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_OBJ then
          ClientGameMgr:getCurGame():SetFlyBtnPos(reswidth - 72 - edge, baseheight)
        elseif param == SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_PLAYANDMORE then
          ClientGameMgr:getCurGame():SetFlyBtnPos(reswidth + 56 - edge, baseheight)
        elseif param == SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_SHRINK then
          ClientGameMgr:getCurGame():SetFlyBtnPos(shrinkwidth - edge, baseheight)
        elseif param == SceneEditorUIDef.FLYBTN_POS_TYPE.TOOLMODE then
          ClientGameMgr:getCurGame():SetFlyBtnPos(basewidth - edge, baseheight)
        elseif param == SceneEditorUIDef.FLYBTN_POS_TYPE.OUT then
          ClientGameMgr:getCurGame():SetFlyBtnPos(-basewidth - edge, baseheight)
        elseif param == SceneEditorUIDef.FLYBTN_POS_TYPE.COMPONENT_LIST then
          ClientGameMgr:getCurGame():SetFlyBtnPos(reswidth - 16 - edge, baseheight)
        elseif param == SceneEditorUIDef.FLYBTN_POS_TYPE.SCENETREE_SIDEBAR then
          ClientGameMgr:getCurGame():SetFlyBtnPos(reswidth - 13 - edge, baseheight)
        end
      end
    end,
    [SceneEditorUIDef.common.flybtn_changed_pos] = function(eventName, param)
      if param and param.x and param.y and IsUGCEditMode() and ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().SetFlyBtnPos then
        ClientGameMgr:getCurGame():SetFlyBtnPos(param.x, param.y)
      end
    end,
    [SceneEditorUIDef.common.rockerbtn_changed_type] = function(eventName, param)
    end
  }
  return switch
end
