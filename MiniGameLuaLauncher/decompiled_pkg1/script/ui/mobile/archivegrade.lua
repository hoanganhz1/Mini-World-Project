local Grade_Level = 0
local CommentText = ""
local Push_Up_Max = 10
local Push_Up_Count = 0
IsCommended = true
IsCommenFinish = false
local ns_commented_cache = {}

function RequestCheckMapsComment(owid)
  local ret_, wid_ = check_wid2(owid)
  if ret_ then
    if ns_commented_cache[wid_] then
      Log("find commented cache for " .. wid_)
      getglobal("ArchiveGradeBtn"):Hide()
      getglobal("ArchiveGradeFinishBtn"):Show()
      IsCommended = true
      IsCommenFinish = true
      return
    else
      ns_commented_cache.now_wid = wid_
    end
    local url = mapservice.getserver() .. "/miniw/map/?act=is_map_commented"
    url = url .. "&fn=w" .. wid_
    local stat = getExpert().stat
    url = url .. "&push_stat=" .. stat
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespCheckMapsComment, nil, nil, true)
  end
end

function RespCheckMapsComment(t_ret)
  if type(t_ret) ~= "table" then
    return
  end
  if t_ret.ret == 0 then
    if 0 < t_ret.star then
      getglobal("ArchiveGradeBtn"):Hide()
      getglobal("ArchiveGradeFinishBtn"):Show()
      IsCommended = true
      IsCommenFinish = true
      if ns_commented_cache.now_wid then
        ns_commented_cache[ns_commented_cache.now_wid] = 1
      end
    else
      IsCommenFinish = false
      if IsInHomeLandMap and IsInHomeLandMap() then
        getglobal("ArchiveGradeBtn"):Hide()
        IsCommended = true
      else
        standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "Grade", "view")
        IsCommended = false
      end
    end
    CheckArchiveGradeShow()
    Push_Up_Max = t_ret.puch_up_max
    Push_Up_Count = t_ret.push_up_count
  end
end

function CheckArchiveGradeShow()
  if IsCommended then
    getglobal("ArchiveGradeBtn"):Hide()
  else
    getglobal("ArchiveGradeBtn"):Show()
    standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "Grade", "view")
  end
  if IsCommenFinish then
    getglobal("ArchiveGradeFinishBtn"):Show()
  else
    getglobal("ArchiveGradeFinishBtn"):Hide()
  end
end

function GradeBtnTemplate_OnClick()
  Grade_Level = this:GetClientID()
  SetArvhiveGrade()
end

function ArchiveGradeFrameReportBtn_OnClick()
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc == nil then
    return
  end
  SetReportOptionFrame("map", wdesc.realowneruin, wdesc.realNickName, wdesc.fromowid)
end

function ArchiveGradeFrameCloseBtn_OnClick()
  getglobal("ArchiveGradeFrame"):Hide()
end

function ArchiveGradeFrameLeaveBtn_OnClick()
  getglobal("ArchiveGradeFrame"):Hide()
  GoToMainMenu()
end

function ArchiveGradeFrameLikeBtn_OnClick()
  if getglobal("ArchiveGradeFrameLikeBtnTick"):IsShown() then
    getglobal("ArchiveGradeFrameLikeBtnTick"):Hide()
  else
    if Push_Up_Count >= Push_Up_Max then
      if getExpert().stat == 2 then
        ShowGameTips(GetS(1298), 3)
      else
        ShowGameTips(GetS(1297), 3)
      end
      return
    end
    getglobal("ArchiveGradeFrameLikeBtnTick"):Show()
  end
end

function ArchiveGradeFrame_OnLoad()
  for i = 1, 5 do
    local grade = getglobal("ArchiveGradeFrameGrade" .. i)
    grade:SetPoint("left", "ArchiveGradeFrameGradeText", "right", (i - 1) * 68 + 23, -7)
  end
end

function ArchiveGradeFrame_OnShow()
  ArchiveGradeFrameInit()
  if not getglobal("ArchiveGradeFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function ArchiveGradeFrameInit()
  Grade_Level = 0
  SetArvhiveGrade()
  CommentText = ""
  getglobal("ArchiveGradeFrameCommentRich"):Show()
  getglobal("ArchiveGradeFrameCommentEdit"):Clear()
  getglobal("ArchiveGradeFrameLikeBtnTick"):Hide()
  if getExpert().stat == 2 then
    getglobal("ArchiveGradeFrameLikeBtnName"):SetText(GetS(21795))
  else
    getglobal("ArchiveGradeFrameLikeBtnName"):SetText(GetS(21794))
  end
  getglobal("ArchiveGradeFrameCommentRich"):SetText(GetS(767) .. "#r#n" .. GetS(10647), 83, 95, 97)
  getglobal("ArchiveGradeFrameRewardBtn"):Hide()
  getglobal("ArchiveGradeFrameRewardedNumIcon"):Hide()
  getglobal("ArchiveGradeFrameRewardedNumNum"):Hide()
  local wdesc = AccountManager:getCurWorldDesc()
  if MapRewardClass:IsOpen() and wdesc and wdesc.fromowid then
    local rs = MapRewardClass:GetRewardState(wdesc.fromowid)
    if rs == 1 then
      getglobal("ArchiveGradeFrameRewardBtn"):Hide()
      getglobal("ArchiveGradeFrameRewardedTex"):Show()
      getglobal("ArchiveGradeFrameRewardedTxt"):Show()
    elseif rs == 0 then
      getglobal("ArchiveGradeFrameRewardBtn"):Show()
      getglobal("ArchiveGradeFrameRewardedTex"):Hide()
      getglobal("ArchiveGradeFrameRewardedTxt"):Hide()
    else
      getglobal("ArchiveGradeFrameRewardBtn"):Hide()
      getglobal("ArchiveGradeFrameRewardedTex"):Hide()
      getglobal("ArchiveGradeFrameRewardedTxt"):Hide()
    end
    local renicon = getglobal("ArchiveGradeFrameRewardedNumIcon")
    local renNum = getglobal("ArchiveGradeFrameRewardedNumNum")
    local score = MapRewardClass:GetMapTotlaScore()
    if score and 0 <= tonumber(score) then
      renicon:Show()
      renNum:Show()
      renNum:SetText(score)
    else
      renicon:Hide()
      renNum:Hide()
    end
  else
    getglobal("ArchiveGradeFrameRewardBtn"):Hide()
    getglobal("ArchiveGradeFrameRewardedTex"):Hide()
    getglobal("ArchiveGradeFrameRewardedTxt"):Hide()
    getglobal("ArchiveGradeFrameRewardedNumIcon"):Hide()
    getglobal("ArchiveGradeFrameRewardedNumNum"):Hide()
  end
end

function ArchiveGradeFrame_OnHide()
  if not getglobal("ArchiveGradeFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function SetArvhiveGrade()
  for i = 1, 5 do
    local check = getglobal("ArchiveGradeFrameGrade" .. i .. "Checked")
    if i <= Grade_Level then
      check:Show()
    else
      check:Hide()
    end
  end
end

function ArchiveGradeFrameCommentEdit_OnFocusGained()
  getglobal("ArchiveGradeFrameCommentRich"):Hide()
end

function ArchiveGradeFrameCommentEdit_OnFocusLost()
  local text = ReplaceFilterString(this:GetText())
  this:SetText(text)
  if text ~= "" then
    getglobal("ArchiveGradeFrameCommentRich"):Hide()
    local len = string.len(text)
    if 330 < len then
      text = string.sub(text, 1, 330) .. "..."
      this:SetText(text)
    end
  else
    getglobal("ArchiveGradeFrameCommentRich"):Show()
  end
end

function ArchiveGradeFrameConfirmBtn_OnClick()
  if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.RSET_MAPNAME) then
  else
    return
  end
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.MAP_COMMENT, ArchiveGradeFrameConfirmBtn_OnClick) then
    return
  end
  if ns_data.IsGameFunctionProhibited("mc", 10583, 10584) then
    return
  end
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc == nil then
    return
  end
  local text = getglobal("ArchiveGradeFrameCommentEdit"):GetText()
  if true == ArchiveGradeFrame_CheckComment(text) then
    Log("LLXXXX")
    return
  end
  local verify = BreakLawMapControl:VerifyMapID(wdesc.fromowid)
  if verify == 1 then
    ShowGameTipsWithoutFilter(GetS(10570), 3)
    return
  elseif verify == 2 then
    ShowGameTipsWithoutFilter(GetS(10570), 3)
    return
  end
  RequestOwCommentHttp(wdesc.fromowid, text)
  if getglobal("ArchiveGradeFrameGrade5Checked"):IsShown() then
    TamedAnimal_RequestReview = 0
  end
end

function ArchiveGradeFrame_CheckComment(coment)
  Log("ArchiveGradeFrame_CheckComment")
  Log("coment = " .. coment)
  local formatString = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
  local cChar = ""
  local cRep = ""
  for i = 1, #formatString do
    cChar = string.sub(formatString, i, i)
    cRep = "#" .. cChar
    if string.find(coment, cRep) then
      MessageBox(4, GetS(6364))
      return true
    end
  end
  return false
end

local lastCommentTime = 0

function RequestOwCommentHttp(owid, text)
  if Grade_Level <= 0 then
    ShowGameTips(GetS(1295), 3)
    return
  end
  local pushUP
  if getglobal("ArchiveGradeFrameLikeBtnTick"):IsShown() then
    pushUP = getExpert().stat == 2 and 3 or 1
  end
  if getExpert().stat == 2 and pushUP == 3 and (text == nil or #text < 72) then
    ShowGameTips(GetS(1296), 3)
    return
  end
  local time = os.time()
  if time - lastCommentTime <= 1 then
    return
  else
    lastCommentTime = time
  end
  ns_commented_cache.now_wid = tonumber(owid) or 0
  local url = mapservice.getserver() .. "/miniw/map/?act=set_map_comment"
  url = url .. "&fn=w" .. owid
  url = url .. "&nickname=" .. gFunc_urlEscape(AccountManager:getNickName())
  url = url .. "&star=" .. Grade_Level
  url = url .. "&uin_icon=" .. GetHeadIconIndex()
  url = url .. "&msg=" .. gFunc_urlEscape(text)
  if pushUP then
    url = url .. "&push_up=" .. pushUP
  end
  local all_txt_ = (AccountManager:getNickName() or "") .. "_" .. (text or "")
  url = url .. "&" .. http_getRealNameMobileSum(all_txt_)
  local stat = getExpert().stat
  url = url .. "&push_stat=" .. stat
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, RespCommentMaps, nil, nil, true)
  ShowLoadLoopFrame(true, "file:archivegrade -- func:RequestOwCommentHttp")
end

function RespCommentMaps(ret)
  if getglobal("LoadLoopFrame"):IsShown() then
    ShowLoadLoopFrame(false)
  end
  if type(ret) ~= "table" then
    ShowGameTips(GetS(768), 3)
    return
  end
  if ret.ret == 0 then
    if ret.open_svr and ret.open_svr == 3 then
      ShowGameTipsWithoutFilter(GetS(10659), 3)
    elseif IsOverseasVer() or isAbroadEvn() then
      ShowGameTips(GetS(20667), 3)
    else
      ShowGameTips(GetS(20665), 3)
    end
    StatisticsTools:gameEvent("Like")
    getglobal("ArchiveGradeFrame"):Hide()
    getglobal("ArchiveGradeBtn"):Hide()
    getglobal("ArchiveGradeFinishBtn"):Show()
    IsCommended = true
    if ns_commented_cache.now_wid then
      ns_commented_cache[ns_commented_cache.now_wid] = 1
    end
  elseif ret.ret == 8 then
    ShowGameTips(GetS(3867), 3)
  elseif ret.ret == 9 then
    ShowGameTips(GetS(3868), 3)
  elseif ret.ret == 11 then
    if ret_.flag == "00" then
      ShowGameTipsWithoutFilter(GetS(22037), 3)
    elseif ret_.flag == "01" then
      ShowGameTipsWithoutFilter(GetS(10643), 3)
    elseif ret_.flag == "10" then
      ShowGameTipsWithoutFilter(GetS(100218), 3)
    end
  elseif ret.ret == 12 then
    ShowGameTips(GetS(121), 3)
  else
    ShowGameTips(GetS(768), 3)
  end
  if IsOverseasVer() or isAbroadEvn() then
    ShowGameTips(GetS(20667), 3)
  else
    ShowGameTips(GetS(20665), 3)
  end
  local stat = getExpert().stat
  if stat == 2 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      RemoveExpertTaskMapsById(wdesc.fromowid)
    end
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    threadpool:work(function()
      threadpool:wait(1)
      GoToMainMenu()
    end)
  end
end

function SetArchiveGradeUI(font, point)
  local score = string.format("%0.1f", point)
  font:SetText(score)
end
