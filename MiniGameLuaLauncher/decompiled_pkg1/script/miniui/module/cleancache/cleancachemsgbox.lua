local CleanCacheMsgBox = Class("CleanCacheMsgBox", ClassList.MiniUICommonNodeClass)
CleanCacheMsgBox.CLEAN_TYPE = {}
CleanCacheMsgBox.CLEAN_TYPE.CACHE = 1
CleanCacheMsgBox.CLEAN_TYPE.SKINAVATAR = 2

local function _DebugLog(...)
  if GetClientInfo():isPC() then
    print("CleanCacheMsgBox", ...)
  elseif GetClientInfo():isAndroid() then
    g_ASLog("CleanCacheMsgBox", ...)
  else
    print("CleanCacheMsgBox", ...)
  end
end

local function _isNotEmptyStr(str)
  return str and str ~= ""
end

local _CTRL_STATUS = {}
_CTRL_STATUS.CHECK = 0
_CTRL_STATUS.WAITING = 1
_CTRL_STATUS.FINISH = 2
local _getTipString = (function()
  local _TXT_CONFIG = {
    [_CTRL_STATUS.CHECK] = {
      [CleanCacheMsgBox.CLEAN_TYPE.CACHE] = 55038,
      [CleanCacheMsgBox.CLEAN_TYPE.SKINAVATAR] = 55039
    },
    [_CTRL_STATUS.WAITING] = {
      [CleanCacheMsgBox.CLEAN_TYPE.CACHE] = 55040,
      [CleanCacheMsgBox.CLEAN_TYPE.SKINAVATAR] = 55040
    },
    [_CTRL_STATUS.FINISH] = {
      [CleanCacheMsgBox.CLEAN_TYPE.CACHE] = 55041,
      [CleanCacheMsgBox.CLEAN_TYPE.SKINAVATAR] = 55042
    }
  }
  return function(ctrl_status, clean_type)
    local status_config = _TXT_CONFIG[ctrl_status]
    if not status_config then
      _DebugLog("\230\178\161\230\156\137\229\175\185\229\186\148\231\138\182\230\128\129\231\154\132\230\150\135\230\156\172\233\133\141\231\189\174:", "status:" .. tostring(ctrl_status))
      return ""
    end
    local stringId = status_config[clean_type]
    if not stringId then
      _DebugLog("\230\178\161\230\156\137\229\175\185\229\186\148\231\138\182\230\128\129\228\184\139\229\175\185\229\186\148\230\184\133\231\144\134\231\177\187\229\158\139\231\154\132\230\150\135\230\156\172\233\133\141\231\189\174:", "status:" .. tostring(ctrl_status), "cleantype:" .. tostring(clean_type))
      return ""
    end
    local result = GetS(stringId)
    if not result then
      _DebugLog("\230\178\161\230\156\137\229\175\185\229\186\148\231\154\132\229\173\151\231\172\166\232\161\168\230\150\135\230\156\172\233\133\141\231\189\174:", "stringId:" .. tostring(stringId))
      return ""
    end
    if result == "" then
      _DebugLog("\229\175\185\229\186\148\231\154\132\229\173\151\231\172\166\232\161\168\230\150\135\230\156\172\233\133\141\231\189\174\230\152\175\231\169\186\231\153\189:", "stringId:" .. tostring(stringId))
    end
    return result
  end
end)()

function CleanCacheMsgBox:onLoad()
  _DebugLog("CleanCacheMsgBox:onLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self:_loadWidgets({
    {
      "bkg_mask",
      "background_mask",
      nil
    },
    {
      "waitingAnim",
      "n13",
      "miniui.GMovieClip"
    },
    {
      "finishAnim",
      "n14",
      "miniui.GMovieClip"
    },
    {
      "btn_cancel",
      "btn19",
      "miniui.GButton"
    },
    {
      "btn_confirm",
      "btn_my",
      "miniui.GButton"
    },
    {
      "checkboxTips",
      "title_txt01",
      "miniui.GTextField"
    },
    {
      "waitingTips",
      "title_txt02",
      "miniui.GTextField"
    },
    {
      "finishTips",
      "title_txt03",
      "miniui.GTextField"
    }
  })
  self._statusTipWidgets = {
    [_CTRL_STATUS.CHECK] = self.widgets.checkboxTips,
    [_CTRL_STATUS.WAITING] = self.widgets.waitingTips,
    [_CTRL_STATUS.FINISH] = self.widgets.finishTips
  }
  self._controller = self.rootNode:getController("c1")
  self._incomingParam = {}
  self:registerEventCallbacks()
end

local function checkIsValidCleanType(_clean_type)
  for _, clean_type in pairs(CleanCacheMsgBox.CLEAN_TYPE) do
    if clean_type == _clean_type then
      return true
    end
  end
end

function CleanCacheMsgBox:init(param)
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(param.frameLevel + 1)
  assert(checkIsValidCleanType(param.clean_type), "clean_type is invalid")
  self._incomingParam = param
  self:showCheckBox()
  standReportEvent("2902", "cache_clean_popup", "Cache_clear", "active", {
    standby1 = param.standby1,
    standby2 = param.standby2
  })
end

function CleanCacheMsgBox:_loadWidgets(widgetConfig)
  self.widgets = {}
  for _, info in pairs(widgetConfig) do
    local var_name, obj_name, ui_type = info[1], info[2], info[3]
    if _isNotEmptyStr(var_name) and _isNotEmptyStr(obj_name) then
      local obj = self.rootNode:getChild(obj_name)
      local ui = obj
      if _isNotEmptyStr(ui_type) then
        ui = tolua.cast(obj, ui_type)
      end
      self.widgets[var_name] = ui
    end
  end
end

function CleanCacheMsgBox:onRemove()
  self._bClosed = true
  self._disableAction = true
end

function CleanCacheMsgBox:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btn_cancel, UIEventType_Click, self:handler(self, self._onClickCancel))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btn_confirm, UIEventType_Click, self:handler(self, self._onClickConfirm))
end

function CleanCacheMsgBox:handler(obj, func)
  return function(...)
    if self._disableAction or self._bClosed then
      return
    end
    return func(obj, ...)
  end
end

function CleanCacheMsgBox:_changeStatusView(newCtrlStatus)
  local ctrl_status = newCtrlStatus
  local clean_type = self._incomingParam.clean_type
  local widgetStr = _getTipString(ctrl_status, clean_type)
  local textWidget = self._statusTipWidgets[ctrl_status]
  textWidget:setText(widgetStr)
  self._controller:setSelectedIndex(ctrl_status)
end

function CleanCacheMsgBox:showCheckBox()
  self:_changeStatusView(_CTRL_STATUS.CHECK)
end

function CleanCacheMsgBox:showWaitingBox()
  self:_changeStatusView(_CTRL_STATUS.WAITING)
end

function CleanCacheMsgBox:showFinishBox()
  self:_changeStatusView(_CTRL_STATUS.FINISH)
end

function CleanCacheMsgBox:_onClickClose()
  _DebugLog("_onClickClose")
  GetInst("MiniUIManager"):CloseUI("CleanCacheMsgBox")
end

function CleanCacheMsgBox:_onClickCancel()
  _DebugLog("_onClickCancel")
  GetInst("MiniUIManager"):CloseUI("CleanCacheMsgBox")
end

function CleanCacheMsgBox:_onClickConfirm()
  _DebugLog("_onClickConfirm")
  if self._incomingParam.callback then
    self._incomingParam.callback(self)
  end
end

return CleanCacheMsgBox
