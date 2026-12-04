local NoviceTaskCtrl = Class("NoviceTaskCtrl", ClassList.UIBaseCtrl)

function NoviceTaskCtrl:Create(param)
  return ClassList.NoviceTaskCtrl.new(param)
end

function NoviceTaskCtrl:Init(param)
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
      25,
      -320
    },
    actorScale = 1.54,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1.6,
    actorId = 4854,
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
  self.define.dress = {
    partTypes = {
      partType = 1,
      partType = 2,
      partType = 3,
      partType = 4,
      partType = 5,
      partType = 6,
      partType = 7,
      partType = 8,
      partType = 9
    }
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
  self.define.maxNoviceTaskItemNum = 30
  self.define.ChipTypeEnum = {}
  self.define.ChipTypeEnum.all = 10
  self.define.ChipTypeEnum.func = 0
  self.define.ChipTypeEnum.chip = 1
  self.define.ChipTypeEnum.extract = 2
  self.data = {}
  self.data.LastShowLayerTime = nil
  self.data.NextDayRefreshScheduleSeq = 0
  self.data.gender = 0
  self.data.models = {}
  self.data.models_cur_selected = -1
  self.data.models_male_default = -1
  self.data.models_female_default = -1
end

function NoviceTaskCtrl:Start()
end

function NoviceTaskCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function NoviceTaskCtrl:Refresh()
  local param = self.model:GetIncomingParam() or {}
  self.data.incomingParam = param
  self.data.LastShowLayerTime = os.time()
  self.data.gender = t_exhibition.gender_select or ns_playercenter.gender
  self:NextDayRefreshSchedule()
  self.view:InitActor()
  self:initModelSkin()
  self.view:GetActorView():setRotateAngle(self.define.actorView.actorRotateAngle)
  self.view:RefreshNormalTasks(param.normaltasks, {
    activateTime = param.activateTime,
    durationTime = param.durationTime
  }, "open")
  self.view:RefreshExtraTasks(param.extratask)
  self:OnUpdate()
  if param.extratask and param.extratask[1] and param.extratask[1].event == 7 and param.extratask[1].cur_progress.status ~= 2 then
    self:RefreshModelSelect(param.extratask)
  end
  if param.extratask and param.extratask[1] and param.extratask[1].event == 7 then
    if param.extratask[1].cur_progress.status == 1 then
      standReportEvent("9906", "TASK_SCHEDULE", "GetButton", "view")
    elseif param.extratask[1].cur_progress.status == 2 then
      standReportEvent("9906", "TASK_SCHEDULE", "GoButton", "view")
    end
  end
end

function NoviceTaskCtrl:updateTaskInfo(param)
  if not self.view.root:IsShown() then
    return
  end
  local pre_param = self.data.incomingParam
  self.data.incomingParam = param
  self.view:RefreshNormalTasks(param.normaltasks, {
    activateTime = param.activateTime,
    durationTime = param.durationTime
  })
  self.view:RefreshExtraTasks(param.extratask)
  if param.extratask and param.extratask[1] and pre_param.extratask and pre_param.extratask[1] and param.extratask[1].event == 7 and pre_param.extratask[1].event == 7 and param.extratask[1].cur_progress.status ~= pre_param.extratask[1].cur_progress.status then
    if param.extratask[1].cur_progress.status == 1 then
      standReportEvent("9906", "TASK_SCHEDULE", "GetButton", "view")
    elseif param.extratask[1].cur_progress.status == 2 then
      standReportEvent("9906", "TASK_SCHEDULE", "GoButton", "view")
    end
  end
end

function NoviceTaskCtrl:RefreshModelSelect(extratask)
  self.data.models = {}
  self.data.models_cur_selected = -1
  self.data.models_male_default = -1
  self.data.models_female_default = -1
  local models_temp = {}
  for k, v in ipairs(extratask[1].selectBonus) do
    models_temp[k] = {}
    for kk, vv in ipairs(v) do
      local modelDef = self.model:GetModelIDByAstringID(vv.itemId)
      if modelDef and modelDef.ModelID then
        table.insert(models_temp[k], modelDef)
      else
        print(string.format("error \230\151\160\230\179\149\232\142\183\229\143\150itemID:%d\231\154\132\230\168\161\229\158\139id", vv.itemId))
        ShowGameTips(vv.itemID .. "\233\129\147\229\133\183\230\151\160\230\168\161\229\158\139id")
      end
    end
    if v.femaleDefault == 1 then
      self.data.models_female_default = k
    end
    if v.maleDefault == 1 then
      self.data.models_male_default = k
    end
  end
  self.data.models = models_temp
  if extratask[1].cur_progress.status ~= 2 then
    if self.data.gender == 1 then
      self.data.models_cur_selected = self.data.models_male_default
    elseif self.data.gender == 2 then
      self.data.models_cur_selected = self.data.models_female_default
    end
    if self.data.models_cur_selected < 1 or self.data.models_cur_selected > #self.data.models then
      self.data.models_cur_selected = 1
    end
  else
    self.data.models_cur_selected = extratask[1].cur_progress.bonusId
  end
  self:UpdateSuit()
end

function NoviceTaskCtrl:ToWear()
  standReportEvent("21", "NOVICE_CONTENT", "CollectEquipButton", "click", {
    standby1 = self.data.models_cur_selected
  })
  threadpool:work(function()
    local isTryOnSkinPart = false
    local itemsDef = self.data.models[self.data.models_cur_selected]
    if itemsDef then
      local skinSeatInfo = self:GetSkinSeatInfo()
      if skinSeatInfo[2] and type(skinSeatInfo[2]) == "table" then
        for k, v in ipairs(skinSeatInfo[2]) do
          if v.isEmpty then
            local seatType = v.seatType
            local seatId = GetInst("ShopDataManager"):FindEmptySeatId(seatType)
            local seatInfo = {}
            seatInfo = deep_copy_table(GetInst("ShopDataManager"):GetSkinSeatInfo(seatId).def)
            seatInfo = seatInfo or self:GetDefaultSeatInfo(seatId)
            for k, v in pairs(itemsDef) do
              local part = -1
              if v.ModelID then
                local ModelDef = GetInst("ShopDataManager"):GetSkinPartDefById(tonumber(v.ModelID))
                if ModelDef then
                  part = ModelDef.Part
                end
              end
              if part ~= -1 then
                self:SetTryOnSkinPart(seatInfo, true, part, v.ModelID)
              end
            end
            local code = GetInst("ShopDataManager"):SaveSkinSeatInfo(seatId, seatInfo)
            if code == ErrorCode.OK then
              isTryOnSkinPart = true
              break
            end
          end
        end
      end
    end
    self:closeActivityMain()
    JumpToShop()
    GetInst("UIManager"):GetCtrl("Shop"):TabBtnClicked(3)
    threadpool:work(function()
      threadpool:delay(1, function()
        if getglobal("Shop"):IsShown() and getglobal("ShopCustomSkinLib"):IsShown() then
          GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):TabBtnClicked(2)
          if not isTryOnSkinPart then
            ShowGameTips(GetTextByID(50174, "\229\174\154\229\136\182\232\163\133\230\137\174\231\169\186\228\189\141\228\184\141\232\182\179\239\188\140\232\135\170\229\138\168\228\191\157\229\173\152\232\163\133\230\137\174\229\164\177\232\180\165"))
          end
        end
      end)
    end)
  end)
end

function NoviceTaskCtrl:initModelSkin()
end

function NoviceTaskCtrl:NextDayRefreshSchedule()
  local date = os.date("*t", self.data.LastShowLayerTime)
  local nextday = os.date("*t", self.data.LastShowLayerTime + 86400)
  local nextday_morrning = os.time({
    day = nextday.day,
    month = nextday.month,
    year = nextday.year,
    hour = 0,
    minute = 0,
    second = 0
  })
  nextday_morrning = nextday_morrning + math.random(10, 20)
  local interval = nextday_morrning - self.data.LastShowLayerTime
  if 0 < interval then
    self.data.NextDayRefreshScheduleSeq = threadpool:delay(interval, function()
      self:CheckNeedRefresh()
    end)
  end
end

function NoviceTaskCtrl:CheckNeedRefresh()
  if self.data.LastShowLayerTime and self.view:IsNoviceTaskFrameShown() then
    local last_Show_date = os.date("*t", self.data.LastShowLayerTime)
    local now_date = os.date("*t", os.time())
    if last_Show_date and last_Show_date.day ~= now_date.day then
      Global_OpenNoviceTask()
      return true
    end
  end
  return false
end

function NoviceTaskCtrl:ReceiveReward()
  local id = this:GetClientID()
  if self.data.incomingParam and self.data.incomingParam.normaltasks and self.data.incomingParam.normaltasks[id] then
    local task = self.data.incomingParam.normaltasks[id]
    local param = {}
    param.labelId = 1
    param.taskId = task.taskId
    GetInst("UserTaskDataManager"):ReqMissionFinish(param, {task = task})
    local bonus_ids = self:GetRecordTaskBonusIds(task)
    standReportEvent("21", "NOVICE_CONTENT", "TaskGetButton", "click", {
      standby1 = task.taskId,
      standby2 = bonus_ids
    })
  else
    ShowGameTips(GetTextByID(50168, "\233\162\134\229\143\150\229\165\150\229\138\177\233\148\153\232\175\175"))
  end
end

function NoviceTaskCtrl:ForwardTask()
  local id = this:GetClientID()
  if self.data.incomingParam and self.data.incomingParam.normaltasks and self.data.incomingParam.normaltasks[id] then
    local task = self.data.incomingParam.normaltasks[id]
    local event_type = task.event
    if event_type == 1 then
      self:closeActivityMain()
      JumpToMultiplayer()
    elseif event_type == 2 then
      self:closeActivityMain()
      JumpToMultiplayer()
    elseif event_type == 3 then
      self:closeActivityMain()
      JumpToLocalMap()
    elseif event_type == 4 then
      self:closeActivityMain()
      JumpToMiniWorks()
    elseif event_type == 5 then
      self:closeActivityMain()
      JumpToShop()
      GetInst("UIManager"):GetCtrl("Shop"):TabBtnClicked(7)
    elseif event_type == 6 then
      self:closeActivityMain()
      if math.random() % 2 == 1 then
        JumpToMultiplayer()
      else
        JumpToMiniWorks()
      end
    elseif event_type == 8 then
      self:closeActivityMain()
      JumpToShop()
    end
    local bonus_ids, comp_id = self:GetRecordTaskBonusIds(task)
    standReportEvent("21", "NOVICE_CONTENT", comp_id, "click", {
      standby1 = task.taskId,
      standby2 = bonus_ids
    })
  else
  end
end

function NoviceTaskCtrl:RotateBtnMouseDown()
  self.rotateAngle = self.view:GetActorView():getRotateAngle()
end

function NoviceTaskCtrl:RotateBtnMouseMove()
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

function NoviceTaskCtrl:ObtainTaskReward()
  if self.data.incomingParam.extratask then
    local task = self.data.incomingParam.extratask[1]
    local param = {}
    param.labelId = 1
    param.taskId = task.taskId
    param.bonusId = self.data.models_cur_selected
    GetInst("UserTaskDataManager"):ReqMissionFinish(param, {
      task = task,
      cur_selected = self.data.models_cur_selected
    })
    standReportEvent("9906", "TASK_SCHEDULE", "GetButton", "click", {
      standby1 = self.data.models_cur_selected
    })
  else
    ShowGameTips("\228\187\187\229\138\161\229\135\186\233\148\153\228\186\134")
  end
end

function NoviceTaskCtrl:ObtainLastSkin()
  local new_selected = self.data.models_cur_selected - 1
  if new_selected < 1 then
    new_selected = #self.data.models
  end
  if 1 <= new_selected and new_selected <= #self.data.models and new_selected ~= self.data.models_cur_selected then
    self.data.models_cur_selected = new_selected
    self:UpdateSuit()
  end
end

function NoviceTaskCtrl:ObtainNextSkin()
  local new_selected = self.data.models_cur_selected + 1
  if new_selected > #self.data.models then
    new_selected = 1
  end
  if 1 <= new_selected and new_selected <= #self.data.models and new_selected ~= self.data.models_cur_selected then
    self.data.models_cur_selected = new_selected
    self:UpdateSuit()
  end
end

function NoviceTaskCtrl:UpdateSuit(param)
  local itemsDef = self.data.models[self.data.models_cur_selected]
  if itemsDef then
    local id = {}
    for k, v in ipairs(itemsDef) do
      table.insert(id, v.ModelID)
    end
    self.view:SetModelSkin({isAll = true, isUse = false})
    threadpool:work(function()
      threadpool:wait(0)
      self.view:SetModelSkin({id = id, isUse = true})
    end)
    self.view:HideAllModelTips()
    for k, v in ipairs(itemsDef) do
      local name = ""
      local part = -1
      if v.ItemID then
        local itemDef = ItemDefCsv:get(tonumber(v.ItemID))
        if itemDef then
          name = itemDef.Name
        end
      end
      if v.ModelID then
        local ModelDef = GetInst("ShopDataManager"):GetSkinPartDefById(tonumber(v.ModelID))
        if ModelDef then
          part = ModelDef.Part
        end
      end
      if name ~= "" and part ~= -1 then
        self.view:ShowModelTips(part, true, name)
      end
    end
  end
end

function NoviceTaskCtrl:ShowItemDetail()
  local id = this:GetClientID()
  if self.data.incomingParam and self.data.incomingParam.normaltasks and self.data.incomingParam.normaltasks[id] then
    self.view:ShowMask(true)
    self.view:ShowItemDetail(true, self.data.incomingParam.normaltasks[id], id)
  end
end

function NoviceTaskCtrl:MaskClicked()
  self.view:ShowMask(false)
  self.view:ShowItemDetail(false)
end

function NoviceTaskCtrl:IsNoviceTaskFrameShown()
  return self.view:IsNoviceTaskFrameShown()
end

function NoviceTaskCtrl:OnUpdate()
  local param = {}
  param.activateTime = self.data.incomingParam.activateTime
  param.durationTime = self.data.incomingParam.durationTime
  local cur_time = os.time()
  if cur_time > param.activateTime + param.durationTime then
    ShowGameTips(GetTextByID(50180, "\230\150\176\230\137\139\228\187\187\229\138\161\230\151\182\233\151\180\229\183\178\232\191\135"))
    self:Close()
  else
    self.view:OnUpdateTaskTime(param)
  end
end

function NoviceTaskCtrl:CloseBtnClicked()
  self:closeActivityMain()
end

function NoviceTaskCtrl:Close()
  if self.data.NextDayRefreshScheduleSeq > 0 and threadpool.kick then
    threadpool:kick(self.data.NextDayRefreshScheduleSeq)
    self.data.NextDayRefreshScheduleSeq = 0
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function NoviceTaskCtrl:GetSkinSeatInfo()
  local skinSeatInfo = {}
  local seattitleId = {9246, 20232}
  local skinSeatInfos = GetInst("ShopDataManager"):GetSkinSeatInfos()
  local seatgroupSeatMaxNum = 5
  local seatTypear = 2
  
  local function add(seatType)
    if not skinSeatInfos[seatType] then
      return
    end
    local titleId = seattitleId[seatType]
    table.insert(skinSeatInfo, titleId)
    local seatInfo = skinSeatInfos[seatType]
    local groupSeatInfo = {}
    local groupSeatMaxNum = seatgroupSeatMaxNum
    local seatEmptyNum = 0
    local seatUnOpenIndex = 0
    for i = 1, #seatInfo do
      local aSeatInfo = seatInfo[i]
      if seatType == seatTypear and aSeatInfo and aSeatInfo.def then
        aSeatInfo.def.uploadState = GetInst("ShopService"):GetARTextureState(AccountManager:getUin(), aSeatInfo.def.seatid)
        GetInst("ShopService"):CheckAndResetArSkinUploadState(AccountManager:getUin(), aSeatInfo.def.seatid)
      end
      if aSeatInfo.isOpen and not aSeatInfo.isEmpty then
        if groupSeatMaxNum > #groupSeatInfo then
          aSeatInfo.seatType = seatType
          table.insert(groupSeatInfo, aSeatInfo)
        elseif #groupSeatInfo == groupSeatMaxNum then
          table.insert(skinSeatInfo, groupSeatInfo)
          groupSeatInfo = {}
          aSeatInfo.seatType = seatType
          table.insert(groupSeatInfo, aSeatInfo)
        end
      end
      if aSeatInfo.isEmpty then
        seatEmptyNum = seatEmptyNum + 1
      end
      if not aSeatInfo.isOpen and seatUnOpenIndex == 0 then
        seatUnOpenIndex = i
      end
    end
    if 0 < seatEmptyNum then
      if groupSeatMaxNum > #groupSeatInfo then
        table.insert(groupSeatInfo, {
          isEmpty = true,
          emptyNum = seatEmptyNum,
          seatType = seatType
        })
      elseif #groupSeatInfo == groupSeatMaxNum then
        table.insert(skinSeatInfo, groupSeatInfo)
        groupSeatInfo = {}
        table.insert(groupSeatInfo, {
          isEmpty = true,
          emptyNum = seatEmptyNum,
          seatType = seatType
        })
      end
    end
    if 0 < seatUnOpenIndex then
      if groupSeatMaxNum > #groupSeatInfo then
        table.insert(groupSeatInfo, {
          isUnOpen = true,
          unOpenIndex = seatUnOpenIndex,
          seatType = seatType
        })
      elseif #groupSeatInfo == groupSeatMaxNum then
        table.insert(skinSeatInfo, groupSeatInfo)
        groupSeatInfo = {}
        table.insert(groupSeatInfo, {
          isUnOpen = true,
          unOpenIndex = seatUnOpenIndex,
          seatType = seatType
        })
      end
    end
    if 0 < #groupSeatInfo then
      table.insert(skinSeatInfo, groupSeatInfo)
    end
  end
  
  add(1)
  add(2)
  return skinSeatInfo
end

function NoviceTaskCtrl:PathIsEffective(texturepath)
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

function NoviceTaskCtrl:GetDefaultSeatInfo(seatId, texture, noSkin)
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

function NoviceTaskCtrl:SetTryOnSkinPart(seatInfo, isTryOn, partType, partId)
  local shieldPartIndexs = {}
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
  return shieldPartIndexs
end

function NoviceTaskCtrl:GetRecordTaskBonusIds(task)
  local comp_id = ""
  if not task then
    return "", "TaskGetButton"
  end
  local bonus_ids = ""
  if task.event ~= 7 then
    comp_id = "TaskGetButton"
    if task.bonus and #task.bonus > 0 then
      for i, v in ipairs(task.bonus) do
        if i == 1 then
          bonus_ids = v.itemId
        else
          bonus_ids = bonus_ids .. "_" .. v.itemId
        end
      end
    end
  else
    comp_id = "CollectGetButton"
    if task.selectBonus and 0 < #task.selectBonus then
      for i, v in ipairs(task.selectBonus[user_data.cur_selected]) do
        if i == 1 then
          bonus_ids = v.itemId
        else
          bonus_ids = bonus_ids .. "_" .. v.itemId
        end
      end
    end
  end
  return bonus_ids, comp_id
end

function NoviceTaskCtrl:closeActivityMain()
  GetInst("UIManager"):Close("NoviceTask")
  if getglobal("NoviceTask") and getglobal("NoviceTask"):IsShown() then
    getglobal("NoviceTask"):Hide()
  end
  if getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown() then
    getglobal("ActivityMainFrame"):Hide()
  end
end

function NoviceTaskCtrl:OnShow()
  if getglobal("ActivityMainFrameCloseBtn") and getglobal("ActivityMainFrameCloseBtn"):IsShown() then
    getglobal("ActivityMainFrameCloseBtn"):Hide()
  end
  if getglobal("StrongPopup") and getglobal("StrongPopup"):IsShown() then
    getglobal("StrongPopup"):SetFrameLevel(1)
  end
  if Is_OpenPailian then
    setkv("ShowNoviceTaskPanel", 2)
  end
  if getglobal("NewComeBackTaskTitleFrameTitle2") and getglobal("NewComeBackTaskTitleFrameTitle2"):IsShown() then
    getglobal("NewComeBackTaskTitleFrameTitle2"):Hide()
  end
end

function NoviceTaskCtrl:OnHide()
  if getglobal("StrongPopup") and getglobal("StrongPopup"):IsShown() then
    getglobal("StrongPopup"):SetFrameLevel(1001)
  end
  if getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown() and getglobal("ActivityMainFrameCloseBtn") then
    getglobal("ActivityMainFrameCloseBtn"):Show()
  end
end
