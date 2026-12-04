FilterMgr = {}
FilterMgr = {
  filterStrings = {version = 0},
  Init = function()
    local this = FilterMgr
    if this.filterStrings.version == 0 then
      this.CleanData()
    end
  end,
  is_clean_old_cache_flag = {},
  clear_local_old_cache = function(self)
    local uin = AccountManager:getUin()
    if not uin or uin < 1000 then
      return
    end
    if self.is_clean_old_cache_flag[uin] then
      return
    end
    self.is_clean_old_cache_flag[uin] = true
    local v = getkv("filterWords")
    if v and next(v) then
      setkv("filterWords", {})
    end
  end,
  isAddString = false,
  Get_Switch_Words = function(switch_src, dst)
    local filter_words = {}
    if switch_src and switch_src.word_switchs and type(switch_src.word_switchs) == "table" then
      for i = 1, #switch_src.word_switchs do
        local cfgs = switch_src.word_switchs[i]
        if check_apiid_ver_conditions(cfgs) then
          local words = cfgs.utf8_list
          if words and type(words) == "table" then
            table.merge(filter_words, words)
          end
        end
      end
    end
    table.merge(dst, filter_words)
  end,
  AddStringToClient = function()
    local filterWords
    local bSaveFlag = false
    if ns_server_filter and ns_server_filter.all then
      bSaveFlag = true
      filterWords = ns_server_filter
    else
      filterWords = getkv("words", "filter_words", 101)
    end
    if filterWords then
      local all = filterWords.all
      if all then
        for i = 1, #all do
          local aAll = all[i]
          if aAll and aAll.score and aAll.utf8_list then
            for j = 1, #aAll.utf8_list do
              local aString = aAll.utf8_list[j]
              if aString then
                if aAll.score ~= 10 then
                  DefMgr:addFilterString(aString, 1, i, aAll.score)
                else
                  DefMgr:addFilterString(aString, 0, 0, 0)
                end
              end
            end
          end
        end
      end
      local team_word = filterWords.team_word
      if team_word then
        for i = 1, #team_word do
          local aTeam_word = team_word[i]
          if aTeam_word then
            for j = 1, #aTeam_word do
              local aGroup = aTeam_word[j]
              if aGroup then
                for k = 1, #aGroup do
                  local aWord = aGroup[k]
                  if aWord and k ~= 1 then
                    DefMgr:addFilterString(aWord, i + 1, j, aGroup[1])
                  end
                end
              end
            end
          end
        end
      end
      if bSaveFlag then
        setkv("words", filterWords, "filter_words", 101)
      end
      FilterMgr.isAddString = true
    end
  end,
  GetFilterScore = function(content, if_utf8_, if_ck_hkj_)
    if not content then
      return false
    end
    content = " " .. content .. " "
    if_utf8_ = if_utf8_ or true
    local filterStrings = FilterMgr.filterStrings
    local content_ = string.lower(content)
    if filterStrings.version <= 0 then
      Log("GetNeedFilterScore, check FilterMgr.filterStrings fail.")
      return false
    end
    local filter_cc_ = 0
    local word_list_ = ""
    if content_ and 1 < #content_ then
      for k, v in pairs(filterStrings.all) do
        if k == 1 and false == if_ck_hkj_ then
        else
          local finder_ = ""
          if if_utf8_ then
            finder_ = v.utf8
          else
            finder_ = v.web_upper
          end
          if finder_ ~= "" and string.find(content_, finder_) then
            word_list_ = word_list_ .. finder_ .. "_"
            filter_cc_ = filter_cc_ + v.score
            if 10 <= filter_cc_ then
              return 10 <= filter_cc_
            end
          end
        end
      end
      filter_cc_ = 0
      word_list_ = ""
      for i = 1, #filterStrings.union_word do
        local v = filterStrings.union_word[i]
        for k = 1, #v do
          local finder_ = ""
          if if_utf8_ then
            finder_ = v[k].utf8
          else
            finder_ = v[k].web_upper
          end
          if finder_ ~= "" and string.find(content_, finder_) then
            word_list_ = word_list_ .. finder_ .. "_"
            filter_cc_ = filter_cc_ + v.score
            if 10 <= filter_cc_ then
              return 10 <= filter_cc_
            end
            break
          end
        end
      end
      for i = 1, #filterStrings.team_word do
        filter_cc_ = 0
        word_list_ = ""
        for j = 1, #filterStrings.team_word[i] do
          local v = filterStrings.team_word[i][j]
          for k = 1, #v do
            local finder_ = ""
            if if_utf8_ then
              finder_ = v[k].utf8
            else
              finder_ = v[k].web_upper
            end
            if finder_ ~= "" and string.find(content_, finder_) then
              word_list_ = word_list_ .. finder_ .. "_"
              filter_cc_ = filter_cc_ + v.score
              if 10 <= filter_cc_ then
                return 10 <= filter_cc_
              end
              break
            end
          end
        end
      end
    end
    return 10 <= filter_cc_
  end,
  ReplaceDirtyString = function(content, if_ck_hkj_)
    if not content then
      return ""
    end
    local this = FilterMgr
    local filterStrings = this.filterStrings
    content = " " .. content .. " "
    local content_ = string.lower(content)
    if filterStrings.version <= 0 then
      Log("ReplaceDirtyString, check FilterMgr.filterStrings fail.")
      return content
    end
    local filter_cc_ = 0
    local dirtyString = {}
    local word_list_ = {}
    if content_ and 1 < #content_ then
      for k, v in pairs(filterStrings.all) do
        if k == 1 and false == if_ck_hkj_ then
        else
          local finder_ = ""
          finder_ = v.utf8
          local spos, epos = string.find(content_, finder_)
          if spos and epos then
            table.insert(word_list_, {
              startPos = spos,
              endPos = epos,
              word = finder_
            })
            filter_cc_ = filter_cc_ + v.score
            if 10 <= filter_cc_ then
              word_list_.needReplace = true
            end
          end
        end
      end
      table.insert(dirtyString, word_list_)
      filter_cc_ = 0
      word_list_ = {}
      for i = 1, #filterStrings.union_word do
        local v = filterStrings.union_word[i]
        for k = 1, #v do
          local finder_ = ""
          finder_ = v[k].utf8
          local spos, epos = string.find(content_, finder_)
          if spos and epos then
            table.insert(word_list_, {
              startPos = spos,
              endPos = epos,
              word = finder_
            })
            filter_cc_ = filter_cc_ + v.score
            if 10 <= filter_cc_ then
              word_list_.needReplace = true
              table.insert(dirtyString, word_list_)
            end
            break
          end
        end
      end
      for i = 1, #filterStrings.team_word do
        filter_cc_ = 0
        word_list_ = {}
        for j = 1, #filterStrings.team_word[i] do
          local v = filterStrings.team_word[i][j]
          for k = 1, #v do
            local finder_ = ""
            finder_ = v[k].utf8
            local spos, epos = string.find(content_, finder_)
            if spos and epos then
              table.insert(word_list_, {
                startPos = spos,
                endPos = epos,
                word = finder_
              })
              filter_cc_ = filter_cc_ + v.score
              if 10 <= filter_cc_ then
                word_list_.needReplace = true
                table.insert(dirtyString, word_list_)
              end
              break
            end
          end
        end
      end
      filter_cc_ = 0
      word_list_ = {}
      for k, v in pairs(filterStrings.all) do
        if k == 1 and false == if_ck_hkj_ then
        else
          local finder_ = ""
          finder_ = v.utf8
          local spos, epos = string.find(content_, finder_, 1, true)
          if spos and epos then
            table.insert(word_list_, {
              startPos = spos,
              endPos = epos,
              word = finder_
            })
            filter_cc_ = filter_cc_ + v.score
            if 10 <= filter_cc_ then
              word_list_.needReplace = true
            end
          end
        end
      end
      table.insert(dirtyString, word_list_)
      filter_cc_ = 0
      word_list_ = {}
      for i = 1, #filterStrings.union_word do
        local v = filterStrings.union_word[i]
        for k = 1, #v do
          local finder_ = ""
          finder_ = v[k].utf8
          local spos, epos = string.find(content_, finder_, 1, true)
          if spos and epos then
            table.insert(word_list_, {
              startPos = spos,
              endPos = epos,
              word = finder_
            })
            filter_cc_ = filter_cc_ + v.score
            if 10 <= filter_cc_ then
              word_list_.needReplace = true
              table.insert(dirtyString, word_list_)
            end
            break
          end
        end
      end
      for i = 1, #filterStrings.team_word do
        filter_cc_ = 0
        word_list_ = {}
        for j = 1, #filterStrings.team_word[i] do
          local v = filterStrings.team_word[i][j]
          for k = 1, #v do
            local finder_ = ""
            finder_ = v[k].utf8
            local spos, epos = string.find(content_, finder_, 1, true)
            if spos and epos then
              table.insert(word_list_, {
                startPos = spos,
                endPos = epos,
                word = finder_
              })
              filter_cc_ = filter_cc_ + v.score
              if 10 <= filter_cc_ then
                word_list_.needReplace = true
                table.insert(dirtyString, word_list_)
              end
              break
            end
          end
        end
      end
      for i = 1, #dirtyString do
        local word_list = dirtyString[i]
        if word_list.needReplace then
          for j = 1, #word_list do
            local finder_ = word_list[j]
            local word = finder_.word
            local replace = "*"
            local spos, epos = string.find(string.lower(content), word)
            if spos and epos then
              local gs = string.sub(content, spos, epos)
              for k = 1, Utf8StringLen(gs) - 1 do
                replace = replace .. "*"
              end
              content = string.gsub(content, gs, replace)
            end
            local spos, epos = string.find(string.lower(content), word, 1, true)
            if spos and epos then
              local gs = string.sub(content, spos, epos)
              for k = 1, epos - spos do
                replace = replace .. "*"
              end
              content = string.sub(content, 1, spos) .. replace .. string.sub(content, epos, #content)
            end
          end
        end
      end
    end
    if content[1] == " " then
      content = string.sub(content, 2, #content)
    end
    if content[#content] == " " then
      content = string.sub(content, 1, #content - 1)
    end
    return content
  end,
  CleanData = function()
    if not ns_server_filter then
      Log("ns_server_filter is nil")
      return
    end
    local this = FilterMgr
    local config_ = ns_server_filter
    local filterStrings = this.filterStrings
    filterStrings.all = {}
    if config_ and config_.all then
      for i = 1, #config_.all do
        local v = config_.all[i]
        this.Get_Switch_Words(v, v.utf8_list)
        if v and v.score then
          if v.utf8 then
            v.utf8 = string.lower(v.utf8)
            filterStrings.all[#filterStrings.all + 1] = v
          end
          if v.utf8_list then
            for j = 1, #v.utf8_list do
              local n = v.utf8_list[j]
              local tmp_ = {}
              tmp_.utf8 = string.lower(n)
              tmp_.score = v.score
              filterStrings.all[#filterStrings.all + 1] = tmp_
            end
          end
        end
      end
      if next(filterStrings.all) and config_.ver and config_.ver > 0 then
        filterStrings.version = config_.ver
      end
    end
    filterStrings.union_word = {}
    if config_ and config_.union_word then
      for i = 1, #config_.union_word do
        local v = config_.union_word[i]
        if v and v[1] and type(v[1]) == "number" then
          local tmp_cai3_ = {
            score = v[1]
          }
          for k = 2, #v do
            local tmp_ = {
              utf8 = string.lower(v[k])
            }
            tmp_cai3_[#tmp_cai3_ + 1] = tmp_
          end
          filterStrings.union_word[#filterStrings.union_word + 1] = tmp_cai3_
        end
      end
    end
    filterStrings.team_word = {}
    if config_ and config_.team_word then
      for i = 1, #config_.team_word do
        if type(config_.team_word[i]) == "table" then
          local tmp_cai4_ = {}
          for j = 1, #config_.team_word[i] do
            local v = config_.team_word[i][j]
            if type(v) == "table" and v and v[1] and type(v[1]) == "number" then
              local tmp_cai4_team_ = {
                score = v[1]
              }
              for k = 2, #v do
                local tmp_ = {
                  utf8 = string.lower(v[k])
                }
                tmp_cai4_team_[#tmp_cai4_team_ + 1] = tmp_
              end
              tmp_cai4_[#tmp_cai4_ + 1] = tmp_cai4_team_
            end
          end
          filterStrings.team_word[#filterStrings.team_word + 1] = tmp_cai4_
        end
      end
    end
    config_.filterStrings = filterStrings
  end
}

function C_GetFilterScore(content, showtips)
  if FilterMgr.GetFilterScore(content) then
    if not CheckFilterString(content, false) and (showtips == nil or showtips == true) then
      ShowGameTips(GetS(121), 3)
    end
    return true
  end
  return false
end

function ReqOnlineFilterCheck(callback, reqtype, textlist, piclist)
  if not callback then
    return
  end
  if reqtype == 1 and (not textlist or #textlist == 0) then
    callback(-1)
    return
  end
  if reqtype == 2 and (not piclist or #piclist == 0) then
    callback(-1)
    return
  end
  if reqtype == 3 and (not (textlist and #textlist ~= 0 and piclist) or #piclist == 0) then
    callback(-1)
    return
  end
  local msgbody = {
    busi_data_ = {},
    busi_head_ = {}
  }
  msgbody.busi_head_.version_ = 20190918
  msgbody.busi_head_.app_id_ = 418
  msgbody.busi_head_.authorization_ = "NDE4JjIyNDY0NzM1NTQmMTU3NjAzMjY0OS43Mzg0OTQ4QTg3NURBNzBFQkRCMEFFNEIxOTgxM0NFQTUwN0Q3NzBGODVEOTdGREM1NjUxQzJBOTIzMUNERDI4"
  msgbody.busi_data_.text_list_ = {}
  local textinfo = {}
  textinfo.text_ = textlist[1]
  textinfo.text_scene_ = 2
  table.insert(msgbody.busi_data_.text_list_, textinfo)
  local https_header = "Content-Type: application/json; charset=utf-8"
  local postData = JSON:encode(msgbody)
  print("ReqOnlineFilterCheck postData = ", postData)
  local url = ClientUrl:GetUrlString("HttpsGameSafeQQ", "") or ""
  ns_http.func.rpc_string_raw_https(url, callback, nil, true, postData, https_header)
end
