local LettersTitle = ""
local LettersAuthor = ""
local LettersContext = ""
local LettersUin = 0
local LetterCanSave = 1
local OldLettersTitle = ""
local OldLettersContext = ""
local LettersChangetime = 0
local translated = false
local LettersTitleTranslate = ""
local LettersContextTranslate = ""
local shouldAnonymity = 0
local fromDriftBottle = 0
local letterID = -1
local isLetterUsed = false
local Letters_dataStruct = {}

function GetLettersDataStruct()
  print("GetLettersDataStruct:")
  print(Letters_dataStruct)
  return Letters_dataStruct or {}
end

function LettersParse(str)
  local LettersUin = 0
  local LettersAuthor = ""
  local LettersTitle = ""
  local LettersContext = ""
  local LettersWorldStringKey = ""
  local OldLettersTitle = ""
  local OldLettersContext = ""
  local LettersNType
  Letters_dataStruct = {}
  local LLettersChangetime = 0
  local LetterShouldAnonymity = 0
  local LetterFromDriftBottle = 0
  local LetterID = ""
  local t = JSON:decode(str)
  if t and type(t) == "table" then
    print("kekeke LettersParse:", str, t)
    if t.uin and tonumber(t.uin) then
      LettersUin = tonumber(t.uin)
    end
    if t.authorname then
      LettersAuthor = t.authorname
    end
    if t.title then
      LettersTitle = t.title
    end
    if t.oldtitle then
      OldLettersTitle = t.oldtitle
    end
    if t.context then
      LettersContext = t.context
    end
    if t.oldcontext then
      OldLettersContext = t.oldcontext
    end
    if t.changetime then
      LLettersChangetime = t.changetime
    end
    if t.key then
      LettersWorldStringKey = t.key
    end
    if t.ntype and t.ntype == 1 then
      LettersNType = t.ntype
      print("LettersParse\239\188\154\230\152\175\229\164\154\232\175\173\232\168\128\231\137\136\230\156\172:")
      local lang_now = get_game_lang()
      LettersTitle = SignManagerGetInstance():parseTextFromLanguageJson(t.title, lang_now)
      LettersContext = SignManagerGetInstance():parseTextFromLanguageJson(t.context, lang_now)
      OldLettersTitle = SignManagerGetInstance():parseTextFromLanguageJson(t.oldtitle, lang_now)
      OldLettersContext = SignManagerGetInstance():parseTextFromLanguageJson(t.oldcontext, lang_now)
      Letters_dataStruct = t
      print("LettersParse:LettersTitle:", LettersTitle)
      print("LettersParse:LettersContext:", LettersContext)
    end
    LetterCanSave = t.canSave or 1
    LetterShouldAnonymity = t.shouldAnonymity or 0
    LetterFromDriftBottle = t.fromDriftBottle or 0
    LetterID = t.serviceID or -1
  else
    local strlen = string.len(str)
    while str ~= nil and 0 < strlen do
      local pos_beg = 1
      local pos_end = string.find(str, "|")
      if pos_end == nil then
        LettersUin = tonumber(string.sub(str, pos_beg, strlen), 10)
        break
      end
      LettersUin = tonumber(string.sub(str, pos_beg, pos_end - 1), 10)
      pos_beg = pos_end + 1
      if strlen < pos_beg then
        break
      end
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        LettersAuthor = string.sub(str, pos_beg, strlen)
        break
      end
      LettersAuthor = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      if strlen < pos_beg then
        break
      end
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        LettersTitle = string.sub(str, pos_beg, strlen)
        break
      end
      LettersTitle = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      if strlen < pos_beg then
        break
      end
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        LettersContext = string.sub(str, pos_beg, strlen)
        break
      end
      LettersContext = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      if strlen < pos_beg then
        break
      end
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        LetterCanSave = tonumber(string.sub(str, pos_beg, strlen))
        break
      end
      LetterCanSave = tonumber(string.sub(str, pos_beg, pos_end - 1))
      pos_beg = pos_end + 1
      if strlen < pos_beg then
        break
      end
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        LetterShouldAnonymity = tonumber(string.sub(str, pos_beg, strlen))
        break
      end
      LetterShouldAnonymity = tonumber(string.sub(str, pos_beg, pos_end - 1))
      pos_beg = pos_end + 1
      if strlen < pos_beg then
        break
      end
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        LetterFromDriftBottle = tonumber(string.sub(str, pos_beg, strlen))
        break
      end
      LetterFromDriftBottle = tonumber(string.sub(str, pos_beg, pos_end - 1))
      pos_beg = pos_end + 1
      if strlen < pos_beg then
        break
      end
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        LetterID = string.sub(str, pos_beg, strlen)
        break
      end
      LetterID = string.sub(str, pos_beg, pos_end - 1)
      break
    end
  end
  return LettersUin, LettersAuthor, LettersTitle, LettersContext, LettersNType, LetterCanSave, LLettersChangetime, OldLettersTitle, OldLettersContext, LettersWorldStringKey, LetterShouldAnonymity, LetterFromDriftBottle, LetterID
end

function LettersFrame_OnLoad()
  for i = 1, 50 do
    local line = getglobal("SepratingLine" .. i)
    line:SetPoint("topleft", "LettersContext", "topleft", 0, i * 32 - 7)
  end
  for i = 51, 100 do
    local line = getglobal("SepratingLine" .. i)
    line:SetPoint("topleft", "LettersContext2", "topleft", 0, (i - 50) * 32 - 7)
  end
end

function LettersFrame_OnEvent()
end

function LettersFrame_OnShow()
  local env_ = get_game_env()
  if env_ < 10 then
    local gameType = AccountManager:getMultiPlayer()
    local bForbid = gameType ~= 0
    if bForbid and SpecialUnfreezeInputItem() then
      bForbid = false
    end
    if not bForbid then
      local worldDesc = AccountManager:getCurWorldDesc()
      if worldDesc then
        bForbid = AccountManager:getUin() ~= worldDesc.realowneruin
      end
    end
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):SetMaskButton(not bForbid)
  end
  print("LettersFrame_OnShow:")
  local grid = CurMainPlayer:getBackPack():index2Grid(CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex())
  local str = grid:getUserdataStr()
  LettersFrameClearBtn_OnClick()
  GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetHideAuthorButton():setVisible(true)
  if 0 < string.len(str) then
    print("\228\191\161\231\186\184\229\183\178\231\187\143\231\148\168\232\191\135:")
    isLetterUsed = true
    LettersUin, LettersAuthor, LettersTitle, LettersContext, _, LetterCanSave, LetterChangeTime, OldLettersTitle, OldLettersContext, _, shouldAnonymity, fromDriftBottle, letterID = LettersParse(str)
    local transTitle, transContent = TranslateMgr:getLetterTranslate(LettersTitle, LettersContext)
    if transTitle then
      LettersTitle = transTitle
    end
    if transContent then
      LettersContext = transContent
    end
    if LettersUin ~= 1000 then
      DefMgr:filterStringDirect(LettersTitle)
      DefMgr:filterStringDirect(LettersContext)
      DefMgr:filterStringDirect(LettersAuthor)
    end
    LetterAnonymityShow(shouldAnonymity)
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetAuthorName():setText(GetS(6077) .. " : " .. LettersAuthor)
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetAuthorName():setColor({
      r = 77,
      g = 112,
      b = 117
    })
    if not CheckEnableShow(LetterChangeTime) then
      if OldLettersTitle ~= "" then
        LettersTitle = OldLettersTitle
      else
        LettersTitle = ""
      end
      if OldLettersContext ~= "" then
        LettersContext = OldLettersContext
      else
        LettersContext = GetS(321000)
      end
    end
    if LettersUin == CurMainPlayer:getUin() and fromDriftBottle == 0 then
      print("letters:self:")
      local title = LettersTitle
      local context = LettersContext
      if DefMgr:checkFilterString(title) and GetSensitiveWordsReplaceContent then
        title = GetSensitiveWordsReplaceContent(g_enum_comm.SensitiveWords_Replace.driftbottle)
      end
      if DefMgr:checkFilterString(context) and GetSensitiveWordsReplaceContent then
        context = GetSensitiveWordsReplaceContent(g_enum_comm.SensitiveWords_Replace.driftbottle)
      end
      GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetTitle():setText(title)
      GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():setText(context)
      local worldid = AccountManager:getCurWorldId()
      if ShowTranslateBtn("letters_title", worldid) then
        ShowTranslateTextState("letters_title", worldid)
      end
      if ShowTranslateBtn("letters_context", worldid) then
        ShowTranslateTextState("letters_context", worldid)
      end
      if LetterCanSave == 0 then
        GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetSaveButton():setVisible(false)
      end
    else
      if if_open_google_translate_map_letter() then
        getglobal("LettersFrameTranslateBtn"):Show()
      else
        getglobal("LettersFrameTranslateBtn"):Hide()
      end
      getglobal("LettersFrameTranslateBtn"):Hide()
      local title = LettersTitle
      local context = LettersContext
      if DefMgr:checkFilterString(title) and GetSensitiveWordsReplaceContent then
        title = GetSensitiveWordsReplaceContent(g_enum_comm.SensitiveWords_Replace.driftbottle)
      end
      if DefMgr:checkFilterString(context) and GetSensitiveWordsReplaceContent then
        context = GetSensitiveWordsReplaceContent(g_enum_comm.SensitiveWords_Replace.driftbottle)
      end
      GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetTitle():setText(title)
      GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():setText(context)
      GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):SetMaskButton(false)
      GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetSaveButton():setVisible(false)
      GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetHideAuthorButton():setVisible(false)
      getglobal("LettersFrameClearBtn"):Hide()
      getglobal("LettersFrameSaveBtn"):Hide()
      getglobal("LettersTitle"):Hide()
      getglobal("LettersSlidingFrame"):Hide()
      getglobal("LettersTitle2"):Show()
      getglobal("LettersSlidingFrame2"):Show()
      getglobal("LettersFrameAnonymityCheck"):Hide()
    end
  else
    print("\231\169\186\231\153\189\228\191\161\231\186\184")
    isLetterUsed = false
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():setText(GetS(10646))
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetTitle():setText(GetS(6075))
    Letters_dataStruct = {}
    local worldid = AccountManager:getCurWorldId()
    if ShowTranslateBtn("letters_title", worldid) then
      ShowTranslateTextState("letters_title", worldid)
    end
    if ShowTranslateBtn("letters_context", worldid) then
      ShowTranslateTextState("letters_context", worldid)
    end
  end
  if string.len(LettersContext) == 0 then
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():setText(GetS(10646))
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():setColor({
      r = 77,
      g = 112,
      b = 117
    })
  else
    getglobal("LettersContextTip"):Hide()
  end
  if getglobal("LettersTitle"):IsShown() then
    SetCurEditBox("LettersTitle")
  end
  if not getglobal("LettersFrame"):IsReshow() then
  end
end

function LettersFrame_OnHide()
  if not getglobal("LettersFrame"):IsRehide() then
  end
  Letters_dataStruct = {}
  ShowMainFrame()
end

function LettersTranslateBtn_OnClick()
  local title2Frame = getglobal("LettersTitle2Text")
  local context2Frame = getglobal("LettersContext2")
  if translated then
    title2Frame:SetText(LettersTitle)
    context2Frame:SetText(LettersContext)
    translated = false
  else
    if LettersTitleTranslate == "" and LettersContextTranslate == "" then
      local title2 = title2Frame:GetText()
      local context2 = context2Frame:GetText()
      if title2 ~= "" then
        LettersTitleTranslate = Google_Language_Translate(title2, get_game_lang_str())
        if LettersTitleTranslate == "" then
          title2Frame:SetText(title2)
          context2Frame:SetText(context2)
          ShowGameTips(GetS(2037), 3)
          return
        end
      end
      if context2 ~= "" then
        LettersContextTranslate = Google_Language_Translate(context2, get_game_lang_str())
        if LettersContextTranslate == "" then
          title2Frame:SetText(title2)
          context2Frame:SetText(context2)
          ShowGameTips(GetS(2037), 3)
          return
        end
      end
    end
    title2Frame:SetText(LettersTitleTranslate)
    context2Frame:SetText(LettersContextTranslate)
    translated = true
  end
end

function LettersFrame_OnUpdate()
end

function LettersFrameSaveBtn_OnClick(flag, dontClose)
  if flag then
    if LettersContext_OnFocusLost() then
      if not isAbleUsingUnmoderated() then
        return true
      end
      local env_ = get_game_env()
      if env_ < 10 then
        local gameType = AccountManager:getMultiPlayer()
        local bForbid = gameType ~= 0
        if bForbid and SpecialUnfreezeInputItem() then
          bForbid = false
        end
        if not bForbid then
          local worldDesc = AccountManager:getCurWorldDesc()
          if worldDesc then
            bForbid = AccountManager:getUin() ~= worldDesc.realowneruin
          end
        end
        if bForbid then
          if WorldMgr and 0 < WorldMgr:getRealOwnerUin() and WorldMgr:getRealOwnerUin() ~= AccountManager:getUin() then
            ShowGameTips(GetS(32106))
          elseif gameType ~= 0 then
            ShowGameTips(GetS(28836))
          else
            ShowGameTips(GetS(32106))
          end
          return true
        end
      end
      local _title = SignManagerGetInstance():GetDataStructForSave("letters_title")
      local _context = SignManagerGetInstance():GetDataStructForSave("letters_context")
      local t = {
        title = _title,
        context = _context,
        ntype = 1,
        shouldAnonymity = shouldAnonymity,
        fromDriftBottle = fromDriftBottle,
        serviceID = letterID
      }
      local str = JSON:encode(t)
      local _title_jsonstr = JSON:encode(_title)
      local _context_jsonstr = JSON:encode(_context)
      Letters_dataStruct = {
        title = _title_jsonstr,
        context = JSON:encode(_context_jsonstr)
      }
      ShowGameTips(GetS(10647), 3)
      print("LettersFrameSave:")
      print(str)
      if not str then
        CurMainPlayer:writeLetters(CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex(), "")
      else
        CurMainPlayer:writeLetters(CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex(), str)
      end
      CurMainPlayer:setCurShortcut(MainPlayerAttrib:getCurShotcut())
    else
      dontClose = true
    end
    local grid = CurMainPlayer:getBackPack():index2Grid(CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex())
    local str = grid:getUserdataStr()
  end
  if not dontClose then
    GetInst("MiniUIManager"):HideUI("lettersFramePage")
  end
  LettersTitleTranslate = ""
  LettersContextTranslate = ""
  translated = false
end

function LettersFrameClearBtn_OnClick()
  LettersTitle = ""
  LettersAuthor = ""
  LettersContext = ""
  LettersTitleTranslate = ""
  LettersContextTranslate = ""
  translated = false
  LettersUin = 0
  getglobal("LettersFrameClearBtn"):Hide()
  GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetSaveButton():setVisible(true)
  getglobal("LettersTitle"):Show()
  getglobal("LettersSlidingFrame"):Show()
  getglobal("LettersTitle2"):Hide()
  getglobal("LettersSlidingFrame2"):Hide()
  GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetTitle():setText("")
  getglobal("LettersTitle2Text"):SetText("")
  GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetAuthorName():setText("")
  GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetAuthorName():setColor({
    r = 132,
    g = 96,
    b = 72
  })
  GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():setText("")
  getglobal("LettersContext2"):SetText("")
  getglobal("LettersSlidingFrame"):setCurOffsetY(0)
  getglobal("LettersSlidingFrame2"):setCurOffsetY(0)
  getglobal("LettersFrameTranslateBtn"):Hide()
end

function LettersTitle_OnFocusLost()
  LettersTitle = FilterMgr.ReplaceDirtyString(ReplaceFilterString(GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetTitle():getText()))
  if Utf8StringLen(LettersTitle) > 40 then
    LettersTitle = Utf8StringSub(LettersTitle, 40)
    ShowGameTips(GetS(6078), 3)
  end
  GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetTitle():setText(LettersTitle)
  return true
end

function LettersTitle_OnFocusGained()
  local env_ = get_game_env()
  if env_ < 10 then
    local gameType = AccountManager:getMultiPlayer()
    local bForbid = gameType ~= 0
    if bForbid and SpecialUnfreezeInputItem() then
      bForbid = false
    end
    if not bForbid then
      local worldDesc = AccountManager:getCurWorldDesc()
      if worldDesc then
        bForbid = AccountManager:getUin() ~= worldDesc.realowneruin
      end
    end
    if isAbleUsingUnmoderated() and bForbid then
      if WorldMgr and 0 < WorldMgr:getRealOwnerUin() and WorldMgr:getRealOwnerUin() ~= AccountManager:getUin() then
        ShowGameTips(GetS(32106))
      elseif gameType ~= 0 then
        ShowGameTips(GetS(28836))
      else
        ShowGameTips(GetS(32106))
      end
    end
  end
end

function LettersTitle_OnTabPressed()
  if getglobal("LettersSlidingFrame"):IsShown() then
    SetCurEditBox("LettersContext")
  end
end

function LettersContext_OnFocusLost()
  LettersContext = FilterMgr.ReplaceDirtyString(ReplaceFilterString(GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():getText()))
  if Utf8StringLen(LettersContext) > 800 then
    ShowGameTips(GetS(6079), 3)
    return false
  end
  if string.len(LettersContext) == 0 then
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():setText(GetS(10646))
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():setColor({
      r = 77,
      g = 112,
      b = 117
    })
  else
    getglobal("LettersContextTip"):Hide()
  end
  return true
end

function LettersContext_OnFocusGained()
  local env_ = get_game_env()
  if env_ < 10 then
    local gameType = AccountManager:getMultiPlayer()
    local bForbid = gameType ~= 0
    if bForbid and SpecialUnfreezeInputItem() then
      bForbid = false
    end
    if not bForbid then
      local worldDesc = AccountManager:getCurWorldDesc()
      if worldDesc then
        bForbid = AccountManager:getUin() ~= worldDesc.realowneruin
      end
    end
    if isAbleUsingUnmoderated() and bForbid then
      if WorldMgr and 0 < WorldMgr:getRealOwnerUin() and WorldMgr:getRealOwnerUin() ~= AccountManager:getUin() then
        ShowGameTips(GetS(32106))
      elseif gameType ~= 0 then
        ShowGameTips(GetS(28836))
      else
        ShowGameTips(GetS(32106))
      end
    end
  end
  getglobal("LettersContextTip"):Hide()
end

function LettersContext_OnTabPressed()
end

function ShowLettersFrame()
  if not getglobal("LettersFrame"):IsShown() then
    GetInst("MiniUIManager"):ShowUI("lettersFramePage")
  end
end

function LetterAnonymityCheck()
  shouldAnonymity = shouldAnonymity == 0 and 1 or 0
  LetterAnonymityShow(shouldAnonymity)
end

function LetterAnonymityShow(shouldAnonymity)
  if shouldAnonymity == 0 then
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetHideAuthorButton():getController("button"):setSelectedIndex(0)
    if LettersAuthor ~= "" then
      GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetAuthorName():setVisible(true)
    end
  else
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetHideAuthorButton():getController("button"):setSelectedIndex(1)
    GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetAuthorName():setVisible(false)
  end
end

function LettersCheck_ShowTips()
  local env_ = get_game_env()
  if env_ < 10 then
    local gameType = AccountManager:getMultiPlayer()
    local bForbid = gameType ~= 0
    if bForbid and SpecialUnfreezeInputItem() then
      bForbid = false
    end
    if not bForbid then
      local worldDesc = AccountManager:getCurWorldDesc()
      if worldDesc then
        bForbid = AccountManager:getUin() ~= worldDesc.realowneruin
      end
    end
    if isAbleUsingUnmoderated() and bForbid then
      if WorldMgr and 0 < WorldMgr:getRealOwnerUin() and WorldMgr:getRealOwnerUin() ~= AccountManager:getUin() then
        ShowGameTips(isLetterUsed and GetS(32106) or GetS(28836))
      elseif gameType ~= 0 then
        ShowGameTips(isLetterUsed and GetS(28836) or GetS(32105))
      else
        ShowGameTips(GetS(32106))
      end
    end
  end
end
