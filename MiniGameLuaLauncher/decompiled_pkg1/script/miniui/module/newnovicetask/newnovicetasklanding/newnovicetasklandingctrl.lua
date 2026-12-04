local NewNoviceTaskLandingCtrl = Class("NewNoviceTaskLandingCtrl", ClassList.UIBaseCtrl)
local skinImgConfig = {
  {},
  {},
  {}
}

function NewNoviceTaskLandingCtrl:Create(param)
  return ClassList.NewNoviceTaskLandingCtrl.new(param)
end

function NewNoviceTaskLandingCtrl:Init(param)
  self.super:Init(param)
end

function NewNoviceTaskLandingCtrl:Start()
  self.super:Start()
  self.view:OnStart()
end

function NewNoviceTaskLandingCtrl:Refresh()
  self.super:Refresh()
  self.view:UpdateTaskPageBg()
  local taskStatus = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  local tasks = taskStatus.tasks
  if not tasks then
    return
  end
  self.view.widgets.n39N23:setNumItems(#tasks)
  self.view:setGetAllBtn(tasks)
  self.view:setFinalAwardBtn(taskStatus.final_award_status, taskStatus.final_award_progress, taskStatus.final_award_target)
  self.curSelectedSkin = 1
  if taskStatus.final_award_status == 2 then
    self.curSelectedSkin = taskStatus.final_award_select
    self.view:disableSkinBtns(self.curSelectedSkin)
  end
  self:SelectSkin(self.curSelectedSkin)
  self:updateTaskTime()
  local skin_urls = GetInst("UserTaskDataManager").data.NewNoviceTaskData.final_suit_award_url
  self:loadAwardImgs(skin_urls)
  standReportEvent("9906", "NAVICETASK", "-", "view")
end

function NewNoviceTaskLandingCtrl:Reset()
  self.super:Reset()
  self.view:DetachView()
end

function NewNoviceTaskLandingCtrl:FGUIHandleEvent(eventName)
end

function NewNoviceTaskLandingCtrl:N3N54Click()
  GetInst("MiniUIManager"):CloseUI("NewNoviceTaskLandingAutoGen")
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "NewerTask"})
end

function NewNoviceTaskLandingCtrl:N2ClickItem(obj, context, etr)
  local controller = self.view.root:getController("landingpage")
  local idx = controller:getSelectedIndex()
  self.view:SetPageView(idx)
end

function NewNoviceTaskLandingCtrl:updateTaskTime()
  local taskData = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  if taskData and taskData.notice_end_time then
    local remainTime = taskData.notice_end_time - getServerTime()
    if 0 < remainTime then
      self.view:UpdateTaskTime(remainTime)
      if GetInst("MiniUIManager"):IsShown("NewNoviceTaskLanding") then
        threadpool:delay(30, function()
          self:updateTaskTime()
        end)
      end
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTaskTime"):SetText(GetS(1001224) .. GetInst("UserTaskDataManager"):GetRemainTimeStr(taskData.notice_end_time))
    else
      ShowGameTips(GetS(1001210))
      self:N3N54Click()
    end
  end
end

local start_angle = 0
local start_pos = {x = 0, y = 0}

function NewNoviceTaskLandingCtrl:modelviewTouchBegin(obj, context)
  start_pos = context:getInput():getPosition()
  context:captureTouch()
  local viewUI = self.view:GetActorView()
  start_angle = viewUI:getRotateAngle(start_angle)
end

function NewNoviceTaskLandingCtrl:modelviewTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local viewUI = self.view:GetActorView()
  local deltaX = cur_pos.x - start_pos.x
  local cur_angle = start_angle - deltaX
  viewUI:setRotateAngle(cur_angle)
end

function NewNoviceTaskLandingCtrl:N39N39Click()
  self:SelectSkin(1)
end

function NewNoviceTaskLandingCtrl:N39N42Click()
  self:SelectSkin(2)
end

function NewNoviceTaskLandingCtrl:N39N44Click()
  self:SelectSkin(3)
end

function NewNoviceTaskLandingCtrl:SelectSkin(idx)
  self.curSelectedSkin = idx
  local final_suit_award = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus().final_suit_award[idx]
  local modelIds = {}
  for k, v in ipairs(final_suit_award) do
    local itemDef = DefMgr:getItemDef(v.itemId)
    if itemDef and itemDef.ShowId then
      table.insert(modelIds, itemDef.ShowId)
    end
  end
  self.view:setSkinBtns(self.curSelectedSkin)
  self.view:setSkinName(self.curSelectedSkin)
  self.view:InitActor()
  self.view:SetModelSkin({isAll = true, isUse = false})
  self.view:SetModelSkin({id = modelIds, isUse = true})
  standReportEvent("9906", "NAVICETASK", "Suit" .. idx, "click")
end

function NewNoviceTaskLandingCtrl:N39N23ItemRenderer(comp, idx, obj)
  local index = idx + 1
  local task = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus().tasks[index]
  local item = tolua.cast(obj, "miniui.GComponent")
  local title = item:getChild("n1")
  local awardIcon = item:getChild("n8")
  local awardNum = item:getChild("n15")
  local getBtn = item:getChild("n10")
  local forwardBtn = item:getChild("n12")
  local getBtnText = getBtn:getChild("n1")
  forwardBtn:setVisible(false)
  getBtn:setVisible(false)
  local tex = MiniuiGetItemIconTexture(task.bonus[1].itemId)
  awardIcon:setTexture(tex)
  awardNum:setText(task.bonus[1].num)
  title:setText(task.name .. " (" .. task.progress .. "/" .. task.target .. ")")
  if task.event == 2 then
    local progress = task.status == 0 and 0 or 1
    title:setText(task.name .. " (" .. progress .. "/1)")
  end
  self:RemoveListener(getBtn)
  self:RemoveListener(forwardBtn)
  if task.status == 0 then
    forwardBtn:setVisible(true)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(forwardBtn, UIEventType_Click, function(obj, context)
      if task.event == 20 then
        global_jump_ui(12)
      elseif task.event == 5 then
        global_jump_ui(5)
      elseif task.event == 8 then
        global_jump_ui(30)
      elseif task.event == 3 then
        JumpToLocalMap()
      elseif task.event == 4 or task.event == 6 then
        JumpToMiniWorks()
      else
        global_jump_ui(11)
      end
      GetInst("MiniUIManager"):CloseUI("NewNoviceTaskLandingAutoGen")
      standReportEvent("9906", "NAVICETASK", "GoButton", "click", {
        standby1 = task.taskid
      })
    end)
    forwardBtn:setCustomData({
      key = tonumber(key)
    })
    standReportEvent("9906", "NAVICETASK", "GoButton", "view", {
      standby1 = task.taskid
    })
  elseif task.status == 1 then
    getBtn:setVisible(true)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(getBtn, UIEventType_Click, function(obj, context)
      GetInst("UserTaskDataManager"):ReqNewNoviceTaskGetAward({
        task_id = task.taskid
      }, function(res)
        if res.ret == 0 then
          GetInst("UserTaskDataManager"):RefreshNewNoviceTasks(res.msg.tasks)
          RefreshNewNoviceTaskBtnRedTag()
          self.view:setGetAllBtn(res.msg.tasks)
          self.view.widgets.n39N23:setNumItems(#res.msg.tasks)
          if #res.msg.awards == 1 then
            ShowGameTipsWithoutFilter(GetS(1001211) .. DefMgr:getItemDef(res.msg.awards[1].id).Name, 3, nil, nil, false)
          else
            ShowGameTipsWithoutFilter(GetS(758), 3, nil, nil, false)
          end
        end
      end)
      standReportEvent("9906", "NAVICETASK", "GetButton", "click", {
        standby1 = task.taskid
      })
    end)
    getBtn:setCustomData({
      key = tonumber(key)
    })
    standReportEvent("9906", "NAVICETASK", "GetButton", "view", {
      standby1 = task.taskid
    })
  elseif task.status == 2 then
    getBtnText:setText(GetS(50346))
    getBtn:setGrayed(true)
    getBtn:setTouchable(false)
    getBtn:setVisible(true)
  end
end

function NewNoviceTaskLandingCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function NewNoviceTaskLandingCtrl:getAllBtnClick()
  GetInst("UserTaskDataManager"):ReqNewNoviceTaskGetTotalAward(function(res)
    if res.ret == 0 then
      GetInst("UserTaskDataManager"):RefreshNewNoviceTasks(res.msg.tasks)
      RefreshNewNoviceTaskBtnRedTag()
      self.view:setGetAllBtn(res.msg.tasks)
      self.view.widgets.n39N23:setNumItems(#res.msg.tasks)
      if #res.msg.awards == 1 then
        ShowGameTipsWithoutFilter(GetS(1001211) .. DefMgr:getItemDef(res.msg.awards[1].id).Name, 3, nil, nil, false)
      else
        ShowGameTipsWithoutFilter(GetS(758), 3, nil, nil, false)
      end
    end
  end)
  standReportEvent("9906", "NAVICETASK", "GetAllButton", "click")
end

function NewNoviceTaskLandingCtrl:claimSkinBtnClick()
  local taskStatus = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  if taskStatus and taskStatus.final_award_status == 2 then
    self:ToWear()
    standReportEvent("9906", "NAVICETASK", "DressButton", "click", {
      standby1 = self.curSelectedSkin
    })
  elseif taskStatus and taskStatus.final_award_status == 1 then
    local param = {
      award_select = self.curSelectedSkin
    }
    GetInst("UserTaskDataManager"):ReqNewNoviceTaskGetFinalAward(param, function(res)
      if res.ret == 0 then
        GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus().final_award_status = 2
        GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus().final_award_select = self.curSelectedSkin
        self.view:setFinalAwardBtn(2, 0, 0)
        self.view:disableSkinBtns(self.curSelectedSkin)
        RefreshNewNoviceTaskBtnRedTag()
      end
    end)
    standReportEvent("9906", "NAVICETASK", "GetsuitButton", "click", {
      standby1 = self.curSelectedSkin
    })
  end
end

function NewNoviceTaskLandingCtrl:ToWear()
  threadpool:work(function()
    local isTryOnSkinPart = false
    local ids = {}
    local final_suit_award = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus().final_suit_award[self.curSelectedSkin]
    for k, v in ipairs(final_suit_award) do
      table.insert(ids, v.itemId)
    end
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
    local inst = GetInst("SkinShopRecommendConfig")
    local tabData = inst:getTabData()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.customSkinLib, nil, {
      tabType = tabData.ownedCustomSkinLib.index
    })
    self:N3N54Click()
    threadpool:work(function()
      threadpool:delay(1, function()
        if getglobal("Shop"):IsShown() and getglobal("ShopCustomSkinLib"):IsShown() and not isTryOnSkinPart then
          ShowGameTips(GetS(1001212))
        end
      end)
    end)
  end)
end

function NewNoviceTaskLandingCtrl:SetTryOnSkinPart(seatInfo, isTryOn, partType, partId)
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

function NewNoviceTaskLandingCtrl:GetDefaultSeatInfo(seatId, texture, noSkin)
  local defaultSeatInfo = {}
  defaultSeatInfo.scale = self.defaultSeatInfo.scale
  defaultSeatInfo.skin = not noSkin and self.defaultSeatInfo.skin or {}
  defaultSeatInfo.texture = self.defaultSeatInfo.texture
  if self:PathIsEffective(texture) then
    defaultSeatInfo.texture = {}
    defaultSeatInfo.texture.Path = self:PathIsEffective(texture)
  end
  defaultSeatInfo.seatid = seatId or self.defaultSeatInfo.seatid
  defaultSeatInfo.status = self.defaultSeatInfo.status
  defaultSeatInfo.name = self.defaultSeatInfo.name
  defaultSeatInfo.ts = self.defaultSeatInfo.ts
  return defaultSeatInfo
end

function NewNoviceTaskLandingCtrl:PathIsEffective(texturepath)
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

function NewNoviceTaskLandingCtrl:loadAwardImgs(urls)
  if not urls then
    return
  end
  for i = 1, 3 do
    local url = urls[i][1]
    local md5code = gFunc_getmd5(url)
    local tempFilePath = g_download_root .. md5code .. "_temp.png_"
    local doneFilePath = g_download_root .. md5code .. "_done.png_"
    local config = skinImgConfig[i]
    config.tempImgPath = tempFilePath
    config.doneImgPath = doneFilePath
    if not gFunc_isFileExist(doneFilePath) then
      local function downloadFinish()
        if not gFunc_isFileExist(tempFilePath) then
          return
        end
        gFunc_renameStdioPath(tempFilePath, doneFilePath)
        config.loaded = true
        if GetInst("MiniUIManager"):GetCtrl("NewNoviceTaskLanding") then
          GetInst("MiniUIManager"):GetCtrl("NewNoviceTaskLanding"):refreshIcon(i)
        end
      end
      
      ns_http.func.downloadPng(url, tempFilePath, nil, nil, downloadFinish)
    else
      config.loaded = true
      self:refreshIcon(i)
    end
  end
end

function NewNoviceTaskLandingCtrl:refreshIcon(idx)
  local btnIcons = {
    self.view.widgets.icon1,
    self.view.widgets.icon2,
    self.view.widgets.icon3
  }
  local config = skinImgConfig[idx]
  local icon = btnIcons[idx]
  if config.doneImgPath and config.loaded then
    icon:setIcon("")
    icon:setIcon(config.doneImgPath)
  end
end
