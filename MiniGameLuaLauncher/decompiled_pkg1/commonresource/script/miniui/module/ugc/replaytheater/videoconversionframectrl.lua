local VideoConversionFrameCtrl = Class("VideoConversionFrameCtrl", ClassList.UIBaseCtrl)

function VideoConversionFrameCtrl:Create(param)
  return ClassList.VideoConversionFrameCtrl.new(param)
end

function VideoConversionFrameCtrl:Init(param)
  self.super:Init(param)
end

function VideoConversionFrameCtrl:Start()
  self.view:InitView()
  self.widgets = self.view.widgets
  self:RegisterEvents()
end

function VideoConversionFrameCtrl:OnShow(worldDesc, isInGame)
  self.view:SetVisible(true)
  self.isInGame = isInGame
  self.worldDesc = worldDesc
  self:Refresh()
end

function VideoConversionFrameCtrl:Refresh()
  self.view:Refresh()
  self.model:Refresh()
  if self.worldDesc then
    local time = 0
    if self.isInGame then
      time = GetRecordPkgManager():getTotalTime() / 1000
    else
      time = GetRecordPkgManager():getRecordLen(self.worldDesc.worldid) / 1000
    end
    local descText = GetS(7584, self.worldDesc.worldname, string.format("%d", time) .. "M", formatTime(time), GetRecordPkgManager():getVedioPath())
    descText = GenerateUBBStr(descText)
    descText = descText .. "\n" .. GetS(7585)
    self.widgets.contentText:setText(descText)
    self.widgets.contentTips:setText("")
  end
  getglobal("ArchiveBox"):setDealMsg(false)
end

function VideoConversionFrameCtrl:Reset()
  self.view:Reset()
  getglobal("ArchiveBox"):setDealMsg(true)
end

function VideoConversionFrameCtrl:onRemove()
  self:UnRegisterEvents()
end

function VideoConversionFrameCtrl:GetEvents()
  local events = {}
  return events
end

function VideoConversionFrameCtrl:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyConfirmBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.OnConfirmBtnClicked then
      self:OnConfirmBtnClicked()
    end
  end)
  self.evKeyCancelBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.cancelBtn, UIEventType_Click, function(obj, context)
    if self.OnCancelBtnClicked then
      self:OnCancelBtnClicked()
    end
  end)
end

function VideoConversionFrameCtrl:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.rfCloseBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyConfirmBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.confirmBtn, self.evKeyConfirmBtnClicked)
    self.evKeyConfirmBtnClicked = nil
  end
  if self.evKeyCancelBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.cancelBtn, self.evKeyCancelBtnClicked)
    self.evKeyCancelBtnClicked = nil
  end
end

function VideoConversionFrameCtrl:OnCloseBtnClicked()
  self.view:SetVisible(false)
  self:Reset()
end

function VideoConversionFrameCtrl:OnConfirmBtnClicked()
  if not self.worldDesc then
    return
  end
  local time = GetRecordPkgManager():getTotalTime() / 1000
  if not self.isInGame then
    time = GetRecordPkgManager():getRecordLen(self.worldDesc.worldid) / 1000
  end
  if GetRecordPkgManager():getLeftSize() > 0 and GetRecordPkgManager():getLeftSize() < 200 + time then
    MessageBox(4, GetS(7505), function(btn)
      if self.isInGame then
        MainMenuBtn_OnClick()
      end
    end)
  elseif not GetRecordPkgManager():isNewRecordVedioExist(self.worldDesc.worldid) then
    if self.isInGame then
      GetClientGameManagerPtr():gotoGame("none")
    end
    RequestEnterWorld(self.worldDesc.worldid, false, function(succeed)
      if succeed then
        GetRecordPkgManager():setEdit(false)
        ShowLoadingFrame()
        HideLobby()
        GetRecordPkgManager():setPreRecord(true)
        getglobal("LoadingFrame"):SetFrameStrataInt(5)
      end
    end)
  else
    ShowGameTips(GetS(7589), 3)
  end
  self:OnCloseBtnClicked()
end

function VideoConversionFrameCtrl:OnCancelBtnClicked()
  self:OnCloseBtnClicked()
end
