local FullMapDescShareCtrl = Class("FullMapDescShareCtrl", ClassList.UIBaseCtrl)

function FullMapDescShareCtrl:Create(param)
  return ClassList.FullMapDescShareCtrl.new(param)
end

function FullMapDescShareCtrl:Init(param)
end

function FullMapDescShareCtrl:Start()
  self.view:InitView(self.model:GetIncomingParam())
end

function FullMapDescShareCtrl:Refresh()
  local type = self.model:GetIncomingParam().type
  
  local function delayEnd()
    self:Snap(type)
  end
  
  threadpool:delay(0.2, delayEnd)
end

function FullMapDescShareCtrl:Reset()
end

function FullMapDescShareCtrl:FGUIHandleEvent(eventName)
end

function FullMapDescShareCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("FullMapDescShareAutoGen")
end

function FullMapDescShareCtrl:Snap(type)
  Log("FullMapDescShareCtrl:Snap")
  print(type)
  self.buttontype = type
  if GetIWorldConfig():getGameData("fpsbuttom") == 1 then
    self.fpsbutton = true
    DebugMgr:setRenderInfoFPS(true)
  end
  SnapshotForShare:requestSaveSnapshot(1)
  local filepath = "SnapshotForShare" .. ".png"
  if self.buttontype == NewShareMainButtonType.Down or IsAndroidBlockark() then
    local svrtime = AccountManager:getSvrTime()
    filepath = "SnapshotForShare" .. svrtime .. ".png"
  end
  if IsIosPlatform() or Android:IsAndroidChannel() then
    filepath = "./data/" .. filepath
  end
  if gFunc_isStdioFileExist(filepath) then
    gFunc_deleteStdioFile(filepath)
  end
  threadpool:work(function()
    local i = 1
    while i < 10 do
      if SnapshotForShare:isSnapshotFinished() then
        if SnapshotForShare:saveSnapshot(filepath) then
          ShareToDynamic:SetPicName(filepath)
          t_share_data.imgPath = filepath
          self:DealSnapEnd()
          break
        end
        Log("saveSnapshot err")
        ShowGameTips(GetS(3941), 3)
        self:Close()
        break
      end
      threadpool:wait(0.1)
      i = i + 1
    end
  end)
end

function FullMapDescShareCtrl:DealSnapEnd()
  if self.fpsbutton then
    DebugMgr:setRenderInfoFPS(false)
  end
  if self.buttontype == NewShareMainButtonType.Down then
    if IsIosPlatform() or Android:IsAndroidChannel() then
      local snapshotPath = GetClientInfo():getDataDir() .. t_share_data.imgPath
      GetClientInfo():scanImage(snapshotPath)
    end
    if GetClientInfo():isPC() then
      local prefix = GetClientInfo():GetPCDesktopDir() .. "/" .. t_share_data.imgPath
      local pngpath = GetClientInfo():getDataDir() .. "/" .. t_share_data.imgPath
      local sourcefile = io.open(pngpath, "rb")
      local ff = io.open(prefix, "wb")
      print("FullMapDescShareCtrl:DealSnapEnd1")
      print(prefix)
      print(pngpath)
      if ff and sourcefile then
        ff:write(sourcefile:read("*all"))
        ff:close()
        sourcefile:close()
        os.remove(pngpath)
      end
    end
    ShowGameTips(GetS(3940), 3)
    self:Close()
  elseif self.buttontype == NewShareMainButtonType.FxDt then
    self:FxDtSnapEnd()
  end
end

function FullMapDescShareCtrl:FxDtSnapEnd()
  ShareToDynamic:Init()
  getglobal("DynamicPublishFrame"):Show()
  if t_share_data.text and t_share_data.text ~= "" then
    getglobal("DynamicPublishFrameTextEdit"):SetText(t_share_data.text)
    getglobal("DynamicPublishFrameEditDefaultTxt"):Hide()
  end
  if GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx") then
    GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx"):ShareSuccess()
  end
  if GetInst("MiniUIManager"):GetCtrl("ExitGameMenu") then
    GetInst("MiniUIManager"):GetCtrl("ExitGameMenu"):ShareSuccess()
  end
  self:Close()
end

return FullMapDescShareCtrl
