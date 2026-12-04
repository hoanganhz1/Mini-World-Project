local FullMapAndMiniBeansShareCtrl = Class("FullMapAndMiniBeansShareCtrl", ClassList.UIBaseCtrl)

function FullMapAndMiniBeansShareCtrl:Create(param)
  return ClassList.FullMapAndMiniBeansShareCtrl.new(param)
end

function FullMapAndMiniBeansShareCtrl:Init(param)
end

function FullMapAndMiniBeansShareCtrl:Start()
  self.view:InitView(self.model:GetIncomingParam())
end

function FullMapAndMiniBeansShareCtrl:Refresh()
  local type = self.model:GetIncomingParam().type
  if self.model:GetIncomingParam().shareType == MapShareType.Map then
    local function delayEnd()
      self:Snap(type)
    end
    
    threadpool:delay(0.2, delayEnd)
  else
    self:Snap(type)
  end
end

function FullMapAndMiniBeansShareCtrl:Reset()
end

function FullMapAndMiniBeansShareCtrl:FGUIHandleEvent(eventName)
end

function FullMapAndMiniBeansShareCtrl:Close()
  if self.model:GetIncomingParam().shareType == MapShareType.Map then
  end
  GetInst("MiniUIManager"):CloseUI("FullMapAndMiniBeansShareAutoGen")
end

function FullMapAndMiniBeansShareCtrl:Snap(type)
  self.buttontype = type
  if IsInHomeLandMap() then
    getglobal("HomeChatContentFrame"):Hide()
  elseif self.model:GetIncomingParam().shareType == MapShareType.Map then
    getglobal("ChatContentFrame"):Hide()
  end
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
  if not GetClientInfo():isPC() or Android:IsAndroidChannel() then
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
        break
      end
      threadpool:wait(0.1)
      i = i + 1
    end
  end)
end

function FullMapAndMiniBeansShareCtrl:DealSnapEnd()
  if self.fpsbutton then
    DebugMgr:setRenderInfoFPS(false)
  end
  if self.buttontype == NewShareMainButtonType.Down then
    if IsIosPlatform() or Android:IsAndroidChannel() then
      local snapshotPath = GetClientInfo():getDataDir() .. t_share_data.imgPath
      GetClientInfo():scanImage(snapshotPath)
      ShowGameTips(GetS(3940), 3)
    end
    if GetClientInfo():isPC() then
      local prefix = GetClientInfo():GetPCDesktopDir() .. "/" .. t_share_data.imgPath
      local pngpath = GetClientInfo():getDataDir() .. "/" .. t_share_data.imgPath
      local sourcefile = io.open(pngpath, "rb")
      local ff = io.open(prefix, "wb")
      if ff and sourcefile then
        ff:write(sourcefile:read("*all"))
        ff:close()
        sourcefile:close()
        os.remove(pngpath)
      end
      ShowGameTips(GetS(3940), 3)
    end
    self:Close()
  elseif self.buttontype == NewShareMainButtonType.FxDt then
    self:FxDtSnapEnd()
  end
end

function FullMapAndMiniBeansShareCtrl:FxDtSnapEnd()
  ShareToDynamic:Init()
  getglobal("DynamicPublishFrame"):Show()
  if t_share_data.text and t_share_data.text ~= "" then
    getglobal("DynamicPublishFrameTextEdit"):SetText(t_share_data.text)
    getglobal("DynamicPublishFrameEditDefaultTxt"):Hide()
  end
  self:Close()
end
