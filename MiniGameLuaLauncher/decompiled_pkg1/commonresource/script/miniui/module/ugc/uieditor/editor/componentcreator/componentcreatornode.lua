local ComponentCreatorNode = ClassEx("ComponentCreatorNode", ClassList.UIEditorBaseNode)

function ComponentCreatorNode:Init(param)
  self:initData(param)
  self:initUI()
end

function ComponentCreatorNode:initData(param)
  if param then
    self.rootNode = param.rootNode
  end
  self:registerMsg()
  self.ComponentTypes = {
    Texture = UICOMPONENT_TEXTURE,
    Button = UICOMPONENT_BUTTON,
    Label = UICOMPONENT_LABEL,
    Input = UICOMPONENT_INPUT,
    Template = 64
  }
  self.CreatorBtns = {}
  self.CreatorConfigs = {
    {
      instance = nil,
      type = self.ComponentTypes.Texture,
      Create = function()
        self.CreatorConfigs[1].instance = ClassList.TextureCreatorNode.new({
          rootNode = self.rootNode
        })
      end,
      Hide = function()
        if self.CreatorConfigs[1].instance then
          self.CreatorConfigs[1].instance:OnHide()
        end
      end,
      Show = function()
        if self.CreatorConfigs[1].instance then
          local param = {
            openType = 1,
            componentType = self.ComponentTypes.Texture,
            model = GetInst("UIEditorModelManager"):getCurOpenModel()
          }
          self.CreatorConfigs[1].instance:OnShow(param)
        end
      end,
      Remove = function()
      end
    },
    {
      type = self.ComponentTypes.Button,
      Create = function()
      end,
      Hide = function()
        if self.CreatorConfigs[1].instance then
          self.CreatorConfigs[1].instance:OnHide()
        end
      end,
      Show = function()
        if self.CreatorConfigs[1].instance then
          local param = {
            openType = 1,
            componentType = self.ComponentTypes.Button,
            model = GetInst("UIEditorModelManager"):getCurOpenModel()
          }
          self.CreatorConfigs[1].instance:OnShow(param)
        end
      end,
      Remove = function()
      end
    },
    {
      instance = nil,
      type = self.ComponentTypes.Label,
      Create = function()
        self.CreatorConfigs[3].instance = ClassList.LabelCreatorNode.new({
          rootNode = self.rootNode,
          model = GetInst("UIEditorModelManager"):getCurOpenModel(),
          componentType = self.ComponentTypes.Label
        })
      end,
      Hide = function()
        if self.CreatorConfigs[3].instance then
          self.CreatorConfigs[3].instance:OnHide()
        end
      end,
      Show = function()
        if self.CreatorConfigs[3].instance then
          self.CreatorConfigs[3].instance:OnShow({
            componentType = self.ComponentTypes.Label
          })
        end
      end,
      Remove = function()
      end
    },
    {
      type = self.ComponentTypes.Input,
      Create = function()
      end,
      Hide = function()
        if self.CreatorConfigs[3].instance then
          self.CreatorConfigs[3].instance:OnHide()
        end
      end,
      Show = function()
        if self.CreatorConfigs[3].instance then
          self.CreatorConfigs[3].instance:OnShow({
            componentType = self.ComponentTypes.Input
          })
        end
      end,
      Remove = function()
      end
    },
    {
      instance = nil,
      type = self.ComponentTypes.Template,
      Create = function()
        self.CreatorConfigs[5].instance = ClassList.UITemplateNode.new({
          root = self.rootNode
        })
      end,
      Hide = function()
        self.CreatorConfigs[5].instance:OnHide()
      end,
      Show = function()
        self.CreatorConfigs[5].instance:OnShow()
      end,
      Remove = function()
        self.CreatorConfigs[5].instance:OnRemove()
      end
    }
  }
end

function ComponentCreatorNode:initUI()
  if self.rootNode then
    self.rootNode:makeFullScreen()
    self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets = {}
    self.widgets.createButton = self.rootNode:getChild("createButton")
    table.insert(self.CreatorBtns, {
      btn = self.widgets.createButton,
      type = self.ComponentTypes.Button
    })
    self.widgets.createText = self.rootNode:getChild("createText")
    table.insert(self.CreatorBtns, {
      btn = self.widgets.createText,
      type = self.ComponentTypes.Label
    })
    self.widgets.createImage = self.rootNode:getChild("createImage")
    table.insert(self.CreatorBtns, {
      btn = self.widgets.createImage,
      type = self.ComponentTypes.Texture
    })
    self.widgets.createInput = self.rootNode:getChild("createInput")
    table.insert(self.CreatorBtns, {
      btn = self.widgets.createInput,
      type = self.ComponentTypes.Input
    })
    self.widgets.btnTemplate = self.rootNode:getChild("btnTemplate")
    table.insert(self.CreatorBtns, {
      btn = self.widgets.btnTemplate,
      type = self.ComponentTypes.Template
    })
    for _, config in ipairs(self.CreatorConfigs) do
      if config.Create then
        config.Create()
      end
    end
    self:AddEventListener(self.widgets.createImage, UIEventType_Click, function(context)
      self:CreateComponentClick(self.ComponentTypes.Texture)
    end)
    self:AddEventListener(self.widgets.createButton, UIEventType_Click, function(context)
      self:CreateComponentClick(self.ComponentTypes.Button)
    end)
    self:AddEventListener(self.widgets.createText, UIEventType_Click, function(context)
      self:CreateComponentClick(self.ComponentTypes.Label)
    end)
    self:AddEventListener(self.widgets.createInput, UIEventType_Click, function(context)
      self:CreateComponentClick(self.ComponentTypes.Input)
    end)
    self:AddEventListener(self.widgets.btnTemplate, UIEventType_Click, function(context)
      self:CreateComponentClick(self.ComponentTypes.Template)
    end)
  end
end

function ComponentCreatorNode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node] = function(eventName, param)
      self:OnHide()
      local model = GetInst("UIEditorModelManager"):getCurOpenModel()
      if model and model.getCurrentNodeData then
        local curNode = model:getCurrentNodeData()
        if curNode then
          self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok, {disableCanvasOpMove = true})
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok] = function(eventName, param)
      local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
      local isEditorMod = UIEditorDef.UIEDITOR_STATUS.choose ~= curEditorModel and UIEditorDef.UIEDITOR_STATUS.stateChoose ~= curEditorModel
      local editorInfo = GetInst("UIEditorInfo")
      if isEditorMod and editorInfo and #editorInfo:GetMultNode():GetSelectIds() > 0 and (not param or not param.noTip) and not editorInfo:GetIsMultCheck() then
        self:OnHide()
      end
    end
  }
  return switch
end

function ComponentCreatorNode:CreateComponentClick(componentType)
  if not componentType or type(componentType) ~= "number" then
    return
  end
  if componentType == self.SelectType then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    return
  end
  for _, config in ipairs(self.CreatorConfigs) do
    if config.type ~= componentType then
      config.Hide()
    end
  end
  for _, config in ipairs(self.CreatorConfigs) do
    if config.type == componentType then
      config.Show()
      break
    end
  end
  for _, config in ipairs(self.CreatorBtns) do
    if config.btn then
      if config.type == componentType then
        config.btn:setSelected(true)
      else
        config.btn:setSelected(false)
      end
    end
  end
  self.SelectType = componentType
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
end

function ComponentCreatorNode:OnExit()
  for _, config in ipairs(self.CreatorConfigs) do
    if config.Remove then
      config.Remove()
    end
  end
end

function ComponentCreatorNode:OnHide()
  for _, config in ipairs(self.CreatorConfigs) do
    if config.Hide then
      config.Hide()
    end
  end
  for _, config in ipairs(self.CreatorBtns) do
    if config.btn then
      config.btn:setSelected(false)
    end
  end
  self.SelectType = nil
end
