local BasicActionsCtrl = Class("BasicActionsCtrl", ClassList.UIBaseCtrl)

function BasicActionsCtrl:Create(param)
  return ClassList.BasicActionsCtrl.new(param)
end

function BasicActionsCtrl:Init(param)
  self.param = param
  self.define = {}
  self.define.uiName = string.gsub(self.className, "Ctrl", "")
  self.define.listView = {
    width = 103,
    height = 102,
    row = 2,
    offsetX = 103
  }
  self.event = {}
  self.define.actorViewParam = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      25,
      -320
    },
    actorScale = 1,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 0.8,
    actorId = 6000,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorCompareAngle = 360,
    actorOffsetPosX = 70,
    actorOffsetPosY = 350
  }
  self.define.requestCode = -1
  self.define.isLoadOfficialActions = false
  self.define.sep = 1
  self.define.isSaveToRC = false
  self.editBox = getglobal("BasicActionsEditNameBox")
  self.define.actionName = getglobal("BasicActionsActorPanelName")
  self.define.refreshListViewActions = true
  self.uin = 0
  self.define.ActionType = {actions = 1, expression = 2}
  self.define.expressionIndexBase = 8
  self.define.expressionTabListData = {
    actionType = self.define.ActionType.expression,
    selectTabIndex = 1,
    types = {
      {
        index = 1,
        partType = 1,
        bHide = false,
        nameID = 15250,
        iconPath = "ui/animact/icon100140.png",
        saveDataField = "say_hello"
      },
      {
        index = 2,
        partType = 2,
        bHide = false,
        nameID = 15251,
        iconPath = "ui/animact/icon100162.png",
        saveDataField = "think_down"
      },
      {
        index = 3,
        partType = 3,
        bHide = false,
        nameID = 15252,
        iconPath = "ui/animact/icon100159.png",
        saveDataField = "weep"
      },
      {
        index = 4,
        partType = 4,
        bHide = false,
        nameID = 15253,
        iconPath = "ui/animact/icon100158.png",
        saveDataField = "get_angry"
      },
      {
        index = 5,
        partType = 5,
        bHide = false,
        nameID = 15254,
        iconPath = "ui/animact/icon100163.png",
        saveDataField = "stretch_oneself"
      },
      {
        index = 6,
        partType = 6,
        bHide = false,
        nameID = 15255,
        iconPath = "ui/animact/icon100155.png",
        saveDataField = "victory"
      },
      {
        index = 7,
        partType = 7,
        bHide = false,
        nameID = 15256,
        iconPath = "ui/animact/icon100131.png",
        saveDataField = "thanks"
      },
      {
        index = 8,
        partType = 8,
        bHide = false,
        nameID = 15257,
        iconPath = "ui/animact/icon100130.png",
        saveDataField = "leisure_action"
      },
      {
        index = 9,
        partType = 9,
        bHide = false,
        nameID = 15258,
        iconPath = "ui/animact/icon100157.png",
        saveDataField = "fall_ground"
      },
      {
        index = 10,
        partType = 10,
        bHide = false,
        nameID = 15259,
        iconPath = "ui/animact/icon100133.png",
        saveDataField = "pose"
      }
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68
  }
end

function BasicActionsCtrl:Start()
  self.param = self.model:GetIncomingParam()
  self.model:SetIncomingParam(self.param)
  self.view:intTopTabList(self.model:GetTopTabListData(self.define.ActionType.actions))
  self.view:intTopTabList(self.model:GetTopTabListData(self.define.ActionType.expression))
  self.model:SetTopTabSelectIndex(self.define.ActionType.actions, 1)
  self.model:SetTopTabSelectIndex(self.define.ActionType.expression, 1)
  self.view:SelectTopTab(self.model:GetTopTabListData(self.define.ActionType.actions))
  self.view:SelectTopTab(self.model:GetTopTabListData(self.define.ActionType.expression))
  self.view:intTabList(self.model:GetTabListData(self.define.ActionType.actions))
  self.view:intTabList(self.model:GetTabListData(self.define.ActionType.expression))
  self.view:SelectTab(self.model:GetTabListData(self.define.ActionType.actions))
  self.view:SelectTab(self.model:GetTabListData(self.define.ActionType.expression))
  self.view:RefreshListView()
  if self.param and self.param.info and self.param.info.seatid then
    self.define.sep = self.param.info.seatid
  end
  self.uin = AccountManager:getUin()
end

function BasicActionsCtrl:ActionUseBtnClicked()
end

function BasicActionsCtrl:SaveBtnClicked()
  if self.model:IsHasBandResource() then
    ShowGameTipsWithoutFilter(GetS(3941))
    return
  end
  local saveData = self.model:GetAllSaveData()
  local isSave = false
  if saveData.stand then
    isSave = true
  end
  if saveData.run then
    isSave = true
  end
  if saveData.liedown then
    isSave = true
  end
  if saveData.sit then
    isSave = true
  end
  if saveData.swim then
    isSave = true
  end
  if saveData.attack then
    isSave = true
  end
  if saveData.die then
    isSave = true
  end
  if saveData.behit then
    isSave = true
  end
  for k, v in pairs(self.define.expressionTabListData.types) do
    if v and v.saveDataField and saveData[v.saveDataField] then
      isSave = true
      break
    end
  end
  if isSave then
    ARMotionCapture:SaveSeatMotionData(self.define.sep, self.editBox:GetText(), false, self.define.isSaveToRC)
    WorldStringManager:insert(tostring(self.define.sep), self.editBox:GetText(), MOTION_APPLY)
  else
    ShowGameTipsWithoutFilter(GetS(20386))
  end
end

function BasicActionsCtrl:TopTabBtnClicked()
  local curActionType = self.model:GetCurActionType()
  if curActionType then
    local tabIndex = this:GetClientID()
    self.model:SetTopTabSelectIndex(curActionType, tabIndex)
    local topTab = self.model:GetTopTabListData(curActionType)
    self.view:SelectTopTab(topTab)
    if tabIndex == 1 then
      local typeTab = self.model:GetTabListData(curActionType)
      local typeTabIndex = self.model:GetSelectTabIndex(curActionType)
      local tipName = GetS(typeTab.types[typeTabIndex].nameID) .. GetS(9231)
      if get_game_lang() == gb_enumLang.LANGUAGE_PTB then
        tipName = GetS(typeTab.types[typeTabIndex].nameID) .. " " .. GetS(9231)
      end
      ShowGameTipsWithoutFilter(tipName)
    else
      ShowGameTipsWithoutFilter(GetS(topTab.types[tabIndex].nameID))
    end
  end
end

function BasicActionsCtrl:TabBtnClicked()
  local curActionType = self.model:GetCurActionType()
  if curActionType then
    local tabIndex = this:GetClientID()
    self.model:SetSelectTabIndex(curActionType, tabIndex)
    self.view:SelectTab(self.model:GetTabListData(curActionType))
    self.define.refreshListViewActions = false
    self.view:UpdateTab(self.model:GetAllSaveData(), tabIndex, curActionType)
    self.define.refreshListViewActions = true
    local selectIndex = self.model:GetTopTabSelectIndex(curActionType)
    local topTabData
    if selectIndex == 1 then
      topTabData = self.model:GetMotionTypeData(curActionType, tabIndex)
    elseif selectIndex == 2 then
      topTabData = self.model:GetOfficialActions()
    elseif selectIndex == 3 then
      topTabData = self.model:GetSkeleton()
    elseif selectIndex == 4 then
      topTabData = self.model:GetStarFactory()
    end
    self.view:RefreshListView(false)
  end
end

function BasicActionsCtrl:TipsClicked()
  self.view:ShowTipsFrame()
end

function BasicActionsCtrl:Refresh()
  self.param = self.model:GetIncomingParam()
  if self.param and self.param.info and self.param.info.seatid then
    self.define.sep = self.param.info.seatid
  end
  if self.param and self.param.info and self.param.info.Name then
    self.editBox:SetText(self.param.info.Name)
  else
    self.editBox:SetText(GetS(9255))
  end
  self.model:SetSelectTabIndex(self.define.ActionType.actions, 1)
  self.model:SetSelectTabIndex(self.define.ActionType.expression, 1)
  self.model:SetTopTabSelectIndex(self.define.ActionType.actions, 1)
  self.model:SetTopTabSelectIndex(self.define.ActionType.expression, 1)
  self:LoadData()
  self.model:SetIncomingParam(self.param)
  self.view:SelectTopTab(self.model:GetTopTabListData(self.define.ActionType.actions))
  self.view:SelectTopTab(self.model:GetTopTabListData(self.define.ActionType.expression))
  self.view:SelectTab(self.model:GetTabListData(self.define.ActionType.actions))
  self.view:SelectTab(self.model:GetTabListData(self.define.ActionType.expression))
  self.view:RefreshListView(true)
  self.view:InitActor(self.model:GetActorViewParam())
  getglobal("BasicActionsActorRadioSaveBtnTick"):Hide()
  self.define.isSaveToRC = false
end

function BasicActionsCtrl:LoadData()
  if self.uin ~= AccountManager:getUin() then
    self.define.isLoadOfficialActions = false
    self.model:ClearOfficial()
    self.uin = AccountManager:getUin()
  end
  if self.define.isLoadOfficialActions == false then
    self.define.isLoadOfficialActions = true
    local num = DefMgr:getRoleActionNum() - 1
    for i = 0, num do
      local actionInfo = DefMgr:getRoleActionDef(i)
      if actionInfo.Close == 1 then
        actionInfo.time = 0
        if 0 < actionInfo.SkinID then
          local skinTime = AccountManager:getAccountData():getSkinTime(actionInfo.SkinID)
          if skinTime < 0 then
            if actionInfo.Type == 0 then
              self.model:InsertOfficialActions(actionInfo)
            else
              self.model:InsetMotionType(actionInfo.Type, actionInfo)
            end
          end
        elseif actionInfo.Type == 0 then
          self.model:InsertOfficialActions(actionInfo)
        else
          self.model:InsetMotionType(actionInfo.Type, actionInfo)
        end
      end
    end
    self.model:SortOfficialActions()
  end
  self.model:SetTotalData(self.model:GetOfficialActions())
  self:SetSaveData()
  local curActionType = self.model:GetCurActionType()
  self.view:RefreshListView(true)
  self.view:UpdateTab(self.model:GetAllSaveData(), self.model:GetSelectTabIndex(curActionType), curActionType)
  threadpool:work(function()
    local acttionList = ARMotionCapture:GetAllMotionFileData()
    self.model:ClearData()
    if acttionList then
      for k, v in pairs(acttionList) do
        if v.LastUpTime == nil then
          v.LastUpTime = 0
        end
        local info = {
          ID = v.MotionID,
          MotionID = v.MotionID,
          Name = v.Name,
          SkinID = 9999,
          time = v.LastUpTime,
          Type = v.MotionType
        }
        self.model:InsertTotalData(info)
        if v and v.Name and v.From and v.From == 2 then
          self.model:InsertStarFactory(info)
        end
        if v and v.Name and v.From and v.From == 1 then
          self.model:InsertSkeleton(info)
        end
        if v.NeedDownload == true and v.NeedUpload == false then
          local downloadInfo = {
            motionID = v.MotionID,
            motionType = v.MotionType
          }
          ARMotionCapture:DownloadMotionFile(downloadInfo)
        end
      end
    end
    self:TotalDataSort()
    self.view:RefreshListView(true)
    self.view:UpdateTab(self.model:GetAllSaveData(), self.model:GetSelectTabIndex(self.define.ActionType.actions), self.define.ActionType.actions)
    self.view:UpdateTab(self.model:GetAllSaveData(), self.model:GetSelectTabIndex(self.define.ActionType.expression), self.define.ActionType.expression)
  end)
end

function BasicActionsCtrl:ListViewCellAtIndex(index)
  local curActionType = self.model:GetCurActionType()
  local selectIndex = self.model:GetTopTabSelectIndex(curActionType)
  if selectIndex == 1 then
    local typeIndex = self.model:GetSelectTabIndex(curActionType)
    local tpyeData = self.model:GetMotionTypeData(curActionType, typeIndex)
    return self.view:ListViewCellAtIndex(index, tpyeData[index])
  elseif selectIndex == 2 then
    local officialActions = self.model:GetOfficialActions()
    return self.view:ListViewCellAtIndex(index, officialActions[index])
  elseif selectIndex == 3 then
    local skeleton = self.model:GetSkeleton()
    return self.view:ListViewCellAtIndex(index, skeleton[index])
  elseif selectIndex == 4 then
    local starFactory = self.model:GetStarFactory()
    return self.view:ListViewCellAtIndex(index, starFactory[index])
  end
  return self.view:ListViewCellAtIndex(index)
end

function BasicActionsCtrl:NumberOfCellsInListView()
  local curActionType = self.model:GetCurActionType()
  local selectIndex = self.model:GetTopTabSelectIndex(curActionType)
  local num = 0
  if selectIndex == 1 then
    local typeIndex = self.model:GetSelectTabIndex(curActionType)
    local tpyeData = self.model:GetMotionTypeData(curActionType, typeIndex)
    num = #tpyeData
  elseif selectIndex == 2 then
    local officialActions = self.model:GetOfficialActions()
    num = #officialActions
  elseif selectIndex == 3 then
    local skeleton = self.model:GetSkeleton()
    num = #skeleton
  elseif selectIndex == 4 then
    local starFactory = self.model:GetStarFactory()
    num = #starFactory
  end
  local noActionsBg = getglobal("BasicActionsActionsViewNoActionsBg")
  if curActionType == self.define.ActionType.expression then
    noActionsBg = getglobal("BasicActionsExpressionViewNoActionsBg")
  end
  if num == 0 then
    noActionsBg:Show()
  else
    noActionsBg:Hide()
  end
  return num
end

function BasicActionsCtrl:ListViewCellSizeForIndex(index)
  local cellIndex = math.mod(index, self.define.listView.row)
  local width = self.view:GetListView():GetRealWidth2()
  local offsetX = math.modf(width / self.define.listView.row)
  local startOffsetX = math.modf((offsetX - self.define.listView.width) / 2)
  return startOffsetX + offsetX * cellIndex, 10, self.define.listView.width, self.define.listView.height
end

function BasicActionsCtrl:UpdateCell(index)
  index = index + 1
  local curActionType = self.model:GetCurActionType()
  local topselectIndex = self.model:GetTopTabSelectIndex(curActionType)
  local selectIndex = self.model:GetSelectTabIndex(curActionType)
  local info
  if topselectIndex == 1 then
    local tpyeData = self.model:GetMotionTypeData(curActionType, selectIndex)
    info = tpyeData[index]
  elseif topselectIndex == 2 then
    local officialActions = self.model:GetOfficialActions()
    info = officialActions[index]
  elseif topselectIndex == 3 then
    local skeleton = self.model:GetSkeleton()
    info = skeleton[index]
  elseif topselectIndex == 4 then
    local starFactory = self.model:GetStarFactory()
    info = starFactory[index]
  end
  local selectInfo = self.model:GetSaveData(selectIndex, curActionType)
  local cell = self.view:UpdateCell(index, info)
  if selectInfo then
    if selectInfo.ID == info.ID then
      self.view:CheckUIUpdate(cell, true)
    else
      self.view:CheckUIUpdate(cell, false)
    end
  else
    self.view:CheckUIUpdate(cell, false)
  end
  return cell
end

function BasicActionsCtrl:RotateBtnMouseDown()
  local actorView = self.view:GetActorView()
  self.model:SetActorRotateParamByKey("isDrag", false)
  self.model:SetActorRotateParamByKey("isRotate", false)
  self.model:SetActorRotateParamByKey("flag", false)
  self.model:SetActorRotateParamByKey("firstClick", true)
  self.model:SetActorRotateParamByKey("initModelViewAngle", actorView:getModelAngle())
  self.model:SetActorRotateParamByKey("posX", actorView:getActorPosX())
  self.model:SetActorRotateParamByKey("posY", actorView:getActorPosY())
end

function BasicActionsCtrl:RotateBtnMouseMove()
  local actorView = self.view:GetActorView()
  local actorRotateParam = self.model:GetActorRotateParam()
  if not actorRotateParam.initModelViewAngle then
    actorRotateParam.initModelViewAngle = actorView:getModelAngle()
  end
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  local height = actorView:GetRealHeight()
  local width = actorView:GetRealWidth()
  if actorRotateParam.firstClick and math.abs(arg4 - arg2) > math.abs(arg3 - arg1) then
    actorRotateParam.isVertical = true
    actorRotateParam.firstClick = false
  elseif actorRotateParam.firstClick and math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
    actorRotateParam.isVertical = false
    actorRotateParam.firstClick = false
  end
  if actorRotateParam.isVertical == false and arg1 > posX - height and arg1 < posX + height and arg2 > posY - width and arg2 < posY + width then
    local angleX = (arg1 - arg3) / 2
    angleX = angleX + actorRotateParam.initModelViewAngle.xAngle
    actorView:setModelAngle(true, angleX, actorRotateParam.initModelViewAngle.yAngle, 0)
    actorRotateParam.isRotate = true
  end
end

function BasicActionsCtrl:RotateBtnMouseDownUpdate()
  if arg1 < 1 then
    return
  end
  local actorRotateParam = self.model:GetActorRotateParam()
  if not actorRotateParam.isRotate then
    if actorRotateParam.isDrag then
      actorRotateParam.isRotate = false
      actorRotateParam.isDrag = true
    else
      actorRotateParam.isRotate = false
      actorRotateParam.isDrag = true
      actorRotateParam.x = arg3
      actorRotateParam.y = arg4
    end
  end
end

function BasicActionsCtrl:RotateBtnMouseUp()
  self.model:SetActorRotateParamByKey("isDrag", false)
  self.model:SetActorRotateParamByKey("isRotate", false)
  self.model:SetActorRotateParamByKey("isVertical", false)
  self.model:SetActorRotateParamByKey("firstClick", true)
end

function BasicActionsCtrl:Show()
  self.view:AttachAllActor()
end

function BasicActionsCtrl:Hide()
  self.view:DetachAllActor()
end

function BasicActionsCtrl:ListViewCellClicked()
  local cell = this
  local index = cell:GetClientID() + 1
  local info
  local curActionType = self.model:GetCurActionType()
  local topselectIndex = self.model:GetTopTabSelectIndex(curActionType)
  local selectIndex = self.model:GetSelectTabIndex(curActionType)
  local cellNum = 0
  if topselectIndex == 1 then
    local tpyeData = self.model:GetMotionTypeData(curActionType, selectIndex)
    cellNum = #tpyeData
    info = tpyeData[index]
  elseif topselectIndex == 2 then
    local officialActions = self.model:GetOfficialActions()
    cellNum = #officialActions
    info = officialActions[index]
  elseif topselectIndex == 3 then
    local skeleton = self.model:GetSkeleton()
    cellNum = #skeleton
    info = skeleton[index]
  elseif topselectIndex == 4 then
    local starFactory = self.model:GetStarFactory()
    cellNum = #starFactory
    info = starFactory[index]
  end
  local selectInfo = self.model:GetSaveData(selectIndex, curActionType)
  if selectInfo and info then
    if selectInfo.ID == info.ID then
      self.view:CheckUIUpdate(cell, false)
      info = nil
      self.view:playAnimBySeqId(100100)
    else
      self.view:CheckUIUpdate(cell, true)
      if info.Toaction then
        self.view:PlayAnim(info.Toaction, true)
      else
        local motionId = CustomMotionMgr:findCusMotionID(info.MotionID)
        if motionId then
          self.view:PlayAnim(motionId, true)
        end
      end
    end
  else
    self.view:CheckUIUpdate(cell, true)
  end
  local tabList = self.model:GetTabListData(curActionType)
  local nameID = tabList.types[selectIndex].nameID
  if info and info.StringID then
    local name = ""
    if info.SkinID then
      local skinDef = RoleSkinCsv:get(info.SkinID)
      if skinDef and skinDef.Name then
        name = "(" .. skinDef.Name .. ")"
      end
    end
    local default = ""
    if info.ID >= 200 and info.ID <= 207 then
      default = GetS(524)
    end
    self.define.actionName:SetText(default .. GetS(20379, GetS(info.StringID), name, GetS(nameID)))
  elseif info and info.Name then
    self.define.actionName:SetText(GetS(20379, info.Name, "", GetS(nameID)))
  end
  local motionType = selectIndex
  if curActionType == self.define.ActionType.expression then
    motionType = selectIndex + self.define.expressionIndexBase
  end
  if info then
    ARMotionCapture:AddMotionToSeatData(info.ID, motionType, self.define.sep)
  else
    ARMotionCapture:AddMotionToSeatData(nil, motionType, self.define.sep)
  end
  self.model:InsetSaveData(selectIndex, info, curActionType)
  self.view:UpdateTab(self.model:GetAllSaveData(), selectIndex, curActionType)
  local listView = self.view:GetListView()
  for i = 1, cellNum do
    local cell = listView:cellAtIndex(i - 1)
    if cell then
      if index == i and info then
        self.view:CheckUIUpdate(cell, true)
      else
        self.view:CheckUIUpdate(cell, false)
      end
    end
  end
end

function BasicActionsCtrl:CheckClicked()
  local isSameNum = 0
  if self.importData then
    for i = 1, 18 do
      local importInfo
      if self.importData[tostring(i)] then
        importInfo = self.importData[tostring(i)]
      end
      local saveInfo = self.model:GetSaveData(i)
      if saveInfo == nil and importInfo == nil then
        isSameNum = isSameNum + 1
      elseif saveInfo and importInfo and saveInfo.MotionID == importInfo.MotionID then
        isSameNum = isSameNum + 1
      end
    end
  end
  if isSameNum == 8 then
    ShowGameTipsWithoutFilter(GetS(20451))
    return
  end
  local tick = getglobal("BasicActionsActorRadioSaveBtnTick")
  if self.define.isSaveToRC == true then
    self.define.isSaveToRC = false
    tick:Hide()
  else
    self.define.isSaveToRC = true
    tick:Show()
  end
end

function BasicActionsCtrl:TotalDataSort()
  for i = 1, 18 do
    local motionData = self.model:GetMotionType(i)
    table.sort(motionData, function(t1, t2)
      return t1.ID > t2.ID
    end)
    for i = 1, #motionData do
      self.model:InsertTotalData(motionData[i], true)
    end
  end
  local officialActions = self.model:GetOfficialActions()
  for i = 1, #officialActions do
    self.model:InsertTotalData(officialActions[i], true)
  end
  self:SetSaveData()
end

function BasicActionsCtrl:SetSaveData()
  self.model:ClearSaveData()
  threadpool:work(function()
    local totalData = self.model:GetTotalData()
    if self.param and self.param.info and self.param.info.Motion then
      for i = 1, 18 do
        local SeatInfo = self.param.info.Motion[i]
        if SeatInfo then
          ARMotionCapture:AddMotionToSeatData(SeatInfo.ID, i, self.define.sep)
          for index = 1, #totalData do
            local info = totalData[index]
            if info and info.ID == SeatInfo.ID then
              self.model:InsetSaveData(i, info)
            end
          end
        end
      end
    end
  end)
end

function BasicActionsCtrl:RefreshCurSeatData(seatData)
  threadpool:work(function()
    local totalData = self.model:GetTotalData()
    if seatData and seatData.Motion then
      local tick = getglobal("BasicActionsActorRadioSaveBtnTick")
      self.define.isSaveToRC = false
      tick:Hide()
      self.importData = seatData.Motion
      self.model:ClearSaveData()
      for k, v in pairs(seatData.Motion) do
        for index = 1, #totalData do
          local info = totalData[index]
          if info and (info.ID == v.MotionID or info.ID == v.ID) then
            local num = tonumber(k)
            if num then
              self.model:InsetSaveData(num, info)
              local MotionID = v.MotionID
              if info.ID == v.ID then
                MotionID = v.ID
              end
              ARMotionCapture:AddMotionToSeatData(MotionID, num, self.define.sep)
            end
          end
        end
      end
    end
    local curActionType = self.model:GetCurActionType()
    self.view:RefreshListView(true)
    self.view:UpdateTab(self.model:GetAllSaveData(), self.model:GetSelectTabIndex(self.define.ActionType.actions), self.define.ActionType.actions)
    self.view:UpdateTab(self.model:GetAllSaveData(), self.model:GetSelectTabIndex(self.define.ActionType.expression), self.define.ActionType.expression)
  end)
end

function BasicActionsCtrl:ChageParentTab(type)
  if type == self.define.ActionType.actions or type == self.define.ActionType.expression then
    self.model:ChangeActionType(type)
    self.view:SelectParentTabView(type)
  end
end
