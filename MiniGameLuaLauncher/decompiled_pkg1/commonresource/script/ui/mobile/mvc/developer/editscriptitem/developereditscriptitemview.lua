local DeveloperEditScriptItemView = Class("DeveloperEditScriptItemView", ClassList.UIBaseView)

function DeveloperEditScriptItemView:Create(param)
  return ClassList.DeveloperEditScriptItemView.new(param)
end

function DeveloperEditScriptItemView:Init()
  self.apiPanel = getglobal("DeveloperEditScriptItemAPI")
  self.apiDetailPanel = getglobal("DeveloperEditScriptItemAPIDetail")
  self.apiHideBtn = getglobal("DeveloperEditScriptItemHideAPIBtn")
  self:GetChild("Icon", self.apiHideBtn):SetSize(self.define.apiHideIconSizeX, self.define.apiHideIconSizeY)
  self.nameText = getglobal("DeveloperEditScriptItemName")
  self.contentBox = getglobal("DeveloperEditContentBox")
  self.rowText = getglobal("DeveloperEditContentSlidingFrameRow")
  self.saveBtn = getglobal("DeveloperEditScriptItemSaveBtn")
  self.importScriptBtn = getglobal("DeveloperEditScriptItemImportScriptBtn")
  self.clearBtn = getglobal("DeveloperEditScriptItemClearBtn")
  if GetClientInfo():isMobile() then
    self.clearBtn:SetPoint("left", "DeveloperEditScriptItemTitleBg", "left", 88, 70)
  end
  if self.define.TestHtmlEditor then
    getglobal("DeveloperEditContentBox"):Hide()
    getglobal("DeveloperEditContentSlidingFrameRow"):Hide()
    getglobal("DeveloperEditScriptItemAPIListBtn"):Hide()
    self.contentBox = getglobal("DeveloperEditScriptItemWebComponent")
    local language = get_game_lang()
    if 0 < language then
      self.contentBox:SetUrl("file:///webedit/index_en.html")
    end
  else
    getglobal("DeveloperEditContentBox"):Show()
    getglobal("DeveloperEditContentSlidingFrameRow"):Show()
    getglobal("DeveloperEditScriptItemWebComponent"):Hide()
    getglobal("DeveloperEditScriptItemAPIListBtn"):Show()
    GetInst("BrowserReferenceHandle"):SetInitCefBrowserFlag(true)
  end
end

function DeveloperEditScriptItemView:ShowAPIPanel()
  self.apiPanel:Show()
  self.apiHideBtn:Show()
  self.apiHideBtn:SetPoint("right", "DeveloperEditScriptItemAPIListBg", "left", 0, 0)
end

function DeveloperEditScriptItemView:HideAPIPanel()
  self.apiPanel:Hide()
  self.apiHideBtn:Hide()
end

function DeveloperEditScriptItemView:ShowAPIDetailPanel()
  self.apiDetailPanel:Show()
  self.apiHideBtn:SetPoint("right", "DeveloperEditScriptItemAPIDetailListBg", "left", 0, 0)
  self:HideAPICover()
end

function DeveloperEditScriptItemView:HideAPIDetailPanel(notHideSelect)
  self.apiDetailPanel:Hide()
  self.apiHideBtn:SetPoint("right", "DeveloperEditScriptItemAPIListBg", "left", 0, 0)
  if not notHideSelect then
    self:HideSelectAPI()
    self:ShowAPICover()
  end
end

function DeveloperEditScriptItemView:ShowAPICover()
  self:GetChild("ListBgCover", self.apiPanel):Show()
end

function DeveloperEditScriptItemView:HideAPICover()
  self:GetChild("ListBgCover", self.apiPanel):Hide()
end

function DeveloperEditScriptItemView:ShowSelectAPI(apiType, apiIndex)
  for i = 1, self.define.apiListDefine.typeCountMax do
    local typeItem = self:GetChild("ListAPIType" .. i, self.apiPanel)
    for j = 1, self.define.apiListDefine.apiCountMax do
      local apiItem = self:GetChild("Btn" .. j, typeItem)
      self:GetChild("Checked", apiItem):Hide()
    end
  end
  local typeItem = self:GetChild("ListAPIType" .. apiType, self.apiPanel)
  local apiItem = self:GetChild("Btn" .. apiIndex, typeItem)
  self:GetChild("Checked", apiItem):Show()
end

function DeveloperEditScriptItemView:HideSelectAPI()
  for i = 1, self.define.apiListDefine.typeCountMax do
    local typeItem = self:GetChild("ListAPIType" .. i, self.apiPanel)
    for j = 1, self.define.apiListDefine.apiCountMax do
      local apiItem = self:GetChild("Btn" .. j, typeItem)
      self:GetChild("Checked", apiItem):Hide()
    end
  end
end

function DeveloperEditScriptItemView:AddTabStringToContentBox()
  print("DeveloperEditScriptItemView:AddTabStringToContentBox(): ")
  local curText = self.contentBox:GetText()
  print("DeveloperEditScriptItemView:AddTabStringToContentBox(): curText = ", curText)
  self.contentBox:SetText(curText .. "    ")
end

function DeveloperEditScriptItemView:UpdateAPIInfo(apiData, stateList)
  if apiData then
    local y = 0
    for i = 1, self.define.apiListDefine.typeCountMax do
      local typeCount = #apiData
      local typeItem = self:GetChild("ListAPIType" .. i, self.apiPanel)
      if i <= typeCount then
        typeItem:Show()
        typeItem:SetPoint("top", "DeveloperEditScriptItemAPIListPlane", "top", 0, y)
        y = y + self.define.apiListDefine.typeSpacing
        self:GetChild("Name", typeItem):SetText(apiData[i][1].TypeName)
        if stateList[i] then
          for j = 1, self.define.apiListDefine.apiCountMax do
            local apiCount = #apiData[i]
            local apiItem = self:GetChild("Btn" .. j, typeItem)
            apiItem:SetClientID(i * self.define.apiBaseID + j)
            if j <= apiCount then
              apiItem:Show()
              apiItem:SetPoint("top", "DeveloperEditScriptItemAPIListPlane", "top", 0, y)
              y = y + self.define.apiListDefine.apiSpacing
              self:GetChild("Name", apiItem):SetText(apiData[i][j].FunctionName)
            else
              apiItem:Hide()
            end
          end
        else
          for j = 1, self.define.apiListDefine.apiCountMax do
            local apiItem = self:GetChild("Btn" .. j, typeItem)
            apiItem:Hide()
          end
        end
      else
        typeItem:Hide()
      end
    end
    if y > self.define.apiPlaneBaseHeight then
      self:GetChild("ListPlane", self.apiPanel):SetSize(self.define.apiPlaneBaseWidth, y)
    else
      self:GetChild("ListPlane", self.apiPanel):SetSize(self.define.apiPlaneBaseWidth, self.define.apiPlaneBaseHeight)
    end
  end
end

function DeveloperEditScriptItemView:UpdatePanelPos()
  getglobal("DeveloperEditContentSlidingFrame"):resetOffsetPos()
end

function DeveloperEditScriptItemView:UpdateScriptInfo(scriptData)
  self.contentBox:Show()
  if scriptData then
    if scriptData.title then
      self.nameText:SetText(scriptData.title)
    end
    if scriptData.content then
      self.contentBox:SetText(scriptData.content)
    end
  end
end

function DeveloperEditScriptItemView:UpdateButtonInfo(owid)
  if nil ~= owid then
    if GetClientInfo():isPC() then
      self.importScriptBtn:Hide()
    end
    self.saveBtn:Hide()
    self.clearBtn:Hide()
    getglobal("DeveloperEditScriptItemTitle"):SetText(GetS(25219))
  else
    if GetClientInfo():isPC() then
      self.importScriptBtn:Show()
    end
    self.saveBtn:Show()
    self.clearBtn:Show()
    getglobal("DeveloperEditScriptItemTitle"):SetText(GetS(13207))
  end
end

function DeveloperEditScriptItemView:UpdateAPIDetailInfo(apiData)
  self:GetChild("Title", self.apiDetailPanel):SetText(apiData.FunctionDesc)
  local desc = self.define.apiDesc1 .. apiData.Desc1 .. "\n" .. self.define.apiDesc2 .. apiData.Desc2 .. "\n" .. self.define.apiDesc3 .. apiData.Desc3 .. "\n" .. self.define.apiDesc4 .. "\n" .. apiData.Desc4
  self:GetChild("ListContent", self.apiDetailPanel):SetText(desc, 55, 54, 49)
end

function DeveloperEditScriptItemView:SetApiTypeOpenState(state, index)
  local typeItem = self:GetChild("ListAPIType" .. index, self.apiPanel)
  if state then
    self:GetChild("Dir", typeItem):SetAngle(self.define.apiTypeOpenAngle)
  else
    self:GetChild("Dir", typeItem):SetAngle(self.define.apiTypeCloseAngle)
  end
end

function DeveloperEditScriptItemView:UpdateRow()
  if not self.define.TestHtmlEditor then
    print("DeveloperEditScriptItemView:UpdateRow(): ")
    local contentText = self.contentBox:GetText()
    local row = self:GetReturnCount(contentText) + 1
    local text = ""
    for i = 1, row do
      text = text .. i .. "\n"
    end
    self.rowText:SetText(text, self.define.rowColor[1], self.define.rowColor[2], self.define.rowColor[3])
  end
end

function DeveloperEditScriptItemView:GetReturnCount(text)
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

function DeveloperEditScriptItemView:SetScriptCursor(cursor)
  if self.define.TestHtmlEditor and self.define.loadHtmlFlag then
    self.contentBox:SetCursor(cursor)
  end
end

function DeveloperEditScriptItemView:SetLibraryJsonData(json)
  if self.define.TestHtmlEditor then
    self.contentBox:SetLibraryJsonData(json)
  end
end

function DeveloperEditScriptItemView:SendItemIdToWeb(id, level)
  if self.contentBox and id then
    local parm = level and string.format("%s,%s", id, level) or id
    local script = string.format("JsInsertId('%s')", parm)
    self.contentBox:ExecuteJS(script)
    self.contentBox:ShowBrowserPanel(true)
  end
end
