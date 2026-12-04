local AIEditorSelectorLeftGoTo = ClassEx("AIEditorSelectorLeftGoTo", ClassList.AIEditorSelectorLeftCommon)

function AIEditorSelectorLeftGoTo:Init(param)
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
    [5] = "item",
    [11] = "color",
    [17] = "qqmisuc"
  }
  self.m_GoToConfig = {
    region = {
      name = GetS(14522),
      openfunc = function()
        local needReset = GetInst("SceneEditorUIDataCenter"):GetGameType() == SceneEditorUIDef.GAME_TYPE.CREATE
        GetInst("AIEditorInterface"):HideEditorView()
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
            GetInst("AIEditorInterface"):ShowEditorView()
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
        GetInst("AIEditorInterface"):HideEditorView()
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
            GetInst("AIEditorInterface"):ShowEditorView()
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
        GetInst("AIEditorInterface"):HideEditorView()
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
            GetInst("AIEditorInterface"):ShowEditorView()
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
        GetInst("AIEditorInterface"):HideEditorView()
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
            GetInst("AIEditorInterface"):ShowEditorView()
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
        return value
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
    }
  }
end

function AIEditorSelectorLeftGoTo:OnShow(paramData, isInit)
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

function AIEditorSelectorLeftGoTo:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self:UnRegisterEvent()
end

function AIEditorSelectorLeftGoTo:OnRemove()
end

function AIEditorSelectorLeftGoTo:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.titleText = self.mainPanel:getChild("title")
  self.widgets.gotoBtn = self.mainPanel:getChild("gotoBtn")
end

function AIEditorSelectorLeftGoTo:RegisterEvent()
  self.evKeyGotoBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.gotoBtn, UIEventType_Click, function(obj, context)
    self:OnGoToBtnClicked(context)
    if GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_recover, true)
    end
  end)
end

function AIEditorSelectorLeftGoTo:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.gotoBtn, self.evKeyGotoBtnClick)
end

function AIEditorSelectorLeftGoTo:OnGoToBtnClicked(context)
  local key = self.goToType[self.paramData.itype]
  local cfg = self.m_GoToConfig[key]
  if cfg and cfg.openfunc then
    local ret, str = pcall(cfg.openfunc)
    if not ret then
      print("OnGoToBtnClicked goto error ", str)
    end
  end
end

function AIEditorSelectorLeftGoTo:UpdateGotoInfo()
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

function AIEditorSelectorLeftGoTo:OnColorSelectReturn(color)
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
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
end

function AIEditorSelectorLeftGoTo:OnWorldObjSelectReturn(data)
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
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
  end
end

function AIEditorSelectorLeftGoTo:OnScriptEditReturn(data)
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
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
end

function AIEditorSelectorLeftGoTo:OnShopSelectReturn(data)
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
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
end

function AIEditorSelectorLeftGoTo:OnShopPageSelectReturn(list, max)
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
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
end

function AIEditorSelectorLeftGoTo:OnCustomUIReturn(data)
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
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
end

function AIEditorSelectorLeftGoTo:OnQQMusicSelectReturn(param)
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
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
end

function AIEditorSelectorLeftGoTo:IsVisible()
  return self.mainPanel:isVisible()
end
