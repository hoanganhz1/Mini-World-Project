local langName = {}
local CurrentLang = 0
local t_lang = {}
local pre_langbtn = 1
local MAX_WORD_COUNT = 0
local t_datastruct
local originaltext = ""
local save_dirty = false

function MultiLangEditFrame_OnLoad(...)
  local plane = "MultiLangEditFrameTabsBoxPlane"
  local btn = "MultiLangEditFrameTabsBoxLang"
  local num = 15
  local langName = GetLangname()
  for i = 1, num do
    getglobal(btn .. i):SetPoint("top", plane, "top", -8, 10 + 75 * (i - 1))
  end
  for i = 1, 17 do
    MultiLangDesTextEdit_add_langName(GetS(2040 + i))
  end
end

function MultiLangEditFrame_OnShow(...)
end

function MultiLangEditFrame_OnHide(...)
  getglobal("MultiLangEditFrameMainSrcBoxEdit"):Clear()
  getglobal("MultiLangEditFrameMainDesBoxEdit"):Clear()
end

function MultiLangEditFrame_OnUpdate(...)
end

function TranslateAllConfirmFrame_OnShow(...)
  getglobal("TranslateAllConfirmFrameDesc"):SetText(GetS(21646), 55, 54, 49)
  getglobal("TranslateAllConfirmFrameLeftBtnName"):SetText(GetS(21689))
  getglobal("TranslateAllConfirmFrameRightBtnName"):SetText(GetS(21688))
end

function MultiLangEditFrameCloseBtn_OnClick(...)
  local dirty = false
  if originaltext ~= getglobal("MultiLangEditFrameMainSrcBoxEdit"):GetText() then
    dirty = true
  else
    for i = 1, #t_lang do
      local idx = t_lang[i].id
      if t_datastruct.textList[tostring(idx)] == nil then
        if t_lang[i].text ~= "" then
          dirty = true
          break
        end
      elseif t_datastruct.textList[tostring(idx)] ~= t_lang[i].text then
        dirty = true
        break
      end
    end
  end
  if dirty == true then
    MessageBox(5, GetS(21693), function(btn)
      if btn == "left" then
        getglobal("MultiLangEditFrame"):Hide()
        getglobal("MultiLangEditFrameMainDesBoxEdit"):Clear()
      else
      end
    end)
  else
    getglobal("MultiLangEditFrame"):Hide()
    getglobal("MultiLangEditFrameMainDesBoxEdit"):Clear()
  end
end

function MultiLangEditFrameTranslateAllBtn_OnClick(...)
  local curText = getglobal("MultiLangEditFrameMainSrcBoxEdit"):GetText()
  local lang = get_game_lang()
  local t_lang = MultiLangDesTextEdit_get_t_Lang()
  if curText == t_lang[lang] then
    for i = 1, #t_lang do
      if t_lang[i].text ~= "" then
        getglobal("TranslateAllConfirmFrame"):Show()
        return
      end
    end
  end
  TranslateAllConfirmFrameRightBtn_OnClick()
end

function MultiLangEditFrameTranslateBtn_OnClick(...)
  local srctext = getglobal("MultiLangEditFrameMainSrcBoxEdit"):GetText()
  local targettext = getglobal("MultiLangEditFrameMainDesBoxEdit")
  if t_lang[pre_langbtn].text ~= "" then
    MessageBox(31, GetS(21646), function(btn)
      if btn == "left" then
      else
        ShowTranslatingTips(true)
        local translatedText = Google_Language_Translate(srctext, get_game_lang_str(t_lang[pre_langbtn].id), get_game_lang_str())
        ShowTranslatingTips(false)
        if translatedText ~= "" then
          ShowGameTips(GetS(21691))
          targettext:SetText(translatedText)
          t_lang[pre_langbtn].text = translatedText
        else
          ShowGameTips(GetS(21692))
        end
      end
    end)
  else
    ShowTranslatingTips(true)
    local translatedText = Google_Language_Translate(srctext, get_game_lang_str(t_lang[pre_langbtn].id), get_game_lang_str())
    ShowTranslatingTips(false)
    if translatedText ~= "" then
      ShowGameTips(GetS(21691))
      targettext:SetText(translatedText)
      t_lang[pre_langbtn].text = translatedText
    else
      ShowGameTips(GetS(21692))
    end
  end
end

function SaveTranslatedResult(srctext)
  for i = 1, #t_lang do
    t_datastruct.textList[tostring(t_lang[i].id)] = ReplaceFilterString(t_lang[i].text)
  end
  t_datastruct.textList[tostring(get_game_lang())] = ReplaceFilterString(srctext)
  SignManagerGetInstance():SetTextJsonTranslated(t_datastruct)
  getglobal("MultiLangEditFrame"):Hide()
  getglobal("MultiLangEditFrameMainDesBoxEdit"):Clear()
  save_dirty = false
  local strType = SignManagerGetInstance().data.strType
  local worldid = 0
  local wdesc
  if ClientCurGame and ClientCurGame:isInGame() then
    wdesc = AccountManager:getCurWorldDesc()
  else
    local archiveData = GetOneArchiveData(SelectArchiveIndex)
    if strType == "mapshare_name" or strType == "mapshare_desc" then
      archiveData = GetOneArchiveData(Translate_ArchiveIndex)
    end
    if archiveData == nil then
      return
    end
    wdesc = archiveData.info
  end
  if wdesc then
    worldid = wdesc.worldid
  end
  ShowTranslateTextState(strType, worldid)
end

function MultiLangEditFrameSaveBtn_OnClick(...)
  local text = getglobal("MultiLangEditFrameMainSrcBoxEdit"):GetText()
  if save_dirty == true then
    MessageBox(31, GetS(21657), function(btn)
      if btn == "left" then
        SaveTranslatedResult(text)
      else
        local state = true
        if srctext ~= "" then
          ShowTranslatingTips(true)
          for i = 1, #t_lang do
            local translatedText = Google_Language_Translate(text, get_game_lang_str(t_lang[i].id), get_game_lang_str())
            if translatedText ~= "" then
              t_lang[i].text = translatedText
            else
              state = false
            end
          end
          ShowTranslatingTips(false)
        else
          for i = 1, #t_lang do
            t_lang[i].text = ""
          end
        end
        if state == true then
          ShowGameTips(GetS(21691))
        else
          ShowGameTips(GetS(21692))
        end
        SaveTranslatedResult(text)
      end
    end)
  else
    SaveTranslatedResult(text)
  end
end

function TranslateAllConfirmFrameCloseBtn_OnClick(...)
  getglobal("TranslateAllConfirmFrame"):Hide()
end

function TranslateAllConfirmFrameLeftBtn_OnClick(...)
  getglobal("TranslateAllConfirmFrame"):Hide()
  local srctext = getglobal("MultiLangEditFrameMainSrcBoxEdit"):GetText()
  local state = true
  if srctext ~= "" then
    ShowTranslatingTips(true)
    for i = 1, #t_lang do
      if t_lang[i].text == "" then
        local translatedText = Google_Language_Translate(srctext, get_game_lang_str(t_lang[i].id), get_game_lang_str())
        if translatedText ~= "" then
          t_lang[i].text = translatedText
        else
          state = false
        end
      end
    end
    ShowTranslatingTips(false)
  end
  if state == true then
    ShowGameTips(GetS(21691))
  else
    ShowGameTips(GetS(21692))
  end
  getglobal("MultiLangEditFrameMainDesBoxEdit"):SetText(t_lang[pre_langbtn].text)
  for i = 1, #t_lang do
    if t_lang[i].text == "" or #t_lang[i].text > MAX_WORD_COUNT then
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "Icon"):Show()
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "IconBkg"):Show()
    else
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "Icon"):Hide()
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "IconBkg"):Hide()
    end
  end
  save_dirty = false
  getglobal("TranslateAllConfirmFrame"):Hide()
end

function ShowTranslatingTips(state)
  getglobal("MultiLangEditFrameTabsBox"):setDealMsg(not state)
  getglobal("MultiLangEditFrameMainSrcBox"):setDealMsg(not state)
  getglobal("MultiLangEditFrameMainDesBox"):setDealMsg(not state)
  if state == true then
    getglobal("TranslatingTipsFrame"):Show()
  else
    getglobal("TranslatingTipsFrame"):Hide()
  end
end

function TranslateAllConfirmFrameRightBtn_OnClick(...)
  getglobal("TranslateAllConfirmFrame"):Hide()
  local srctext = getglobal("MultiLangEditFrameMainSrcBoxEdit"):GetText()
  local state = true
  if srctext ~= "" then
    ShowTranslatingTips(true)
    for i = 1, #t_lang do
      local translatedText = Google_Language_Translate(srctext, get_game_lang_str(t_lang[i].id), get_game_lang_str())
      if translatedText ~= "" then
        t_lang[i].text = translatedText
      else
        state = false
      end
    end
    ShowTranslatingTips(false)
  else
    for i = 1, #t_lang do
      t_lang[i].text = ""
    end
  end
  getglobal("MultiLangEditFrameMainDesBoxEdit"):SetText(t_lang[pre_langbtn].text)
  if state == true then
    ShowGameTips(GetS(21691))
  else
    ShowGameTips(GetS(21692))
  end
  for i = 1, #t_lang do
    if t_lang[i].text == nil or t_lang[i].text == "" or #t_lang[i].text > MAX_WORD_COUNT then
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "Icon"):Show()
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "IconBkg"):Show()
    else
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "Icon"):Hide()
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "IconBkg"):Hide()
    end
  end
  save_dirty = false
  getglobal("TranslateAllConfirmFrame"):Hide()
end

function LangEditBtnTemplate_OnClick(...)
  local name = this:GetName()
  local idx = this:GetClientID()
  local btn = "MultiLangEditFrameTabsBoxLang"
  getglobal(name .. "Normal"):Hide()
  getglobal(name .. "Checked"):Show()
  if pre_langbtn ~= nil and btn .. pre_langbtn ~= name then
    getglobal(btn .. pre_langbtn .. "Normal"):Show()
    getglobal(btn .. pre_langbtn .. "Checked"):Hide()
  end
  getglobal("MultiLangEditFrameMainDesTitle"):SetText(GetS(21654, langName[t_lang[idx].id + 1]))
  getglobal("MultiLangEditFrameMainDesBoxEdit"):SetText(t_lang[idx].text)
  CurrentLang = t_lang[idx].id
  pre_langbtn = idx
end

function OpenMultiLangEdit(datastruct, size, worldid)
  MAX_WORD_COUNT = size
  Log("OpenMultiLangEdit:datastruct:")
  local WORD = 0
  if ClientCurGame and ClientCurGame:isInGame() then
    WORD = AccountManager:getWorldSupportLang()
  elseif worldid then
    WORD = AccountManager:getWorldSupportLang(worldid)
  else
    local archiveData = GetOneArchiveData(SelectArchiveIndex)
    if archiveData == nil then
      return
    end
    local wdesc = archiveData.info
    if wdesc == nil then
      return
    end
    WORD = AccountManager:getWorldSupportLang(wdesc.worldid)
  end
  originaltext = datastruct.textList[tostring(get_game_lang())]
  t_lang = {}
  for i = 0, 15 do
    if LuaInterface:band(WORD, math.pow(2, i)) == math.pow(2, i) and i ~= get_game_lang() then
      if i <= 2 then
        table.insert(t_lang, {
          id = i,
          name = GetS(3495 + i),
          text = ""
        })
      else
        table.insert(t_lang, {
          id = i,
          name = GetS(972 + i),
          text = ""
        })
      end
    end
  end
  if #t_lang == 0 then
    return
  end
  t_datastruct = datastruct
  local btn = "MultiLangEditFrameTabsBoxLang"
  for i = 1, #t_lang do
    getglobal(btn .. i .. "Title"):SetText(t_lang[i].name)
    local id = t_lang[i].id
    if datastruct.textList[tostring(id)] and datastruct.textList[tostring(id)] ~= "" then
      t_lang[i].text = datastruct.textList[tostring(id)]
    end
    getglobal(btn .. i):Show()
  end
  for i = 1, #t_lang do
    if t_lang[i].text == nil or t_lang[i].text == "" or #t_lang[i].text > MAX_WORD_COUNT then
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "Icon"):Show()
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "IconBkg"):Show()
    else
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "Icon"):Hide()
      getglobal("MultiLangEditFrameTabsBoxLang" .. i .. "IconBkg"):Hide()
    end
  end
  for i = #t_lang + 1, 14 do
    getglobal(btn .. i):Hide()
  end
  local height = 10 + 75 * #t_lang - 5
  if height < 480 then
    height = 480
    getglobal("MultiLangEditFrameTabsSlideBkg"):Hide()
  else
    getglobal("MultiLangEditFrameTabsSlideBkg"):Show()
  end
  getglobal("MultiLangEditFrameTabsBoxPlane"):SetHeight(height)
  Log("t_lang")
  local main = "MultiLangEditFrameMain"
  getglobal(main .. "SrcTitle"):SetText(GetS(21653, langName[get_game_lang() + 1]))
  if CurrentLang == nil and 0 < #t_lang then
    CurrentLang = t_lang[1].id
    getglobal("MultiLangEditFrameTabsBoxLang1Normal"):Hide()
    getglobal("MultiLangEditFrameTabsBoxLang1Checked"):Show()
    pre_langbtn = 1
  end
  if pre_langbtn > #t_lang then
    pre_langbtn = 1
  end
  print("CurrentLang:", CurrentLang)
  getglobal(main .. "DesTitle"):SetText(GetS(21654, langName[CurrentLang + 1]))
  getglobal(main .. "SrcBoxEdit"):setMaxChar(size)
  getglobal(main .. "SrcBoxEdit"):SetText(originaltext)
  getglobal(main .. "DesBoxEdit"):setMaxChar(size + 100)
  if t_lang[pre_langbtn].text ~= "" then
    getglobal(main .. "DesBoxEdit"):SetText(t_lang[pre_langbtn].text)
  end
  getglobal("MultiLangEditFrame"):Show()
  getglobal(main .. "DesBoxEdit"):setDrawOtherColor(true, MAX_WORD_COUNT, 224, 69, 31)
end

function MultiLangEditFrameMainSrcBoxEdit_OnUpdate(...)
  local main = "MultiLangEditFrameMain"
  local height = getglobal(main .. "SrcBoxEdit"):getCurLineHeight()
  if 0 < height then
    if height + 64 > 200 then
      getglobal(main .. "SrcBoxEdit"):SetHeight(height + 64)
      getglobal("MultiLangEditFrameMainSlideBkg"):Show()
    else
      getglobal(main .. "SrcBoxEdit"):SetHeight(200)
      getglobal("MultiLangEditFrameMainSlideBkg"):Hide()
    end
  else
    getglobal(main .. "SrcBoxEdit"):SetHeight(200)
    getglobal("MultiLangEditFrameMainSlideBkg"):Hide()
  end
end

function MultiLangEditFrameMainDesBoxEdit_OnUpdate(...)
  local main = "MultiLangEditFrameMain"
  local height = getglobal(main .. "DesBoxEdit"):getCurLineHeight()
  if 0 < height then
    if height + 64 > 200 then
      getglobal(main .. "DesBoxEdit"):SetHeight(height + 64)
      getglobal("MultiLangEditFrameMainSlideBkg1"):Show()
    else
      getglobal(main .. "DesBoxEdit"):SetHeight(200)
      getglobal("MultiLangEditFrameMainSlideBkg1"):Hide()
    end
  else
    getglobal(main .. "DesBoxEdit"):SetHeight(200)
    getglobal("MultiLangEditFrameMainSlideBkg1"):Hide()
  end
  if nil == pre_langbtn then
    print("pre_langbtn is nil")
    return
  end
  if getglobal(main .. "DesBoxEdit"):GetText() == "" then
    getglobal(main .. "DesTip"):Show()
    getglobal(main .. "DesTip"):SetText(GetS(21656))
    getglobal("MultiLangEditFrameTabsBoxLang" .. pre_langbtn .. "Icon"):Show()
    getglobal("MultiLangEditFrameTabsBoxLang" .. pre_langbtn .. "IconBkg"):Show()
  elseif #getglobal(main .. "DesBoxEdit"):GetText() > MAX_WORD_COUNT then
    getglobal(main .. "DesTip"):Show()
    getglobal(main .. "DesTip"):SetText(GetS(21655))
    getglobal("MultiLangEditFrameTabsBoxLang" .. pre_langbtn .. "Icon"):Show()
    getglobal("MultiLangEditFrameTabsBoxLang" .. pre_langbtn .. "IconBkg"):Show()
  else
    getglobal(main .. "DesTip"):Hide()
    getglobal("MultiLangEditFrameTabsBoxLang" .. pre_langbtn .. "Icon"):Hide()
    getglobal("MultiLangEditFrameTabsBoxLang" .. pre_langbtn .. "IconBkg"):Hide()
  end
end

function ClearMultiLangEdit(...)
  if CurrentLang ~= nil then
    getglobal("MultiLangEditFrame")
    getglobal("MultiLangEditFrameTabsBoxLang" .. pre_langbtn .. "Checked"):Hide()
    getglobal("MultiLangEditFrameTabsBoxLang" .. pre_langbtn .. "Normal"):Show()
    CurrentLang = nil
  end
end

function MultiLangSrcTextEdit_OnFocusLost(...)
  if originaltext ~= getglobal("MultiLangEditFrameMainSrcBoxEdit"):GetText() then
    save_dirty = true
  else
    save_dirty = false
  end
end

function MultiLangDesTextEdit_OnFocusLost(...)
  t_lang[pre_langbtn].text = getglobal("MultiLangEditFrameMainDesBoxEdit"):GetText()
end

function GetLangname()
  return langName
end

function SetLangname(value)
  langName = value
end

function MultiLangDesTextEdit_get_langName()
  return langName
end

function MultiLangDesTextEdit_add_langName(value)
  langName = langName or {}
  table.insert(langName, value)
end

function MultiLangDesTextEdit_set_langName(value)
  langName = value
end

function MultiLangDesTextEdit_get_CurrentLang()
  return CurrentLang
end

function MultiLangDesTextEdit_Set_CurrentLang(value)
  CurrentLang = value
end

function MultiLangDesTextEdit_get_t_Lang()
  return t_lang
end

function MultiLangDesTextEdit_set_t_Lang(value)
  t_lang = value
end

function MultiLangDesTextEdit_get_pre_langbtn()
  return pre_langbtn
end

function MultiLangDesTextEdit_set_pre_langbtn(value)
  pre_langbtn = value
end

function MultiLangDesTextEdit_get_MAX_WORD_COUNT()
  return MAX_WORD_COUNT
end

function MultiLangDesTextEdit_set_MAX_WORD_COUNT(value)
  MAX_WORD_COUNT = value
end

function MultiLangDesTextEdit_get_t_datastruct()
  return t_datastruct
end

function MultiLangDesTextEdit_set_t_datastruct(value)
  t_datastruct = value
end

function MultiLangDesTextEdit_get_originaltext()
  return originaltext
end

function MultiLangDesTextEdit_set_originaltext(value)
  originaltext = value
end
