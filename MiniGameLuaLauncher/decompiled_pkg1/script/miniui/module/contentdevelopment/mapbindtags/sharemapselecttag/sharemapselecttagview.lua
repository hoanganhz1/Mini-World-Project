local ShareMapSelectTagView = Class("ShareMapSelectTagView", ClassList.UIBaseView)

function ShareMapSelectTagView:Create(param)
  return ClassList.ShareMapSelectTagView.new(param)
end

function ShareMapSelectTagView:Init(param)
  self.super:Init(param)
  self.PackageName = "MapBindTag"
  self.CompName_SeledTag = "ComSeledTag"
  self.CompName_AddCusTag = "ComBtnAddCusTag"
  self.CompName_Tag = "ComBtnTag"
  self.CompName_SubTitle = "ComSubTitle"
  self.CompName_TagsLineItem = "TagsLineItem"
  self.CompName_TagsPoolItem = "TagsPoolItem"
  self.poolTagObjCache = {}
end

function ShareMapSelectTagView:InitView()
  if not tolua.isnull(self.root) then
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(3200)
  end
  self.poolTagObjCache = {}
end

function ShareMapSelectTagView:InitRule(maxLimit)
  self:ShowRuleView(false)
  self.widgets.ruleText:setText(GetS(28959, tostring(maxLimit)))
end

function ShareMapSelectTagView:GenEmptyLineObj(lineWidth)
  local lineObj = UIPackage:createObject(self.PackageName, self.CompName_TagsLineItem)
  lineObj:getChild("title"):setText("")
  return lineObj
end

function ShareMapSelectTagView:GenTagLineObjs(title, tags, lineObjs, lineWidth, clickFunc, funcObj, offsetx)
  local toolInterface = GetInst("MapBindTagsInterface")
  local lineObj = UIPackage:createObject(self.PackageName, self.CompName_TagsLineItem)
  local itemSeq = lineObj:getChild("itemSeqObj"):getWidth()
  local startPos = offsetx or 0
  if title then
    startPos = lineObj:getChild("titleSeqObj"):getWidth()
  end
  local curPos = startPos
  local preCnt = #lineObjs
  for index, value in ipairs(tags) do
    local node = UIPackage:createObject(self.PackageName, self.CompName_Tag)
    node:setChangeStateOnClick(false)
    local tagTitleObj = node:getChild("title")
    tagTitleObj:setText(value.content)
    toolInterface:ReAddEventListener(node, UIEventType_Click, function()
      clickFunc(funcObj, value)
    end)
    local nodeWidth = node:getWidth()
    if curPos ~= startPos and lineWidth < curPos + nodeWidth then
      lineObj = UIPackage:createObject(self.PackageName, self.CompName_TagsLineItem)
      curPos = startPos
    end
    if curPos == startPos and lineObjs[#lineObjs] ~= lineObj then
      lineObj:setWidth(lineWidth)
      if title and #lineObjs == preCnt then
        lineObj:getChild("title"):setText(title)
      else
        lineObj:getChild("title"):setText("")
      end
      table.insert(lineObjs, lineObj)
    end
    lineObj:addChild(node)
    node:setPosition(curPos, 0)
    curPos = curPos + node:getWidth() + itemSeq
    if value.id then
      self.poolTagObjCache[value.id] = node
    end
    if value.content then
      self.poolTagObjCache[value.content] = node
    end
  end
end

function ShareMapSelectTagView:InitTagPool(tagPoolData, clickFunc, funcObj)
  self.widgets.inputCompObj:setVisible(false)
  local toolInterface = GetInst("MapBindTagsInterface")
  clickFunc = clickFunc or function()
    print("InitTagPool clickFunc is nil")
  end
  self.poolTagObjCache = {}
  self.widgets.tagPoolList:removeChildren()
  local lineWidth = self.widgets.tagPoolList:getWidth()
  local stretchLine = 3
  for index, oneData in ipairs(tagPoolData) do
    local lineObjs = {}
    if oneData.tags and #oneData.tags > 0 then
      self:GenTagLineObjs(nil, oneData.tags, lineObjs, lineWidth, clickFunc, funcObj)
      if stretchLine < #lineObjs then
        lineObjs = {}
        local offsetx = 18
        self:GenTagLineObjs(nil, oneData.tags, lineObjs, lineWidth - offsetx * 2, clickFunc, funcObj, offsetx)
      end
    elseif oneData.groups and 0 < #oneData.groups then
      for index, group in ipairs(oneData.groups) do
        if group.tags and #group.tags > 0 then
          self:GenTagLineObjs(group.title, group.tags, lineObjs, lineWidth, clickFunc, funcObj)
        end
      end
    end
    if 0 < #lineObjs then
      local tagsPoolItemObj = UIPackage:createObject(self.PackageName, self.CompName_TagsPoolItem)
      tagsPoolItemObj:getChild("title"):setText(oneData.title or "")
      local list = tagsPoolItemObj:getChild("list")
      list:removeChildren()
      if stretchLine < #lineObjs then
        tagsPoolItemObj:getController("showStretch"):setSelectedIndex(1)
        local headReplace = self:GenEmptyLineObj(lineWidth)
        local footReplace = self:GenEmptyLineObj(lineWidth)
        local stretchTouchObjH = tagsPoolItemObj:getChild("stretchTouchObj"):getHeight()
        local getLineGap = list:getLineGap()
        headReplace:setHeight(1)
        footReplace:setHeight(math.max(0, stretchTouchObjH - getLineGap))
        table.insert(lineObjs, 1, headReplace)
        table.insert(lineObjs, footReplace)
      else
        tagsPoolItemObj:getController("showStretch"):setSelectedIndex(0)
      end
      for index, obj in ipairs(lineObjs) do
        obj:setVisible(index <= 4 or index == #lineObjs)
        list:addChild(obj)
      end
      
      local function stretchFunc(isCodeCall)
        local showAll = false
        if tagsPoolItemObj:getController("stretchStatus"):getSelectedIndex() == 0 then
          tagsPoolItemObj:getController("stretchStatus"):setSelectedIndex(1)
          showAll = true
        else
          tagsPoolItemObj:getController("stretchStatus"):setSelectedIndex(0)
          showAll = false
        end
        local list = tagsPoolItemObj:getChild("list")
        for index = 1, list:getNumItems() do
          local obj = list:getChildAt(index - 1)
          obj:setVisible(showAll or index <= 4 or index == #lineObjs)
        end
        list:resizeToFit(list:getNumItems())
      end
      
      toolInterface:ReAddEventListener(tagsPoolItemObj:getChild("stretchTouchObj"), UIEventType_Click, function()
        stretchFunc(false)
      end)
      tagsPoolItemObj:getController("stretchStatus"):setSelectedIndex(1)
      stretchFunc(true)
      self.widgets.tagPoolList:addChild(tagsPoolItemObj)
    end
  end
end

function ShareMapSelectTagView:ShowRuleView(value)
  self.widgets.groupRule:setVisible(value or false)
end

function ShareMapSelectTagView:RefreshSelectedTag(selectedData, clickFunc, addCustClickFunc, obj)
  local toolInterface = GetInst("MapBindTagsInterface")
  clickFunc = clickFunc or function()
    print("clickFunc is nil")
  end
  addCustClickFunc = addCustClickFunc or function()
    print("addCustClickFunc is nil")
  end
  self.widgets.selectedList:removeChildren()
  for index, value in ipairs(selectedData) do
    local node = UIPackage:createObject(self.PackageName, self.CompName_SeledTag)
    local title = node:getChild("title")
    local cancelTouchObj = node:getChild("cancelTouchObj")
    title:setText(value.content)
    toolInterface:ReAddEventListener(cancelTouchObj, UIEventType_Click, function()
      clickFunc(obj, value)
    end)
    self.widgets.selectedList:addChild(node)
    self:SetPoolTagSelected(value, true)
  end
  local node = UIPackage:createObject(self.PackageName, self.CompName_AddCusTag)
  toolInterface:ReAddEventListener(node, UIEventType_Click, function()
    addCustClickFunc(obj, value)
  end)
  self.widgets.selectedList:addChild(node)
  self.widgets.selectedList:resizeToFit(self.widgets.selectedList:getNumItems())
  self.widgets.selectCnt:setText(string.format("(%d/%d)", #selectedData, selectedData.max or 7))
end

function ShareMapSelectTagView:SetPoolTagSelected(tagInfo, value)
  local obj = self.poolTagObjCache[tagInfo.id] or self.poolTagObjCache[tagInfo.content]
  if obj and not tolua.isnull(obj) then
    obj:setSelected(value)
  end
end

function ShareMapSelectTagView:ShowInputMode(show)
  local selectListNum = self.widgets.selectedList:getNumItems()
  if show then
    self.widgets.inputCompObj:setVisible(true)
    self.widgets.inputEdit:setText("")
    if selectListNum <= 1 then
      self.widgets.selectedList:setVisible(false)
    end
    if 0 < selectListNum then
      local obj = self.widgets.selectedList:getChildAt(selectListNum - 1)
      obj:setVisible(false)
    end
  else
    self.widgets.inputCompObj:setVisible(false)
    self.widgets.inputEdit:setText("")
    self.widgets.selectedList:setVisible(true)
    if 0 < selectListNum then
      local obj = self.widgets.selectedList:getChildAt(selectListNum - 1)
      obj:setVisible(true)
    end
  end
  self.widgets.selectedList:resizeToFit(self.widgets.selectedList:getNumItems())
  if self.widgets.groupContent:isAutoSizeDisabled() then
    self.widgets.groupContent:resizeChildren(0, 0)
  end
end

function ShareMapSelectTagView:GetInputText()
  local text = self.widgets.inputEdit:getText()
  return self:FormatStr(text)
end

function ShareMapSelectTagView:InputEditLostFocus()
  local text = self.widgets.inputEdit:getText()
  self.widgets.inputEdit:setText(self:FormatStr(text))
end

function ShareMapSelectTagView:FormatStr(text)
  local text = string.gsub(text, "%s+", "")
  text = string.gsub(text, "%p+", "")
  text = self:FilterChineseFlag(text)
  local text_final = GetInst("GameHallToolInterface"):CutStringByChar(text, 18, "")
  return text_final
end

function ShareMapSelectTagView:FilterChineseFlag(text)
  text = string.gsub(text, "\227\128\130", "")
  text = string.gsub(text, "\239\188\159", "")
  text = string.gsub(text, "\239\188\129", "")
  text = string.gsub(text, "\239\188\140", "")
  text = string.gsub(text, "\227\128\129", "")
  text = string.gsub(text, "\239\188\155", "")
  text = string.gsub(text, "\227\128\138", "")
  text = string.gsub(text, "\227\128\139", "")
  text = string.gsub(text, "\239\188\154", "")
  text = string.gsub(text, "\226\128\156", "")
  text = string.gsub(text, "\226\128\157", "")
  text = string.gsub(text, "\226\128\152", "")
  text = string.gsub(text, "\226\128\153", "")
  text = string.gsub(text, "\239\188\136", "")
  text = string.gsub(text, "\239\188\137", "")
  text = string.gsub(text, "\226\128\148\226\128\148", "")
  text = string.gsub(text, "\239\191\165", "")
  text = string.gsub(text, "\226\128\166", "")
  text = string.gsub(text, "\239\189\155", "")
  text = string.gsub(text, "\239\189\157", "")
  text = string.gsub(text, "\227\128\144", "")
  text = string.gsub(text, "\227\128\145", "")
  return text
end
