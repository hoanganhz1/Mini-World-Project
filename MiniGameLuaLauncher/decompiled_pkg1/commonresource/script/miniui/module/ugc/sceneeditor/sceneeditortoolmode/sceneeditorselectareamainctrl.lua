local SceneEditorSelectAreaMainCtrl = Class("SceneEditorSelectAreaMainCtrl", ClassList.UIBaseCtrl)

function SceneEditorSelectAreaMainCtrl:Create(param)
  return ClassList.SceneEditorSelectAreaMainCtrl.new(param)
end

function SceneEditorSelectAreaMainCtrl:Init(param)
  self.super:Init(param)
end

function SceneEditorSelectAreaMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view:SetAnimControlSelectedIndex(1)
end

function SceneEditorSelectAreaMainCtrl:Refresh()
  self.super:Refresh()
  self.view:RefreshEditItem()
  self:SetSureAndCancelBtnEnable(true)
  self:RegisterKeyEvent()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.TOOLMODE)
end

function SceneEditorSelectAreaMainCtrl:Reset()
  if GetInst("MiniUIManager"):IsShown("ResourceSidebarAutoGen") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
    if ctrl and ctrl.OnMaskBtnClick then
      ctrl:OnMaskBtnClick()
    end
  end
  self.super:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorSelectAreaMainCtrl:EventTab()
  local switch = {}
  return switch
end

function SceneEditorSelectAreaMainCtrl:RegisterKeyEvent()
  if GetClientInfo():isPC() then
    local keys = {
      InputKeyCode.SDLK_DELETE,
      InputKeyCode.SDLK_ESCAPE,
      InputKeyCode.SDLK_b,
      InputKeyCode.SDLK_c,
      InputKeyCode.SDLK_1,
      InputKeyCode.SDLK_2,
      InputKeyCode.SDLK_3,
      InputKeyCode.SDLK_4,
      InputKeyCode.SDLK_5,
      InputKeyCode.SDLK_RCTRL,
      InputKeyCode.SDLK_LCTRL
    }
    if self.keyCodeEvent then
      GetInst("SceneEditorUIDataCenter"):unRegKeyboradEvent(self.keyCodeEvent)
    end
    self.keyCodeEvent = GetInst("SceneEditorUIDataCenter"):AutoRegKeyboardEvents(self.view.root, keys, function(keyCode, isDown, param)
      local curMode = GetInst("SceneEditorUIDataCenter"):GetMode()
      if curMode == UGCGAMETYPE_BUILD then
        return
      end
      local lCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
      local rCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
      local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
      self:OnKeyDown(keyCode, ctrlIsDown, isDown)
    end)
  end
end

function SceneEditorSelectAreaMainCtrl:RefreshReplaceList()
  self.model:GetBlockIdInArea()
  local replaceableBlockIds = self.model:GetReplaceableBlockIdList()
  if replaceableBlockIds == nil then
    self.view:SetReplaceListViewVisible(false)
    return
  end
  self.model:ClearReplacingBlockInfo()
  local replaceableSize = replaceableBlockIds:size()
  if replaceableSize == 0 then
    self.view:SetReplaceListViewVisible(false)
  else
    self.view:SetReplaceListViewVisible(true)
    local lastOneIndex = replaceableSize - 1
    if replaceableBlockIds[lastOneIndex] then
      ClientGameMgr:getCurGame():setNeedReplaceBlockId(replaceableBlockIds[lastOneIndex], true)
      self.model:SaveReplacingBlockInfo(lastOneIndex, true)
    end
    self.view:RefreshReplaceableList(replaceableBlockIds)
  end
end

function SceneEditorSelectAreaMainCtrl:FillBtnClick(obj, context)
  self.view:SetEditItemVisible(true)
  self.view:SetReplaceListViewVisible(false)
  ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_FILL)
  if context then
    context:preventDefault()
  end
  SceneEditorShowCenterTip(GetS(300324), false, nil, true)
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_BAR", "BoxSelectTool", "click", {standby2 = "B1"})
end

function SceneEditorSelectAreaMainCtrl:ReplaceBtnClick(obj, context)
  self.view:SetEditItemVisible(true)
  self.view:SetReplaceListViewVisible(true)
  ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_REPLACE)
  self:RefreshReplaceList()
  if context then
    context:preventDefault()
  end
  SceneEditorShowCenterTip(GetS(300328), false, nil, true)
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_BAR", "BoxSelectTool", "click", {standby2 = "B2"})
end

function SceneEditorSelectAreaMainCtrl:CopyBtnClick(obj, context)
  self.view:SetEditItemVisible(false)
  self.view:SetReplaceListViewVisible(false)
  ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_COPY)
  if context then
    context:preventDefault()
  end
  SceneEditorShowCenterTip(GetS(300329), false, nil, true)
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_BAR", "BoxSelectTool", "click", {standby2 = "B3"})
end

function SceneEditorSelectAreaMainCtrl:MoveBtnClick(obj, context)
  self.view:SetEditItemVisible(false)
  self.view:SetReplaceListViewVisible(false)
  ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_MOVE)
  if context then
    context:preventDefault()
  end
  SceneEditorShowCenterTip(GetS(300330), false, nil, true)
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_BAR", "BoxSelectTool", "click", {standby2 = "B4"})
end

function SceneEditorSelectAreaMainCtrl:DeleteBtnClick(obj, context)
  self.view:SetEditItemVisible(false)
  self.view:SetReplaceListViewVisible(false)
  ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_REMOVE)
  if context then
    context:preventDefault()
  end
  SceneEditorShowCenterTip(GetS(300324), false, nil, true)
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_BAR", "BoxSelectTool", "click", {standby2 = "B5"})
end

function SceneEditorSelectAreaMainCtrl:CancelBtnClick(obj, context)
  self.view:SetAnimControlSelectedIndex(0)
end

function SceneEditorSelectAreaMainCtrl:DestorySelectAreaFrame()
  repeat
    local curSelectIndex = self.view:GetAnimControlSelectedIndex()
    if curSelectIndex == -1 or curSelectIndex == 1 then
      return
    end
    self.model:ClearReplacingBlockInfo()
    self.view:SetReplaceListViewVisible(false)
    UGCOperateBlockViewVisible(false)
    ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_NONE)
    if context then
      context:preventDefault()
    end
    if GetInst("SceneEditorUIDataCenter"):IsVisualEnterHigh() then
      UGCToolConfimityVisible(false)
    else
      UGCToolConfimityVisible(true)
      do break end -- pseudo-goto
      SceneEditorShowCenterTip(GetS(300327), false, nil, true)
    end
  until true
end

function SceneEditorSelectAreaMainCtrl:SureBtnClick(obj, context)
  self.model:ClearReplacingBlockInfo()
  ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_CONFIRM_EXECUTE)
  if context then
    context:preventDefault()
  end
end

function SceneEditorSelectAreaMainCtrl:ReplaceListClickItem(obj, context)
  local clickIndex = self.view:GetListClickItemIndex(context)
  local replaceableBlockIds = self.model:GetReplaceableBlockIdList()
  if replaceableBlockIds == nil or replaceableBlockIds:size() == 0 or clickIndex >= replaceableBlockIds:size() then
    return
  end
  local replaceableBlockId = replaceableBlockIds[clickIndex]
  local buttonItem = tolua.cast(context:getData(), "miniui.GButton")
  if not buttonItem then
    return
  end
  local isCheck = buttonItem:isSelected()
  if isCheck then
    ClientGameMgr:getCurGame():setNeedReplaceBlockId(replaceableBlockId, true)
    self.model:SaveReplacingBlockInfo(clickIndex, true)
  else
    ClientGameMgr:getCurGame():setNeedReplaceBlockId(replaceableBlockId, false)
    self.model:SaveReplacingBlockInfo(clickIndex, nil)
  end
end

function SceneEditorSelectAreaMainCtrl:ReplaceListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GButton")
  if not itemObj then
    return
  end
  local replaceableBlockIds = self.model:GetReplaceableBlockIdList()
  if replaceableBlockIds == nil or replaceableBlockIds:size() == 0 or idx >= replaceableBlockIds:size() then
    return
  end
  local opBlock = replaceableBlockIds[idx]
  local isCheck = self.model:GetReplacingBlockInfo(idx)
  if isCheck then
    itemObj:setSelected(true)
  else
    itemObj:setSelected(false)
  end
  local gloaderCom = itemObj:getChild("icon")
  if not gloaderCom then
    return
  end
  MiniuiSetItemIcon(opBlock.blockid, gloaderCom)
  local srcId = GetBlockSrcID(opBlock.blockid)
  if IsDyeableBlockLua(srcId) then
    local defaultid = GetDefaultBlockId2(srcId)
    MiniuiSetItemIcon(defaultid or srcId, gloaderCom)
    local tempr = 255
    local tempg = 255
    local tempb = 255
    local color = GetColorFromBlockInfo(srcId, opBlock.blockData) or tonumber("ffffff", 16)
    if color ~= -1 or color ~= 0 then
      tempb = color % 256
      tempg = color / 256 % 256
      tempr = color / 65536 % 256
    end
    gloaderCom:setColor({
      r = tempr,
      g = tempg,
      b = tempb
    })
  else
    gloaderCom:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    MiniuiSetItemIcon(opBlock.blockid, gloaderCom)
  end
end

function SceneEditorSelectAreaMainCtrl:ItemEditClick(obj, context)
  local function callback(blockId, replaceIds)
    if blockId and 0 < blockId then
      GetInst("SceneEditorUIDataCenter"):SetSelectAreaFillID(blockId)
      
      if ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().setSelectAreaPlaceBlockId then
        ClientGameMgr:getCurGame():setSelectAreaPlaceBlockId(blockId)
      end
      self.view:RefreshEditItem()
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT)
    self:ResetUI()
  end
  
  local param = {}
  param.blockState = true
  param.callback = callback
  param.disableOperateUI = true
  if not GetInst("MiniUIManager"):IsShown("ResourceSidebarAutoGen") then
    GetInst("MiniUIManager"):OpenUI("ResourceSidebar", "miniui/miniworld/ugc_resourcesidebar", "ResourceSidebarAutoGen", param)
  else
    local id = GetInst("SceneEditorUIDataCenter"):GetSelectAreaFillID()
    local resSidebarCtrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
    if resSidebarCtrl and id then
      resSidebarCtrl:RefreshResList()
      resSidebarCtrl:ShowSelectBlock(id, callback)
    end
  end
  self.view:SetUiVisibleByClickEdit(false)
  GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_TOGGLE_BLOCK", "Resourcelibrary", "click")
end

function SceneEditorSelectAreaMainCtrl:ResetUI()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT)
  self.view:SetUiVisibleByClickEdit(true)
end

function SceneEditorSelectAreaMainCtrl:OnKeyDown(keyCode, ctrlIsDown, isDown)
  if InputKeyCode.SDLK_1 == keyCode and isDown then
    self.view:SetBtnHighlight(1)
    self:FillBtnClick(nil, nil)
  elseif InputKeyCode.SDLK_2 == keyCode and isDown then
    self.view:SetBtnHighlight(2)
    self:ReplaceBtnClick(nil, nil)
  elseif InputKeyCode.SDLK_3 == keyCode and isDown then
    self.view:SetBtnHighlight(3)
    self:CopyBtnClick(nil, nil)
  elseif InputKeyCode.SDLK_4 == keyCode and isDown then
    self.view:SetBtnHighlight(4)
    self:MoveBtnClick(nil, nil)
  elseif InputKeyCode.SDLK_5 == keyCode and isDown then
    self.view:SetBtnHighlight(5)
    self:DeleteBtnClick(nil, nil)
  elseif InputKeyCode.SDLK_c == keyCode and ctrlIsDown and isDown then
    self.view:SetBtnHighlight(3)
    self:CopyBtnClick(nil, nil)
  elseif InputKeyCode.SDLK_DELETE == keyCode and isDown then
    self.view:SetBtnHighlight(5)
    self:DeleteBtnClick(nil, nil)
  elseif InputKeyCode.SDLK_b == keyCode and isDown then
    self:ItemEditClick(nil, nil)
  elseif InputKeyCode.SDLK_ESCAPE == keyCode and isDown then
    threadpool:work(function()
      threadpool:wait(0.1)
      self:CancelBtnClick(nil, nil)
    end)
  end
end

function SceneEditorSelectAreaMainCtrl:SetSureAndCancelBtnEnable(bEnable)
  self.view:SetSureAndCancelBtnEnable(bEnable)
end
