local GameBaseSettingUIInterface = Class("GameBaseSettingUIInterface")
local instance

function GameBaseSettingUIInterface:GetInst()
  if instance == nil then
    instance = ClassList.GameBaseSettingUIInterface.instance()
  end
  return instance
end

function GameBaseSettingUIInterface:ShowCombobox(btn, list, obj, callback)
  if not self.ComboboxPopup then
    self.ComboboxPopup = Window:create()
    self.ComboboxPopup:retain()
    self.ComboboxPopup:setContentPane(UIPackage:createObject("ugc_resourcesidebar", "ComponentComboBox_popup"))
    self.ComboboxPopup:setPosition(0, 0)
    self.ComboboxPopup:SetFrameStrata(FS_MEDIUM)
    self.ComboboxPopup:SetFrameLevel(1000)
    local pane = self.ComboboxPopup:getContentPane()
    self.ComboboxPopupList = pane:getChild("list")
    self.ComboboxPopupkey = GetInst("MiniUIEventDispatcher"):addEventListener(self.ComboboxPopup, UIEventType_Exit, function()
      self:UnRegUpdate()
    end)
  end
  if not self.ComboboxPopup then
    return
  end
  self.btn = btn
  self.obj = obj
  self.callback = callback
  GRoot:getInstance():togglePopup(self.ComboboxPopup)
  self:RefreshCombobox(list)
  self:ResetPos()
  self:UnRegUpdate()
  self.updateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    self:ResetPos()
  end, 0.05, 1000, 0.05, false)
end

function GameBaseSettingUIInterface:RefreshCombobox(list)
  if self.ComboboxPopupList then
    self.ComboboxPopupList:removeChildren()
    local height = 64
    local sum = 0
    for index, value in ipairs(list) do
      local item = self.ComboboxPopupList:addItemFromPool()
      item:setTitle(value.text)
      GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
        if self.callback then
          self.callback(self.obj, index)
        end
        GRoot:getInstance():hidePopup(self.ComboboxPopup)
      end)
      local bg = item:getChild("bg")
      if bg then
        local url
        if #list == 1 then
          url = "ui://ugc_resourcesidebar/Image/btn_combobox_center2"
        elseif index == 1 then
          url = "ui://ugc_resourcesidebar/Image/btn_combobox_up"
        elseif index == #list then
          url = "ui://ugc_resourcesidebar/Image/btn_combobox_down"
        else
          url = "ui://ugc_resourcesidebar/Image/btn_combobox_center"
        end
        if url then
          bg:setURL(url)
        end
      end
      local icon = item:getChild("icon")
      if icon then
        if value.id then
          DEVUISetIconByResId(tolua.cast(icon, "fairygui::GLoader"), value.id)
          icon:setVisible(true)
        else
          icon:setVisible(false)
        end
      end
      if value.controllerName then
        local controller = item:getController(value.controllerName)
        if controller and value.selectedIndex then
          controller:setSelectedIndex(value.selectedIndex)
        end
        local title2 = item:getChild("title2")
        if title2 then
          title2:setText(value.text)
        end
        local edit = item:getChild("edit")
        self.editKey = GetInst("MiniUIEventDispatcher"):addEventListener(edit, UIEventType_Click, function(obj, context)
          context:stopPropagation()
          if value.obj and value.callback then
            value.callback(value.obj, index)
          end
          GetInst("MiniUIEventDispatcher"):removeEventListener(edit, self.editKey)
          self.editKey = nil
          GRoot:getInstance():hidePopup(self.ComboboxPopup)
        end)
      end
      local line = item:getChild("line")
      if #list == 1 then
        line:setVisible(false)
      end
      height = item:getHeight()
      sum = sum + 1
    end
    local stateNum = #list
    self.ComboboxPopupList:setHeight(math.min(sum, 7) * height)
  end
end

function GameBaseSettingUIInterface:IsShownCombobox()
  if self.ComboboxPopup then
    return self.ComboboxPopup:isShowing()
  end
  return false
end

function GameBaseSettingUIInterface:ResetPos()
  if not (self.btn and self.ComboboxPopup) or not self:IsShownCombobox() then
    return
  end
  local pos = self.btn:localToGlobal({x = 0, y = 0})
  local size = self.ComboboxPopupList:getSize()
  local winSize = UIEditorDef:getRootSize()
  if pos.y + size.height < winSize.height then
  elseif 0 < pos.y - size.height then
    pos.y = pos.y - size.height
  else
    pos.y = winSize.height - size.height
  end
  self.ComboboxPopup:setPosition(pos.x, pos.y)
end

function GameBaseSettingUIInterface:UnRegUpdate()
  if self.updateHandle then
    GetInst("MiniUIScheduler"):unreg(self.updateHandle)
  end
  self.updateHandle = nil
end

function GameBaseSettingUIInterface:ReleaseCombobox()
  if self.ComboboxPopupkey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.ComboboxPopup, self.ComboboxPopupkey)
    self.ComboboxPopupkey = nil
  end
  self:UnRegUpdate()
  if self.ComboboxPopup then
    GRoot:getInstance():hidePopup(self.ComboboxPopup)
    self.ComboboxPopup:release()
    self.ComboboxPopup = nil
  end
  self.btn = nil
  self.obj = nil
  self.callback = nil
end

function GameBaseSettingUIInterface:ShowTip(btn, text)
  if not self.TipPopup then
    self.TipPopup = Window:create()
    self.TipPopup:retain()
    self.TipPopup:setContentPane(UIPackage:createObject("ugc_resourcesidebar", "ComponentTip"))
    self.TipPopup:setPosition(0, 0)
    self.TipPopup:SetFrameStrata(FS_MEDIUM)
    self.TipPopup:SetFrameLevel(1000)
    local pane = self.TipPopup:getContentPane()
    self.TipBg = pane:getChild("bg")
    self.TipText = pane:getChild("title")
    self.TipArrow = pane:getChild("arrow")
    self.Tipkey = GetInst("MiniUIEventDispatcher"):addEventListener(self.TipPopup, UIEventType_Exit, function(obj, context)
      self:UnRegUpdate()
    end)
  end
  if not self.TipPopup then
    return
  end
  GRoot:getInstance():togglePopup(self.TipPopup)
  if self.TipText then
    self.TipText:setText(text)
  end
  self:ResetTipPos(btn)
  self:UnRegUpdate()
  self.updateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    self:ResetTipPos(btn)
  end, 0.05, 1000, 0.05, false)
end

function GameBaseSettingUIInterface:IsShownTip()
  if self.TipPopup then
    return self.TipPopup:isShowing()
  end
  return false
end

function GameBaseSettingUIInterface:ResetTipPos(btn)
  if not self.TipPopup or not self:IsShownTip() then
    return
  end
  local pos = btn:localToGlobal({x = 0, y = 0})
  pos.x = pos.x - self.TipBg:getWidth() / 2 + btn:getWidth() / 2 - self.TipArrow:getWidth() / 2
  if pos.y > UIEditorDef:getRootSize().height / 2 then
    pos.y = pos.y - self.TipBg:getHeight() - self.TipArrow:getHeight() - 12
    self.TipArrow:setScaleY(1)
    self.TipArrow:setPosition(self.TipBg:getWidth() / 2, self.TipBg:getHeight())
  else
    pos.y = pos.y + btn:getHeight() + self.TipArrow:getHeight() + 12
    self.TipArrow:setScaleY(-1)
    self.TipArrow:setPosition(self.TipBg:getWidth() / 2, 0)
  end
  self.TipPopup:setPosition(pos.x, pos.y)
end

function GameBaseSettingUIInterface:ReleaseTip()
  if self.Tipkey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.TipPopup, self.Tipkey)
    self.Tipkey = nil
  end
  self:UnRegUpdate()
  if self.TipPopup then
    GRoot:getInstance():hidePopup(self.TipPopup)
    self.TipPopup:release()
    self.TipPopup = nil
  end
end

function GameBaseSettingUIInterface:ShowMessageBox(text, sure_obj, sure_callback)
  if not self.MessageBox then
    self.MessageBox = Window:create()
    self.MessageBox:retain()
    self.MessageBox:setContentPane(UIPackage:createObject("ugc_resourcesidebar", "SettingMessageBox"))
    self.MessageBox:center()
    self.MessageBox:SetFrameStrata(FS_MEDIUM)
    self.MessageBox:SetFrameLevel(1000)
    self.MessageBox:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    local pane = self.MessageBox:getContentPane()
    self.MessageBoxBtnText = pane:getChild("title")
    self.MessageBoxBtnSure = pane:getChild("btnSure")
    self.MessageBoxBtnCancel = pane:getChild("btnCancel")
    self.MessageBoxkey = GetInst("MiniUIEventDispatcher"):addEventListener(self.MessageBox, UIEventType_Exit, function(obj, context)
    end)
  end
  if not self.MessageBox then
    return
  end
  GRoot:getInstance():togglePopup(self.MessageBox)
  if self.MessageBoxBtnText then
    self.MessageBoxBtnText:setText(text)
  end
  if self.MessageBoxBtnSure.key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.MessageBoxBtnSure, self.MessageBoxBtnSure.key)
    self.MessageBoxBtnSure.key = nil
  end
  self.MessageBoxBtnSure.key = GetInst("MiniUIEventDispatcher"):addEventListener(self.MessageBoxBtnSure, UIEventType_Click, function(obj, context)
    if sure_obj and sure_callback then
      sure_callback(sure_obj)
    end
    GRoot:getInstance():hidePopup(self.MessageBox)
  end)
  if self.MessageBoxBtnCancel.key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.MessageBoxBtnCancel, self.MessageBoxBtnCancel.key)
    self.MessageBoxBtnCancel.key = nil
  end
  self.MessageBoxBtnCancel.key = GetInst("MiniUIEventDispatcher"):addEventListener(self.MessageBoxBtnCancel, UIEventType_Click, function(obj, context)
    GRoot:getInstance():hidePopup(self.MessageBox)
  end)
end

function GameBaseSettingUIInterface:ReleaseMessageBox()
  if self.MessageBoxBtnSure and self.MessageBoxBtnSure.key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.MessageBoxBtnSure, self.MessageBoxBtnSure.key)
    self.MessageBoxBtnSure.key = nil
  end
  if self.MessageBoxBtnCancel and self.MessageBoxBtnCancel.key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.MessageBoxBtnCancel, self.MessageBoxBtnCancel.key)
    self.MessageBoxBtnCancel.key = nil
  end
  if self.MessageBox then
    GRoot:getInstance():hidePopup(self.MessageBox)
    self.MessageBox:release()
    self.MessageBox = nil
  end
end

function GameBaseSettingUIInterface:GetLevelMinMax(defaultMin, defaultMax)
  if not self.expLevelMin then
    self.expLevelMin = defaultMin
  end
  if not self.expLevelMax then
    self.expLevelMax = defaultMax
  end
  local min = self.expLevelMin or 1
  local max = self.expLevelMax or 50
  return min, max
end

function GameBaseSettingUIInterface:GetExpMinMax(defaultMin, defaultMax)
  if not self.expExpMin then
    self.expExpMin = defaultMin
  end
  if not self.expExpMax then
    self.expExpMax = defaultMax
  end
  local min = self.expExpMin or 1
  local max = self.expExpMax or 9999
  return min, max
end

function GameBaseSettingUIInterface:GetExpCurve()
  if not self.expCurve then
    self.expCurve = 1
  end
  return self.expCurve
end

function GameBaseSettingUIInterface:SetLevelMinMax(min, max)
  self.expLevelMin = min
  self.expLevelMax = max
end

function GameBaseSettingUIInterface:SetExpMinMax(min, max)
  self.expExpMin = min
  self.expExpMax = max
end

function GameBaseSettingUIInterface:SetExpCurve(curve)
  self.expCurve = curve
end

function GameBaseSettingUIInterface:SetRecord(record)
  self.expListRecord = record
end

function GameBaseSettingUIInterface:GetRecord()
  return self.expListRecord
end

function GameBaseSettingUIInterface:SetListLTUINode(uinode)
  self.listBGUINode = uinode
end

function GameBaseSettingUIInterface:GetListLTGlobalPos()
  if self.listBGUINode and not tolua.isnull(self.listBGUINode) then
    return self.listBGUINode:localToGlobal({x = 0, y = 0})
  end
  return {x = 0, y = 0}
end
