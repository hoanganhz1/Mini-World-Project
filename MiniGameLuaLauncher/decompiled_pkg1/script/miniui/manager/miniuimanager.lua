local MiniUIManager = Class("MiniUIManager")
local instance

function MiniUIManager:GetInst()
  if instance == nil then
    instance = ClassList.MiniUIManager.instance()
  end
  return instance
end

function MiniUIManager:Init()
  self.uilist = {}
  self.packageRefrence = {}
  self.skipAutoRemovePkgList = {
    ["miniui/miniworld/ugc_common"] = true,
    ["miniui/miniworld/ugc_visualcode"] = true
  }
  self.popViewStack = {}
  self.adaptscreeninfo = {}
end

function MiniUIManager:AddPackageRefrence(pkgPath, classlua)
  if not classlua then
    return
  end
  if not self.packageRefrence[pkgPath] then
    self.packageRefrence[pkgPath] = {}
  end
  for _, value in ipairs(self.packageRefrence[pkgPath]) do
    if value == classlua then
      return
    end
  end
  table.insert(self.packageRefrence[pkgPath], classlua)
end

function MiniUIManager:RemovePackageRefrence(pkgPath, classlua)
  if not classlua then
    return
  end
  if not self.packageRefrence[pkgPath] then
    return
  end
  for index = #self.packageRefrence[pkgPath], 1, -1 do
    if self.packageRefrence[pkgPath][index] == classlua then
      table.remove(self.packageRefrence[pkgPath], index)
    end
  end
end

function MiniUIManager:CheckForRemovePackage(pkgPath)
  if not pkgPath then
    return
  end
  if self.skipAutoRemovePkgList[pkgPath] then
    return
  end
  if self.packageRefrence[pkgPath] and #self.packageRefrence[pkgPath] == 0 then
    UIPackage:removePackage(pkgPath)
  end
end

function MiniUIManager:removeAllUI()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    return
  end
  for k, v in pairs(self.uilist) do
    if v.code then
      v.code:onRemove()
    end
  end
  self.uilist = {}
  self.adaptscreeninfo = {}
  self.packageRefrence = {}
  root:removeChildren()
  UIPackage:removeAllPackages()
  self:ClearHistory()
end

function MiniUIManager:removeAllUIExceptKeep()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    return
  end
  for k, v in pairs(self.uilist) do
    if v.code and not v.keep_for_remove_all then
      threadpool:work(function()
        v.code:onRemove()
        v.node:removeFromParent()
        self:RemovePackageRefrence(self.uilist[k].pkgName, k)
        self:CheckForRemovePackage(self.uilist[k].pkgName)
        self.uilist[k] = nil
      end)
    end
  end
end

function MiniUIManager:AddPackage(packageList)
  for key, value in pairs(packageList) do
    UIPackage:addPackage(value)
  end
end

local function reloadFile(filePath)
  local temp = {}
  local autoGenPath = ""
  for index, value in pairs(ClassList) do
    local path = value.___classPath___
    if path then
      local str = path:gsub(value.className .. ".lua", "")
      if str == filePath then
        if path:find("AutoGen.lua") then
          autoGenPath = path
        else
          table.insert(temp, path)
        end
      end
    else
      print("MiniUIManager reloadFile path == nil")
    end
  end
  for index, value in ipairs(temp) do
    value = value:gsub("res/", "")
    gFunc_reloadLUA(value)
  end
  if autoGenPath ~= "" then
    autoGenPath = autoGenPath:gsub("res/", "")
    gFunc_reloadLUA(autoGenPath)
  end
end

function MiniUIManager:reloadNewMvc(modelName, packagePath, luaFileName, param)
  local classPath = ClassList[luaFileName].___classPath___
  local preFilePath = classPath:gsub(luaFileName .. ".lua", "")
  local filePath = classPath:gsub("res/", "")
  self:CloseUI(luaFileName)
  local path = packagePath
  UIPackage:removePackage(path)
  UIPackage:removePackage(linkSubprojectName(nil, "/" .. path))
  reloadFile(preFilePath)
  self:OpenUI(modelName, packagePath, luaFileName, param)
end

function MiniUIManager:getReloadIndex(name)
  for index, value in ipairs(self.openViewList) do
    if value[3] == name then
      return index
    end
  end
  return ""
end

function MiniUIManager:refreshModel(index)
  local i = index or #self.openViewList
  if i > #self.openViewList then
    i = #self.openViewList
  end
  _G.reloadIndex = i
  self:reloadNewMvc(unpack(self.openViewList[i]))
  ShowGameTips("\229\136\183\230\150\176 " .. self.openViewList[i][1] .. " \230\168\161\229\157\151\230\136\144\229\138\159,\229\140\133\229\144\141\228\184\186" .. self.openViewList[i][2])
end

function MiniUIManager:addToViewList(name, pkgpath, classlua, param)
  if not self.openViewList then
    self.openViewList = {}
  end
  local temp = {}
  table.insert(temp, name)
  table.insert(temp, pkgpath)
  table.insert(temp, classlua)
  table.insert(temp, param)
  local isExist, tableIndex = false, #self.openViewList + 1
  for index, value in ipairs(self.openViewList) do
    if value[1] == name then
      isExist = true
      tableIndex = index
      break
    end
  end
  if isExist then
    self.openViewList[tableIndex] = temp
  else
    table.insert(self.openViewList, tableIndex, temp)
  end
end

function MiniUIManager:InitUIScene()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  return root
end

function MiniUIManager:OpenUI(...)
  SafeCallFunc(self.__OpenUI, self, ...)
end

function MiniUIManager:__OpenUI(name, pkgpath, classlua, param)
  if not GetInst("UIManager"):CheckUINeedPkg(name) then
    print("[MiniUIManager:OpenUI]not CheckUINeedPkg, name=", name, ",return false")
    return false
  end
  GetInst("LuaRequireMgr"):CheckRequireUIScripts(classlua)
  if GetClientInfo():isPC() then
    self:addToViewList(name, pkgpath, classlua, param)
  end
  local root
  if param and param.rootNode then
    root = param.rootNode
  else
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  if not root then
    print("[MiniUIManager:OpenUI]root is nil, name=", name)
    return
  end
  local visible = root:isVisible()
  if not visible then
    root:setVisible(true)
  end
  if classlua and self.uilist[classlua] then
    if self.uilist[classlua].code then
      self.uilist[classlua].code:init(param)
      if param and param.keep then
        self.uilist[classlua].keep = true
      end
      if param and param.keep_for_remove_all then
        self.uilist[classlua].keep_for_remove_all = true
      end
    end
    self:PopupUI(classlua)
    return
  end
  UIPackage:addPackage(pkgpath)
  local packagename = MiniUIGetPackageNameByPath(pkgpath)
  local node = UIPackage:createObject(packagename, name)
  if not node then
    ShowGameTips(GetS(9262))
    print("[MiniUIManager:OpenUI]LoadPkgRes Failed name=", name, ",pkgpath=", pkgpath, ",packagename=", packagename)
    return
  end
  root:addChild(node)
  node:center(true)
  if classlua and ClassList[classlua] then
    node:setName(classlua)
    local nodecode = ClassList[classlua].new(param)
    self.uilist[node:getName()] = {
      node = node,
      code = nodecode,
      pkgName = pkgpath
    }
    self:AddPackageRefrence(pkgpath, classlua)
    if param and param.keep then
      self.uilist[node:getName()].keep = true
    end
    if param and param.keep_for_remove_all then
      self.uilist[node:getName()].keep_for_remove_all = true
    end
    nodecode:setRoot(node)
    nodecode:onLoad()
    nodecode:init(param)
    if node:isVisible() then
      nodecode:onShow()
    else
      self:ShowUI(node:getName())
    end
    if not tolua.isnull(node) then
      self:PushUIViewToHistory(node:getName(), nodecode)
    end
  else
    if ClassList[classlua] == nil then
      print("MiniUIManager:OpenUI:" .. tostring(classlua) .. " should not be null!!!", debug.traceback())
      g_ASLog("MiniUIManager:OpenUI:" .. tostring(classlua) .. " should not be null!!!", gDebugTraceback())
    end
    self.uilist[node:getName()] = {node = node}
  end
  self:AdaptScreenByParam(node, param)
end

function MiniUIManager:AdaptScreenByParam(node, param)
  if not param or not node then
    return
  end
  if param.fullScreen then
    self:AdaptSpecialShapedScreen(node, param.fullScreen)
    self:AddAdaptScreenInfo(node, param)
  elseif param.isFullScreen then
    node:makeFullScreen()
  elseif param.needAdapt then
    local fullScreenData = {}
    fullScreenData.Type = "Normal"
    fullScreenData.bkgName = param.bkgName
    self:AdaptSpecialShapedScreen(node, fullScreenData)
  elseif param.isWideScreen then
    self:AdaptWideScreen(node)
  end
end

function MiniUIManager:AddAdaptScreenInfo(node, param)
  if GetClientInfo():GetAppId() == 999 and not self.adaptscreeninfo[node] then
    self.adaptscreeninfo[node] = param
  end
end

function MiniUIManager:resetAllAdaptScreen()
  for key, value in pairs(self.adaptscreeninfo) do
    if key:isVisible() then
      self:AdaptScreenByParam(key, value)
    end
  end
end

function MiniUIManager:AdaptSpecialShapedScreen(node, fullScreenData)
  if not node or tolua.isnull(node) then
    print("AdaptSpecialShapedScreen node is invalid")
    return
  end
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local edge = self:GetMiniUIEdge()
  local width = scence:getWidth()
  if fullScreenData.Type == "Normal" then
    node:setWidth(width - edge - edge)
    node:setPosition(edge, node:getY())
    if fullScreenData.bkgName then
      local bgnode = node:getChild(fullScreenData.bkgName)
      bgnode:setWidth(width)
      bgnode:setPosition(-edge, bgnode:getY())
    end
  elseif fullScreenData.Type == "HasBlankSpace" then
    if 0 < edge then
      node:makeFullScreen()
      node:addRelation(scence, Size_RelationType)
    else
      local designEdge = 65
      node:setWidth(width + designEdge * 2)
    end
  elseif fullScreenData.Type == "IgnoreEdge" then
    node:makeFullScreen()
    node:addRelation(scence, Size_RelationType)
  end
end

function MiniUIManager:GetUI(classlua)
  if classlua and self.uilist[classlua] and self.uilist[classlua].code then
    return self.uilist[classlua].code
  end
end

function MiniUIManager:CloseUI(name, isClearRes)
  if self.uilist[name] then
    self.adaptscreeninfo[self.uilist[name].node] = nil
    self:PopUIViewHistory(name)
    if self.uilist[name].code then
      self.uilist[name].code:onRemove()
    end
    self.uilist[name].node:removeFromParent()
    self:RemovePackageRefrence(self.uilist[name].pkgName, name)
    self:CheckForRemovePackage(self.uilist[name].pkgName)
    if isClearRes and self.uilist[name].pkgName then
      local pkgPath = self.uilist[name].pkgName
      if self.packageRefrence[pkgPath] and #self.packageRefrence[pkgPath] > 0 and GetClientInfo():getApiId() == 999 then
        ShowGameTipsWithoutFilter(pkgPath .. "\230\173\163\229\156\168\232\162\171" .. self.packageRefrence[pkgPath][1] .. "\231\173\137\228\189\191\231\148\168\228\184\173\239\188\140\232\162\171\229\136\160\228\186\134\239\188\140\230\159\165\228\184\139\228\187\163\231\160\129\233\128\187\232\190\145\229\147\166\239\188\129")
        for index, value in ipairs(self.packageRefrence[pkgPath]) do
          MiniLog(pkgPath .. "\230\173\163\229\156\168\232\162\171" .. value .. "\228\189\191\231\148\168\228\184\173\239\188\140\232\162\171\229\136\160\228\186\134\239\188\140\230\159\165\228\184\139\228\187\163\231\160\129\233\128\187\232\190\145\229\147\166\239\188\129")
        end
      end
      UIPackage:removePackage(self.uilist[name].pkgName or "")
    end
    self.uilist[name] = nil
    if UIDisplayStatisticsForShowEnd then
      UIDisplayStatisticsForShowEnd(name)
    end
  end
end

function MiniUIManager:ShowUI(name)
  if self.uilist[name] and not self.uilist[name].node:isVisible() then
    self.uilist[name].node:setVisible(true)
    if self.uilist[name].code then
      self.uilist[name].code:onShow()
    end
    if UIDisplayStatisticsForShowStart then
      UIDisplayStatisticsForShowStart(name)
    end
  end
end

function MiniUIManager:HideUI(name)
  if self.uilist[name] and self.uilist[name].node:isVisible() and not self.uilist[name].keep then
    self.uilist[name].node:setVisible(false)
    if self.uilist[name].code then
      self.uilist[name].code:onHide()
    end
    if UIDisplayStatisticsForShowEnd then
      UIDisplayStatisticsForShowEnd(name)
    end
  end
end

function MiniUIManager:ShowAllUI()
  for k, v in pairs(self.uilist) do
    self:ShowUI(k)
  end
end

function MiniUIManager:HideAllUI(skipList)
  for k, v in pairs(self.uilist) do
    if skipList and skipList[k] then
      print("[HideAllUI]\232\183\179\232\191\135\233\154\144\232\151\143UI=", k)
    else
      self:HideUI(k)
    end
  end
end

function MiniUIManager:ShowMiniUI()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if root then
    root:setVisible(true)
  end
end

function MiniUIManager:HideMiniUI()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if root then
    root:setVisible(false)
  end
end

function MiniUIManager:PopupUI(name)
  if self.uilist[name] then
    local sortingorder = self:getCurrentChildrenMaxSortingOrder()
    if sortingorder > self.uilist[name].node:getSortingOrder() then
      self.uilist[name].node:setSortingOrder(sortingorder + 1)
    end
    self:ShowUI(name)
  end
end

function MiniUIManager:getCurrentChildrenMaxSortingOrder()
  local order = 0
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if root then
    local nchild = root:numChildren()
    for i = 1, nchild do
      local node = root:getChildAt(i - 1)
      local temp = node:getSortingOrder()
      if order < temp then
        order = temp
      end
    end
  end
  return order
end

function MiniUIManager:GetMVC(name)
  local uiName = string.gsub(name, "AutoGen", "")
  local ctrl = ClassList[uiName .. "Ctrl"]
  local model = ClassList[uiName .. "Model"]
  local view = ClassList[uiName .. "View"]
  return ctrl, model, view
end

function MiniUIManager:InstMVC(name, param)
  local ctrl, model, view = self:GetMVC(name)
  local ctrlInst = ctrl:Create(param.incomingParam)
  local modelInst = model:Create({
    define = ctrlInst.define
  })
  modelInst:SetIncomingParam(param.incomingParam)
  local viewInst = view:Create({
    define = ctrlInst.define,
    root = param.root,
    uiType = param.uiType
  })
  viewInst:GetHandleNodes()
  viewInst:AdaptScreenLogic()
  ctrlInst.model = modelInst
  ctrlInst.view = viewInst
  ctrlInst.super.model = modelInst
  ctrlInst.super.view = viewInst
  return ctrlInst
end

function MiniUIManager:UnInstMVC(ctrlInst)
  ctrlInst.model = nil
  ctrlInst.view = nil
  ctrlInst = nil
end

function MiniUIManager:GetCtrl(uiName)
  local classlua = uiName .. "AutoGen"
  local ui = self:GetUI(classlua)
  if ui and ui.ctrl then
    return ui.ctrl
  end
  return nil
end

function MiniUIManager:IsShown(classlua)
  local ui = self.uilist[classlua]
  if ui and ui.node then
    return ui.node:isVisible()
  end
  classlua = classlua .. "AutoGen"
  ui = self.uilist[classlua]
  if ui and ui.node then
    return ui.node:isVisible()
  end
  return false
end

function MiniUIManager:IsHidden(classlua)
  return not self:IsShown(classlua)
end

function MiniUIManager:GetPagePathByName(packagename)
  if not packagename then
    return ""
  end
  return "miniui/miniworld/" .. packagename
end

function MiniUIManager:UniversalCratePage(pagedata, param, level, back)
  if not param.packagename and not param.name then
    return
  end
  local node = UIPackage:createObject(param.packagename, param.name)
  if not node then
    return
  end
  if back then
    back:addChild(node)
    node:setSize(back:getWidth(), back:getHeight())
    node:addRelation(back, Size_RelationType)
  else
    local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    if not root then
      GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
      root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    end
    local visible = root:isVisible()
    if not visible then
      root:setVisible(true)
    end
    root:addChild(node)
  end
  self:AddPackageRefrence(self:GetPagePathByName(param.packagename), param.classlua)
  node:setVisible(false)
  node:center(true)
  node:setName(param.classlua)
  local nodecode = ClassList[param.classlua].new(param)
  nodecode:setRoot(node)
  nodecode:onLoad()
  nodecode:init(param.param)
  if level then
    node:SetFrameLevel(level)
  end
  pagedata[param.index] = {}
  pagedata[param.index].obj = node
  pagedata[param.index].code = nodecode
  pagedata[param.index].packagename = param.packagename
  pagedata[param.index].classlua = param.classlua
end

function MiniUIManager:UniversalShowPage(pagedata, page, param, currentpage)
  if page then
    if pagedata[currentpage] then
      pagedata[currentpage].obj:setVisible(false)
    end
    if pagedata[page] then
      pagedata[page].obj:setVisible(true)
      pagedata[page].code:onShow(param)
    end
    return true
  end
  return false
end

function MiniUIManager:UniversalCloseAll(pagedata)
  for k, v in pairs(pagedata) do
    if k and v then
      self:RemovePackageRefrence(self:GetPagePathByName(v.packagename), v.classlua)
      self:CheckForRemovePackage(self:GetPagePathByName(v.packagename))
      v.code:onRemove(true)
      v.obj:removeFromParent()
      pagedata[k] = nil
    end
  end
end

function MiniUIManager:SetPosAndRightExt(rootobj, x, y)
  if not rootobj then
    return
  end
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local edge = UIFrameMgr:GetScreenEdge()
  local width = scence:getWidth()
  local hight = scence:getHeight()
  local Scale = UIFrameMgr:GetScreenScaleX()
  local offset = UIFrameMgr:GetScreenEdge()
  if Scale == 0 then
    Scale = 1
  end
  local leftPos = x + offset / Scale
  rootobj:setWidth(width - leftPos - offset)
  rootobj:setHeight(hight - y)
  rootobj:setPosition(leftPos, y)
  rootobj:addRelation(scence, Size_RelationType)
  rootobj:addRelation(scence, Left_Left_RelationType)
  rootobj:addRelation(scence, Top_Top_RelationType)
end

function MiniUIManager:ClearHistory()
  self.popViewStack = {}
end

function MiniUIManager:PushNoMvcUIViewTemplateToHistory(name, onHideFn)
  GetInst("MiniUIManager"):PushUIViewToHistory(name, {
    enableEscapeClose = true,
    onAccelKey_Escape = function()
      getglobal(name):Hide()
      if onHideFn then
        onHideFn()
      end
    end
  }, true, true)
end

local skipViewList = {
  "HomeMain",
  "NoviceTask",
  "DeveloperUIRoot",
  "WaterMark",
  "lobbyMapArchiveList",
  "MiniWorksCommendDetail",
  "MiniWorksPopups",
  "MiniWorksMain",
  "ArchiveActionEdit",
  "DeveloperModeSet",
  "ToolModeFrame",
  "NewMapDetailAutoGen"
}

function MiniUIManager:PushUIViewToHistory(name, ctrlCode, isOldUI, isNoMVC)
  print("MiniUIManager:PushUIViewToHistory name=", name)
  for index, value in ipairs(skipViewList) do
    if value == name then
      return
    end
  end
  local oldUIData = {
    name = name,
    code = ctrlCode,
    isOldUI = isOldUI,
    isNoMVC = isNoMVC
  }
  self.popViewStack[#self.popViewStack + 1] = oldUIData
end

function MiniUIManager:PopUIViewHistory(name)
  for i = #self.popViewStack, 1, -1 do
    if self.popViewStack[i].name == name then
      table.remove(self.popViewStack, i)
      break
    end
  end
end

function MiniUIManager:OnAccelKey_Escape()
  if GetIsUploading() then
    CancleMapUpload()
    getglobal("MessageBoxFrame"):Hide()
  end
  if #self.popViewStack > 0 then
    local targetView = self.popViewStack[#self.popViewStack]
    local targetName = self.popViewStack[#self.popViewStack].name
    if targetView.code and targetView.code.enableEscapeClose then
      if not targetView.isOldUI then
        if targetView.code.onEscapeClose then
          targetView.code:onEscapeClose()
        else
          self:CloseUI(targetName)
        end
        return true
      elseif targetView.isNoMVC then
        if targetView.code and targetView.code.onAccelKey_Escape then
          targetView.code.onAccelKey_Escape(targetView.code.onAccelKey_Escape_Param)
          self:PopUIViewHistory(targetName)
          return true
        end
      else
        if targetView.code.onEscapeClose then
          targetView.code:onEscapeClose()
        else
          GetInst("UIManager"):Close(targetName)
          self:PopUIViewHistory(targetName)
        end
        return true
      end
    end
  end
  return false
end

function MiniUIManager:HideAllUIWithoutFrameName(frameTable)
  self.hidedUiFrames = {}
  local exceptList = frameTable or {}
  for k, v in pairs(self.uilist) do
    local needHide = v.node:isVisible()
    if needHide then
      for index, value in ipairs(exceptList) do
        if k == value then
          needHide = false
          break
        end
      end
      if needHide then
        self:HideUI(k)
        self.hidedUiFrames[k] = true
      end
    end
  end
end

function MiniUIManager:RevertAllUIHided()
  if type(self.hidedUiFrames) == "table" then
    for k, value in pairs(self.hidedUiFrames) do
      self:ShowUI(k)
    end
    self.hidedUiFrames = nil
  end
end

function MiniUIManager:GetMiniUIEdge()
  local safeArea = GameUI:GetSafeArea():GetLeft()
  local root = self:InitUIScene()
  local edge = root:getWidth() * (GameUI:GetSafeArea():GetLeft() / GameUI:GetWidth())
  edge = math.floor(edge)
  return edge
end
