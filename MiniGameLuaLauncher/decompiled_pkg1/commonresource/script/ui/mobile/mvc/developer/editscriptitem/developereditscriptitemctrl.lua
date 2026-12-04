local DeveloperEditScriptItemCtrl = Class("DeveloperEditScriptItemCtrl", ClassList.UIBaseCtrl)

function DeveloperEditScriptItemCtrl:Create(param)
  return ClassList.DeveloperEditScriptItemCtrl.new(param)
end

function DeveloperEditScriptItemCtrl:Init(param)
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
  self.define.apiHideIconSizeX = 20
  self.define.apiHideIconSizeY = 35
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

function DeveloperEditScriptItemCtrl:Start()
  self.model:OrganizeAPIListData()
  local apiListData = self.model:GetAPIListData()
  local apiListOpenStateList = self.model:GetApiTypeOpenStateList()
  self.view:UpdateAPIInfo(apiListData, apiListOpenStateList)
end

function DeveloperEditScriptItemCtrl:Refresh()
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
      self.view.nameText:SetText(scriptData.title)
    end
    if self.define.TestHtmlEditor then
      GetInst("BrowserReferenceHandle"):InitCefBrowser(true)
    end
    self.define.loadHtmlFlag = GetInst("BrowserReferenceHandle"):HasInitCefBrowser()
  else
    self.view:UpdateScriptInfo(scriptData)
    self.view:UpdateRow()
    self.view:UpdatePanelPos()
    local cursor = self.model:GetScriptCursor()
    self.view:SetScriptCursor(cursor)
  end
  self.view:UpdateButtonInfo(self.model:GetIncomingParam().owid)
end

function DeveloperEditScriptItemCtrl:Reset()
end

function DeveloperEditScriptItemCtrl:CloseBtnClicked(forceClose)
  local function DoCloseFunc(content)
    if self.define.TestHtmlEditor and self.define.loadHtmlFlag then
      self:EditContentFocusLost(content)
      
      local cursor = self.view.contentBox:GetCursor()
      self.model:SetScriptCursor(cursor)
    end
    self.model:SaveScriptData()
    if self.model:GetIncomingParam().scriptCtrl then
      self.model:GetIncomingParam().scriptCtrl.model:OrganizeDataList()
      self.model:GetIncomingParam().scriptCtrl:RefreshItem()
    end
    GetInst("UIManager"):Close(self.define.uiName)
  end
  
  if forceClose then
    DoCloseFunc()
    return
  end
  if self.model:GetIncomingParam().owid ~= nil then
    self:HideWebEditor()
    local strType = MessageBoxEx(4, GetS(25220), "")
    if strType and strType == "ok" or strType == "close" then
      self:ShowWebEditor()
    else
      DoCloseFunc()
      return
    end
  else
    local content = self.view.contentBox:GetText()
    local func, errlog = loadstring(content)
    if not func then
      if self.define.TestHtmlEditor then
        self.view.contentBox:Hide()
      end
      
      local function callback(flag, data)
        if flag == "right" then
          DoCloseFunc(content)
        else
          self:ShowContentEditor()
        end
      end
      
      errlog = "#cff0000" .. errlog .. "#n"
      MessageBox(42, errlog, callback, nil)
    else
      DoCloseFunc(content)
    end
  end
end

function DeveloperEditScriptItemCtrl:GotoWebPageBtnClicked()
end

function DeveloperEditScriptItemCtrl:ImportScriptBtnClicked()
  print("ImportScriptBtnClicked:")
  local contentText = self.view.contentBox:GetText()
  local filedata = GetInst("ScriptImportCtrl"):LoadScript()
  local confirmImport = false
  if filedata and filedata ~= "" then
    if contentText and contentText ~= "" then
      if self.define.TestHtmlEditor then
        self.view.contentBox:Hide()
      end
      local desc1 = ""
      local desc2 = GetS(13217)
      local strType = MessageBoxEx(1, desc1, desc2)
      print("strType = ", strType)
      if strType and strType == "ok" then
        print("ok:")
        confirmImport = true
      end
      self:ShowContentEditor()
    else
      confirmImport = true
    end
    if confirmImport then
      print("cover:")
      self.view.contentBox:SetText(filedata)
      self:EditContentFocusLost(filedata)
      self.view:UpdateRow()
      self.view:UpdatePanelPos()
    end
  end
end

function DeveloperEditScriptItemCtrl:SaveBtnClicked()
  self:CloseBtnClicked()
end

function DeveloperEditScriptItemCtrl:ClearBtnClicked()
  if self.define.TestHtmlEditor then
    self.view.contentBox:Hide()
  end
  local strDesc = GetS(13219)
  local strType = MessageBoxEx(1, "", strDesc)
  if strType and strType == "ok" then
    self.view.contentBox:SetText("")
    self:EditContentFocusLost("")
    self.view:UpdateRow()
    self.view:SetScriptCursor("0, 0")
  end
  self:ShowContentEditor()
end

function DeveloperEditScriptItemCtrl:EditTitleFocusGained()
end

function DeveloperEditScriptItemCtrl:EditTitleFocusLost()
  local titleText = self.view.nameText:GetText()
  self.model:SetScriptDataTitle(titleText)
end

function DeveloperEditScriptItemCtrl:EditContentFocusGained()
  self.model:SetScriptContentFocusGained(true)
end

function DeveloperEditScriptItemCtrl:EditContentFocusLost(contentText)
  self.model:SetScriptContentFocusGained(false)
  contentText = contentText or self.view.contentBox:GetText()
  self.model:SetScriptDataContent(contentText)
end

function DeveloperEditScriptItemCtrl:EditContentTextSet()
  local focusGained = self.model:GetScriptContentFocusGained()
  if focusGained then
    self.view:UpdateRow()
  end
end

function DeveloperEditScriptItemCtrl:EditContentTabPressed()
  local focusGained = self.model:GetScriptContentFocusGained()
  if focusGained then
    self.view:AddTabStringToContentBox()
  end
end

function DeveloperEditScriptItemCtrl:APIListBtnClicked()
  local isShowAPIPanel = self.model:GetIsShowAPIPanel()
  if not isShowAPIPanel then
    self.model:SetIsShowAPIPanel(true)
    self.view:ShowAPIPanel()
    local isShowAPIDetailPanel = self.model:GetIsShowAPIDetailPanel()
    if isShowAPIDetailPanel then
      self.view:ShowAPIDetailPanel()
    end
  else
    self.model:SetIsShowAPIPanel(false)
    self.view:HideAPIPanel()
    self.view:HideAPIDetailPanel(true)
  end
end

function DeveloperEditScriptItemCtrl:HideAPIBtnClicked()
  local isShowAPIDetailPanel = self.model:GetIsShowAPIDetailPanel()
  if isShowAPIDetailPanel then
    self.model:SetIsShowAPIDetailPanel(false)
    self.view:HideAPIDetailPanel()
  else
    self.model:SetIsShowAPIPanel(false)
    self.view:HideAPIPanel()
  end
end

function DeveloperEditScriptItemCtrl:APIBtnClicked()
  local index = this:GetClientID()
  local apiType = math.floor(index / self.define.apiBaseID)
  local apiIndex = index % self.define.apiBaseID
  local apiListData = self.model:GetAPIListData()
  local apiTypeData = apiListData[apiType]
  if apiTypeData then
    local apiData = apiTypeData[apiIndex]
    if apiData then
      self.model:SetIsShowAPIDetailPanel(true)
      self.view:ShowSelectAPI(apiType, apiIndex)
      self.view:ShowAPIDetailPanel()
      self.view:UpdateAPIDetailInfo(apiData)
    end
  end
end

function DeveloperEditScriptItemCtrl:APITypeBtnClicked()
  local index = this:GetClientID()
  local stateList = self.model:GetApiTypeOpenStateList()
  local state = not stateList[index]
  self.model:SetApiTypeOpenState(state, index)
  local apiListData = self.model:GetAPIListData()
  stateList = self.model:GetApiTypeOpenStateList()
  self.view:SetApiTypeOpenState(state, index)
  self.view:UpdateAPIInfo(apiListData, stateList)
end

function DeveloperEditScriptItemCtrl:APIExampleBtnClicked()
end

function DeveloperEditScriptItemCtrl:APIUseBtnClicked()
end

function DeveloperEditScriptItemCtrl:SearchCancelBtnClicked()
end

function DeveloperEditScriptItemCtrl:ShowContentEditor()
  local scriptView = getglobal("DeveloperEditScriptItem")
  if scriptView and scriptView:IsShown() then
    self.view.contentBox:Show()
  end
end

function DeveloperEditScriptItemCtrl:ShowWebEditor()
  if self.define.TestHtmlEditor and self.define.refedit and self.define.loadHtmlFlag then
    self:ShowContentEditor()
  end
end

function DeveloperEditScriptItemCtrl:HideWebEditor()
  if self.define.TestHtmlEditor and self.define.refedit and self.define.loadHtmlFlag then
    self.view.contentBox:Hide()
  end
end

function DeveloperEditScriptItemCtrl:OnBrowserCreated()
  self.define.loadHtmlFlag = true
  self:ShowContentEditor()
  self:Refresh()
  ShowLoadLoopFrame2(false)
end

function DeveloperEditScriptItemCtrl:OnContentSaved(contentText)
  self.model:SetScriptDataContent(contentText)
  self.model:SaveScriptData()
  ShowGameTips(GetS(3940), 3)
end

function DeveloperScriptItem_OnContentSaved(content)
  local ScriptCtrl = GetInst("UIManager"):GetCtrl("DeveloperEditScriptItem")
  if ScriptCtrl then
    ScriptCtrl:OnContentSaved(content)
  end
end

function DeveloperScriptItem_OnEscapeEvent()
  local currCtrl
  if IsUIFrameShown("ScriptDeveloperResourceLib") then
    currCtrl = GetInst("UIManager"):GetCtrl("ScriptDeveloperResourceLib")
  else
    currCtrl = GetInst("UIManager"):GetCtrl("DeveloperEditScriptItem")
  end
  if currCtrl then
    currCtrl:CloseBtnClicked(true)
  end
end

function DeveloperScriptItem_OnOpenIDLibrary(index)
  if index and tonumber(index) then
    local nLibrary = tonumber(index)
    if 0 < nLibrary and nLibrary <= 8 then
      local ScriptCtrl = GetInst("UIManager"):GetCtrl("DeveloperEditScriptItem")
      if ScriptCtrl then
        ScriptCtrl.view.contentBox:ShowBrowserPanel(false)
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
      local ScriptCtrl = GetInst("UIManager"):GetCtrl("DeveloperEditScriptItem")
      if ScriptCtrl then
        ScriptCtrl.view.contentBox:ShowBrowserPanel(false)
      end
      if nLibrary == 9 then
        local LibraryClass = ScriptCtrl.model:GetLibraryClass(nLibrary)
        
        local function callback(itemdef)
          print("DeveloperScriptItem_OnOpenIDLibrary:callback:")
          if itemdef then
            print(itemdef)
            local itemId = itemdef.ItemID
            local level
            ScriptCtrl.view:SendItemIdToWeb(itemId, level)
          end
        end
        
        local param = {}
        param.callBack = callback
        param.disableOperateUI = true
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
              ScriptCtrl.view.contentBox:ShowBrowserPanel(true)
            end
          end
          
          UIEditorDef:openUI(1, param)
        end
      elseif nLibrary == 12 then
        local param = {}
        param.useLibrary = 13
        
        function param.callback(uiid)
          if uiid == nil then
            ScriptCtrl.view.contentBox:ShowBrowserPanel(true)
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
            ScriptCtrl.view.contentBox:ShowBrowserPanel(true)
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
            ScriptCtrl.view.contentBox:ShowBrowserPanel(true)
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
        local ScriptCtrl = GetInst("UIManager"):GetCtrl("DeveloperEditScriptItem")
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
                ScriptCtrl.view.contentBox:ShowBrowserPanel(true)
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

function DeveloperEditScriptItemCtrl:SelectDisplayboard()
  local ugcMode = UGCModeMgr and UGCModeMgr:IsUGCMode()
  local needReset = ugcMode and GetInst("SceneEditorUIDataCenter"):GetGameType() == SceneEditorUIDef.GAME_TYPE.CREATE
  local hasHideResourcePool = false
  local isGlobalTrigger = false
  if GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
    isGlobalTrigger = true
  end
  local UItriggerid
  local paramsss = self.model:GetIncomingParam()
  local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
  local param = {}
  param.useType = 590001
  if paramsss.curType and paramsss.curType.name == "coustomui" then
    UItriggerid = paramsss.curType.require and paramsss.curType.require.coustomuiid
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
      GetInst("UIManager"):Show("uiScriptEdit")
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
      GetInst("SingleEditorFrameManager"):OpenUI()
      GetInst("MiniUIManager"):ShowUI("ModsLibAutoGen")
      if getglobal("MyModsEditorFrame") then
        getglobal("MyModsEditorFrame"):Show()
      end
    end
    if uuid == nil or uuid == 0 then
      GetInst("UIManager"):Show("DeveloperEditScriptItem")
      local ScriptCtrl = GetInst("UIManager"):GetCtrl("DeveloperEditScriptItem")
      if ScriptCtrl then
        ScriptCtrl.view.contentBox:ShowBrowserPanel(true)
      end
    else
      local ScriptCtrl = GetInst("UIManager"):GetCtrl("DeveloperEditScriptItem")
      if ScriptCtrl then
        ScriptCtrl.define.refedit = false
        ScriptCtrl.view:SendItemIdToWeb(uuid, nil)
      end
      GetInst("UIManager"):Show("DeveloperEditScriptItem")
      ScriptCtrl.define.refedit = true
    end
  end
  
  if isGlobalTrigger then
    local devToolsCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if devToolsCtrl then
      devToolsCtrl:CloseBtnClicked()
    end
  elseif UItriggerid then
    getglobal("DevToolsDETriggerDebugFrame"):Hide()
    GetInst("UIManager"):Hide("uiScriptEdit")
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
    GetInst("SingleEditorFrameManager"):CloseUI()
    GetInst("MiniUIManager"):HideUI("ModsLibAutoGen")
    if getglobal("MyModsEditorFrame") then
      getglobal("MyModsEditorFrame"):Hide()
    end
    if ugcMode and GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") then
      hasHideResourcePool = true
      GetInst("MiniUIManager"):HideUI("SceneEditorResourceMainFrameAutoGen")
    end
  end
  GetInst("UIManager"):Hide("DeveloperEditScriptItem")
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
