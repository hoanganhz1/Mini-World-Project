g_SelectedUgcBluePrint = false

local function ShowMenu()
  getglobal("UgcBluePrintFrameRotateBtn"):Show()
  getglobal("UgcBluePrintFrameMirrorBtn"):Show()
  getglobal("UgcBluePrintFrameBankBtn"):Show()
  getglobal("UgcBluePrintFrameSaveBtn"):Hide()
  getglobal("UgcBluePrintFrameCancelBtn"):Hide()
  getglobal("UgcBluePrintFrameBackBtn"):Hide()
end

local function ShowSave()
  getglobal("UgcBluePrintFrameRotateBtn"):Hide()
  getglobal("UgcBluePrintFrameMirrorBtn"):Hide()
  getglobal("UgcBluePrintFrameBankBtn"):Hide()
  getglobal("UgcBluePrintFrameSaveBtn"):Show()
  getglobal("UgcBluePrintFrameCancelBtn"):Show()
  getglobal("UgcBluePrintFrameBackBtn"):Hide()
end

local function ShowLib()
  getglobal("UgcBluePrintFrameRotateBtn"):Hide()
  getglobal("UgcBluePrintFrameMirrorBtn"):Hide()
  getglobal("UgcBluePrintFrameBankBtn"):Show()
  getglobal("UgcBluePrintFrameSaveBtn"):Hide()
  getglobal("UgcBluePrintFrameCancelBtn"):Hide()
  getglobal("UgcBluePrintFrameBackBtn"):Hide()
end

function UGCBluePrintTool_OnUse(player, world, x, y, z, dir)
  print("UGCBluePrintTool_OnUse ======================================")
  if UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD and player and player:hasUIControl() then
    local itemid = player:getCurToolID()
    if itemid == UGCSPECIALITEM_BP and UGCBluePrintMgrIns then
      local state = UGCBluePrintMgrIns:getCurState()
      if state >= UgcBluePrintPacking then
        if state < UgcBluePrintPackedB then
          UGCBluePrintMgrIns:excuteWithRightClickCmd()
          state = UGCBluePrintMgrIns:getCurState()
          if state == UgcBluePrintPackedB then
            ShowSave()
          end
        end
      else
        local curgame = ClientGameMgr:getCurGame()
        if curgame and curgame.setPixelMapEnable then
          curgame:setPixelMapEnable(false)
        end
        UGCBluePrintMgrIns:excuteWithRightClickCmd()
        state = UGCBluePrintMgrIns:getCurState()
        local eventTb = {}
        eventTb.standby2 = UGCBluePrintMgrIns:GetCurSelectBluePrintId()
        if state == UgcBluePrintPlaceStatic then
          eventTb.standby1 = 1
        elseif state == UgcBluePrintPlacing then
          eventTb.standby1 = 2
        end
        GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "BlueprintUse", "click", eventTb)
      end
    end
    UGCGetBluePrintChangeOperateStatus()
    return true
  end
  return false
end

function EnterUgcBluePrintState()
  if UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD and UGCBluePrintMgrIns then
    g_SelectedUgcBluePrint = true
    getglobal("PcGuideKeySightMode"):Hide()
    getglobal("UgcBluePrintFrame"):Show()
    ShowMenu()
    UGCBluePrintMgrIns:start()
    UGCGetBluePrintChangeOperateStatus()
  end
end

function LeaveUgcBluePrintState()
  local curgame = ClientGameMgr:getCurGame()
  if curgame and curgame.setPixelMapEnable then
    curgame:setPixelMapEnable(true)
  end
  if g_SelectedUgcBluePrint then
    g_SelectedUgcBluePrint = false
    getglobal("UgcBluePrintFrame"):Hide()
    if UGCBluePrintMgrIns then
      UGCBluePrintMgrIns:exit()
    end
    UGCGetBluePrintChangeOperateStatus()
  end
end

function UgcBluePrintFrameBackBtn_OnClick()
  if not UGCBluePrintMgrIns then
    return
  end
  UgcBluePrintEsc()
end

function UgcBluePrintFrameRotateBtn_OnClick()
  if not UGCBluePrintMgrIns then
    return
  end
  UGCBluePrintMgrIns:RotateShapeType()
  GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "BlueprintMirror", "click")
end

function UgcBluePrintFrameMirrorBtn_OnClick()
  if not UGCBluePrintMgrIns then
    return
  end
  UGCBluePrintMgrIns:MirrorShapeType()
  GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "BlueprintRotate", "click")
end

function UgcBluePrintFrameBankBtn_OnClick()
  if UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "BlueprintLib", "click")
    if not GetInst("MiniUIManager"):IsShown("UgcBluePrintListAutoGen") then
      local param = {disableOperateUI = true}
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_sceneeditor"
      })
      GetInst("MiniUIManager"):OpenUI("UgcBluePrintList", "miniui/miniworld/ugc_sceneeditor", "UgcBluePrintListAutoGen", param)
    end
  end
end

function UgcBluePrintSelect(key, type)
  if UGCBluePrintMgrIns then
    local state = UGCBluePrintMgrIns:getCurState()
    if state == UgcBluePrintPlacing then
      SceneEditorShowCenterTip(GetS(15040), false, nil, true)
      return false
    end
    UGCBluePrintMgrIns:selectBluePrint(key, type)
    ShowMenu()
    UGCGetBluePrintChangeOperateStatus()
    return true
  end
  return false
end

function UgcBluePrintMake()
  if UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD and CurMainPlayer then
    local itemid = CurMainPlayer:getCurToolID()
    if itemid == UGCSPECIALITEM_BP and CurMainPlayer:isPlayerControl() and UGCBluePrintMgrIns then
      GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "BlueprintAdd", "view")
      local state = UGCBluePrintMgrIns:getCurState()
      if state < UgcBluePrintPacking then
        UGCBluePrintMgrIns:startPacking()
        ShowLib()
        UGCGetBluePrintChangeOperateStatus()
        SceneEditorShowCenterTip(GetS(15043), false, nil, true)
        if CurMainPlayer and not CurMainPlayer:isSightMode() then
          CurMainPlayer:setSightMode(true)
        end
      end
    end
  end
end

function UgcBluePrintFrameSaveBtn_OnClick()
  if not UGCBluePrintMgrIns then
    return
  end
  if UGCBluePrintMgrIns:getCurState() == UgcBluePrintPackedB then
    UGCBluePrintMgrIns:excuteWithRightClickCmd()
    if UGCBluePrintMgrIns:getCurState() == UgcBluePrintPackedSave then
      local defaultName = GetS(15029)
      local index = 0
      local owid = G_GetFromMapid()
      if CSOWorldMgr and owid then
        if not CSOWorldMgr:findWDescExt(owid) then
          CSOWorldMgr:loadDescExt(owid)
        end
        index = CSOWorldMgr:GetWDescExtValue(owid, "UgcBluePrintIdx") or 0
      end
      index = index + 1
      defaultName = defaultName .. index
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_sceneeditor"
      })
      GetInst("MiniUIManager"):OpenUI("UgcBluePrintSaveView", "miniui/miniworld/ugc_sceneeditor", "UgcBluePrintSaveAutoGen", {
        bpInst = {
          OnNotify = function(self, event, name)
            if event == UgcBluePrintDef.msg.SAVE_BLUEPRINT_CANCLE then
              UgcBluePrintEsc()
            elseif event == UgcBluePrintDef.msg.SAVE_BLUEPRINT_FINISH then
              if CSOWorldMgr and owid then
                CSOWorldMgr:UpdateWDescExt(owid, "UgcBluePrintIdx", index)
              end
              name = name or defaultName
              local oldNum = UGCBluePrintMgrIns:GetBluePrintNums(CustomBluePrint)
              if UGCBluePrintMgrIns:SaveTmpNormalBluePrint2Local(name) then
                local num = UGCBluePrintMgrIns:GetBluePrintNums(CustomBluePrint)
                if 0 < num and oldNum < num then
                  local blueprint = UGCBluePrintMgrIns:GetBluePrint(CustomBluePrint, num - 1)
                  if blueprint and GetInst("UgcBluePrintListDesc"):AddBluePrint(CustomBluePrint, blueprint:GetKey(), blueprint:GetName()) then
                    GetInst("UgcBluePrintListDesc"):Save(CustomBluePrint)
                  end
                end
                ShowLib()
                UGCGetBluePrintChangeOperateStatus()
                SceneEditorShowCenterTip(GetS(15044), false, nil, true)
                local eventTb = {}
                eventTb.standby1 = name
                eventTb.standby2 = UGCBluePrintMgrIns:GetCurBuildBluePrintSize()
                GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "BlueprintSave", "click", eventTb)
              end
            end
          end,
          defaultName = defaultName
        }
      })
      UGCGetBluePrintChangeOperateStatus()
    else
      UgcBluePrintEsc()
      SceneEditorShowCenterTip(GetS(15042), false, nil, true)
    end
  end
end

function UgcBluePrintFrameCancelBtn_OnClick()
  UgcBluePrintEsc()
end

function UgcBluePrintEsc()
  if UGCBluePrintMgrIns then
    local state = UGCBluePrintMgrIns:getCurState()
    if state == UgcBluePrintPacking or state == UgcBluePrintPackedA then
      UGCBluePrintMgrIns:excuteWithEscCmd()
      ShowMenu()
    elseif state == UgcBluePrintPackedB then
      UGCBluePrintMgrIns:excuteWithEscCmd()
      ShowLib()
    elseif state == UgcBluePrintPackedSave then
      UGCBluePrintMgrIns:excuteWithEscCmd()
      ShowLib()
      GetInst("MiniUIManager"):CloseUI("UgcBluePrintSaveAutoGen")
    elseif state == UgcBluePrintPlace then
      if not CurMainPlayer:isSightMode() then
        CurMainPlayer:setSightMode(true)
      else
        GetInst("ExitGameMenuInterface"):ShowExit()
        ClientCurGame:setInSetting(true)
      end
    elseif state == UgcBluePrintPlaceStatic then
      UGCBluePrintMgrIns:excuteWithEscCmd()
    elseif state == UgcBluePrintPlacing then
    end
    UGCGetBluePrintChangeOperateStatus()
  end
end

function UGCGetBluePrintChangeOperateStatus()
  if not GetClientInfo():isPC() then
    local state = UGCBluePrintMgrIns:getCurState()
    local status = 0
    if state == UgcBluePrintPlace then
      status = 1
    elseif state == UgcBluePrintPlaceStatic then
      status = 2
    elseif state == UgcBluePrintPlacing then
      status = 1
    else
      status = 0
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.fresh_blueprint_item_view, {status = status})
  else
    local state = UGCBluePrintMgrIns:getCurState()
    if state == UgcBluePrintPlaceStatic then
      getglobal("UgcBluePrintFrameBackBtn"):Show()
      SceneEditorShowCenterTip(GetS(15041), false, nil, false)
    else
      getglobal("UgcBluePrintFrameBackBtn"):Hide()
      SceneEditorHideCenterTip()
    end
  end
end

function OpenSpecailItemView(itemid)
  if itemid == UGCSPECIALITEM_BP then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      CloseSpecailItemView(UGCSPECIALITEM_TREE)
      if not GetClientInfo():isPC() then
        if not GetInst("MiniUIManager"):IsShown("BlueprintItemAutoGen") then
          GetInst("MiniUIManager"):CloseUI("BlueprintItemAutoGen", true)
          local param = {itemid = itemid, disableOperateUI = true}
          UIPackage:addPackage("miniui/miniworld/ugc_specialItem")
          GetInst("MiniUIManager"):OpenUI("BlueprintItem", "miniui/miniworld/ugc_specialItem", "BlueprintItemAutoGen", param)
        end
        if UGCModeMgr and UGCModeMgr.ShowBlueprintUseBtn then
          UGCModeMgr:ShowBlueprintUseBtn(true)
        end
      end
      EnterUgcBluePrintState()
    end
  else
    CloseSpecailItemView(UGCSPECIALITEM_BP)
    GetInst("MiniUIManager"):CloseUI("SpecialItemAutoGen", true)
    local param = {itemid = itemid, disableOperateUI = true}
    UIPackage:addPackage("miniui/miniworld/ugc_specialItem")
    GetInst("MiniUIManager"):OpenUI("SpecialItem", "miniui/miniworld/ugc_specialItem", "SpecialItemAutoGen", param)
  end
end

function CloseSpecailItemView(itemid)
  if itemid == UGCSPECIALITEM_BP then
    LeaveUgcBluePrintState()
    if not GetClientInfo():isPC() then
      if GetInst("MiniUIManager"):IsShown("BlueprintItemAutoGen") then
        GetInst("MiniUIManager"):CloseUI("BlueprintItemAutoGen", true)
      end
      if UGCModeMgr and UGCModeMgr.ShowBlueprintUseBtn then
        UGCModeMgr:ShowBlueprintUseBtn(false)
      end
    end
  elseif itemid == UGCSPECIALITEM_TREE or UGCSPECIALITEM_RIVER == itemid then
    if GetInst("MiniUIManager"):IsShown("SpecialItemAutoGen") then
      GetInst("MiniUIManager"):CloseUI("SpecialItemAutoGen", true)
    end
  else
    if GetInst("MiniUIManager"):IsShown("SpecialItemAutoGen") then
      GetInst("MiniUIManager"):CloseUI("SpecialItemAutoGen", true)
    end
    LeaveUgcBluePrintState()
    if not GetClientInfo():isPC() then
      if GetInst("MiniUIManager"):IsShown("BlueprintItemAutoGen") then
        GetInst("MiniUIManager"):CloseUI("BlueprintItemAutoGen", true)
      end
      if UGCModeMgr and UGCModeMgr.ShowBlueprintUseBtn then
        UGCModeMgr:ShowBlueprintUseBtn(false)
      end
    end
  end
end

function ShowSpecilaItemSelectView(itemid)
  if UGCSPECIALITEM_TREE == itemid or UGCSPECIALITEM_RIVER == itemid then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_specialitem_select_view)
  elseif UGCSPECIALITEM_BP == itemid then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      UgcBluePrintFrameBankBtn_OnClick()
    end
  end
end
