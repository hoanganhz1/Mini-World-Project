local NewComeBackTaskView = Class("NewComeBackTaskView", ClassList.UIBaseView)
local newComebackTexs = {
  {
    title = "img_headline_yw.png",
    width = 417,
    height = 44
  },
  {
    title = "img_headline_ft.png",
    width = 221,
    height = 50
  },
  {
    title = "img_headline_ty.png",
    width = 320,
    height = 66
  },
  {
    title = "img_headline_xbyy.png",
    width = 457,
    height = 53
  },
  {
    title = "img_headline_bxptyy.png",
    width = 475,
    height = 53
  },
  {
    title = "img_headline_fy.png",
    width = 606,
    height = 53
  },
  {
    title = "img_headline_ry.png",
    width = 630,
    height = 50
  },
  {
    title = "img_headline_alby.png",
    width = 423,
    height = 65
  },
  {
    title = "img_headline_hy.png",
    width = 414,
    height = 51
  },
  {
    title = "img_headline_yny.png",
    width = 485,
    height = 52
  },
  {
    title = "img_headline_ey.png",
    width = 632,
    height = 52
  },
  {
    title = "img_headline_teqy.png",
    width = 599,
    height = 51
  },
  {
    title = "img_headline_ydly.png",
    width = 543,
    height = 52
  },
  {
    title = "img_headline_dy.png",
    width = 625,
    height = 54
  },
  {
    title = "img_headline_ydnxyy.png",
    width = 623,
    height = 53
  },
  {
    title = "img_headline_mly.png",
    width = 531,
    height = 53
  }
}

local function _DebugNewComeBackTask(...)
  if GetClientInfo():isPC() then
    print("MNW\230\150\176\230\137\139\229\155\158\230\181\129", ...)
  elseif GetClientInfo():isAndroid() then
    g_ASLog("MNW\230\150\176\230\137\139\229\155\158\230\181\129", ...)
  end
end

function NewComeBackTaskView:Create(param)
  return ClassList.NewComeBackTaskView.new(param)
end

function NewComeBackTaskView:getName(subfix)
  local prefix = "NewComeBackTask"
  return prefix .. subfix
end

function NewComeBackTaskView:Init(param)
  self.NewComeBackTask = getglobal("NewComeBackTask")
  self.TaskList = self:GetChild("ItemBox", self.NewComeBackTask)
  self.TaskList:Show()
  self.root = self:GetChild("", self.NewComeBackTask)
  self.Title1 = self:GetChild("TitleFrameTitle1", self.NewComeBackTask)
  self.Title2 = self:GetChild("TitleFrameTitle2", self.NewComeBackTask)
  self.Tips1 = self:GetChild("Tips1", self.NewComeBackTask)
  self.Tips2 = self:GetChild("Tips2", self.NewComeBackTask)
  self.ItemDetail = self:GetChild("ItemDetail", self.NewComeBackTask)
  self.Icon = self:GetChild("ItemDetailItemBtnIcon", self.NewComeBackTask)
  self.Icon2 = self:GetChild("ItemDetailItemBtnIcon2", self.NewComeBackTask)
  self.ItemDetailName = self:GetChild("ItemDetailName", self.NewComeBackTask)
  self.ItemDetailDes = self:GetChild("ItemDetailDes", self.NewComeBackTask)
  self.tipbg1 = self:GetChild("ModelInfoLabelBg1", self.NewComeBackTask)
  self.tipstr1 = self:GetChild("ModelInfoLabelStr1", self.NewComeBackTask)
  self.tipbg2 = self:GetChild("ModelInfoLabelBg2", self.NewComeBackTask)
  self.tipstr2 = self:GetChild("ModelInfoLabelStr2", self.NewComeBackTask)
  self.tipbg3 = self:GetChild("ModelInfoLabelBg3", self.NewComeBackTask)
  self.tipstr3 = self:GetChild("ModelInfoLabelStr3", self.NewComeBackTask)
  self.RewardBtn = self:GetChild("RewardBtn", self.NewComeBackTask)
  self.RewardBtnGray = self:GetChild("RewardBtnGray", self.NewComeBackTask)
  self.ForwardRewardBtn = self:GetChild("ForwardRewardBtn", self.NewComeBackTask)
  self.ItemBox = self:GetChild("ItemBox", self.NewComeBackTask)
  self.ItemBoxPlane = self:GetChild("ItemBoxPlane", self.NewComeBackTask)
  self.Mask = self:GetChild("Mask", self.NewComeBackTask)
  self.actorView = self:GetChild("ActorPanelView", self.NewComeBackTask)
  self.Skin1 = self:GetChild("Skin1", self.NewComeBackTask)
  self.Skin1UnChecked = self:GetChild("Skin1UnChecked", self.NewComeBackTask)
  self.Skin2 = self:GetChild("Skin2", self.NewComeBackTask)
  self.Skin2UnChecked = self:GetChild("Skin2UnChecked", self.NewComeBackTask)
  self.Skin3 = self:GetChild("Skin3", self.NewComeBackTask)
  self.Skin3UnChecked = self:GetChild("Skin3UnChecked", self.NewComeBackTask)
  self.ProcessBar = self:GetChild("ProcessBar", self.NewComeBackTask)
  self.ProcessBarProcess = self:GetChild("Process", self.ProcessBar)
  self.ProcessTip = self:GetChild("ProcessTip", self.NewComeBackTask)
  self.ProcessBarCurrent = self:GetChild("ProcessCurrent", self.ProcessBar)
  self.ProcessBar:Hide()
  self.ProcessTip:Hide()
  self.RewardBtn:Hide()
  self.RewardBtnGray:Hide()
  self.ModelInfo = self:GetChild("ModelInfo", self.NewComeBackTask)
  self.ModelInfoStr = {}
  self.ModelInfoStr[1] = self:GetChild("ModelInfoStr1", self.ModelInfo)
  self.ModelInfoStr[2] = self:GetChild("ModelInfoStr2", self.ModelInfo)
  self.ModelInfoBg = {}
  self.ModelInfoBg[1] = self:GetChild("ModelInfoBg1", self.ModelInfo)
  self.ModelInfoBg[2] = self:GetChild("ModelInfoBg2", self.ModelInfo)
  self.SkinLabel = self:GetChild("SkinLabel", self.NewComeBackTask)
  self.LabelStr1 = self:GetChild("LabelStr1", self.SkinLabel)
  self.LabelStr2 = self:GetChild("LabelStr2", self.SkinLabel)
  self.Skin2:Hide()
  self.Skin3:Hide()
  self.Skin1UnChecked:Hide()
  self.RewardBtn:Hide()
  self.RewardBtnGray:Hide()
  self.RewardBtnGray:SetGray(true)
  self.ForwardRewardBtn:Hide()
  self.Tips1:SetText(GetTextByID(50145, "\229\174\140\230\136\144n\228\184\170\228\187\187\229\138\161(n/n) \229\141\179\229\143\175\233\162\134\229\143\150\230\176\184\228\185\133\229\174\154\229\136\182\229\165\151\232\163\133(\228\184\137\233\128\137\228\184\128)"), 101, 116, 118)
  self.ItemDetailDes:SetText(GetTextByID(50146, "\228\187\187\229\138\161\233\129\147\229\133\183"), 224, 220, 202)
  self.root:setUpdateTime(30)
  self.NewComeBackTaskItems = {}
end

function NewComeBackTaskView:OnUpdateTaskTime(remaintime)
  if 0 < remaintime then
    local day = math.floor(remaintime / 86400)
    local hours = math.floor(remaintime / 3600) % 24
    local minutes = math.floor(remaintime / 60) % 60
    local str = string.format(GetTextByID(50149, "\239\188\136\228\187\187\229\138\161\229\128\146\232\174\161\230\151\182\239\188\154#c1b9e1e%s\229\164\169%s\230\151\182%s\229\136\134#cff871b\239\188\137"), day, hours, minutes)
    self.Title2:SetText(str or "", 255, 135, 27)
  else
    self.Title2:SetText(GetTextByID(50144, "\230\180\187\229\138\168\229\183\178\231\187\143\231\187\147\230\157\159\229\147\166~"))
  end
end

function NewComeBackTaskView:DetachView()
  if self.actorView and self.actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:detachActorBody(self.actor)
    else
      self.actor:detachUIModelView(self.actorView)
    end
  end
end

function NewComeBackTaskView:InitActor()
  self:DetachView()
  local actorViewDef = self.define.actorView
  self.actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
  self.actor:setBodyType(actorViewDef.actorBodyType)
  self.actor:setScale(actorViewDef.actorScale)
  self.actor:addAnimModel(actorViewDef.actorAnimType)
  self.actor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.actorView:attachActorBody(self.actor, 0, false)
  else
    self.actor:attachUIModelView(self.actorView, 0, false)
  end
  self.actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  self.actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self.actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  self.actorView:setRotateAngle(actorViewDef.actorRotateAngle)
end

function NewComeBackTaskView:SetModelSkin(param_)
  local param = {
    body = self.actor,
    actorView = self.actorView
  }
  for k, v in pairs(param_) do
    param[k] = v
  end
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
end

function NewComeBackTaskView:IsNewComeBackTaskFrameShown()
  return self.root:IsShown()
end

function NewComeBackTaskView:ShowMask(bshow)
  if not bshow then
    self.Mask:Hide()
  else
    self.Mask:Show()
  end
end

function NewComeBackTaskView:HideAllModelTips()
  self.tipbg1:Hide()
  self.tipstr1:Hide()
  self.tipbg2:Hide()
  self.tipstr2:Hide()
  self.tipbg3:Hide()
  self.tipstr3:Hide()
end

function NewComeBackTaskView:ShowModelTips(type, bshow, str)
  local tipbg, tipstr
  if type == 1 then
    tipbg = self.tipbg1
    tipstr = self.tipstr1
  elseif type == 4 then
    tipbg = self.tipbg2
    tipstr = self.tipstr2
  elseif type == 6 then
    tipbg = self.tipbg3
    tipstr = self.tipstr3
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

function NewComeBackTaskView:ShowItemDetail(bshow, task)
  if not bshow then
    self.ItemDetail:Hide()
    return
  else
    self.ItemDetail:Show()
    local itemDef = ItemDefCsv:get(tonumber(task.id))
    local Desc = itemDef.Desc
    local GetWay = itemDef.GetWay
    self.ItemDetailName:SetText(itemDef.Name)
    SetItemIcon(self.Icon, task.id)
    if itemDef.Chip == self.define.ChipTypeEnum.chip then
      self.Icon2:Show()
    else
      self.Icon2:Hide()
    end
    self.ItemDetailDes:SetText(Desc .. "\n" .. GetWay, 224, 220, 202)
    self.ItemDetail:SetPoint("center", "NewComeBackTaskItemBox", "center", 0, 0)
  end
end

function NewComeBackTaskView:GetActorView()
  return self.actorView
end

function NewComeBackTaskView:Refresh()
end

function NewComeBackTaskItemBox_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("NewComeBackTask"):tableCellAtIndex(tableView, idx)
end

function NewComeBackTaskItemBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewComeBackTask"):numberOfCellsInTableView(tableView)
end

function NewComeBackTaskItemBox_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("NewComeBackTask"):tableCellSizeForIndex(tableView, idx)
end

function NewComeBackTaskItemBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("NewComeBackTask"):tableCellWillRecycle(tableView, cell)
end

function NewComeBackTaskView:UpdateListView()
  local listDef = self.define.TaskListDef
  self.TaskList:initData(listDef.list_width, listDef.list_height, listDef.cell_cols, listDef.cell_rows, true)
  self.TaskList:setCurOffsetY(0)
end

function NewComeBackTaskView:TaskList_ResetCellItemData(item, index, missionsInfo, missionIndex)
  if item == nil or missionIndex == nil or missionIndex[index] == nil then
    return
  end
  local missionIndexInfo = missionIndex[index]
  local task = missionIndexInfo.mission
  local taskInfo = missionIndexInfo.info
  item:SetClientID(index)
  local node = {}
  node.index = index
  node.item = item
  node.TaskName = self:GetChild("TaskName", item)
  node.Time = self:GetChild("Time", item)
  node.BtnReceive = self:GetChild("Receive", item)
  node.BtnForward = self:GetChild("Forward", item)
  node.BtnDisable = self:GetChild("Disable", item)
  node.ItemBtn = self:GetChild("ItemBtn", item)
  node.IconFrame = self:GetChild("ItemBtnIconFrame", item)
  node.Icon = self:GetChild("ItemBtnIcon", item)
  node.BtnDisable = self:GetChild("Disable", item)
  node.Nums = self:GetChild("ItemBtnNums", item)
  node.BtnDisable:SetGray(true)
  node.BtnReceive:SetClientID(index)
  node.BtnForward:SetClientID(index)
  node.ItemBtn:SetClientID(index)
  node.BtnReceive:Hide()
  node.BtnForward:Hide()
  node.BtnDisable:Hide()
  if taskInfo.status == 0 then
    node.BtnForward:Show()
    standReportEvent(14, "RETURN_ADVENTURE", "GoButton", "view", {
      standby1 = missionIndexInfo.key
    })
  elseif taskInfo.status == 1 then
    node.BtnReceive:Show()
    standReportEvent(14, "RETURN_ADVENTURE", "GetButton", "view", {
      standby1 = missionIndexInfo.key
    })
  elseif taskInfo.status == 2 then
    node.BtnDisable:Show()
  end
  self.NewComeBackTaskItems[index] = node
  local taskName = task.name
  if task.event == 2 then
    taskName = taskName .. taskInfo.time .. "s"
  elseif task.event == 9 then
    taskName = taskName .. taskInfo.target .. GetTextByID(502, "\230\172\161")
  end
  taskName = taskName .. "(" .. taskInfo.do_num .. "/" .. taskInfo.target .. ")"
  node.TaskName:SetText(taskName)
  SetItemIcon(node.Icon, taskInfo.id)
  node.Nums:SetText(taskInfo.num)
  local date = os.date("%m.%d")
  if task.every_task_flag == 1 then
    node.Time:SetText(date .. "~" .. date)
  else
    local NewComeBackMissionInfo = GetInst("UserTaskDataManager").NewComeBackMissions
    node.Time:SetText(os.date("%m.%d", NewComeBackMissionInfo.msg.start_time) .. "~" .. os.date("%m.%d", NewComeBackMissionInfo.msg.end_time))
  end
end

function NewComeBackTaskView:setSkinName(ids)
  for index = 1, 2 do
    if index > #ids then
      self.ModelInfoStr[index]:Hide()
      self.ModelInfoBg[index]:Hide()
      return
    end
    local itemDef = DefMgr:getItemDef(ids[index])
    self.ModelInfoStr[index]:Show()
    self.ModelInfoBg[index]:Show()
    self.ModelInfoStr[index]:SetText(itemDef.Name)
  end
end

local function trimUrlFile1(url)
  local ret = url
  local pos = string.find(ret, "?")
  if pos then
    ret = string.sub(ret, 1, pos - 1)
  end
  pos = ns_advert.func.reverseFind(ret, "/")
  if pos then
    ret = string.sub(ret, pos + 1)
  end
  return ret
end

function NewComeBackTaskView:SetFinalRewardPicture(uiName, orginPicUrl)
  _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150  \232\142\183\229\143\150ICON\229\156\176\229\157\1281=", orginPicUrl)
  local WorkshopPicture_url = FilterZeroWidthChar(orginPicUrl)
  _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150  \232\142\183\229\143\150ICON\229\156\176\229\157\1282=", WorkshopPicture_url)
  local saveKey = "NewComebackPicture_cache_" .. uiName .. "_" .. GetClientInfo():getDeviceID()
  local downloadFilePath = g_download_root .. trimUrlFile1(WorkshopPicture_url) .. ".tmp"
  local filePath = g_download_root .. trimUrlFile1(WorkshopPicture_url)
  local existPath = getkv(saveKey)
  local url_md5 = gFunc_getmd5(WorkshopPicture_url)
  if downloadFilePath and gFunc_isFileExist(downloadFilePath) then
    gFunc_deleteStdioFile(downloadFilePath)
  end
  
  local function downloadFinish(bSuccess, _, nHttpCode)
    gFunc_renameStdioPath(downloadFilePath, filePath)
    if nHttpCode == 200 then
      if gFunc_isFileExist(filePath) then
        _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 \229\176\157\232\175\149\232\174\190\231\189\174\229\155\190\231\137\135 filePath=", filePath)
        local picSize = gFunc_getStdioFileSize(filePath)
        if 1024 < picSize then
          _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 \229\176\157\232\175\149\232\174\190\231\189\174\229\155\190\231\137\135 \229\164\167\229\176\143\231\172\166\229\144\136")
          local ui = getglobal(uiName)
          if ui then
            ui:SetTextureHuiresXml("")
            ui:SetTexUV("")
            ui:SetTexture(filePath)
          end
          setkv(saveKey, filePath)
          local existPath = getkv(saveKey)
          _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 existPath=", existPath)
        else
          _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 \229\176\157\232\175\149\232\174\190\231\189\174\229\155\190\231\137\135 \229\164\167\229\176\143\228\184\141\231\172\166\229\144\136")
        end
      else
        _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 \230\150\135\228\187\182\228\184\141\229\173\152\229\156\168")
      end
    else
      _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 nHttpCode=", nHttpCode, ",WorkshopPicture_url=", WorkshopPicture_url)
      gFunc_deleteStdioFile(filePath)
    end
  end
  
  if existPath and gFunc_isStdioFileExist(existPath) then
    _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 \230\150\135\228\187\182\229\183\178\229\173\152\229\156\168 uiname=", uiName, ",downloadFilePath=", downloadFilePath, ",existPath=", existPath)
    if existPath ~= filePath then
      _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 existPath ~= filePath \229\136\160\233\153\164\231\188\147\229\173\152\230\150\135\228\187\182")
      gFunc_deleteStdioFile(existPath)
      ns_http.func.downloadFile(WorkshopPicture_url, downloadFilePath, url_md5, downloadFinish)
    else
      local picSize = gFunc_getStdioFileSize(filePath)
      if 1024 < picSize then
        _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 \230\150\135\228\187\182\229\183\178\229\173\152\229\156\168 \229\164\167\229\176\143\231\172\166\229\144\136")
        if gFunc_isFileExist(filePath) then
          _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 \232\174\190\231\189\174\229\155\190\231\137\135")
          local ui = getglobal(uiName)
          if ui then
            ui:SetTextureHuiresXml("")
            ui:SetTexUV("")
            ui:SetTexture(filePath)
          end
        end
      else
        _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 \230\150\135\228\187\182\229\183\178\229\173\152\229\156\168 \229\164\167\229\176\143\228\184\141\231\172\166\229\144\136 \233\156\128\232\166\129\233\135\141\230\150\176\228\184\139\232\189\189")
        gFunc_deleteStdioFile(filePath)
        ns_http.func.downloadFile(WorkshopPicture_url, downloadFilePath, url_md5, downloadFinish)
      end
    end
  else
    _DebugNewComeBackTask("\229\165\150\229\138\177ICON\230\139\137\229\143\150 \232\175\183\230\177\130\230\139\137\229\143\150")
    local cnt = 0
    for k, v in pairs(ns_http.file_task) do
      cnt = cnt + 1
    end
    ns_http.func.downloadFile(WorkshopPicture_url, downloadFilePath, url_md5, downloadFinish)
  end
end

function NewComeBackTaskView:initSkinMission(task)
  self.ProcessBar:Hide()
  self.ProcessTip:Hide()
  self.RewardBtn:Hide()
  self.RewardBtnGray:Hide()
  self.ForwardRewardBtn:Hide()
  self.ProcessBarProcess:SetWidth(0)
  self:enableSkinSelectBtn()
  if task and task.target_bonus then
    if task.target_bonus[1].status == 2 then
      self:disableSkinSelectBtn()
      self.ForwardRewardBtn:Show()
      standReportEvent(14, "RETURN_ADVENTURE", "DressButton", "view")
    elseif task.target_bonus[1].status == 1 then
      self.RewardBtn:Show()
      standReportEvent(14, "RETURN_ADVENTURE", "GetsuitButton", "view")
    else
      self.ProcessBar:Show()
      self.ProcessTip:Show()
      local i = task.target_bonus[1].do_num / task.target_bonus[1].target * 240
      local c = task.target_bonus[1].do_num .. "/" .. task.target_bonus[1].target
      self.ProcessBarProcess:SetWidth(i)
      self.ProcessBarCurrent:SetText(c)
    end
  end
  local uiFinalRewardBgImgs = {
    {
      unselectImg = "NewComeBackTaskSkin1UnCheckedSkin1UnCheckedBkg",
      selectImg = "NewComeBackTaskSkin1Skin1Bkg",
      un_default = "sel_bead_unselected_1.png",
      default = "sel_head_portrait_1.png"
    },
    {
      unselectImg = "NewComeBackTaskSkin2UnCheckedSkin2UnCheckedBkg",
      selectImg = "NewComeBackTaskSkin2Skin2Bkg",
      un_default = "sel_bead_unselected_2.png",
      default = "sel_head_portrait_2.png"
    },
    {
      unselectImg = "NewComeBackTaskSkin3UnCheckedSkin3UnCheckedBkg",
      selectImg = "NewComeBackTaskSkin3Skin3Bkg",
      un_default = "sel_bead_unselected_3.png",
      default = "sel_head_portrait_3.png"
    }
  }
  for itemIdx, v in ipairs(uiFinalRewardBgImgs) do
    if getglobal(v.unselectImg) then
      getglobal(v.unselectImg):SetTextureHuiresXml("ui/mobile/texture0/comebackv2.xml")
      getglobal(v.unselectImg):SetTexUV(v.un_default)
    else
      _DebugNewComeBackTask("unselectImg not exist")
    end
    if getglobal(v.selectImg) then
      getglobal(v.selectImg):SetTextureHuiresXml("ui/mobile/texture0/comebackv2.xml")
      getglobal(v.selectImg):SetTexUV(v.default)
    else
      _DebugNewComeBackTask("selectImg not exist")
    end
    if task.target_bonus_url and task.target_bonus_url[itemIdx] and 2 == #task.target_bonus_url[itemIdx] then
      threadpool:work(function()
        threadpool:wait(0)
        local picPath1 = task.target_bonus_url[itemIdx][1]
        local uiName1 = v.unselectImg
        self:SetFinalRewardPicture(uiName1, picPath1)
        local picPath2 = task.target_bonus_url[itemIdx][2]
        local uiName2 = v.selectImg
        self:SetFinalRewardPicture(uiName2, picPath2)
      end)
    end
  end
end

function NewComeBackTaskView:enableSkinSelectBtn()
  self.Skin1UnChecked:Enable(false)
  self.Skin2UnChecked:Enable(false)
  self.Skin3UnChecked:Enable(false)
end

function NewComeBackTaskView:disableSkinSelectBtn()
  self.Skin1UnChecked:Disable(false)
  self.Skin2UnChecked:Disable(false)
  self.Skin3UnChecked:Disable(false)
end

function NewComeBackTaskView:setSkinBtns(selectedIdx)
  self.Skin1:Hide()
  self.Skin1UnChecked:Show()
  self.Skin2:Hide()
  self.Skin2UnChecked:Show()
  self.Skin3:Hide()
  self.Skin3UnChecked:Show()
  if selectedIdx == 1 then
    self.Skin1:Show()
    self.Skin1UnChecked:Hide()
  elseif selectedIdx == 2 then
    self.Skin2:Show()
    self.Skin2UnChecked:Hide()
  elseif selectedIdx == 3 then
    self.Skin3:Show()
    self.Skin3UnChecked:Hide()
  end
end

function NewComeBackTaskView:setLongOrShort(isLong)
  local timeStr = getglobal("NewComeBackTaskSkinLabelLabelStr2")
  timeStr:SetText(isLong and GetTextByID(1000178, "\230\176\184\228\185\133") or GetTextByID(50141, "7\229\164\169"))
  local langueIdx = get_game_lang()
  if 0 < langueIdx then
    local tips1 = getglobal("NewComeBackTaskRoleTips1")
    if tips1 then
      tips1:Hide()
    end
    local tips2 = getglobal("NewComeBackTaskRoleTips2")
    if tips2 then
      tips2:Hide()
    end
    local tips = isLong and tips1 or tips2
    if tips then
      tips:Show()
      if langueIdx > #newComebackTexs then
        langueIdx = #newComebackTexs
      end
      tips:SetTextureHuiresXml("ui/mobile/texture0/comebackv2.xml")
      tips:SetTexUV(newComebackTexs[langueIdx].title)
      tips:SetSize(newComebackTexs[langueIdx].width, newComebackTexs[langueIdx].height)
    end
  end
end
