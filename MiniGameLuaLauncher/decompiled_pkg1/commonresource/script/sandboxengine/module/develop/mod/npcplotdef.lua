local npcplotdef = Class("npcplotdef")

function npcplotdef:Init()
end

function npcplotdef:parseObj(modpkg, jstab, filename, type, plotname)
  local mod = modpkg._cptr
  local plotId, copyid, id = -1, -1, -1
  local isIdNeedPersistent = false
  local spcuin = mod:GetAuthorUin()
  self._cptr = nil
  if jstab.property then
    local data = jstab.property
    if data.id then
      id = data.id
      plotId = id
    end
    if data.copyid then
      copyid = data.copyid
      if 0 < copyid then
        plotId = copyid
      end
    end
    if plotId ~= -1 then
      local _cptr = GameMod:createNpcPlotDef(plotId)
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
        if id ~= -1 and mod:getUUID() == ModMgr:getUserDefaultModUUID() or spcuin == 1000 then
          self._cptr.ID = id
          ModMgr:setUserModAllocatedId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, id)
        elseif mod:isExportMod() and mod:getIsCCModType(4) then
          self._cptr.ID = mod:getLibModIdByKey(13, self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename)
        else
          self._cptr.ID = ModMgr:getAllocateId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, 13, mod, type)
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
    self:parsePlotAttr(data, plotname)
    if jstab.foreign_ids then
      for k, v in pairs(jstab.foreign_ids) do
        self._cptr:setForeignId2Key(v.id, v.key)
      end
    end
    if isIdNeedPersistent and isIdNeedPersistent and jstab.property then
      jstab.property.id = self._cptr.ID
      local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/plot/" .. filename .. ".json"
      local file = io.open(path, "w+")
      if file then
        local content = table2json(jstab)
        if content and content ~= "" then
          file:write(content)
        end
        file:close()
      end
    end
  end
  return true
end

function npcplotdef:parsePlotAttr(data, plotname)
  if data.name then
    self._cptr.Name = DefMgr:filterString(data.name)
  end
  if data.icon then
    self._cptr.Icon = data.icon
  end
  if data.interact_id then
    self._cptr.InteractID = data.interact_id
  end
  if plotname then
    local plotmodname = plotname .. "property_name"
    self._cptr.Name = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, plotmodname, self._cptr.Name)
  end
  if data.condition then
    local ix = 0
    for i = 1, #data.condition do
      local con = data.condition[i]
      local Type = con.type or 0
      local StartTime = con.start_time or -1
      local EndTime = con.end_time or -1
      local ItemID = con.item_id or -1
      local ItemNum = con.num or -1
      self._cptr:pushConditions(Type, StartTime, EndTime, ItemID, ItemNum)
      local condef = self._cptr:getConditionDef(ix)
      if condef then
        ix = ix + 1
        if con.task_id1 then
          condef:pushTaskID(con.task_id1)
        end
        if con.task_id2 then
          condef:pushTaskID(con.task_id2)
        end
        if con.task_id3 then
          condef:pushTaskID(con.task_id3)
        end
      end
    end
  end
  local lang = get_game_lang()
  if data.content then
    local ix = 0
    for i = 1, #data.content do
      local con = data.content[i]
      if con and con.text ~= "" then
        local ID = con.id or 0
        local Text = con.text or ""
        local Action = con.action or 0
        local Sound = con.sound or ""
        local Effect = con.effect or ""
        local l_showtx = GetClientInfo():parseTextFromLanguageJson(con.multilangtext, lang) or ""
        if l_showtx and l_showtx ~= "" then
          Text = l_showtx
        end
        if plotname then
          local plotmodname = plotname .. "property_content" .. i - 1 .. "_text"
          Text = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, plotmodname, Text, con.multilangtext or "")
        end
        self._cptr:pushDialogues(ID, Text, Action, Sound, Effect, con.multilangtext or "")
        local def = self._cptr:getDialogueDef(ix)
        if def then
          ix = ix + 1
        end
        if con.answer and def then
          local ia = 0
          local answer = con.answer
          for j = 1, #answer do
            local cons = answer[j]
            if cons and cons.text and cons.text ~= "" then
              local Text = cons.text or ""
              local MultiLangText = cons.multilangtext or ""
              l_showtx = GetClientInfo():parseTextFromLanguageJson(MultiLangText, lang) or ""
              if l_showtx and l_showtx ~= "" then
                Text = l_showtx
              end
              if plotname then
                local plotmodname = plotname .. "property_content" .. i - 1 .. "_answer" .. j - 1 .. "_text"
                Text = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, plotmodname, Text, MultiLangText)
              end
              local FuncType = cons.func_type or 0
              local Val = cons.val or 0
              Text = DefMgr:filterString(Text)
              def:pushAnswerDef(Text, MultiLangText, "", FuncType, Val)
            end
          end
        end
      end
    end
  end
end

function npcplotdef:UpdateEditAttr(cptr, mod, jstab, itype, isnewplugin)
  if not cptr or not mod then
    return
  end
  self._cptr = cptr
  if jstab.property then
    local data = jstab.property
    if self._cptr.clear then
      self._cptr:clear()
    end
    self:parsePlotAttr(data)
  end
end
