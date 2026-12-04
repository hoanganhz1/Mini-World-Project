local m_translation_uin_list = {
  204507528,
  6097635,
  204507529
}
g_Mod_Task_MultiLangText = ""

function IsTranslationViable(uin)
  uin = uin or AccountManager:getUin()
  print("IsTranslationViable:uin = ", uin)
  for i = 1, #m_translation_uin_list do
    if m_translation_uin_list[i] == uin then
      return true
    end
  end
  return false
end

function get_userset_lang()
  local lang = AccountManager:getArchiveLang()
  print("get_userset_lang:lang = ", lang)
  return lang
end

function getTextFrameDataStruct(dataStruct, lang)
  print("getTextFrameDataStruct:")
  lang = lang or get_game_lang()
  print(dataStruct)
  print("lang = ", lang)
  if dataStruct and dataStruct.originalID and dataStruct.textList and lang then
    local text = dataStruct.textList[tostring(lang)]
    print("text = ", text)
    return text
  end
end

local function EditorLangSave(self, ctrl, def, uiDescText, isNotEditBox)
  local dataStruct = SignManagerGetInstance():GetDataStructForSave(self.strType)
  local jsonstr = JSON:encode(dataStruct)
  local isSave = def.val ~= jsonstr
  def.val = jsonstr
  if isSave then
    EditorLang:saveLangFile(WorldMgr:getWorldId())
  end
  local jsonText = self:getOriginalJsonText()
  local lang_now = get_game_lang()
  local showText = SignManagerGetInstance():parseTextFromLanguageJson(jsonText, lang_now)
  uiDescText:SetText(showText)
  if not isNotEditBox then
    uiDescText:onLostFocus()
  end
end

local m_TranslationConfigMap = {
  {
    strType = "notice",
    btnname = "GameSignEditFrame",
    uiEdit = "GameSignEditFrameEdit",
    MaxChar = 162,
    getUIEditText = function(self)
      return getglobal("GameSignEditFrameEdit"):GetText()
    end,
    getOriginalJsonText = function(self)
      local jsonText = OpenContainer:getText()
      return jsonText
    end,
    saveData = function()
      GameSignEditFrameSaveBtn_OnClick()
    end
  },
  {
    strType = "letters_title",
    btnname = "LettersFrameTranslateTitle",
    uiEdit = "LettersTitle",
    MaxChar = 120,
    getUIEditText = function(self)
      return GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetTitle():getText()
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:letters_title")
      MiniLog("getOriginalJsonText")
      local jsonText = ""
      local t = GetLettersDataStruct()
      MiniLog("getOriginalJsonText2")
      MiniLog(t)
      if t and t.title then
        jsonText = t.title
      end
      MiniLog("getOriginalJsonText3")
      MiniLog(jsonText)
      return jsonText
    end,
    saveData = function(self)
      LettersFrameSaveBtn_OnClick(true, true)
      ClientCurGame:setOperateUI(false)
      LettersFrame_OnShow()
    end
  },
  {
    strType = "letters_context",
    btnname = "LettersFrameTranslateContent",
    uiEdit = "LettersContext",
    MaxChar = 3000,
    getUIEditText = function(self)
      local LettersContext = FilterMgr.ReplaceDirtyString(ReplaceFilterString(GetInst("MiniUIManager"):GetCtrl("lettersFramePage"):GetContext():getText()))
      return LettersContext
    end,
    getOriginalJsonText = function(self)
      local jsonText = ""
      local t = GetLettersDataStruct()
      if t and t.context then
        jsonText = t.context
      end
      return jsonText
    end,
    saveData = function(self)
      LettersFrameSaveBtn_OnClick(true, true)
      ClientCurGame:setOperateUI(false)
      LettersFrame_OnShow()
    end
  },
  {
    strType = "mod_base_name",
    btnname = "Miniui",
    uiEdit = "Miniui",
    MaxChar = 60,
    isMiniui = true,
    getBtn = function(self)
      return GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetCommonTranslateName")
    end,
    getUIEditText = function(self)
      return GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetCommonNameEdit")
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:mod_base_name:")
      local CurrentEditDef = GetCurrentEditDef()
      local jsonText = ""
      if CurrentEditDef and CurrentEditDef.MultiLangName then
        print("CurrentEditDef.MultiLangName = ", CurrentEditDef.MultiLangName)
        jsonText = CurrentEditDef.MultiLangName
      end
      return jsonText
    end,
    saveData = function(self)
      local lang_now = get_game_lang()
      local dataStructName = SignManagerGetInstance():GetDataStructForSave("mod_base_name", true)
      local showText = getTextFrameDataStruct(dataStructName, lang_now)
      GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetCommonNameEdit"):setText(GenerateUBBStr(showText))
      SingleEditorFrameSaveBtn_OnClick(true)
    end
  },
  {
    strType = "mod_base_desc",
    btnname = "Miniui",
    MaxChar = 200,
    isMiniui = true,
    getBtn = function(self)
      return GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetCommonTranslateDesc")
    end,
    getUIEditText = function(self)
      return SingleEditorBaseSetDescEdit_GetUIEditContent()
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:mod_base_desc:")
      local CurrentEditDef = GetCurrentEditDef()
      local jsonText = ""
      if CurrentEditDef and CurrentEditDef.MultiLangDesc then
        print("CurrentEditDef.MultiLangDesc = ", CurrentEditDef.MultiLangDesc)
        jsonText = CurrentEditDef.MultiLangDesc
      end
      return jsonText
    end,
    saveData = function(self)
      SingleEditorFrameSaveBtn_OnClick(true)
      local jsonText = self:getOriginalJsonText()
      local lang_now = get_game_lang()
      local showText = SignManagerGetInstance():parseTextFromLanguageJson(jsonText, lang_now)
      GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetCommonDescEdit"):setText(GenerateUBBStr(showText))
      GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetCommonDescEdit"):setFocus(false)
    end
  },
  {
    strType = "mod_dialog_content",
    btnname = "NpcTalkSetFrameRightContentTranslateBtn",
    MaxChar = 200,
    isMiniui = true,
    getBtn = function(self)
      return GetInst("NpcTalkManager"):getWidgets("mod_dialog_content")
    end,
    getUIEditText = function(self)
      return GetInst("NpcTalkManager"):GetTxt("mod_dialog_content")
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:mod_dialog_content:")
      return GetInst("NpcTalkManager"):GetTxt("ContantText")
    end,
    saveData = function(self)
      GetInst("NpcTalkManager"):saveData("mod_dialog_content")
    end
  },
  {
    strType = "mod_answer_content",
    btnname = "NpcTalkAnswerSetFrameTranslateBtn",
    MaxChar = 60,
    isMiniui = true,
    getBtn = function(self)
      return GetInst("NpcTalkManager"):getWidgets("mod_answer_content")
    end,
    getUIEditText = function(self)
      return GetInst("NpcTalkManager"):GetTxt("mod_answer_content")
    end,
    getOriginalJsonText = function(self)
      return GetInst("NpcTalkManager"):GetTxt("AnswerText")
    end,
    saveData = function(self)
      GetInst("NpcTalkManager"):saveData("mod_answer_content")
    end
  },
  {
    strType = "mod_task_name",
    btnname = "NpcTaskSetParamEdit1TranslateName",
    MaxChar = 60,
    isMiniui = true,
    getUIEditText = function(self)
      return GetInst("NpcTalkManager"):GetTxt("mod_task_name")
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:mod_task_name:")
      local jsonText = g_Mod_Task_MultiLangText or ""
      print(jsonText)
      return jsonText
    end,
    saveData = function(self)
      GetInst("NpcTalkManager"):saveData("mod_task_name")
    end
  },
  {
    strType = "mapshare_name",
    btnname = "ShareArchiveBoxLeftTranslateName",
    MaxChar = 200,
    getUIEditText = function()
      return getglobal("ShareArchiveBoxLeftNameEdit"):GetText()
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:mapshare_name:")
      local jsonText = ""
      if curShareMapInfo and curShareMapInfo.multilangname then
        print("curShareMapInfo.multilangname = ", curShareMapInfo.multilangname)
        jsonText = curShareMapInfo.multilangname
      end
      return jsonText
    end,
    saveData = function(self)
      local dataStruct = SignManagerGetInstance():GetDataStructForSave("mapshare_name")
      local jsonstr = JSON:encode(dataStruct)
      local showText = getTextFrameDataStruct(dataStruct)
      print("ShareMap:Name:saveData: jsonstr = ", jsonstr)
      curShareMapInfo.multilangname = jsonstr
      local wdesc = AccountManager:findWorldDesc(curShareMapInfo.worldid)
      if wdesc then
        AccountManager:setMultiLangName(wdesc.worldid, curShareMapInfo.multilangname)
        local MapMultilingual = GetInst("MapMultilingual")
        if MapMultilingual and MapMultilingual.AddMpaToNeedUpload then
          MapMultilingual:AddMpaToNeedUpload(wdesc.worldid)
        end
      end
      if showText then
        getglobal("ShareArchiveBoxLeftNameEdit"):SetText(showText)
      end
    end
  },
  {
    strType = "mapshare_desc",
    btnname = "ShareArchiveBoxLeftTranslateDesc",
    MaxChar = 180,
    getUIEditText = function()
      return getglobal("ShareArchiveBoxLeftDescBoxDescEdit"):GetText()
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:mapshare_desc:")
      local jsonText = ""
      if curShareMapInfo and curShareMapInfo.multilangdesc then
        print("curShareMapInfo.multilangdesc = ", curShareMapInfo.multilangdesc)
        jsonText = curShareMapInfo.multilangdesc
      end
      return jsonText
    end,
    saveData = function(self)
      local dataStruct = SignManagerGetInstance():GetDataStructForSave("mapshare_desc")
      local jsonstr = JSON:encode(dataStruct)
      local showText = getTextFrameDataStruct(dataStruct)
      curShareMapInfo.multilangdesc = jsonstr
      local wdesc = AccountManager:findWorldDesc(curShareMapInfo.worldid)
      if wdesc then
        wdesc.multilangdesc = curShareMapInfo.multilangdesc
        WorldArchiveMgr:setMultiLangDesc(wdesc.worldid, curShareMapInfo.multilangdesc)
        local MapMultilingual = GetInst("MapMultilingual")
        if MapMultilingual and MapMultilingual.AddMpaToNeedUpload then
          MapMultilingual:AddMpaToNeedUpload(wdesc.worldid)
        end
      end
      if getglobal("ShareArchiveBoxLeftDescBoxDescEdit") and getglobal("ShareArchiveBoxLeftDescBoxDescEdit"):IsShown() and showText then
        getglobal("ShareArchiveBoxLeftDescBoxContent"):SetText("")
        getglobal("ShareArchiveBoxLeftDescBoxDescEdit"):SetText(showText)
      end
    end
  },
  {
    strType = "bookEdit_name",
    btnname = "BookEditorFrameLeftPanelTranslateName",
    MaxChar = 60,
    getUIEditText = function()
      return getglobal("BookEditorFrameLeftPanelBookNameEditBox"):GetText()
    end,
    getOriginalJsonText = function(self)
      local jsonText = BookEditorCtrl.GetMultiLangName() or ""
      return jsonText
    end,
    saveData = function(self)
      local dataStruct = SignManagerGetInstance():GetDataStructForSave("bookEdit_name")
      local jsonstr = JSON:encode(dataStruct)
      local showText = getTextFrameDataStruct(dataStruct)
      if showText then
        getglobal("BookEditorFrameLeftPanelBookNameEditBox"):SetText(showText)
        BookEditorCtrl.SetBookName()
      end
      BookEditorCtrl.SetMultiLangName(jsonstr)
    end
  },
  {
    strType = "bookEdit_editor",
    btnname = "BookEditorFrameLeftPanelTranslateEditor",
    MaxChar = 60,
    getUIEditText = function()
      return getglobal("BookEditorFrameLeftPanelBookEditorEditBox"):GetText()
    end,
    getOriginalJsonText = function(self)
      local jsonText = BookEditorCtrl.GetMultiLangEditor() or ""
      return jsonText
    end,
    saveData = function(self)
      local dataStruct = SignManagerGetInstance():GetDataStructForSave("bookEdit_editor")
      local jsonstr = JSON:encode(dataStruct)
      local showText = getTextFrameDataStruct(dataStruct)
      if showText then
        getglobal("BookEditorFrameLeftPanelBookEditorEditBox"):SetText(showText)
        BookEditorCtrl.SetBookEditor()
      end
      BookEditorCtrl.SetMultiLangEditor(jsonstr)
    end
  },
  {
    strType = "bookEdit_detail",
    btnname = "BookEditorFrameLeftPanelTranslateDetail",
    MaxChar = 200,
    getUIEditText = function()
      return getglobal("BookEditorFrameLeftPanelBookDetailEditBox"):GetText()
    end,
    getOriginalJsonText = function(self)
      local jsonText = BookEditorCtrl.GetMultiLangDetails() or ""
      return jsonText
    end,
    saveData = function(self)
      local dataStruct = SignManagerGetInstance():GetDataStructForSave("bookEdit_detail")
      local jsonstr = JSON:encode(dataStruct)
      local showText = getTextFrameDataStruct(dataStruct)
      if showText then
        getglobal("BookEditorFrameLeftPanelBookDetailEditBox"):SetText(showText)
        BookEditorCtrl.SetBookDetail()
      end
      BookEditorCtrl.SetMultiLangDetails(jsonstr)
    end
  },
  {
    strType = "mod_status_name",
    btnname = "Miniui",
    uiEdit = "Miniui",
    MaxChar = 70,
    isMiniui = true,
    getBtn = function(self)
      return GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStatusTranslateName")
    end,
    getUIEditText = function(self)
      return GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetStatusNameEdit")
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:mod_status_name:")
      local CurrentEditDef = GetCurrentEditDef()
      local jsonText = ""
      if CurrentEditDef and CurrentEditDef.MultiLangName then
        print("CurrentEditDef.MultiLangName = ", CurrentEditDef.MultiLangName)
        jsonText = CurrentEditDef.MultiLangName
      end
      return jsonText
    end,
    saveData = function(self)
      local lang_now = get_game_lang()
      local dataStructName = SignManagerGetInstance():GetDataStructForSave("mod_status_name", true)
      local showText = getTextFrameDataStruct(dataStructName, lang_now)
      GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStatusNameEdit"):setText(GenerateUBBStr(showText))
      SingleEditorFrameSaveBtn_OnClick(true)
    end
  },
  {
    strType = "mod_status_desc",
    btnname = "Miniui",
    MaxChar = 200,
    isMiniui = true,
    getBtn = function(self)
      return GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStatusTranslateDesc")
    end,
    getUIEditText = function(self)
      return SingleEditorBaseSetDescEdit_GetUIEditContent()
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:mod_base_desc:")
      local CurrentEditDef = GetCurrentEditDef()
      local jsonText = ""
      if CurrentEditDef and CurrentEditDef.MultiLangDesc then
        print("CurrentEditDef.MultiLangDesc = ", CurrentEditDef.MultiLangDesc)
        jsonText = CurrentEditDef.MultiLangDesc
      end
      return jsonText
    end,
    saveData = function(self)
      SingleEditorFrameSaveBtn_OnClick(true)
      local jsonText = self:getOriginalJsonText()
      local lang_now = get_game_lang()
      local showText = SignManagerGetInstance():parseTextFromLanguageJson(jsonText, lang_now)
      GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStatusDescEdit"):setText(GenerateUBBStr(showText))
      GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStatusDescEdit"):setFocus(false)
    end
  },
  {
    strType = "map_rule_start_desc",
    btnname = "MapRuleStartSettingIntroduceEditContentFooterTranslateDesc",
    MaxChar = 200,
    getUIEditText = function(self)
      return getglobal("MapRuleStartSettingIntroduceEditContentBodyDescSlideEdit"):GetText()
    end,
    getOriginalJsonText = function(self)
      print("getOriginalJsonText:map_rule_start_desc:")
      local mapRuleSetCtrl = GetInst("UIManager"):GetCtrl("MapRuleStartSetting")
      local CurrentEditDef = mapRuleSetCtrl.model:GetStartIntroduceLangDesc()
      local jsonText = ""
      if CurrentEditDef and CurrentEditDef.val then
        print("CurrentEditDef.MultiLangDesc = ", CurrentEditDef.val)
        jsonText = CurrentEditDef.val
      end
      return jsonText
    end,
    saveData = function(self)
      local mapRuleSetCtrl = GetInst("UIManager"):GetCtrl("MapRuleStartSetting")
      local CurrentEditDef = mapRuleSetCtrl.model:GetStartIntroduceLangDesc()
      local desc = getglobal("MapRuleStartSettingIntroduceEditContentBodyDescSlideEdit")
      EditorLangSave(self, mapRuleSetCtrl, CurrentEditDef, desc)
    end
  },
  {
    strType = "map_rule_team_desc",
    btnname = "MapRuleTeamEditSettingTranslateDesc",
    MaxChar = 200,
    getUIEditText = function(self)
      return getglobal("MapRuleTeamEditSettingPage1SlidingTeamNameEditbox"):GetText()
    end,
    getOriginalJsonText = function(self)
      local mapRuleSetCtrl = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit")
      local CurrentEditDef = mapRuleSetCtrl.model:GetLangDesc()
      local jsonText = ""
      if CurrentEditDef and CurrentEditDef.val then
        print("CurrentEditDef.MultiLangDesc = ", CurrentEditDef.val)
        jsonText = CurrentEditDef.val
      end
      return jsonText
    end,
    saveData = function(self)
      local mapRuleSetCtrl = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit")
      local CurrentEditDef = mapRuleSetCtrl.model:GetLangDesc()
      local desc = getglobal("MapRuleTeamEditSettingPage1SlidingTeamNameEditbox")
      EditorLangSave(self, mapRuleSetCtrl, CurrentEditDef, desc)
    end
  }
}

local function InitTriggerLangNode()
  local function NewTriggerTransLangNode(id)
    local tb = {}
    
    setmetatable(tb, {
      __index = {
        strType = "trigger_node_lang_desc" .. id,
        btnname = "DeveloperEditTriggerDetailOptionListOption" .. id .. "TranslateDesc",
        MaxChar = 105,
        getUIEditText = function(self)
          local text = getglobal("DeveloperEditTriggerDetailOptionListOption" .. id .. "Name"):GetText()
          return text
        end,
        getOriginalJsonText = function(self)
          local triggerCtrl = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerDetail")
          local CurrentEditDef, langKey = triggerCtrl.model:GetLangDescById(id)
          local jsonText = ""
          if not CurrentEditDef then
            local wid = WorldMgr:getWorldId()
            local fwid = WorldMgr:getFromWorldID()
            CurrentEditDef = EditorLang:getLangByKey(wid, fwid, langKey)
          end
          if CurrentEditDef and CurrentEditDef.val then
            print("CurrentEditDef.MultiLangDesc = ", CurrentEditDef.val)
            jsonText = CurrentEditDef.val
          end
          return jsonText
        end,
        saveData = function(self)
          local triggerCtrl = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerDetail")
          local CurrentEditDef, langKey = triggerCtrl.model:GetLangDescById(id)
          if not CurrentEditDef then
            local wid = WorldMgr:getWorldId()
            local fwid = WorldMgr:getFromWorldID()
            CurrentEditDef = EditorLang:getLangByKey(wid, fwid, langKey)
          end
          local desc = getglobal("DeveloperEditTriggerDetailOptionListOption" .. id .. "Name")
          EditorLangSave(self, triggerCtrl, CurrentEditDef, desc, 1)
        end
      }
    })
    return tb
  end
  
  for i = 1, 100 do
    local node = NewTriggerTransLangNode(i)
    table.insert(m_TranslationConfigMap, node)
  end
end

InitTriggerLangNode()

function getUIDataStructByType(strType)
  print("getUIDataStructByType:strType = ", strType)
  local curMaxChar = 10
  local dataStruct = {}
  local lang_now = get_game_lang()
  if strType and 0 < #strType then
    for i = 1, #m_TranslationConfigMap do
      local node = m_TranslationConfigMap[i]
      if node and node.strType and node.strType == strType then
        print("getUIDataStructByType_ok:")
        local original_jsonText = node.getOriginalJsonText()
        local uiText = node.getUIEditText()
        print(original_jsonText)
        print(uiText)
        dataStruct = JSON:decode(original_jsonText)
        print(dataStruct)
        if dataStruct and "table" == type(dataStruct) and dataStruct.originalID then
          print("111:")
          dataStruct = SignManagerGetInstance():DataStruct_AddText(dataStruct, uiText, lang_now)
        else
          print("222:")
          dataStruct = SignManagerGetInstance():DataStruct_Init(uiText, lang_now)
        end
        curMaxChar = node.MaxChar
      end
    end
  end
  return dataStruct, curMaxChar
end

local m_SignManager = {
  data = {
    translateDataStruct = {},
    strType = "",
    curMaxChar = 10,
    contentForTranslate = {}
  },
  parseTextFromLanguageJson = function(self, OriginalJson, nLang)
    print("parseTextFromLanguageJson: nLang = ", nLang)
    print(OriginalJson)
    local showText = ""
    local t = JSON:decode(OriginalJson)
    if t and type(t) == "table" then
      print("111:")
      print(t)
    else
      print("222:")
    end
    showText = GetClientInfo():parseTextFromLanguageJson(OriginalJson, nLang)
    return showText
  end,
  DataStruct_Init = function(self, content, originalLang)
    print("initDataStruct: content = ", content, "originalLang = ", originalLang)
    local dataStruct = {
      originalID = originalLang,
      textList = {}
    }
    dataStruct = self:DataStruct_AddText(dataStruct, content, originalLang)
    return dataStruct
  end,
  DataStruct_AddText = function(self, dataStruct, content, curLang)
    print("DataStruct_AddText: content = ", content, "curLang = ", curLang)
    if next(dataStruct) and dataStruct.textList and content and curLang then
      print("can add:")
      curLang = tostring(curLang)
      dataStruct.textList[curLang] = content
      return dataStruct
    end
  end,
  translateDataStruct_Clear = function(self, strType)
    print("translateDataStruct_Clear: strType = ", strType)
    if strType and 0 < #strType then
      print("111ok:")
      if next(self.data.translateDataStruct) then
        print("222ok:")
        self.data.translateDataStruct[strType] = {}
      end
    end
  end,
  translateDataStruct_Set = function(self, dataStruct)
    local strType = self.data.strType
    print("translateDataStruct_Set: strType = ", strType)
    if strType and 0 < #strType then
      self.data.translateDataStruct[strType] = dataStruct
    end
  end,
  translateDataStruct_Get = function(self, strType)
    print("translateDataStruct_Get: strType = ", strType)
    if self.data.translateDataStruct and self.data.translateDataStruct[strType] then
      return self.data.translateDataStruct[strType]
    else
      return {}
    end
  end,
  GetTextJsonForTranslate = function(self, strType, notClear)
    print("GetTextJsonForTranslate: strType = ", strType)
    if not strType or not (0 < #strType) then
      print("strType error:")
      return
    end
    self.data.strType = strType
    if not notClear then
      self:translateDataStruct_Clear(strType)
    end
    local descText = ""
    local curMaxChar = 10
    local dataStruct = {}
    dataStruct, curMaxChar = getUIDataStructByType(strType)
    self.data.contentForTranslate = dataStruct
    self.data.curMaxChar = curMaxChar
    if OpenMultiLangEdit then
      local worldid = gCurrentSelectWorldId
      OpenMultiLangEdit(dataStruct, curMaxChar, worldid)
    end
  end,
  GetDataStructForSave = function(self, strType, notClear)
    print("GetDataStructForSave: strType = ", strType)
    local dataStruct = self:translateDataStruct_Get(strType) or {}
    local jsonstr = ""
    if dataStruct and next(dataStruct) then
      print("111:")
    else
      print("222:")
      dataStruct = getUIDataStructByType(strType)
    end
    if not notClear then
      self:translateDataStruct_Clear(strType)
    end
    print("GetDataStructForSave:end:")
    print(dataStruct)
    return dataStruct
  end,
  GetOriginalContent = function(self)
    return self.data.contentForTranslate
  end,
  SetTextJsonTranslated = function(self, dataStruct)
    print("SetTextJsonTranslated:dataStruct:", dataStruct)
    self:translateDataStruct_Set(dataStruct)
    local strType = self.data.strType
    for i = 1, #m_TranslationConfigMap do
      if m_TranslationConfigMap[i] and m_TranslationConfigMap[i].strType and m_TranslationConfigMap[i].strType == strType then
        if m_TranslationConfigMap[i].saveData then
          print("have saveData:")
          m_TranslationConfigMap[i]:saveData()
        else
          print("dont have saveData:")
        end
      end
    end
  end
}

function SignManagerGetInstance()
  print("SignManagerGetInstance:")
  return m_SignManager
end

function GameSignEditFrameCloseBtn_OnClick()
  getglobal("GameSignEditFrame"):Hide()
end

function GameSignEditFrame_OnLoad()
end

local m_bIsNeedCloseSignContainer = true
local m_blockpos = 0

function OpenGameSignEditFrame(blockId, blockpos)
  m_blockpos = blockpos
  print("OpenGameSignEditFrame: blockId = ", blockId)
  if not ClientCurGame:isInGame() then
    return
  end
  local env_ = get_game_env()
  if env_ < 10 or blockId == BLOCK_SIGNS_ARROW or blockId == BLOCK_SIGNS_ARROW_HANG then
    local gameType = AccountManager:getMultiPlayer()
    local bForbid = gameType ~= 0
    if not bForbid then
      local worldDesc = AccountManager:getCurWorldDesc()
      if worldDesc then
        bForbid = AccountManager:getUin() ~= worldDesc.realowneruin
      end
    end
    if bForbid then
      if gameType ~= 0 then
        ShowGameTips(GetS(32105))
      else
        ShowGameTips(GetS(32106))
      end
      getglobal("GameSignEditFrameEdit"):enableEdit(false)
      if CurMainPlayer then
        CurMainPlayer:closeContainer()
      end
      return
    end
  end
  getglobal("GameSignEditFrameEdit"):enableEdit(true)
  if blockId == 0 then
    print("blockId == 0:XXX:")
    blockId = OpenContainer:getAttrib(0)
    print("blockId = ", blockId)
  end
  
  local function isSignBlock(blockId)
    local signblockId = {
      815,
      818,
      886,
      887,
      888,
      889,
      890,
      891
    }
    for i = 1, #signblockId do
      if blockId == signblockId[i] then
        return true
      end
    end
    local arrowSignBlockId = {BLOCK_SIGNS_ARROW, BLOCK_SIGNS_ARROW_HANG}
    for i = 1, #arrowSignBlockId do
      if blockId == arrowSignBlockId[i] then
        return true
      end
    end
    return false
  end
  
  if isSignBlock(blockId) then
    print("111:\229\185\191\229\145\138\231\137\140:")
    getglobal("GameSignEditFrame"):Show()
  else
    print("222:")
    AccelKey_Chat()
  end
end

local curContent = ""

function GameSignEditFrameEdit_onTextChage()
  local content = getglobal("GameSignEditFrameEdit"):GetText()
  if curContent == content then
    return
  end
  local maxLen = -1
  if OpenContainer.getMaxLength then
    maxLen = OpenContainer:getMaxLength() or 6
    local strlen, bdef = getStringLength(content, maxLen * 3)
    if bdef then
      content = string.sub(content, 1, strlen)
    end
  end
  if 0 < maxLen and OpenContainer.setFontScale then
    local scale = 1
    local adaptLen = 4
    if adaptLen < #content then
      local function getSingleCharNum()
        if not content or type(content) ~= "string" or #content <= 0 then
          return 0
        end
        local count = 0
        local i, strlen, bDefault = 1, 0, false
        while true do
          local curByte = string.byte(content, i)
          local byteCount = 1
          if 239 < curByte then
            byteCount = 4
          elseif 223 < curByte then
            byteCount = 3
          elseif 128 < curByte then
            byteCount = 2
          else
            byteCount = 1
            count = count + 1
          end
          strlen = strlen + byteCount
          i = i + byteCount
          if i > #content then
            break
          end
        end
        return count
      end
      
      local min_scale = 0.65
      local singleCharNum = getSingleCharNum()
      if adaptLen < singleCharNum and 0 < maxLen then
        scale = 1 - (singleCharNum - adaptLen) / (maxLen * 3 - adaptLen)
      end
      if min_scale > scale then
        scale = min_scale
      end
    end
    OpenContainer:setFontScale(scale)
  end
  curContent = content
  getglobal("GameSignEditFrameEdit"):SetText(content)
end

function GameSignEditFrame_OnShow()
  if ClientCurGame and ClientCurGame:isInGame() then
    HideAllFrame("GameSignEditFrame", true)
    if not getglobal("GameSignEditFrame"):IsReshow() then
      ClientCurGame:setOperateUI(true)
      m_bIsNeedCloseSignContainer = true
      getglobal("GameSignEditFrameEditDefault"):Hide()
      if OpenContainer then
        local text = OpenContainer:getText()
        if text and 0 < #text then
          local lang_now = get_game_lang()
          local showText = SignManagerGetInstance():parseTextFromLanguageJson(text, lang_now)
          local boardMsgPos = OpenContainer.m_BlockPos
          local boardMsgObjId = OpenContainer.m_ObjId
          local transBoardMsg
          if boardMsgPos and boardMsgObjId then
            transBoardMsg = TranslateMgr:getMsgBoardTranslate(boardMsgPos.x, boardMsgPos.y, boardMsgPos.z, boardMsgObjId, showText)
          end
          if transBoardMsg then
            getglobal("GameSignEditFrameEdit"):SetText(transBoardMsg)
          else
            getglobal("GameSignEditFrameEdit"):SetText(showText)
          end
        else
          getglobal("GameSignEditFrameEdit"):SetText("")
          getglobal("GameSignEditFrameEditDefault"):Show()
        end
        local titleName = ""
        local blockId = OpenContainer:getAttrib(0)
        local arrowSignBlockId = {BLOCK_SIGNS_ARROW, BLOCK_SIGNS_ARROW_HANG}
        for i = 1, #arrowSignBlockId do
          if blockId == arrowSignBlockId[i] then
            local itemdef = DefMgr:getItemDef(blockId)
            if itemdef then
              titleName = itemdef.Name
            end
            break
          end
        end
        if titleName ~= "" then
          getglobal("GameSignEditFrameHeadTitle"):SetText(titleName)
        end
      end
    end
    local worldid = AccountManager:getCurWorldId()
    if ShowTranslateBtn("notice", worldid) then
      ShowTranslateTextState("notice", worldid)
    end
  end
end

function GameSignEditFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowMainFrame()
    if not getglobal("GameSignEditFrame"):IsRehide() then
      ClientCurGame:setOperateUI(false)
      if m_bIsNeedCloseSignContainer then
        CurMainPlayer:closeContainer()
      end
    end
  end
  UIFrameMgr:setCurEditBox(nil)
end

function GameSignEditFrameEdit_OnFocusLost()
  GameSignEditFrameEdit_CheckDefaultText()
end

function GameSignEditFrameEdit_OnFocusGained()
  getglobal("GameSignEditFrameEditDefault"):Hide()
end

function GameSignEditFrameEdit_OnEnterPressed()
  local textHold = getglobal("GameSignEditFrameEditTextHold"):GetText()
  local temp = string.find(textHold, "\n", -1)
  if temp == #textHold then
    return
  end
  getglobal("GameSignEditFrameEditTextHoldBackup"):SetText(textHold)
end

function GameSignEditFrameEdit_CheckDefaultText()
  local curText = getglobal("GameSignEditFrameEdit"):GetText()
  if curText and 0 < #curText then
    getglobal("GameSignEditFrameEditDefault"):Hide()
  else
    getglobal("GameSignEditFrameEditDefault"):Show()
  end
end

function GameSignEditFrameEdit_SetBeforeFilterStr(str)
  getglobal("GameSignEditFrameEditTextHold"):Hide()
  getglobal("GameSignEditFrameEditTextHold"):SetText(str)
end

function GameSignEditFrameSaveBtn_OnClick(dontClose)
  print("GameSignEditFrameSaveBtn_OnClick:")
  local content = getglobal("GameSignEditFrameEdit"):GetText()
  print("signcontent = ", content)
  if content then
    if CheckFilterString(content) or FilterMgr.GetFilterScore(content) then
      ShowGameTips(GetS(121), 3)
    else
      local dataStruct = SignManagerGetInstance():GetDataStructForSave("notice")
      local jsonstr = JSON:encode(dataStruct)
      print("SaveSignText:")
      print(jsonstr)
      local beforeFilterStr = getglobal("GameSignEditFrameEditTextHold"):GetText()
      if not CheckFilterString(jsonstr) and not C_GetFilterScore(jsonstr) and OpenContainer then
        local x, y, z = m_blockpos.x, m_blockpos.y, m_blockpos.z
        local potContainer
        if CurWorld then
          potContainer = CurWorld:getContainerMgr():getSignsContainer(x, y, z)
        end
        if potContainer then
          potContainer:setText(jsonstr)
          if ClientCurGame then
            ClientCurGame:getMainPlayer():closeContainer()
          end
        end
      end
      local holdBackup = getglobal("GameSignEditFrameEditTextHoldBackup"):GetText()
      local filterBackupStr = DefMgr:filterString(holdBackup)
      if holdBackup ~= nil and holdBackup ~= "" and filterBackupStr ~= holdBackup then
        beforeFilterStr = holdBackup
      end
      if content and beforeFilterStr ~= content then
        ShowGameTips(GetS(10647), 3)
      end
      getglobal("GameSignEditFrameEditTextHoldBackup"):SetText("")
      getglobal("GameSignEditFrameEditTextHold"):SetText(content)
    end
  end
  if not dontClose then
    print("\229\133\179\233\151\173:")
    m_bIsNeedCloseSignContainer = false
    GameSignEditFrameCloseBtn_OnClick()
    ReportBlackboardContent()
  end
end

function ReportBlackboardContent()
  local content = getglobal("GameSignEditFrameEdit"):GetText()
  if content and 0 < #content then
    content = gFunc_urlEscape(content)
  else
    return
  end
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local apiId = GetClientInfo():GetAppId()
  local url = mapservice.getserver() .. "/miniw/map/?act=send_blackboard"
  url = UrlAddAuth(url)
  url = url .. "&content=" .. content
  if ClientCurGame and ClientCurGame:getHostUin() then
    url = url .. "&host_uin=" .. ClientCurGame:getHostUin()
  end
  url = url .. "&worldid=" .. CurWorld:getOWID()
  if not IsRoomClient() then
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    if worldDesc then
      if worldDesc.fromowid and worldDesc.fromowid ~= 0 then
        fromowid = worldDesc.fromowid
      else
        fromowid = worldDesc.worldid
      end
    end
  else
    fromowid = DeveloperFromOwid
  end
  url = url .. "&fromowid=" .. fromowid
  ns_http.func.rpc(url, nil, nil, nil, true)
end

function TranslateBtnTemplate_OnClick()
  local btnname = this:GetName()
  for i = 1, #m_TranslationConfigMap do
    if not m_TranslationConfigMap[i].isMiniui and string.find(btnname, m_TranslationConfigMap[i].btnname) then
      local strType = m_TranslationConfigMap[i].strType
      SignManagerGetInstance():GetTextJsonForTranslate(strType)
      break
    end
  end
end

function TranslateBtnTemplate_OnClick_Miniui(obj, context)
  for i = 1, #m_TranslationConfigMap do
    if m_TranslationConfigMap[i].isMiniui and m_TranslationConfigMap[i]:getBtn() == obj then
      local strType = m_TranslationConfigMap[i].strType
      SignManagerGetInstance():GetTextJsonForTranslate(strType)
      break
    end
  end
end

function ShowTranslateBtn(strType, worldid)
  local t_btn = {
    notice = "GameSignEditFrameTranslateBtn",
    letters_title = "LettersFrameTranslateTitle",
    letters_context = "LettersFrameTranslateContent",
    mapshare_name = "ShareArchiveBoxLeftTranslateName",
    mapshare_desc = "ShareArchiveBoxLeftTranslateDesc",
    mod_dialog_content = "NpcTalkSetFrameRightContentTranslateBtn",
    mod_answer_content = "NpcTalkAnswerSetFrameTranslateBtn",
    mod_task_name = "NpcTaskSetParamEdit1TranslateName",
    bookEdit_name = "BookEditorFrameLeftPanelTranslateName",
    bookEdit_editor = "BookEditorFrameLeftPanelTranslateEditor",
    bookEdit_detail = "BookEditorFrameLeftPanelTranslateDetail"
  }
  local isMiniui = false
  local btn
  for key, value in ipairs(m_TranslationConfigMap) do
    if value.strType == strType then
      if not t_btn[strType] then
        if value.isMiniui and value.getBtn then
          btn = value.getBtn()
          isMiniui = true
          break
        end
        btn = getglobal(value.btnname)
        break
      end
      btn = getglobal(t_btn[strType])
      break
    end
  end
  if not btn then
    return
  end
  local wdesc = AccountManager:findWorldDesc(worldid)
  local supportlang = 0
  if wdesc then
    supportlang = wdesc.translate_supportlang
  end
  local other = supportlang - math.pow(2, get_game_lang())
  if supportlang == 0 then
    other = 0
  end
  if wdesc and wdesc.realowneruin == AccountManager:getUin() and 0 < other then
    if isMiniui then
      btn:setVisible(true)
    else
      btn:Show()
    end
    return true
  else
    if isMiniui then
      btn:setVisible(false)
    else
      btn:Hide()
    end
    return false
  end
end

function ShowTranslateTextState(strType, worldid)
  local t_icon = {
    notice = "GameSignEditFrameTranslateBtnIcon",
    letters_title = "LettersFrameTranslateTitleIcon",
    letters_context = "LettersFrameTranslateContentIcon",
    mapshare_name = "ShareArchiveBoxLeftTranslateNameIcon",
    mapshare_desc = "ShareArchiveBoxLeftTranslateDescIcon",
    mod_dialog_content = "NpcTalkSetFrameRightContentTranslateBtnIcon",
    mod_answer_content = "NpcTalkAnswerSetFrameTranslateBtnIcon",
    mod_task_name = "NpcTaskSetParamEdit1TranslateNameIcon",
    bookEdit_name = "BookEditorFrameLeftPanelTranslateNameIcon",
    bookEdit_editor = "BookEditorFrameLeftPanelTranslateEditorIcon",
    bookEdit_detail = "BookEditorFrameLeftPanelTranslateDetailIcon"
  }
  local isMiniui = false
  local btn
  for key, value in ipairs(m_TranslationConfigMap) do
    if value.strType == strType then
      if not t_icon[strType] then
        if value.isMiniui and value.getBtn then
          btn = value.getBtn()
          btn = btn:getChild("Icon")
          isMiniui = true
          break
        end
        btn = getglobal(value.btnname .. "Icon")
        break
      end
      btn = getglobal(t_icon[strType])
      break
    end
  end
  if not btn then
    return
  end
  local dataStruct, nMaxChar
  local state = true
  dataStruct, nMaxChar = getUIDataStructByType(strType)
  local text = dataStruct.textList
  local originaltext = text[tostring(dataStruct.originalID)]
  local wdesc = AccountManager:findWorldDesc(worldid)
  local supportlang = 0
  if wdesc then
    supportlang = wdesc.translate_supportlang
  end
  if wdesc ~= nil and supportlang ~= 0 then
    for i = 0, 15 do
      if LuaInterface:band(supportlang, math.pow(2, i)) == math.pow(2, i) and i ~= dataStruct.originalID and (text[tostring(i)] == nil or text[tostring(i)] == "" or nMaxChar < #text[tostring(i)]) then
        state = false
        break
      end
    end
  else
    state = false
  end
  if state == true then
    if isMiniui then
      btn:setIcon("ui://commonButton/images/jmjm_zhuangtai01")
    else
      btn:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
      btn:SetTexUV("jmjm_zhuangtai01")
    end
  elseif isMiniui then
    btn:setIcon("ui://commonFrame/images/hyxt_icon08")
  else
    btn:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
    btn:SetTexUV("hyxt_icon08")
  end
end
