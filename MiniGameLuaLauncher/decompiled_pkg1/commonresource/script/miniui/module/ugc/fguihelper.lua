local FguiHelper = Class("FguiHelper", ClassList.MiniUICommonNodeClass)

function FguiHelper:Init(param)
  self.rightClickChildName = nil
  self.isOnListClickRight = false
  self.movable = false
  self.moveStartPos = nil
  self.moveChild = nil
  self.moveChildPos = nil
end

function FguiHelper:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:SetFrameStrata(16777215)
  self:initUI()
  self:adjustRootNodeRelation()
  GetInst("MiniUIComponents"):setCallback(self.treeView, "GList.itemRenderer", function(comp, idx, obj)
    self:TreeViewItemRender(comp, idx, obj)
  end)
  self.treeView:setVirtual()
  self:RegisterListener()
  self.chooseView = nil
  self.chooseChild = nil
  self.chooseIndex = 1
end

function FguiHelper:initUI()
  self.subView = self.rootNode:getChild("sub_view")
  self.chooseViewName = self.subView:getChild("choos_view")
  local chooseViewNameNode = self.chooseViewName:getChild("view_name")
  chooseViewNameNode:setFontSize(22)
  chooseViewNameNode:setColor({
    r = 255,
    g = 0,
    b = 255
  })
  self.indicatorView = self.rootNode:getChild("indicator_view")
  self.maskView = self.subView:getChild("mask")
  self.treeView = self.subView:getChild("tree_view")
  self.text1 = self.subView:getChild("text1")
  self.text2 = self.subView:getChild("text2")
  self.text3 = self.subView:getChild("text3")
  self.text4 = self.subView:getChild("text4")
  self.text5 = self.subView:getChild("text5")
  self.text6 = self.subView:getChild("text6")
  self.refreshBtn = self.subView:getChild("refresh_btn")
  self.moveBtn = self.subView:getChild("move_btn")
  self.revertBtn = self.subView:getChild("revert_btn")
  self.refreshBtn:setVisible(true)
end

function FguiHelper:refreshChooseItem()
  GetInst("MiniUIManager"):refreshModel(self.chooseIndex)
end

function FguiHelper:RegisterListener()
  self.subViewClickKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.subView, UIEventType_Click, function(obj, context)
    if context:getType() ~= UIEventType_Click then
      return
    end
  end)
  self.clickItemKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.treeView, UIEventType_ClickItem, function(obj, context)
    self:TreeViewItemClick(obj, context)
    self.moveChild = nil
    self.moveStartPos = nil
    self.touchStep = nil
    self.revertBtn:setVisible(false)
  end)
  self.chooseViewKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.chooseViewName, UIEventType_Click, function(obj, context)
    if not self.chooseView.getParent then
      return
    end
    local parentView = self.chooseView:getParent()
    if not parentView then
      self:RefreshChooseName()
      self:RefreshIndicatorView(self.chooseView)
      return
    end
    if not parentView.getChildren then
      return
    end
    local children = parentView:getChildren()
    if #children == 0 then
      return
    end
    self.chooseView = parentView
    self.moveChildPos = self.chooseView:getPosition()
    self.chooseChild = nil
    self.treeViewChildIndex = nil
    self:RefreshChooseName()
    self:GetOriginClassName(parentView)
    self:RefreshPackageInfo(parentView)
    self:RefreshIndicatorView(parentView)
    self.treeView:setNumItems(#children)
    self.moveChild = nil
    self.moveStartPos = nil
    self.touchStep = nil
    self.revertBtn:setVisible(false)
  end)
  self.keyDownKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode:getRoot(), UIEventType_KeyDown, function(obj, context)
    if context:getType() ~= UIEventType_KeyDown then
      return
    end
    local SDLK_LEFT = 37
    local SDLK_UP = 38
    local SDLK_RIGHT = 39
    local SDLK_DOWN = 40
    local keyCode = context:getDataValue()
    if keyCode ~= InputKeyCode.SDLK_TAB and keyCode ~= InputKeyCode.SDLK_ESCAPE and keyCode ~= InputKeyCode.SDLK_v and keyCode ~= InputKeyCode.SDLK_m and keyCode ~= SDLK_LEFT and keyCode ~= SDLK_UP and keyCode ~= SDLK_RIGHT and keyCode ~= SDLK_DOWN then
      return
    end
    if keyCode == InputKeyCode.SDLK_TAB then
      self:adjustRootNodeRelation()
    elseif keyCode == InputKeyCode.SDLK_ESCAPE then
      GetInst("MiniUIManager"):CloseUI("FguiHelper")
    elseif keyCode == InputKeyCode.SDLK_v then
      if self.chooseChild then
        self.chooseChild:toggleVisible()
        if self.chooseView then
          local children = self.chooseView:getChildren()
          self.treeView:setNumItems(#children)
        end
      elseif self.chooseView then
        self.chooseView:toggleVisible()
      end
    elseif keyCode == InputKeyCode.SDLK_m then
      self.movable = not self.movable
      self:UpdateMovableUI()
    elseif keyCode == SDLK_LEFT then
      self:MoveChooseView(-1, 0)
    elseif keyCode == SDLK_UP then
      self:MoveChooseView(0, -1)
    elseif keyCode == SDLK_RIGHT then
      self:MoveChooseView(1, 0)
    elseif keyCode == SDLK_DOWN then
      self:MoveChooseView(0, 1)
    end
    context:preventDefault()
    self.moveChild = nil
    self.moveStartPos = nil
    self.touchStep = nil
  end)
  self.refreshBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.refreshBtn, UIEventType_Click, function(obj, context)
    self:refreshChooseItem()
    self:RefreshSceneView()
    context:preventDefault()
  end)
  self.moveBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.moveBtn, UIEventType_Click, function(obj, context)
    self.movable = not self.movable
    self:UpdateMovableUI()
    self.moveChild = nil
    self.moveStartPos = nil
    self.touchStep = nil
  end)
  self.revertBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.revertBtn, UIEventType_Click, function(obj, context)
    if not self.moveChildPos or not self.chooseView then
      return
    end
    local target = self.chooseView
    if self.chooseChild then
      target = self.chooseChild
    end
    target:setPosition(self.moveChildPos.x, self.moveChildPos.y)
    self:RefreshIndicatorView(target)
    local children = self.chooseView:getChildren()
    self.treeView:setNumItems(#children)
    self.revertBtn:setVisible(false)
    self.moveChild = nil
    self.moveStartPos = nil
    self.touchStep = nil
  end)
  self.rightClickItemKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.treeView, UIEventType_RightClickItem, function(obj, context)
    local luaIndex = self:GetListClickItemIndex(context)
    if luaIndex < 0 then
      return
    end
    if not self.chooseView then
      return
    end
    local children = self.chooseView:getChildren()
    local rightClickChild = children[luaIndex]
    if not rightClickChild then
      return
    end
    self.isOnListClickRight = true
    self.rightClickChildName = rightClickChild:getName()
    ShowGameTips("\233\128\137\228\184\173\231\187\132\228\187\182\227\128\144" .. self.rightClickChildName .. "\227\128\145\239\188\140\229\156\168\231\169\186\231\153\189\229\164\132\229\143\179\233\148\174\229\143\140\229\135\187\229\143\175\229\164\141\229\136\182", 3)
  end)
  self.rightClickChooseViewKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.chooseViewName, UIEventType_RightClick, function(obj, context)
    if not self.chooseView then
      return
    end
    local chooseViewName = self.chooseView:getName()
    if not chooseViewName then
      return
    end
    self.isOnListClickRight = true
    self.rightClickChildName = chooseViewName
    ShowGameTips("\233\128\137\228\184\173\231\187\132\228\187\182\227\128\144" .. self.rightClickChildName .. "\227\128\145\239\188\140\229\156\168\231\169\186\231\153\189\229\164\132\229\143\179\233\148\174\229\143\140\229\135\187\229\143\175\229\164\141\229\136\182", 3)
  end)
  self.mouseRightClickKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode:getRoot(), UIEventType_RightClick, function(obj, context)
    if context:getType() ~= UIEventType_RightClick then
      return
    end
    local mouseRightInput = context:getInput()
    if not mouseRightInput then
      return
    end
    if not self.isOnListClickRight then
      self.rightClickChildName = nil
    end
    local isDouble = mouseRightInput:isDoubleClick()
    if isDouble == 1 then
      ShowGameTips("\230\139\183\232\180\157\230\136\144\229\138\159\239\188\154\231\187\132\228\187\182\229\144\141\228\184\186" .. self.rightClickChildName, 3)
      GetClientInfo():clickCopy(self.rightClickChildName)
    end
    self.isOnListClickRight = false
  end)
  self.touchBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode:getRoot(), UIEventType_TouchBegin, function(obj, context)
    self.moveChild = nil
    local mouseLeftInput = context:getInput()
    if not mouseLeftInput then
      return
    end
    local clickPos = mouseLeftInput:getPosition()
    self.moveStartPos = clickPos
    local clickPosX = clickPos.x
    local clickPosY = clickPos.y
    local pos = self.subView:localToGlobal({x = 0, y = 0})
    local width = self.subView:getWidth()
    local height = self.subView:getHeight()
    if clickPosX > pos.x and clickPosX < pos.x + width and clickPosY > pos.y and clickPosY < pos.y + height then
      return
    end
    self.touchStep = "begin"
    if not self.chooseView or tolua.isnull(self.chooseView) then
      self.chooseView = nil
      return
    end
    local target = self.chooseView
    if self.chooseChild then
      target = self.chooseChild
    end
    local chooseParent = target:getParent()
    if not chooseParent then
      return
    end
    pos = target:localToGlobal({x = 0, y = 0})
    width = target:getWidth()
    height = target:getHeight()
    if clickPosX > pos.x and clickPosX < pos.x + width and clickPosY > pos.y and clickPosY < pos.y + height then
      self.moveChild = target
    end
  end)
  self.touchMoveKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode:getRoot(), UIEventType_TouchMove, function(obj, context)
    if not self.movable then
      return
    end
    if not self.moveChild then
      return
    end
    local mouseLeftInput = context:getInput()
    if not mouseLeftInput then
      return
    end
    local movePos = mouseLeftInput:getPosition()
    if not self.moveStartPos then
      return
    end
    if not self.moveChildPos then
      return
    end
    local chaX = movePos.x - self.moveStartPos.x
    local chaY = movePos.y - self.moveStartPos.y
    self.moveChild:setPosition(self.moveChildPos.x + chaX, self.moveChildPos.y + chaY)
    self:RefreshIndicatorView(self.moveChild)
    if self.treeViewChildIndex then
      local children = self.treeView:getChildren()
      if self.treeViewChildIndex <= #children then
        local item = children[self.treeViewChildIndex]
        if item then
          self:TreeViewItemRender(nil, self.treeViewChildIndex - 1, item)
        end
      end
    end
    self.touchStep = "move"
    self.revertBtn:setVisible(true)
  end)
  self.touchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode:getRoot(), UIEventType_TouchEnd, function(obj, context)
    if self.touchStep == "begin" then
      self.revertBtn:setVisible(false)
      local mouseLeftInput = context:getInput()
      if not mouseLeftInput then
        return
      end
      local clickPos = mouseLeftInput:getPosition()
      local clickPosX = clickPos.x
      local clickPosY = clickPos.y
      local runScene = Director:getInstance():getRunningScene()
      if not runScene then
        return
      end
      local sceneRoot = runScene:getRoot()
      if not sceneRoot then
        return
      end
      local itemView = sceneRoot:getObjByPos({x = clickPosX, y = clickPosY})
      if not itemView then
        return
      end
      if not itemView.getChildren and itemView.getParent then
        itemView = itemView:getParent()
      end
      self:RefreshIndicatorView(itemView)
      self:GetOriginClassName(itemView)
      self.chooseView = itemView
      self.moveChildPos = self.chooseView:getPosition()
      self.chooseChild = nil
      self:RefreshPackageInfo(itemView)
      self:RefreshChooseName(itemView)
      self.treeViewChildIndex = nil
      if itemView.getChildren then
        local children = itemView:getChildren()
        self.treeView:setNumItems(#children)
      else
        self.treeView:setNumItems(0)
      end
    end
    self.moveChild = nil
    self.moveStartPos = nil
    self.touchStep = nil
  end)
  self.rightClickText1 = GetInst("MiniUIEventDispatcher"):addEventListener(self.text1, UIEventType_RightClick, function(obj, context)
    self:handleTextRightClick(context, 1)
  end)
  self.rightClickText2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.text2, UIEventType_RightClick, function(obj, context)
    self:handleTextRightClick(context, 2)
  end)
  self.rightClickText3 = GetInst("MiniUIEventDispatcher"):addEventListener(self.text3, UIEventType_RightClick, function(obj, context)
    self:handleTextRightClick(context, 3)
  end)
  self.rightClickText4 = GetInst("MiniUIEventDispatcher"):addEventListener(self.text4, UIEventType_RightClick, function(obj, context)
    self:handleTextRightClick(context, 4)
  end)
  self.rightClickText5 = GetInst("MiniUIEventDispatcher"):addEventListener(self.text5, UIEventType_RightClick, function(obj, context)
    self:handleTextRightClick(context, 5)
  end)
  self.rightClickText6 = GetInst("MiniUIEventDispatcher"):addEventListener(self.text6, UIEventType_RightClick, function(obj, context)
    self:handleTextRightClick(context, 6)
  end)
end

function FguiHelper:handleTextRightClick(context, textType)
  if not context then
    return
  end
  if type(textType) ~= "number" or textType < 0 or 6 < textType then
    return
  end
  if context:getType() ~= UIEventType_RightClick then
    return
  end
  local textObj
  if textType == 1 then
    textObj = self.text1
  elseif textType == 2 then
    textObj = self.text2
  elseif textType == 3 then
    textObj = self.text3
  elseif textType == 4 then
    textObj = self.text4
  elseif textType == 5 then
    textObj = self.text5
  else
    textObj = self.text6
  end
  local viewNameText = textObj:getChild("view_name")
  local textName = viewNameText:getText()
  if not textName then
    return
  end
  self.isOnListClickRight = true
  self.rightClickChildName = textName
end

function FguiHelper:onShow()
  self:RefreshSceneView()
end

function FguiHelper:RefreshSceneView()
  local runScene = Director:getInstance():getRunningScene()
  if not runScene then
    return
  end
  local groot = runScene:getRoot()
  local children = groot:getChildren()
  if #children == 0 then
    return
  end
  self.chooseView = groot
  self.chooseChild = nil
  self.treeViewChildIndex = nil
  self:RefreshChooseName()
  self:RefreshPackageInfo(groot)
  self.treeView:setNumItems(#children)
end

function FguiHelper:adjustRootNodeRelation()
  local curX = self.subView:getX()
  local yOffset = (GetScreenHeight() - self.subView:getHeight()) / 2
  if yOffset < 0 then
    yOffset = 0
  end
  if curX ~= 0 then
    self.subView:setPosition(0, yOffset)
  else
    self.subView:setPosition(GetScreenWidth() - self.subView:getWidth(), yOffset)
  end
end

function FguiHelper:RefreshChooseName()
  local chooseViewNameNode = self.chooseViewName:getChild("view_name")
  if not self.chooseView then
    return
  end
  local viewType = tolua.type(self.chooseView)
  local viewName = self.chooseView:getName()
  if viewName ~= "" then
    chooseViewNameNode:setText(viewName)
    return
  end
  viewName = "\232\175\165\230\142\167\228\187\182\230\178\161\230\156\137\230\140\135\229\174\154\229\144\141\229\173\151"
  if viewType == "miniui.GRoot" then
    viewName = viewType
  end
  chooseViewNameNode:setText(viewName)
end

function FguiHelper:TreeViewItemRender(comp, idx, obj)
  local children = self.chooseView:getChildren()
  local childView = children[idx + 1]
  local viewNameItem = tolua.cast(obj, "miniui.GComponent")
  local viewNameTxt = viewNameItem:getChild("view_name")
  local viewName = childView:getName()
  if viewName == "" then
    viewName = "\232\175\165\230\142\167\228\187\182\230\178\161\230\156\137\230\140\135\229\174\154\229\144\141\229\173\151    index=" .. idx + 1
  end
  local index = GetInst("MiniUIManager"):getReloadIndex(viewName)
  childView:setCustomData(index)
  local pos = childView:getPosition()
  local size = childView:getSize()
  local txt = childView:isVisible() and "\230\152\190\231\164\186" or "\233\154\144\232\151\143"
  if childView.getInternalVisible and not childView:getInternalVisible() then
    txt = "\230\142\167\229\136\182\229\153\168\233\154\144\232\151\143"
  end
  local x = math.floor(pos.x)
  local y = math.floor(pos.y)
  local width = math.floor(size.width)
  local height = math.floor(size.height)
  viewNameTxt:setText(viewName .. " x=" .. x .. " y=" .. y .. " w=" .. width .. " h=" .. height .. " \231\138\182\230\128\129\239\188\154" .. txt)
  viewNameTxt:setColor({
    r = 255,
    g = 255,
    b = 255
  })
  if self.treeViewChildIndex and idx + 1 == self.treeViewChildIndex then
    viewNameTxt:setColor({
      r = 255,
      g = 0,
      b = 0
    })
  end
end

function FguiHelper:TreeViewItemClick(obj, context)
  local luaIndex = self:GetListClickItemIndex(context)
  if luaIndex < 0 then
    return
  end
  if not self.chooseView then
    return
  end
  local children = self.chooseView:getChildren()
  local child = children[luaIndex]
  self:GetOriginClassName(child)
  self:RefreshPackageInfo(child)
  self:RefreshIndicatorView(child)
  self.chooseIndex = child:getCustomData()
  if not child.getChildren then
    self.treeViewChildIndex = luaIndex
    self.chooseChild = child
    local list_children = self.treeView:getChildren()
    for i = 1, #list_children do
      local viewNameTxt = list_children[i]:getChild("view_name")
      if viewNameTxt then
        if i == luaIndex then
          viewNameTxt:setColor({
            r = 255,
            g = 0,
            b = 0
          })
        else
          viewNameTxt:setColor({
            r = 255,
            g = 255,
            b = 255
          })
        end
      end
    end
    return
  end
  self.treeViewChildIndex = nil
  self.chooseView = child
  self.moveChildPos = self.chooseView:getPosition()
  self.chooseChild = nil
  self:RefreshChooseName()
  children = child:getChildren()
  self.treeView:setNumItems(#children)
end

function FguiHelper:GetListClickItemIndex(context)
  if not context then
    return -1
  end
  if not context.getData then
    return -1
  end
  local clickViewItem = tolua.cast(context:getData(), "miniui.GComponent")
  if not clickViewItem then
    return -1
  end
  local viewIndex = self.treeView:getChildIndex(clickViewItem)
  if viewIndex < 0 or viewIndex >= self.treeView:getNumItems() then
    return -1
  end
  local index = self.treeView:childIndexToItemIndex(viewIndex)
  local luaIndex = index + 1
  return luaIndex
end

function FguiHelper:RefreshPackageInfo(view)
  if not view then
    return
  end
  if not view.getPackageItem then
    return
  end
  local textView1 = self.text1:getChild("view_name")
  local textView2 = self.text2:getChild("view_name")
  local textView3 = self.text3:getChild("view_name")
  local textView4 = self.text4:getChild("view_name")
  local packageItem = view:getPackageItem()
  if not packageItem then
    textView1:setText("")
    textView2:setText("")
    textView3:setText("")
    textView4:setText("")
    return
  end
  local packageOwner = packageItem:getUIPackage()
  local pathName = packageOwner:getName()
  textView1:setText(pathName)
  local packageName = packageOwner:getAssetPath()
  textView2:setText(packageName)
  local folderName = packageItem:getPackageFolder()
  textView3:setText(folderName)
  local resName = packageItem:getPackageName()
  textView4:setText(resName)
end

function FguiHelper:RefreshIndicatorView(selectView)
  if not selectView then
    return
  end
  local isVisible = selectView:isVisible()
  if not isVisible then
  end
  if not selectView.getInternalVisible or not selectView:getInternalVisible() then
  end
  local width = selectView:getWidth()
  local height = selectView:getHeight()
  local pivot = selectView:getPivot()
  local scaleX = selectView:getScaleX()
  local scaleY = selectView:getScaleY()
  local isPivotAsAnchor = selectView:isPivotAsAnchor()
  local pivotX = pivot.x
  local pivotY = pivot.y
  local globalPos = selectView:localToGlobal({x = 0, y = 0})
  local nodePos = self.rootNode:globalToLocal(globalPos)
  self.indicatorView:setScale(scaleX, scaleY)
  self.indicatorView:setPivot(pivotX, pivotY, isPivotAsAnchor)
  self.indicatorView:setSize(width, height, isPivotAsAnchor)
  self.indicatorView:setPosition(nodePos.x, nodePos.y)
end

function FguiHelper:GetOriginClassName(view)
  if not view then
    return
  end
  local viewType = tolua.type(view)
  local textView5 = self.text5:getChild("view_name")
  local textView6 = self.text6:getChild("view_name")
  textView5:setText(viewType)
  textView6:setText(view:getName())
end

function FguiHelper:onHide()
end

function FguiHelper:onRemove()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.text1, self.rightClickText1)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.text2, self.rightClickText2)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.text3, self.rightClickText3)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.text4, self.rightClickText4)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.text5, self.rightClickText5)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.text6, self.rightClickText6)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.treeView, self.clickItemKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.treeView, self.rightClickItemKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.chooseViewName, self.rightClickChooseViewKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.chooseViewName, self.chooseViewKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.rootNode:getRoot(), self.keyDownKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.rootNode:getRoot(), self.mouseRightClickKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.rootNode:getRoot(), self.touchBeginKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.rootNode:getRoot(), self.touchMoveKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.rootNode:getRoot(), self.touchEndKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.refreshBtn, self.refreshBtnKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.moveBtn, self.moveBtnKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.revertBtn, self.revertBtnKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.subView, self.subViewClickKey)
  self.chooseView = nil
  self.moveChild = nil
end

function FguiHelper:UpdateMovableUI()
  if self.moveBtn then
    self.moveBtn:setTitle(self.movable and "\229\143\175\231\167\187\229\138\168" or "\228\184\141\229\143\175\231\167\187\229\138\168")
  end
end

function FguiHelper:MoveChooseView(x, y)
  if self.movable and self.chooseView then
    local target = self.chooseView
    if self.chooseChild then
      target = self.chooseChild
    end
    target:setPosition(target:getPosition().x + x, target:getPosition().y + y)
    self:RefreshIndicatorView(target)
    if self.treeViewChildIndex then
      local children = self.treeView:getChildren()
      if self.treeViewChildIndex <= #children then
        local item = children[self.treeViewChildIndex]
        if item then
          self:TreeViewItemRender(nil, self.treeViewChildIndex - 1, item)
        end
      end
    end
    self.revertBtn:setVisible(true)
  end
end
