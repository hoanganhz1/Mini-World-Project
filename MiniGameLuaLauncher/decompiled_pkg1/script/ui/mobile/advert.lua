ns_advert = {
  CELL_HEIGHT = 99,
  CELL_INFO_HEIGHT = 260,
  PIC_WIDTH = 748,
  CONTENT_LIMIT_HEIGHT = 432,
  _GOTO_BTN_TYPE_ = 1,
  _CELL_ADS_ID_ = 2,
  open_cell_id = 1,
  first_cell_task_id = 0,
  server_config = {},
  big_pic_list = {index = 0},
  pic_loop_time = 15,
  pic_last_loop = 0,
  has_show_ids = {},
  show_index = 0,
  text_num = 0,
  server_fqa = false,
  server_fqa_callback = false,
  user_tag = nil,
  label_max = 25
}

function AdvertFrame_OnLoad()
  this:setUpdateTime(1)
end

function WWW_file_getFQA(call_back)
  if ns_advert.server_fqa then
    Log("WWW_file_getFQA use cache")
  else
    Log("call WWW_file_getFQA")
    ns_advert.server_fqa_callback = call_back
    local file_name_, download_ = getLuaConfigFileInfo("fqa")
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.fqa, WWW_file_getFQA_callback, "cdn")
  end
end

function WWW_file_getFQA_callback(ret_table_)
  Log("call WWW_file_getFQA_callback")
  ns_advert.server_fqa = {}
  if ret_table_ ~= nil then
    for i = 1, #ret_table_ do
      local tmp_ = {}
      for j = 1, #ret_table_[i] do
        if ret_table_[i][j].conditions then
          if check_apiid_ver_conditions(ret_table_[i][j].conditions, false) then
            tmp_[#tmp_ + 1] = ret_table_[i][j]
          end
        else
          tmp_[#tmp_ + 1] = ret_table_[i][j]
        end
      end
      if 0 < #tmp_ then
        ns_advert.server_fqa[#ns_advert.server_fqa + 1] = tmp_
      end
    end
  end
  for i = 1, #ns_advert.server_fqa do
    for j = 1, #ns_advert.server_fqa[i] do
      if ns_advert.server_fqa[i][j].q and ns_advert.server_fqa[i][j].a then
        resetLangText(ns_advert.server_fqa[i][j], "q")
        resetLangText(ns_advert.server_fqa[i][j], "a")
      end
    end
  end
  if ns_advert.server_fqa_callback then
    ns_advert.server_fqa_callback()
    ns_advert.server_fqa_callback = nil
  end
end

function ReqAdvertUserTag(callback, data, notuse_cache)
  if callback == nil then
    return
  end
  if ns_advert.user_tag ~= nil then
    local ret = {}
    ret[1] = ns_advert.user_tag
    callback(ret, data)
  elseif g_HttpMergeData.get_user_biaoqian and g_HttpMergeData.get_user_biaoqian.data and not notuse_cache then
    if type(g_HttpMergeData.get_user_biaoqian.data) == "string" then
      g_HttpMergeData.get_user_biaoqian.data = safe_string2table(g_HttpMergeData.get_user_biaoqian.data)
    end
    callback(g_HttpMergeData.get_user_biaoqian.data, data)
  else
    local function cb(ret, data)
      if not g_HttpMergeData.get_user_biaoqian then
        g_HttpMergeData.get_user_biaoqian = {}
      end
      g_HttpMergeData.get_user_biaoqian.data = ret
      g_HttpMergeData.get_user_biaoqian.time = os.time()
      callback(ret, data)
    end
    
    local url_ = g_http_root_map .. "/miniw/php_cmd?act=get_user_biaoqian" .. "&" .. http_getS1()
    ns_http.func.rpc(url_, cb, data, nil, true)
  end
end

function AdvertFrame_OnShow()
  if IsShowFguiMain() then
    standReportEvent("2", "NOTICE", "-", "view")
    if ns_advert.content_list and #ns_advert.content_list > 0 then
      local content_list = ns_advert.content_list
      for i = 1, ns_advert.label_max do
        if i <= #content_list then
          standReportEvent("2", "NOTICE", "Notice1", "view", {
            standby1 = content_list[i].id
          })
        else
          break
        end
      end
    end
  end
  if SetSlidingFrameState then
    SetSlidingFrameState(false)
  end
  if ClientCurGame:isInGame() and not getglobal("AdvertFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  ns_advert.func.updateRedDot(true)
  press_btn("AdvertSlideCell" .. ns_advert.show_index)
  getglobal("AdvertFrameContentSliderBox"):resetOffsetPos()
end

function SetAdvertRedDotReaded(v)
  ns_advert.has_show_ids = ns_advert.has_show_ids or {}
  local bNeedAdd2Cache = true
  for i = 1, #ns_advert.has_show_ids do
    if v == ns_advert.has_show_ids[i] then
      bNeedAdd2Cache = false
      break
    end
  end
  if bNeedAdd2Cache then
    table.insert(ns_advert.has_show_ids, v)
    setkv("advert_red_dot", ns_advert.has_show_ids)
  end
end

function GetAdvertRedDotReaded()
  local readed_cache = getkv("advert_red_dot") or {}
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
      setkv("advert_red_dot", readed_cache)
    end
  end
  return readed_cache
end

function AdvertFrame_OnHide()
  ns_advert.show_index = 0
  if SetSlidingFrameState then
    SetSlidingFrameState(true)
  end
  if ClientCurGame:isInGame() and not getglobal("AdvertFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function AdvertFrame_OnEvent()
end

function AdvertFrame_OnUpdate()
end

function OpenMarketActivityFrame()
  ActivityMainCtrl:Active(ActivityMainCtrl.def.type.welfare, false)
end

function OpenActivityFrame()
  ActivityMainCtrl:Active(ActivityMainCtrl.def.type.activity, false)
end

function AdvertCellBtn_OnClick(secondLabel)
  secondLabel = secondLabel or this:GetClientID()
  if not ns_advert.content_list[secondLabel] then
    return
  end
  local old_open = ns_advert.open_cell_id
  ns_advert.open_cell_id = secondLabel
  local cell_ads_id = this:GetClientUserData(ns_advert._CELL_ADS_ID_)
  getglobal("AdvertSlideCell" .. secondLabel .. "RedDot"):Hide()
  if ns_advert.open_cell_id ~= old_open then
    ns_td_exposure_click.add(1403, cell_ads_id)
  end
  ns_advert.func.updateContent(cell_ads_id, true)
  if ns_advert.content_list and ns_advert.content_list.index ~= old_ and ns_advert.content_list[ns_advert.content_list.index] and ns_advert.content_list[ns_advert.content_list.index].id then
    ns_td_exposure_click.add(1401, ns_advert.content_list[ns_advert.content_list.index].id)
  end
  for i = 1, ns_advert.label_max do
    local ui_check = getglobal("AdvertSlideCell" .. i .. "CheckedBG")
    if i == ns_advert.open_cell_id then
      ui_check:Show()
    else
      ui_check:Hide()
    end
  end
end

function AdvertBtnGoto_OnClick()
  local btn_goto_type = this:GetClientUserData(ns_advert._GOTO_BTN_TYPE_)
  local ads_id_ = this:GetClientUserData(ns_advert._CELL_ADS_ID_)
  if ads_id_ then
    ns_td_exposure_click.add(1404, ads_id_)
  end
  if btn_goto_type < 80 then
    ActivityMainCtrl:AntiActive()
  end
  global_jump_ui(btn_goto_type, this:GetClientString())
end

function AdvertPicBtn_OnClick()
  if ns_advert.content_list and ns_advert.content_list.index and ns_advert.content_list[ns_advert.content_list.index] and ns_advert.content_list[ns_advert.content_list.index].pic and ns_advert.content_list[ns_advert.content_list.index].pic.action then
    if ns_advert.content_list[ns_advert.content_list.index].id then
      ns_td_exposure_click.add(1402, ns_advert.content_list[ns_advert.content_list.index].id)
    end
    if ns_advert.content_list[ns_advert.content_list.index].pic.action < 90 then
      ActivityMainCtrl:AntiActive()
    end
    global_jump_ui(ns_advert.content_list[ns_advert.content_list.index].pic.action, ns_advert.content_list[ns_advert.content_list.index].pic.action_url, ns_advert.content_list[ns_advert.content_list.index].string_code)
  end
end

ns_advert.func = {
  updateRedDot = function(isSetReaded)
    ns_advert.has_show_ids = GetAdvertRedDotReaded()
    local show_index = 0
    for i = 1, ns_advert.label_max do
      local cell = getglobal("AdvertSlideCell" .. i)
      local bIsShow = true
      if ns_advert.content_list and i <= #ns_advert.content_list then
        for k, v in ipairs(ns_advert.has_show_ids) do
          if v == cell:GetClientUserData(ns_advert._CELL_ADS_ID_) .. "_" .. ns_advert.content_list[i].start_time then
            getglobal("AdvertSlideCell" .. i .. "RedDot"):Hide()
            bIsShow = false
            break
          end
        end
        if bIsShow then
          local start_time_ = uu.get_time_stamp(ns_advert.content_list[i].start_time)
          if ns_advert.content_list[i].red_day == -1 or 0 >= ns_advert.content_list[i].red_day then
            getglobal("AdvertSlideCell" .. i .. "RedDot"):Hide()
          elseif 0 < ns_advert.content_list[i].red_day then
            local red_day_ = ns_advert.content_list[i].red_day * 24 * 60 * 60 + start_time_
            if red_day_ < os.time() then
              getglobal("AdvertSlideCell" .. i .. "RedDot"):Hide()
            end
          end
          if show_index == 0 then
            local id = cell:GetClientUserData(ns_advert._CELL_ADS_ID_)
            if isSetReaded and ns_advert.content_list[i].no_top == -1 then
              SetAdvertRedDotReaded(id .. "_" .. ns_advert.content_list[i].start_time)
            end
            if ns_advert.content_list[i].no_top == -1 then
              show_index = i
            end
          end
        end
        cell:SetChecked(false)
        cell:Enable()
      end
    end
    if show_index == 0 then
      show_index = 1
    end
    local cell_ads_id = getglobal("AdvertSlideCell" .. show_index):GetClientUserData(ns_advert._CELL_ADS_ID_)
    ns_advert.show_index = show_index
    if show_index ~= 1 then
      ns_advert.func.updateCellPos()
    end
    return cell_ads_id
  end,
  updateContent = function(cell_ads_id, isSetChecked)
    getglobal("AdvertFrameBigPic"):Hide()
    getglobal("AdvertFramePicFrame"):Hide()
    getglobal("AdvertFrameDuration"):Hide()
    getglobal("AdvertFrameGotoBtn"):Hide()
    getglobal("AdvertFramePicBtn"):Hide()
    getglobal("AdvertFrameNoContentFrame"):Show()
    if ns_advert.content_list == nil then
      return
    end
    local old_ = ns_advert.content_list.index
    if #ns_advert.content_list > 0 then
      getglobal("AdvertFrameNoContentFrame"):Hide()
    end
    for i = 1, #ns_advert.content_list do
      local ui_cell = getglobal("AdvertSlideCell" .. i)
      if ns_advert.content_list[i].id == cell_ads_id then
        SetAdvertRedDotReaded(cell_ads_id .. "_" .. ns_advert.content_list[i].start_time)
        local plane_y = 0
        local content = ns_advert.content_list[i]
        ns_advert.content_list.index = i
        local pic_x, pic_y
        if content.pic then
          getglobal("AdvertFramePicFrame"):Show()
          getglobal("AdvertFrameBigPic"):Show()
          getglobal("AdvertFramePicBtn"):Show()
          print("xxxx:content.pic.file_name = ", content.pic.file_name)
          local new_name_ = check_http_image_jpg(content.pic.file_name)
          getglobal("AdvertFrameBigPic"):ReleaseTexture(new_name_)
          getglobal("AdvertFrameBigPic"):SetTexture(new_name_)
          pic_x = ns_advert.PIC_WIDTH
          pic_y = getglobal("AdvertFrameBigPic"):getRelHeight()
          if pic_y <= 4 then
            print("pic_y <= 4")
            getglobal("AdvertFramePicFrame"):Hide()
          end
          getglobal("AdvertFramePicFrame"):SetSize(pic_x + 10, pic_y + 10)
          getglobal("AdvertFrameBigPic"):SetSize(pic_x, pic_y)
          getglobal("AdvertFramePicBtn"):SetSize(pic_x, pic_y)
          plane_y = pic_y
        end
        local line_y = 24
        local blocks_len = {}
        if content.texts then
          local texts_num = #content.texts
          ns_advert.func.create_ui_content(texts_num)
          for j = 1, ns_advert.text_num do
            local ui_block = getglobal("AdvertFrameContentBlock" .. j)
            if j <= texts_num then
              local ui_title = getglobal("AdvertFrameContentBlock" .. j .. "Title")
              local ui_text = getglobal("AdvertFrameContentBlock" .. j .. "Text")
              local text_y = 0
              local has_title = 0 < string.len(content.texts[j].title)
              if has_title then
                ui_title:SetText(content.texts[j].title)
                ui_text:SetPoint("topleft", "AdvertFrameContentBlock" .. j .. "Title", "bottomleft", 1, 14)
                ui_title:Show()
                text_y = 38
              else
                ui_text:SetPoint("topleft", "AdvertFrameContentBlock" .. j, "topleft", 0, 0)
                ui_title:Hide()
              end
              ui_text:SetText(content.texts[j].text, 111, 145, 150)
              local lines = ui_text:GetTextLines()
              if 0 < lines then
                ui_text:SetSize(748, line_y * lines + 10)
                text_y = text_y + line_y * lines
              end
              ui_block:SetSize(746, text_y)
              table.insert(blocks_len, text_y)
              if has_title then
                plane_y = plane_y + 14 + 24
              end
              plane_y = plane_y + 14 + line_y * lines
              ui_block:Show()
            else
              ui_block:Hide()
            end
          end
        else
          for j = 1, ns_advert.text_num do
            getglobal("AdvertFrameContentBlock" .. j):Hide()
          end
        end
        if plane_y < ns_advert.CONTENT_LIMIT_HEIGHT then
          getglobal("AdvertFrameDetailSliderBoxPlane"):SetSize(758, ns_advert.CONTENT_LIMIT_HEIGHT)
        else
          getglobal("AdvertFrameDetailSliderBoxPlane"):SetSize(758, plane_y + 12)
        end
        local y = 0
        if content.pic then
          getglobal("AdvertFramePicFrame"):SetPoint("topleft", "AdvertFrameDetailSliderBoxPlane", "topleft", 0, 0)
          y = y + pic_y + 5 + 14
        end
        if 0 < #blocks_len then
          for j = 1, #blocks_len do
            getglobal("AdvertFrameContentBlock" .. j):SetPoint("topleft", "AdvertFrameDetailSliderBoxPlane", "topleft", -1, y)
            y = y + blocks_len[j] + 14
          end
        end
        getglobal("AdvertFrameDetailSliderBox"):resetOffsetPos()
        if content.duration then
          getglobal("AdvertFrameDuration"):SetText(content.duration)
          getglobal("AdvertFrameDuration"):Show()
        else
          getglobal("AdvertFrameDuration"):Hide()
        end
        local ui_goto_btn = getglobal("AdvertFrameGotoBtn")
        local goto_btn = content.goto_btn
        if goto_btn and goto_btn.can_show then
          ui_goto_btn:SetClientUserData(ns_advert._CELL_ADS_ID_, content.id)
          ui_goto_btn:SetClientUserData(ns_advert._GOTO_BTN_TYPE_, goto_btn.action)
          ui_goto_btn:SetClientString(goto_btn.url_string)
          if goto_btn.action_txt then
            getglobal("AdvertFrameGotoBtnText"):SetText(goto_btn.action_txt)
          else
            getglobal("AdvertFrameGotoBtnText"):SetText("ERROR")
          end
          ui_goto_btn:Show()
        else
          ui_goto_btn:Hide()
        end
      elseif isSetChecked then
        ui_cell:SetChecked(false)
      end
    end
  end,
  check_can_show = function(data_, name_)
    local ret_ = ns_advert.func.__check_can_show(data_, name_)
    if not ret_ then
    end
    return ret_
  end,
  __check_can_show = function(data_, name_)
    if data_ then
      if data_.start_time then
        local start_time_ = uu.get_time_stamp(data_.start_time)
        if start_time_ > os.time() then
          return false
        end
      end
      if data_.end_time then
        local end_time_ = uu.get_time_stamp(data_.end_time)
        if end_time_ < os.time() then
          return false
        end
      end
      if not ma_check_show_conditions(data_, "ad") then
        return false
      end
      return true
    end
    return false
  end,
  reverseFind = function(str, k)
    local ts = string.reverse(str)
    local i = string.find(ts, k)
    if i then
      return #str - i + 1
    end
    return nil
  end,
  trimUrlFile = function(url)
    local ret = url
    if not ret then
      return nil
    end
    local pos = string.find(ret, "?")
    if pos then
      ret = string.sub(ret, 1, pos - 1)
    end
    pos = ns_advert.func.reverseFind(ret, "/")
    if pos then
      ret = string.sub(ret, pos + 1)
    end
    return ret
  end,
  resetMAUI = function()
    ReqAdvertUserTag(function(ret)
      if ret == nil or ret[1] == nil then
        print("data is nil")
        ns_advert.user_tag = {}
      else
        ns_advert.user_tag = copy_table(ret[1])
      end
    end)
    if not ns_advert.content_list then
      ns_advert.func.cleanData()
    end
    if ns_advert.content_list and #ns_advert.content_list > 0 then
      local content_list = ns_advert.content_list
      if ns_advert.show_index == 0 then
        ns_advert.func.updateRedDot(false)
      end
      
      local function downloadPng_cb()
        if ns_advert.content_list and #ns_advert.content_list > 0 then
          local pic_y = getglobal("AdvertFrameBigPic"):getRelHeight()
          if ns_advert and ns_advert.show_index then
            local content = ns_advert.content_list[ns_advert.show_index]
            if content and content.pic then
              local cell_ads_id = getglobal("AdvertSlideCell" .. ns_advert.show_index):GetClientUserData(ns_advert._CELL_ADS_ID_)
              ns_advert.func.updateContent(cell_ads_id, false)
            end
          end
        end
      end
      
      if ns_advert.show_index ~= 0 then
        local pic = content_list[ns_advert.show_index].pic
        if pic and pic.pic_url then
          ns_http.func.downloadPng(pic.pic_url, pic.file_name, pic.check_size, nil, downloadPng_cb)
        end
      end
      for i = 1, #content_list do
        if ns_advert.show_index ~= i then
          local pic = content_list[i].pic
          if pic and pic.pic_url then
            ns_http.func.downloadPng(pic.pic_url, pic.file_name, pic.check_size, nil, downloadPng_cb)
            pic.task_id = "ok"
          end
        end
      end
      local high_ = 31
      for i = 1, ns_advert.label_max do
        if i <= #content_list then
          local title = content_list[i].title or ""
          local ui_title
          local btn_name = "AdvertSlideCell" .. i
          getglobal(btn_name):Show()
          getglobal(btn_name):SetClientUserData(ns_advert._CELL_ADS_ID_, content_list[i].id)
          high_ = high_ + ns_advert.CELL_HEIGHT
          local ui_longText = getglobal("AdvertSlideCell" .. i .. "LongText")
          ui_longText:SetText(title, 55, 54, 49)
          local lines = ui_longText:GetTextLines()
          ui_longText:Hide()
          if lines <= 1 then
            ui_title = getglobal("AdvertSlideCell" .. i .. "ShortText")
            ui_title:SetText(title)
          else
            if 2 < lines then
              getglobal("AdvertSlideCell" .. i):SetSize(224, 107)
              ns_advert.content_list[i].is_long_title = true
              high_ = high_ + 22
            end
            getglobal("SiftSlideCell" .. i .. "BtShortText"):Hide()
            ui_title = ui_longText
          end
          ui_title:Show()
          if IsShowFguiMain() then
            standReportEvent("2", "NOTICE", "Notice1", "view", {
              standby1 = content_list[i].id
            })
          end
        else
          local btn_name = "AdvertSlideCell" .. i
          getglobal(btn_name):Hide()
        end
      end
      if high_ < 536 then
        high_ = 536
      end
      getglobal("AdvertFrameContentSliderBoxPlane"):SetSize(246, high_)
    end
    ns_advert.func.updateCellPos()
  end,
  cleanData = function()
    Log("cleanData in")
    if ns_advert.server_config and #ns_advert.server_config >= 2 then
      ns_advert.content_list = {index = 0}
      local ads_raw_ = ns_advert.server_config[2]
      local ads_ = {}
      for i = 1, #ads_raw_ do
        if ns_advert.func.check_can_show(ads_raw_[i], "right") == true then
          table.insert(ads_, ads_raw_[i])
        end
      end
      if ads_ and 0 < #ads_ then
        ns_advert.open_cell_id = 0
        for i = 1, ns_advert.label_max do
          if i <= #ads_ then
            local content = {
              id = ads_[i].id
            }
            table.insert(ns_advert.content_list, content)
            content.start_time = ads_[i].start_time
            content.red_day = ads_[i].red_day or -1
            content.no_top = ads_[i].no_top or -1
            content.title = ads_[i].title
            local goto_btn = {}
            if ads_[i].action and 0 < ads_[i].action then
              goto_btn.can_show = true
              goto_btn.action = ads_[i].action
              if ads_[i].action == 99 or ads_[i].action == 98 or ads_[i].action == 94 or ads_[i].action == 31 or ads_[i].action == 469 then
                local url_ = ads_[i].action_url or ""
                goto_btn.url_string = url_
              elseif ads_[i].action == 23 or ads_[i].action_button == 25 then
                local info_ = ads_[i].action_url or ""
                goto_btn.url_string = info_
              end
            else
              goto_btn.can_show = false
            end
            local texts = {}
            if ads_[i].contents then
              for j = 1, #ads_[i].contents do
                if ads_[i].contents[j].title and ads_[i].contents[j].text then
                  table.insert(texts, ads_[i].contents[j])
                end
              end
            elseif ads_[i].content then
              local text = {
                title = "",
                text = ads_[i].content
              }
              table.insert(texts, text)
            end
            if ads_[i].action_txt then
              goto_btn.action_txt = ads_[i].action_txt
            end
            content.texts = texts
            content.duration = ads_[i].time
            content.goto_btn = goto_btn
          else
          end
        end
      end
      local pics_ = ns_advert.server_config[1]
      if pics_ and 0 < #pics_ then
        for i = 1, #pics_ do
          if ns_advert.func.check_can_show(pics_[i], "pics") == true then
            local pic_url, file_name
            if pics_[i].pic_local then
              pic_url = nil
            elseif pics_[i].pic2 then
              pic_url = pics_[i].pic2
              file_name = g_download_root .. ns_advert.func.trimUrlFile(pics_[i].pic2) .. "_"
            else
              if pics_[i].pic then
                pic_url = g_http_root .. "miniw/ma/" .. pics_[i].pic
                file_name = g_download_root .. pics_[i].pic .. "_"
              else
              end
            end
            if 3 < #file_name then
              local url_ = pics_[i].action_url or ""
              local pic = {
                pic_url = pic_url,
                file_name = file_name,
                check_size = pics_[i].check_size,
                action = pics_[i].action,
                action_url = url_
              }
              for j = 1, #ns_advert.content_list do
                if pics_[i].id == ns_advert.content_list[j].id then
                  ns_advert.content_list[j].pic = pic
                  break
                end
              end
            end
          end
        end
      end
      ns_advert.func.updateCellPos()
    end
  end,
  updateCellPos = function()
    if not ns_advert.content_list then
      return
    end
    local height = 0
    local first = ns_advert.show_index or 0
    if first ~= 0 then
      getglobal("AdvertSlideCell" .. first):SetPoint("topleft", "AdvertFrameContentSliderBoxPlane", "topleft", 9, height)
      height = height + ns_advert.CELL_HEIGHT
      if ns_advert.content_list[first] and ns_advert.content_list[first].is_long_title then
        height = height + 22
      end
    end
    for i = 1, ns_advert.label_max do
      if first ~= i then
        local btn_name = "AdvertSlideCell" .. i
        getglobal(btn_name):SetPoint("topleft", "AdvertFrameContentSliderBoxPlane", "topleft", 9, height)
        height = height + ns_advert.CELL_HEIGHT
        if ns_advert.content_list[i] and ns_advert.content_list[i].is_long_title then
          height = height + 22
        end
      end
    end
  end,
  check_pop_advert = function()
    if ns_advert.server_config and ns_advert.server_config.pop_advert then
      local data_ = ns_advert.server_config.pop_advert
      local now_ = getServerNow()
      if check_apiid_ver_conditions(data_) then
        Log("pass check_apiid_ver_conditions")
        if not ns_advert.pop_advert_data then
          ns_advert.pop_advert_data = getkv("data", "pop_ads", 101) or {t = 0, cc = 0}
        end
        if now_ - ns_advert.pop_advert_data.t >= 86400 then
          ns_advert.pop_advert_data.cc = 0
          ns_advert.pop_advert_data.t = now_
        end
        ns_advert.pop_advert_data.cc = ns_advert.pop_advert_data.cc + 1
        if ns_advert.pop_advert_data.cc <= data_.count then
          setkv("data", ns_advert.pop_advert_data, "pop_ads", 101)
          return true
        end
        Log("check_pop_advert : count enough")
      end
      return false
    end
  end,
  check_pop_advert_show = function(cb_)
    if ns_advert.pop_advert_data then
      return
    end
    ns_advert.pop_advert_data = getkv("data", "pop_ads", 101)
    if not ns_advert.pop_advert_data then
      ns_advert.pop_advert_data = {t = 0, cc = 0}
      setkv("data", ns_advert.pop_advert_data, "pop_ads", 101)
      return
    else
    end
    if not ns_advert.func.check_pop_advert() then
      return
    end
    local guideStep = GetGuideStep()
    if guideStep and 0 <= guideStep and guideStep <= 7 then
      return
    end
    if not ns_advert.content_list then
      ns_advert.func.cleanData()
    end
    ns_advert.func.updateRedDot(false)
    local pic_info_
    if ns_advert.content_list and 0 < #ns_advert.content_list and ns_advert.show_index ~= 0 then
      pic_info_ = ns_advert.content_list[ns_advert.show_index].pic
    end
    if pic_info_ then
      ns_http.func.downloadPng(pic_info_.pic_url, pic_info_.file_name, pic_info_.check_size, nil, cb_)
    elseif cb_ then
      cb_()
    end
  end,
  create_ui_content = function(num)
    if num <= ns_advert.text_num then
      return
    end
    local type_name = "Frame"
    local template_name = "AdvertContentBlockTemplate"
    local parent_name = "AdvertFrameDetailSliderBox"
    for i = ns_advert.text_num + 1, num do
      local name = "AdvertFrameContentBlock" .. i
      local text = UIFrameMgr:CreateFrameByTemplate(type_name, name, template_name, parent_name)
      getglobal(text:GetName() .. "Text"):SetSize(748, 113)
      getglobal(text:GetName() .. "Text"):resizeRect(748, 748)
      if i == 1 then
        text:SetPoint("topleft", "AdvertFramePicFrame", "bottomleft", -1, 14)
      else
        text:SetPoint("topleft", "AdvertFrameContentBlock" .. i - 1, "bottomleft", 0, 14)
      end
      if text then
        text:Hide()
      end
    end
    ns_advert.text_num = num
  end
}
