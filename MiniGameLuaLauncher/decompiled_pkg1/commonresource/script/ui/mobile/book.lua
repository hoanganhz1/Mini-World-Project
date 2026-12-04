BookInfo = {
  Uin = 0,
  Name = "",
  Author = "",
  PageIndex = 0,
  PagesNum = 0,
  Content = {},
  SetPageIndex = function(self, index)
    self.PageIndex = index
  end,
  GetPageIndex = function(self)
    return self.PageIndex
  end,
  SetPagesNum = function(self, num)
    self.PagesNum = num
  end,
  GetPagesNum = function(self)
    return self.PagesNum
  end,
  GetContent = function(self, pageIndex)
    if pageIndex and 0 < pageIndex and pageIndex <= self.PagesNum then
      return self.Content[pageIndex]
    end
  end
}

function BookFrame_OnShow()
  if not getglobal("BookFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  getglobal("BookFrameCover"):Show()
  getglobal("BookFrameContent"):Hide()
end

function BookFrameCloseBtn_OnClick()
  if not getglobal("BookFrame"):IsReshow() then
    ClientCurGame:setOperateUI(false)
  end
  getglobal("BookFrame"):Hide()
  ShowMainFrame()
end

function BookCoverFrame_OnShow()
  local grid = CurMainPlayer:getBackPack():index2Grid(CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex())
  local str = grid:getUserdataStr()
  if string.len(str) > 0 then
    ParseBookInfo(str)
    UpBookCover()
    HideAllFrameMiniUI("PaletteFrameAutoGen", true)
  else
    BookFrameCloseBtn_OnClick()
  end
end

function BookCoverFrame_OnHide()
  BookInfo:SetPageIndex(0)
end

function BookCoverFrame_OnClick()
  BookFrameCloseBtn_OnClick()
end

function BookCoverFrameOpenBtn_OnClick()
  if BookInfo:GetPagesNum() > 1 then
    getglobal("BookFrameCover"):Hide()
    getglobal("BookFrameContent"):Show()
    BookInfo:SetPageIndex(1)
    UpBookCentent()
  end
end

function BookSubContent(str, num)
  local lenInByte = #str
  local count = 0
  local i = 1
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    count = count + byteCount
    if num <= count then
      break
    end
  end
  return string.sub(str, 1, i - 1), string.sub(str, i)
end

function ParseBookInfo(strjson)
  print("ParseBookInfo")
  BookInfo.Uin = 0
  BookInfo.Name = ""
  BookInfo.Author = ""
  BookInfo.PageIndex = 0
  BookInfo.Synopsis = ""
  BookInfo.Content = nil
  BookInfo.Content = {}
  local bookTab = JSON:decode(strjson)
  if bookTab and type(bookTab) == "table" then
    if bookTab.uin then
      BookInfo.Uin = tonumber(bookTab.uin)
    end
    local lang = get_game_lang()
    if bookTab.multiLangName and bookTab.multiLangName ~= "" then
      bookTab.multiLangName = JSON:decode(bookTab.multiLangName)
      if bookTab.multiLangName.originalID and lang ~= bookTab.multiLangName.originalID and bookTab.multiLangName.textList[tostring(lang)] then
        bookTab.title = bookTab.multiLangName.textList[tostring(lang)]
      end
    end
    if bookTab.title then
      local transTitle = TranslateMgr:getBookTitleTranslate(bookTab.title)
      if transTitle then
        bookTab.title = transTitle
      end
      BookInfo.Name = tostring(bookTab.title)
    end
    if bookTab.multiLangDetails and bookTab.multiLangDetails ~= "" then
      bookTab.multiLangDetails = JSON:decode(bookTab.multiLangDetails)
      if bookTab.multiLangDetails.originalID and lang ~= bookTab.multiLangDetails.originalID and bookTab.multiLangDetails.textList[tostring(lang)] then
        bookTab.context = bookTab.multiLangDetails.textList[tostring(lang)]
      end
    end
    if bookTab.context then
      local transContent = TranslateMgr:getBookContentTranslate(bookTab.context)
      if transContent then
        bookTab.context = transContent
      end
      BookInfo.Synopsis = tostring(bookTab.context)
    end
    if bookTab.multiLangEditor and bookTab.multiLangEditor ~= "" then
      bookTab.multiLangEditor = JSON:decode(bookTab.multiLangEditor)
      if bookTab.multiLangEditor.originalID and lang ~= bookTab.multiLangEditor.originalID and bookTab.multiLangEditor.textList[tostring(lang)] then
        bookTab.authorname = bookTab.multiLangEditor.textList[tostring(lang)]
      end
    end
    if bookTab.authorname then
      BookInfo.Author = tostring(bookTab.authorname)
    end
    
    local function DealShowText(mult, text, lan)
      local result = ""
      if mult and mult.originalID and mult.originalID ~= lan and mult.textList[tostring(lan)] then
        result = mult.textList[tostring(lan)]
      else
        result = text
      end
      return result
    end
    
    if bookTab.letters and type(bookTab.letters) == "table" then
      local pageNum = 0
      local i = 1
      local lang = get_game_lang()
      for i = 1, #bookTab.letters do
        local ltsTab = bookTab.letters[i]
        local ltsTba = strjson
        if ltsTab and type(ltsTab) == "table" then
          local letters = {}
          if ltsTab.uin then
            letters.Uin = ltsTab.uin
          end
          if ltsTab.authorname then
            letters.Author = ltsTab.authorname
          end
          local changetime = 0
          if ltsTab.changetime then
            changetime = ltsTab.changetime
          end
          local enableshow = CheckEnableShow(changetime)
          if ltsTab.title then
            if enableshow then
              letters.Title = DealShowText(ltsTab.titleMul, ltsTab.title, lang)
            elseif ltsTab.oldtitle then
              if ltsTab.oldtitle ~= "" then
                letters.Title = DealShowText(ltsTab.titleMul, ltsTab.oldtitle, lang)
              else
                letters.Title = ""
              end
            else
              letters.Title = ""
            end
          end
          if letters.Title then
            local transTitle = TranslateMgr:getBookTitleTranslate(letters.Title, i - 1)
            if transTitle then
              letters.Title = transTitle
            end
          end
          letters.Child = false
          pageNum = pageNum + 1
          local tempStr = ""
          if enableshow then
            tempStr = ltsTab.context
            tempStr = DealShowText(ltsTab.contextMul, tempStr, lang)
          elseif ltsTab.oldcontext then
            if ltsTab.oldcontext ~= "" then
              tempStr = DealShowText(ltsTab.contextMul, ltsTab.oldcontext, lang)
            else
              tempStr = GetS(321000)
            end
          else
            tempStr = GetS(321000)
          end
          if tempStr then
            local transContent = TranslateMgr:getBookContentTranslate(tempStr, i - 1)
            if transContent then
              tempStr = transContent
            end
          end
          local lineNum = 15
          local contentStr = ""
          local contentObj = getglobal("BookFrameContentPageType1Content")
          while true do
            local len = contentObj:GetTextExtentFitInWidth(tempStr, 480 * lineNum, true, lineNum)
            contentStr, tempStr = BookSubContent(tempStr, len)
            letters.Content = contentStr
            BookInfo.Content[pageNum] = deep_copy_table(letters)
            if 0 < string.len(tempStr) then
              pageNum = pageNum + 1
              letters.Child = true
            else
              break
            end
          end
        end
      end
      BookInfo:SetPagesNum(pageNum)
    end
  end
end

function UpBookCover()
  local titleObj = getglobal("BookFrameCoverTitle")
  local authorObj = getglobal("BookFrameCoverAuthor")
  if BookInfo.Name then
    titleObj:Show()
    DefMgr:filterStringDirect(BookInfo.Name)
    titleObj:SetText(BookInfo.Name)
  end
  if BookInfo.Author then
    authorObj:Show()
    DefMgr:filterStringDirect(BookInfo.Author)
    authorObj:SetText(BookInfo.Author)
  end
end

function BookContentFrameCloseBtn_OnClick()
  BookFrameCloseBtn_OnClick()
end

function BookContentFrameLeftBtn_OnClick()
  local pageIndex = BookInfo:GetPageIndex()
  if 1 < pageIndex then
    pageIndex = pageIndex - 1
    BookInfo:SetPageIndex(pageIndex)
    UpBookCentent()
  end
end

function BookContentFrameRightBtn_OnClick()
  local pageIndex = BookInfo:GetPageIndex()
  if pageIndex < BookInfo:GetPagesNum() then
    pageIndex = pageIndex + 1
    BookInfo:SetPageIndex(pageIndex)
    UpBookCentent()
  else
    ShowGameTips(GetS(21697))
  end
end

function UpBookCentent()
  getglobal("BookFrameContentPage"):SetText(GetS(21683, BookInfo:GetPageIndex(), BookInfo:GetPagesNum()))
  local pageIndex = BookInfo:GetPageIndex()
  local content = BookInfo:GetContent(pageIndex)
  if content then
    local pageType1 = getglobal("BookFrameContentPageType1")
    local pageType2 = getglobal("BookFrameContentPageType2")
    local pageType3 = getglobal("BookFrameContentPageType3")
    if content.Child then
      pageType1:Hide()
      pageType2:Show()
      pageType3:Hide()
      if content.Content then
        getglobal("BookFrameContentPageType2Content"):SetText(content.Content)
      end
    else
      DefMgr:filterStringDirect(content.Content)
      if content.Title and string.len(content.Title) > 0 then
        pageType1:Show()
        pageType2:Hide()
        pageType3:Hide()
        local titleObj1 = getglobal("BookFrameContentPageType1Title1")
        local titleObj2 = getglobal("BookFrameContentPageType1Title2")
        DefMgr:filterStringDirect(content.Title)
        if titleObj1:GetTextExtentWidth(content.Title) > titleObj1:GetWidth() then
          titleObj1:Hide()
          titleObj2:Show()
          titleObj2:SetText(content.Title)
        else
          titleObj2:Hide()
          titleObj1:Show()
          titleObj1:SetText(content.Title)
        end
        getglobal("BookFrameContentPageType1Author"):SetText(content.Author)
        getglobal("BookFrameContentPageType1Content"):SetText(content.Content)
      else
        pageType1:Hide()
        pageType2:Hide()
        pageType3:Show()
        getglobal("BookFrameContentPageType3Author"):SetText(content.Author)
        getglobal("BookFrameContentPageType3Content"):SetText(content.Content)
      end
    end
  end
end
