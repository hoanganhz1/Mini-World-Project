local npctaskdef = Class("npctaskdef")

function npctaskdef:Init()
end

function npctaskdef:parseDialogueDef(jstab, type, taskname)
  local lang = get_game_lang()
  local ix = 0
  for i = 1, #jstab do
    local con = jstab[i]
    if con then
      local ID = con.id or -1
      local text = con.text or ""
      text = DefMgr:filterString(text)
      local MultiLangText = con.multilangtext or ""
      MultiLangText = DefMgr:filterString(MultiLangText)
      local l_showtx = GetClientInfo():parseTextFromLanguageJson(MultiLangText, lang) or ""
      if l_showtx and l_showtx ~= "" then
        text = l_showtx
      end
      local action = con.action or -1
      local Sound = con.sound or ""
      local effect = con.effect or ""
      if taskname then
        if type == 0 then
          local pdname = taskname .. "property_PDialogue" .. i - 1 .. "_text"
          text = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, pdname, text, MultiLangText)
          self._cptr:pushPlot(ID, text, action, Sound, effect, MultiLangText)
        elseif type == 1 then
          local udname = taskname .. "property_UDialogue" .. i - 1 .. "_text"
          text = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, udname, text, MultiLangText)
          self._cptr:pushUnCompleted(ID, text, action, Sound, effect, MultiLangText)
        elseif type == 2 then
          local cdname = taskname .. "property_CDialogue" .. i - 1 .. "_text"
          text = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, cdname, text, MultiLangText)
          self._cptr:pushCompleted(ID, text, action, Sound, effect, MultiLangText)
        end
      end
      local def = self._cptr:getDialogueDef(type, ix)
      if def then
        ix = ix + 1
        if con.answer then
          for j = 1, #con.answer do
            local scon = con.answer[j]
            if scon.text and scon.text ~= "" then
              text = scon.text or ""
              local FuncType = scon.func_type or 0
              local Val = scon.val or 0
              if taskname then
                if type == 0 then
                  local pdname = taskname .. "property_PDialogue" .. i - 1 .. "_answer" .. j - 1 .. "_text"
                  text = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, pdname, text, scon.multilangtext or "")
                end
                if type == 1 then
                  local udname = taskname .. "property_UDialogue" .. i - 1 .. "_answer" .. j - 1 .. "_text"
                  text = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, udname, text, scon.multilangtext or "")
                end
                if type == 2 then
                  local cdname = taskname .. "property_CDialogue" .. i - 1 .. "_answer" .. j - 1 .. "_text"
                  text = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, cdname, text, scon.multilangtext or "")
                end
              end
              text = DefMgr:filterString(text)
              def:pushAnswerDef(text, MultiLangText or "", "", FuncType, Val)
            end
          end
        end
      end
    end
  end
end

function npctaskdef:parseObj(modpkg, jstab, filename, type, taskname)
  local mod = modpkg._cptr
  local taskId, copyid, id = -1, -1, -1
  local isIdNeedPersistent = false
  local lang = get_game_lang()
  self._cptr = nil
  if jstab.property then
    local data = jstab.property
    if data.id then
      id = data.id
      taskId = id
    end
    if data.copyid then
      copyid = data.copyid
      if 0 < copyid then
        taskId = copyid
      end
    end
    if taskId ~= -1 then
      local _cptr = GameMod:createNpcTaskDef(taskId)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
      if jstab.mod_desc then
        self._cptr.ModDescInfo.version = jstab.mod_desc.version
        self._cptr.ModDescInfo.author = jstab.mod_desc.author
        self._cptr.ModDescInfo.uuid = jstab.mod_desc.uuid
        self._cptr.ModDescInfo.filename = jstab.mod_desc.filename
      else
        self._cptr.ModDescInfo.version = "1"
        self._cptr.ModDescInfo.filename = filename
        self._cptr.ModDescInfo.uuid = mod:getUUID()
        self._cptr.ModDescInfo.author = tostring(mod:GetAuthorUin())
      end
      if copyid ~= -1 then
        if id ~= -1 and mod:getUUID() == ModMgr:getUserDefaultModUUID() then
          self._cptr.ID = id
          ModMgr:setUserModAllocatedId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, id)
        elseif mod:isExportMod() and mod:getIsCCModType(CCModType_LibPool) then
          self._cptr.ID = mod:getLibModIdByKey(14, self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename)
        else
          self._cptr.ID = ModMgr:getAllocateId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, 14, mod)
          if mod:getUUID() == ModMgr:getUserDefaultModUUID() then
            isIdNeedPersistent = true
          end
        end
      end
    else
      return false
    end
    if data.copyid then
      self._cptr.CopyID = data.copyid
    end
    self._cptr.EnglishName = data.english_name or filename
    self:parseTaskAttr(data, taskname)
  end
  if jstab.foreign_ids then
    for k, v in pairs(jstab.foreign_ids) do
      self._cptr:setForeignId2Key(v.id, v.key)
    end
  end
  if isIdNeedPersistent and isIdNeedPersistent and jstab.property then
    jstab.property.id = self._cptr.ID
    local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/task/" .. filename .. ".json"
    local file = io.open(path, "w+")
    if file then
      local content = table2json(jstab)
      if content and content ~= "" then
        file:write(content)
      end
      file:close()
    end
  end
  self._cptr.gamemod = mod
  return true
end

function npctaskdef:parseTaskAttr(data, taskname)
  local lang = AccountManager:getArchiveLang()
  if data.name then
    self._cptr.Name = DefMgr:filterString(data.name)
  end
  local multiLangText = data.multilangtext
  if multiLangText then
    self._cptr.MultiLangText = multiLangText
    local l_showtx = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
    l_showtx = DefMgr:filterString(l_showtx)
    if l_showtx and l_showtx ~= "" then
      self._cptr.Name = l_showtx
    end
  end
  if taskname then
    local taskmodname = taskname .. "property_name"
    self._cptr.Name = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, taskmodname, self._cptr.Name, multiLangText or "")
    self._cptr.Name = DefMgr:filterString(self._cptr.Name)
  end
  if data.is_deliver ~= nil then
    self._cptr.IsDeliver = data.is_deliver
  end
  if data.is_repeat ~= nil then
    self._cptr.IsRepeat = data.is_repeat
  end
  if data.use_interact ~= nil then
    self._cptr.UseInteract = data.use_interact
  end
  if data.show_in_note ~= nil then
    self._cptr.ShowInNote = data.show_in_note
  end
  if data.interact_id then
    self._cptr.InteractID = data.interact_id
  end
  if data.taskcontent then
    local ix = 0
    for i = 1, #data.taskcontent do
      local con = data.taskcontent[i]
      if con and con.id ~= 0 then
        local Type = con.type or 0
        local ID = con.id or -1
        local Num = con.num or -1
        self._cptr:pushTaskContent(Type, ID, Num)
      end
    end
  end
  if data.taskreward then
    local ix = 0
    for i = 1, #data.taskreward do
      local con = data.taskreward[i]
      if con and con.type then
        local Type = con.type or 0
        local ID = con.id or 0
        local Num = con.num or 0
        self._cptr:pushTaskReward(Type, ID, Num)
      end
    end
  end
  if data.plot_dialogue then
    self:parseDialogueDef(data.plot_dialogue, 0, taskname)
  end
  if data.uncompleted_dialogue then
    self:parseDialogueDef(data.uncompleted_dialogue, 1, taskname)
  end
  if data.completed_dialogue then
    self:parseDialogueDef(data.completed_dialogue, 2, taskname)
  end
end

function npctaskdef:UpdateEditAttr(cptr, mod, jstab, itype, isnewplugin)
  if not cptr or not mod then
    return
  end
  self._cptr = cptr
  if jstab.property then
    local data = jstab.property
    self._cptr:clear()
    self:parseTaskAttr(data)
  end
end
