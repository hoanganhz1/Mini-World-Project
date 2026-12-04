local HomeLandGuideTaskView = Class("HomeLandGuideTaskView", ClassList.UIBaseView)
local myglobal = _G.mnw_my_global
local getglobal = _G.getglobal
local Cfg = myglobal:GetG("HomeLandGuideTaskCfg")
local UI = {
  RootName = Cfg.ClsName,
  TaskDialog = Cfg.ClsName .. "TaskDialog",
  RewardDialog = Cfg.ClsName .. "RewardDialog",
  TaskInfo = Cfg.ClsName .. "TaskInfo"
}

function HomeLandGuideTaskView:Create(param)
  return myglobal.interface:inherit({
    ClassList.HomeLandGuideTaskView.new(param)
  })
end

function HomeLandGuideTaskView:Init()
end

function HomeLandGuideTaskView:Start()
  myglobal.interface:my_print("HomeLandGuideTaskView:Start..")
  self:__viewInit()
  self.root:setUpdateTime(0.1)
end

function HomeLandGuideTaskView:DoReset()
end

function HomeLandGuideTaskView:SetGuideTaskDialog(t)
  if not t then
    self.dialog.root:Hide()
    return
  end
  local titleTxt = t.title or ""
  local contentTxt = t.content or ""
  self.dialog.root:Show()
  self.dialog.titleTxt:SetText(titleTxt)
  self.dialog.richTxt:SetText(contentTxt, unpack(Cfg.Layout.Dialog.RichTxt.Color))
  myglobal.interface:setUiVisible(self.dialog.Decorate, t.id == 1 or t.id == 18)
end

function HomeLandGuideTaskView:RefreshTaskInfo(task)
  if not task or GetInst("HomeLandGuideTaskManager"):CheckTaskIntroduce(task:getTaskId()) then
    self.taskinfo.root:Hide()
    return
  end
  self.taskinfo.root:Show()
  local titleStr = task:getName() or ""
  local descStr = task:getTaskTitle() or ""
  local total = task:getCompleteTimes() or 0
  local progress = task:getProgressNum() or 0
  if 0 < total then
    descStr = string_trim(descStr)
    if task:getAppearProcess() == 1 then
      descStr = descStr .. "(" .. tostring(progress) .. "/" .. tostring(total) .. ")"
    end
  end
  local rewardList = task:getRewardList() or {}
  self.taskinfo.titleTxt:SetText(titleStr, unpack(Cfg.Layout.TaskInfo.Title.Color))
  self.taskinfo.descTxt:SetText(descStr, unpack(Cfg.Layout.TaskInfo.Desc.Color))
  self.taskinfo.titleTxt:SetSize(Cfg.Layout.TaskInfo.Title.FixedSize.w, Cfg.Layout.TaskInfo.Title.FixedSize.h)
  self.taskinfo.descTxt:SetSize(Cfg.Layout.TaskInfo.Desc.FixedSize.w, Cfg.Layout.TaskInfo.Desc.FixedSize.h)
  local relativeName = ""
  for index, item in ipairs(self.taskinfo.rewardList) do
    item.root:Hide()
  end
  for index, itemData in ipairs(rewardList) do
    local item = self.taskinfo.rewardList[index]
    if item then
      item.root:Show()
      self:__MySetItemIcon(item.icon, itemData)
      item.icon:SetSize(25, 25)
      item.num:SetText(" x" .. tostring(itemData.num))
    end
  end
  myglobal.interface:setUiVisible(self.taskinfo.txt, 0 < #rewardList)
  local offsetToBottom = 18
  local bkgH = 53
  local richTxtFixedSize = Cfg.Layout.TaskInfo.Desc.FixedSize
  local richTxtSize = Cfg.Layout.TaskInfo.Desc.FontSize
  local richTxt = self.taskinfo.descTxt
  local textHeight = richTxt:GetTotalHeight()
  if textHeight == 0 then
    textHeight = richTxtSize
  end
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  if 0 < screenScaleY then
    textHeight = textHeight / screenScaleY
  end
  bkgH = bkgH + textHeight
  richTxt:SetSize(richTxtFixedSize.w, textHeight)
  if 0 < #rewardList then
    local descOffsetToReward = 10
    self.taskinfo.txt:SetPoint("topleft", self.taskinfo.descTxt:GetName(), "bottomleft", 0, descOffsetToReward)
    self.taskinfo.rewardList[1].root:SetPoint("left", self.taskinfo.txt:GetName(), "right", 5, 0)
    if #rewardList <= 3 then
      bkgH = bkgH + 42
    else
      bkgH = bkgH + 73
    end
  end
  bkgH = bkgH + offsetToBottom
  self.taskinfo.bg:SetHeight(bkgH)
  self.taskinfo.MouseArea:SetHeight(bkgH)
end

function HomeLandGuideTaskView:ShowReward(task)
  if not task then
    self.reward.root:Hide()
    return
  end
  local rewardListData = task:getRewardList() or {}
  local len = #rewardListData
  if len < 1 then
    return
  end
  self.reward.root:Show()
  for index, item in ipairs(self.reward.rewardList) do
    item.root:Hide()
  end
  
  local function refreshItem(ui, itemData)
    if ui then
      ui.root:Show()
      if itemData then
        self:__MySetItemIcon(ui.icon, itemData)
        ui.icon:SetSize(64, 64)
        ui.desc:SetText(itemData.desc or "")
        if ui.effect then
          ui.effect:Show()
        end
      end
    end
  end
  
  local RewardCfg = Cfg.Layout.Reward
  local starty = 144
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  self.reward.bg:SetSize(RewardCfg.Bg.Size.w, len <= 3 and RewardCfg.Bg.Size.h or RewardCfg.Bg1.Size.h)
  self.reward.rewardList[1].root:SetPoint("topleft", self.reward.bg:GetName(), "topleft", 100, starty)
  self.reward.rewardList[2].root:SetPoint("topleft", self.reward.bg:GetName(), "topleft", 267, starty)
  self.reward.rewardList[3].root:SetPoint("topleft", self.reward.bg:GetName(), "topleft", 434, starty)
  if len <= 3 then
    if len == 1 then
      self.reward.rewardList[1].root:SetPoint("topleft", self.reward.bg:GetName(), "topleft", 267, starty)
    elseif len == 2 then
      self.reward.rewardList[1].root:SetPoint("topleft", self.reward.bg:GetName(), "topleft", 170, starty)
      self.reward.rewardList[2].root:SetPoint("topleft", self.reward.bg:GetName(), "topleft", 380, starty)
    end
  end
  for index, itemData in ipairs(rewardListData) do
    refreshItem(self.reward.rewardList[index], itemData)
  end
  myglobal.interface:setUiVisible(self.reward.f1, 0 < #rewardListData)
  myglobal.interface:setUiVisible(self.reward.f2, #rewardListData == 0)
end

function HomeLandGuideTaskView:ShowTaskDetail(task)
  if not task then
    self.taskinfoDetail.root:Hide()
    return
  end
  local descStr = task:getTaskDesc() or ""
  descStr = string_trim(descStr) or ""
  local rewardList = task:getRewardList() or {}
  if string.len(descStr) < 1 then
    self.taskinfoDetail.root:Hide()
    return
  end
  self.taskinfoDetail.root:Show()
  local DetailConfig = Cfg.Layout.TaskInfo.Detail
  self.taskinfoDetail.richTxt:SetText(descStr, unpack(DetailConfig.RichTxt.Color))
  for index, item in ipairs(self.taskinfoDetail.rewardList) do
    item.root:Hide()
  end
  for index, itemData in ipairs(rewardList) do
    local item = self.taskinfoDetail.rewardList[index]
    if item then
      item.root:Show()
      self:__MySetItemIcon(item.icon, itemData)
      item.icon:SetSize(28, 28)
      item.desc:SetText(itemData.desc or "")
    end
  end
  myglobal.interface:setUiVisible(self.taskinfoDetail.txt, 0 < #rewardList)
  local offsetToBottom = 20
  local bkgH = 15
  local richTxtFixedSize = DetailConfig.RichTxt.FixedSize
  local richTxtSize = DetailConfig.RichTxt.FontSize
  local richTxt = self.taskinfoDetail.richTxt
  local textHeight = richTxt:GetTotalHeight()
  if textHeight == 0 then
    textHeight = richTxtSize
  end
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  if 0 < screenScaleY then
    textHeight = textHeight / screenScaleY
  end
  bkgH = bkgH + textHeight
  richTxt:SetSize(richTxtFixedSize.w, textHeight)
  if 0 < #rewardList then
    local descOffsetToReward = 28
    self.taskinfoDetail.txt:SetPoint("topleft", self.taskinfoDetail.richTxt:GetName(), "bottomleft", 0, descOffsetToReward)
    self.taskinfoDetail.rewardList[1].root:SetPoint("topleft", self.taskinfoDetail.txt:GetName(), "bottomleft", 0, 17)
    if #rewardList <= 2 then
      bkgH = bkgH + 98
    elseif #rewardList <= 4 then
      bkgH = bkgH + 151
    else
      bkgH = bkgH + 204
    end
  end
  bkgH = bkgH + offsetToBottom
  self.taskinfoDetail.bg1:SetHeight(bkgH)
  self.taskinfoDetail.bg:SetHeight(bkgH + 36)
end

function HomeLandGuideTaskView:IsTaskDetailViewShow()
  return self.taskinfoDetail.root:IsShown()
end

function HomeLandGuideTaskView:RotateRewardLight()
  if self.reward.root and self.reward.root:IsShown() then
    local speed = 5
    self.reward.effectAngle = self.reward.effectAngle + speed
    if self.reward.effectAngle > 360 then
      self.reward.effectAngle = self.reward.effectAngle - 360
    end
    self.reward.effect:SetAngle(self.reward.effectAngle)
  end
end

function HomeLandGuideTaskView:DoTaskDoneEffect()
  self.taskinfo.effectObj:SetSize(200, 200)
  self.taskinfo.effectRoot:Show()
  self.taskinfo.effectObj:SetUVAnimation(100, false)
  GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
end

function HomeLandGuideTaskView:__viewInit()
  self.allUi = myglobal.interface:cacheAllUi(UI)
  self:getUiByName(UI.TaskDialog):Hide()
  self:getUiByName(UI.RewardDialog):Hide()
  self.dialog = {}
  self.dialog.root = self:getUiByName(UI.TaskDialog)
  self.dialog.bg = getglobal(Cfg.ClsName .. "TaskDialogContentBkg")
  self.dialog.bg1 = getglobal(Cfg.ClsName .. "TaskDialogContentBkg1")
  self.dialog.bg2 = getglobal(Cfg.ClsName .. "TaskDialogContentBkg2")
  self.dialog.Decorate = getglobal(Cfg.ClsName .. "TaskDialogContentDecorate")
  self.dialog.richTxt = getglobal(Cfg.ClsName .. "TaskDialogContentRickTxt")
  self.dialog.titleTxt = getglobal(Cfg.ClsName .. "TaskDialogContentTitleTxt")
  self.taskinfo = {}
  self.taskinfo.root = self:getUiByName(UI.TaskInfo)
  self.taskinfo.bg = getglobal(Cfg.ClsName .. "TaskInfoBkg")
  self.taskinfo.txt = getglobal(Cfg.ClsName .. "TaskInfoRewardTxt")
  self.taskinfo.titleTxt = getglobal(Cfg.ClsName .. "TaskInfoTaskTitle")
  self.taskinfo.descTxt = getglobal(Cfg.ClsName .. "TaskInfoTaskDesc")
  self.taskinfo.MouseArea = getglobal(Cfg.ClsName .. "MouseArea")
  self.taskinfo.effectRoot = getglobal(Cfg.ClsName .. "TaskInfoEffect")
  self.taskinfo.effectObj = getglobal(Cfg.ClsName .. "TaskInfoEffectEffect")
  self.taskinfo.rewardList = {}
  for i = 1, Cfg.RewardMax do
    table.insert(self.taskinfo.rewardList, {
      root = getglobal(Cfg.ClsName .. "TaskInfoReward" .. i),
      icon = getglobal(Cfg.ClsName .. "TaskInfoReward" .. i .. "Icon"),
      num = getglobal(Cfg.ClsName .. "TaskInfoReward" .. i .. "Count")
    })
    self.taskinfo.rewardList[i].root:Hide()
  end
  self.taskinfoDetail = {}
  self.taskinfoDetail.root = getglobal(Cfg.ClsName .. "TaskInfoDetail")
  self.taskinfoDetail.bg = getglobal(Cfg.ClsName .. "TaskInfoDetailBkg")
  self.taskinfoDetail.bg1 = getglobal(Cfg.ClsName .. "TaskInfoDetailBkg1")
  self.taskinfoDetail.richTxt = getglobal(Cfg.ClsName .. "TaskInfoDetailDesc")
  self.taskinfoDetail.txt = getglobal(Cfg.ClsName .. "TaskInfoDetailTxt")
  self.taskinfoDetail.richTxt:Show()
  self.taskinfoDetail.rewardList = {}
  for i = 1, Cfg.RewardMax do
    table.insert(self.taskinfoDetail.rewardList, {
      root = getglobal(Cfg.ClsName .. "TaskInfoDetailReward" .. i),
      icon = getglobal(Cfg.ClsName .. "TaskInfoDetailReward" .. i .. "Icon"),
      desc = getglobal(Cfg.ClsName .. "TaskInfoDetailReward" .. i .. "Desc")
    })
    self.taskinfoDetail.rewardList[i].root:Hide()
  end
  self.reward = {}
  self.reward.root = self:getUiByName(UI.RewardDialog)
  self.reward.f1 = getglobal(Cfg.ClsName .. "RewardDialogF1")
  self.reward.f2 = getglobal(Cfg.ClsName .. "RewardDialogF2")
  self.reward.bg = getglobal(Cfg.ClsName .. "RewardDialogF1Bkg")
  self.reward.bg1 = getglobal(Cfg.ClsName .. "RewardDialogF1Bkg1")
  self.reward.patternBkg = getglobal(Cfg.ClsName .. "RewardDialogF1PatternBkg")
  self.reward.closeBtn = getglobal(Cfg.ClsName .. "RewardDialogF1CloseBtn")
  self.reward.title = getglobal(Cfg.ClsName .. "RewardDialogF1Title")
  self.reward.title2 = getglobal(Cfg.ClsName .. "RewardDialogF2Title")
  self.reward.getRewardTxt = getglobal(Cfg.ClsName .. "RewardDialogF1GetRewardTxt")
  self.reward.effect = getglobal(Cfg.ClsName .. "RewardDialogF0Effect")
  self.reward.effectAngle = 0
  local confirmTxt = getglobal(Cfg.ClsName .. "RewardDialogF1ConfirmBtnText")
  confirmTxt:SetText(GetS(969))
  confirmTxt = getglobal(Cfg.ClsName .. "RewardDialogF2ConfirmBtnText")
  confirmTxt:SetText(GetS(969))
  self.reward.rewardList = {}
  for i = 1, Cfg.RewardMax do
    local parentName = Cfg.ClsName .. "RewardDialogF1Item" .. i
    local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName .. "Bkg")
    effect:SetSize(155, 155)
    table.insert(self.reward.rewardList, {
      root = getglobal(parentName),
      effect = effect,
      icon = getglobal(parentName .. "Icon"),
      desc = getglobal(parentName .. "Desc")
    })
    self.reward.rewardList[i].root:Hide()
  end
  self:__reloadScriptFunc()
end

function HomeLandGuideTaskView:__ajustView(bgList, richTxt, richTxtSize, richTxtFixedSize)
  local ajustH = 0
  local textHeight = richTxt:GetTotalHeight()
  if textHeight == 0 then
    textHeight = richTxtSize
  end
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  if 0 < screenScaleY then
    textHeight = textHeight / screenScaleY
  end
  if textHeight > richTxtFixedSize.h then
    ajustH = textHeight - richTxtFixedSize.h
    ajustH = math.max(ajustH, 0)
  end
  richTxt:SetSize(richTxtFixedSize.w, textHeight)
  if type(bgList) == "table" then
    for key, item in pairs(bgList) do
      item[1]:SetSize(item[2].w, item[2].h + ajustH)
    end
  end
end

function HomeLandGuideTaskView:__reloadScriptFunc()
end

function HomeLandGuideTaskView:__MySetItemIcon(uiIcon, itemData)
  if not uiIcon or not itemData then
    return
  end
  if itemData.type == 2 then
    uiIcon:SetTexture("items/minihomecoin.png", true)
    return
  end
  if itemData.type == 777 then
    uiIcon:SetTexture("items/icon_exp2.png", true)
    return
  end
  if itemData.type == 5 then
    SetItemIcon(uiIcon, itemData.id)
    return
  end
end
