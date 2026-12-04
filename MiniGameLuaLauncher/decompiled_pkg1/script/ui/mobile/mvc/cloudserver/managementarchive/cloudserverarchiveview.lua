local CloudServerArchiveView = Class("CloudServerArchiveView", ClassList.UIBaseView)

function CloudServerArchiveView:Create(param)
  return ClassList.CloudServerArchiveView.new(param)
end

function CloudServerArchiveView:Init()
  self.archiveList = getglobal("CloudServerArchiveList")
  self.spacePanel = getglobal("CloudServerArchiveInfo")
  self.operatePanel = getglobal("CloudServerArchiveMapOperate")
  self.curOperatePanel = getglobal("CloudServerArchiveCurMapOperate")
  self.renamePanel = getglobal("CloudServerArchiveRename")
  self.main = getglobal("CloudServerArchive")
  self.downloadBtn = getglobal("CloudServerArchiveMapOperateDownloadBtn")
end

function CloudServerArchiveView:SetArchivePageListState(num)
  if num <= 0 then
    self.archiveList:Hide()
    return
  else
    self.archiveList:Show()
  end
  for i = 1, self.define.archiveCount do
    local archive = self:GetChild("Map" .. i, self.archiveList)
    if i <= num then
      archive:Show()
      local offsetX = self.define.archiveOffsetX
      local offsetY = (self.define.archiveOffsetY + self.define.archiveHeight) * (i - 1)
      archive:SetPoint("top", self.archiveList:GetName() .. "Plane", "top", offsetX, offsetY)
    else
      archive:Hide()
    end
  end
  local planeHeight = (self.define.archiveOffsetY + self.define.archiveHeight) * num
  if planeHeight < self.define.archiveDefaultHeight then
    planeHeight = self.define.archiveDefaultHeight
  end
  local plane = self:GetChild("Plane", self.archiveList)
  plane:SetHeight(planeHeight)
end

function CloudServerArchiveView:SetArchiveInfo(id, data)
  if id == nil or data == nil then
    return
  end
  local archive = self:GetChild("Map" .. id, self.archiveList)
  local ui_name = self:GetChild("Name", archive)
  local ui_typeIcon = self:GetChild("Icon", archive)
  local ui_typeName = self:GetChild("Type", archive)
  local ui_Pic = self:GetChild("HeadIcon", archive)
  local ui_CreateTime = self:GetChild("CreateTime", archive)
  local ui_Size = self:GetChild("Size", archive)
  local ui_Progress = self:GetChild("Progress", archive)
  local ui_Bkg = self:GetChild("Bkg", archive)
  local ui_TagIcon = self:GetChild("HeadTagIcon", archive)
  local ui_TagName = self:GetChild("HeadTagName", archive)
  if id == 1 then
    ui_TagIcon:Show()
    ui_TagName:Show()
  else
    ui_TagIcon:Hide()
    ui_TagName:Hide()
  end
  ui_name:SetText(data.room_name)
  ui_typeName:SetText(data.label)
  ui_Progress:Hide()
  local label = data.label == 0 and 1 or data.label
  SetRoomTag(ui_typeIcon, ui_typeName, label)
  local time = os.date("%Y-%m-%d %H:%M:%S", data.create_time)
  local size = string.format("%0.2f", data.size / 1048576) .. "M"
  if data.isUse then
    ui_CreateTime:SetText(GetS(9645))
    ui_CreateTime:SetTextColor(1, 194, 16)
  else
    ui_CreateTime:SetText(time)
    ui_CreateTime:SetTextColor(101, 116, 118)
  end
  ui_Size:SetText(size)
  ui_Pic:SetTexture(mapservice.thumbnailDefaultTexture)
  if data.thumbnail then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(data.thumbnail)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    ns_http.func.downloadPng(data.thumbnail, thumbnail_, nil, ui_Pic:GetName(), function(name)
      getglobal(name):SetTexture(thumbnail_)
    end)
  end
end

function CloudServerArchiveView:ShowArchiveListData(param, dir)
  print("CloudServerArchiveView:ShowArchiveListData", param, dir)
  if param == nil then
    self.archiveList:Hide()
    self:ShowDiskSpaceInfo()
  else
    self.archiveList:Show()
  end
  local i = 0
  local number = 0
  if dir ~= nil then
    i = i + 1
    self:SetArchiveInfo(i, dir)
  end
  for index = 0, 3 do
    local data = param[index]
    if data ~= nil then
      i = i + 1
      number = number + 1
      self:SetArchiveInfo(i, data)
    end
  end
  local archiveNum = self:GetChild("Count", self.spacePanel)
  archiveNum:SetText(GetS(9703, number, 4))
  self:SetArchivePageListState(i)
end

function CloudServerArchiveView:SetSelectArchive(index)
  if index <= 0 then
    return
  end
  for i = 1, self.define.archiveCount do
    local archive = self:GetChild("Map" .. i, self.archiveList)
    local pic_Check = self:GetChild("Check", archive)
    if index == i then
      pic_Check:Show()
    else
      pic_Check:Hide()
    end
  end
end

function CloudServerArchiveView:ShowDiskSpaceInfo(data)
  local useSpace = data.useSpace or 0
  local totalSpace = data.totalSpace or 538
  local ui_usage = self:GetChild("Usage", self.spacePanel)
  local ui_progress = self:GetChild("DiskSpaceBarVolumeBkg1", self.spacePanel)
  local width = 538 * useSpace / totalSpace
  if 538 < width then
    width = 538
  end
  ui_usage:SetText(GetS(9573, string.format("%dM", useSpace), totalSpace))
  ui_progress:SetWidth(width)
  ui_progress:SetHeight(16)
end

function CloudServerArchiveView:ShowOperatePanel(id)
  local curUI
  if id == 1 then
    self.operatePanel:Hide()
    self.curOperatePanel:Show()
    curUI = self.curOperatePanel
  else
    self.operatePanel:Show()
    self.curOperatePanel:Hide()
    curUI = self.operatePanel
  end
  local ui_bg = self:GetChild("Bg", curUI)
  local ui_archive = self:GetChild("Map" .. id, self.archiveList)
  ui_bg:SetPoint("topright", ui_archive:GetName(), "topright", -60, 23)
end

function CloudServerArchiveView:CloseRenamePanel()
  self.renamePanel:Hide()
end

function CloudServerArchiveView:OpenRenamePanel()
  self.renamePanel:Show()
  local ui_edit = self:GetChild("NameEdit", self.renamePanel)
  ui_edit:SetText("")
end

function CloudServerArchiveView:GetBackupNewName()
  local ui_edit = self:GetChild("NameEdit", self.renamePanel)
  return ui_edit:GetText()
end

function CloudServerArchiveView:SetOperatePanelCheckState(ui_name)
  local ui_names = {
    "CloudServerArchiveCurMapOperateCopyBtn",
    "CloudServerArchiveMapOperateReductionBtn",
    "CloudServerArchiveMapOperateDownloadBtn",
    "CloudServerArchiveMapOperateRenameBtn",
    "CloudServerArchiveMapOperateRenameBtn"
  }
  for k, v in pairs(ui_names) do
    local ui_check = getglobal(v .. "Check")
    if ui_name == v then
      ui_check:Show()
      threadpool:work(function()
        threadpool:wait(1)
        ui_check:Hide()
      end)
    else
      ui_check:Hide()
    end
  end
end

function CloudServerArchiveView:SetProgressText(state, progress, index)
  for i = 1, self.define.archiveCount do
    local archive_temp = self:GetChild("Map" .. i, self.archiveList)
    local ui_Progress_temp = self:GetChild("Progress", archive_temp)
    if i ~= index then
      ui_Progress_temp:Hide()
    end
  end
  if index <= 0 then
    return
  end
  local archive = self:GetChild("Map" .. index, self.archiveList)
  local ui_Progress = self:GetChild("Progress", archive)
  if state == true then
    ui_Progress:Show()
    local progress_text = string.format(GetS(508) .. "%s%%", progress)
    ui_Progress:SetText(progress_text)
  else
    ui_Progress:Hide()
  end
end

function CloudServerArchiveView:SetDownloadMapBtnState(state)
  local icon = self:GetChild("Icon", self.downloadBtn)
  if state then
    icon:SetTexUV("icon_pause_white")
  else
    icon:SetTexUV("icon_download_white")
  end
end
