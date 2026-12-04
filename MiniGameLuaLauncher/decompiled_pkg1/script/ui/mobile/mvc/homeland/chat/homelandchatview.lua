local HomeLandChatView = Class("HomeLandChatView", ClassList.UIBaseView)
local mnw = _G.mnw_my_global
local ChatCfg = _G.HomeLandChatCfg
local getglobal = _G.getglobal
local ScreenHeight_View = 0
local panelNames = {
  [ChatCfg.NavId.HomeLand] = ChatCfg.UiName.HomeLandPanel,
  [ChatCfg.NavId.QQ] = ChatCfg.UiName.QQPanel,
  [ChatCfg.NavId.Mini] = ChatCfg.UiName.MiniPanel
}

function HomeLandChatView:Create(param)
  return mnw.interface:inherit({
    ClassList.HomeLandChatView.new(param)
  })
end

function HomeLandChatView:Init()
end

function HomeLandChatView:Start()
  self:my_print("HomeLandChatView:Start..")
  self:__viewInit()
end

function HomeLandChatView:DoReset()
end

function HomeLandChatView:ChangeTab(idx)
  self.curTabIdx = idx
  for k, panel in pairs(self.panels) do
    if idx == k then
      panel:Show()
    else
      panel:Hide()
    end
  end
  local w = self.curTabIdx == ChatCfg.NavId.HomeLand and ChatCfg.Layout.CenterPanel.BgSize1[1] or ChatCfg.Layout.CenterPanel.BgSize2[1]
  self:getUiByName(ChatCfg.UiName.MainBg):SetWidth(w)
  local screenWidth = self.root:GetRealWidth()
  local screenHeight = self.root:GetRealHeight()
  local scale = UIFrameMgr:GetScreenScale()
  local wScale = screenWidth / 1480
  local hScale = screenHeight / screenHeight
  local texScale = wScale > hScale and wScale or hScale
  self:getUiByName(ChatCfg.UiName.MainBg):SetHeight(math.ceil(screenHeight * texScale / scale))
  local relativeToName = self.panels[self.curTabIdx]:GetName() .. ChatCfg.UiName.Relative.Bottom .. "EmojiBtn"
  self:getUiByName(ChatCfg.UiName.EmojiFrame):SetPoint("bottomleft", relativeToName, "bottomleft", -45, -50)
  for key, navItem in pairs(self.navItemList) do
    navItem:setItemHighlight(self.curTabIdx == navItem:uiRoot():GetClientID())
  end
end

function HomeLandChatView:RefreshMsgListView(idx, msgListData, bScollToBottom)
  if type(msgListData) ~= "table" then
    return
  end
  self:__initChatMsgListView(#msgListData, bScollToBottom, idx)
end

function HomeLandChatView:RefreshFriendList(listData)
  if type(listData) ~= "table" or #listData == 0 then
    return
  end
  self:__initFriendListview(#listData)
end

function HomeLandChatView:ChangeFriendItem(curUin)
  self:showMiniCaptonQuestion(curUin == GetMiniCaptainUin())
  self:__setFriendItemHightlight(curUin)
end

function HomeLandChatView:getEditBoxText()
  return self.editBoxList[self.curTabIdx]:GetText()
end

function HomeLandChatView:setEditBoxText(text)
  if type(text) == "string" then
    self.editBoxList[self.curTabIdx]:SetText(text)
  end
end

function HomeLandChatView:getFriendItemById(id)
  for index, ui in ipairs(self.friendItemList[self.curTabIdx]) do
    if id == ui.helper:uiRoot():GetClientID() then
      return ui
    end
  end
end

function HomeLandChatView:UpdateLoadFlag(loadingAnimList, uinSendFailedList)
  loadingAnimList = loadingAnimList or {}
  uinSendFailedList = uinSendFailedList or {}
  for navId, uiList in pairs(self.chatMsgList) do
    for _, ui in pairs(uiList) do
      if not tolua.isnull(ui) then
        local data = ui.helper:getData()
        if data and data.uin and data.not_time then
          local kId = data.uin .. tostring(data.not_time)
          local bShowLoadFlag, bShowNotSend = false, false
          if uinSendFailedList[kId] then
            bShowNotSend = true
            bShowLoadFlag = false
          end
          if loadingAnimList[kId] and not bShowNotSend then
            ui.helper:DoFlagImgRotate()
            bShowLoadFlag = true
          end
          ui.helper:ShowLoadFlag(bShowLoadFlag, bShowNotSend)
        end
      else
        self:my_print("[HomeLandChatView:UpdateLoadFlag]error:invalid ptr.")
      end
    end
  end
end

function HomeLandChatView:ShowMessageFunction(clickedMsgItem)
  local msgList = self.chatMsgList[self.curTabIdx]
  for _, msgUi in pairs(msgList) do
    if not tolua.isnull(msgUi) then
      local isClickedMsgItem = clickedMsgItem == msgUi
      if isClickedMsgItem then
        msgUi.helper:DoTextClicked()
      end
      msgUi.helper:ShowMessageFunction(isClickedMsgItem)
    end
  end
end

function HomeLandChatView:UpdateRedTag(navRedTagList, qqRedList, friendRedTagList)
  local function __updateViewRed(uiList, redList, isUin)
    uiList = uiList or {}
    
    redList = redList or {}
    for k, ui in pairs(uiList) do
      local uiCls = isUin and ui.helper or ui
      if not uiCls:isItemHighlight() then
        if isUin then
          uiCls:showUiRedTag(redList[uiCls:uin()] == true)
        else
          uiCls:showUiRedTag(redList[uiCls:getData().id] == true)
        end
      else
        uiCls:showUiRedTag(false)
      end
    end
  end
  
  __updateViewRed(self.navItemList, navRedTagList)
  __updateViewRed(self.friendItemList[ChatCfg.NavId.Mini], friendRedTagList, true)
  __updateViewRed(self.friendItemList[ChatCfg.NavId.QQ], qqRedList, true)
end

function HomeLandChatView:showMiniCaptonQuestion(bShow)
  self:setUiVisible(self:getUiByName(ChatCfg.UiName.MiniCaption), bShow)
  self:setUiVisible(self.miniPanelBottom, not bShow)
end

function HomeLandChatView:ShowEmojFrame(bShow)
  self:setUiVisible(self:getUiByName(ChatCfg.UiName.EmojiMask), bShow ~= false)
end

function HomeLandChatView:getCurFriendListViewName()
  local panelName = panelNames[self.curTabIdx] or ""
  return panelName .. ChatCfg.UiName.Relative.FriendListView
end

function HomeLandChatView:getCurChatMsgListViewName()
  local panelName = panelNames[self.curTabIdx] or ""
  return panelName .. ChatCfg.UiName.Relative.ChatMsgList
end

function HomeLandChatView:getCurChatMsgListView()
  return self.sfMsgList[self.curTabIdx]
end

function HomeLandChatView:__setFriendItemHightlight(selectUin)
  if self.curTabIdx ~= ChatCfg.NavId.HomeLand then
    for navId, uiTable in pairs(self.friendItemList) do
      for _, ui in pairs(uiTable) do
        ui.helper:setItemHighlight(selectUin == ui.helper:getData().uin)
      end
    end
  end
end

function HomeLandChatView:TableCellAtIndex(tableView, index, data)
  local panelName = panelNames[self.curTabIdx] or ""
  local friendListName = panelName .. ChatCfg.UiName.Relative.FriendListView
  local chatMsgListName = panelName .. ChatCfg.UiName.Relative.ChatMsgList
  local cell
  local tName = tableView:GetName()
  if tName == self:getCurFriendListViewName() then
    cell = self:__friendItemTableCellAtIndex(tableView, index, data)
  elseif tName == self:getCurChatMsgListViewName() then
    cell = self:__msgItemTableCellAtIndex(tableView, index, data)
  end
  return cell
end

function HomeLandChatView:TableCellSizeForIndex(tableView, index, data)
  local panelName = panelNames[self.curTabIdx] or ""
  local friendListName = panelName .. ChatCfg.UiName.Relative.FriendListView
  local chatMsgListName = panelName .. ChatCfg.UiName.Relative.ChatMsgList
  local tName = tableView:GetName()
  if tName == friendListName then
    return self:__friendItemTableCellSizeForIndex(tableView, index)
  elseif tName == chatMsgListName then
    return self:__msgItemTableCellSizeForIndex(tableView, index, data)
  end
  return 0, 0, 0, 0
end

function HomeLandChatView:TableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
    local cachelist = self.chatMsgList[self.curTabIdx] or {}
    for k, ui in pairs(cachelist) do
      if cell == ui then
        if cell.helper then
          cell.helper = nil
        end
        cachelist[k] = nil
      end
    end
  end
end

function HomeLandChatView:DoUpdate()
  if not self:uiRoot() then
    return
  end
end

function HomeLandChatView:UpdateMiniCaptionQuestions(typeindex, curChattingUin)
  ShowLoadLoopFrame(false)
  if curChattingUin == GetMiniCaptainUin() then
    if ns_advert.server_fqa and #ns_advert.server_fqa > 0 then
      local t = ns_advert.server_fqa[typeindex]
      for i = 1, 10 do
        local btn = self.miniCaptonQuestionBtns[i]
        if i <= #t then
          btn:Show()
          self.miniCaptonQuestionBtnTexts[i]:SetText(t[i].q)
          btn:SetClientString(t[i].a)
        else
          btn:Hide()
        end
      end
      local questionFrame = self:getUiByName(ChatCfg.UiName.MiniCaptionQuestion)
      questionFrame:Show()
      self:getUiByName(ChatCfg.UiName.MiniCaptionQuestionArrow):SetPoint("topleft", questionFrame:GetName(), "bottomleft", 30 + (typeindex - 1) * 180, 0)
    else
      ShowGameTipsWithoutFilter(GetS(146), 3)
    end
  end
end

function HomeLandChatView:RespSendChatMsg(msg)
  if msg then
    for key, ui in pairs(self.chatMsgList[self.curTabIdx]) do
      if ui.helper then
        local data = ui.helper:getData()
        if data and msg.time == data.time then
          if ui.helper.DoRespSendChatMsg then
            ui.helper:DoRespSendChatMsg()
          end
          return
        end
      end
    end
  end
end

function HomeLandChatView:DoOnFriendNotify(fridData)
  if fridData then
    for index, ui in ipairs(self.friendItemList[self.curTabIdx]) do
      local data = ui.helper:getData()
      if data and fridData.uin == data.uin then
        ui.helper:refreshByData(fridData, data.luaIdx)
        break
      end
    end
  end
end

function HomeLandChatView:OnRecvFriendMsg(msg)
end

function HomeLandChatView:__viewInit()
  self.curTabIdx = ChatCfg.NavId.HomeLand
  self.allUi = mnw.interface:cacheAllUi(ChatCfg.UiName)
  self:setUiRootName(ChatCfg.UiName.HomeLandChat)
  local scale = UIFrameMgr:GetScreenScale()
  local screenHeight = GetScreenHeight() / scale
  ScreenHeight_View = screenHeight
  ChatCfg.Layout.CenterPanel.BgSize1 = {876, screenHeight}
  ChatCfg.Layout.CenterPanel.BgSize2 = {1166, screenHeight}
  ChatCfg.Layout.ChatMsgList.Size = {
    w = 681,
    h = screenHeight - 80 - 90
  }
  ChatCfg.Layout.FriendList.Size = {
    w = 268,
    h = screenHeight - 14
  }
  local panelNames = {
    [ChatCfg.NavId.HomeLand] = ChatCfg.UiName.HomeLandPanel,
    [ChatCfg.NavId.Mini] = ChatCfg.UiName.MiniPanel,
    [ChatCfg.NavId.QQ] = ChatCfg.UiName.QQPanel
  }
  self.panels = {
    [ChatCfg.NavId.HomeLand] = self:getUiByName(ChatCfg.UiName.HomeLandPanel),
    [ChatCfg.NavId.Mini] = self:getUiByName(ChatCfg.UiName.MiniPanel),
    [ChatCfg.NavId.QQ] = self:getUiByName(ChatCfg.UiName.QQPanel)
  }
  self.sfMsgList = {}
  self.sfPanelMsgList = {}
  self.sfFriendList = {}
  self.sfPanelFriendList = {}
  self.friendItemList = {}
  self.friendItemList[ChatCfg.NavId.HomeLand] = {}
  self.friendItemList[ChatCfg.NavId.Mini] = {}
  self.friendItemList[ChatCfg.NavId.QQ] = {}
  self.editBoxList = {}
  self.chatMsgList = {}
  self.chatMsgList[ChatCfg.NavId.HomeLand] = {}
  self.chatMsgList[ChatCfg.NavId.Mini] = {}
  self.chatMsgList[ChatCfg.NavId.QQ] = {}
  self.allUi.BgFriendList = getglobal(ChatCfg.UiName.HomeLandPanel .. ChatCfg.UiName.Relative.BgFriendList)
  self.allUi.Bkg2FriendList = getglobal(ChatCfg.UiName.HomeLandPanel .. ChatCfg.UiName.Relative.Bkg2FriendList)
  self.allUi.ChatMsgList = getglobal(ChatCfg.UiName.HomeLandPanel .. ChatCfg.UiName.Relative.ChatMsgList)
  self.allUi.ChatMsgListPanel = getglobal(ChatCfg.UiName.HomeLandPanel .. ChatCfg.UiName.Relative.ChatMsgListPanel)
  self.miniPanelBottom = getglobal(ChatCfg.UiName.MiniPanel .. ChatCfg.UiName.Relative.Bottom)
  for k, panel in pairs(self.panels) do
    self.editBoxList[k] = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.ChatEdit)
    self.sfPanelFriendList[k] = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.FriendListViewPanel)
    self.sfFriendList[k] = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.FriendListView)
    self.sfPanelMsgList[k] = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.ChatMsgListPanel)
    self.sfMsgList[k] = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.ChatMsgList)
    local BkgCenter = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.BkgCenter)
    local center = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.Center)
    local bottom = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.Bottom)
    local BgFriendList = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.BgFriendList)
    local Bkg2FriendList = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.Bkg2FriendList)
    BkgCenter:SetHeight(screenHeight - bottom:GetHeight())
    center:SetHeight(screenHeight - bottom:GetHeight())
    BgFriendList:SetHeight(screenHeight)
    Bkg2FriendList:SetHeight(screenHeight - 14)
    self.sfFriendList[k]:SetSize(ChatCfg.Layout.FriendList.Size.w, ChatCfg.Layout.FriendList.Size.h)
    self.sfPanelFriendList[k]:SetSize(ChatCfg.Layout.FriendList.Size.w, ChatCfg.Layout.FriendList.Size.h)
    bottom:SetPoint("bottomleft", panel:GetName(), "bottomleft", k == ChatCfg.NavId.HomeLand and 179 or 469, 0)
    center:SetPoint("topleft", panel:GetName(), "topleft", k == ChatCfg.NavId.HomeLand and 179 or 469, 0)
    if k == ChatCfg.NavId.HomeLand then
      panel:SetSize(unpack(ChatCfg.Layout.CenterPanel.BgSize1))
      self.sfFriendList[ChatCfg.NavId.HomeLand]:Hide()
      self.allUi.BgFriendList:Hide()
      self.allUi.Bkg2FriendList:Hide()
      self.allUi.ChatMsgList:SetHeight(screenHeight - 80 - 90)
      self.allUi.ChatMsgListPanel:SetHeight(screenHeight - 80 - 90)
    else
      panel:SetSize(unpack(ChatCfg.Layout.CenterPanel.BgSize2))
    end
    local tipText = getglobal(panel:GetName() .. ChatCfg.UiName.Relative.TipText)
    tipText:SetText(GetS(4718) .. "#n\n" .. GetS(31051))
  end
  self:__initNavBarList()
  self:__initMiniCaption()
  self.friendsChatMsgCellForSize = self:__createTestChatMsgCell(ChatCfg.CellFriendForSizeName, ChatCfg.UiName.TemplateChatMsgItem, class.ChatMsg, "Button")
  self.homeLandChatMsgCellForSize = self:__createTestChatMsgCell(ChatCfg.CellHomeLandForSizeName, ChatCfg.UiName.TemplateHomeLandChatMsgItem, class.HomeLandChatMsg, "Frame")
  self:__InitEmojis()
end

function HomeLandChatView:__createTestChatMsgCell(cellName, templateName, clsName, typeName)
  if not getglobal(cellName) then
    local cell = UIFrameMgr:CreateFrameByTemplate(typeName, cellName, templateName, "UIClient")
    cell:Hide()
    cell.helper = clsName.new(cell)
  end
  return getglobal(cellName)
end

function HomeLandChatView:__InitEmojis()
  local uiEmojiFrame = self:getUiByName(ChatCfg.UiName.EmojiFrame)
  local relativeTo = uiEmojiFrame:GetName() .. "Bkg"
  for i = 1, #ChatCfg.Emojis do
    local btnUI = uiEmojiFrame:GetName() .. ChatCfg.UiName.Relative.EmojiBtn .. i
    if not HasUIFrame(btnUI) then
      break
    end
    local e = ChatCfg.Emojis[i]
    local x = 5 + (i - 1) % 6 * 70
    local y = (math.ceil(i / 6) - 1) * 73
    getglobal(btnUI .. "Normal"):SetTexUV(e.icon)
    getglobal(btnUI .. "PushedBG"):SetTexUV(e.icon)
    local uiBtn = getglobal(btnUI)
    uiBtn:SetPoint("topleft", relativeTo, "topleft", x, y)
    uiBtn:addScriptFunc(ChatCfg.ScriptEventId.OnClick, "GetInst('UIManager'):GetCtrl('HomeLandChat'):EmojClicked()")
  end
end

function HomeLandChatView:__initFriendListview(row, tabIdx, bScollToBottom)
  row = row or 0
  tabIdx = tabIdx or self.curTabIdx
  local uiFrame = self.sfFriendList[tabIdx]
  if not uiFrame then
    return
  end
  local scaleY = UIFrameMgr:GetScreenScaleY()
  local listWidth = ChatCfg.Layout.FriendList.Size.w
  local listHeight = ChatCfg.Layout.FriendList.Size.h
  local itemHeight = ChatCfg.Layout.FriendListItem.Size.h + ChatCfg.Layout.FriendList.Padding
  local panelHeight = itemHeight * row / scaleY
  if listHeight > panelHeight then
    panelHeight = listHeight
  end
  uiFrame:initData(listWidth, listHeight, row, 1, false)
end

function HomeLandChatView:__friendItemTableCellAtIndex(tableView, index, data)
  local luaIdx = index + 1
  local templateName = ChatCfg.UiName.TemplateMiniFriendItem
  local uiFrame = tableView
  local cell, uiIndex = uiFrame:dequeueCell(0)
  if not cell then
    local itemName = uiFrame:GetName() .. "Btn" .. self:__generateBtnFrameIndex()
    local tableViewName = uiFrame:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
    cell.helper = class.FriendItem.new(cell)
    cell:Hide()
  end
  cell.helper:refreshByData(data, luaIdx)
  self.friendItemList[self.curTabIdx][luaIdx] = cell
  return cell
end

function HomeLandChatView:__friendItemTableCellSizeForIndex(tableView, index)
  local uiFrame = self.sfFriendList[self.curTabIdx]
  if not uiFrame then
    return 0, 0, 0, 0
  end
  local luaIndex = index + 1
  local listWidth = ChatCfg.Layout.FriendList.Size.w
  local listHeight = ChatCfg.Layout.FriendList.Size.h
  local itemWidth = ChatCfg.Layout.FriendListItem.Size.w
  local itemHeight = ChatCfg.Layout.FriendListItem.Size.h
  local startPosX = (listWidth - itemWidth) / 2
  local startPosY = ChatCfg.Layout.FriendList.Padding
  return startPosX, startPosY, itemWidth, itemHeight
end

function HomeLandChatView:__msgItemTableCellAtIndex(tableView, index, data)
  local luaIdx = index + 1
  local templateName = ChatCfg.UiName.TemplateChatMsgItem
  local uiFrame = tableView
  local cell, _ = uiFrame:dequeueCell(0)
  if not cell then
    local itemName = uiFrame:GetName() .. "Btn" .. self:__generateBtnFrameIndex()
    local tableViewName = uiFrame:GetName()
    local typeName = "Button"
    if uiFrame:GetName() == self.sfMsgList[ChatCfg.NavId.HomeLand]:GetName() then
      typename = "Frame"
      templateName = ChatCfg.UiName.TemplateHomeLandChatMsgItem
    end
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
    cell:Hide()
  end
  if cell then
    if not cell.helper then
      local cls = class.ChatMsg
      if uiFrame:GetName() == self.sfMsgList[ChatCfg.NavId.HomeLand]:GetName() then
        cls = class.HomeLandChatMsg
      end
      cell.helper = cls.new(cell)
    end
    cell.helper:refreshByData(data, luaIdx)
    self.chatMsgList[self.curTabIdx][luaIdx] = cell
    cell:Show()
  end
  return cell
end

function HomeLandChatView:__msgItemTableCellSizeForIndex(tableView, index, data)
  local uiFrame = self.sfFriendList[self.curTabIdx]
  if not uiFrame then
    return 0, 0, 0, 0
  end
  local luaIdx = index + 1
  local listWidth = ChatCfg.Layout.ChatMsgList.Size.w
  local itemWidth = ChatCfg.Layout.ChatMsgItem.Size.w
  local itemHeight = ChatCfg.Layout.ChatMsgItem.Size.h
  local startPosX = (listWidth - itemWidth) / 2
  local startPosY = ChatCfg.Layout.ChatMsgList.Padding
  local cell = self.friendsChatMsgCellForSize
  if tableView:GetName() == self.sfMsgList[ChatCfg.NavId.HomeLand]:GetName() then
    cell = self.homeLandChatMsgCellForSize
  end
  if cell and cell.helper then
    cell.helper:refreshByData(data, luaIdx)
    itemHeight = cell.helper:uiHeight()
  else
    self:my_print("__msgItemTableCellSizeForIndex error..")
  end
  return startPosX, startPosY, itemWidth, itemHeight
end

function HomeLandChatView:__initNavBarList()
  self.navItemList = {}
  local y = ChatCfg.Layout.NavBar.StartPos.y
  local index = 1
  for i = 1, #ChatCfg.Nav do
    local bAdd = false
    if ChatCfg.Nav[i].id == ChatCfg.NavId.QQ then
      if isShouQPlatform and isShouQPlatform() then
        bAdd = true
      end
    else
      bAdd = true
    end
    if bAdd then
      local navItem = class.NavItem.new(ChatCfg.Nav[i])
      navItem:uiRoot():SetPoint("topleft", navItem:slidingPanelName(), "topleft", 0, y)
      local itemHeight = mnw.interface:ajustScreenScaleY(navItem:uiHeight())
      y = y + itemHeight
      self.navItemList[index] = navItem
      index = index + 1
    end
  end
end

function HomeLandChatView:__initChatMsgListView(row, bScollToBottom, tabIdx)
  if self.curTabIdx == ChatCfg.NavId.HomeLand then
    self:showMiniCaptonQuestion(false)
  end
  self:ShowMessageFunction(nil)
  row = row or 0
  tabIdx = tabIdx or self.curTabIdx
  local uiFrame = self.sfMsgList[tabIdx]
  if not uiFrame then
    return
  end
  local chatMsgList = self.chatMsgList[tabIdx] or {}
  for k, ui in pairs(chatMsgList) do
    if not tolua.isnull(ui) then
      ui:Hide()
    end
    chatMsgList[k] = nil
  end
  local scaleY = UIFrameMgr:GetScreenScaleY()
  local listWidth = ChatCfg.Layout.ChatMsgList.Size.w
  local listHeight = ChatCfg.Layout.ChatMsgList.Size.h
  local itemHeight = ChatCfg.Layout.ChatMsgItem.Size.h + ChatCfg.Layout.FriendList.Padding
  local panelHeight = itemHeight * row / scaleY
  if listHeight > panelHeight then
    panelHeight = listHeight
  end
  uiFrame:initData(listWidth, listHeight, row, 1, false)
  if bScollToBottom then
    uiFrame:scrollToBottom()
  end
end

function HomeLandChatView:__initMiniCaption()
  self.miniCaptonQuestionBtnTexts = {}
  self.miniCaptonQuestionBtns = {}
  for i = 1, 10 do
    self.miniCaptonQuestionBtns[i] = getglobal(ChatCfg.UiName.MiniCaptionQuestion .. "Btn" .. i)
    self.miniCaptonQuestionBtnTexts[i] = getglobal(ChatCfg.UiName.MiniCaptionQuestion .. "Btn" .. i .. "Name")
    self.miniCaptonQuestionBtns[i]:addScriptFunc(ChatCfg.ScriptEventId.OnClick, "GetInst('UIManager'):GetCtrl('HomeLandChat'):MiniCaptionQuestionBtnClicked()")
  end
  local t_TypeSid = {
    3519,
    3520,
    3521,
    30016
  }
  for i = 1, #t_TypeSid do
    local typeBtn = getglobal(ChatCfg.UiName.MiniCaption .. "TypeBtn" .. i)
    typeBtn:SetWidth(160)
    local text = getglobal(ChatCfg.UiName.MiniCaption .. "TypeBtn" .. i .. "Name")
    text:SetText(GetS(t_TypeSid[i]))
    text:SetFontType("BlackFont24")
  end
  for i = 1, 5 do
    for j = 1, 2 do
      local index = 2 * (i - 1) + j
      local btn = getglobal(ChatCfg.UiName.MiniCaption .. "QuestionBtn" .. index)
      local w = btn:GetWidth()
      local h = btn:GetHeight()
      btn:SetPoint("topleft", ChatCfg.UiName.MiniCaption .. "Question", "topleft", (j - 1) * w + 20, (i - 1) * h + 19)
    end
  end
  if check_apiid_ver_conditions(ns_version and ns_version.new_player_wiki) then
    getglobal(ChatCfg.UiName.MiniCaption .. "TypeBtn4"):Show()
  end
end

function HomeLandChatView:__generateBtnFrameIndex()
  if not self.btnFrameIndex then
    self.btnFrameIndex = 0
  end
  self.btnFrameIndex = self.btnFrameIndex + 1
  return self.btnFrameIndex
end

function HomeLandChatView:ScaleAdjust()
  local scale = UIFrameMgr:GetScreenScale()
  local screenHeight = GetScreenHeight() / scale
  if ScreenHeight_View == screenHeight then
    return
  end
  ScreenHeight_View = screenHeight
  ChatCfg.Layout.CenterPanel.BgSize1 = {876, screenHeight}
  ChatCfg.Layout.CenterPanel.BgSize2 = {1166, screenHeight}
  ChatCfg.Layout.ChatMsgList.Size = {
    w = 681,
    h = screenHeight - 80 - 90
  }
  ChatCfg.Layout.FriendList.Size = {
    w = 268,
    h = screenHeight - 14
  }
  for k, panel in pairs(self.panels) do
    local BkgCenter = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.BkgCenter)
    local center = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.Center)
    local bottom = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.Bottom)
    local BgFriendList = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.BgFriendList)
    local Bkg2FriendList = getglobal(panelNames[k] .. ChatCfg.UiName.Relative.Bkg2FriendList)
    BkgCenter:SetHeight(screenHeight - bottom:GetHeight())
    center:SetHeight(screenHeight - bottom:GetHeight())
    BgFriendList:SetHeight(screenHeight)
    Bkg2FriendList:SetHeight(screenHeight - 14)
    self.sfFriendList[k]:SetSize(ChatCfg.Layout.FriendList.Size.w, ChatCfg.Layout.FriendList.Size.h)
    self.sfPanelFriendList[k]:SetSize(ChatCfg.Layout.FriendList.Size.w, ChatCfg.Layout.FriendList.Size.h)
    bottom:SetPoint("bottomleft", panel:GetName(), "bottomleft", k == ChatCfg.NavId.HomeLand and 179 or 469, 0)
    center:SetPoint("topleft", panel:GetName(), "topleft", k == ChatCfg.NavId.HomeLand and 179 or 469, 0)
    if k == ChatCfg.NavId.HomeLand then
      panel:SetSize(unpack(ChatCfg.Layout.CenterPanel.BgSize1))
      self.allUi.ChatMsgList:SetHeight(screenHeight - 80 - 90)
      self.allUi.ChatMsgListPanel:SetHeight(screenHeight - 80 - 90)
    else
      panel:SetSize(unpack(ChatCfg.Layout.CenterPanel.BgSize2))
    end
  end
end
