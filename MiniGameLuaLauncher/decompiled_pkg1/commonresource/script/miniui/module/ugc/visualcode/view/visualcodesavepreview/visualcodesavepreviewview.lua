local VisualCodeSavePreviewView = ClassEx("VisualCodeSavePreviewView")

function VisualCodeSavePreviewView:Init(param)
  self.root = param.root
  self.tempPreview = param.root
  self._msgHandler = GetInst("VisualCodeMsgHandler")
end

function VisualCodeSavePreviewView:InitView(model)
  self.model = model
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("btn_cancel")
  self.widgets.okBtn = self.root:getChild("btn_ok")
  self.widgets.nameEditBtn = self.root:getChild("btn_name")
  self.widgets.nameEditBtn2 = self.root:getChild("n16")
  self.widgets.bg = self.root:getChild("n3")
  FuiRegEventAutoRecycle(self.root, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end), 1001)
  self.root:setVisible(false)
  self:InitPreView()
end

function VisualCodeSavePreviewView:Show()
  self.root:setVisible(true)
end

function VisualCodeSavePreviewView:Hide()
  self.root:setVisible(false)
end

function VisualCodeSavePreviewView:ItemRender(nodeData, item)
  local name = item:getChild("name")
  local icon = item:getChild("icon")
  name:setText(nodeData.name)
  if nodeData.isCreateNew then
    icon:setURL("ui://ugc_visualcode/addCanvas")
  end
end

function VisualCodeSavePreviewView:ShowDetail()
  self.root:setVisible(true)
end

function VisualCodeSavePreviewView:HideDetail()
  self.root:setVisible(false)
end

function VisualCodeSavePreviewView:HideAll()
  self.root:setVisible(false)
end

function VisualCodeSavePreviewView:InitPreView()
  self.widgets.btnCancel = self.tempPreview:getChild("btnCancel")
  self.widgets.btnOK = self.tempPreview:getChild("btnOK")
  self.widgets.blockList = self.tempPreview:getChild("blockList")
  self.widgets.name = self.tempPreview:getChild("btn_name")
  FuiRegEventAutoRecycle(self.tempPreview, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end), 1001)
  self.scale = 0.7
  self.btnList = {}
  self.blockRoot = self.widgets.blockList:getChildAt(0)
  self.rootGp = GComponent:create()
  self.blockRoot:addChild(self.rootGp)
end

function VisualCodeSavePreviewView:SetPreViewData(data)
  self.widgets.name:setText(data.block.groupName)
  if self.rootGp then
    self:CreatePreviewBlock(data.block, self.rootGp)
  end
end

function VisualCodeSavePreviewView:GetBlockName(cfg)
  if cfg.blockType == VSBlockType.Event or cfg.blockType == VSBlockType.Function or cfg.blockType == VSBlockType.TriggerBlock then
    local default = cfg.blockType == VSBlockType.Event and GetS(13012) or GetS(13001)
    local name = default
    if cfg.extraParam and cfg.extraParam[VisualCodeDef.ExtraParamKey.Name] then
      name = cfg.extraParam[VisualCodeDef.ExtraParamKey.Name]
    end
    if cfg.blockType == VSBlockType.Function then
      name = cfg.messages[1].args[1].value
    end
    return name
  end
end

function VisualCodeSavePreviewView:CreatePreviewBlock(data, blockRoot)
  if self.blocks then
    blockRoot:removeChildren()
  end
  self.eventAndTrigger = {}
  local events = {}
  for i = 1, #data.blockData do
    local blockcfg = data.blockData[i]
    if blockcfg.blockType == VSBlockType.Function or blockcfg.blockType == VSBlockType.Event or blockcfg.blockType == VSBlockType.TriggerBlock then
      events[blockcfg.id] = self:GetBlockName(blockcfg)
    end
  end
  local previewData = {
    varInfo = data.varInfo,
    msgInfo = data.msgInfo,
    events = events
  }
  local size = self.widgets.blockList:getSize()
  local minSize = {
    left = nil,
    right = nil,
    top = nil,
    bom = nil
  }
  self.blocks = {}
  local inv = 150
  for i = 1, #data.blockData do
    local blockcfg = data.blockData[i]
    local luaNode = GetInst("VisualCodeCreater"):CreateNodePreview(blockRoot, blockcfg, previewData)
    if luaNode then
      local rect = luaNode:GetBlockRect()
      local x = blockcfg.x
      local y = blockcfg.y
      if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
        x = blockcfg.arrange and blockcfg.arrange.x or blockcfg.x
        y = blockcfg.arrange and blockcfg.arrange.y or blockcfg.y
      end
      local left = rect.x + x
      local top = rect.y + y
      local right = rect.width + rect.x + x
      local bom = rect.height + rect.y + y
      if minSize.left == nil then
        minSize.left = left
      elseif left < minSize.left then
        minSize.left = left
      end
      if minSize.right == nil then
        minSize.right = right
      elseif right > minSize.right then
        minSize.right = right
      end
      if minSize.top == nil then
        minSize.top = top
      elseif top < minSize.top then
        minSize.top = top
      end
      if minSize.bom == nil then
        minSize.bom = bom
      elseif bom > minSize.bom then
        minSize.bom = bom
      end
      table.insert(self.blocks, {luaNode = luaNode, cfg = blockcfg})
      if blockcfg.blockType == VSBlockType.Function or blockcfg.blockType == VSBlockType.Event or blockcfg.blockType == VSBlockType.TriggerBlock then
        luaNode:RefreshBlockName()
        table.insert(self.eventAndTrigger, {
          blockcfg = blockcfg,
          name = luaNode:GetBlockName(),
          luaNode = luaNode
        })
      end
    end
  end
  if data.comments then
    for i = 1, #data.comments do
      local com = UgcDeepCopy(data.comments[i])
      com.root = blockRoot
      com.isPreview = true
      local commentsInst = GetInst("CommentsCreator"):CreateGlobalComments(com)
      local rect = commentsInst:GetCommentsRect()
      if minSize.left > rect[1].x then
        minSize.left = rect[1].x
      end
      if minSize.right < rect[2].x then
        minSize.right = rect[2].x
      end
      if minSize.top > rect[1].y then
        minSize.top = rect[1].y
      end
      if minSize.bom < rect[2].y then
        minSize.bom = rect[2].y
      end
    end
  end
  self.offsetSize = {x = 0, y = 0}
  self.offsetSize.x = -minSize.left + inv
  self.offsetSize.y = -minSize.top + inv
  minSize.right = math.max(minSize.right + self.offsetSize.x + inv, size.width)
  minSize.bom = math.max(minSize.bom + self.offsetSize.y + inv, size.height)
  self.offsetMaxSize = {
    width = minSize.right - size.width,
    height = minSize.bom - size.height
  }
  blockRoot:setSize(minSize.right, minSize.bom)
  blockRoot:setScale(self.scale, self.scale)
  local w = minSize.right * self.scale
  local h = minSize.bom * self.scale
  self.blockRoot:setSize(w, h)
  blockRoot:setPosition(self.offsetSize.x * self.scale, self.offsetSize.y * self.scale)
  for i = 1, #self.blocks do
    local x = self.blocks[i].cfg.x
    local y = self.blocks[i].cfg.y
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      x = self.blocks[i].cfg.arrange and self.blocks[i].cfg.arrange.x or self.blocks[i].cfg.x
      y = self.blocks[i].cfg.arrange and self.blocks[i].cfg.arrange.y or self.blocks[i].cfg.y
    end
    self.blocks[i].luaNode:GetUiNode():setPosition(x, y)
    if self.blocks[i].luaNode.RefreshRoot then
      self.blocks[i].luaNode:RefreshRoot()
    end
  end
end

function VisualCodeSavePreviewView:CreateEventsMenu()
  local beginPos = self.widgets.groupName:getPosition()
  for index = 1, #self.eventAndTrigger do
    local btn = self.btnList[index]
    if btn then
      btn:setVisible(true)
    else
      btn = UIPackage:createObject("ugc_visualcode", "textBtn")
      self.desPanel:addChild(btn)
      self.btnList[index] = btn
      FuiRegEventAutoRecycle(btn, UIEventType_Click, cc.handler(self, function(this)
        this:MenuClick(index)
      end), 1022)
    end
    btn:setPosition(78, beginPos.y + 10 + 35 * index)
    btn:setTitle(self.eventAndTrigger[index].name)
    btn:setSize(222, 29)
  end
  if #self.btnList > #self.eventAndTrigger then
    for i = #self.eventAndTrigger + 1, #self.btnList do
      self.btnList[i]:setVisible(false)
    end
  end
  local bgHeight = 154 - #self.eventAndTrigger * 35
  if 0 <= bgHeight then
    bgHeight = 0
  end
  self.widgets.eventListBg:setSize(304, 246 - bgHeight)
  self.desPanel:setSize(320, 624 - bgHeight)
end

function VisualCodeSavePreviewView:MenuClick(index)
  local blockInfo = self.eventAndTrigger[index]
  local offsetX = (blockInfo.blockcfg.x + self.offsetSize.x) * self.scale - 150
  local offsetY = (blockInfo.blockcfg.y + self.offsetSize.y) * self.scale - 150
  offsetX = math.max(0, offsetX)
  offsetX = math.min(offsetX, self.offsetMaxSize.width)
  offsetY = math.max(0, offsetY)
  offsetY = math.min(offsetY, self.offsetMaxSize.height)
  self.widgets.blockList:getScrollPane():setPosX(offsetX)
  self.widgets.blockList:getScrollPane():setPosY(offsetY)
  blockInfo.luaNode:PlayAnimation()
end

function VisualCodeSavePreviewView:ChangeName(text)
  self.widgets.nameEditBtn:setTitle(text)
end

function VisualCodeSavePreviewView:GetName()
  return self.widgets.nameEditBtn:getTitle()
end
