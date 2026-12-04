local NoviceTaskView = Class("NoviceTaskView", ClassList.UIBaseView)

function NoviceTaskView:Create(param)
  return ClassList.NoviceTaskView.new(param)
end

function NoviceTaskView:getName(subfix)
  local prefix = "NoviceTask"
  return prefix .. subfix
end

function NoviceTaskView:Init(param)
  self.widget = {}
  self.widget.data = {}
  self.widget.root = getglobal(self:getName(""))
  self.widget.Title2 = getglobal(self:getName("TitleFrameTitle2"))
  self.widget.ActorLast = getglobal(self:getName("ActorLast"))
  self.widget.ActorNext = getglobal(self:getName("ActorNext"))
  self.widget.LastBtnNormal = getglobal(self:getName("ActorLastNormal"))
  self.widget.LastBtnPushedBG = getglobal(self:getName("ActorLastPushedBG"))
  self.widget.Tips1 = getglobal(self:getName("Tips1"))
  self.widget.Tips2 = getglobal(self:getName("Tips2"))
  self.widget.ItemDetail = getglobal(self:getName("ItemDetail"))
  self.widget.Icon = getglobal(self:getName("ItemDetailItemBtnIcon"))
  self.widget.Icon2 = getglobal(self:getName("ItemDetailItemBtnIcon2"))
  self.widget.ItemDetailName = getglobal(self:getName("ItemDetailName"))
  self.widget.ItemDetailDes = getglobal(self:getName("ItemDetailDes"))
  self.widget.tipbg1 = getglobal(self:getName("ModelInfoLabelBg1"))
  self.widget.tipstr1 = getglobal(self:getName("ModelInfoLabelStr1"))
  self.widget.tipbg2 = getglobal(self:getName("ModelInfoLabelBg2"))
  self.widget.tipstr2 = getglobal(self:getName("ModelInfoLabelStr2"))
  self.widget.tipbg3 = getglobal(self:getName("ModelInfoLabelBg3"))
  self.widget.tipstr3 = getglobal(self:getName("ModelInfoLabelStr3"))
  self.widget.RewardBtn = getglobal(self:getName("RewardBtn"))
  self.widget.RewardBtnGray = getglobal(self:getName("RewardBtnGray"))
  self.widget.ForwardRewardBtn = getglobal(self:getName("ForwardRewardBtn"))
  self.widget.ItemBox = getglobal(self:getName("ItemBox"))
  self.widget.ItemBoxPlane = getglobal(self:getName("ItemBoxPlane"))
  self.widget.Mask = getglobal(self:getName("Mask"))
  self.widget.LastBtnNormal:MirrorHorizontally()
  self.widget.LastBtnPushedBG:MirrorHorizontally()
  self.widget.RewardBtnGray:SetGray(true)
  self.widget.Tips1:SetText(GetTextByID(50145, "\229\174\140\230\136\144n\228\184\170\228\187\187\229\138\161(n/n) \229\141\179\229\143\175\233\162\134\229\143\150\230\176\184\228\185\133\229\174\154\229\136\182\229\165\151\232\163\133(\228\184\137\233\128\137\228\184\128)"), 101, 116, 118)
  self.widget.ItemDetailDes:SetText(GetTextByID(50146, "\228\187\187\229\138\161\233\129\147\229\133\183"), 224, 220, 202)
  self.widget.root:setUpdateTime(30)
  self.widget.NoviceTaskItems = {}
  local itemBoxTips = getglobal(self:getName("ItemBoxTip"))
  if itemBoxTips then
    itemBoxTips:SetText(GetTextByID(50148, "\230\175\143\230\151\1650\231\130\185\229\136\183\230\150\176\228\187\187\229\138\161\239\188\140\230\138\147\231\180\167\229\129\154\228\187\187\229\138\161\229\147\166\239\188\129"))
  end
  self:CreateNoviceTaskItems()
end

function NoviceTaskView:OnUpdateTaskTime(param)
  local task_deadline = param.activateTime + param.durationTime
  local interval = task_deadline - os.time()
  local day = math.floor(interval / 86400)
  local hours = math.floor(interval / 3600) % 24
  local minutes = math.floor(interval / 60) % 60
  local str = string.format(GetTextByID(50149, "\229\128\146\232\174\161\230\151\182#c1b9e1e%s\229\164\169%s\230\151\182%s\229\136\134#n"), day, hours, minutes)
  self.widget.Title2:SetText(str, 255, 135, 27)
end

function NoviceTaskView:InitActor()
  self.widget.actorView = getglobal(self:getName("ActorPanelView"))
  local actorViewDef = self.define.actorView
  self.widget.actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
  self.widget.actor:setBodyType(actorViewDef.actorBodyType)
  self.widget.actor:setScale(actorViewDef.actorScale)
  self.widget.actor:addAnimModel(actorViewDef.actorAnimType)
  self.widget.actor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.widget.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.widget.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.widget.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.widget.actorView:attachActorBody(self.widget.actor, 0, false)
  else
    self.widget.actor:attachUIModelView(self.widget.actorView, 0, false)
  end
  self.widget.actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  self.widget.actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self.widget.actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  self.widget.actorView:setRotateAngle(actorViewDef.actorRotateAngle)
end

function NoviceTaskView:IsNoviceTaskFrameShown()
  return self.widget.root:IsShown()
end

function NoviceTaskView:ShowMask(bshow)
  if not bshow then
    self.widget.Mask:Hide()
  else
    self.widget.Mask:Show()
  end
end

function NoviceTaskView:HideAllModelTips()
  self.widget.tipbg1:Hide()
  self.widget.tipstr1:Hide()
  self.widget.tipbg2:Hide()
  self.widget.tipstr2:Hide()
  self.widget.tipbg3:Hide()
  self.widget.tipstr3:Hide()
end

function NoviceTaskView:ShowModelTips(type, bshow, str)
  local tipbg, tipstr
  if type == 1 then
    tipbg = self.widget.tipbg1
    tipstr = self.widget.tipstr1
  elseif type == 4 then
    tipbg = self.widget.tipbg2
    tipstr = self.widget.tipstr2
  elseif type == 6 then
    tipbg = self.widget.tipbg3
    tipstr = self.widget.tipstr3
  else
    ShowGameTips(GetTextByID(50147, "\232\135\170\229\174\154\228\185\137\230\168\161\229\158\139\231\177\187\229\158\139\233\148\153\232\175\175"))
    return
  end
  if not bshow then
    tipbg:hide()
    tipstr:Hide()
  else
    tipbg:Show()
    tipstr:Show()
    tipstr:SetText(str)
  end
end

function NoviceTaskView:CreateNoviceTaskItems()
  local listuiName = "NoviceTaskItemBox"
  for i = 1, self.define.maxNoviceTaskItemNum do
    local template = "UserTask_NoviceTaskTemplate"
    local itemName = listuiName .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, template, listuiName)
    if item then
      local node = {}
      item:SetClientID(i)
      node.item = item
      node.TaskName = getglobal(itemName .. "TaskName")
      node.Time = getglobal(itemName .. "Time")
      node.BtnReceive = getglobal(itemName .. "Receive")
      node.BtnForward = getglobal(itemName .. "Forward")
      node.BtnDisable = getglobal(itemName .. "Disable")
      node.BtnReceive:SetClientID(i)
      node.BtnForward:SetClientID(i)
      node.ItemBtn = getglobal(itemName .. "ItemBtn")
      node.IconFrame = getglobal(itemName .. "ItemBtnIconFrame")
      node.Icon = getglobal(itemName .. "ItemBtnIcon")
      node.Icon2 = getglobal(itemName .. "ItemBtnIcon2")
      node.Nums = getglobal(itemName .. "ItemBtnNums")
      node.BtnReceive:SetClientID(i)
      node.BtnForward:SetClientID(i)
      node.ItemBtn:SetClientID(i)
      node.BtnDisable:SetGray(true)
      self.widget.NoviceTaskItems[i] = node
    end
  end
end

function NoviceTaskView:ShowItemDetail(bshow, task, id)
  if not bshow then
    self.widget.ItemDetail:Hide()
  else
    self.widget.ItemDetail:Show()
    local bonu = task.bonus[1]
    local itemDef = ItemDefCsv:get(tonumber(bonu.itemId))
    local Desc = itemDef.Desc
    local GetWay = itemDef.GetWay
    self.widget.ItemDetailName:SetText(itemDef.Name)
    SetItemIcon(self.widget.Icon, bonu.itemId)
    if itemDef.Chip == self.define.ChipTypeEnum.chip then
      self.widget.Icon2:Show()
    else
      self.widget.Icon2:Hide()
    end
    self.widget.ItemDetailDes:SetText(Desc .. "\n" .. GetWay, 224, 220, 202)
    local offsety = self.widget.ItemBox:getCurOffsetY()
    local pointy = id * 175 - 87.5 - 230
    local absy = offsety + pointy
    self.widget.ItemDetail:SetPoint("center", "NoviceTaskItemBox", "center", -140, absy)
  end
end

function NoviceTaskView:RefreshExtraTasks(extratask)
  if extratask and extratask[1] then
    if extratask[1].event == 7 then
      local task = extratask[1]
      self.widget.ActorLast:Enable(false)
      self.widget.ActorNext:Enable(false)
      if task.cur_progress.status == 2 then
        self.widget.RewardBtnGray:Hide()
        self.widget.RewardBtn:Hide()
        self.widget.ForwardRewardBtn:Show()
        self.widget.ActorLast:Disable(false)
        self.widget.ActorNext:Disable(false)
      elseif task.cur_progress.status == 1 then
        self.widget.RewardBtnGray:Hide()
        self.widget.RewardBtn:Show()
        self.widget.ForwardRewardBtn:Hide()
      else
        self.widget.RewardBtnGray:Show()
        self.widget.RewardBtn:Hide()
        self.widget.ForwardRewardBtn:Hide()
      end
      local str = string.format("    " .. GetTextByID(50151, "\229\174\140\230\136\144#cda5b0a%s\228\184\170#n\228\187\187\229\138\161(%s/%s)"), task.target, task.cur_progress.value, task.target)
      self.widget.Tips1:SetText(str, 61, 80, 120)
      self.widget.Tips2:SetText(GetTextByID(1000173, "\229\141\179\229\143\175\233\162\134\229\143\150\230\176\184\228\185\133\229\174\154\229\136\182\233\131\168\228\187\182\239\188\136\228\184\137\233\128\137\228\184\128\239\188\137"), 61, 80, 120)
      GetInst("UIManager"):GetCtrl("NoviceTask"):RefreshModelSelect(extratask)
    else
      ShowGameTips(GetTextByID(50150, "\231\154\174\232\130\164\228\187\187\229\138\161\233\148\153\232\175\175"))
      print("error \230\138\138\233\157\1587\228\187\187\229\138\161\229\189\147\230\136\144\229\164\167\228\187\187\229\138\161\228\186\134")
    end
  end
end

function NoviceTaskView:RefreshNormalTasks(normaltasks, taskTime, origintype)
  local itemsize = #normaltasks
  local start_ = os.date("*t", taskTime.activateTime)
  local end_ = os.date("*t", taskTime.activateTime + taskTime.durationTime)
  for k, v in ipairs(self.widget.NoviceTaskItems) do
    if k <= itemsize then
      v.item:Show()
      local task = normaltasks[k]
      if task.event == 1 then
        local str = string.format("%s(%s/%s)", task.name, task.cur_progress.value, task.target)
        v.TaskName:SetText(str)
      elseif task.event == 2 then
        local str = string.format("%s", task.name)
        v.TaskName:SetText(str)
      elseif task.event == 3 then
        local str = string.format("%s", task.name)
        v.TaskName:SetText(str)
      elseif task.event == 4 then
        local str = string.format("%s", task.name)
        v.TaskName:SetText(str)
      elseif task.event == 5 then
        local str = string.format("%s", task.name)
        v.TaskName:SetText(str)
      elseif task.event == 6 then
        local str = string.format("%s", task.name)
        v.TaskName:SetText(str)
      elseif task.event == 8 then
        local str = string.format("%s", task.name)
        v.TaskName:SetText(str)
      else
        print("\228\184\128\228\184\170\228\184\141\229\177\158\228\186\142\228\187\187\229\138\161\231\179\187\231\187\159\231\154\132\228\187\187\229\138\161\231\177\187\229\158\139", task)
        ShowGameTips("")
      end
      if task.cur_progress.status == 2 then
        v.BtnDisable:Show()
        v.BtnReceive:Hide()
        v.BtnForward:Hide()
      elseif task.cur_progress.status == 1 then
        v.BtnDisable:Hide()
        v.BtnReceive:Show()
        v.BtnForward:Hide()
      else
        v.BtnDisable:Hide()
        v.BtnReceive:Hide()
        v.BtnForward:Show()
      end
      local bonu = task.bonus[1]
      local itemDef = ItemDefCsv:get(tonumber(bonu.itemId))
      v.Nums:SetText(bonu.num)
      SetItemIcon(v.Icon, bonu.itemId)
      if itemDef.Chip == self.define.ChipTypeEnum.chip then
        v.Icon2:Show()
      else
        v.Icon2:Hide()
      end
      v.item:SetPoint("top", "NoviceTaskItemBoxPlane", "top", 0, (k - 1) * 175)
      v.Time:SetText(string.format("%s.%s-%s.%s", start_.month, start_.day, end_.month, end_.day))
      if origintype == "open" then
        local param = {}
        param.standby1 = task.taskId
        param.standby2 = task.cur_progress.status + 1
        standReportEvent("9906", "TASK_LIST", "Taskbox", "view", param)
        if task.cur_progress.status == 1 then
          standReportEvent("9906", "TASK_LIST", "GetButton", "view", {
            standby1 = task.taskId
          })
        elseif task.cur_progress.status ~= 2 then
          standReportEvent("9906", "TASK_LIST", "GoButton", "view", {
            standby1 = task.taskId
          })
        end
      end
    else
      v.item:Hide()
    end
  end
  local y = itemsize * 175
  y = 460 < y and y or 460
  local originX = self.widget.ItemBoxPlane:GetWidth()
  self.widget.ItemBox:setSlidingPlaneSize(originX, y)
  self.widget.ItemBox:resetOffsetPos()
end

function NoviceTaskView:GetActorView()
  return self.widget.actorView
end

function NoviceTaskView:SetModelSkin(param_)
  self:InitActor()
  self:GetActorView():setRotateAngle(self.define.actorView.actorRotateAngle)
  local param = {
    body = self.widget.actor,
    actorView = self.widget.actorView
  }
  for k, v in pairs(param_) do
    param[k] = v
  end
  print(param)
  self:UseCustomSkinPart(param)
end

function NoviceTaskView:UseCustomSkinPart(param)
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
end

function NoviceTaskView:GetActorView()
  return self.widget.actorView
end

function NoviceTaskView:GetActor()
  return self.widget.actor
end

function NoviceTaskView:Refresh()
end
