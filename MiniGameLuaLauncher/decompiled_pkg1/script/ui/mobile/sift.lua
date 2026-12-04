ns_sift = {
  CELL_HEIGHT = 99,
  CELL_INFO_HEIGHT = 260,
  PIC_WIDTH = 748,
  CONTENT_LIMIT_HEIGHT = 506,
  _GOTO_BTN_TYPE_ = 1,
  _CELL_ADS_ID_ = 1,
  open_cell_id = 1,
  first_cell_task_id = 0,
  server_config = {},
  big_pic_list = {index = 0},
  pic_loop_time = 15,
  pic_last_loop = 0,
  has_show_ids = {},
  show_index = 1,
  text_num = 0,
  server_fqa = false,
  server_fqa_callback = false,
  user_tag = nil,
  label_max = 25,
  label_colors = {
    "label_notice_red",
    "label_notice_darkorange",
    "label_notice_aqua",
    "label_notice_blue",
    "label_notice_gray",
    "label_notice_green",
    "label_notice_olive",
    "label_notice_orange1",
    "label_notice_orangered",
    "label_notice_orchid",
    "label_notice_pink",
    "label_notice_purple",
    "label_notice_radient_purple",
    "label_notice_radient_red",
    "label_notice_royalblue"
  },
  env = 0
}

function SiftFrame_OnLoad()
  this:setUpdateTime(1)
end

function ReqSiftUserTag(callback, data, notuse_cache)
  if callback == nil then
    return
  end
  if ns_sift.user_tag ~= nil then
    local ret = {}
    ret[1] = ns_sift.user_tag
    callback(ret, data)
  elseif g_HttpMergeData.get_user_biaoqian and g_HttpMergeData.get_user_biaoqian.data and not notuse_cache then
    if type(g_HttpMergeData.get_user_biaoqian.data) == "string" then
      g_HttpMergeData.get_user_biaoqian.data = safe_string2table(g_HttpMergeData.get_user_biaoqian.data)
    end
    callback(g_HttpMergeData.get_user_biaoqian.data, data)
  else
    local url_ = g_http_root_map .. "/miniw/php_cmd?act=get_user_biaoqian" .. "&" .. http_getS1()
    
    local function cb(ret, data)
      if not g_HttpMergeData.get_user_biaoqian then
        g_HttpMergeData.get_user_biaoqian = {}
      end
      g_HttpMergeData.get_user_biaoqian.data = ret
      g_HttpMergeData.get_user_biaoqian.time = os.time()
      callback(ret, data)
    end
    
    ns_http.func.rpc(url_, cb, data)
  end
end

function SiftFrame_OnShow()
  if SetSlidingFrameState then
    SetSlidingFrameState(false)
  end
  if ClientCurGame:isInGame() and not getglobal("SiftFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  ns_sift.env = 0
  ns_sift.env = GetIWorldConfig():getGameData("game_env")
  if ns_sift.show_index == 0 then
    ns_sift.show_index = 1
  end
  press_btn("SiftSlideCell" .. ns_sift.show_index .. "Bt")
  getglobal("SiftFrameContentSliderBox"):resetOffsetPos()
  if IsShowFguiMain() then
    standReportEvent("2", "NEWS", "-", "view")
  end
end

function SetSiftRedDotReaded(v)
  ns_sift.has_show_ids = ns_sift.has_show_ids or {}
  local bNeedAdd2Cache = true
  for i = 1, #ns_sift.has_show_ids do
    if v == ns_sift.has_show_ids[i] then
      bNeedAdd2Cache = false
      break
    end
  end
  if bNeedAdd2Cache then
    table.insert(ns_sift.has_show_ids, v)
    setkv("sift_red_dot", ns_sift.has_show_ids)
  end
end

function GetSiftRedDotReaded()
  local readed_cache = getkv("sift_red_dot") or {}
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
      setkv("sift_red_dot", readed_cache)
    end
  end
  return readed_cache
end

function SiftFrame_OnHide()
  ns_sift.show_index = 0
  ns_sift.open_cell_id = 0
  if SetSlidingFrameState then
    SetSlidingFrameState(true)
  end
  if ClientCurGame:isInGame() and not getglobal("SiftFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function SiftFrame_OnEvent()
end

function SiftFrame_OnUpdate()
end

function SiftFramePlayAd(AdPosition)
  local etag = string.find(AdPosition, "ad")
  if not etag then
    return
  end
  local adIndex = tonumber(string.sub(AdPosition, etag + 2))
  if adIndex then
    if IsAdUseNewLogic(adIndex) then
      local function callback(ad_info)
        local key = "shopAdNum" .. AccountManager:getUin()
        
        local maxKey = "shopAdMaxNum"
        local playAdNum = getkv(key) or 0
        local playAdMaxNum = getkv(maxKey, nil, 102) or 20
        if ad_info and ad_info.finish.count and playAdNum < ad_info.finish.count then
          playAdNum = ad_info.finish.count
          setkv(key, playAdNum)
        end
        if ad_info and ad_info.num_total and playAdMaxNum < ad_info.num_total then
          playAdMaxNum = ad_info.num_total
          setkv(maxKey, playAdMaxNum, nil, 102)
        end
        if not (playAdNum and playAdMaxNum) or not (playAdNum < playAdMaxNum) then
          ShowGameTipsWithoutFilter(GetS(32003))
          return
        end
        local adIndex = ad_data_new.getCanShowAdPosByMainId(26, true)
        if not adIndex then
          ShowGameTips(GetS(4980))
          return
        end
        local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(adIndex)
        if not curWatchADType then
          ShowGameTipsWithoutFilter(GetS(32002))
          Log("SiftFramePlayAd failed")
          return
        end
        Log("SiftFramePlayAd success : curWatchADType" .. curWatchADType .. "adpos" .. adIndex)
        
        local function adPlayFinish2()
          GetInst("AdService"):Ad_Finish(adIndex, function(ad_info)
            setkv(key, playAdNum + 1)
            setkv(maxKey, playAdMaxNum, nil, 102)
            local adPlatform = {platform_id = id}
            threadpool:work(function()
              AccountManager:ad_finish(adIndex, adPlatform)
            end)
            local adType = 1
            if adIndex == 14 then
              adType = 2
            elseif adIndex == 16 then
              adType = 6
            end
            statisticsGameEventNew(1302, id, 48, "", "", "", GetCurrentCSRoomId(), adType)
          end)
        end
        
        statisticsGameEventNew(1301, id, 48, "", "", "", GetCurrentCSRoomId())
        GetInst("AdService"):Ad_StartPlay(adIndex, function()
          ad_data_new.curADCallBack = adPlayFinish2
          local isSuccess = Advertisement:request(curWatchADType, id or 0, adIndex)
        end)
      end
      
      GetInst("AdService"):GetAdInfo(adIndex, callback)
    else
      local key = "shopAdNum" .. AccountManager:getUin()
      local maxKey = "shopAdMaxNum"
      local playAdNum = getkv(key) or 0
      local playAdMaxNum = getkv(maxKey, nil, 102) or 20
      local ad_info = AccountManager:ad_position_info(adIndex)
      if ad_info and ad_info.finish.count and playAdNum < ad_info.finish.count then
        playAdNum = ad_info.finish.count
        setkv(key, playAdNum)
      end
      if ad_info and ad_info.num_total and playAdMaxNum < ad_info.num_total then
        playAdMaxNum = ad_info.num_total
        setkv(maxKey, playAdMaxNum, nil, 102)
      end
      if not (playAdNum and playAdMaxNum) or not (playAdNum < playAdMaxNum) then
        ShowGameTipsWithoutFilter(GetS(32003))
        return
      end
      local t_adPosList = {
        {pos = 26, trigger_priority = 999999999},
        {pos = 16, trigger_priority = 999999999},
        {pos = 14, trigger_priority = 999999999}
      }
      local adIndex = t_ad_data.getCanShowAdPosByList(t_adPosList, true)
      if not adIndex then
        ShowGameTips(GetS(4980))
        return
      end
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(adIndex)
      if not curWatchADType then
        ShowGameTipsWithoutFilter(GetS(32002))
        Log("SiftFramePlayAd failed")
        return
      end
      Log("SiftFramePlayAd success : curWatchADType" .. curWatchADType .. "adpos" .. adIndex)
      
      local function adPlayFinish2()
        setkv(key, playAdNum + 1)
        setkv(maxKey, playAdMaxNum, nil, 102)
        local adPlatform = {platform_id = id}
        threadpool:work(function()
          AccountManager:ad_finish(adIndex, adPlatform)
        end)
        local adType = 1
        if adIndex == 14 then
          adType = 2
        elseif adIndex == 16 then
          adType = 6
        end
        statisticsGameEventNew(1302, id, 48, "", "", "", GetCurrentCSRoomId(), adType)
      end
      
      statisticsGameEventNew(1301, id, 48, "", "", "", GetCurrentCSRoomId())
      t_ad_data.curADCallBack = adPlayFinish2
      local isSuccess = Advertisement:request(curWatchADType, id or 0, adIndex)
    end
  end
end

function OpenMarketActivityFrame()
  ActivityMainCtrl:Active(ActivityMainCtrl.def.type.welfare, false)
end

function OpenActivityFrame()
  ActivityMainCtrl:Active(ActivityMainCtrl.def.type.activity, false)
end

function SiftCellBtn_OnClick(isJump)
  local old_open = ns_sift.open_cell_id
  if not isJump then
    ns_sift.open_cell_id = this:GetParentFrame():GetClientID()
    getglobal("SiftSlideCell" .. this:GetParentFrame():GetClientID() .. "BtRedDot"):Hide()
  end
  if not CanViewNoticeFineNotice or not CanViewNoticeFineNotice.fineCfg then
    print(">\230\180\187\229\138\168-\231\178\190\233\128\137 CanViewNoticeFineNotice.fineCfg \228\184\141\229\173\152\229\156\168")
    return
  end
  if #CanViewNoticeFineNotice.fineCfg < ns_sift.open_cell_id then
    print(">\230\180\187\229\138\168-\231\178\190\233\128\137 \230\149\176\230\141\174\230\156\137\233\151\174\233\162\152", ns_sift.content_list, ns_sift.open_cell_id)
    return
  end
  if ns_sift.open_cell_id ~= old_open then
    local content = CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id]
    if IsShowFguiMain() then
      standReportEvent("2", "NEWS", "SecondTab", "click", {
        standby1 = content.id or 0,
        standby2 = content.title or "null"
      })
      standReportEvent("2", "NEWS", "NewsPic", "view", {
        standby1 = content.id or 0,
        standby2 = content.title or "null"
      })
      standReportEvent("2", "NEWS", "GoButton", "view", {
        standby1 = content.id or 0,
        standby2 = content.title or "null"
      })
    else
      statisticsGameEventNew(1702, content.id, content.tag_txt, get_game_lang())
      standReportEvent("21", "FEATURED_CONTENT", "ActivityPit", "click", {
        slot = ns_sift.open_cell_id,
        cid = content.id,
        ctype = 2
      })
      standReportEvent("21", "FEATURED_CONTENT", "ActivityDisplay", "view", {
        cid = content.id,
        ctype = 2
      })
      standReportEvent("21", "FEATURED_CONTENT", "ActivityButton", "view", {
        cid = content.id,
        ctype = 2
      })
    end
    local extra_id = content.id
    local extra_id_type = "feature"
    standReportEvent("21", "FEATURED_CONTENT", "ActivityPit", "click", {extra_id = extra_id, extra_id_type = extra_id_type})
  end
  ns_sift.func.updateContent(CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id].id, true)
  if ns_sift.open_cell_id ~= old_open then
    local content = CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id]
    statisticsGameEventNew(1703, content.id, "", get_game_lang())
  end
  for i = 1, ns_sift.label_max do
    local ui_check = getglobal("SiftSlideCell" .. i .. "BtCheckedBG")
    if i == ns_sift.open_cell_id then
      ui_check:Show()
    else
      ui_check:Hide()
    end
  end
  ns_sift.func.updateRedDot(true)
  getglobal("SiftFrame"):SetClientID(ns_sift.open_cell_id)
  local content = getglobal("SiftFrameGotoBtn"):IsShown() and ns_sift.open_cell_id ~= old_open and CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id] and CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id]
end

function SiftBtnGoto_OnClick()
  if not CanViewNoticeFineNotice.fineCfg or #CanViewNoticeFineNotice.fineCfg < ns_sift.open_cell_id then
    return
  end
  ns_sift.open_cell_id = getglobal("SiftFrame"):GetClientID()
  if ns_sift.open_cell_id == 0 then
    ns_sift.open_cell_id = 1
  end
  MiniLog("open_cell_id is ", ns_sift.open_cell_id)
  local content = CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id]
  local extra_id = content.id
  local extra_id_type = "feature"
  local act_id = content.properties.jump.buttonLinkCode
  standReportEvent("21", "FEATURED_CONTENT", "ActivityButton", "click", {
    extra_id = extra_id,
    extra_id_type = extra_id_type,
    act_id = act_id
  })
  local btn_goto_type = content.properties.jump.buttonLinkCode
  local ads_id_ = content.id
  if ads_id_ then
    statisticsGameEventNew(1705, ads_id_, CanViewNotice:GetGotoTxt(content))
  end
  if btn_goto_type < 80 then
    ActivityMainCtrl:AntiActive()
  end
  if get_game_env() >= 10 and btn_goto_type == 300 then
    ActivityMainCtrl:AntiActive()
  end
  if get_game_env() >= 10 and 1000 <= btn_goto_type then
    ActivityMainCtrl:AntiActive()
  end
  local jumpUrl = content.properties.jump.buttonLinkUrl
  local newJumpUrl = GetInst("MutualParamsMgr"):ConvertUrl(jumpUrl) or jumpUrl
  print("[MiniMutualParams]\231\178\190\233\128\137H5\232\183\179\232\189\172 jumpUrl=", jumpUrl)
  print("[MiniMutualParams]\231\178\190\233\128\137H5\232\183\179\232\189\172 newJumpUrl=", newJumpUrl)
  global_jump_ui(btn_goto_type, newJumpUrl)
end

function SiftPicBtn_OnClick()
  if not CanViewNoticeFineNotice.fineCfg or #CanViewNoticeFineNotice.fineCfg < ns_sift.open_cell_id then
    return
  end
  ns_sift.open_cell_id = getglobal("SiftFrame"):GetClientID()
  if ns_sift.open_cell_id == 0 then
    ns_sift.open_cell_id = 1
  end
  local content = CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id]
  if not content then
    return
  end
  statisticsGameEventNew(1704, content.id, CanViewNotice:GetGotoTxt(content))
  local extra_id = content.id
  local extra_id_type = "feature"
  local act_id = content.properties.jump.imageLinkCode
  standReportEvent("21", "FEATURED_CONTENT", "ActivityDisplay", "click", {
    extra_id = extra_id,
    extra_id_type = extra_id_type,
    act_id = act_id
  })
  local btn_goto_type = content.properties.jump.imageLinkCode
  if btn_goto_type < 80 then
    ActivityMainCtrl:AntiActive()
  end
  if get_game_env() >= 10 and btn_goto_type == 300 then
    ActivityMainCtrl:AntiActive()
  end
  if get_game_env() >= 10 and 1000 <= btn_goto_type then
    ActivityMainCtrl:AntiActive()
  end
  global_jump_ui(btn_goto_type, content.properties.jump.imageLinkUrl)
end

ns_sift.func = {
  updateRedDot = function(isSetReaded)
    ns_sift.has_show_ids = GetSiftRedDotReaded()
    local show_index = 0
    local haveNotReaded = false
    for i = 1, ns_sift.label_max do
      local cell = getglobal("SiftSlideCell" .. i)
      local cellBt = getglobal("SiftSlideCell" .. i .. "Bt")
      local bIsShow = true
      if CanViewNoticeFineNotice.fineCfg and i <= #CanViewNoticeFineNotice.fineCfg then
        for k, v in ipairs(ns_sift.has_show_ids) do
          if v == CanViewNoticeFineNotice.fineCfg[i].id .. "_" .. CanViewNoticeFineNotice.fineCfg[i].basicCondition.startTimestamp then
            getglobal("SiftSlideCell" .. i .. "BtRedDot"):Hide()
            bIsShow = false
            break
          end
        end
        if bIsShow then
          if show_index == 0 then
            local id = CanViewNoticeFineNotice.fineCfg[i].id
            if isSetReaded then
              SetSiftRedDotReaded(id .. "_" .. CanViewNoticeFineNotice.fineCfg[i].basicCondition.startTimestamp)
            end
            show_index = i
          elseif bIsShow == true then
            haveNotReaded = bIsShow
          end
        end
        cellBt:SetChecked(false)
        cellBt:Enable()
      end
    end
    ns_sift.unRead = {}
    if haveNotReaded == true then
      ns_sift.unRead = {k = 1}
      getglobal("ActivityMainFrameTypeBtn4RedTag"):Show()
    else
      getglobal("ActivityMainFrameTypeBtn4RedTag"):Hide()
    end
    ActivityMainCtrl:CheckRedTagForSift()
    if show_index == 0 then
      show_index = 1
    end
    local cell_ads_id = getglobal("SiftSlideCell" .. show_index):GetClientUserData(ns_sift._CELL_ADS_ID_)
    ns_sift.show_index = show_index
    if show_index ~= 1 and not getglobal("SiftFrame"):IsShown() then
      ns_sift.func.updateCellPos()
    end
    return cell_ads_id
  end,
  updateContent = function(cell_ads_id, isSetChecked)
    MiniLog("updateContent start")
    getglobal("SiftFrameBigPic"):Hide()
    getglobal("SiftFramePicFrame"):Hide()
    getglobal("SiftFrameDuration"):Hide()
    getglobal("SiftFrameGotoBtn"):Hide()
    getglobal("SiftFramePicBtn"):Hide()
    local contentList = CanViewNoticeFineNotice.fineCfg
    if contentList == nil then
      return
    end
    for i = 1, #contentList do
      local ui_cell = getglobal("SiftSlideCell" .. i)
      local ui_cellBt = getglobal("SiftSlideCell" .. i .. "Bt")
      local ui_cellLabel = getglobal("SiftSlideCell" .. i .. "Label")
      local ui_cellBtLabelBg = getglobal("SiftSlideCell" .. i .. "LabelBg")
      local ui_cellBtLabelText = getglobal("SiftSlideCell" .. i .. "LabelText")
      if contentList[i].id == cell_ads_id then
        local plane_y = 0
        local content = contentList[i]
        contentList.index = i
        local pic_x, pic_y
        local picUrl = CanViewNotice:GetImgUrl(contentList[i])
        local picPath = g_download_root .. ns_advert.func.trimUrlFile(picUrl) .. "_"
        MiniLog("set pic is", picPath)
        getglobal("SiftFramePicFrame"):Show()
        getglobal("SiftFrameBigPic"):Show()
        getglobal("SiftFramePicBtn"):Show()
        getglobal("SiftFrameBigPic"):ReleaseTexture(picPath)
        getglobal("SiftFrameBigPic"):SetTexture(picPath)
        pic_x = ns_sift.PIC_WIDTH
        pic_y = getglobal("SiftFrameBigPic"):getRelHeight()
        if pic_y <= 4 then
          print("pic_y <= 4")
          getglobal("SiftFramePicFrame"):Hide()
        end
        getglobal("SiftFramePicFrame"):SetSize(pic_x + 10, pic_y + 10)
        getglobal("SiftFrameBigPic"):SetSize(pic_x, pic_y)
        getglobal("SiftFramePicBtn"):SetSize(pic_x, pic_y)
        plane_y = pic_y
        local line_y = 24
        local blocks_len = {}
        ns_sift.func.create_ui_content(1)
        local ui_block = getglobal("SiftFrameContentBlock" .. 1)
        local ui_title = getglobal("SiftFrameContentBlock" .. 1 .. "Title")
        local ui_text = getglobal("SiftFrameContentBlock" .. 1 .. "Text")
        local text_y = 0
        local titleTxt = ""
        local has_title = 0 < string.len(titleTxt)
        if has_title then
          ui_title:SetText(titleTxt)
          ui_text:SetPoint("topleft", "SiftFrameContentBlock" .. 1 .. "Title", "bottomleft", 1, 14)
          ui_title:Show()
          text_y = 38
        else
          ui_text:SetPoint("topleft", "SiftFrameContentBlock" .. 1, "topleft", 0, 0)
          ui_title:Hide()
        end
        local contentTxt = CanViewNotice:GetContent(content)
        ui_text:SetText(contentTxt, 111, 145, 150)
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
        if plane_y < ns_sift.CONTENT_LIMIT_HEIGHT then
          getglobal("SiftFrameDetailSliderBoxPlane"):SetSize(758, ns_sift.CONTENT_LIMIT_HEIGHT)
        else
          getglobal("SiftFrameDetailSliderBoxPlane"):SetSize(758, plane_y + 12 + 16)
        end
        local y = 0
        getglobal("SiftFramePicFrame"):SetPoint("topleft", "SiftFrameDetailSliderBoxPlane", "topleft", 0, 0)
        y = y + pic_y + 5 + 14
        if 0 < #blocks_len then
          for j = 1, #blocks_len do
            getglobal("SiftFrameContentBlock" .. j):SetPoint("topleft", "SiftFrameDetailSliderBoxPlane", "topleft", -1, y)
            y = y + blocks_len[j] + 14
          end
        end
        getglobal("SiftFrameDetailSliderBox"):resetOffsetPos()
        local activityTime = CanViewNotice:GetTimeTxt(content)
        getglobal("SiftFrameDuration"):SetText(activityTime)
        getglobal("SiftFrameDuration"):Show()
        local ui_goto_btn = getglobal("SiftFrameGotoBtn")
        local btnTxt = CanViewNotice:GetGotoTxt(content)
        if btnTxt then
          getglobal("SiftFrameGotoBtnText"):SetText(btnTxt)
        else
          getglobal("SiftFrameGotoBtnText"):SetText("ERROR")
        end
        ui_goto_btn:Show()
      elseif isSetChecked then
        ui_cellBt:SetChecked(false)
      end
    end
  end,
  check_can_show = function(data_, name_)
    local ret_ = ns_sift.func.__check_can_show(data_, name_)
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
      if data_.action_url and string.len(data_.action_url) < 10 and data_.action_button ~= 469 then
        local adtag = string.find(data_.action_url, "ad")
        if adtag then
          local advertCfg = GetInst("ShopConfig"):GetCfgByKey("advertCfg")
          return advertCfg and advertCfg.advert and advertCfg.advert == 1
        else
          return false
        end
      end
      if data_.action_button == 39 then
        local isnovice, isWelfare = MiniLobby_IsNoviceWelfare()
        print("MiniLobby_IsNoviceWelfare", isnovice, isWelfare)
        return isWelfare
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
    local pos = string.find(ret, "?")
    if pos then
      ret = string.sub(ret, 1, pos - 1)
    end
    pos = ns_sift.func.reverseFind(ret, "/")
    if pos then
      ret = string.sub(ret, pos + 1)
    end
    return ret
  end,
  resetMAUI = function()
    if CanViewNoticeFineNotice.fineCfg and #CanViewNoticeFineNotice.fineCfg > 0 then
      local content_list = CanViewNoticeFineNotice.fineCfg
      
      local function downloadPng_cb()
        MiniLog("fine notice downloadPng_cb")
        if CanViewNoticeFineNotice.fineCfg and #CanViewNoticeFineNotice.fineCfg > 0 then
          MiniLog("oepn cell id is", ns_sift.open_cell_id)
          if ns_sift and ns_sift.open_cell_id then
            local content = CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id]
            MiniLog("set content start")
            if not content then
              return
            end
            ns_sift.func.updateContent(content.id, false)
          end
        end
      end
      
      for i = 1, #content_list do
        local picUrl = CanViewNotice:GetImgUrl(content_list[i])
        local picPath = g_download_root .. ns_advert.func.trimUrlFile(picUrl) .. "_"
        MiniLog("Download img path ", picPath)
        ns_http.func.downloadPng(picUrl, picPath, nil, nil, downloadPng_cb)
      end
      local high_ = 31
      for i = 1, ns_sift.label_max do
        if i <= #content_list then
          local title = CanViewNotice:GetTitle(content_list[i]) or ""
          local ui_title
          local btn_name = "SiftSlideCell" .. i
          getglobal(btn_name):Show()
          getglobal(btn_name):SetClientUserData(ns_sift._CELL_ADS_ID_, content_list[i].id)
          high_ = high_ + ns_sift.CELL_HEIGHT
          local ui_longText = getglobal("SiftSlideCell" .. i .. "BtLongText")
          ui_longText:SetText(title, 55, 54, 49)
          local lines = ui_longText:GetTextLines()
          ui_longText:Hide()
          if lines <= 1 then
            ui_title = getglobal("SiftSlideCell" .. i .. "BtShortText")
            ui_title:SetText(title)
          else
            if 2 < lines then
              getglobal("SiftSlideCell" .. i):SetSize(224, 107)
              high_ = high_ + 22
            end
            getglobal("SiftSlideCell" .. i .. "BtShortText"):Hide()
            ui_title = ui_longText
          end
          ui_title:Show()
          local content = content_list[i]
          local ui_cellLabel = getglobal("SiftSlideCell" .. i .. "Label")
          local ui_cellBtLabelBg = getglobal("SiftSlideCell" .. i .. "LabelBg")
          local ui_cellBtLabelText = getglobal("SiftSlideCell" .. i .. "LabelText")
          ui_cellLabel:Hide()
          if IsShowFguiMain() then
            standReportEvent("2", "NEWS", "SecondTab", "view", {
              standby1 = content_list[i].id or 0,
              standby2 = content_list[i].title or "null"
            })
          end
        else
          local btn_name = "SiftSlideCell" .. i
          getglobal(btn_name):Hide()
        end
      end
      if high_ < ns_sift.CONTENT_LIMIT_HEIGHT then
        high_ = ns_sift.CONTENT_LIMIT_HEIGHT
      end
      getglobal("SiftFrameContentSliderBoxPlane"):SetSize(246, high_)
    end
    MiniLog("invoke update cell pos ")
    ns_sift.func.updateCellPos()
  end,
  cleanData = function()
  end,
  updateCellPos = function()
    if CanViewNoticeFineNotice.fineCfg and #CanViewNoticeFineNotice.fineCfg > 0 then
    else
      return
    end
    local height = 16
    local first = ns_sift.show_index or 0
    if first ~= 0 then
      getglobal("SiftSlideCell" .. first):SetPoint("topleft", "SiftFrameContentSliderBoxPlane", "topleft", 9, height)
      height = height + ns_sift.CELL_HEIGHT
    end
    for i = 1, ns_sift.label_max do
      if first ~= i then
        local btn_name = "SiftSlideCell" .. i
        getglobal(btn_name):SetPoint("topleft", "SiftFrameContentSliderBoxPlane", "topleft", 9, height)
        height = height + ns_sift.CELL_HEIGHT
      end
    end
  end,
  check_pop_advert = function()
    if CanViewNoticeFineNotice and CanViewNoticeFineNotice.fineCfg then
      local canPop = CanViewNoticeFineNotice:getCanPop()
      if not canPop then
        return false
      end
      local now_ = getServerNow()
      MiniLog("check pop time ", table2json(ns_sift.pop_advert_data))
      if not ns_sift.pop_advert_data then
        ns_sift.pop_advert_data = getkv("data", "pop_ads", 101) or {t = 0, cc = 0}
      end
      if now_ - ns_sift.pop_advert_data.t >= 86400 then
        ns_sift.pop_advert_data.cc = 0
        ns_sift.pop_advert_data.t = now_
        return true
      end
      return false
    end
  end,
  check_pop_advert_show = function(cb_)
    if ns_sift.pop_advert_data then
      return
    end
    ns_sift.pop_advert_data = getkv("data", "pop_ads", 101)
    if not ns_sift.pop_advert_data then
      ns_sift.pop_advert_data = {t = 0, cc = 0}
      setkv("data", ns_sift.pop_advert_data, "pop_ads", 101)
      return
    else
    end
    if not ns_sift.func.check_pop_advert() then
      return
    end
    local guideStep = GetGuideStep()
    if guideStep and 0 <= guideStep and guideStep <= 7 then
      return
    end
    ns_sift.func.updateRedDot(false)
    if cb_ then
      cb_()
    end
  end,
  create_ui_content = function(num)
    if num <= ns_sift.text_num then
      return
    end
    local type_name = "Frame"
    local template_name = "SiftContentBlockTemplate"
    local parent_name = "SiftFrameDetailSliderBox"
    for i = ns_sift.text_num + 1, num do
      local name = "SiftFrameContentBlock" .. i
      local text = UIFrameMgr:CreateFrameByTemplate(type_name, name, template_name, parent_name)
      getglobal(text:GetName() .. "Text"):SetSize(748, 113)
      getglobal(text:GetName() .. "Text"):resizeRect(748, 748)
      if i == 1 then
        text:SetPoint("topleft", "SiftFramePicFrame", "bottomleft", -1, 14)
      else
        text:SetPoint("topleft", "SiftFrameContentBlock" .. i - 1, "bottomleft", 0, 14)
      end
      if text then
        text:Hide()
      end
    end
    ns_sift.text_num = num
  end
}
