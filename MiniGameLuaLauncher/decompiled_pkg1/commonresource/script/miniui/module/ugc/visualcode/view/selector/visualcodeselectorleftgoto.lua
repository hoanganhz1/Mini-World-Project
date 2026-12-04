local VisualCodeSelectorLeftGoTo = ClassEx("VisualCodeSelectorLeftGoTo", ClassList.VisualCodeSelectorLeftCommon)

function VisualCodeSelectorLeftGoTo:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.result = nil
  self:LinkUI()
  self.goToType = {
    [1] = "region",
    [2] = "location",
    [3] = "monster",
    [4] = "displayBoard",
    [5] = "item",
    [11] = "color",
    [14] = "customUIComponent",
    [16] = "customUIState",
    [17] = "qqmisuc",
    [18] = "shop",
    [24] = "shopPage"
  }
  self.m_GoToConfig = {
    region = {
      name = GetS(14522),
      openfunc = function()
        local needReset = GetInst("SceneEditorUIDataCenter"):GetGameType() == SceneEditorUIDef.GAME_TYPE.CREATE
        GetInst("VisualCodeInterface"):HideView()
        local param = {
          mode = SceneEditorUIDef.EDIT_MODE.OBJ_SELECT,
          objSelectType = SceneEditorUIDef.OBJTYPE.AREA,
          callback = function(result)
            if needReset then
              local param = {
                gameType = SceneEditorUIDef.GAME_TYPE.CREATE
              }
              GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
            end
            self:OnWorldObjSelectReturn(result)
            GetInst("VisualCodeInterface"):OpenView()
          end
        }
        GetInst("SceneEditorUIDataCenter"):SetSpecialMode(param)
        if needReset then
          local param = {
            gameType = SceneEditorUIDef.GAME_TYPE.BUILD
          }
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
        end
        if GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
          local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframeAutoGen")
          if ctrl then
            ctrl:Refresh()
          end
        else
          GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
        end
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetTriggerObjName(VisualCodeDef.selectorObj.Area, value)
      end
    },
    location = {
      name = GetS(14523),
      openfunc = function()
        local needReset = GetInst("SceneEditorUIDataCenter"):GetGameType() == SceneEditorUIDef.GAME_TYPE.CREATE
        GetInst("VisualCodeInterface"):HideView()
        local param = {
          mode = SceneEditorUIDef.EDIT_MODE.OBJ_SELECT,
          objSelectType = SceneEditorUIDef.OBJTYPE.POS,
          callback = function(result)
            if needReset then
              local param = {
                gameType = SceneEditorUIDef.GAME_TYPE.CREATE
              }
              GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
            end
            self:OnWorldObjSelectReturn(result)
            GetInst("VisualCodeInterface"):OpenView()
          end
        }
        GetInst("SceneEditorUIDataCenter"):SetSpecialMode(param)
        if needReset then
          local param = {
            gameType = SceneEditorUIDef.GAME_TYPE.BUILD
          }
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
        end
        if GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
          local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
          if ctrl then
            ctrl:Refresh()
          end
        else
          GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
        end
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetTriggerObjName(VisualCodeDef.selectorObj.Pos, value)
      end
    },
    monster = {
      name = GetS(14524),
      openfunc = function()
        local needReset = GetInst("SceneEditorUIDataCenter"):GetGameType() == SceneEditorUIDef.GAME_TYPE.CREATE
        GetInst("VisualCodeInterface"):HideView()
        local param = {
          mode = SceneEditorUIDef.EDIT_MODE.OBJ_SELECT,
          objSelectType = SceneEditorUIDef.OBJTYPE.ACTOR_EGG,
          callback = function(result)
            if needReset then
              local param = {
                gameType = SceneEditorUIDef.GAME_TYPE.CREATE
              }
              GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
            end
            self:OnWorldObjSelectReturn(result)
            GetInst("VisualCodeInterface"):OpenView()
          end
        }
        GetInst("SceneEditorUIDataCenter"):SetSpecialMode(param)
        if needReset then
          local param = {
            gameType = SceneEditorUIDef.GAME_TYPE.BUILD
          }
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
        end
        if GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
          local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframeAutoGen")
          if ctrl then
            ctrl:Refresh()
          end
        else
          GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
        end
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetTriggerObjName(VisualCodeDef.selectorObj.Creature, value)
      end
    },
    item = {
      name = GetS(300362),
      openfunc = function()
        local needReset = GetInst("SceneEditorUIDataCenter"):GetGameType() == SceneEditorUIDef.GAME_TYPE.CREATE
        GetInst("VisualCodeInterface"):HideView()
        local param = {
          mode = SceneEditorUIDef.EDIT_MODE.OBJ_SELECT,
          objSelectType = SceneEditorUIDef.OBJTYPE.ITEM,
          callback = function(result)
            if needReset then
              local param = {
                gameType = SceneEditorUIDef.GAME_TYPE.CREATE
              }
              GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
            end
            self:OnWorldObjSelectReturn(result)
            GetInst("VisualCodeInterface"):OpenView()
          end
        }
        GetInst("SceneEditorUIDataCenter"):SetSpecialMode(param)
        if needReset then
          local param = {
            gameType = SceneEditorUIDef.GAME_TYPE.BUILD
          }
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
        end
        if GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
          local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframeAutoGen")
          if ctrl then
            ctrl:Refresh()
          end
        else
          GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
        end
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetTriggerObjName(VisualCodeDef.selectorObj.Item, value)
      end
    },
    displayBoard = {
      name = GetS(14539),
      openfunc = function()
        local needReset = GetInst("SceneEditorUIDataCenter"):GetGameType() == SceneEditorUIDef.GAME_TYPE.CREATE
        GetInst("VisualCodeInterface"):HideView()
        local param = {
          mode = SceneEditorUIDef.EDIT_MODE.OBJ_SELECT,
          objSelectType = SceneEditorUIDef.OBJTYPE.DISPLAYBOARD,
          callback = function(result)
            if needReset then
              local param = {
                gameType = SceneEditorUIDef.GAME_TYPE.CREATE
              }
              GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
            end
            self:OnWorldObjSelectReturn(result)
            GetInst("VisualCodeInterface"):OpenView()
          end
        }
        GetInst("SceneEditorUIDataCenter"):SetSpecialMode(param)
        if needReset then
          local param = {
            gameType = SceneEditorUIDef.GAME_TYPE.BUILD
          }
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, param)
        end
        if GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
          local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframeAutoGen")
          if ctrl then
            ctrl:Refresh()
          end
        else
          GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
        end
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetTriggerObjName(VisualCodeDef.selectorObj.DisplayBoard, value)
      end
    },
    color = {
      name = GetS(111911),
      openfunc = function()
        local curColor = "-1"
        if self.result and #self.result > 2 then
          curColor = string.sub(self.result, 3)
        elseif self.paramData and self.paramData.defaultValue then
          curColor = string.sub(self.paramData.defaultValue, 3)
        end
        SceneEditorUIInterface:OpenUI("PaletteFrameMain", "miniui/miniworld/PaletteFrame", "PaletteFrameAutoGen", {
          selecttype = 1,
          callback = function(result)
            self:OnColorSelectReturn(result)
          end,
          curColor = curColor
        })
      end,
      getDefaultName = function(value)
        local colorStr = ""
        if type(value) == "number" then
          colorStr = string.format("%x", value)
        elseif type(value) == "string" then
          if string.sub(value, 1, 2) == "0x" or string.sub(value, 1, 2) == "0X" then
            colorStr = string.sub(value, 3)
          else
            colorStr = value
          end
        else
          return value
        end
        local lackLen = 6 - string.len(colorStr)
        if 0 < lackLen then
          for i = 1, lackLen do
            colorStr = "0" .. colorStr
          end
        else
          colorStr = string.sub(colorStr, 1, 6)
        end
        return "0x" .. colorStr
      end
    },
    customUIComponent = {
      name = GetS(100967),
      openfunc = function()
        local uuid = self.paramData.projectID
        if uuid == nil then
          uuid = GetInst("VisualCodeUIHelper"):GetCurUUID()
        end
        local data = {}
        data.uiid = uuid
        
        function data.callback(param)
          local str = "[[" .. uuid .. "]]"
          local str2 = "[[" .. param.id .. "]]"
          print("select customUIComponent  ", param)
          self:OnCustomUIReturn({
            uuid = uuid,
            element = param.id
          })
        end
        
        local uiTypesTab = {}
        if self.paramData.parentblock == 3190002 or self.paramData.parentblock == 3190005 or self.paramData.parentblock == 3190021 then
          uiTypesTab = {3, 7}
        elseif self.paramData.parentblock == 3190003 or self.paramData.parentblock == 3190004 then
          uiTypesTab = {2, 4}
        elseif self.paramData.parentblock == 1120006 or self.paramData.parentblock == 1120007 then
          uiTypesTab = {4}
        elseif self.paramData.parentblock == 1120008 then
          uiTypesTab = {7}
        elseif self.paramData.parentblock == 2150001 then
          uiTypesTab = {4, 7}
        else
          uiTypesTab = {
            2,
            3,
            4,
            7
          }
        end
        data.uiTypesTab = uiTypesTab
        if UIEditorDef and UIEditorDef.ui_editor_choose_component then
          UIEditorDef:ui_editor_choose_component(data)
        end
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.element, value)
      end
    },
    customUIState = {
      name = GetS(100940),
      openfunc = function()
        local uuid = self.paramData.projectID
        local data = {}
        data.uiid = uuid
        
        function data.callback(param)
          local str = uuid
          local str2 = uuid .. "-" .. (param.stateIndex or "")
          self:OnCustomUIReturn({uuid = uuid, state = str2})
        end
        
        if UIEditorDef and UIEditorDef.ui_editor_choose_state then
          UIEditorDef:ui_editor_choose_state(data)
        end
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.uistatus, value)
      end
    },
    script = {
      name = GetS(13002),
      openfunc = function()
        local function callback(scriptData)
          self:OnScriptEditReturn(scriptData)
        end
        
        local data = {title = "", content = ""}
        if self.scriptData and self.scriptData.title and self.scriptData.content then
          data.content = self.scriptData.content or ""
          data.title = self.scriptData.title or ""
        end
        local param = {}
        param.scriptType = "action"
        param.scriptData = data
        param.callback = callback
        GetInst("MiniUIManager"):OpenUI("developerScriptEditor", "miniui/miniworld/ugc_developerScriptEdtior", "DeveloperScriptEditorAutoGen", param)
      end
    },
    shop = {
      name = GetS(3745),
      openfunc = function()
        local function callback(itemdef)
          print("DeveloperEditTriggerDetailCtrl:OpenDevGoodsFrame ", itemdef)
          
          self:OnShopSelectReturn(itemdef)
        end
        
        local param = {}
        param.callBack = callback
        param.disableOperateUI = true
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/ugc_triggerstore"
        })
        GetInst("MiniUIManager"):OpenUI("TriggerStoreMain", "miniui/miniworld/ugc_triggerstore", "NewTriggerStoreAutoGen", param)
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.shop, value)
      end
    },
    qqmisuc = {
      name = GetS(37035),
      openfunc = function()
        local function callback(param)
          self:OnQQMusicSelectReturn(param)
        end
        
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/QQMusicPlayer"
        })
        GetInst("MiniUIManager"):OpenUI("QQMusicTrigger", "miniui/miniworld/QQMusicPlayer", "QQMusicTriggerAutoGen", {callbackSelectMusic = callback})
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.qqmisuc, value)
      end
    },
    shopPage = {
      name = GetS(3745),
      openfunc = function()
        local function callback(list, max)
          self:OnShopPageSelectReturn(list, max)
        end
        
        local param = {}
        param.callBack = callback
        param.disableOperateUI = true
        param.isSelectTag = true
        param.selectValue = self.scriptData.content
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/ugc_triggerstore"
        })
        GetInst("MiniUIManager"):OpenUI("TriggerStoreMain", "miniui/miniworld/ugc_triggerstore", "NewTriggerStoreAutoGen", param)
      end,
      getDefaultName = function(value)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.shopPage, value)
      end
    }
  }
end

function VisualCodeSelectorLeftGoTo:OnShow(paramData, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self:RegisterEvent()
  if isInit then
    self.widgets.gotoBtn:setText(" ")
    if paramData then
      self.paramData = paramData
      local key = self.goToType[self.paramData.itype]
      if (key == "customUIComponent" or key == "customUIState") and self.paramData.projectID == 40016 then
        self.paramData.projectID = GetInst("VisualCodeUIHelper"):GetCurUUID()
      end
      self:UpdateGotoInfo()
    end
  end
end

function VisualCodeSelectorLeftGoTo:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self:UnRegisterEvent()
end

function VisualCodeSelectorLeftGoTo:OnRemove()
end

function VisualCodeSelectorLeftGoTo:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.titleText = self.mainPanel:getChild("title")
  self.widgets.gotoBtn = self.mainPanel:getChild("gotoBtn")
end

function VisualCodeSelectorLeftGoTo:RegisterEvent()
  self.evKeyGotoBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.gotoBtn, UIEventType_Click, function(obj, context)
    self:OnGoToBtnClicked(context)
    if GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_recover, true)
    end
  end)
end

function VisualCodeSelectorLeftGoTo:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.gotoBtn, self.evKeyGotoBtnClick)
end

function VisualCodeSelectorLeftGoTo:OnGoToBtnClicked(context)
  local key = self.goToType[self.paramData.itype]
  local cfg = self.m_GoToConfig[key]
  if cfg and cfg.openfunc then
    local ret, str = pcall(cfg.openfunc)
    if not ret then
      print("OnGoToBtnClicked goto error ", str)
    end
  end
end

function VisualCodeSelectorLeftGoTo:UpdateGotoInfo()
  if not self.paramData then
    return
  end
  local key = self.goToType[self.paramData.itype]
  local cfg = self.m_GoToConfig[key]
  if cfg then
    self.widgets.titleText:setText(cfg.name)
  end
  self.scriptData = {
    title = self.paramData.scriptTitle,
    content = self.paramData.defaultValue
  }
  if self.paramData.scriptTitle then
    self.widgets.gotoBtn:setText(self.paramData.scriptTitle)
  end
  if cfg and cfg.getDefaultName and self.paramData.defaultValue then
    local defaultName = cfg.getDefaultName(self.paramData.defaultValue)
    if defaultName then
      self.widgets.gotoBtn:setText(defaultName)
    end
  end
end

function VisualCodeSelectorLeftGoTo:OnColorSelectReturn(color)
  if color then
    if color == "-1" then
      self.result = "0x" .. string.upper(ColorTable[math.random(1, #ColorTable)])
    else
      self.result = "0x" .. string.upper(color)
    end
  else
    self.result = self.paramData.defaultValue
  end
  self.widgets.gotoBtn:setText(self.result)
  local paramList = {
    paramid = self.paramData.paramId,
    valuetype = self.paramData.valueType,
    value = self.result
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftGoTo:OnWorldObjSelectReturn(data)
  if not data then
    return
  end
  if data.uuid then
    self.result = data.uuid
    self.widgets.gotoBtn:setText(data.resourceName)
    local paramList = {
      paramid = self.paramData.paramId,
      valuetype = self.paramData.valueType,
      value = self.result
    }
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
  end
end

function VisualCodeSelectorLeftGoTo:OnScriptEditReturn(data)
  if not data then
    return
  end
  if not self.scriptData then
    self.scriptData = {}
  end
  self.scriptData.title = data.title
  self.scriptData.content = data.content
  self.widgets.gotoBtn:setText(self.scriptData.title)
  self.result = self.scriptData.content
  local paramList = {
    paramid = self.paramData.paramId,
    valuetype = self.paramData.valueType,
    value = self.result,
    scriptTitle = self.scriptData.title
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftGoTo:OnShopSelectReturn(data)
  if not data then
    return
  end
  self.result = data.ItemID or 0
  self.widgets.gotoBtn:setText(data.Name or "")
  local paramList = {
    paramid = self.paramData.paramId,
    valuetype = self.paramData.valueType,
    value = self.result
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftGoTo:OnShopPageSelectReturn(list, max)
  if not list or not max then
    return
  end
  local result = tostring(max) .. "#"
  for i = 1, #list do
    if i == #list then
      result = result .. tostring(list[i])
    else
      result = result .. tostring(list[i]) .. ","
    end
  end
  self.result = result
  self.scriptData.content = result
  self.paramData.defaultValue = result
  local key = self.goToType[self.paramData.itype]
  local cfg = self.m_GoToConfig[key]
  if cfg and cfg.getDefaultName and result then
    local defaultName = cfg.getDefaultName(result)
    if defaultName then
      self.widgets.gotoBtn:setText(defaultName)
    end
  end
  local paramList = {
    paramid = self.paramData.paramId,
    valuetype = self.paramData.valueType,
    value = self.result
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftGoTo:OnCustomUIReturn(data)
  if not data then
    return
  end
  local name = ""
  if data.element then
    local obj = UIProjectLibMgr:FindNodeById(data.element)
    if obj then
      name = obj:GetName()
      if name == "" then
        name = "\230\156\170\229\145\189\229\144\141\229\133\131\228\187\182"
      end
    end
    self.result = data.element
  elseif data.state then
    if UIProjectLibMgr and UIProjectLibMgr.GetProjcet then
      local ret = {}
      local ix = string.find(data.state, "-")
      if ix then
        ret[1] = string.sub(data.state, 1, ix - 1)
        ret[2] = string.sub(data.state, ix + 1)
        if ret and ret[1] and ret[2] then
          local obj = UIProjectLibMgr:FindNodeById(ret[1])
          if obj and obj:HasControllerPage(ret[2]) then
            name = ret[2]
            self.result = data.state
          end
        end
      end
    end
  elseif data.uuid then
    if UIProjectLibMgr and UIProjectLibMgr.GetProjcet then
      local project = UIProjectLibMgr:GetProjcet(1, data.uuid)
      if project then
        name = project:GetName()
        if name == "" then
          name = "\230\156\170\229\145\189\229\144\141\231\149\140\233\157\162"
        end
      end
    end
    self.result = data.uuid
  end
  self.widgets.gotoBtn:setText(name)
  local paramList = {
    paramid = self.paramData.paramId,
    valuetype = self.paramData.valueType,
    value = self.result
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftGoTo:OnQQMusicSelectReturn(param)
  if not param then
    return
  end
  if param.musicId and param.musicName and param.authName then
    self.result = param.musicId .. "|" .. param.musicName .. "|" .. param.authName
  end
  self.widgets.gotoBtn:setText(param.musicName)
  local paramList = {
    paramid = self.paramData.paramId,
    valuetype = self.paramData.valueType,
    value = self.result
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftGoTo:IsVisible()
  return self.mainPanel:isVisible()
end
