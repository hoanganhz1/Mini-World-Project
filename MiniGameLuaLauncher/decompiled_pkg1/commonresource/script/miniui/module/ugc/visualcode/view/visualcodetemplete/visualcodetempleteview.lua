local VisualCodeTempleteView = ClassEx("VisualCodeTempleteView")

function VisualCodeTempleteView:Init(param)
  self.root = param.root
  self.tempPreview = param.tempPreview
  self._msgHandler = GetInst("VisualCodeMsgHandler")
end

function VisualCodeTempleteView:InitView(model)
  self.model = model
  self.widgets = {}
  self.widgets.tmpList = self.root:getChild("tmpList")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.officialBtn = self.root:getChild("n1")
  self.widgets.CustomBtn = self.root:getChild("n5")
  self.widgets.text1 = self.root:getChild("n6")
  self.widgets.text2 = self.root:getChild("n7")
  FuiRegEventAutoRecycle(self.root, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end), 1001)
  self.widgets.tmpList:setVirtual()
  self.root:setVisible(false)
  self:SetListSize()
  self:InitPreView()
end

function VisualCodeTempleteView:SetListSize()
  local winSize = GRoot:getInstance():getSize()
  local width = winSize.width
  local cellwidth = 264
  local num = math.floor(width / cellwidth)
  local posX = (width - num * cellwidth) / 2
  if posX < 80 then
    num = num - 1
  end
  posX = (width - num * cellwidth) / 2
  local listWidth = num * cellwidth
  self.widgets.tmpList:setWidth(listWidth)
  self.widgets.tmpList:setX(posX)
end

function VisualCodeTempleteView:Show()
  self.root:setVisible(true)
end

function VisualCodeTempleteView:Hide()
  self.root:setVisible(false)
end

function VisualCodeTempleteView:ItemRender(nodeData, item)
  local name = item:getChild("name")
  local icon = item:getChild("icon")
  name:setText(nodeData.name)
  if nodeData.isCreateNew then
    icon:setURL("ui://ugc_visualcode/addCanvas")
  end
end

function VisualCodeTempleteView:ShowDetail()
  self.tempPreview:setVisible(true)
  self.root:setVisible(false)
end

function VisualCodeTempleteView:HideDetail()
  self.tempPreview:setVisible(false)
  self.root:setVisible(true)
end

function VisualCodeTempleteView:HideAll()
  self.tempPreview:setVisible(false)
  self.root:setVisible(false)
end

function VisualCodeTempleteView:InitPreView()
  self.widgets.btnCancel = self.tempPreview:getChild("btnCancel")
  self.widgets.btnOK = self.tempPreview:getChild("btnOK")
  self.widgets.blockList = self.tempPreview:getChild("blockList")
  self.widgets.desList = self.tempPreview:getChild("desList")
  FuiRegEventAutoRecycle(self.tempPreview, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end), 1001)
  self.scale = 0.7
  local node = self.widgets.desList:getChildAt(0)
  self.desPanel = node
  if node then
    self.widgets.name = node:getChild("tempName")
    self.widgets.des = node:getChild("des")
    self.widgets.text_des = node:getChild("n3")
    self.widgets.groupName = node:getChild("groupName")
    self.widgets.eventListBg = node:getChild("eventListBg")
  end
  self.btnList = {}
  self.blockRoot = self.widgets.blockList:getChildAt(0)
  self.rootGp = GComponent:create()
  self.blockRoot:addChild(self.rootGp)
end

function VisualCodeTempleteView:SetPreViewData(data, cfg)
  if self.eventListBg and not tolua.isnull(self.eventListBg) and self.btnList then
    for index, value in ipairs(self.btnList) do
      self.eventListBg:removeChild(value)
    end
    self.eventListBg = nil
  end
  local des = cfg.des or ""
  if des == "" then
    self.widgets.text_des:setVisible(false)
  else
    self.widgets.text_des:setVisible(true)
  end
  self.widgets.name:setText(cfg.name)
  self.widgets.des:setText(des)
  self.widgets.groupName:setText(data.block.groupName or "")
  if self.rootGp then
    self:CreatePreviewBlock(data.block, self.rootGp)
    self:CreateEventsMenu()
  end
end

function VisualCodeTempleteView:GetBlockName(cfg)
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

function VisualCodeTempleteView:CreatePreviewBlock(data, blockRoot)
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

function VisualCodeTempleteView:CreateEventsMenu()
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

function VisualCodeTempleteView:MenuClick(index)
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

function VisualCodeTempleteView:ShowTempList()
  self.widgets.tmpList:setVisible(true)
  self.widgets.text1:setVisible(false)
  self.widgets.text2:setVisible(false)
end

function VisualCodeTempleteView:ShowEmptyView()
  self.widgets.tmpList:setVisible(false)
  self.widgets.text1:setVisible(true)
  self.widgets.text2:setVisible(true)
end
