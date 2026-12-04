local ResourceSidebarAddModel = ClassEx("ResourceSidebarAddModel")

function ResourceSidebarAddModel:Create(param)
  return ClassList.ResourceSidebarAddModel.new(param)
end

function ResourceSidebarAddModel:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  self:InitData()
  self:InitUI()
end

function ResourceSidebarAddModel:InitData()
  self.data = {}
  self.data.itemIDList = {
    1138,
    1142,
    1150,
    1151,
    10501
  }
  self.data.itemTextList = {
    GetS(300331),
    GetS(300332),
    GetS(300300),
    GetS(300335),
    GetS(3003334)
  }
end

function ResourceSidebarAddModel:InitUI()
  self.widgets = {}
  self.url = {}
  self.key = {}
  self.widgets.addBtn = self.root:getChild("addBtn")
  self.widgets.tip = self.root:getChild("tip")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.mask = self.root:getChild("mask")
  if self.widgets.mask then
    local n3 = self.widgets.mask:getChild("n3")
    n3:setVisible(true)
    n3:setAlpha(0.5)
  end
end

function ResourceSidebarAddModel:Refresh()
  self.key.closeBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    self:OnButtonClose()
  end)
  self.key.mask = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mask, UIEventType_Click, function(obj, context)
    self:OnButtonClose()
  end)
end

function ResourceSidebarAddModel:ShowUI(type)
  if self.root then
    self.root:setVisible(true)
    local itemId = self.data.itemIDList[type]
    if self.widgets.addBtn and itemId then
      self:removeEventListener(self.widgets.addBtn, self.key.addBtn)
      self.key.addBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.addBtn, UIEventType_Click, function(obj, context)
        self:OnAddModelButtonDown(self.data.itemIDList[type])
        self:OnButtonClose()
      end)
      local icon = self.widgets.addBtn:getChild("icon")
      if icon then
        MiniuiSetItemIcon(itemId, icon)
      end
      
      local function getitemdef(Id)
        if not Id or Id <= 0 then
          return nil
        end
        local def = ModEditorMgr:getBlockItemDefById(Id) or ModEditorMgr:getItemDefById(Id) or ItemDefCsv:get(Id)
        return def
      end
      
      local itemDef = getitemdef(itemId)
      if itemDef and itemDef.Name then
        self.widgets.addBtn:setTitle(itemDef.Name)
      end
    end
    if self.widgets.tip and self.data.itemTextList[type] then
      self.widgets.tip:setText(self.data.itemTextList[type])
    end
  end
end

function ResourceSidebarAddModel:HideUI()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
    if self.root then
      self.root:setVisible(false)
    end
  end, 0.1, 1, nil, false)
end

function ResourceSidebarAddModel:Reset()
  self:removeEventListener(self.widgets.addBtn, self.key.addBtn)
  self:removeEventListener(self.widgets.closeBtn, self.key.closeBtn)
  self:removeEventListener(self.widgets.mask, self.key.mask)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function ResourceSidebarAddModel:removeEventListener(obj, key)
  if key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, key)
    key = nil
  end
end

function ResourceSidebarAddModel:OnAddModelButtonDown(itemId)
  self.msgHandler:dispatcher(SceneEditorUIDef.common.open_model_introduction, {id = itemId})
end

function ResourceSidebarAddModel:OnInportModelButtonDown()
  self.msgHandler:dispatcher(SceneEditorResourceDef.event.import_model)
  self:ImportModelBtnClicked()
end

function ResourceSidebarAddModel:OnButtonClose()
  self:HideUI()
end

function ResourceSidebarAddModel:SetImportButtonVisible(isVisible)
  local buttonImport = self.root:getChild("button6")
  if buttonImport then
    buttonImport:setVisible(isVisible)
  end
end

function ResourceSidebarAddModel:ShowType(lib, type)
  local controller = self.root:getController("status")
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

function ResourceSidebarAddModel:ImportModelBtnClicked()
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
