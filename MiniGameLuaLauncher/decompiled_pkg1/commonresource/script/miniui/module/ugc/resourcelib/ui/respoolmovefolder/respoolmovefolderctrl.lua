local ResPoolMoveFolderCtrl = Class("ResPoolMoveFolderCtrl", ClassList.UIBaseCtrl)

function ResPoolMoveFolderCtrl:Create(param)
  return ClassList.ResPoolMoveFolderCtrl.new(param)
end

function ResPoolMoveFolderCtrl:Init(param)
  self.super:Init(param)
end

function ResPoolMoveFolderCtrl:Start()
  self.view:InitView()
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  self._callFuncTab = self:EventTab()
  self.msgHandler:regByEventTab(self._callFuncTab)
end

function ResPoolMoveFolderCtrl:Refresh()
  self.super:Refresh()
  self:ShowLibInfo()
end

function ResPoolMoveFolderCtrl:Reset()
  self.super:Reset()
end

function ResPoolMoveFolderCtrl:OnRemove()
  self.msgHandler:unregByEventTab(self._callFuncTab)
end

function ResPoolMoveFolderCtrl:FGUIHandleEvent(eventName)
end

function ResPoolMoveFolderCtrl:DetailLibBtnsBtn1Click()
  if self.model.data.libChoose ~= SceneEditorResourceDef.showlib.map then
    self.model.data.libChoose = SceneEditorResourceDef.showlib.map
    self:ShowLibInfo()
  end
end

function ResPoolMoveFolderCtrl:DetailLibBtnsBtn2Click()
  if self.model.data.libChoose ~= SceneEditorResourceDef.showlib.res then
    if self.model.data.fromlib == SceneEditorResourceDef.showlib.map and self:IsTemplateMap() then
      ShowGameTips(GetS(301320), 3)
      return
    end
    self.model.data.libChoose = SceneEditorResourceDef.showlib.res
    self:ShowLibInfo()
  end
end

function ResPoolMoveFolderCtrl:DetailCloseClick()
  GetInst("MiniUIManager"):CloseUI("ResPoolMoveFolderAutoGen")
end

function ResPoolMoveFolderCtrl:DetailBtnCancleClick()
  self:DetailCloseClick()
end

function ResPoolMoveFolderCtrl:DetailBtnQuaryClick()
  local data = self.model.data
  local resourceData = {}
  local needTipFlg = false
  local toLibData = data.libData[data.libChoose]
  local toFolderIdx = data.secondClassify
  for index, value in pairs(data.selectData) do
    value.fromLib = nil
    if value.isDowing or value.needDownload and value.resType ~= CUSTOM_PIC_TYPE then
    elseif value.resType == ANIMATION_TYPE and not value.canMove then
    elseif data.fromlib ~= data.libChoose then
      local tmpData = self.model:CheckTargetLibHasRes(data.libChoose, value)
      if tmpData then
        tmpData.fromResLib = self.model:UnSwapClassType(data.libChoose)
        tmpData.fromResPoolLib = self.model:UnSwapLibType(data.libChoose)
      end
      table.insert(resourceData, tmpData or value)
      needTipFlg = tmpData ~= nil
    elseif toFolderIdx ~= value.secondClassify then
      table.insert(resourceData, value)
    end
  end
  if #resourceData == 0 then
    print("no one move!!!")
    ShowGameTips(GetS(140024))
    self:DetailCloseClick()
    return
  end
  if needTipFlg then
    local param = {}
    param.manageType = SceneEditorResourceDef.manage.move
    param.data = resourceData
    param.toFolderName = self.model:GetSelectFolderCfg(data.secondClassify).classifyString
    
    function param.callBack(ret)
      if ret then
        self:ResourceCenterMoveFile(resourceData)
        self:DetailCloseClick()
      end
    end
    
    SceneEditorUIInterface:OpenUI("ResPoolManageRes", "miniui/miniworld/ugc_sceneeditor", "ResPoolManageResAutoGen", param)
  else
    self:ResourceCenterMoveFile(resourceData)
    self:DetailCloseClick()
  end
end

function ResPoolMoveFolderCtrl:ResourceCenterMoveFile(resourceData)
  local data = self.model.data
  local param = {}
  param.resType = SceneEditorResourceDef:FirstClassToResType(data.classifyID)
  param.fromLib = self.model:UnSwapClassType(data.fromlib)
  param.toLib = self.model:UnSwapClassType(data.libChoose)
  param.toFolderIdx = data.secondClassify
  print("DetailBtnQuaryClick:", param, #resourceData)
  local tipsStr = 300024
  for i, v in ipairs(resourceData) do
    if v.isMapResData and param.toLib == RES_MODEL_CLASS and param.fromLib == MAP_MODEL_CLASS then
      tipsStr = 16183
    end
  end
  param.resourceData = resourceData
  if GetInst("ResourceCenterDataManager"):MoveResList(param) then
    local param1 = {
      libType = param.toLib,
      resType = param.resType
    }
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_center_data, param1)
    if param.fromLib ~= param.toLib then
      local param2 = {
        libType = param.fromLib,
        resType = param.resType
      }
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_center_data, param2)
    end
    ShowGameTips(GetS(tipsStr))
    GetInst("SceneEditorResourceUIHelp"):StopManage()
  end
end

function ResPoolMoveFolderCtrl:DetailLeftListItemRenderer(comp, idx, obj)
  local data = self.model.data
  local listData = data.folderInfo[data.libChoose]
  local itemData = listData[idx + 1]
  if itemData then
    self.view:LeftListItemRenderer(idx, obj, itemData)
    if obj.eventKey then
      GetInst("MiniUIEventDispatcher"):clearCallback(obj.eventKey)
      obj.eventKey = nil
    end
    obj.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
      self:LeftListItemClick(idx)
    end)
  end
end

function ResPoolMoveFolderCtrl:DetailRightListItemRenderer(comp, idx, obj)
  local data = self.model.data
  local listData = data.libData[data.libChoose][data.secondClassify]
  local itmeData = listData[idx + 1]
  if itmeData then
    self.view:RightListItemRenderer(idx, obj, itmeData)
  end
end

function ResPoolMoveFolderCtrl:ShowLibInfo()
  local data = self.model.data
  self.model:GetlibFolderData()
  data.secondClassify = data.folderInfo[data.libChoose][1].classifyID
  self:RefreshLeftList()
  self:RefreshRightList()
  self.view:UpdateLibBtns(self.model:ParseBtnStatus())
end

function ResPoolMoveFolderCtrl:RefreshLeftList()
  local data = self.model.data
  local listData = data.folderInfo[data.libChoose]
  self.view:RefreshLeftList(listData)
  local idx = 1
  for index, value in ipairs(listData) do
    if value.classifyID == data.secondClassify then
      idx = index
      break
    end
  end
  self.view:RefreshLeftListItemStatus(idx)
end

function ResPoolMoveFolderCtrl:RefreshRightList()
  local data = self.model.data
  local listData = data.libData[data.libChoose][data.secondClassify] or {}
  self.view:RefreshRightList(listData)
end

function ResPoolMoveFolderCtrl:LeftListItemClick(idx)
  self.view:RefreshLeftListItemStatus(idx + 1)
  local data = self.model.data
  local listData = data.folderInfo[data.libChoose]
  local itemData = listData[idx + 1]
  if itemData.classifyID == 1000 then
    self:CreateNewFolder()
  elseif data.secondClassify ~= itemData.classifyID then
    data.secondClassify = itemData.classifyID
    self:RefreshRightList()
  end
end

function ResPoolMoveFolderCtrl:CreateNewFolder()
  local function func(folderName)
    if folderName == "" then
      ShowGameTips(GetS(3949), 3)
      
      return
    end
    if CheckFilterString(folderName) then
      return
    end
    if FilterMgr.GetFilterScore(folderName) then
      ShowGameTips(GetS(121), 3)
      return
    end
    if folderName and folderName ~= "" and self.model:CreateNewFolder(folderName) then
      self:RefreshLeftList()
      self:RefreshRightList()
    end
  end
  
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3945, 3))
    return
  end
  GetInst("UIManager"):Open("ResourceCenterAddFolder", {
    opType = "add",
    callback = func,
    name = ""
  })
end

function ResPoolMoveFolderCtrl:EventTab()
  local switch = {
    [SceneEditorResourceDef.event.manage_move_folder_close] = function()
      self:DetailCloseClick()
    end
  }
  return switch
end

function ResPoolMoveFolderCtrl:IsTemplateMap()
  local owid
  if WorldMgr and WorldMgr.getFromWorldID then
    owid = WorldMgr:getFromWorldID()
  end
  if owid then
    local wdesc = AccountManager:findWorldDesc(owid)
    if wdesc and (wdesc.gwid > 0 or 0 < wdesc.pwid) and wdesc.TempType == 1 then
      return true
    end
  end
  return false
end
