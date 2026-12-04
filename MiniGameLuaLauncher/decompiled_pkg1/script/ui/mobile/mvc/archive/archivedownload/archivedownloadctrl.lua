local ArchiveDownloadCtrl = Class("ArchiveDownloadCtrl", ClassList.UIBaseCtrl)

function ArchiveDownloadCtrl:Create(param)
  return ClassList.ArchiveDownloadCtrl.new(param)
end

function ArchiveDownloadCtrl:Init(param)
end

function ArchiveDownloadCtrl:Start()
end

function ArchiveDownloadCtrl:Refresh()
  self.view.confirmFrame:Hide()
  local param = self.model:GetIncomingParam()
  local owid = param and param.owid
  if owid == nil or owid == "" or owid == 0 then
    GetInst("UIManager"):Close(self.define.uiName)
    return
  end
  self.model:SetCurArchiveMap(nil)
  ReqMapInfo({owid}, function(maps, userdata)
    local map = maps[1]
    if map then
      local buttontype = UpdateFuncBtnDownloadState(self.view.funcBtn, map)
      GetMapThumbnail(map, "ArchiveDownloadPic")
      self.model:SetCurArchiveMap(map)
      if buttontype == DOWNBTN_ENTERWORLD then
        self:FuncBtnClicked()
      end
    else
      GetInst("UIManager"):Close(self.define.uiName)
    end
  end)
end

function ArchiveDownloadCtrl:Reset()
end

function ArchiveDownloadCtrl:FuncBtnClicked()
  if self.model:GetCurArchiveMap() then
    MapFuncBtn_OnClick(getglobal("ArchiveDownloadFuncBtn"), self.model:GetCurArchiveMap())
  end
end

function ArchiveDownloadCtrl:CloseBtnOnClick()
  self.view.confirmFrame:Show()
  if self.model:GetCurArchiveMap() then
    UpdateFuncBtnDownloadState(self.view.confirmFuncBtn, self.model:GetCurArchiveMap())
  end
end

function ArchiveDownloadCtrl:ConfirmRightBtnOnClick()
  self.view.confirmFrame:Hide()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ArchiveDownloadCtrl:ConfirmCloseBtnOnClick()
  self.view.confirmFrame:Hide()
end

function ArchiveDownloadCtrl:DescClick()
end

function ArchiveDownloadFrame_OnLoad()
  this:setUpdateTime(1)
  ArchiveDownloadFrame_AddGameEvent()
end

function ArchiveDownloadFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    ArchiveDownloadFrame_OnEvent()
  end)
end

function ArchiveDownloadFrame_OnEvent()
  if arg1 == "GE_WORLD_CHANGE" then
    local ctrl = GetInst("UIManager"):GetCtrl("ArchiveDownload")
    if ctrl and ctrl.model:GetCurArchiveMap() then
      UpdateFuncBtnDownloadState(ctrl.view.funcBtn, ctrl.model:GetCurArchiveMap())
      if ctrl.view.confirmFrame:IsShown() then
        UpdateFuncBtnDownloadState(ctrl.view.confirmFuncBtn, ctrl.model:GetCurArchiveMap())
      end
    end
  elseif arg1 == "GE_MAP_TRANSFER" then
    local ge = GameEventQue:getCurEvent()
    local type = ge.body.maptransfer.type
    local code = ge.body.maptransfer.code
    if type == 1 then
      if code == -10 then
        ShowGameTips(GetS(3850), 3)
      elseif code < 0 then
        ShowGameTips(GetS(3851), 3)
      end
    end
  end
end
