ns_hotfix = {
  config = {},
  patch_download_root = nil,
  index_content = nil,
  patchIndexMd5 = nil,
  patching_info = nil,
  download_info = {},
  checked = false,
  checked_version2 = false,
  devVm_info = {}
}

function ns_hotfix.get_download_root()
  if not ns_hotfix.patch_download_root then
    ns_hotfix.patch_download_root = "data/http/update/" .. GetClientInfo():GetClientVersionStr() .. "/"
  end
  return ns_hotfix.patch_download_root
end

function ns_hotfix.check_patch()
  if ns_hotfix.checked then
    return
  end
  ns_hotfix.checked = true
  local patch_info_
  local ver_ = GetClientInfo():GetClientVersionStr()
  for i = 1, #ns_version.patch do
    if ns_version.patch[i] and ns_version.patch[i].ver_list then
      if ns_version.patch[i].ver_list == "all" then
        patch_info_ = ns_version.patch[i]
        break
      else
        local finder_ = " " .. ver_ .. " "
        local ret = string.find(" " .. ns_version.patch[i].ver_list .. " ", finder_)
        Log("version to match =" .. finder_ .. " | " .. ns_version.patch[i].ver_list)
        if ret then
          patch_info_ = ns_version.patch[i]
          break
        end
      end
    end
  end
  if patch_info_ then
    if check_apiid_ver_conditions(patch_info_) then
    else
      Log("hf check_apiid_ver_conditions fail")
      return
    end
    if patch_info_.uin_list then
      local function check_uin_list_()
        local uin_search_list_ = "," .. patch_info_.uin_list .. ","
        
        local list_ = AccountManager:get_account_list()
        if list_ and type(list_) == "table" then
          for k, v in pairs(list_) do
            if v and type(v) == "number" and 1000 <= v then
              local pos_ = string.find(uin_search_list_, "," .. v .. ",")
              if pos_ then
                return 1
              end
            end
          end
        end
        return 0
      end
      
      local pret_, ret_ = pcall(check_uin_list_)
      if pret_ and ret_ == 1 then
        Log("in uin_list, check ok.")
      else
        Log("not in uin_list, check fail.")
        return
      end
    end
    
    local function cb_download_index_(btn)
      Log("cb_download_index_ " .. btn)
      if btn == "left" then
        ns_hotfix.WWW_download_index(patch_info_)
      end
    end
    
    if patch_info_.down_type == 1 then
      if ns_hotfix.getPatchIndexMd5() == patch_info_.fn then
        Log("down_type==1, but same index md5")
        cb_download_index_("left")
      else
        Log("down_type==1, not same index md5")
        MessageBox(5, GetS(1360), cb_download_index_)
      end
    else
      cb_download_index_("left")
    end
  end
end

function ns_hotfix.WWW_download_index(patch_info_)
  Log("call WWW_download_index")
  if patch_info_.url and patch_info_.fn then
    ns_hotfix.patching_info = patch_info_
    ns_hotfix.root_url = patch_info_.url
    local url_ = ns_hotfix.root_url .. patch_info_.fn
    local patch_dir_ = ns_hotfix.get_download_root()
    if not gFunc_isStdioDirExist(patch_dir_) then
      gFunc_makeStdioDir(patch_dir_)
    end
    ns_http.func.downloadLuaConfig(url_, patch_dir_ .. patch_info_.fn, patch_info_.fn, ns_hotfix.WWW_download_index_call_back)
  else
    Log("patch_info config error.")
  end
end

function ns_hotfix.WWW_download_index_call_back(ret_)
  Log("call WWW_download_index_call_back")
  if ret_ and ret_.data then
    ns_hotfix.patch_download_count = #ret_.data
    ns_hotfix.patch_download_max = ns_hotfix.patch_download_count
    ns_hotfix.download_info = {}
    for i = 1, #ret_.data do
      local v = ret_.data[i]
      if v.d and v.m then
        v.s = v.s or 0
        Log("path_kv: " .. v.d .. " / " .. v.m .. " / " .. v.s)
        if not ns_hotfix.index_content then
          ns_hotfix.index_content = ""
        end
        ns_hotfix.index_content = ns_hotfix.index_content .. v.d .. "," .. v.m .. "," .. v.s .. ","
        local url_ = ns_hotfix.root_url .. v.m
        local fn_ = ns_hotfix.get_download_root() .. v.m
        local tmp_info_ = {
          fn = fn_,
          md5 = v.m,
          url = url_
        }
        table.insert(ns_hotfix.download_info, tmp_info_)
        ns_http.func.downloadFile(url_, fn_, v.m, ns_hotfix.patch_download_step_callback, url_, ns_hotfix.progress_callback)
      else
        Log("ERROR path: " .. v.d .. " ignored.")
      end
    end
  end
end

function ns_hotfix.progress_callback(progress_)
  Log("progress_callback=" .. (progress_ or "nil"))
end

function ns_hotfix.report(k, v)
  local http_req_url = g_http_root .. "miniw/php_cmd?act=report&" .. http_getS1() .. "&k=" .. k .. "&v=" .. v
  ns_http.func.rpc(http_req_url, nil, nil, nil, true)
end

function ns_hotfix.patch_download_step_callback(fn_, errcode)
  errcode = errcode or 0
  if errcode and errcode ~= 0 then
    ns_hotfix.report("patch_download_error", gFunc_urlEscape(fn_))
    Log("ns_hotfix.patch_download_step_callback fn=" .. (fn_ or "nil") .. ", err=" .. (errcode or "nil"))
  elseif errcode == 0 and ns_hotfix.patch_download_count then
    ns_hotfix.patch_download_count = ns_hotfix.patch_download_count - 1
    Log("ns_hotfix.patch_download_count=" .. ns_hotfix.patch_download_count .. "/" .. ns_hotfix.patch_download_max)
    local env_ = get_game_env()
    if ns_hotfix.patch_download_count == 0 then
      for k, v in pairs(ns_hotfix.download_info) do
        if v and v.md5 then
          local md5_ = gFunc_getBigFileMd5(v.fn)
          if md5_ == v.md5 then
            Log("md5 check ok:" .. v.fn)
          else
            Log("ERROR: update stoped!!! md5 check fail:" .. v.url)
            lua_http_error_report("download", "patch", v.url, k)
            return
          end
        end
      end
      if ns_hotfix.index_content and #ns_hotfix.index_content > 16 then
        if ns_hotfix.patching_info and ns_hotfix.patching_info.fn then
          ns_hotfix.index_content = ns_hotfix.index_content .. "_version_," .. ns_hotfix.patching_info.fn .. ",0,"
          local index_content_ = gFunc_readTxtFile(ns_hotfix.get_download_root() .. "index1_" .. env_)
          if index_content_ == ns_hotfix.index_content then
            Log("index_content unchange")
          else
            Log("index_content changed, write new")
            gFunc_writeTxtFile(ns_hotfix.get_download_root() .. "index1_" .. env_, ns_hotfix.index_content)
            gFunc_writeTxtFile(ns_hotfix.get_download_root() .. "index2_" .. env_, ns_hotfix.index_content)
            threadpool:work(function()
              threadpool:wait(0.2)
              ns_hotfix.showMessageBox()
            end)
          end
        else
          Log("index_content set _version_ fail")
        end
      end
    end
  end
end

function ns_hotfix.showMessageBox()
  Log("call showMessageBox")
  if ns_hotfix.patching_info then
    local function cb_restart_game_(btn)
      Log("cb_download_index_ " .. btn)
      
      if btn == "left" or btn == "center" then
        ns_hotfix.clearErrorProtectCountPatch()
        GetClientApp():GameExit(true)
      end
    end
    
    if ns_hotfix.patching_info.info_type == 1 then
      MessageBox(5, GetS(1361), cb_restart_game_)
    else
      if ns_hotfix.patching_info.info_type == 2 then
        MessageBox(4, GetS(1362), cb_restart_game_)
      else
      end
    end
  end
end

function ns_hotfix.clearErrorProtectCountPatch()
  Log("call clearErrorProtectCountPatch")
  ns_data.patch_hotfix_error = GetClientInfo():clearErrorProtectCountPatch()
  Log("patch_clear_error=" .. ns_data.patch_hotfix_error)
end

function ns_hotfix.clearPatchFile()
  Log("call clearPatchFile")
  local env_ = get_game_env()
  gFunc_deleteStdioFile(ns_hotfix.get_download_root() .. "index1_" .. env_)
  gFunc_deleteStdioFile(ns_hotfix.get_download_root() .. "index2_" .. env_)
end

function ns_hotfix.isPatchEnable()
  ns_hotfix:getPatchIndexMd5()
  if #ns_hotfix.patchIndexMd5 > 8 then
    return true
  end
  return false
end

function ns_hotfix.getPatchIndexMd5()
  if not ns_hotfix.patchIndexMd5 then
    if GetClientInfo().GetPatchIndexMd5 then
      ns_hotfix.patchIndexMd5 = GetClientInfo():GetPatchIndexMd5() or ""
    else
      ns_hotfix.patchIndexMd5 = ""
    end
  end
  return ns_hotfix.patchIndexMd5
end

function ns_hotfix.check_version2(ret_)
  if ns_hotfix.checked_version2 then
    return
  end
  ns_hotfix.checked_version2 = true
  ns_hotfix.devVm_info = {}
  if GetClientInfo():isPC() then
    local s_ = gFunc_readTxtFile("win_hotfix.txt")
    local t_ = table_loadstring(s_)
    if type(t_) == "table" and t_.close == 1 then
      Log("close win_hotfix")
      return
    else
      Log("win_hotfix continue")
    end
  end
  Log("call check_version2")
  local patch_info_list_ = {}
  local ver_ = GetClientInfo():GetClientVersionStr()
  for i = 1, #ret_ do
    if type(ret_[i]) == "table" and (type(ret_[i].install) == "function" or type(ret_[i].install_dev) == "function") and ret_[i].ver_list then
      if ret_[i].ver_list == "all" then
        patch_info_list_[#patch_info_list_ + 1] = ret_[i]
      else
        local finder_ = " " .. ver_ .. " "
        local ret = string.find(" " .. ret_[i].ver_list .. " ", finder_)
        Log("version to match =" .. finder_ .. " | " .. ret_[i].ver_list)
        if ret then
          patch_info_list_[#patch_info_list_ + 1] = ret_[i]
        end
      end
    end
  end
  for i = 1, #patch_info_list_ do
    local patch_info_ = patch_info_list_[i]
    if check_apiid_ver_conditions(patch_info_) then
      local checked_ = true
      if patch_info_.history_uin_list then
        local function check_uin_list_()
          local uin_search_list_ = "," .. patch_info_.history_uin_list .. ","
          
          local list_ = AccountManager:get_account_list()
          if list_ and type(list_) == "table" then
            for k, v in pairs(list_) do
              if v and type(v) == "number" and 1000 <= v then
                local pos_ = string.find(uin_search_list_, "," .. v .. ",")
                if pos_ then
                  return 1
                end
              end
            end
          end
          return 0
        end
        
        local pret_, ret_ = pcall(check_uin_list_)
        if pret_ and ret_ == 1 then
          Log("in uin_list, check ok.")
        else
          checked_ = false
          Log("hf not in uin_list, check fail, ignore")
        end
      end
      if checked_ then
        if patch_info_.install then
          Log("call version2 install, id=" .. (patch_info_.id or "nil") .. ", ver_list=" .. (patch_info_.ver_list or "nil"))
          patch_info_.install()
        elseif patch_info_.install_dev then
          table.insert(ns_hotfix.devVm_info, patch_info_)
        end
      end
    else
      Log("hf check_apiid_ver_conditions fail, ignore")
    end
  end
  local StdioRoot = LuaInterface:getStdioRoot()
  local filepath = StdioRoot .. g_download_root .. "dev_hotfix.lua"
  local file = io.open(filepath, "w")
  if file then
    local fun = {}
    for k, v in pairs(ns_hotfix.devVm_info) do
      if v.install_dev then
        table.insert(fun, v.install_dev())
      end
    end
    if 0 < #fun then
      local ok, jsonstr = pcall(JSON.encode, JSON, fun)
      file:write(ok and jsonstr and jsonstr or "")
    else
      file:write("")
    end
    file:close()
  end
end
