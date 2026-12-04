local DeveloperScriptEditorCtrl = Class("DeveloperScriptEditorCtrl", ClassList.UIBaseCtrl)

function DeveloperScriptEditorCtrl:Create(param)
  return ClassList.DeveloperScriptEditorCtrl.new(param)
end

function DeveloperScriptEditorCtrl:Init(param)
  self.define.loadHtmlFlag = false
  if gFunc_IsCef3CanUse then
    self.define.TestHtmlEditor = gFunc_IsCef3CanUse()
  end
  self.define.apiListDefine = {
    typeSpacing = 62,
    typeCountMax = 20,
    apiSpacing = 62,
    apiCountMax = 50,
    apiOffsetY = 0
  }
  self.define.typeGame = {name = "game", scripttype = 1}
  self.define.apiTypeOpenAngle = 90
  self.define.apiTypeCloseAngle = 0
  self.define.apiPlaneBaseWidth = 240
  self.define.apiPlaneBaseHeight = 520
  self.define.apiTypeCount = 20
  self.define.apiCount = 100
  self.define.apiBaseID = 10000
  self.define.apiDesc1 = GetS(13213)
  self.define.apiDesc2 = GetS(13214)
  self.define.apiDesc3 = GetS(13215)
  self.define.apiDesc4 = GetS(13216)
  self.define.rowColor = {
    77,
    112,
    117
  }
  self.define.refedit = true
end

function DeveloperScriptEditorCtrl:Start()
  self.view:InitView()
  self.root = self.view.root
  self.widgets = self.view.widgets
  self:RegisterEvents()
  self.model:OrganizeAPIListData()
  local apiListData = self.model:GetAPIListData()
  local apiListOpenStateList = self.model:GetApiTypeOpenStateList()
  self.view:UpdateAPIInfo(apiListData, apiListOpenStateList)
  self.define.fromDisplaySelect = false
end

function DeveloperScriptEditorCtrl:Refresh()
  if self.define.fromDisplaySelect then
    self.define.fromDisplaySelect = false
    return
  end
  self.define.refedit = true
  if self.define.TestHtmlEditor then
    self.model:LoadLibrary()
    local json = self.model:GetLibraryDataToJson()
    self.view:SetLibraryJsonData(json)
  end
  self.model:OrganizeScriptData()
  local scriptData = self.model:GetScriptData()
  self.define.loadHtmlFlag = GetInst("BrowserReferenceHandle"):HasInitCefBrowser()
  if not self.define.loadHtmlFlag then
    if scriptData and scriptData.title then
      self.widgets.scriptName:setText(scriptData.title)
    end
    if self.define.TestHtmlEditor then
      GetInst("BrowserReferenceHandle"):InitCefBrowser(true)
    end
    self.define.loadHtmlFlag = GetInst("BrowserReferenceHandle"):HasInitCefBrowser()
  else
    self.view:UpdateScriptInfo(scriptData)
    self.view:UpdateRow()
    local cursor = self.model:GetScriptCursor()
    self.view:SetScriptCursor(cursor)
  end
  self.view:UpdateButtonInfo(self.model:GetIncomingParam().owid)
end

function DeveloperScriptEditorCtrl:Reset()
end

function DeveloperScriptEditorCtrl:Remove()
  self:UnRegisterEvents()
  self.model.scriptCtrl = nil
  if self.define.TestHtmlEditor and self.define.loadHtmlFlag then
    self.widgets.contentBox:clear()
    self:HideWebEditor()
  end
end

function DeveloperScriptEditorCtrl:FGUIHandleEvent(eventName)
end

function DeveloperScriptEditorCtrl:RegisterEvents()
  self.evKey = {}
  self.evKey.saveBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.saveBtn, UIEventType_Click, function(obj, context)
    if self.SaveBtnClick then
      self:SaveBtnClick()
    end
  end)
  self.evKey.closeBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick()
    end
  end)
  self.evKey.loadBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.loadBtn, UIEventType_Click, function(obj, context)
    if self.LoadBtnClick then
      self:LoadBtnClick()
    end
  end)
  self.evKey.clearBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.clearBtn, UIEventType_Click, function(obj, context)
    if self.ClearBtnClick then
      self:ClearBtnClick(obj, context)
    end
  end)
  self.evKey.apiBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.apiBtn, UIEventType_Click, function(obj, context)
    if self.APIBtnClick then
      self:APIBtnClick(obj, context)
    end
  end)
  self.evKey.apiPanelListItemRenderer = GetInst("MiniUIComponents"):setCallback(self.view.widgets.apiPanelList, "GTree.treeNodeRender", function(comp, node, obj)
    if self.APIPanelListItemRenderer then
      self:APIPanelListItemRenderer(node, obj)
    end
  end)
  self.evKey.apiPanelListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.apiPanelList, UIEventType_ClickItem, function(obj, context)
    if self.APIPanelListClickItem then
      self:APIPanelListClickItem(obj, context)
    end
  end)
  self.evKey.apiHideBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.apiHideBtn, UIEventType_Click, function(obj, context)
    if self.ApiHideBtnClick then
      self:ApiHideBtnClick(obj, context)
    end
  end)
  self.evKey.scriptNameTextLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.scriptName, UIEventType_LostFocus, function(obj, context)
    if self.ScriptNameTextLostFocus then
      self:ScriptNameTextLostFocus(obj, context)
    end
  end)
  self.evKey.contentBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.contentBtn, UIEventType_Click, function(obj, context)
    if self.contentBtnClick then
      self:contentBtnClick(obj, context)
    end
  end)
  if not self.define.TestHtmlEditor then
    self.evKey.editContentFocusGained = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.contentBox, UIEventType_GainFocus, function(obj, context)
      if self.EditContentFocusGained then
        self:EditContentFocusGained()
      end
    end)
    self.evKey.editContentLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.contentBox, UIEventType_LostFocus, function(obj, context)
      if self.EditContentFocusLost then
        self:EditContentFocusLost()
      end
    end)
    self.evKey.editContentTextSet = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.contentBox, UIEventType_TextChange, function(obj, context)
      if self.EditContentTextSet then
        self:EditContentTextSet()
      end
    end)
  end
end

function DeveloperScriptEditorCtrl:UnRegisterEvents()
  if not self.evKey then
    return
  end
  if self.evKey.saveBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.saveBtn, self.evKey.saveBtnClick)
    self.evKey.saveBtnClick = nil
  end
  if self.evKey.closeBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKey.closeBtnClick)
    self.evKey.closeBtnClick = nil
  end
  if self.evKey.loadBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.loadBtn, self.evKey.loadBtnClick)
    self.evKey.loadBtnClick = nil
  end
  if self.evKey.clearBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.clearBtn, self.evKey.clearBtnClick)
    self.evKey.clearBtnClick = nil
  end
  if self.evKey.apiBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.apiBtn, self.evKey.apiBtnClick)
    self.evKey.apiBtnClick = nil
  end
  if self.evKey.apiPanelListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.apiPanelList, self.evKey.apiPanelListClickItem)
    self.evKey.apiPanelListClickItem = nil
  end
  if self.evKey.apiHideBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.apiHideBtn, self.evKey.apiHideBtnClick)
    self.evKey.apiHideBtnClick = nil
  end
  if self.evKey.scriptNameTextLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.scriptName, self.evKey.scriptNameTextLostFocus)
    self.evKey.scriptNameTextLostFocus = nil
  end
  if not self.define.TestHtmlEditor then
    if self.evKey.editContentFocusGained then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.contentBox, self.evKey.editContentFocusGained)
      self.evKey.editContentFocusGained = nil
    end
    if self.evKey.editContentLostFocus then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.contentBox, self.evKey.editContentLostFocus)
      self.evKey.editContentLostFocus = nil
    end
    if self.evKey.editContentTextSet then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.contentBox, self.evKey.editContentTextSet)
      self.evKey.editContentTextSet = nil
    end
  end
end

function DeveloperScriptEditorCtrl:SaveBtnClick()
  self:CloseBtnClick()
end

function DeveloperScriptEditorCtrl:CloseBtnClick(forceClose)
  if forceClose then
    self:DoCloseFunc()
    return
  end
  if self.model:GetIncomingParam().owid ~= nil then
    self:HideWebEditor()
    local strType = MessageBoxEx(4, GetS(25220), "")
    if strType and strType == "ok" or strType == "close" then
      self:ShowWebEditor()
    else
      self:DoCloseFunc()
      return
    end
  else
    local content = self.widgets.contentBox:getText()
    local func, errlog = loadstring(content)
    if not func then
      if self.define.TestHtmlEditor then
        self.widgets.contentBox:setVisible(false)
      end
      
      local function callback(flag, data)
        if flag == "right" then
          self:DoCloseFunc(content)
        else
          self:ShowContentEditor()
        end
      end
      
      errlog = GenerateUBBStr("#cff0000" .. errlog .. "#n")
      MessageBox(42, errlog, callback, nil)
    else
      self:DoCloseFunc(content)
    end
  end
end

function DeveloperScriptEditorCtrl:DoCloseFunc(content)
  if self.define.TestHtmlEditor and self.define.loadHtmlFlag then
    self:EditContentFocusLost(content)
    local cursor = self.widgets.contentBox:getCursor()
    self.model:SetScriptCursor(cursor)
    self:HideWebEditor()
  end
  self.model:SaveScriptData()
  if self.model.scriptCtrl then
    local scModel = self.model.scriptCtrl.model
    if scModel and scModel.OrganizeDataList then
      scModel:OrganizeDataList()
    end
    self.model.scriptCtrl:RefreshItem()
  end
  GetInst("MiniUIManager"):CloseUI("DeveloperScriptEditorAutoGen")
end

function DeveloperScriptEditorCtrl:LoadBtnClick()
  local contentText = self.widgets.contentBox:getText()
  local filedata = GetInst("ScriptImportCtrl"):LoadScript()
  local confirmImport = false
  if filedata and filedata ~= "" then
    if contentText and contentText ~= "" then
      if self.define.TestHtmlEditor then
        self.widgets.contentBox:setVisible(false)
      end
      
      local function callback(flag, data)
        if flag == "left" then
          confirmImport = true
          self:ShowContentEditor()
          if confirmImport then
            self.view:SetContentText(filedata)
            self:EditContentFocusLost(filedata)
            self.view:UpdateRow()
          end
        else
          self:ShowContentEditor()
        end
      end
      
      local desc2 = GetS(13217)
      MessageBox(5, desc2, callback, nil)
    else
      confirmImport = true
      if confirmImport then
        print("cover:")
        self.view:SetContentText(filedata)
        self:EditContentFocusLost(filedata)
        self.view:UpdateRow()
      end
    end
  end
end

function DeveloperScriptEditorCtrl:ClearBtnClick()
  if self.define.TestHtmlEditor then
    self.widgets.contentBox:setVisible(false)
  end
  local strDesc = GetS(13219)
  
  local function callback(flag, data)
    if flag == "left" then
      self.view:SetContentText("")
      self:EditContentFocusLost("")
      self.view:SetScriptCursor("0, 0")
      self.view:UpdateRow()
      self:ShowContentEditor()
    else
      self:ShowContentEditor()
    end
  end
  
  MessageBox(5, strDesc, callback, nil)
end

function DeveloperScriptEditorCtrl:APIBtnClick()
  local isShowAPIPanel = self.model:GetIsShowAPIPanel()
  if not isShowAPIPanel then
    self.model:SetIsShowAPIPanel(true)
    self.view:ShowAPIPanel()
    local isShowAPIDetailPanel = self.model:GetIsShowAPIDetailPanel()
    if isShowAPIDetailPanel then
      self.view:ShowAPIDetailPanel(isShowAPIDetailPanel)
    end
  else
    self.model:SetIsShowAPIPanel(false)
    self.view:HideAPIPanel()
    self.view:HideAPIDetailPanel(true)
  end
end

function DeveloperScriptEditorCtrl:APIPanelListItemRenderer(node, obj)
  self.view:renderAPINode(node, obj)
end

function DeveloperScriptEditorCtrl:APIPanelListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton"):treeNode()
  if not item then
    return
  end
  local data = item:getData()
  if not data or type(data) ~= "table" then
    return
  end
  if data.index then
    local apiType = math.floor(data.index / self.define.apiBaseID)
    local apiIndex = data.index % self.define.apiBaseID
    local apiListData = self.model:GetAPIListData()
    local apiTypeData = apiListData[apiType]
    if apiTypeData then
      local apiData = apiTypeData[apiIndex]
      if apiData then
        self.model:SetIsShowAPIDetailPanel(true)
        self.view:ShowAPIDetailPanel(false)
        self.view:UpdateAPIDetailInfo(apiData)
      end
    end
  elseif data.typeIndex then
    local stateList = self.model:GetApiTypeOpenStateList()
    local state = not stateList[data.typeIndex]
    self.model:SetApiTypeOpenState(state, data.typeIndex)
    local apiListData = self.model:GetAPIListData()
    stateList = self.model:GetApiTypeOpenStateList()
  end
end

function DeveloperScriptEditorCtrl:ApiHideBtnClick()
  local state = self.view:IsAPIDetailPanelShrink()
  if not state then
    self.view:ShowAPIDetailPanel(true)
  else
    self:APIBtnClick()
  end
end

function DeveloperScriptEditorCtrl:ScriptNameTextLostFocus()
  local titleText = self.widgets.scriptName:getText()
  self.model:SetScriptDataTitle(titleText)
end

function DeveloperScriptEditorCtrl:contentBtnClick()
  if self.define.TestHtmlEditor then
    return
  end
  local fuiInput = self.widgets.contentBox:getFuiInput()
  if fuiInput then
    fuiInput:setFocused(true)
    self.widgets.contentBox:setVisible(true)
  end
end

function DeveloperScriptEditorCtrl:ShowContentEditor()
  local scriptView = self.root
  if scriptView and scriptView:isVisible() and self.define.TestHtmlEditor then
    self.widgets.contentBox:setVisible(true)
  end
end

function DeveloperScriptEditorCtrl:EditContentFocusGained()
  self.model:SetScriptContentFocusGained(true)
  local isShowAPIPanel = self.model:GetIsShowAPIPanel()
  if isShowAPIPanel then
    self.model:SetIsShowAPIPanel(false)
    self.view:HideAPIPanel()
    self.view:HideAPIDetailPanel(true)
  end
end

function DeveloperScriptEditorCtrl:EditContentFocusLost(contentText)
  self.model:SetScriptContentFocusGained(false)
  if not self.define.TestHtmlEditor then
    self.widgets.contentBox:setVisible(false)
  end
  if not contentText then
    contentText = self.widgets.contentBox:getText()
    self.widgets.contentBox:setText(contentText)
    self.view:SetContentText(contentText)
  end
  self.model:SetScriptDataContent(contentText)
end

function DeveloperScriptEditorCtrl:EditContentTextSet()
  local focusGained = self.model:GetScriptContentFocusGained()
  if focusGained then
    self.view:UpdateRow()
  end
end

function DeveloperScriptEditorCtrl:ShowWebEditor()
  if self.define.TestHtmlEditor and self.define.refedit and self.define.loadHtmlFlag then
    self:ShowContentEditor()
  end
end

function DeveloperScriptEditorCtrl:HideWebEditor()
  if self.define.TestHtmlEditor and self.define.refedit and self.define.loadHtmlFlag then
    self.widgets.contentBox:setVisible(false)
  end
end

function DeveloperScriptEditorCtrl:OnBrowserCreated()
  self.define.loadHtmlFlag = true
  self:ShowContentEditor()
  self:Refresh()
  ShowLoadLoopFrame2(false)
end

function DeveloperScriptEditorCtrl:OnContentSaved(contentText)
  self.model:SetScriptDataContent(contentText)
  self.model:SaveScriptData()
  ShowGameTips(GetS(3940), 3)
end

function DeveloperScriptEditorCtrl:SelectDisplayboard()
  local ugcMode = UGCModeMgr and UGCModeMgr:IsUGCMode()
  local needReset = ugcMode and GetInst("SceneEditorUIDataCenter"):GetGameType() == SceneEditorUIDef.GAME_TYPE.CREATE
  local hasHideResourcePool = false
  local UItriggerid
  local paramsss = self.model:GetIncomingParam()
  local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
  local param = {}
  param.useType = 590001
  if paramsss.curType and paramsss.curType.name == "coustomui" then
    UItriggerid = paramsss.curType.require and paramsss.curType.require.coustomuiid
  end
  local isGlobalTrigger = false
  if not UItriggerid and GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
    isGlobalTrigger = true
  end
  
  function param.callback(uuid)
    print("objlib_callback: uuid = ", uuid)
    if uuid and type(uuid) == "table" then
      uuid = uuid.uuid
    end
    if needReset then
      local param = {
        gameType = SceneEditorUIDef.GAME_TYPE.CREATE
      }
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
    end
    if isGlobalTrigger then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/commonTexture"
      })
      GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
      GetInst("MiniUIManager"):GetCtrl("DevTools"):SelectLeftTabWithUI(3)
    elseif UItriggerid then
      if ugcMode then
        if not GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") then
          GetInst("MiniUIManager"):ShowUI("SceneEditorResourceMainFrameAutoGen")
        end
        GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
      end
      GetInst("MiniUIManager"):ShowUI("DevToolsAutoGen")
      GetInst("MiniUIManager"):ShowUI("EditScriptAutoGen")
      if not ugcMode then
        GetInst("UIManager"):Show("ResourceCenter")
        GetInst("UIManager"):Show("ResourceCenterUIPkgMgr")
      else
        if CurMainPlayer and CurMainPlayer:isSightMode() then
          CurMainPlayer:setSightMode(false)
        end
        SceneEditorUIInterface:HideBagByModel()
      end
    else
      if ugcMode then
        if not GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") and hasHideResourcePool then
          GetInst("MiniUIManager"):ShowUI("SceneEditorResourceMainFrameAutoGen")
        end
        GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
        if hasHideResourcePool then
          SceneEditorUIInterface:HideBagByModel()
        end
      end
      GetInst("MiniUIManager"):ShowUI("EditScriptAutoGen")
      GetInst("UIManager"):Show("SingleEditorFrame")
      GetInst("UIManager"):Show("ModsLib")
      if getglobal("MyModsEditorFrame") then
        getglobal("MyModsEditorFrame"):Show()
      end
    end
    if uuid == nil or uuid == 0 then
      GetInst("MiniUIManager"):ShowUI("DeveloperScriptEditorAutoGen")
      local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
      if ScriptCtrl then
        ScriptCtrl.widgets.contentBox:showBrowserPanel(true)
      end
    else
      local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
      if ScriptCtrl then
        ScriptCtrl.define.refedit = false
        ScriptCtrl.view:SendItemIdToWeb(uuid, nil)
        ScriptCtrl.define.fromDisplaySelect = true
      end
      GetInst("MiniUIManager"):ShowUI("DeveloperScriptEditorAutoGen")
      ScriptCtrl.define.refedit = true
    end
  end
  
  if isGlobalTrigger then
    local devToolsCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if devToolsCtrl then
      devToolsCtrl:CloseBtnClicked()
    end
  elseif UItriggerid then
    GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
    GetInst("MiniUIManager"):HideUI("DevToolsAutoGen")
    GetInst("UIManager"):Hide("ResourceCenterUIPkgMgr")
    GetInst("UIManager"):Hide("ResourceCenter")
    if not ugcMode then
      ClientCurGame:setOperateUI(false)
      if CurMainPlayer and not CurMainPlayer:isSightMode() then
        CurMainPlayer:setSightMode(true)
      end
    else
      GetInst("MiniUIManager"):HideUI("SceneEditorResourceMainFrameAutoGen")
    end
  else
    GetInst("UIManager"):Hide("SingleEditorFrame")
    GetInst("UIManager"):Hide("ModsLib")
    if getglobal("MyModsEditorFrame") then
      getglobal("MyModsEditorFrame"):Hide()
    end
    if ugcMode and GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") then
      hasHideResourcePool = true
      GetInst("MiniUIManager"):HideUI("SceneEditorResourceMainFrameAutoGen")
    end
  end
  GetInst("MiniUIManager"):HideUI("DeveloperScriptEditorAutoGen")
  GetInst("MiniUIManager"):HideUI("EditScriptAutoGen")
  GetInst("MiniUIManager"):CloseUI("ResItemTipsAutoGen")
  if ugcMode then
    param.mode = SceneEditorUIDef.EDIT_MODE.OBJ_SELECT
    param.objSelectType = SceneEditorUIDef.OBJTYPE.DISPLAYBOARD
    GetInst("SceneEditorUIDataCenter"):SetSpecialMode(param)
    if needReset then
      local param2 = {
        gameType = SceneEditorUIDef.GAME_TYPE.BUILD
      }
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param2)
    end
    if GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
      local ui = GetInst("MiniUIManager"):GetUI("SceneEditorMainframeAutoGen")
      if ui then
        ui:onShow()
      else
        GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
      end
    end
  else
    GetInst("UIManager"):Open("ToolObjLib", param)
  end
end

function DeveloperScriptEditorCtrl:IsVisible()
  return self.root:isVisible()
end

function DeveloperScriptEditorCtrl:OnIDSelectReturn()
  if self.root:isVisible() and self.widgets.contentBox then
    self.widgets.contentBox:showBrowserPanel(true)
  end
end

function DeveloperScriptEditor_OnOpenIDLibrary(index)
  local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
  if ScriptCtrl and ScriptCtrl.widgets and ScriptCtrl.widgets.scriptName then
    ScriptCtrl.widgets.scriptName:setFocus(false)
  end
  if index and tonumber(index) then
    local nLibrary = tonumber(index)
    if 0 < nLibrary and nLibrary <= 8 then
      local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
      if ScriptCtrl then
        ScriptCtrl.widgets.contentBox:showBrowserPanel(false)
        local LibraryClass = ScriptCtrl.model:GetLibraryClass(nLibrary)
        GetInst("UIManager"):Open("ScriptDeveloperResourceLib", {
          useLibrary = nLibrary,
          LibraryClass = LibraryClass,
          callback = function(itemId, level)
            ScriptCtrl.view:SendItemIdToWeb(itemId, level)
          end
        })
      end
    else
      local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
      if ScriptCtrl then
        ScriptCtrl.widgets.contentBox:showBrowserPanel(false)
      end
      if nLibrary == 9 then
        local function callback(itemdef)
          print("DeveloperScriptItem_OnOpenIDLibrary:callback:")
          
          if itemdef then
            print(itemdef)
            local itemId = itemdef.ItemID
            local level
            ScriptCtrl.view:SendItemIdToWeb(itemId, level)
          else
            threadpool:wait(1)
            if ScriptCtrl then
              ScriptCtrl.widgets.contentBox:showBrowserPanel(true)
            end
          end
        end
        
        local param = {}
        param.callBack = callback
        param.disableOperateUI = true
        param.fromScriptEditor = true
        threadpool:work(function(param)
          threadpool:wait(0.1)
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/ugc_triggerstore"
          })
          GetInst("MiniUIManager"):OpenUI("TriggerStoreMain", "miniui/miniworld/ugc_triggerstore", "NewTriggerStoreAutoGen", param)
        end, param)
      elseif nLibrary == 10 then
        local tmparam = {}
        
        local function callback(modStr)
          modStr = modStr or ""
          if SSMgrShopModel:checkModeLockInEdit(modStr) then
            SSMgrShopModel:addModelInEdit(modStr)
          end
          modStr = "[[" .. modStr .. "]]"
          ScriptCtrl.view:SendItemIdToWeb(modStr, nil)
        end
        
        tmparam.callback = callback
        GetInst("UIManager"):Open("AllModelSelector", tmparam)
      elseif nLibrary == 11 then
        if UIEditorDef and UIEditorDef then
          local param = {}
          param.openType = 2
          
          function param.callbackSelectItem(_type, _url, b_add, resid)
            if resid then
              local str = "[[" .. resid .. "]]"
              ScriptCtrl.view:SendItemIdToWeb(str, nil)
            else
              ScriptCtrl.widgets.contentBox:showBrowserPanel(true)
            end
          end
          
          UIEditorDef:openUI(1, param)
        end
      elseif nLibrary == 12 then
        local param = {}
        param.useLibrary = 13
        
        function param.callback(uiid)
          if uiid == nil then
            ScriptCtrl.widgets.contentBox:showBrowserPanel(true)
          else
            local str = "[[" .. uiid .. "]]"
            ScriptCtrl.view:SendItemIdToWeb(str, nil)
          end
        end
        
        GetInst("MiniUIManager"):OpenUI("SpecialEffectFrame", "miniui/miniworld/ugc_specialeffect", "SpecialEffectFrameAutoGen", param)
      elseif nLibrary == 13 then
        local param = {}
        param.useLibrary = 13
        
        function param.callback(uiid)
          if uiid == nil or uiid == 0 then
            ScriptCtrl.widgets.contentBox:showBrowserPanel(true)
            return
          else
            threadpool:work(function(uiid)
              local data = {}
              data.uiid = uiid
              
              function data.callback(param)
                local str = "[[" .. uiid .. "]]"
                local str2 = "[[" .. param.id .. "]]"
                ScriptCtrl.view:SendItemIdToWeb(str, str2)
              end
              
              data.uiTypesTab = {}
              if UIEditorDef and UIEditorDef.ui_editor_choose_component then
                UIEditorDef:ui_editor_choose_component(data)
              end
            end, uiid)
          end
        end
        
        GetInst("MiniUIManager"):OpenUI("SpecialEffectFrame", "miniui/miniworld/ugc_specialeffect", "SpecialEffectFrameAutoGen", param)
      elseif nLibrary == 14 then
        local param = {}
        param.useLibrary = 13
        
        function param.callback(uiid)
          if uiid == nil or uiid == 0 then
            ScriptCtrl.widgets.contentBox:showBrowserPanel(true)
            return
          else
            local data = {}
            data.uiid = uiid
            
            function data.callback(param)
              local str = "[[" .. uiid .. "]]"
              local str2 = "[[" .. uiid .. "-" .. (param.stateIndex or "") .. "]]"
              ScriptCtrl.view:SendItemIdToWeb(str, str2)
            end
            
            if UIEditorDef and UIEditorDef.ui_editor_choose_state then
              UIEditorDef:ui_editor_choose_state(data)
            end
          end
        end
        
        GetInst("MiniUIManager"):OpenUI("SpecialEffectFrame", "miniui/miniworld/ugc_specialeffect", "SpecialEffectFrameAutoGen", param)
      elseif nLibrary == 15 then
        local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
        if ScriptCtrl then
          ScriptCtrl:SelectDisplayboard()
        end
      elseif nLibrary == 16 then
        threadpool:work(function(param)
          threadpool:wait(0.1)
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/ugc_sceneeditor"
          })
          GetInst("MiniUIManager"):OpenUI("UgcBluePrintList", "miniui/miniworld/ugc_sceneeditor", "UgcBluePrintListAutoGen", {
            fromEditScript = true,
            disableOperateUI = true,
            callback = function(type, key)
              if not type or not key then
                ScriptCtrl.widgets.contentBox:showBrowserPanel(true)
              else
                local id = string.format("[[%d,%s]]", type, key)
                ScriptCtrl.view:SendItemIdToWeb(id, nil)
              end
            end
          })
        end)
      end
    end
  end
end

function DeveloperScriptEditor_OnEscapeEvent()
  local currCtrl
  if IsUIFrameShown("ScriptDeveloperResourceLib") then
    currCtrl = GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib")
  else
    currCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
    if not GetInst("MiniUIManager"):IsShown("DeveloperScriptEditorAutoGen") then
      currCtrl = nil
    end
  end
  if currCtrl then
    currCtrl:CloseBtnClick(true)
  end
end

function DeveloperScriptEditor_OnContentSaved(content)
  local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
  if GetInst("MiniUIManager"):IsShown("DeveloperScriptEditorAutoGen") then
    ScriptCtrl:OnContentSaved(content)
  end
end
