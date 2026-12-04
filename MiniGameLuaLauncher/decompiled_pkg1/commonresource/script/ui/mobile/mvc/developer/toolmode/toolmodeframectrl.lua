local ToolModeFrameCtrl = Class("ToolModeFrameCtrl", ClassList.UIBaseCtrl)

function ToolModeFrameCtrl:Create(param)
  print("ToolModeFrameCtrl:Create:")
  return ClassList.ToolModeFrameCtrl.new(param)
end

function ToolModeFrameCtrl:Init(param)
  print("ToolModeFrameCtrl:Init:")
  self.curToolMode = 0
  self.update = {}
  self.update.oldToolMode = 0
  self.update.oldState = 0
  self.update.shortcutShown = false
  self.update.backpackShown = false
  getglobal("ToolModeFrame"):RegisterEvent("GE_TOOLMODE_AREA_REEVIEWPOS")
  getglobal("ToolModeFrame"):RegisterEvent("GE_TOOLMODE_COMMON")
  getglobal("ToolModeFrame"):RegisterEvent("GIE_ENTER_WORLD")
  getglobal("ToolModeFrame"):setUpdateTime(0.5)
  self:AddGameEvent()
end

function ToolModeFrameCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.EnterWorld, function()
    if IsUIFrameShown("ToolObjLib") then
      GetInst("UIManager"):Close("ToolObjLib")
    end
  end)
  SubscribeGameEvent(nil, GameEventType.ToolModeAreaPreviewPos, function(context)
    local paramData = context:GetParamData()
    local ToolType = paramData.nToolType
    local state = paramData.state
    local x = paramData.x
    local y = paramData.y
    local z = paramData.z
    if ToolType == TOOL_MODE_DISPLAYBOARD then
      ToolType = 4
      x = x + 100
      y = y + 100
    end
    self.view:UpdatePreviewFrame(ToolType, x, y, z)
  end)
  SubscribeGameEvent(nil, GameEventType.ToolModeCommon, function(context)
    local paramData = context:GetParamData()
    local ToolType = paramData.nToolType
    local nHandleType = paramData.nHandleType
    local nRet = paramData.nRet
    local nameIndex = paramData.nameIndex
    local nState = paramData.nState
    local name = paramData.name
    if UGCModeMgr and UGCModeMgr:IsUGCMode() then
      return
    end
    print("ToolModeFrameCtrl:OnEvent ToolType = ", ToolType, ", nHandleType = ", nHandleType)
    if nRet == 1 and nHandleType == 1 then
      local bCreate = false
      if ToolType == 1 and nState == 0 then
        ShowGameTipsWithoutFilter(GetS(14519, nameIndex), 3)
        bCreate = true
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_regiontool")
      elseif ToolType == 2 then
        ShowGameTipsWithoutFilter(GetS(14520, nameIndex), 3)
        bCreate = true
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_locationtool")
      elseif ToolType == 3 and 0 < nState then
        ShowGameTipsWithoutFilter(GetS(14521, name), 3)
        bCreate = true
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_biologytool")
      elseif ToolType == 5 and nState == 0 then
        ShowGameTipsWithoutFilter(GetS(14541, nameIndex), 3)
        bCreate = true
      end
      self:StandReportEvent("OBJECT_BASE", "NewComplete", "view", {standby1 = ToolType})
      local state = self:GetCurToolState()
      self.view:Refresh(self.curToolMode, state, LivingToolMgr:getSelectType())
      if bCreate then
        print("is create:")
        if self:IsUseMode() then
          print("111:")
          local param = self.model:GetIncomingParam()
          print(param)
          local objLibParam = param.objLibParam
          if objLibParam then
            print("222")
            if self.curToolMode == TOOL_MODE_ACTOR then
              LivingToolMgr:cancelSelect()
            end
            GetInst("UIManager"):Open("ToolObjLib", objLibParam)
            if CurMainPlayer and CurMainPlayer:isSightMode() then
              CurMainPlayer:setSightMode(false)
            end
          end
        elseif GetInst("MiniClubInterface"):IsMiniClub() then
          if self.curToolMode == TOOL_MODE_ACTOR then
            LivingToolMgr:cancelSelect()
          end
          GetInst("UIManager"):Open("ToolObjLib")
          if CurMainPlayer and CurMainPlayer:isSightMode() then
            CurMainPlayer:setSightMode(false)
          end
        end
      end
    elseif nRet == 1 and nHandleType == 2 then
      if ToolType == 1 and nState == 2 then
        local tips = GetS(14531, name)
        ShowGameTipsWithoutFilter(tips, 3)
      end
      if ToolType == 5 and nState == 0 then
        local tips = GetS(14531, name)
        ShowGameTipsWithoutFilter(tips, 3)
      end
      local state = self:GetCurToolState()
      self.view:Refresh(self.curToolMode, state, LivingToolMgr:getSelectType())
    elseif nHandleType == 5 and ToolType == 5 then
      local tips
      if nRet == 0 then
        tips = GetS(14545)
      elseif nRet == 1 then
        tips = GetS(14544)
      end
      if tips then
        ShowGameTipsWithoutFilter(tips, 3)
      end
      local state = self:GetCurToolState()
      self.view:Refresh(self.curToolMode, state, LivingToolMgr:getSelectType())
    elseif nHandleType == 3 and IsUIFrameShown(self.define.uiName) then
      self:Refresh()
    end
  end)
end

function ToolModeFrameCtrl:OnEvent()
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    return
  end
  local ge = GameEventQue:getCurEvent()
  if ge and arg1 == "GE_TOOLMODE_AREA_REEVIEWPOS" then
    local ToolType = ge.body.toolmodePreviewPosInfo.nToolType
    local state = ge.body.toolmodePreviewPosInfo.state
    local x = ge.body.toolmodePreviewPosInfo.x
    local y = ge.body.toolmodePreviewPosInfo.y
    local z = ge.body.toolmodePreviewPosInfo.z
    if ToolType == TOOL_MODE_DISPLAYBOARD then
      ToolType = 4
      x = x + 100
      y = y + 100
    end
    self.view:UpdatePreviewFrame(ToolType, x, y, z)
  elseif ge and arg1 == "GE_TOOLMODE_COMMON" then
    local ToolType = ge.body.toolmodeCommonInfo.nToolType
    local nHandleType = ge.body.toolmodeCommonInfo.nHandleType
    local nRet = ge.body.toolmodeCommonInfo.nRet
    local nameIndex = ge.body.toolmodeCommonInfo.nameIndex
    local nState = ge.body.toolmodeCommonInfo.nState
    local name = ge.body.toolmodeCommonInfo.name
    print("ToolModeFrameCtrl:OnEvent ToolType = ", ToolType, ", nHandleType = ", nHandleType)
    if nRet == 1 and nHandleType == 1 then
      local bCreate = false
      if ToolType == 1 and nState == 0 then
        ShowGameTipsWithoutFilter(GetS(14519, nameIndex), 3)
        bCreate = true
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_regiontool")
      elseif ToolType == 2 then
        ShowGameTipsWithoutFilter(GetS(14520, nameIndex), 3)
        bCreate = true
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_locationtool")
      elseif ToolType == 3 and 0 < nState then
        ShowGameTipsWithoutFilter(GetS(14521, name), 3)
        bCreate = true
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_biologytool")
      elseif ToolType == 5 and nState == 0 then
        ShowGameTipsWithoutFilter(GetS(14541, nameIndex), 3)
        bCreate = true
      end
      self:StandReportEvent("OBJECT_BASE", "NewComplete", "view", {standby1 = ToolType})
      local state = self:GetCurToolState()
      self.view:Refresh(self.curToolMode, state, LivingToolMgr:getSelectType())
      if bCreate then
        print("is create:")
        if self:IsUseMode() then
          print("111:")
          local param = self.model:GetIncomingParam()
          print(param)
          local objLibParam = param.objLibParam
          if objLibParam then
            print("222")
            if self.curToolMode == TOOL_MODE_ACTOR then
              LivingToolMgr:cancelSelect()
            end
            GetInst("UIManager"):Open("ToolObjLib", objLibParam)
            if CurMainPlayer and CurMainPlayer:isSightMode() then
              CurMainPlayer:setSightMode(false)
            end
          end
        elseif GetInst("MiniClubInterface"):IsMiniClub() then
          if self.curToolMode == TOOL_MODE_ACTOR then
            LivingToolMgr:cancelSelect()
          end
          GetInst("UIManager"):Open("ToolObjLib")
          if CurMainPlayer and CurMainPlayer:isSightMode() then
            CurMainPlayer:setSightMode(false)
          end
        end
      end
    elseif nRet == 1 and nHandleType == 2 then
      if ToolType == 1 and nState == 2 then
        local tips = GetS(14531, name)
        ShowGameTipsWithoutFilter(tips, 3)
      end
      if ToolType == 5 and nState == 0 then
        local tips = GetS(14531, name)
        ShowGameTipsWithoutFilter(tips, 3)
      end
      local state = self:GetCurToolState()
      self.view:Refresh(self.curToolMode, state, LivingToolMgr:getSelectType())
    elseif nHandleType == 5 and ToolType == 5 then
      local tips
      if nRet == 0 then
        tips = GetS(14545)
      elseif nRet == 1 then
        tips = GetS(14544)
      end
      if tips then
        ShowGameTipsWithoutFilter(tips, 3)
      end
      local state = self:GetCurToolState()
      self.view:Refresh(self.curToolMode, state, LivingToolMgr:getSelectType())
    elseif nHandleType == 3 and IsUIFrameShown(self.define.uiName) then
      self:Refresh()
    end
  elseif ge and arg1 == "GIE_ENTER_WORLD" and IsUIFrameShown("ToolObjLib") then
    GetInst("UIManager"):Close("ToolObjLib")
  end
end

function ToolModeFrameCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ToolModeFrameCtrl:OnUpdate()
  local curToolMode = self.curToolMode
  local state = 0
end

function ToolModeFrameCtrl:GetCurToolState()
  local curToolMode = self.curToolMode
  local state = 0
  if curToolMode == 1 then
    state = TriggerObjLibMgr:getAreaState()
  elseif curToolMode == 2 then
  elseif curToolMode == 3 then
    state = LivingToolMgr:getSelectType()
    if state == 1 then
      state = 0
    else
      state = LivingToolMgr:getState()
    end
  elseif curToolMode == 4 then
    state = TriggerObjLibMgr:GetDisplayBoardMappingState()
  end
  return state
end

function ToolModeFrameCtrl:IsUseMode()
  local param = self.model:GetIncomingParam()
  if param and param.strOpenType and param.strOpenType == "trigger" then
    return true
  end
  return false
end

function ToolModeFrameCtrl:CanSwitchToolMode()
  local canSwitch = true
  if self:IsUseMode() then
    canSwitch = false
  else
    local state = self:GetCurToolState()
    local curToolMode = self.curToolMode
    if curToolMode == 1 then
      if state == 8 then
        canSwitch = true
      else
        canSwitch = false
      end
    elseif curToolMode == 3 then
      if state == 0 then
        canSwitch = true
      else
        canSwitch = false
      end
      if IsUIFrameShown("DeveloperResourceLib") then
        canSwitch = false
      end
    end
  end
  return canSwitch
end

function ToolModeFrameCtrl:Start()
end

function ToolModeFrameCtrl:Reset()
  if IsUIFrameShown("DeveloperResourceLib") then
    GetInst("UIManager"):Close("DeveloperResourceLib")
  end
end

function ToolModeFrameCtrl:Refresh()
  print("ToolModeFrameCtrl:Refresh:")
  if IsUGCEditing() then
    GetInst("UIManager"):Close("ToolModeFrame")
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    print("in game")
  else
    print("not in game")
    return
  end
  self.update.oldToolMode = 0
  self.update.oldState = 0
  if CurWorld and CurWorld:isGameMakerToolMode() then
    self.curToolMode = CurWorld:getToolModeCurType()
    if self.curToolMode == TOOL_MODE_DISPLAYBOARD then
      self.curToolMode = 4
    end
    print("ToolModeFrameCtrl:Refresh curToolMode = " .. self.curToolMode)
  else
    self.curToolMode = TOOL_MODE_NONE
  end
  local state = self:GetCurToolState()
  self.view:Refresh(self.curToolMode, state, LivingToolMgr:getSelectType(), self:IsUseMode())
  self.view:UpdateLivesToolType(LivingToolMgr:getSelectType())
  local showbtnState = self:GetShowBtnState()
  self.view:UpdateShowBtnState(showbtnState)
  if showbtnState == self.view.showbtnState.show_open then
    LivingToolMgr:showAllPreviewLives(true)
  elseif self.curToolMode > TOOL_MODE_NONE then
    LivingToolMgr:showAllPreviewLives(true)
  else
    LivingToolMgr:showAllPreviewLives(false)
  end
  self.view:DisplayBoardVisible()
end

function ToolModeFrameCtrl:ToolModeBtnClick()
  if CurWorld and CurWorld:isGameMakerToolMode() == true then
    CurWorld:quitToolMode()
    self.curToolMode = TOOL_MODE_NONE
    local state = self:GetCurToolState()
    self.view:Refresh(self.curToolMode, state, nil, self:IsUseMode())
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
    end
    if getglobal("ToolObjLib"):IsShown() then
      GetInst("UIManager"):Close("ToolObjLib")
    end
    if TriggerObjLibMgr and TriggerObjLibMgr.getDisplayBoardMgr then
      local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
      if boardmgr and boardmgr.ShowDisplayBoardSelectView then
        boardmgr:ShowDisplayBoardSelectView()
      end
    end
    if not getglobal("GongNengFrame"):IsShown() then
      getglobal("GongNengFrame"):Show()
    end
    self:StandReportEvent("TOOL_MODEL_BOTTOM", "ToolModelNoSelect", "view")
    self:StandReportEvent("TOOL_MODEL_BOTTOM", "ToolModelSelect", "click")
  else
    CurWorld:gotoToolMode(TOOL_MODE_AREA)
    self.curToolMode = TOOL_MODE_AREA
    local state = self:GetCurToolState()
    self.view:UpdatePreviewFrame(self.curToolMode, 0, 0, 0)
    self.view:Refresh(self.curToolMode, state, nil, self:IsUseMode())
    local staTime = getkv("last_into_developerTool_timeStatistics") or 0
    local nowTime = os.date("%d", AccountManager:getSvrTime())
    if nowTime ~= staTime then
      setkv("last_into_developerTool_timeStatistics", nowTime)
    end
    self:StandReportEvent("TOOL_MODEL_BOTTOM", "ToolModelNoSelect", "click")
    self:StandReportEvent("TOOL_MODEL_BOTTOM", "ToolModelSelect", "view")
  end
end

function ToolModeFrameCtrl:RevertBtnClick()
  if CurWorld and CurWorld:isGameMakerToolMode() == true then
    local curToolMode = self.curToolMode
    if curToolMode == TOOL_MODE_AREA then
      if TriggerObjLibMgr:AreaRevert() then
      end
    elseif curToolMode == TOOL_MODE_ACTOR then
      if LivingToolMgr:cancelSelect() then
      end
    elseif curToolMode == 4 then
      local revokeResult = TriggerObjLibMgr:RevokeDisplayBoard()
    end
    local state = self:GetCurToolState()
    self.view:Refresh(curToolMode, state, LivingToolMgr:getSelectType(), self:IsUseMode())
  end
end

function ToolModeFrameCtrl:ToolBtnClick(index)
  print("ToolModeFrameCtrl:ToolBtnClick: id = ", index)
  if not self:CanSwitchToolMode() then
    print("can not switch toolmode:")
    return
  end
  if self.curToolMode == TOOL_MODE_ACTOR then
    LivingToolMgr:cancelSelect()
  end
  if CurWorld then
    if index == 1 then
      CurWorld:gotoToolMode(TOOL_MODE_AREA)
    elseif index == 2 then
      CurWorld:gotoToolMode(TOOL_MODE_POINT)
    elseif index == 3 then
      CurWorld:gotoToolMode(TOOL_MODE_ACTOR)
    elseif index == 4 then
      CurWorld:gotoToolMode(TOOL_MODE_DISPLAYBOARD)
    end
  end
  self.curToolMode = index
  local displayBoardMainAutoGen = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  if index ~= TOOL_MODE_DISPLAYBOARD and displayBoardMainAutoGen then
    GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
  end
  local state = self:GetCurToolState()
  self.view:Refresh(index, state, LivingToolMgr:getSelectType(), self:IsUseMode())
  if index == TOOL_MODE_ACTOR then
    self.view:UpdateLivesToolType(LivingToolMgr:getSelectType())
  end
end

function ToolModeFrameCtrl:OnToolBtnClick(id)
  local index = id or this:GetClientID()
  self.view:UpdatePreviewFrame(index, 0, 0, 0)
  self:ToolBtnClick(index)
  local toolObjLibCls = GetInst("UIManager"):GetCtrl("ToolObjLib")
  if toolObjLibCls ~= nil and toolObjLibCls.TopTabBtnClick ~= nil then
    toolObjLibCls:TopTabBtnClick(index)
  end
  if index == 1 then
    self:StandReportEvent("TOOL_MODEL_BOTTOM", "AreaButton", "click")
  elseif index == 2 then
    self:StandReportEvent("TOOL_MODEL_BOTTOM", "LocationButton", "click")
  elseif index == 3 then
    self:StandReportEvent("TOOL_MODEL_BOTTOM", "ActorButton", "click")
  elseif index == 4 then
    self:StandReportEvent("TOOL_MODEL_BOTTOM", "DisplayBoardButton", "click")
  end
end

function ToolModeFrameCtrl:ObjLibClick()
  print("ToolModeFrameCtrl:ObjLibClick:")
  if self:IsUseMode() then
    local param = self.model:GetIncomingParam()
    local objLibParam = param.objLibParam
    if objLibParam then
      print("open from trigger:")
      if self.curToolMode == TOOL_MODE_ACTOR then
        LivingToolMgr:cancelSelect()
      end
      GetInst("UIManager"):Open("ToolObjLib", objLibParam)
      return
    end
  end
  
  local function callback(strOpType, tabIndex, iscreate)
    print("callback: strOpType = ", strOpType, ", tabIndex = ", tabIndex)
    if strOpType and string.find(strOpType, "CreateClick") then
      self:ToolBtnClick(tabIndex)
    end
    if tabIndex and tabIndex == 3 then
      if iscreate then
        self:ActorCreateClick()
      else
        self:ActorSelect()
      end
    end
  end
  
  if getglobal("ToolObjLib"):IsShown() then
    GetInst("UIManager"):Close("ToolObjLib", param)
  else
    local param = {}
    param.useType = 1
    param.callback = callback
    GetInst("UIManager"):Open("ToolObjLib", param)
  end
  self:StandReportEvent("TOOL_MODEL_BOTTOM", "ObjectButton", "click")
end

function ToolModeFrameCtrl:OnActorSelect()
  self:ActorSelect()
  self:StandReportEvent("OBJECT_BASE", "SelectActor", "click")
end

function ToolModeFrameCtrl:ActorSelect()
  self.view:UpdateLivesToolType(TOOL_SELECT_TYPE_WORLD)
  LivingToolMgr:setSelectType(TOOL_SELECT_TYPE_WORLD)
  print("ToolModeFrameCtrl:ActorSelect:")
  if not CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(true)
  end
end

function ToolModeFrameCtrl:OnActorCreateClick()
  self:ActorCreateClick()
  self:StandReportEvent("OBJECT_BASE", "NewActor", "click")
end

function ToolModeFrameCtrl:ActorCreateClick()
  LivingToolMgr:setSelectType(TOOL_SELECT_TYPE_MOD)
  
  local function callback(ID)
    print("callback: ID = ", ID)
    if ID then
      LivingToolMgr:setSelectObjIDFromMod(ID)
    end
    if not CurMainPlayer:isSightMode() then
      CurMainPlayer:setSightMode(true)
    end
    self.view:UpdateTip(self.curToolMode, self:GetCurToolState())
  end
  
  self.view:UpdateLivesToolType(TOOL_SELECT_TYPE_MOD)
  local param = {}
  local useLibrary = 4
  param.useLibrary = useLibrary
  param.callback = callback
  param.sstype = {modpacketid = "", modlib = false}
  GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
  LivingToolMgr:cancelSelect()
end

function ToolModeFrameCtrl:ShowBtnClick()
  local showbtnState = self:GetShowBtnState()
  if showbtnState == self.view.showbtnState.show_open then
    TriggerObjLibMgr:setShowEffectState(false)
    self.view:UpdateShowBtnState(self.view.showbtnState.show_close)
    ShowGameTipsWithoutFilter(GetS(14537), 3)
  else
    TriggerObjLibMgr:setShowEffectState(true)
    self.view:UpdateShowBtnState(self.view.showbtnState.show_open)
    ShowGameTipsWithoutFilter(GetS(14538), 3)
  end
  if showbtnState == self.view.showbtnState.show_open then
    LivingToolMgr:showAllPreviewLives(false)
  else
    LivingToolMgr:showAllPreviewLives(true)
  end
end

function ToolModeFrameCtrl:GetShowBtnState()
  local curToolMode = self.curToolMode
  local bShowEffect = TriggerObjLibMgr and TriggerObjLibMgr:getShowEffectState() or false
  local showbtnState = self.view.showbtnState.hide
  if curToolMode == TOOL_MODE_NONE then
    if bShowEffect then
      showbtnState = self.view.showbtnState.show_open
    else
      showbtnState = self.view.showbtnState.show_close
    end
  else
    showbtnState = self.view.showbtnState.hide
  end
  return showbtnState
end

function ToolModeFrameCtrl:StandReportEvent(cID, oID, event, eventTb)
  if not IsUIFrameShown("ToolModeFrame") then
    return
  end
  local sceneID = "1003"
  standReportEvent(sceneID, cID, oID, event, eventTb)
end
