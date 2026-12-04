local DeveloperScriptEditorView = Class("DeveloperScriptEditorView", ClassList.UIBaseView)

function DeveloperScriptEditorView:Create(param)
  return ClassList.DeveloperScriptEditorView.new(param)
end

function DeveloperScriptEditorView:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2605)
    self.richTextBrDeltaLine = 40
  end
end

function DeveloperScriptEditorView:InitView()
  self.widgets = {}
  self.widgets.titleText = self.root:getChild("title")
  self.widgets.scriptName = self.root:getChild("scriptName")
  self.widgets.apiPanel = self.root:getChild("apiFrame")
  self.widgets.apiDetailPanel = self.root:getChild("apiDetailFrame")
  self.widgets.saveBtn = self.root:getChild("saveBtn")
  self.widgets.closeBtn = self.root:getChild("btn_close")
  self.widgets.loadBtn = self.root:getChild("loadBtn")
  self.widgets.clearBtn = self.root:getChild("clearBtn")
  self.widgets.apiBtn = self.root:getChild("apiBtn")
  self.widgets.apiPanelList = self.root:getChildByPath("apiFrame.list")
  self.widgets.apiHideBtn = self.root:getChildByPath("apiDetailFrame.hideApiBtn")
  self.widgets.apiDetailFrameTitle = self.root:getChildByPath("apiDetailFrame.title")
  self.widgets.apiDetailFrameContent = self.root:getChildByPath("apiDetailFrame.content")
  self.widgets.lineNumberText = self.root:getChildByPath("contentFrame.row")
  self.widgets.lineHeightHelperText = self.root:getChildByPath("contentFrame.lineHeightHelper")
  self.widgets.contentBox = self.root:getChildByPath("contentFrame.content")
  self.widgets.contentRichTextBox = self.root:getChildByPath("contentFrame.contentRichText")
  self.widgets.contentBtn = self.root:getChildByPath("contentFrame.contentBtn")
  self.widgets.contentBkg = self.root:getChild("contentBkg")
  self.showStateController = self.root:getController("cShowState")
  if self.showStateController and GetClientInfo():isMobile() then
    self.showStateController:setSelectedIndex(GetClientInfo():isMobile() and 1 or 0)
  end
  self.apiDetailStateController = self.widgets.apiDetailPanel:getController("cShowState")
  if self.define.TestHtmlEditor then
    self.widgets.contentRichTextBox:setVisible(false)
    self.widgets.lineNumberText:setVisible(false)
    self.widgets.contentBox:setVisible(false)
    self.widgets.contentBtn:setVisible(false)
    self.widgets.apiBtn:setVisible(false)
    self.widgets.webComponent = GWebView:create()
    self.root:addChild(self.widgets.webComponent)
    self.widgets.webComponent:setSize(1278, 576)
    self.widgets.webComponent:setPosition(0, 141)
    self.widgets.webComponent:addRelation(self.widgets.contentBkg, Left_Left_RelationType)
    self.widgets.webComponent:addRelation(self.widgets.contentBkg, Top_Top_RelationType)
    self.widgets.webComponent:addRelation(self.widgets.contentBkg, Width_RelationType)
    self.widgets.webComponent:addRelation(self.widgets.contentBkg, Height_RelationType)
    self.widgets.contentBox = self.widgets.webComponent
    self.widgets.contentBox:setVisible(false)
    local language = get_game_lang()
    if 0 < language then
      self.widgets.contentBox:setUrl("file:///webedit/index_en.html")
    else
      self.widgets.contentBox:setUrl("file:///webedit/index.html")
    end
  else
    self.widgets.contentRichTextBox:setVisible(true)
    self.widgets.lineNumberText:setVisible(true)
    self.widgets.contentBox:setVisible(false)
    self.widgets.contentBtn:setVisible(true)
    self.widgets.apiBtn:setVisible(true)
    GetInst("BrowserReferenceHandle"):SetInitCefBrowserFlag(true)
  end
end

function DeveloperScriptEditorView:UpdateAPIInfo(apiData, stateList)
  if apiData then
    self:InitAPIlist(apiData, stateList)
  end
end

function DeveloperScriptEditorView:ShowAPIPanel()
  self.widgets.apiPanel:setVisible(true)
  self.widgets.apiHideBtn:setVisible(true)
end

function DeveloperScriptEditorView:HideAPIPanel()
  self.widgets.apiPanel:setVisible(false)
  self.widgets.apiHideBtn:setVisible(false)
end

function DeveloperScriptEditorView:IsAPIDetailPanelShrink()
  if self.apiDetailStateController then
    return self.apiDetailStateController:getSelectedIndex() == 0
  end
  return true
end

function DeveloperScriptEditorView:ShowAPIDetailPanel(isShrink)
  self.widgets.apiDetailPanel:setVisible(true)
  if self.apiDetailStateController then
    self.apiDetailStateController:setSelectedIndex(isShrink and 0 or 1)
  end
end

function DeveloperScriptEditorView:HideAPIDetailPanel(notHideSelect)
  self.widgets.apiDetailPanel:setVisible(false)
  if not notHideSelect then
  end
  if self.apiDetailStateController then
    self.apiDetailStateController:setSelectedIndex(0)
  end
end

function DeveloperScriptEditorView:UpdateScriptInfo(scriptData)
  if self.define.TestHtmlEditor then
    self.widgets.contentBox:setVisible(true)
  end
  if scriptData then
    if scriptData.title then
      self.widgets.scriptName:setText(scriptData.title)
    end
    if scriptData.content then
      self:SetContentText(scriptData.content)
    end
  end
end

function DeveloperScriptEditorView:SetContentText(text)
  if not self.define.TestHtmlEditor then
    self.widgets.contentBox:setVisible(false)
    local richContent = string.gsub(text, "<", "&lt;")
    local richContent = string.gsub(richContent, ">", "&gt;")
    local richContent = string.gsub(richContent, [[
(
)(%s*)(
)]], "%1%2 <br/>%3")
    local richContent = string.gsub(richContent, [[
(
)(%w+)(
)]], "%1%2<br/>%3")
    self.widgets.contentRichTextBox:setText(richContent)
  end
  self.widgets.contentBox:setText(text)
end

function DeveloperScriptEditorView:UpdateButtonInfo(owid)
  if nil ~= owid then
    if GetClientInfo():isPC() then
      self.widgets.loadBtn:setVisible(false)
    end
    self.widgets.saveBtn:setVisible(false)
    self.widgets.clearBtn:setVisible(false)
    self.widgets.titleText:setText(GetS(25219))
  else
    if GetClientInfo():isPC() then
      self.widgets.loadBtn:setVisible(true)
    end
    self.widgets.saveBtn:setVisible(true)
    self.widgets.clearBtn:setVisible(true)
    self.widgets.titleText:setText(GetS(13207))
  end
end

function DeveloperScriptEditorView:UpdateAPIDetailInfo(apiData)
  self.widgets.apiDetailFrameTitle:setText(apiData.FunctionDesc)
  local desc = self.define.apiDesc1 .. apiData.Desc1 .. "\n" .. self.define.apiDesc2 .. apiData.Desc2 .. "\n" .. self.define.apiDesc3 .. apiData.Desc3 .. "\n" .. self.define.apiDesc4 .. "\n" .. apiData.Desc4
  self.widgets.apiDetailFrameContent:setText(desc)
  self.widgets.apiDetailFrameContent:setColor({
    r = 55,
    g = 54,
    b = 49
  })
end

function DeveloperScriptEditorView:UpdateRow()
  if not self.define.TestHtmlEditor then
    local contentText = self.widgets.contentBox:getText()
    local row = self:GetReturnCount(contentText) + 1
    local text = ""
    for i = 1, row do
      text = text .. i .. "\n"
    end
    self.widgets.lineNumberText:setText(text)
    self.widgets.lineNumberText:setColor({
      r = self.define.rowColor[1],
      g = self.define.rowColor[2],
      b = self.define.rowColor[3]
    })
    local rowHeight = self.widgets.lineNumberText:getHeight()
    if 524 <= rowHeight then
      self.widgets.contentBox:setHeight(rowHeight)
      self.widgets.contentRichTextBox:setHeight(rowHeight)
    else
      self.widgets.contentBox:setHeight(524)
      self.widgets.contentRichTextBox:setHeight(524)
    end
  end
end

function DeveloperScriptEditorView:GetReturnCount(text)
  text = text or ""
  local returnCount = 0
  
  local function checkReturn(text, index)
    local nextIndex = string.find(text, "\n", index)
    if nextIndex ~= nil then
      returnCount = returnCount + 1
      checkReturn(text, nextIndex + 1)
    end
  end
  
  checkReturn(text, 1)
  return returnCount
end

function DeveloperScriptEditorView:SetScriptCursor(cursor)
  if self.define.TestHtmlEditor and self.define.loadHtmlFlag then
    self.widgets.contentBox:setCursor(cursor)
  end
end

function DeveloperScriptEditorView:SetLibraryJsonData(json)
  if self.define.TestHtmlEditor then
    self.widgets.contentBox:setLibraryJsonData(json)
  end
end

function DeveloperScriptEditorView:SendItemIdToWeb(id, level)
  if self.widgets.contentBox and id then
    local parm = level and string.format("%s,%s", id, level) or id
    local script = string.format("JsInsertId('%s')", parm)
    self.widgets.contentBox:executeJS(script)
    self.widgets.contentBox:showBrowserPanel(true)
  end
end

function DeveloperScriptEditorView:InitAPIlist(apiData, stateList)
  if not apiData or not stateList then
    return
  end
  local typeCount = #apiData
  self.widgets.apiPanelList:removeChildren()
  for i = 1, typeCount do
    local typeData = {
      name = apiData[i][1].TypeName,
      typeIndex = i
    }
    local typeNode = self:AddTreeNode(typeData, self.widgets.apiPanelList:getRootNode())
    if typeNode and i <= typeCount then
      local apiCount = #apiData[i]
      for j = 1, apiCount do
        local itemData = {
          name = apiData[i][j].FunctionName,
          index = i * self.define.apiBaseID + j
        }
        self:AddTreeNode(itemData, typeNode)
      end
    end
  end
end

function DeveloperScriptEditorView:AddTreeNode(data, root)
  local topNode = GTreeNode:create(true)
  topNode:setData(data)
  root:addChild(topNode)
  return topNode
end

function DeveloperScriptEditorView:renderAPINode(node, obj)
  local cell = node:getCell()
  local data = node:getData()
  if not (cell and data) or type(data) ~= "table" then
    return
  end
  local leaf = cell:getController("leaf")
  if not leaf then
    return
  end
  if data.index then
    leaf:setSelectedIndex(1)
  else
    leaf:setSelectedIndex(0)
  end
  cell:setText(data.name)
end
