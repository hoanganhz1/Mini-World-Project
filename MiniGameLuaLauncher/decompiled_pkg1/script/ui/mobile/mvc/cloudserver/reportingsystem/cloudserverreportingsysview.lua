local CloudServerReportingSysView = Class("CloudServerReportingSysView", ClassList.UIBaseView)

function CloudServerReportingSysView:Create(param)
  return ClassList.CloudServerReportingSysView.new(param)
end

function CloudServerReportingSysView:Init()
  self.constItemNum = 9
  self.closeBtn = getglobal("CloudServerReportingSysCloseBtn")
  for i = 1, self.constItemNum do
    self["reportingSysTickedBtn" .. i] = getglobal("CloudServerReportingSysTickedBtn" .. i)
    self["reportingSysTickedBtn" .. i .. "Tick"] = getglobal("CloudServerReportingSysTickedBtn" .. i .. "Tick")
    self["reportingSysTickedBtn" .. i .. "Name"] = getglobal("CloudServerReportingSysTickedBtn" .. i .. "Name")
    self["reportingSysTickedBtn" .. i .. "Content"] = getglobal("CloudServerReportingSysTickedBtn" .. i .. "Content")
  end
  self.dialogChenDi = getglobal("CloudServerReportingSysChenDi")
  self.title2 = getglobal("CloudServerReportingSysTitle2")
  self.content = getglobal("CloudServerReportingSysContent")
  self.contextBg = getglobal("CloudServerReportingSysContentContentBkg")
  self.contextEdit = getglobal("CloudServerReportingSysContentContextEdit")
  self.contextEditHint = getglobal("CloudServerReportingSysContentContextEditHint")
  self.imageUploadFrame = getglobal("CloudServerReportingSysContentImageUploadFrame")
  self.roomScreenShotImage = getglobal("CloudServerReportingSysContentImageUploadFrameShotBtnTransparentBkg")
  self.cancelBtn = getglobal("CloudServerReportingSysCancelBtn")
  self.submitBtn = getglobal("CloudServerReportingSysSubmitBtn")
  self.zoomInFrame = getglobal("CloudServerReportingSysZoomInFrame")
  self.zoomInTexture = getglobal("CloudServerReportingSysZoomInFrameHideBtnTexture")
end

function CloudServerReportingSysView:Context_OnFocusGained()
  self.contextEditHint:Hide()
end

function CloudServerReportingSysView:Context_OnTabPressed()
  self.contextEditHint:Hide()
end

function CloudServerReportingSysView:RefreshContextEditRef()
  self.contextEdit:SetText("")
  self.contextEditHint:Show()
end

function CloudServerReportingSysView:Refresh()
end

function CloudServerReportingSysView:GetReportItemDef(tid)
  if not tid or tid == 0 then
    return nil
  end
  for k, v in pairs(self.define.ReportDef) do
    if v.tid == tid then
      return v.content
    end
  end
  return nil
end

function CloudServerReportingSysView:visibleBtnTick(btnId, visible)
  if not btnId or btnId < 0 or btnId > self.constItemNum then
    return
  end
  if not self["reportingSysTickedBtn" .. btnId .. "Tick"] then
    return
  end
  if visible then
    self["reportingSysTickedBtn" .. btnId .. "Tick"]:Show()
  else
    self["reportingSysTickedBtn" .. btnId .. "Tick"]:Hide()
  end
end

function CloudServerReportingSysView:GetReportContentText()
  return self.contextEdit:GetText()
end

function CloudServerReportingSysView:showReportingView(tid, title, showScreenShot, snapShotPath)
  if not tid or tid < 0 then
    return
  end
  title = title or GetS(10517)
  showScreenShot = showScreenShot or false
  if tid == self.define.ReportCode.CloudServerRoomTID and showScreenShot and if_open_rent_server_room_report_thumb() then
    self.imageUploadFrame:Hide()
    self.content:SetWidth(562)
    self.contextBg:SetWidth(562)
    self.contextEdit:SetWidth(516)
    if snapShotPath and snapShotPath ~= "" and gFunc_isFileExist(snapShotPath) then
      self:ShowScreenShot(snapShotPath)
    end
  else
    self.imageUploadFrame:Hide()
    self.content:SetWidth(880)
    self.contextBg:SetWidth(880)
    self.contextEdit:SetWidth(834)
  end
  self.title2:SetText(title)
  local itemTab = self:GetReportItemDef(tid) or {}
  local cnum = #itemTab
  local itemHeight = 50
  for i = 1, self.constItemNum do
    self["reportingSysTickedBtn" .. i .. "Name"]:Hide()
    if i <= cnum then
      self["reportingSysTickedBtn" .. i .. "Content"]:SetText(GetS(itemTab[i].stringid))
      self["reportingSysTickedBtn" .. i]:Show()
    else
      self["reportingSysTickedBtn" .. i]:Hide()
    end
  end
  local totalItemsHight = itemHeight * math.min(3, cnum)
  local diHight = 375 + totalItemsHight
  self.dialogChenDi:SetHeight(diHight)
  local offY = 110 + totalItemsHight
  self.content:SetPoint("topleft", "CloudServerReportingSysChenDi", "topleft", 93, offY)
end

function CloudServerReportingSysView:ShowScreenShot(snapshotPath)
  if not snapshotPath or not gFunc_isFileExist(snapshotPath) then
    return
  end
  self.roomScreenShotImage:ReleaseTexture(snapshotPath)
  self.roomScreenShotImage:SetTexture(snapshotPath)
end

function CloudServerReportingSysView:ShowZoomInFrame()
  local huires = self.roomScreenShotImage:GetTextureHuires()
  if huires then
    self.zoomInTexture:SetTextureHuires(huires)
    self.zoomInFrame:Show()
  else
    huires = Snapshot:getSnapshotTexture(CurWorld:getOWID())
    if huires then
      self.zoomInTexture:SetTextureHuires(huires)
      self.zoomInFrame:Show()
    end
  end
end

function CloudServerReportingSysView:HideZoomInFrame()
  self.zoomInFrame:Hide()
end

function CloudServerReportingSysView:ResetScreenShotImage()
  self.roomScreenShotImage:SetTexture("ui/mobile/texture2/bigtex/img_mask_white.png")
end

function CloudServerReportingSysView:Reset()
  self:RefreshContextEditRef()
  self:ResetScreenShotImage()
  self:HideZoomInFrame()
  for i = 1, 9 do
    self:visibleBtnTick(i, false)
  end
end
