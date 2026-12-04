local GuidenMainCtrl = Class("GuidenMainCtrl", ClassList.UIBaseCtrl)

function GuidenMainCtrl:Create(param)
  return ClassList.GuidenMainCtrl.new(param)
end

function GuidenMainCtrl:Init(param)
  self.super:Init(param)
end

function GuidenMainCtrl:Start()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.rootNode = self.view.root
  local width = scence:getWidth()
  self.rootNode:setWidth(width)
  self.rootNode:addRelation(scence, Size_RelationType)
  self.rootNode:addRelation(scence, Left_Left_RelationType)
  self.rootNode:addRelation(scence, Top_Top_RelationType)
  self.super:Start()
  self.close = self.view.root:getChild("close")
  if not self.rootNode then
    return
  end
  self.close:setVisible(false)
  threadpool:delay(1, function()
    self.close:setVisible(true)
  end)
  self.rootNode:getChild("video"):setWidth(width)
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(5000)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.close, UIEventType_Click, function()
    self:VideoPlayFinshCallBack()
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "MediaPlayerState")
  self.handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, "MediaPlayerState", function(context)
    local param = context:GetParamData()
    if param.state == 3 then
      self:VideoPlayFinshCallBack()
    end
  end)
end

function GuidenMainCtrl:Refresh()
  self.super:Refresh()
  self:PlayVideo()
end

function GuidenMainCtrl:Reset()
  self.super:Reset()
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "MediaPlayerState", self.handler)
  GetMusicManager():SetMusicPause(false)
end

function GuidenMainCtrl:FGUIHandleEvent(eventName)
end

function GuidenMainCtrl:VideoPlayFinshCallBack()
  GetInst("MiniUIManager"):CloseUI("GuidenMainAutoGen")
  if self.model.data.incomingParam.from == "icefield" then
    if self.model.data.incomingParam.callback then
      self.model.data.incomingParam.callback()
    end
  elseif GetInst("MiniUIManager"):IsShown("CreateWorldAutoGen") then
    if GetInst("MiniUIManager"):GetCtrl("CreateWorld") then
      GetInst("MiniUIManager"):GetCtrl("CreateWorld"):__CreateWorldFrameStartBtn_OnClick(self.model.data.incomingParam.callback, self.model.data.incomingParam.userData)
    end
  elseif isAbroadEvn() then
    __CreateWorldFrameStartBtn_OnClick(self.model.data.incomingParam.callback, self.model.data.incomingParam.userData)
  end
end

function GuidenMainCtrl:LoadVideo()
  local begin = os.clock()
  local writePath = "data/video"
  local readPath = "video"
  local readName = "/BeginGuidence.mp4"
  if GetClientInfo():isPC() and not isAbroadEvn() then
    readName = "/BeginGuidence-high.mp4"
  end
  local writeName = "/begin.mp4"
  local writemd5 = "/begin.md"
  local readFullPath = readPath .. readName
  local writeFullPath = writePath .. writeName
  if gFunc_isFileExist(readFullPath) and not gFunc_compareFileMd5(readFullPath, writePath .. writemd5) then
    if not gFunc_isStdioDirExist(writePath) then
      gFunc_makeStdioDir(writePath)
    else
      gFunc_deleteStdioFile(writeFullPath)
    end
    if not gFunc_copyBeginAnim() then
      cclog("caozegang video copy:error")
    end
  end
  cclog(string.format("caozegang move video total time:%.2fms\n", (os.clock() - begin) * 1000))
end

function GuidenMainCtrl:PlayVideo()
  GetMusicManager():SetMusicPause(true)
  self:LoadVideo()
  local url = "data/video/begin.mp4"
  if gFunc_isStdioFileExist(url) then
    self.view:PlayVideo()
  else
    self:VideoPlayFinshCallBack()
  end
end
