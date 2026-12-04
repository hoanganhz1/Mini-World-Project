local NewComeBackTaskCtrl = Class("NewComeBackTaskCtrl", ClassList.UIBaseCtrl)

function NewComeBackTaskCtrl:Create(param)
  return ClassList.NewComeBackTaskCtrl.new(param)
end

function NewComeBackTaskCtrl:Reset()
  self.super:Reset()
  self.view:DetachView()
end

function NewComeBackTaskCtrl:Init(param)
  self.define.TaskListDef = {
    list_width = 378,
    list_height = 440,
    cell_rows = 1,
    cell_cols = 0,
    cell_width = 378,
    cell_height = 149,
    cell_tmpl = "TaskItemTemplate",
    view_name = "NewComeBackTaskItemBox"
  }
  self.define.actorView = {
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
      40,
      -320
    },
    actorScale = 1.3,
    actorId = 4855,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.define.defaultSeatInfo = {
    scale = 1,
    skin = {
      [1] = {
        cfg = GetInst("ShopDataManager"):GetSkinPartDefById(2)
      },
      [4] = {
        cfg = GetInst("ShopDataManager"):GetSkinPartDefById(3)
      },
      [6] = {
        cfg = GetInst("ShopDataManager"):GetSkinPartDefById(4)
      }
    },
    texture = nil,
    seatid = 0,
    status = "used",
    name = GetS(9255),
    ts = 0
  }
  self.define.ChipTypeEnum = {}
  self.define.ChipTypeEnum.all = 10
  self.define.ChipTypeEnum.func = 0
  self.define.ChipTypeEnum.chip = 1
  self.define.ChipTypeEnum.extract = 2
  self.curSelectedSkin = 1
end

local isRequested = true

function NewComeBackTaskCtrl:ResMissionInfo()
  isRequested = false
  self.model:InitMissionIndex()
  self.define.TaskListDef.cell_cols = self.model:GetTaskPanelCellCount()
  self.view:UpdateListView()
  self:updateTaskTime()
  local task = GetInst("UserTaskDataManager"):GetNewComeBackMissionByEvent(7)
  self.view:initSkinMission(task)
  self:SelectSkin(task.flag_number or 1)
  local NewComeBackMissionInfo = GetInst("UserTaskDataManager").NewComeBackMissions
  self.view:setLongOrShort(NewComeBackMissionInfo and NewComeBackMissionInfo.msg and NewComeBackMissionInfo.msg.type == 3)
end

function NewComeBackTaskCtrl:updateTaskTime()
  local NewComeBackMissionInfo = GetInst("UserTaskDataManager").NewComeBackMissions
  if NewComeBackMissionInfo and NewComeBackMissionInfo.msg and NewComeBackMissionInfo.msg.start_time and NewComeBackMissionInfo.msg.end_time then
    local remainTime = NewComeBackMissionInfo.msg.end_time - getServerTime()
    if 0 < remainTime then
      self.view:OnUpdateTaskTime(remainTime)
      if GetInst("UIManager"):GetCtrl("NewComeBackTask") then
        threadpool:delay(30, function()
          self:updateTaskTime()
        end)
      end
    else
      ShowGameTips("\230\180\187\229\138\168\229\183\178\231\187\143\231\187\147\230\157\159\229\147\166~")
      GetInst("UIManager"):Close("NewComeBackEntrance")
    end
  end
end

function NewComeBackTaskCtrl:Start()
end

function NewComeBackTaskCtrl:OnUpdate()
end

function NewComeBackTaskCtrl:Refresh()
  if isRequested then
    self:ResMissionInfo()
  else
    GetInst("UserTaskDataManager"):ReqNewComeBackStatus()
  end
end

function NewComeBackTaskCtrl:ToWear()
  threadpool:work(function()
    threadpool:wait(0.5)
    local isTryOnSkinPart = false
    local task = GetInst("UserTaskDataManager"):GetNewComeBackMissionByEvent(7)
    local taskInfo = task.target_bonus[1]
    local ids = {
      taskInfo[self.curSelectedSkin][1].id,
      taskInfo[self.curSelectedSkin][2].id
    }
    local itemsDef = {}
    for k, v in pairs(ids) do
      local itemDef = DefMgr:getItemDef(v)
      if itemDef then
        table.insert(itemsDef, itemDef)
      end
    end
    local seatId = GetInst("ShopDataManager"):FindEmptySeatId(1)
    if seatId then
      local seatInfo = {}
      seatInfo = deep_copy_table(GetInst("ShopDataManager"):GetSkinSeatInfo(seatId).def)
      seatInfo = seatInfo or self:GetDefaultSeatInfo(seatId)
      for k, v in pairs(itemsDef) do
        local part = -1
        if v.ShowId then
          local ModelDef = GetInst("ShopDataManager"):GetSkinPartDefById(tonumber(v.ShowId))
          if ModelDef then
            part = ModelDef.Part
          end
        end
        if part ~= -1 then
          self:SetTryOnSkinPart(seatInfo, true, part, v.ShowId)
        end
      end
      local code = GetInst("ShopDataManager"):SaveSkinSeatInfo(seatId, seatInfo)
      if code == ErrorCode.OK then
        isTryOnSkinPart = true
      end
    end
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    local inst = GetInst("SkinShopRecommendConfig")
    local tabData = inst:getTabData()
    ShopJumpTabView(shoptabDta.customSkinLib, nil, {
      tabType = tabData.ownedCustomSkinLib.index
    })
    GetInst("UIManager"):Close("NewComeBackEntrance")
  end)
  standReportEvent(14, "RETURN_ADVENTURE", "DressButton", "click", {
    standby1 = self.curSelectedSkin
  })
end

function NewComeBackTaskCtrl:SetTryOnSkinPart(seatInfo, isTryOn, partType, partId)
  if isTryOn and partType then
    seatInfo.skin[partType] = nil
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if partDef then
      for k, v in pairs(seatInfo.skin) do
        local shieldTypes = loadstring("return " .. v.cfg.ShieldID)()
        if shieldTypes and 0 < #shieldTypes then
          for c = 1, #shieldTypes do
            local aShieldType = shieldTypes[c]
            if aShieldType == partDef.Part then
              seatInfo.skin[k] = nil
            end
          end
        end
      end
      local shieldPartTypes = loadstring("return " .. partDef.ShieldID)()
      if shieldPartTypes and 0 < #shieldPartTypes then
        for i = 1, #shieldPartTypes do
          local aShieldPartType = shieldPartTypes[i]
          seatInfo.skin[aShieldPartType] = nil
        end
      end
      seatInfo.skin[partType] = {
        cfg = partDef,
        skin = deep_copy_table(partDef.serverData)
      }
    end
  elseif partType and partId then
    seatInfo.skin[partType] = nil
  else
    seatInfo.skin = {}
  end
end

function NewComeBackTaskCtrl:GetDefaultSeatInfo(seatId, texture, noSkin)
  local defaultSeatInfo = {}
  defaultSeatInfo.scale = self.define.defaultSeatInfo.scale
  defaultSeatInfo.skin = not noSkin and self.define.defaultSeatInfo.skin or {}
  defaultSeatInfo.texture = self.define.defaultSeatInfo.texture
  if self:PathIsEffective(texture) then
    defaultSeatInfo.texture = {}
    defaultSeatInfo.texture.Path = self:PathIsEffective(texture)
  end
  defaultSeatInfo.seatid = seatId or self.define.defaultSeatInfo.seatid
  defaultSeatInfo.status = self.define.defaultSeatInfo.status
  defaultSeatInfo.name = self.define.defaultSeatInfo.name
  defaultSeatInfo.ts = self.define.defaultSeatInfo.ts
  return defaultSeatInfo
end

function NewComeBackTaskCtrl:PathIsEffective(texturepath)
  if not texturepath then
    return nil
  end
  local path
  if texturepath and not string.find(texturepath, "entity/player/player12") then
    if string.find(texturepath, "/") then
      path = texturepath
    elseif string.sub(texturepath, string.len(texturepath) - 4, string.len(texturepath)) == ".png_" then
      path = "data/arcamera/" .. texturepath
    else
      path = "data/arcamera/" .. texturepath .. ".png_"
    end
    if not gFunc_isStdioFileExist(path) then
      path = nil
    end
  elseif string.find(texturepath, "entity/player/player12") then
    path = texturepath
  end
  return path
end

function NewComeBackTaskCtrl:ReceiveReward()
  local index = this:GetClientID()
  local missionsInfo = self.model:GetMissions()
  local missionIndex = self.model:GetMissionIndex()
  local missionIndexInfo = missionIndex[index]
  local task = missionIndexInfo.mission
  if not (missionsInfo and missionIndex) or not task then
    return
  end
  local taskInfo = missionIndexInfo.info
  
  local function getaward_callback(ret)
    if ret and ret.ret == 0 then
      if taskInfo.status == 2 then
        return
      end
      taskInfo.status = 2
      self.view:TaskList_ResetCellItemData(self.view.NewComeBackTaskItems[index].item, self.view.NewComeBackTaskItems[index].index, missionsInfo, missionIndex)
      local str_1 = GetTextByID(50175, "\232\142\183\229\190\151") .. "#G"
      ShowGameTips(str_1 .. DefMgr:getItemDef(taskInfo.id).Name .. "x" .. taskInfo.num, 3, nil, nil, false, true)
      ComeBackBtnRefresh()
    end
  end
  
  local usrTaskMgr = GetInst("UserTaskDataManager")
  usrTaskMgr:ReqNewComeBackGetAward({
    status = taskInfo.status,
    target = taskInfo.target,
    event = task.event,
    taskId = task.taskId
  }, getaward_callback)
  standReportEvent(14, "RETURN_ADVENTURE", "GetButton", "click", {
    standby1 = math.floor(index / 1000)
  })
end

function NewComeBackTaskCtrl:ForwardTask()
  local index = this:GetClientID()
  local missions = self.model:GetMissions()
  local missionIndex = self.model:GetMissionIndex()
  if not missions or not missionIndex then
    return
  end
  local missionInfo = missionIndex[index]
  local task = missionInfo.mission
  if task.event == 20 then
    global_jump_ui(12)
  elseif task.event == 3 then
    JumpToLocalMap()
  elseif task.event == 4 or task.event == 6 then
    JumpToMiniWorks()
  elseif task.event == 53 or task.event == 54 or task.event == 55 or task.event == 56 or task.event == 57 or task.event == 58 then
    JumpToMineOfLocalMap()
  else
    global_jump_ui(11)
  end
  GetInst("UIManager"):Close("NewComeBackEntrance")
  standReportEvent(14, "RETURN_ADVENTURE", "GoButton", "click", {
    standby1 = missionInfo.key
  })
end

function NewComeBackTaskCtrl:ShowItemDetail()
  local index = this:GetClientID()
  local missionIndex = self.model:GetMissionIndex()
  local missionInfo = missionIndex[index]
  local taskInfo = missionInfo.info
  self.view:ShowItemDetail(true, taskInfo)
end

function NewComeBackTaskCtrl:HideItemDetail()
  self.view:ShowItemDetail(false)
end

function NewComeBackTaskCtrl:ObtainTaskReward()
  local task = GetInst("UserTaskDataManager"):GetNewComeBackMissionByEvent(7)
  local taskInfo = task.target_bonus[1]
  
  local function getaward_callback(ret)
    if ret and ret.ret == 0 then
      if taskInfo.status == 2 then
        return
      end
      taskInfo.status = 2
      local str_1 = GetTextByID(50175, "\232\142\183\229\190\151") .. "#G"
      ShowGameTips(str_1 .. DefMgr:getItemDef(taskInfo[self.curSelectedSkin][1].id).Name, 3, nil, nil, false, true)
      ShowGameTips(str_1 .. DefMgr:getItemDef(taskInfo[self.curSelectedSkin][2].id).Name, 3, nil, nil, false, true)
      self.view:initSkinMission(task)
      ComeBackBtnRefresh()
    end
  end
  
  GetInst("UserTaskDataManager"):ReqNewComeBackGetAward({
    event = 7,
    target = taskInfo.target,
    flag_number = self.curSelectedSkin
  }, getaward_callback)
  standReportEvent(14, "RETURN_ADVENTURE", "GetsuitButton", "click", {
    standby1 = self.curSelectedSkin
  })
end

function NewComeBackTaskCtrl:RotateBtnMouseDown()
  self.rotateAngle = self.view:GetActorView():getRotateAngle()
end

function NewComeBackTaskCtrl:FirstSkinOnClick()
  self:SelectSkin(1)
  standReportEvent(14, "RETURN_ADVENTURE", "Suit1", "click")
end

function NewComeBackTaskCtrl:SecondSkinOnClick()
  self:SelectSkin(2)
  standReportEvent(14, "RETURN_ADVENTURE", "Suit2", "click")
end

function NewComeBackTaskCtrl:ThirdSkinOnClick()
  self:SelectSkin(3)
  standReportEvent(14, "RETURN_ADVENTURE", "Suit3", "click")
end

function NewComeBackTaskCtrl:SelectSkin(idx)
  local task = GetInst("UserTaskDataManager"):GetNewComeBackMissionByEvent(7)
  local taskInfo = task and task.target_bonus[1]
  local ids = {}
  if taskInfo and taskInfo[idx] then
    for index, value in ipairs(taskInfo[idx]) do
      table.insert(ids, value.id)
    end
  end
  if ids then
    self.curSelectedSkin = idx
    local modelIds = {}
    for k, v in ipairs(ids) do
      local itemDef = DefMgr:getItemDef(v)
      if itemDef and itemDef.ShowId then
        table.insert(modelIds, itemDef.ShowId)
      end
    end
    self.view:setSkinBtns(self.curSelectedSkin)
    self.view:setSkinName(ids)
    self.view:InitActor()
    self.view:SetModelSkin({isAll = true, isUse = false})
    self.view:SetModelSkin({id = modelIds, isUse = true})
  end
end

function NewComeBackTaskCtrl:RotateBtnMouseMove()
  local actorView = self.view:GetActorView()
  local actorViewDef = self.define.actorView
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  if arg1 > posX - actorViewDef.actorComparePos1 and arg1 < posX + actorViewDef.actorComparePos1 and arg2 > posY - actorViewDef.actorComparePos2 and arg2 < posY + actorViewDef.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > actorViewDef.actorCompareAngle then
      angle = angle - actorViewDef.actorCompareAngle
    end
    if angle < -actorViewDef.actorCompareAngle then
      angle = angle + actorViewDef.actorCompareAngle
    end
    angle = angle + self.rotateAngle
    actorView:setRotateAngle(angle)
  end
end

function NewComeBackTaskCtrl:tableCellAtIndex(tableView, index)
  local listDef = self.define.TaskListDef
  local view_name = listDef.view_name
  local cell_tmpl = listDef.cell_tmpl
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  local missionsInfo = self.model:GetMissions()
  local missionIndex = self.model:GetMissionIndex()
  self.view:TaskList_ResetCellItemData(cell, index + 1, missionsInfo, missionIndex)
  return cell
end

function NewComeBackTaskCtrl:numberOfCellsInTableView(tableView)
  return self.model:GetTaskPanelCellCount()
end

function NewComeBackTaskCtrl:tableCellSizeForIndex(tableView, idx)
  local listDef = self.define.TaskListDef
  local colidx = math.mod(idx, listDef.cell_rows)
  return 0, 10, listDef.cell_width, listDef.cell_height
end

function NewComeBackTaskCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewComeBackTaskCtrl:GetIsRequested()
  return isRequested
end

function NewComeBackTaskCtrl:SetIsRequested(value)
  isRequested = value
end
