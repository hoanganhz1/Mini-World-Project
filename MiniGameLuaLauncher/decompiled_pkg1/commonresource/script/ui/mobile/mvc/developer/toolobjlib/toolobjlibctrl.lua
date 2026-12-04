local ToolObjLibCtrl = Class("ToolObjLibCtrl", ClassList.UIBaseCtrl)

function ToolObjLibCtrl:Create(param)
  print("ToolObjLibCtrl:Create:")
  return ClassList.ToolObjLibCtrl.new(param)
end

function ToolObjLibCtrl:Init(param)
  print("ToolObjLibCtrl:Init:")
  self.data = {}
  self.data.curLibData = nil
  self.data.curTabIndex = 1
  self.data.curItemIndex = 0
  self.data.chooseAreaID = 230001
  self.data.choosePosID = 240003
  self.data.chooseActorID = 300003
  self.data.chooseDisplayBoard = 590001
  self.data.curUseType = 1
  self.nameInput = {
    frame = getglobal("ToolObjLibNameInput"),
    edit = getglobal("ToolObjLibNameInputContentEdit"),
    seq = 0,
    callback = nil
  }
  self.define.emptyString = {
    14532,
    14533,
    14534,
    14543
  }
end

function ToolObjLibCtrl:Start()
end

function ToolObjLibCtrl:Reset()
  print("ToolObjLibCtrl:Reset:")
  local displayBoardMainAutoGen
  if GetInst("MiniUIManager") then
    displayBoardMainAutoGen = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  end
  if TriggerObjLibMgr and TriggerObjLibMgr.getDisplayBoardMgr and not displayBoardMainAutoGen then
    local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
    if boardmgr and boardmgr.ShowDisplayBoardSelectView then
      boardmgr:ShowDisplayBoardSelectView()
    end
  end
  self.view:UpdateItemNum()
end

function ToolObjLibCtrl:Refresh()
  print("ToolObjLibCtrl:Refresh")
  self.view:DisplayBoardVisible()
  local param = self.model:GetIncomingParam() or {useType = 1}
  local useType = param.useType
  print("param = ", param)
  self.data.curUseType = useType
  self.data.curLibData = nil
  self.data.curTabIndex = 1
  self.data.curItemIndex = 0
  self.model:Load()
  local LibData = self.model:GetLibData()
  self.data.curLibData = LibData
  local tapType
  if useType and 1 < useType then
    CurWorld:gotoToolMode(TOOL_MODE_USE)
    GetInst("UIManager"):Close("ToolModeFrame")
    if useType == self.data.chooseAreaID then
      self.data.curTabIndex = 1
    elseif useType == self.data.choosePosID then
      self.data.curTabIndex = 2
    elseif useType == self.data.chooseActorID then
      self.data.curTabIndex = 3
    elseif useType == self.data.chooseDisplayBoard then
      self.data.curTabIndex = 4
    end
  elseif CurWorld and CurWorld.getToolModeCurType then
    local selectTapType = CurWorld:getToolModeCurType()
    if selectTapType == TOOL_MODE_DISPLAYBOARD then
      tapType = 4
    elseif selectTapType == TOOL_MODE_USE or selectTapType == TOOL_MODE_NONE then
      tapType = nil
    else
      tapType = selectTapType
    end
    if tapType ~= nil then
      self.data.curTabIndex = tapType
    end
  end
  if param.tapType ~= nil and type(param.tapType) == "number" then
    tapType = param.tapType
    self.data.curTabIndex = tapType
  end
  self.view:Refresh(LibData, self.data.curUseType, tapType)
  if getglobal("ToolObjLibBodyHandle"):IsShown() then
    getglobal("ToolObjLibBodyHandle"):Hide()
  end
  if getglobal("PlayShortcut"):IsShown() then
    getglobal("PlayShortcut"):Hide()
  end
  if getglobal("PlayMainFrameBackpack"):IsShown() then
    getglobal("PlayMainFrameBackpack"):Hide()
  end
  if tapType ~= nil and type(tapType) == "number" then
    self.view:ScrollListEnd(tapType)
  end
  self:StandReportEvent("OBJECT_BASE", "-", "view")
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):SetShowObj()
  end
end

function ToolObjLibCtrl:CloseBtnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  local param = self.model:GetIncomingParam()
  if param then
    local useType = param.useType
    if useType and 1 < useType or param.NewToolModeOperate == true then
      CurWorld:gotoToolMode(TOOL_MODE_NONE)
      local callback = param.callback
      if callback then
        callback(0)
      end
    end
    if GetInst("MiniClubInterface"):IsMiniClub() and param.musicClubCb then
      param.musicClubCb()
    end
  end
  self:StandReportEvent("OBJECT_BASE", "Close", "click")
end

function ToolObjLibCtrl:TopTabBtnClick(topTabIndex)
  local index
  if topTabIndex ~= nil and 0 < topTabIndex and topTabIndex < 5 then
    index = topTabIndex
  else
    index = this:GetClientID()
  end
  self.data.curTabIndex = index
  self.data.curItemIndex = 0
  self.view:UpdateTabBtn(index)
  if topTabIndex == nil and UGCModeMgr and UGCModeMgr:IsUGCMode() then
    if GetInst("UGCCommon") then
      GetInst("UGCCommon"):SelectObjectModeMainButton(index)
    end
  else
    local toolModeFrame = GetInst("UIManager"):GetCtrl("ToolModeFrame")
    if topTabIndex == nil and toolModeFrame ~= nil and toolModeFrame.OnToolBtnClick ~= nil then
      toolModeFrame:OnToolBtnClick(index)
    end
  end
  local param = self.model:GetIncomingParam()
  if param and param.NewToolModeOperate == true and param.tabChange then
    local callback = param.tabChange
    if callback then
      callback(index)
    end
  end
  if 1 == index then
    self:StandReportEvent("OBJECT_BASE", "Area", "click")
  elseif 2 == index then
    self:StandReportEvent("OBJECT_BASE", "Location", "click")
  elseif 3 == index then
    self:StandReportEvent("OBJECT_BASE", "Actor", "click")
  elseif 4 == index then
    self:StandReportEvent("OBJECT_BASE", "DisplayBoard", "click")
  end
end

function ToolObjLibCtrl:ItemClick()
  print("ToolObjLibCtrl:ItemClick:")
  local index = this:GetClientID() + 1
  print("index = ", index)
  self.data.curItemIndex = index
  if self.data.curTabIndex == 1 then
    self:ItemClick_Area(index)
  elseif self.data.curTabIndex == 2 then
    self:ItemClick_Position(index)
  elseif self.data.curTabIndex == 3 then
    self:ItemClick_Actor(index)
  elseif self.data.curTabIndex == 4 then
    self:ItemClick_DisplayBoard(index)
  end
  self.view:UpdateChecked(self.data.curTabIndex, index)
end

function ToolObjLibCtrl:ItemClick_Area(index)
  print("ToolObjLibCtrl:ItemClick_Area:")
  local ItemLibData = self.model:GetLibDataByType(1)
  if ItemLibData and ItemLibData.defList then
    print("111:")
    for i = 1, #ItemLibData.defList do
      print("i = ", i)
      local def = ItemLibData.defList[i]
      if i == index then
        print("checked:")
        if def then
          TriggerObjLibMgr:SetAreaColorId(def.uuid, 18)
          local param = self.model:GetIncomingParam()
          if param and param.NewToolModeOperate then
            local pos = {
              x = def.myPos.x,
              y = def.myPos.y,
              z = def.myPos.z
            }
            local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
            x = x * 0.01
            y = y * 0.01
            z = z * 0.01
            local tx = pos.x
            local ty = pos.y + 4
            local tz = pos.z - z > 0 and pos.z - 4 or pos.z + 4
            local yaw = pos.z - z > 0 and 0 or 180
            CurMainPlayer:setPosition(tx * 100, ty * 100, tz * 100)
            CurMainPlayer:setCameraRotate(yaw, 45, 1)
          else
            CurMainPlayer:gotoBlockPos(def.myPos)
          end
        end
      else
        print("not checked:")
        if def then
          TriggerObjLibMgr:SetAreaColorId(def.uuid, 17)
        end
      end
    end
  end
end

function ToolObjLibCtrl:ItemClick_Position(index)
  print("ToolObjLibCtrl:ItemClick_Position:")
  local ItemLibData = self.model:GetLibDataByType(2)
  if ItemLibData and ItemLibData.defList then
    print("111:")
    for i = 1, #ItemLibData.defList do
      print("i = ", i)
      local def = ItemLibData.defList[i]
      if i == index then
        print("checked:")
        if def then
          local param = self.model:GetIncomingParam()
          if param and param.NewToolModeOperate then
            local pos = {
              x = def.myPos.x,
              y = def.myPos.y,
              z = def.myPos.z
            }
            local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
            x = x * 0.01
            y = y * 0.01
            z = z * 0.01
            local tx = pos.x
            local ty = pos.y + 4
            local tz = pos.z - z > 0 and pos.z - 4 or pos.z + 4
            local yaw = pos.z - z > 0 and 0 or 180
            CurMainPlayer:setPosition(tx * 100, ty * 100, tz * 100)
            CurMainPlayer:setCameraRotate(yaw, 45, 1)
          else
            CurMainPlayer:gotoBlockPos(def.myPos)
          end
        end
      end
    end
  end
end

function ToolObjLibCtrl:ItemClick_Actor(index)
  print("ToolObjLibCtrl:ItemClick_Actor:")
  local ItemLibData = self.model:GetLibDataByType(3)
  if ItemLibData and ItemLibData.defList then
    print("111:")
    for i = 1, #ItemLibData.defList do
      print("i = ", i)
      local def = ItemLibData.defList[i]
      if i == index then
        print("checked:")
        if def then
          local param = self.model:GetIncomingParam()
          if param and param.NewToolModeOperate then
            local pos = {
              x = def.position.x * 0.01,
              y = def.position.y * 0.01,
              z = def.position.z * 0.01
            }
            local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
            x = x * 0.01
            y = y * 0.01
            z = z * 0.01
            local tx = pos.x
            local ty = pos.y + 4
            local tz = pos.z - z > 0 and pos.z - 4 or pos.z + 4
            local yaw = pos.z - z > 0 and 0 or 180
            CurMainPlayer:setPosition(tx * 100, ty * 100, tz * 100)
            CurMainPlayer:setCameraRotate(yaw, 45, 1)
          else
            LivingToolMgr:gotoLivingPos(def.uuid)
          end
        end
      end
    end
  end
end

function ToolObjLibCtrl:ItemClick_DisplayBoard(index)
  print("ToolObjLibCtrl:ItemClick_DisplayBoard:")
  local displayBoardCount = TriggerObjLibMgr:GetDisplayBoardCount()
  if displayBoardCount <= 0 or index > displayBoardCount then
    return
  end
  for i = 1, displayBoardCount do
    local itemDisplayBoard = TriggerObjLibMgr:GetDisplayBoardByIndex(i - 1)
    if i == index and itemDisplayBoard then
      self:ShowDisplayBoardProperty(itemDisplayBoard.mapid, itemDisplayBoard.uuid, index)
      self:UpdateDisplayBoardSizeIndicator(itemDisplayBoard.width, itemDisplayBoard.height)
    end
  end
  self.view:CloseSetMenu()
end

function ToolObjLibCtrl:UpdateDisplayBoardSizeIndicator(width, height)
  if width == nil or height == nil then
    return
  end
  local toolModeFrame = GetInst("UIManager"):GetCtrl("ToolModeFrame")
  if not toolModeFrame or not toolModeFrame.view then
    return
  end
  toolModeFrame.view:UpdatePreviewFrame(4, width, height)
end

function ToolObjLibCtrl:ShowDisplayBoardProperty(mapid, uuid, changeIndex)
  Log("ShowDisplayBoardProperty click")
  local displayBoardMainAutoGen = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  local oldClickItemUUid
  if displayBoardMainAutoGen and displayBoardMainAutoGen.ctrl and displayBoardMainAutoGen.ctrl.model then
    local oldClickItemParam = displayBoardMainAutoGen.ctrl.model:GetIncomingParam()
    if type(oldClickItemParam) == "table" and 2 < #oldClickItemParam then
      oldClickItemUUid = oldClickItemParam[2]
    end
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/UIEditor"
  })
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    GetInst("MiniUIManager"):OpenUI("DisplayBoardMain", "miniui/miniworld/ugc_displayboard", "DisplayBoardMainAutoGen", {
      [1] = mapid,
      [2] = uuid,
      [3] = changeIndex,
      disableOperateUI = true
    })
  else
    GetInst("MiniUIManager"):OpenUI("DisplayBoardMain", "miniui/miniworld/ugc_displayboard", "DisplayBoardMainAutoGen", {
      mapid,
      uuid,
      changeIndex,
      disableOperateUI = true
    })
  end
  displayBoardMainAutoGen = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  if not displayBoardMainAutoGen or not displayBoardMainAutoGen.ctrl then
    return
  end
  if CurMainPlayer and CurWorld and CurWorld:isGameMakerMode() and not CurMainPlayer:getFlying() then
    if CurMainPlayer.isNewMoveSyncSwitchOn and CurMainPlayer:isNewMoveSyncSwitchOn() then
      CurMainPlayer:changeMoveFlag(0, true)
    else
      CurMainPlayer:setFlying(true)
    end
  end
  if displayBoardMainAutoGen.ctrl.RefreshDisplayBoard and uuid ~= oldClickItemUUid then
    displayBoardMainAutoGen.ctrl:RefreshDisplayBoard()
    TriggerObjLibMgr:ResetPlayerPositionByUUid(uuid)
    displayBoardMainAutoGen.ctrl:SetSelectViewVisible(true)
  end
  if displayBoardMainAutoGen.ctrl.view.ChangePropertyPanelSide then
    displayBoardMainAutoGen.ctrl.view:ChangePropertyPanelSide(1)
  end
end

function ToolObjLibCtrl:CloseHandleFrame()
  self.view:CloseSetMenu()
end

function ToolObjLibCtrl:ItemSetBtnClick()
  if getglobal("ToolObjLibBodyHandle"):IsShown() then
    self.view:CloseSetMenu()
  else
    local index = this:GetParentFrame():GetClientID() + 1
    local curTabIndex = self.data.curTabIndex
    self.data.curItemIndex = index
    self.view:OpenSetMenu(curTabIndex, index)
  end
  self:StandReportEvent("OBJECT_BASE_MENU", "MenuButton", "click", {
    standby1 = self.data.curTabIndex
  })
end

function ToolObjLibCtrl:MenuItemClick(id)
  print("ToolObjLibCtrl:DeleteItenClick:")
  local curTabIndex = self.data.curTabIndex
  local curItemIndex = self.data.curItemIndex
  local bRet = false
  print("curItemIndex = ", curItemIndex)
  if id == 1 then
    if curTabIndex == 4 then
      self.view:UpdateChecked(curTabIndex, curItemIndex)
      self:ItemClick_DisplayBoard(curItemIndex)
      self:StandReportEvent("OBJECT_BASE_MENU", "DisplayBoardEdit", "click")
    else
      local type, newName = self:InputNewName()
      if type == 1 then
        self.model:ModifyNameByIndex(curTabIndex, curItemIndex, newName)
        bRet = true
      end
      self:StandReportEvent("OBJECT_BASE_MENU", "Rename", "click", {standby1 = curTabIndex})
    end
  elseif id == 2 then
    self:StandReportEvent("OBJECT_BASE_MENU", "Delete", "click", {standby1 = curTabIndex})
    local wantToDeleteData = self.model:GetItemDefByIndex(curTabIndex, curItemIndex)
    if curTabIndex == 4 then
      wantToDeleteData = TriggerObjLibMgr:GetDisplayBoardByIndex(curItemIndex - 1)
    end
    local itemName = ""
    if wantToDeleteData and wantToDeleteData.name then
      itemName = wantToDeleteData.name
    end
    local result = MessageBoxEx(1, GetS(14528, itemName))
    if result and result == "ok" then
      self.model:DeleteItemByIndex(curTabIndex, curItemIndex)
      GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
      bRet = true
      self:StandReportEvent("OBJECT_BASE", "DeleteComplete", "click", {standby1 = curTabIndex})
    end
  elseif id == 3 then
    local nToolModeType = self.data.curTabIndex
    if nToolModeType == 1 then
      CurWorld:gotoToolMode(TOOL_MODE_AREA)
    elseif nToolModeType == 2 then
      CurWorld:gotoToolMode(TOOL_MODE_POINT)
    elseif nToolModeType == 3 then
      CurWorld:gotoToolMode(TOOL_MODE_ACTOR)
    elseif nToolModeType == 4 then
      CurWorld:gotoToolMode(TOOL_MODE_DISPLAYBOARD)
    end
    self.model:ReplaceItemByIndex(curTabIndex, curItemIndex)
    if curTabIndex == 1 then
      self:ItemClick_Area(curItemIndex)
      self:StandReportEvent("OBJECT_BASE_MENU", "Reset", "click", {standby1 = curTabIndex})
    elseif curTabIndex == 4 then
      self:StandReportEvent("OBJECT_BASE_MENU", "Reset", "click", {standby1 = curTabIndex})
    end
    bRet = true
    GetInst("UIManager"):Close(self.define.uiName)
    return
  elseif id == 4 then
    if curTabIndex ~= 4 then
      return
    end
    local displayBoardData = TriggerObjLibMgr:GetDisplayBoardByIndex(curItemIndex - 1)
    local videoBoardNum = TriggerObjLibMgr:GetVideoBoardNum()
    if (displayBoardData.type == 6 or displayBoardData.type == 7) and videoBoardNum >= DisplayBoard_GetVideoBoardMaxNum() then
      ShowGameTipsWithoutFilter(GetS(14549, videoBoardNum), 3)
      getglobal("ToolObjLibBodyHandle"):Hide()
      return
    end
    if displayBoardData and TriggerObjLibMgr and TriggerObjLibMgr.CopyDisplayBoardById then
      local copyUuid = displayBoardData.uuid
      TriggerObjLibMgr:CopyDisplayBoardById(copyUuid)
      self.model:LoadDisplayBoard()
    end
    bRet = true
  end
  if bRet then
    getglobal("ToolObjLibBodyHandle"):Hide()
    local LibData = self.model:GetLibData()
    self.data.curLibData = LibData
    self.view:Refresh(LibData, self.data.curUseType, curTabIndex)
    if id == 2 then
      self.view:DeleteCheckItem()
    else
      self.view:RefreshCheckItem()
    end
  end
end

function ToolObjLibCtrl:InputNewName()
  print("ToolObjLibCtrl:InputNewName:")
  local seq = gen_gid()
  self.nameInput.seq = seq
  self.nameInput.callback = callback
  self.nameInput.frame:Show()
  self.nameInput.edit:Clear()
  UIFrameMgr:setCurEditBox(self.nameInput.edit)
  print("wait...")
  local _timeout = 1000
  local code, ret = threadpool:wait(seq, _timeout)
  self.nameInput.frame:Hide()
  print("over:")
  print(ret)
  local type = ret.type
  local newName = ret.newName
  return type, newName
end

function ToolObjLibCtrl:NameInput_OkBtnClick()
  print("NameInput_OkBtnClick:")
  local _newName = self.nameInput.edit:GetText()
  local seq = self.nameInput.seq
  if seq and _newName and _newName ~= "" then
    _newName = ReplaceFilterString(_newName)
    local ret = {newName = _newName, type = 1}
    threadpool:notify(seq, ErrorCode.OK, ret)
  end
end

function ToolObjLibCtrl:NameInput_CancelBtnClick()
  local seq = self.nameInput.seq
  if seq then
    local ret = {type = 2}
    threadpool:notify(seq, ErrorCode.OK, ret)
  end
  self.nameInput.frame:Hide()
end

function ToolObjLibCtrl:ItemOkBtnClick()
  print("ToolObjLibCtrl:ItemOkBtnClick:")
  local index = this:GetParentFrame():GetClientID() + 1
  local curTabIndex = self.data.curTabIndex
  print("index = ", index)
  CurWorld:gotoToolMode(TOOL_MODE_NONE)
  local def = self.model:GetItemDefByIndex(curTabIndex, index)
  if curTabIndex == 4 then
    def = TriggerObjLibMgr:GetDisplayBoardByIndex(index - 1)
  end
  if def then
    local uuid = def.uuid
    local param = self.model:GetIncomingParam()
    if param and param.callback then
      print("call back:")
      local callback = param.callback
      callback(uuid)
    end
    if GetInst("MiniClubInterface"):IsMiniClub() and param and param.musicClubCb then
      param.musicClubCb(def)
    end
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function ToolObjLibCtrl:SelectBtnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  local objLibParam = self.model:GetIncomingParam() or {useType = 1}
  local useType = objLibParam.useType
  if 1 < useType then
    local nToolModeType = self.data.curTabIndex
    if UGCModeMgr and UGCModeMgr:IsEditing() then
      GetInst("UGCCommon"):OpenObjectSelector(nToolModeType, 2, objLibParam)
      return
    end
    if nToolModeType == 1 then
      CurWorld:gotoToolMode(TOOL_MODE_AREA)
    elseif nToolModeType == 2 then
      CurWorld:gotoToolMode(TOOL_MODE_POINT)
    elseif nToolModeType == 3 then
      CurWorld:gotoToolMode(TOOL_MODE_ACTOR)
    elseif nToolModeType == 4 then
      CurWorld:gotoToolMode(TOOL_MODE_DISPLAYBOARD)
    end
    local param = {}
    param.disableOperateUI = true
    param.objLibParam = objLibParam
    param.strOpenType = "trigger"
    print("ToolObjLibCtrl:CreateBtnClick:")
    GetInst("UIManager"):Open("ToolModeFrame", param)
    if self.data.curTabIndex == 3 then
      press_btn("ToolModeFrameActorSelect")
    end
  else
    if objLibParam and objLibParam.callback then
      objLibParam.callback("CreateClick", self.data.curTabIndex)
    end
    self:StandReportEvent("OBJECT_BASE", "Select", "click", {
      standby1 = self.data.curTabIndex
    })
  end
end

function ToolObjLibCtrl:CreateBtnClick()
  print("ToolObjLibCtrl:CreateBtnClick:")
  GetInst("UIManager"):Close(self.define.uiName)
  local objLibParam = self.model:GetIncomingParam() or {useType = 1}
  local useType = objLibParam.useType
  local nToolModeType = self.data.curTabIndex
  print("objLibParam:")
  print(objLibParam)
  if 1 < useType then
    if UGCModeMgr and UGCModeMgr:IsEditing() then
      GetInst("UGCCommon"):OpenObjectSelector(nToolModeType, 1, objLibParam)
      return
    end
    print("111:")
    if nToolModeType == 1 then
      CurWorld:gotoToolMode(TOOL_MODE_AREA)
    elseif nToolModeType == 2 then
      CurWorld:gotoToolMode(TOOL_MODE_POINT)
    elseif nToolModeType == 3 then
      CurWorld:gotoToolMode(TOOL_MODE_ACTOR)
    elseif nToolModeType == 4 then
      CurWorld:gotoToolMode(TOOL_MODE_DISPLAYBOARD)
    end
    local param = {}
    param.disableOperateUI = true
    param.objLibParam = objLibParam
    param.strOpenType = "trigger"
    print("ToolObjLibCtrl:CreateBtnClick:")
    GetInst("UIManager"):Open("ToolModeFrame", param)
    if self.data.curTabIndex == 3 then
      press_btn("ToolModeFrameActorCreate")
    end
  else
    if objLibParam and objLibParam.callback then
      objLibParam.callback("CreateClick", nToolModeType, true)
    end
    self:StandReportEvent("OBJECT_BASE", "New", "click", {standby1 = nToolModeType})
  end
end

function ToolObjLibCtrl:tableCellAtIndex(tableView, index)
  return self.view:tableCellAtIndex(tableView, index)
end

function ToolObjLibCtrl:numberOfCellsInTableView(tableView)
  return self.view:numberOfCellsInTableView(tableView)
end

function ToolObjLibCtrl:tableCellSizeForIndex(tableView, index)
  return self.view:tableCellSizeForIndex(tableView, index)
end

function ToolObjLibCtrl:scrollViewDidScroll(tableView)
  local menuFrame = getglobal("ToolObjLibBodyHandle")
  if menuFrame and menuFrame:IsShown() then
    menuFrame:Hide()
  end
end

function ToolObjLibCtrl:StandReportEvent(cID, oID, event, eventTb)
  local sceneID = "1003"
  local param = self.model:GetIncomingParam()
  if param and param.NewToolModeOperate then
    sceneID = "5003"
    cID = "MAIN_EDITING_" .. cID
    local owid = G_GetFromMapid()
    if eventTb then
      if not eventTb.cid and owid then
        eventTb.cid = tostring(owid)
      end
    else
      eventTb = {cid = 0}
      if owid then
        eventTb.cid = tostring(owid)
      end
    end
  end
  standReportEvent(sceneID, cID, oID, event, eventTb)
end
