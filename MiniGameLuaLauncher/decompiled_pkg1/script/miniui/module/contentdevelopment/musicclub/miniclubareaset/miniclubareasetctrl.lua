local MiniClubAreaSetCtrl = Class("MiniClubAreaSetCtrl", ClassList.UIBaseCtrl)

function MiniClubAreaSetCtrl:Create(param)
  return ClassList.MiniClubAreaSetCtrl.new(param)
end

function MiniClubAreaSetCtrl:Init(param)
end

function MiniClubAreaSetCtrl:Start()
  self.view:InitUI()
  self:RefreshSetArea()
  self:RefreshAwardList()
  if CurWorld then
    self.worldid = CurWorld:getOWID()
  end
  standReportEvent("411", "MINICLUB_DETAILS", "-", "view", {
    cid = tostring(self.worldid)
  })
end

function MiniClubAreaSetCtrl:HelpBtnClick()
  self.view.widgets.helpPanel:setVisible(true)
  standReportEvent("411", "MINICLUB_DETAILS", "HelpButton", "click", {
    cid = tostring(self.worldid)
  })
end

function MiniClubAreaSetCtrl:HelpCloseBtnClick()
  self.view.widgets.helpPanel:setVisible(false)
end

function MiniClubAreaSetCtrl:AreaBtnClick()
  GetInst("MiniUIManager"):HideUI("MiniClubAreaSetAutoGen")
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    GetInst("MiniUIManager"):HideUI("SceneEditorMainframeAutoGen")
    local param = {
      mode = SceneEditorUIDef.EDIT_MODE.OBJ_SELECT,
      objSelectType = SceneEditorUIDef.OBJTYPE.AREA,
      callback = function(data)
        local ui = GetInst("MiniUIManager").uilist.MiniClubAreaSetAutoGen
        if ui and ui.node then
          ui.node:setVisible(true)
        end
        if data then
          GetInst("MiniClubInterface"):SetCurBlockAreaData(data.uuid, data.resourceName)
          self:RefreshSetArea()
        end
        self:ShowToolModeUI()
        GetInst("MiniClubInterface"):SetIsMiniClub(false)
        local toolModeFrameObj = GetInst("UIManager"):GetCtrl("ToolModeFrame")
        if toolModeFrameObj and toolModeFrameObj.model then
          toolModeFrameObj.model:SetIncomingParam(nil)
        end
      end
    }
    GetInst("SceneEditorUIDataCenter"):SetSpecialMode(param)
    local param = {
      gameType = SceneEditorUIDef.GAME_TYPE.BUILD
    }
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
    GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
  else
    local param = {}
    param.useType = 230001
    param.isMiniClub = true
    param.tapType = TOOL_MODE_AREA
    
    function param.musicClubCb(data)
      local ui = GetInst("MiniUIManager").uilist.MiniClubAreaSetAutoGen
      if ui and ui.node then
        ui.node:setVisible(true)
      end
      if data then
        GetInst("MiniClubInterface"):SetCurBlockAreaData(data.uuid, data.name)
        self:RefreshSetArea()
      end
      self:ShowToolModeUI()
      GetInst("MiniClubInterface"):SetIsMiniClub(false)
      local toolModeFrameObj = GetInst("UIManager"):GetCtrl("ToolModeFrame")
      if toolModeFrameObj and toolModeFrameObj.model then
        toolModeFrameObj.model:SetIncomingParam(nil)
      end
    end
    
    GetInst("MiniClubInterface"):SetIsMiniClub(true)
    GetInst("UIManager"):Open("ToolObjLib", param)
  end
end

function MiniClubAreaSetCtrl:ShowToolModeUI()
  if CurWorld then
    CurWorld:gotoToolMode(TOOL_MODE_NONE)
  end
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    SceneEditorUIInterface:ShowNode()
  else
    if not getglobal("ToolObjLibBodyHandle"):IsShown() then
      getglobal("ToolObjLibBodyHandle"):Show()
    end
    if not getglobal("PlayShortcut"):IsShown() then
      getglobal("PlayShortcut"):Show()
    end
    if not getglobal("PlayMainFrameBackpack"):IsShown() then
      getglobal("PlayMainFrameBackpack"):Show()
    end
    GetInst("UIManager"):Open("ToolModeFrame")
  end
  standReportEvent("411", "MINICLUB_DETAILS", "SiteAreaButton", "click", {
    cid = tostring(self.worldid)
  })
end

function MiniClubAreaSetCtrl:AwardBtnClick()
  local listData = GetInst("MiniClubInterface"):GetCurBlockSetData()
  if listData and 10 <= #listData then
    ShowGameTipsWithoutFilter(GetS(111543))
    return
  end
  self:OpenSetAwardUI()
  standReportEvent("411", "MINICLUB_DETAILS", "PrizeButton", "click", {
    cid = tostring(self.worldid)
  })
end

function MiniClubAreaSetCtrl:SaveBtnClick()
  local areaId = GetInst("MiniClubInterface"):GetCurBlockAreaData()
  if not areaId then
    ShowGameTipsWithoutFilter(GetS(111503))
    return
  end
  if not TriggerObjLibMgr:getAreaDataByUUID(areaId) then
    ShowGameTipsWithoutFilter(GetS(111544))
    return
  end
  GetInst("musicLibraryManager"):SaveUserData()
  GetInst("MiniClubInterface"):SaveBlockData()
  if GetInst("musicLibraryManager"):isOpen() then
    local songNum = #GetInst("musicLibraryManager"):GetPresetSongList()
    standReportEvent("411", "MINICLUB_DETAILS", "SaveButton", "click", {
      cid = tostring(self.worldid),
      standby1 = songNum
    })
  else
    standReportEvent("411", "MINICLUB_DETAILS", "SaveButton", "click", {
      cid = tostring(self.worldid)
    })
  end
  GetInst("musicLibraryManager"):SaveUserData()
  self:CloseBtnClick(true)
end

function MiniClubAreaSetCtrl:CloseBtnClick(isSaveClose)
  GetInst("MiniUIManager"):CloseUI("MiniClubAreaSetAutoGen")
  GetInst("MiniClubInterface"):SetIsMiniClub(false)
  if not isSaveClose then
    standReportEvent("411", "MINICLUB_DETAILS", "Close", "click", {
      cid = tostring(self.worldid)
    })
  end
end

function MiniClubAreaSetCtrl:RefreshSetArea()
  local areaId, areaName = GetInst("MiniClubInterface"):GetCurBlockAreaData()
  if areaName and TriggerObjLibMgr:getAreaDataByUUID(areaId) then
    self.view.widgets.areaName:setText(areaName)
    self.view.root:getController("areaController"):setSelectedIndex(1)
    self.view.widgets.areaBtn:setText(GetS(35883))
  else
    self.view.root:getController("areaController"):setSelectedIndex(0)
  end
end

function MiniClubAreaSetCtrl:RefreshAwardList()
  local listData = GetInst("MiniClubInterface"):GetCurBlockSetData()
  if listData and 10 <= #listData then
    self.view.widgets.awardBtn:setGrayed(true)
  else
    self.view.widgets.awardBtn:setGrayed(false)
  end
  local list = self.view.widgets.awardList
  if listData and 0 < #listData then
    local numItems = #listData
    list:setNumItems(numItems)
    for i = 1, numItems do
      local itemObj = list:getChildAt(i - 1)
      self.view:RenderListItem(i, itemObj, listData[i].awardId)
      GetInst("MiniUIEventDispatcher"):addEventListener(itemObj, UIEventType_Click, function(obj, context)
        self:OpenSetAwardUI(i)
      end)
    end
  else
    list:setNumItems(0)
  end
  self.view:UpdateSongBtnCompPos()
end

function MiniClubAreaSetCtrl:OpenSetAwardUI(itemIdx)
  GetInst("MiniUIManager"):HideUI("MiniClubAreaSetAutoGen")
  GetInst("MiniUIManager"):OpenUI("MiniClubAwardSet", "miniui/miniworld/musicclub", "MiniClubAwardSetAutoGen", {
    itemIdx = itemIdx,
    refreshCb = function(slf, isRefresh)
      local ui = GetInst("MiniUIManager").uilist.MiniClubAreaSetAutoGen
      if ui and ui.node then
        ui.node:setVisible(true)
      end
      if isRefresh then
        self:RefreshAwardList()
      end
    end
  })
end

function MiniClubAreaSetCtrl:Refresh()
  GetInst("musicLibraryManager"):ResetUserData()
  self.view:UpdatePresetSongNum()
end

function MiniClubAreaSetCtrl:Reset()
end

function MiniClubAreaSetCtrl:AddSongBtnClick()
  standReportEvent("411", "MINICLUB_DETAILS", "SongButton", "click", {
    cid = tostring(self.worldid)
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/MIDIMusic",
    "miniui/miniworld/QQMusicPlayer",
    "miniui/miniworld/musicclub"
  })
  GetInst("MiniUIManager"):OpenUI("MiniClubSet/musicLibrary", "miniui/miniworld/musicclub", "musicLibraryAutoGen", {})
end

return MiniClubAreaSetCtrl
