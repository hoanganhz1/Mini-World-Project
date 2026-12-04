local SceneEditorResourceAddModel = ClassEx("SceneEditorResourceAddModel")

function SceneEditorResourceAddModel:Create(param)
  return ClassList.SceneEditorResourceAddModel.new(param)
end

function SceneEditorResourceAddModel:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorResourceAddModel:EventTab()
  local switch = {}
  return switch
end

function SceneEditorResourceAddModel:Init(param)
  local view = param.view
  self.root = param.view.root
  self.parent = param.ctrl
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  self:InitData()
  self:InitUI()
end

function SceneEditorResourceAddModel:InitData()
  self.data = {}
  self.data.itemIDList = {
    1138,
    1142,
    1150,
    10501,
    1151
  }
end

function SceneEditorResourceAddModel:InitUI()
  self.widgets = {}
  self.url = {}
  self.key = {}
  self.widgets.main = self.root:getChildByPath("addModel")
  self.key.button = {}
  for index, value in ipairs(self.data.itemIDList) do
    local button = self.widgets.main:getChild("button" .. tostring(index))
    if button then
      local icon = button:getChild("icon")
      if icon then
        MiniuiSetItemIcon(value, icon)
      end
      
      local function getitemdef(Id)
        if not Id or Id <= 0 then
          return nil
        end
        local def = ModEditorMgr:getBlockItemDefById(Id) or ModEditorMgr:getItemDefById(Id) or ItemDefCsv:get(Id)
        return def
      end
      
      local itemDef = getitemdef(value)
      if itemDef and itemDef.Name then
        button:setTitle(itemDef.Name)
      end
    end
    self:removeEventListener(button, self.key.button[index])
    self.key.button[index] = GetInst("MiniUIEventDispatcher"):addEventListener(button, UIEventType_Click, function(obj, context)
      self:OnAddModelButtonDown(value)
    end)
  end
  local button6 = self.widgets.main:getChild("button6")
  self:removeEventListener(button, self.key.button6)
  self.key.button6 = GetInst("MiniUIEventDispatcher"):addEventListener(button6, UIEventType_Click, function(obj, context)
    self:OnInportModelButtonDown()
  end)
  local buttonClose = self.widgets.main:getChild("close")
  self:removeEventListener(buttonClose, self.key.buttonClose)
  self.key.buttonClose = GetInst("MiniUIEventDispatcher"):addEventListener(buttonClose, UIEventType_Click, function(obj, context)
    self:OnButtonClose()
  end)
end

function SceneEditorResourceAddModel:Refresh()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function SceneEditorResourceAddModel:removeEventListener(obj, key)
  if key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, key)
    key = nil
  end
end

function SceneEditorResourceAddModel:OnAddModelButtonDown(itemId)
  self.msgHandler:dispatcher(SceneEditorUIDef.common.open_model_introduction, {id = itemId})
end

function SceneEditorResourceAddModel:OnInportModelButtonDown()
  self.msgHandler:dispatcher(SceneEditorResourceDef.event.import_model)
  self:ImportModelBtnClicked()
end

function SceneEditorResourceAddModel:OnButtonClose()
  if self.parent and self.parent.OnAddModelClose then
    self.parent:OnAddModelClose()
  end
end

function SceneEditorResourceAddModel:SetImportButtonVisible(isVisible)
  local buttonImport = self.widgets.main:getChild("button6")
  if buttonImport then
    buttonImport:setVisible(isVisible)
  end
end

function SceneEditorResourceAddModel:ShowType(lib, type)
  local controller = self.widgets.main:getController("status")
  if controller then
    local LIBRARY = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
    if lib == LIBRARY.MAP then
      if type == 1 then
        controller:setSelectedIndex(0)
      elseif type == 2 then
        controller:setSelectedIndex(1)
      end
    elseif lib == LIBRARY.RES then
      controller:setSelectedIndex(2)
    end
  end
end

function SceneEditorResourceAddModel:ImportModelBtnClicked()
  if IsStandAloneMode() then
    return
  end
  local fileName = gFuncGetOpenFileName(2)
  if fileName ~= "" then
    local desFile = ImportCustomModelMgr:copyModelZipFromStudioToRes(fileName)
    if desFile ~= "" then
      GetInst("OpenRCImportModelViewMgr"):OpenUI({resfile = desFile})
    end
  end
end
