local ModsLibPkgInfoEditView = Class("ModsLibPkgInfoEditView", ClassList.UIBaseView)

function ModsLibPkgInfoEditView:Create(param)
  return ClassList.ModsLibPkgInfoEditView.new(param)
end

function ModsLibPkgInfoEditView:Init()
  self.showMapPic = self:GetChild("ShowMapPicture")
  self.camera = self:GetChild("ShowMapCamera")
  self.creat = {}
  self.edit = {}
  self.creatShowMap = self:GetChild("ShowMapCreat")
  self.editShowMap = self:GetChild("ShowMapEditor")
  self.name = self:GetChild("NameEdit")
  self.description = self:GetChild("DescEdit")
  self.editBtn = self:GetChild("Editor")
  self.descMask = self:GetChild("MaskDesc")
  self.commentPanel = self:GetChild("Comment")
  self.commentDetail = self:GetChild("CommentInfoList")
  self.showCommentBtn = self:GetChild("CommentBtnShow")
  self.hideCommentBtn = self:GetChild("CommentBtnHide")
  self.editTips = self:GetChild("EditorTips")
  self.editTipsText = self:GetChild("Text", self.editTips)
  self.editTipsTitle = self:GetChild("EditorNameTitle")
  self.editTipsTitle:SetText(GetS(33114))
  self.creatBtn = self:GetChild("CreatBtn")
  self.saveBtn = self:GetChild("SaveBtn")
  self.importBtn = self:GetChild("ImportBtn")
  self.frameHeight = 85
end

function ModsLibPkgInfoEditView:ShowEditBtn(uin, entertype, isTotal, openedit)
  if entertype == self.define.enterType.edit then
    if uin and uin ~= AccountManager:getUin() then
      self.editBtn:Hide()
      return
    end
    if not isTotal then
      self.editBtn:Hide()
      return
    end
  end
  if openedit and openedit == true then
    SetSwitchBtnState("ModsLibPkgInfoEditEditorBtn", 1)
  else
    SetSwitchBtnState("ModsLibPkgInfoEditEditorBtn", 0)
  end
  self.editBtn:Show()
end

function ModsLibPkgInfoEditView:IsShowCamera(isTotal, enterType, openedit, uin)
  if enterType == self.define.enterType.edit then
    if isTotal and isTotal == true or not openedit and uin ~= AccountManager:getUin() then
      self.camera:Hide()
    else
      self.camera:Show()
    end
  else
    self.camera:Show()
  end
  if not self.canEdit then
    self.camera:Hide()
  end
end

function ModsLibPkgInfoEditView:CreatOrEditFrameByType(enterType, isTotal)
  if enterType then
    if enterType == self.define.enterType.creat then
      self.creatBtn:Show()
      self.creatShowMap:Show()
      self.saveBtn:Hide()
      self.importBtn:Hide()
      self.editShowMap:Hide()
    elseif enterType == self.define.enterType.edit then
      self.creatBtn:Hide()
      self.creatShowMap:Hide()
      if self.canEdit then
        self.saveBtn:Show()
        local isReadOnly = GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit").model:GetIsReadOnly()
        if isReadOnly then
          self.saveBtn:SetGray(true)
        else
          self.saveBtn:SetGray(false)
        end
        self.editShowMap:Show()
      else
        self.saveBtn:Hide()
      end
      if isTotal then
        self.importBtn:Show()
      else
        self.importBtn:Hide()
      end
    end
  end
end

function ModsLibPkgInfoEditView:EditBoxEnableEdit(openedit, enterType, uin)
  if self.canEdit and (openedit and openedit == true or enterType == self.define.enterType.creat or uin == AccountManager:getUin()) then
    self.name:enableEdit(true)
    self.description:enableEdit(true)
    return
  end
  self.name:enableEdit(false)
  self.description:enableEdit(false)
end

function ModsLibPkgInfoEditView:SetModsPkgInfo(enterType, pkgDesc, isTotal)
  local opentype = GetInst("ResourceDataManager"):GetIsFromLobby()
  self.canEdit = opentype == ResourceCenterOpenFrom.FromMap or isTotal
  self:CreatOrEditFrameByType(enterType, isTotal)
  self.commentPanel:Hide()
  local path
  if enterType == self.define.enterType.edit and pkgDesc then
    self.edit.author = self:GetChild("AuthorNameText", self.editShowMap)
    self.edit.time = self:GetChild("Time", self.editShowMap)
    self.edit.apiVersion = self:GetChild("ApiVersionText", self.editShowMap)
    self.edit.size = self:GetChild("PkgRealSize", self.editShowMap)
    self.edit.author:SetText(pkgDesc.author)
    local size = string.format("%.2f", pkgDesc.size / 1024 / 1024)
    if size == "0.00" then
      size = "0.01"
    end
    self.edit.size:SetText(size .. "M")
    local time = tostring(pkgDesc.timeStamp)
    time = os.date("%Y/%m/%d %H:%M:%S", time)
    self.edit.time:SetText(time)
    self.edit.apiVersion:SetText(GetClientInfo():clientVersionToStr(pkgDesc.apiVersion))
    self.name:SetText(pkgDesc.name)
    self.description:SetText(pkgDesc.description)
    path = pkgDesc.rootDir .. "/icon.png_"
  elseif enterType == self.define.enterType.creat then
    self.creat.author = self:GetChild("AuthorName", self.creatShowMap)
    self.creat.nowVersion = self:GetChild("NowRealVersion", self.creatShowMap)
    self.creat.author:SetText(pkgDesc.author)
    self.creat.nowVersion:SetText(GetClientInfo():clientVersionToStr(pkgDesc.nowVersion))
    self.name:SetText(pkgDesc.name)
    self.description:SetText(pkgDesc.description)
    path = pkgDesc.snapshotPath
  end
  if not path or not gFunc_isStdioFileExist(path) then
    path = "ui/mobile/texture0/bigtex/cjk_tydt02.png"
  end
  self.showMapPic:SetTexture(path, true)
end

function ModsLibPkgInfoEditView:RefresfCommentList(commentList)
  if commentList then
    for i = 1, #commentList do
      local frame = self:GetChild(i, self.commentDetail)
      frame:Show()
      if 2 <= i then
        local lastFrame = self.commentDetail .. i - 1
        frame:SetPoint("top", lastFrame, "bottom", 0, 2)
      else
        frame:SetPoint("top", "CommentInfoBoxPlane", "bottom", 0, 2)
      end
      local name = self:GetChild(i .. "Name", frame)
      local headPic = self:GetChild(i .. "Head", frame)
      local time = self:GetChild(i .. "Time", frame)
      local detail = self:GetChild(i .. "Detail", frame)
      name:SetText(commentList[i].name)
      headPic:SetTexUV(commentList[i].head)
      time:SetText(commentList[i].time)
      local ContentText = DefMgr:filterString(commentList[i].detail)
      detail:SetText(ContentText)
      local lineCount = detail:GetTextLines()
      local frameHeight = self.frameHeight
      if 1 < lineCount then
        frameHeight = 85 + 18 * (lineCount - 1)
      end
      frame:SetHeight(frameHeight)
      self:RefreshGradeNumber(i, commentList[i].grades)
    end
  end
end

function ModsLibPkgInfoEditView:RefreshGradeNumber(i, grades)
  for index = 1, 5 do
    local frame = self:GetChild(i .. "Grade" .. index, self.commentDetail)
    if index <= grades then
      frame:SetTexUV("icon_little_praise_h")
    else
      frame:SetTexUV("icon_little_praise_n")
    end
  end
end

function ModsLibPkgInfoEditView:ResetfCommentList(ListMaxNumber)
  for index = 1, ListMaxNumber do
    local frame = self:GetChild(index, self.commentDetail)
    if frame:IsShown() then
      frame:SetHight(self.frameHeight)
      frame:Hide()
    else
      break
    end
  end
  return nil
end

function ModsLibPkgInfoEditView:ShowShotFrame()
  getglobal("ModslibPkgEditorScreenShotFrame"):Show()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    getglobal("ModslibPkgEditorScreenShotFrameContainerViewBtn"):Hide()
  else
    getglobal("ModslibPkgEditorScreenShotFrameContainerViewBtn"):Show()
  end
end

function ModsLibPkgInfoEditView:HideShotFrame()
  getglobal("ModslibPkgEditorScreenShotFrame"):Hide()
end

function ModsLibPkgInfoEditView:CloseFrame()
  frames = {
    self.define.uiName,
    "ModsLib",
    "ModsLibPkgPluginEdit",
    "ResourceCenterPluginPkgMgr",
    "ResourceCenter"
  }
  for idx = 1, #frames do
    if GetInst("UIManager"):GetCtrl(frames[idx], "uiCtrlOpenList") then
      getglobal(frames[idx]):Hide()
      if ClientCurGame and ClientCurGame.setOperateUI then
        ClientCurGame:setOperateUI(false)
      end
    end
  end
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function ModsLibPkgInfoEditView:ShowFrame()
  for idx = 1, #frames do
    if GetInst("UIManager"):GetCtrl(frames[idx], "uiCtrlOpenList") and not getglobal(frames[idx]):IsShown() then
      getglobal(frames[idx]):Show()
      if ClientCurGame and ClientCurGame.setOperateUI then
        ClientCurGame:setOperateUI(true)
      end
    end
  end
end

function ModsLibPkgInfoEditView:HideScreenShotChildFrame()
  getglobal("ModslibPkgEditorScreenShotFrameContainer"):Hide()
end

function ModsLibPkgInfoEditView:ShowScreenShotChildFrame()
  getglobal("ModslibPkgEditorScreenShotFrameContainer"):Show()
end

function ModsLibPkgInfoEditView:ResetSnapshotPic(path)
  self.showMapPic:SetTexture(path, false, false, true)
end

function ModsLibPkgInfoEditView:SetPanelUpdate(updateTime)
  self.commentPanel:setUpdateTime(updateTime)
end

function ModsLibPkgInfoEditView:ShowOpenEditTips()
  self.editTips:Show()
end

function ModsLibPkgInfoEditView:CloseOpenEditTips()
  self.editTips:Hide()
end

function ModsLibPkgInfoEditView:IsShowCommentList()
  if self.showCommentBtn:IsShown() then
    self.showCommentBtn:Hide()
    self.hideCommentBtn:Show()
  else
    self.showCommentBtn:Show()
    self.hideCommentBtn:Hide()
  end
end

function ModsLibPkgInfoEditView:CommentFrame_OnUpdate()
  local posx = self.commentPanel:GetAnchorOffsetX()
  local posy = self.commentPanel:GetAnchorOffsetY()
  local width = self.commentPanel:GetWidth()
  if self.showCommentBtn:IsShown() then
    if 0 < posx then
      posx = posx - 20
      self.commentPanel:SetAnchorOffset(posx, posy)
    end
  elseif posx < width - 42 then
    posx = posx + 20
    self.commentPanel:SetAnchorOffset(posx, posy)
  end
end

function ModsLibPkgInfoEditView:GetModsLibPkgData(enterType)
  local infoList = {}
  infoList.name = self.name:GetText()
  infoList.description = self.description:GetText()
  return infoList
end

function ModsLibPkgInfoEditView:DescMaskShow(show)
  if show then
    self.descMask:Show()
  else
    self.descMask:Hide()
  end
end
