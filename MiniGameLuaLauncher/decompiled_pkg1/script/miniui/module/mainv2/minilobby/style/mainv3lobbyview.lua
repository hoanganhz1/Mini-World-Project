local MainV3LobbyView = Class("MainV3LobbyView", ClassList.MainV2LobbyView)

local function _DebugLobbyLog(...)
  DebugV2LobbyLog("MainV3LobbyView", ...)
end

local MultiLangStyle = {
  MoreGame = {
    txt_size = {default = 28, en = 24}
  }
}

function MainV3LobbyView:init(_params)
  _DebugLobbyLog("[init]")
  self.modelDefine = {
    Survival = {zIndex = -3800},
    MultiPlayer = {zIndex = -3200}
  }
  self.super.init(self, _params)
  self:setEnterenceByCfg()
  local node = self.rootNode:getChildByPath("top_zhanwei")
  if node then
    if GetClientInfo():isPC() then
      node:setVisible(false)
    else
      node:setVisible(false)
    end
  end
end

function MainV3LobbyView:setEnterenceByCfg()
  local moduleList = {}
  local btnSocialHall = self:getBtn(G_V2LobbyConstants.EUIType.SocialHall)
  moduleList[G_V2LobbyConstants.EUIType.SocialHall] = {
    moduleName = GameEnum.EnterModule.Homeland,
    TextObj = btnSocialHall:getChildByPath("text"),
    ImageObj = btnSocialHall:getChildByPath("loader")
  }
  for key, moduleV in pairs(moduleList) do
    local csvCfg = GetInst("CsvEnterManager"):GetEnterFitCfg(moduleV.moduleName)
    if csvCfg then
      local enterStrID = csvCfg.String
      moduleV.TextObj:setText(GetS(enterStrID))
      GetInst("CsvEnterManager"):SetEnterObjTexture(moduleV.ImageObj, moduleV.moduleName)
      if moduleV.moduleName == GameEnum.EnterModule.Homeland then
        g_HaveSocialHallEnter = true
      end
    end
  end
end

function MainV3LobbyView:onEnterView()
  self:updatePlayerProperty()
  self.super.onEnterView(self)
end

function MainV3LobbyView:load3dModel(uiType, picPath)
  if not MainLobbyMgr:IsLobbyValid() then
    _DebugLobbyLog("\232\174\190\231\189\174\230\168\161\229\158\139\233\148\153\232\175\175 \233\166\150\233\161\181\230\156\170\229\177\149\231\164\186 uiType=", uiType)
    return
  end
  local btn = self:getBtn(uiType)
  if btn then
    local loader = btn:getChildByPath("loader3d")
    if loader then
      if not picPath then
        local attr = self.owner:getUIAttribute(uiType)
        if attr then
          picPath = attr and attr.modelPath
        end
      end
      if picPath then
        _DebugLobbyLog("\232\174\190\231\189\174\230\168\161\229\158\139 uiType=", uiType, ",picPath=", picPath)
        local modelDefine = self.modelDefine[uiType]
        local actorView = loader:getOrInitModelView()
        actorView:setBackground(picPath)
        actorView:setCameraWidthFov(30)
        actorView:setCameraLookAt(0, 0, modelDefine and modelDefine.zIndex or 3200, 0, 200, 0)
        actorView:setActorPosition(-220, -1000, 0)
      else
        _DebugLobbyLog("\232\174\190\231\189\174\230\168\161\229\158\139\233\148\153\232\175\175-\232\183\175\229\190\132\228\184\186\231\169\186 uiType=", uiType)
      end
    else
      _DebugLobbyLog("\232\174\190\231\189\174\230\168\161\229\158\139\233\148\153\232\175\175-\231\188\186\229\176\145loader uiType=", uiType)
    end
  else
    _DebugLobbyLog("\232\174\190\231\189\174\230\168\161\229\158\139\233\148\153\232\175\175 \230\140\137\233\146\174\228\184\141\229\173\152\229\156\168 uiType=", uiType)
  end
end

function MainV3LobbyView:loadBtnRemotePic(uiType, url)
  if not MainLobbyMgr:IsLobbyValid() then
    _DebugLobbyLog("\232\174\190\231\189\174\232\191\156\231\168\139\229\155\190\231\137\135\233\148\153\232\175\175 \233\166\150\233\161\181\230\156\170\229\177\149\231\164\186 uiType=", uiType)
    return
  end
  local attribute = self.owner:getUIAttribute(uiType)
  if not attribute then
    _DebugLobbyLog("\232\174\190\231\189\174\232\191\156\231\168\139\229\155\190\231\137\135-\233\148\153\232\175\175 \229\177\158\230\128\167\230\156\170\229\138\160\232\189\189 uiType=", uiType)
    return
  end
  _DebugLobbyLog("\232\174\190\231\189\174\232\191\156\231\168\139\229\155\190\231\137\135-\229\188\128\229\167\139 uiType=", uiType)
  local remotePicPath = url or attribute.getRemotePicPath and attribute.getRemotePicPath()
  if not remotePicPath or type(remotePicPath) ~= "string" or remotePicPath == "" then
    _DebugLobbyLog("\232\174\190\231\189\174\232\191\156\231\168\139\229\155\190\231\137\135-\233\133\141\231\189\174\230\156\137\232\175\175 remotePicPath=", remotePicPath)
    return
  end
  local downloadFilePath = g_download_root .. ns_advert.func.trimUrlFile(remotePicPath) .. ".tmp"
  local filePath = g_download_root .. ns_advert.func.trimUrlFile(remotePicPath)
  local existPath = getkv(attribute.remotePicKey, nil, 0)
  _DebugLobbyLog("\232\174\190\231\189\174\232\191\156\231\168\139\229\155\190\231\137\135-uiType=", uiType, ",filePath=", filePath, ",remotePicPath=", remotePicPath)
  GetInst("CleanCacheService"):addIgnoreFilePath(filePath)
  if downloadFilePath and gFunc_isFileExist(downloadFilePath) then
    gFunc_deleteStdioFile(downloadFilePath)
  end
  
  local function setDynamicPic(uiType, picPath)
    if not MainLobbyMgr:IsLobbyValid() then
      return
    end
    local ui = MainLobbyMgr:GetLobbyUI()
    if not ui then
      return
    end
    ui:getView():loadBtnPic(uiType, picPath)
  end
  
  local userData = {
    uiType = uiType,
    downloadPath = downloadFilePath,
    filePath = filePath,
    remotePicKey = attribute.remotePicKey
  }
  
  local function downloadFinish(_unuse1, _unuse2, _userData)
    _userData = _userData or userData
    if not _userData then
      return
    end
    local downloadFilePath = _userData.downloadFilePath
    if nil == downloadFilePath or type(downloadFilePath) ~= "string" or downloadFilePath == "" then
      return
    end
    local filePath = _userData.filePath
    if nil == filePath or type(filePath) ~= "string" or filePath == "" then
      return
    end
    _DebugLobbyLog("\232\174\190\231\189\174\232\191\156\231\168\139\229\155\190\231\137\135-\228\184\139\232\189\189\229\174\140\230\136\144 userData=", _userData.uiType, ",")
    gFunc_renameStdioPath(downloadFilePath, filePath)
    GetInst("CleanCacheService"):removeIgnoreFilePath(downloadFilePath)
    setDynamicPic(_userData.uiType, filePath)
    setkv(_userData.remotePicKey, filePath, nil, 0)
  end
  
  if existPath and gFunc_isStdioFileExist(existPath) then
    if existPath ~= filePath then
      gFunc_deleteStdioFile(existPath)
      ns_http.func.downloadPng(remotePicPath, downloadFilePath, nil, nil, downloadFinish, userData)
    else
      local picSize = gFunc_getStdioFileSize(filePath)
      if 1024 < picSize then
        _DebugLobbyLog("\232\174\190\231\189\174\232\191\156\231\168\139\229\155\190\231\137\135-\228\189\191\231\148\168\231\188\147\229\173\152\231\154\132 uiType", uiType)
        setDynamicPic(uiType, filePath)
      else
        gFunc_deleteStdioFile(filePath)
        ns_http.func.downloadPng(remotePicPath, downloadFilePath, nil, nil, downloadFinish, userData)
      end
    end
  else
    ns_http.func.downloadPng(remotePicPath, downloadFilePath, nil, nil, downloadFinish, userData)
  end
end

function MainV3LobbyView:adaptScreen()
  local TAG = "[adaptScreen]v3-"
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(root, Size_RelationType)
  local screenEdgeOffset = UIFrameMgr:GetScreenEdge() or 0
  _DebugLobbyLog(TAG .. "screenEdgeOffset1=", screenEdgeOffset)
  if 100 < screenEdgeOffset then
    screenEdgeOffset = screenEdgeOffset - 35
  elseif screenEdgeOffset < -100 then
    screenEdgeOffset = screenEdgeOffset + 35
  end
  _DebugLobbyLog(TAG .. "screenEdgeOffset2=", screenEdgeOffset)
  if 0 < screenEdgeOffset then
    local offset = screenEdgeOffset
    local img_profile_framebg = self.comp_profile:getChildByPath("img_bg")
    local initSize = img_profile_framebg:getInitSize()
    _DebugLobbyLog(TAG .. "initSize1=", initSize.width)
    if img_profile_framebg then
      img_profile_framebg:setWidth(initSize.width + screenEdgeOffset)
    end
    local pos_profile_iconbg = self.comp_profile:getPosition()
    _DebugLobbyLog(TAG .. "pos_profile_iconbg1 pos x=", pos_profile_iconbg.x, ",y=", pos_profile_iconbg.y)
    self.comp_profile:setX(pos_profile_iconbg.x + screenEdgeOffset)
    screenEdgeOffset = -screenEdgeOffset
  end
  if screenEdgeOffset < 0 then
    local group_righttop = self.rootNode:getChildByPath("zhanwei1")
    if group_righttop then
      group_righttop:setX(group_righttop:getX() + screenEdgeOffset)
    end
    local group_main = self.rootNode:getChildByPath("group_main")
    if group_main then
      group_main:setX(group_main:getX() + screenEdgeOffset)
    end
    local group_bottom = self.rootNode:getChildByPath("zhanwei2")
    if group_bottom then
      group_bottom:setX(group_bottom:getX() + screenEdgeOffset)
    end
  end
end

function MainV3LobbyView:setNickName(name)
  self.super.setNickName(self, name, 340, 0.7)
end

function MainV3LobbyView:ShowDownloadAnim(showAnim)
end
