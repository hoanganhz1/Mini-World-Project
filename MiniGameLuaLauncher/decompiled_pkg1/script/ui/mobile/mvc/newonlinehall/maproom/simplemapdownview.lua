local SimpleMapDownView = Class("SimpleMapDownView", ClassList.UIBaseView)

function SimpleMapDownView:Create(param)
  return ClassList.SimpleMapDownView.new(param)
end

function SimpleMapDownView:Init()
  self.widget = {}
  self.widget.desc = self:GetDeepChild(self.root, "Desc")
  self.widget.retryBtn = self:GetDeepChild(self.root, "RetryBtn")
  self.widget.downloadBtn = self:GetDeepChild(self.root, "DownloadBtn")
  self.widget.continueBtn = self:GetDeepChild(self.root, "ContinueBtn")
  self.widget.pauseBtn = self:GetDeepChild(self.root, "PauseBtn")
  self.widget.createBtn = self:GetDeepChild(self.root, "CreateBtn")
  self.widget.progressBarBkg = self:GetDeepChild(self.root, "ProgressBarBkg")
  self.widget.progressTex = self:GetDeepChild(self.root, "ProgressTex")
  self.widget.sizeText = self:GetDeepChild(self.root, "SizeText")
end

function SimpleMapDownView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function SimpleMapDownView:UpdateDesc(text)
  self.widget.desc:SetText(text or "", 55, 54, 47)
end

function SimpleMapDownView:UpdateBtnState(mapBtnType, mapInfo, isFirst)
  local preIsShow = {
    retryBtn = false,
    downloadBtn = false,
    continueBtn = false,
    pauseBtn = false,
    createBtn = false
  }
  if not isFirst then
    preIsShow.retryBtn = self.widget.retryBtn:IsShown()
    preIsShow.downloadBtn = self.widget.downloadBtn:IsShown()
    preIsShow.continueBtn = self.widget.continueBtn:IsShown()
    preIsShow.pauseBtn = self.widget.pauseBtn:IsShown()
    preIsShow.createBtn = self.widget.createBtn:IsShown()
  end
  self.widget.retryBtn:Hide()
  self.widget.downloadBtn:Hide()
  self.widget.continueBtn:Hide()
  self.widget.pauseBtn:Hide()
  self.widget.createBtn:Hide()
  if mapBtnType == DOWNBTN_DOWNLOAD then
    self.widget.retryBtn:Show()
    self.widget.downloadBtn:Show()
  elseif mapBtnType == DOWNBTN_CONTINUE_DOWNLOAD then
    self.widget.continueBtn:Show()
  elseif mapBtnType == DOWNBTN_PAUSE_DOWNLOAD then
    self.widget.pauseBtn:Show()
  elseif mapBtnType == DOWNBTN_ENTERWORLD then
    self.widget.retryBtn:Show()
    self.widget.createBtn:Show()
  end
  if self.widget.retryBtn:IsShown() and not preIsShow.retryBtn then
    standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Retry", "view")
  end
  if self.widget.downloadBtn:IsShown() and not preIsShow.downloadBtn then
    standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "DownloadMap", "view", {
      cid = tostring(mapInfo.owid)
    })
  end
  if self.widget.continueBtn:IsShown() and not preIsShow.continueBtn then
    standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Continue", "view")
  end
  if self.widget.pauseBtn:IsShown() and not preIsShow.pauseBtn then
    standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Pause", "view")
  end
  if self.widget.createBtn:IsShown() and not preIsShow.createBtn then
    standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "CreatRoom", "view")
  end
end

function SimpleMapDownView:UpdateDownloadProgress(progress)
  if not progress then
    self.widget.progressBarBkg:Hide()
    self.widget.progressTex:Hide()
    self.widget.sizeText:Hide()
  else
    self.widget.progressBarBkg:Show()
    self.widget.progressTex:Show()
    self.widget.progressTex:SetWidth(400 * (progress / 100))
    self.widget.sizeText:Show()
  end
end

function SimpleMapDownView:UpdateSizeText(size, progress)
  size = size / 1024 / 1024
  local hadSize = progress / 100 * size
  hadSize = string.format("%0.2f", hadSize) .. "M"
  progress = string.format("%0.2f", size) .. "M"
  self.widget.sizeText:SetText(hadSize .. "/" .. progress)
end
