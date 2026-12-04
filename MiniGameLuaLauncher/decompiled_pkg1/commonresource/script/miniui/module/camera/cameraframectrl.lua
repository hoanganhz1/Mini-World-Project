local CameraFrameCtrl = Class("CameraFrameCtrl", ClassList.UIBaseCtrl)

function CameraFrameCtrl:Create(param)
  return ClassList.CameraFrameCtrl.new(param)
end

function CameraFrameCtrl:Init(param)
  self.define.foldAll = false
  self.define.foldAdvance = true
  self.define.isEditMode = true
  self.define.lastViewMode = nil
  self.define.isShowUi = false
  self.define.isSightMode = false
  self.define.maxOptionIndex = 7
  self.define.isFromUGCCameraSetting = false
  self.define.isReshow = false
  self.define.isRehide = false
  self.define.curCameraConfig = {}
end

function CameraFrameCtrl:Start()
  self.view:InitView()
end

function CameraFrameCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if param then
    if self.define.foldAll ~= nil then
      self.define.foldAll = param.foldAll
    end
    self.define.isFromUGCCameraSetting = param.isFromUGCCameraSetting
  end
  self.define.lastViewMode = CurMainPlayer:getViewMode()
  CurWorld:setCameraEditState(CAMERA_EDIT_STATE_EDIT)
  local config_saved = CurWorld:getCustomCameraConfig()
  local config_cur = CurMainPlayer:getCurCameraConfig()
  config_cur:copyFrom(config_saved)
  if CCG_SYSTEM_DEFAULT == config_cur:getOption(CAMERA_OPTION_INDEX_CONFIG_SET) then
    self.define.curCameraConfig = self:TableDeepCopy(g_tblDefaultSet[CCG_BACKVIEW])
    CurMainPlayer:resetCameraPos()
    GetDefaultCameraConfig(config_cur, self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET])
    config_saved:copyFrom(config_cur)
  else
    self:SetCurCameraConfig(config_cur)
  end
  self.define.isShowUi = false
  self.define.isSightMode = CurMainPlayer:isSightMode()
  CurMainPlayer:setViewMode(5)
  self.view:RefreshUI()
  UpdateTipsFrame(GetS(6213), 0)
end

function CameraFrameCtrl:Reset()
  local curConfig = CurMainPlayer:getCurCameraConfig()
  local savedConfig = CurWorld:getCustomCameraConfig()
  if CurWorld:getCameraEditState() == CAMERA_EDIT_STATE_TEST then
    CurWorld:setCameraEditState(CAMERA_EDIT_STATE_EDIT)
    CurMainPlayer:applyCurCameraConfig()
  end
  CurWorld:setCameraEditState(CAMERA_EDIT_STATE_NULL)
  CurMainPlayer:setCameraConfigPosition()
  CurMainPlayer:setCameraConfigLookDir()
  curConfig:setFov(self.define.curCameraConfig.fov or 60)
  self.view:ShowConfigFrame(false)
  if not curConfig:isEqual(savedConfig) then
    if IsUGCEditing() then
      local isFromUGCCameraSetting = self.define.isFromUGCCameraSetting
      MessageBox(69, GetS(3629), function(btn)
        if isAbroadEvn() then
          btn = btn == "left" and "right" or "left"
        end
        if btn == "left" then
          CurWorld:getCustomCameraConfig():copyFrom(CurMainPlayer:getCurCameraConfig())
          CurWorld:setGameRule(9, 88, 0)
          CurMainPlayer:setViewMode(0)
          if isFromUGCCameraSetting then
            local mainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
            if mainFrame then
              mainFrame:ChangeGameType(SceneEditorUIDef.GAME_TYPE.CREATE)
              if mainFrame.view and mainFrame.view.editorToolComponents and type(mainFrame.view.editorToolComponents.OnBackBtnClick) == "function" then
                mainFrame.view.editorToolComponents:OnBackBtnClick()
              end
            end
          end
        elseif btn == "right" then
          CurMainPlayer:setViewMode(0)
          if isFromUGCCameraSetting then
            local mainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
            if mainFrame then
              mainFrame:ChangeGameType(SceneEditorUIDef.GAME_TYPE.BUILD)
            end
          end
        end
      end)
    else
      MessageBox(69, GetS(3629), function(btn)
        if btn == "left" then
          CurWorld:getCustomCameraConfig():copyFrom(CurMainPlayer:getCurCameraConfig())
          CurWorld:setGameRule(9, 88, 0)
          CurMainPlayer:setViewMode(5)
        elseif btn == "right" then
          CurMainPlayer:setViewMode(self.define.lastViewMode or 0)
        end
      end)
    end
  else
    CurMainPlayer:setViewMode(0)
  end
end

function CameraFrameCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("CameraFrameAutoGen")
end

function CameraFrameCtrl:TestBtnClicked()
  self.define.isShowUi = false
  CurMainPlayer:setCameraConfigPosition()
  CurMainPlayer:setCameraConfigLookDir()
  CurMainPlayer:applyCurCameraConfig()
  CurWorld:setCameraEditState(CAMERA_EDIT_STATE_TEST)
  self.view:ShowConfigFrame(false)
  self.view.widgets.backBtn:setVisible(true)
  UpdateTipsFrame(GetS(6214), 0)
end

function CameraFrameCtrl:ResetBtnClicked()
  self.define.curCameraConfig = self:TableDeepCopy(g_tblDefaultSet[self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET]])
  GetDefaultCameraConfig(CurMainPlayer:getCurCameraConfig(), self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET])
  CurMainPlayer:resetCameraPos()
  self.view:RefreshUI()
end

function CameraFrameCtrl:BackBtnClicked()
  self.define.isShowUi = true
  CurWorld:setCameraEditState(CAMERA_EDIT_STATE_EDIT)
  self.view.widgets.backBtn:setVisible(false)
  self.view:ShowConfigFrame(true)
end

function CameraFrameCtrl:ShowBtnClicked()
  self.define.foldAll = false
  self.view.widgets.showBtn:setVisible(false)
  self.view:RefreshUI()
end

function CameraFrameCtrl:FoldingBtnClicked()
  self.define.foldAll = true
  self.view:RefreshUI()
end

function CameraFrameCtrl:AdvanceBtnClicked()
  self.define.foldAdvance = not self.define.foldAdvance
  self.view:RefreshUI()
end

function CameraFrameCtrl:OnSliderValueChanged(obj, context)
  local value = self.view.widgets.slider:getValue()
  self.view:UpdateValueText(value)
  self.define.curCameraConfig.fov = value
  CurMainPlayer:setCameraConfigFov(value)
end

function CameraFrameCtrl:ModeLeftBtnClicked()
  local options = g_tblCameraOptions[CAMERA_OPTION_INDEX_CONFIG_SET].options
  local cur_option_index = self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET]
  for i = 1, #options do
    cur_option_index = cur_option_index - 1
    if cur_option_index < 1 then
      cur_option_index = #options
    end
    if options[cur_option_index].option ~= 0 then
      break
    end
  end
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET] = cur_option_index
  CurMainPlayer:setCameraConfigOption(CAMERA_OPTION_INDEX_CONFIG_SET, cur_option_index)
  self.define.curCameraConfig = self:TableDeepCopy(g_tblDefaultSet[cur_option_index])
  GetDefaultCameraConfig(CurMainPlayer:getCurCameraConfig(), self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET])
  CurMainPlayer:resetCameraPos()
  self.view:RefreshUI()
end

function CameraFrameCtrl:ModeRightBtnClicked()
  local options = g_tblCameraOptions[CAMERA_OPTION_INDEX_CONFIG_SET].options
  local cur_option_index = self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET]
  for i = 1, #options do
    cur_option_index = cur_option_index + 1
    if cur_option_index > #options then
      cur_option_index = 1
    end
    if options[cur_option_index].option ~= 0 then
      break
    end
  end
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET] = cur_option_index
  CurMainPlayer:setCameraConfigOption(CAMERA_OPTION_INDEX_CONFIG_SET, cur_option_index)
  self.define.curCameraConfig = self:TableDeepCopy(g_tblDefaultSet[cur_option_index])
  GetDefaultCameraConfig(CurMainPlayer:getCurCameraConfig(), self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET])
  CurMainPlayer:resetCameraPos()
  self.view:RefreshUI()
end

function CameraFrameCtrl:LeftBtnClicked(index)
  local options = g_tblCameraOptions[index].options
  local cur_option_index = self.define.curCameraConfig[index]
  for i = 1, #options do
    cur_option_index = cur_option_index - 1
    if cur_option_index < 1 then
      cur_option_index = #options
    end
    if options[cur_option_index].option ~= 0 then
      break
    end
  end
  self.define.curCameraConfig[index] = cur_option_index
  CurMainPlayer:setCameraConfigOption(index, options[cur_option_index].value)
  self.view:RefreshUI()
end

function CameraFrameCtrl:RightBtnClicked(index)
  local options = g_tblCameraOptions[index].options
  local cur_option_index = self.define.curCameraConfig[index]
  for i = 1, #options do
    cur_option_index = cur_option_index + 1
    if cur_option_index > #options then
      cur_option_index = 1
    end
    if options[cur_option_index].option ~= 0 then
      break
    end
  end
  self.define.curCameraConfig[index] = cur_option_index
  CurMainPlayer:setCameraConfigOption(index, options[cur_option_index].value)
  self.view:RefreshUI()
end

function CameraFrameCtrl:TableDeepCopy(obj)
  local InTable = {}
  
  local function Func(obj)
    if type(obj) ~= "table" then
      return obj
    end
    local NewTable = {}
    InTable[obj] = NewTable
    for k, v in pairs(obj) do
      NewTable[Func(k)] = Func(v)
    end
    return setmetatable(NewTable, getmetatable(obj))
  end
  
  return Func(obj)
end

function CameraFrameCtrl:FindIndexByValue(tbl, value)
  if type(tbl) ~= "table" then
    return -1
  end
  for k, option in pairs(tbl) do
    if option.value == value then
      return k
    end
  end
  return -1
end

function CameraFrameCtrl:SetCurCameraConfig(config)
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_CONFIG_SET] = config:getOption(CAMERA_OPTION_INDEX_CONFIG_SET)
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_CROSSHAIR] = self:FindIndexByValue(g_tblCameraOptions[CAMERA_OPTION_INDEX_CROSSHAIR].options, config:getOption(CAMERA_OPTION_INDEX_CROSSHAIR))
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_MOVEMENT_LIMIT] = self:FindIndexByValue(g_tblCameraOptions[CAMERA_OPTION_INDEX_MOVEMENT_LIMIT].options, config:getOption(CAMERA_OPTION_INDEX_MOVEMENT_LIMIT))
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_CAMERA_MOTION] = self:FindIndexByValue(g_tblCameraOptions[CAMERA_OPTION_INDEX_CAMERA_MOTION].options, config:getOption(CAMERA_OPTION_INDEX_CAMERA_MOTION))
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_ROTATING] = self:FindIndexByValue(g_tblCameraOptions[CAMERA_OPTION_INDEX_ROTATING].options, config:getOption(CAMERA_OPTION_INDEX_ROTATING))
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_ROTATING_LIMIT] = self:FindIndexByValue(g_tblCameraOptions[CAMERA_OPTION_INDEX_ROTATING_LIMIT].options, config:getOption(CAMERA_OPTION_INDEX_ROTATING_LIMIT))
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_FACE] = self:FindIndexByValue(g_tblCameraOptions[CAMERA_OPTION_INDEX_FACE].options, config:getOption(CAMERA_OPTION_INDEX_FACE))
  self.define.curCameraConfig[CAMERA_OPTION_INDEX_AUTO_ZOOM] = self:FindIndexByValue(g_tblCameraOptions[CAMERA_OPTION_INDEX_AUTO_ZOOM].options, config:getOption(CAMERA_OPTION_INDEX_AUTO_ZOOM))
  self.define.curCameraConfig.fov = config:getFov()
end
