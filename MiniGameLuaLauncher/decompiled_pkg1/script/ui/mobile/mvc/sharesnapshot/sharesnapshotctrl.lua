local ShareSnapShotCtrl = Class("ShareSnapShotCtrl", ClassList.UIBaseCtrl)

function ShareSnapShotCtrl:Create(param)
  return ClassList.ShareSnapShotCtrl.new(param)
end

function ShareSnapShotCtrl:Init(param)
end

function ShareSnapShotCtrl:Start()
end

function ShareSnapShotCtrl:GetSnapShotFileName()
  local dir = "data/snapshot_tmp/"
  if not gFunc_isStdioDirExist(dir) then
    gFunc_makeStdioDir(dir)
  end
  local filepath = dir .. "systemScreenSnapshot" .. tostring(AccountManager:getUin()) .. "_ScreenShot.png"
  return filepath
end

function ShareSnapShotCtrl:UpdatePlatformIcon()
  self.qqPlatFormName = {
    "fx_wx",
    "fx_pyq",
    "fx_qq",
    "fx_qqkj"
  }
  self.normalPlatFormName = {
    "fx_wx",
    "fx_pyq",
    "fx_qq",
    "fx_qqkj"
  }
  local iconName = {
    "icon_map_share_weichat",
    "icon_map_share_penyouquan",
    "icon_map_share_qq",
    "icon_map_share_qzone"
  }
  for i = 1, 4 do
    getglobal("ShareSnapShotShareOptionShareBtn" .. i .. "Normal"):SetTexUV(iconName[i])
    getglobal("ShareSnapShotShareOptionShareBtn" .. i .. "PushedBG"):SetTexUV(iconName[i])
    getglobal("ShareSnapShotShareOptionShareBtn" .. i):Show()
  end
end

function ShareSnapShotCtrl:Refresh()
  ShareOnOptionMenuFrame_updateShareFrame()
  self:UpdatePlatformIcon()
  getglobal("ShareSnapShotShareOption"):Show()
  getglobal("ShareSnapShotWaterMark"):Hide()
  standReportEvent("9704", "SCREENSHOTSHARE", "", "view")
  threadpool:work(function()
    threadpool:wait(5)
    GetInst("UIManager"):Close(self.define.uiName)
  end)
  getglobal("ShareSnapShotWaterMarkQRCode"):Hide()
  getglobal("ShareSnapShotWaterMarkDesc1"):Hide()
end

function ShareSnapShotCtrl:Reset()
end

function ShareSnapShotCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ShareSnapShotCtrl:SelectType(chooseType)
end

function ShareSnapShotCtrl:TypeBtnClicked()
  local id = this:GetClientID()
  getglobal("ShareSnapShotShareOption"):Hide()
  getglobal("ShareSnapShotWaterMark"):Show()
  SnapshotForShare:requestSaveSnapshot(1)
  local url = ClientUrl:GetUrlString("HttpCreateBoard", "") .. "type=m&i="
  local platformName = ""
  platformName = self.normalPlatFormName[id]
  SetShareData(self:GetSnapShotFileName(), url, "\230\136\170\229\155\190\230\136\144\229\138\159", "\230\136\170\229\155\190\230\136\144\229\138\159")
  threadpool:work(function()
    local i = 1
    while i < 10 do
      if SnapshotForShare:isSnapshotFinished() then
        local filepath = self:GetSnapShotFileName()
        local snapshotPath = GetClientInfo():getDataDir() .. filepath
        if SnapshotForShare:saveSnapshot(filepath) then
          if isUseNewShare() then
            SdkManager:startMiniwShare(platformName, snapshotPath, "", t_share_data.title, t_share_data.text)
          else
            SdkManager:startOnlineShare(platformName, snapshotPath, "", t_share_data.title, t_share_data.text)
          end
        end
        self:CloseBtnClicked()
        return
      end
      i = i + 1
      threadpool:wait(0.1)
    end
  end)
  local btn = {
    "WechatButton",
    "MomentsButton",
    "QQButton",
    "ZoneButton"
  }
  standReportEvent("9704", "SCREENSHOTSHARE", btn[id], "click")
end

function ShareSnapShotCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  standReportEvent("9704", "SCREENSHOTSHARE", "CloseButton", "click")
end
