local maxDetilCount = 15
local cellWidth = 310
local cellHeight = 289
local offsetX = 23
local offsetY = 19
local content = {}
local downloading = false

function NewSiftFrame_OnShow()
  getglobal("NewSiftFrameTitleName"):SetText(GetS(32515))
  if getglobal("NewSiftFrame"):IsShown() then
    standReportEvent("21", "FEATURED_CONTENT_HW", nil, view)
  end
  if ns_sift and ns_sift.content then
    content = ns_sift.content
  else
    return
  end
  UpdateDetilList()
end

function UpdateDetilList()
  local contentList = SortDetilData()
  print("UpdateDetilList", contentList)
  if not contentList or #contentList <= 0 then
    return
  end
  getglobal("NewSiftFrameNULL"):Hide()
  for i = 1, maxDetilCount do
    local btn = getglobal("NewSiftFrameListDetilBtn" .. i)
    local x = (i - 1) % 3
    local y = math.modf((i - 1) / 3)
    local width = x * (cellWidth + offsetX)
    local height = y * (offsetY + cellHeight)
    if i ~= 1 then
      btn:SetPoint("topleft", "NewSiftFrameListDetilBtn1", "topleft", width, height)
    else
      btn:SetPoint("topleft", "NewSiftFrameListPlane", "topleft", 0, 0)
    end
    if i <= #contentList then
      local content = contentList[i]
      if getglobal("NewSiftFrame"):IsShown() then
        local eventTp = {}
        eventTp.slot = i
        eventTp.cid = content.cid
        eventTp.ctype = content.type
        standReportEvent("21", "FEATURED_CONTENT_HW", "ActivityPit", "view", eventTp)
      end
      btn:Show()
      UpdateDetilCell(content, btn)
    else
      btn:Hide()
    end
    local plane = getglobal("NewSiftFrameListPlane")
    local planeHeight = (math.modf((#contentList - 1) / 3) + 1) * (offsetY + cellHeight)
    if planeHeight < getglobal("NewSiftFrameList"):GetRealHeight() then
      planeHeight = getglobal("NewSiftFrameList"):GetRealHeight()
    end
    plane:SetHeight(planeHeight)
  end
end

function UpdateDetilCell(data, btn)
  if not data then
    return
  end
  local title = getglobal(btn:GetName() .. "Tip")
  local pic = getglobal(btn:GetName() .. "Pic")
  local intro = getglobal(btn:GetName() .. "Intro")
  local redTag = getglobal(btn:GetName() .. "RedTag")
  local lang = get_game_lang()
  local introText = ""
  if lang == 0 then
    title:SetText(data.title)
    introText = string.sub(data.intro, 1, 57) .. "..."
  else
    title:SetText(data["title_" .. lang])
    if data["intro_" .. lang] and data["intro_" .. lang] ~= "" then
      introText = string.sub(data["intro_" .. lang], 1, 57) .. "..."
    end
  end
  intro:SetText(introText, 101, 116, 118)
  if title:GetText() == "" then
    title:Hide()
  end
  if introText == "" then
    intro:Hide()
  end
  ns_sift.content.has_show_ids = GetNewSiftRedDotReaded()
  for k, v in ipairs(ns_sift.content.has_show_ids) do
    if v == data.id .. "_" .. data.start_time then
      redTag:Hide()
      break
    end
  end
  if data.pic_url and data.pic_url ~= "" then
    local picPath = "data/http/thumbs/" .. GetCacheFileNameFromUrl(data.pic_url)
    RefreshSiftPicture(data.pic_url, pic:GetName())
  end
end

function DetilBtnOnClick()
  local id = this:GetClientID()
  local contentList = SortDetilData()
  if not contentList then
    return
  end
  local tip = contentList[id]
  if not tip or tip == {} then
    return
  end
  SetNewSiftRedDotReaded(tip.id .. "_" .. tip.start_time)
  getglobal("NewSiftFrameListDetilBtn" .. id .. "RedTag"):Hide()
  local eventTp = {}
  eventTp.slot = id
  eventTp.cid = tip.cid
  eventTp.ctype = tip.type
  standReportEvent("21", "FEATURED_CONTENT_HW", "ActivityPit", "click", eventTp)
  if tip.act then
    if tip.act.id and tip.act.id < 80 then
      ActivityMainCtrl:AntiActive()
    end
    global_jump_ui(tip.act.id, tip.act.url)
    if 99 ~= tip.act.id then
      getglobal("NewSiftFrame"):Hide()
    end
  end
end

function SortDetilData()
  local sortList = {}
  for i = 1, #content do
    if check_apiid_ver_conditions(content[i]) then
      table.insert(sortList, content[i])
    end
  end
  return sortList
end

function RefreshSiftPicture(url, bkgname)
  local file_name = GetSiftLocalPicPath(url)
  local fsize = gFunc_getStdioFileSize(file_name) / 1000
  if not gFunc_isFileExist(file_name) or fsize <= 0 then
    SiftDownLoadPic(url, bkgname)
    return
  end
  getglobal(bkgname):ReleaseTexture(file_name)
  getglobal(bkgname):SetTexture(file_name)
  getglobal(bkgname):Show()
end

function SiftDownLoadPic(pic_url, bkgname)
  local tmp_file_name = GetSiftTempPicPath(pic_url)
  local file_name = GetSiftLocalPicPath(pic_url)
  if not downloading and gFunc_isFileExist(tmp_file_name) then
    gFunc_deleteStdioFile(tmp_file_name)
  end
  
  local function downloadPng_cb(bkgname)
    gFunc_renameStdioPath(tmp_file_name, file_name)
    downloading = false
    RefreshSiftPicture(pic_url, bkgname)
  end
  
  downloading = true
  ns_http.func.downloadPng(pic_url, tmp_file_name, nil, bkgname, downloadPng_cb)
end

function GetSiftLocalPicPath(pic_url)
  local path = g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. "_"
  return path
end

function GetSiftTempPicPath(pic_url)
  local path = g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. ".tmp"
  return path
end

function SetNewSiftRedDotReaded(v)
  ns_sift.content.has_show_ids = ns_sift.content.has_show_ids or {}
  local bNeedAdd2Cache = true
  for i = 1, #ns_sift.content.has_show_ids do
    if v == ns_sift.content.has_show_ids[i] then
      bNeedAdd2Cache = false
      break
    end
  end
  if bNeedAdd2Cache then
    table.insert(ns_sift.content.has_show_ids, v)
    setkv("newsift_red_dot", ns_sift.content.has_show_ids)
  end
end

function GetNewSiftRedDotReaded()
  local readed_cache = getkv("newsift_red_dot") or {}
  if readed_cache and 100 < #readed_cache then
    local temp = {}
    for i = 1, #readed_cache do
      local _, _, id, y, m, d, h, min, s = string.find(readed_cache[i], "(%d+)_(%d+)/(%d+)/(%d+)%s*(%d+):(%d+):(%d+)")
      if y and m and d then
        y = tonumber(y)
        m = tonumber(m)
        d = tonumber(d)
        local timestamp = os.time({
          year = y,
          month = m,
          day = d
        })
        local nowtime = os.time()
        if not (timestamp and 0 < timestamp) or 7776000 < nowtime - timestamp then
        else
          table.insert(temp, readed_cache[i])
        end
      end
    end
    if temp and 0 < #temp and #temp < #readed_cache then
      readed_cache = temp
      setkv("newsift_red_dot", readed_cache)
    end
  end
  return readed_cache
end

function ns_sift.func.check_pop_advert_show(cb_)
  if ns_sift.pop_advert_data then
    return
  end
  if not ns_sift.func.check_pop_advert() then
    return
  end
  if not ns_sift.content_list then
    ns_sift.func.cleanData()
  end
  ns_sift.func.updateRedDot(false)
  local pic_info_
  if ns_sift.content_list and #ns_sift.content_list > 0 and ns_sift.show_index ~= 0 then
    pic_info_ = ns_sift.content_list[ns_sift.show_index].pic
  end
  if pic_info_ then
    ns_http.func.downloadPng(pic_info_.pic_url, pic_info_.file_name, pic_info_.check_size, nil, cb_)
  elseif cb_ then
    cb_()
  end
end

function ns_sift.func.cleanData()
  if not ns_sift.server_config or #ns_sift.server_config > 0 then
  end
end
