local MapDetailInfoView = Class("MapDetailInfoView", ClassList.UIBaseView)

function MapDetailInfoView:Create(param)
  return ClassList.MapDetailInfoView.new(param)
end

function MapDetailInfoView:Init(param)
  self.contentPanel = self:GetChild("ContentPanel")
  self.introduceTab = self:GetChild("Introduce", self.contentPanel)
  self.introduceTabBtn = self:GetChild("IntroduceBtn", self.contentPanel)
  self.commentTab = self:GetChild("Comment", self.contentPanel)
  self.nameBtn = self:GetChild("Name", self.contentPanel)
  self.copyBtn = self:GetChild("Copy", self.contentPanel)
  self.SettingBtn = self:GetChild("SettingsBtn", self.introduceTab)
  self.StartGameBtn = self:GetChild("StarGameBtn", self.introduceTab)
  self.StarCloudArchiveBtn = self:GetChild("StarCloudArchiveBtn", self.introduceTab)
  self.CloudArchiveSettingBtn = self:GetChild("CloudArchiveSettingBtn", self.introduceTab)
  self.CloudArchiveActivedBtn = self:GetChild("CloudArchiveActivedBtn", self.introduceTab)
  self.PauseDownLoadBtn = self:GetChild("PauseDownLoadBtn", self.introduceTab)
  self.ResumDownLoadBtn = self:GetChild("ResumDownLoadBtn", self.introduceTab)
  self.StartOnlineGameBtn = self:GetChild("StarOnlineBtn", self.introduceTab)
  self.SettingOperatingUI = self:GetChild("SettingOperatingUI", self.introduceTab)
  self.SettingOperatingUIContent = self:GetChild("Content", self.SettingOperatingUI)
  self.SettingMaskBkg = self:GetChild("Mask")
  self.StarOnlineBtn = self:GetChild("StarOnlineBtn", self.introduceTab)
  self.StatusText2 = self:GetChild("StatusText2", self.introduceTab)
  self.StatusIcon2 = self:GetChild("StatusIcon2", self.introduceTab)
  self.BackUpInstructionUI = self:GetChild("BackUpInstructionUI", self.introduceTab)
  self.PluginBtn = self:GetChild("PluginBtn", self.introduceTab)
  self.ShareBtn = self:GetChild("ShareBtn", self.introduceTab)
  self.UploadBtn = self:GetChild("UploadBtn", self.introduceTab)
  self.EditVideoBtn = self:GetChild("EditVideoBtn", self.introduceTab)
  self.PlayVideoBtn = self:GetChild("PlayVideoBtn", self.introduceTab)
  self.TranslateBtn = self:GetChild("TranslateBtn", self.introduceTab)
  self.SelectLangBtn = self:GetChild("SelectLangBtn", self.introduceTab)
  self.CloudArchiveUploadBtn = self:GetChild("CloudArchiveUploadBtn", self.introduceTab)
  self.CloudArchiveDownloadBtn = self:GetChild("CloudArchiveDownloadBtn", self.introduceTab)
  self.LikeBtn = self:GetChild("LikeBtn", self.introduceTab)
  self.DislikeBtn = self:GetChild("DislikeBtn", self.introduceTab)
  self.CommentBtn = self:GetChild("CommentBtn", self.introduceTab)
  self.DataBtn = self:GetChild("DataBtn", self.introduceTab)
  self.BackupBtn = self:GetChild("BackupBtn", self.introduceTab)
  self.LikeIcon = self:GetChild("Icon", self.LikeBtn)
  self.LikeName = self:GetChild("Text", self.LikeBtn)
  self.DislikeIcon = self:GetChild("Icon", self.DislikeBtn)
  self.DislikeName = self:GetChild("Text", self.DislikeBtn)
  self.CommentCount = self:GetChild("Text", self.CommentBtn)
  self.ModTag = self:GetChild("ModTag", self.introduceTab)
  self.MaterialTag = self:GetChild("MaterialTag", self.introduceTab)
  self.EducationTag = self:GetChild("EducationTag", self.introduceTab)
  self.TempMapTypeTag = self:GetChild("TempMapTypeTag", self.introduceTab)
  self.IsTempBuyTag = self:GetChild("IsTempBuyTag", self.introduceTab)
  self.IsTempCreateTag = self:GetChild("IsTempCreateTag", self.introduceTab)
  self.MapName = getglobal("MapDetailInfoContentPanelIntroduceBtnMapName")
  self.thumbinail = nil
  self.ProgressBarBkgTexScale = 0.7
end

function MapDetailInfoView:GetCountStr(num)
  if num == nil then
    return
  end
  local num = tonumber(num)
  if 10000 <= num then
    num = string.format("%.1f", num / 10000) .. GetS(3841)
  end
  return num
end

function MapDetailInfoView:InitLikeBtnState(CurArchiveMap, like_count)
  if IsStandAloneMode() then
    return
  end
  if CurArchiveMap then
    self.DislikeName:SetText(GetS(25260))
    if like_count then
      if 0 < like_count then
        local count_str = self:GetCountStr(like_count)
        self.LikeName:SetText(count_str)
        self.likeState = false
      else
        self.LikeName:SetText(GetS(25259))
        self.likeState = true
      end
    elseif CurArchiveMap.like then
      if 0 < CurArchiveMap.like then
        local count_str = self:GetCountStr(CurArchiveMap.like)
        self.LikeName:SetText(count_str)
        self.likeState = false
      else
        self.LikeName:SetText(GetS(25259))
        self.likeState = true
      end
    end
    ReqMapLikeState(CurArchiveMap)
  end
end

function MapDetailInfoView:InitArchiveInfoLikeBtnIconState(like, dislike)
  if like then
    self.LikeIcon:SetTexUV("icon_thumb_map_h")
    if self.likeState then
      self.LikeName:SetText("1")
    end
  else
    self.LikeIcon:SetTexUV("icon_thumb_map_n")
  end
  if dislike then
    self.DislikeIcon:SetTexUV("icon_tread_map_h")
  else
    self.DislikeIcon:SetTexUV("icon_tread_map_n")
  end
end

function MapDetailInfoView:AddLikeMap(like_count, dislike_count)
  self.LikeIcon:SetTexUV("icon_thumb_map_h")
  if 0 < like_count then
    local count_str = self:GetCountStr(like_count)
    self.LikeName:SetText(count_str)
  else
    self.LikeName:SetText(GetS(25259))
  end
end

function MapDetailInfoView:CancelLikeMap(like_count, dislike_count)
  self.LikeIcon:SetTexUV("icon_thumb_map_n")
  if 0 < like_count then
    local count_str = self:GetCountStr(like_count)
    self.LikeName:SetText(count_str)
  else
    self.LikeName:SetText(GetS(25259))
  end
end

function MapDetailInfoView:AddDislikeMap(like_count, dislike_count)
  self.DislikeIcon:SetTexUV("icon_tread_map_h")
  self.DislikeName:SetText(GetS(25260))
end

function MapDetailInfoView:CancelDislikeMap(like_count, dislike_count)
  self.DislikeIcon:SetTexUV("icon_tread_map_n")
  self.DislikeName:SetText(GetS(25260))
end

function MapDetailInfoView:Refresh()
  self:UpdateShowTabBtn()
end

function MapDetailInfoView:UpdateTabContent(tabName, data, worldid, extraData)
  if tabName == self.define.TAB_CLASSIFY.TAB_INTRODUCE then
    self:RefreshMapDetailInfo(data)
  elseif tabName == self.define.TAB_CLASSIFY.TAB_COMMENT then
    local num = #data
    local commentBox = self:GetChild("OwCommentBox", self.commentTab)
    if extraData and extraData.reset then
      commentBox:resetOffsetPos()
    end
    local commentMore = self:GetChild("More", commentBox)
    local commentPlane = self:GetChild("Plane", commentBox)
    local height = 0
    for i = 1, self.define.MAX_COMMENT_NUM do
      local index = i + 1
      local comment = self:GetChild("Comment" .. i, commentBox)
      if i <= num then
        comment:Show()
        local name = self:GetChild("Name", comment)
        local content = self:GetChild("Content", comment)
        local del = self:GetChild("Del", comment)
        local time = self:GetChild("Time", comment)
        local head = self:GetChild("HeadBtnHead", comment)
        local headFrame = self:GetChild("HeadFrame", comment)
        local connoisseurBkg = self:GetChild("ConnoisseurBkg", comment)
        local connoisseur = self:GetChild("Connoisseur", comment)
        local wonderfulBkg = self:GetChild("WonderfulBkg", comment)
        local wonderful = self:GetChild("Wonderful", comment)
        local newestBkg = self:GetChild("NewestBkg", comment)
        local newest = self:GetChild("Newest", comment)
        local checkLogo = self:GetChild("CheckLogo", comment)
        local checkText = self:GetChild("CheckText", comment)
        local auditTag = self:GetChild("AuditTag", comment)
        local zanBtnNormal = self:GetChild("PrizeBtnNormal", comment)
        local zanBtnPushed = self:GetChild("PrizeBtnPushedBG", comment)
        local zan = self:GetChild("Zan", comment)
        local treadBtnNormal = self:GetChild("TreadBtnNormal", comment)
        local treadBtnPushed = self:GetChild("TreadBtnPushedBG", comment)
        local tread = self:GetChild("Tread", comment)
        local splitLine = self:GetChild("SplitLine", comment)
        local commentInfo = data[i]
        content:clearHistory()
        content:Clear()
        comment:SetClientUserData(0, commentInfo.uin)
        local text = "#L#cfba940" .. ReplaceFilterString(commentInfo.nickName) .. "#n"
        G_VipNamePreFixEntrency(name, commentInfo.uin, ReplaceFilterString(commentInfo.nickName))
        content:SetText(commentInfo.msg, 224, 220, 202)
        local lines = content:GetTextLines()
        content:SetSize(315, (lines - 1) * 26 + 19)
        local h = 92 + (lines - 1) * 26
        comment:SetSize(440, h)
        comment:SetPoint("top", commentPlane:GetName(), "top", 0, height)
        height = height + h
        del:Hide()
        local text = os.date("%Y-%m-%d", commentInfo.time)
        time:SetText(text)
        if commentInfo.HasAvatar and 1 <= commentInfo.HasAvatar then
          HeadCtrl:SetPlayerHeadByUin(head:GetName(), commentInfo.uin, commentInfo.headIndex, commentInfo.HasAvatar)
        else
          HeadCtrl:SetPlayerHead(head:GetName(), 2, commentInfo.headIndex)
        end
        HeadFrameCtrl:SetPlayerheadFrameName(headFrame:GetName(), commentInfo.headFrameId)
        local connoisseurIcon = self:GetChild("ConnoisseurIcon", comment)
        if commentInfo.expert then
          connoisseurIcon:Show()
          connoisseurBkg:Show()
          connoisseur:Show()
        else
          connoisseurIcon:Hide()
          connoisseurBkg:Hide()
          connoisseur:Hide()
        end
        if commentInfo.top then
          wonderfulBkg:Show()
          wonderful:Show()
        else
          wonderfulBkg:Hide()
          wonderful:Hide()
        end
        if commentInfo.newest then
          newestBkg:Show()
          newest:Show()
        else
          newestBkg:Hide()
          newest:Hide()
        end
        if commentInfo.black_stat == 1 then
          checkLogo:Show()
          checkText:Show()
          content:Hide()
        else
          checkLogo:Hide()
          checkText:Hide()
          content:Show()
        end
        if commentInfo.audit_tag and tonumber(commentInfo.audit_tag) == 0 then
          auditTag:Show()
        else
          auditTag:Hide()
        end
        zan:SetText("(" .. commentInfo.prize_count .. ")")
        tread:SetText("(" .. commentInfo.tread_count .. ")")
        if get_prize_comment_history(MiniWorksMapShare_CurrentWid, commentInfo.uin) then
          zan:SetTextColor(1, 194, 16)
          zanBtnNormal:SetTexUV("icon_thumb_h")
          zanBtnPushed:SetTexUV("icon_thumb_h")
        else
          zan:SetTextColor(101, 116, 118)
          zanBtnNormal:SetTexUV("icon_thumb_n")
          zanBtnPushed:SetTexUV("icon_thumb_n")
        end
        if get_prize_comment_history(MiniWorksMapShare_CurrentWid, commentInfo.uin, 1) then
          tread:SetTextColor(1, 194, 16)
          treadBtnNormal:SetTexUV("icon_thumb_h")
          treadBtnPushed:SetTexUV("icon_thumb_h")
        else
          tread:SetTextColor(101, 116, 118)
          treadBtnNormal:SetTexUV("icon_thumb_n")
          treadBtnPushed:SetTexUV("icon_thumb_n")
        end
        if i == num then
          splitLine:Hide()
        end
      else
        comment:Hide()
      end
    end
    if extraData.hasMore ~= nil then
      if extraData.hasMore then
        commentMore:Show()
      else
        commentMore:Hide()
      end
    end
    if commentMore:IsShown() then
      height = height + 30
    else
      height = height + 8
    end
    height = math.max(height, 520)
    commentPlane:SetSize(440, height)
  end
end

function MapDetailInfoView:UpdateShowTabBtn()
  repeat
    self.introduceTabBtn:Show()
    local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    local worldDesc = AccountManager:findWorldDesc(worldid)
    local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
    if not (worldDesc and worldDesc.owneruin == worldDesc.realowneruin and worldDesc.open == 1 and mapArchiveStatus) or mapArchiveStatus.enum == MapStatusEnum.REVIEW or mapArchiveStatus.enum == MapStatusEnum.RE_EXAMINE or mapArchiveStatus.enum == MapStatusEnum.CANMODIFY then
    else
    end
    do break end -- pseudo-goto
    break -- pseudo-goto
  until true
end

function MapDetailInfoView:SwitchToTab(tabName)
  if tabName == self.define.TAB_CLASSIFY.TAB_INTRODUCE then
    self.introduceTabBtn:SetTextColor(255, 135, 27)
    self.introduceTab:Show()
    self.commentTab:Hide()
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
end

function MapDetailInfoView:RefreshMapDetailInfo(refreshData)
  print("======refreshData=======", refreshData)
  local serverMapInfo = refreshData.serverMapData
  local localMapInfo = AccountManager:findWorldDesc(refreshData.localMapData)
  local worldInfo = localMapInfo
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  self.ModTag:Hide()
  self.MaterialTag:Hide()
  self.EducationTag:Hide()
  self.TempMapTypeTag:Hide()
  self.IsTempCreateTag:Hide()
  self.IsTempBuyTag:Hide()
  self.LikeBtn:Hide()
  self.DislikeBtn:Hide()
  self.CommentBtn:Hide()
  self.DataBtn:Hide()
  self.BackupBtn:Hide()
  self:SetSettingBtnVisiable(true)
  self:SetCurrentPLayerCountText(false)
  if not worldInfo and serverMapInfo then
    self.PluginBtn:Hide()
    self.UploadBtn:Hide()
    self.ShareBtn:Hide()
    self.StartOnlineGameBtn:Show()
    self.StartGameBtn:Show()
    self.PauseDownLoadBtn:Hide()
    self.TranslateBtn:Hide()
    self.SelectLangBtn:Hide()
    self.StarCloudArchiveBtn:Hide()
    self.CloudArchiveSettingBtn:Hide()
    self.CloudArchiveActivedBtn:Hide()
    self.CloudArchiveUploadBtn:Hide()
    self.CloudArchiveDownloadBtn:Hide()
    self:GetChild("ConnoisseurIcon", self.introduceTab):Hide()
    self.MapName:SetText(ReplaceFilterString(serverMapInfo.name))
    if not serverMapInfo.memo then
      return
    end
    local memoText = serverMapInfo.memo
    if serverMapInfo.multilangdesc ~= "" then
      local lang_now = serverMapInfo.translate_currentlang
      print("UpdateShareArchiveInfoIntroduce:multilangdesc = ", serverMapInfo.multilangdesc)
      memoText = SignManagerGetInstance():parseTextFromLanguageJson(serverMapInfo.multilangdesc, lang_now)
      if not memoText or not (0 < #memoText) then
        memoText = serverMapInfo.memo
      end
    end
    local headBtn = self:GetChild("HeadBtn", self.introduceTab)
    local headName = self:GetChild("Name", self.introduceTab)
    if AccountManager:getUin() == serverMapInfo.author_uin then
      local nameStr = Utf8StringSub(ReplaceFilterString(serverMapInfo.author_name), 7)
      if memoText == "" then
        nameStr = nameStr .. ":" .. GetS(55456)
      else
        nameStr = nameStr .. ":" .. memoText
      end
      G_VipNamePreFixEntrency(headName, serverMapInfo.author_uin, nameStr, {
        r = 224,
        g = 220,
        b = 202
      })
      HeadFrameCtrl:CurrentHeadFrame(self:GetChild("Normal", headBtn):GetName())
      HeadFrameCtrl:CurrentHeadFrame(self:GetChild("PushedBG", headBtn):GetName())
      HeadCtrl:CurrentHeadIcon(self:GetChild("Icon", headBtn):GetName())
    else
      if serverMapInfo.author_avt ~= nil and serverMapInfo.author_avt ~= "" then
        local avt = JSON:decode(serverMapInfo.author_avt)
        HeadCtrl:SetPlayerHead(self:GetChild("Icon", headBtn):GetName(), 3, avt)
      else
        local realowneruin = serverMapInfo.author_uin
        
        local function callBack(ret)
          if ret and ret.ret then
            if ret.ret == 1 then
              return
            elseif ret.ret == 404 then
            end
            t_exhibition.setRetToPoolByUin(ret, realowneruin)
            local profile = ret.profile
            if profile then
              local playerInfo = {}
              if profile.RoleInfo then
                playerInfo.NickName = profile.RoleInfo.NickName or ""
                playerInfo.SkinID = profile.RoleInfo.SkinID or 0
                playerInfo.Model = profile.RoleInfo.Model or 0
                if 0 >= playerInfo.Model then
                  playerInfo.Model = 2
                end
              end
              HeadCtrl:SetPlayerHeadByUin(self:GetChild("Icon", headBtn):GetName(), realowneruin, playerInfo.Model, playerInfo.SkinID)
            end
          end
        end
        
        t_exhibition:GetPlayerProfileByUin(serverMapInfo.author_uin, callBack, nil)
      end
      HeadFrameCtrl:SetPlayerheadFrame(headBtn:GetName(), serverMapInfo.author_frame_id)
      local nameStr = Utf8StringSub(serverMapInfo.author_name, 7)
      if memoText == "" then
        nameStr = nameStr .. ":" .. GetS(55456)
      else
        local towLinesMemoText = string.gsub(memoText, "\n", " ")
        nameStr = nameStr .. ":" .. towLinesMemoText
      end
      G_VipNamePreFixEntrency(headName, serverMapInfo.author_uin, nameStr, {
        r = 224,
        g = 220,
        b = 202
      })
    end
    local checkwid = serverMapInfo.owid
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkwid)
    local mapAppealStatus = MapAppealStatus(checkwid)
    if not BreakLawMapControl:IsMapBreakLaw(checkwid) and not IsMapNeadAppeal(checkwid) and serverMapInfo.opensvr ~= 2 then
      if getglobal("MiniWorksFrame"):IsShown() and serverMapInfo then
        GetMapThumbnail(serverMapInfo, self:GetChild("Pic", self.introduceTab):GetName())
      else
        local huires = Snapshot:getSnapshotTexture(checkwid)
        self:GetChild("Pic", self.introduceTab):SetTextureHuires(huires)
      end
    elseif IsMapNeadAppeal(checkwid) then
      self:GetChild("Pic", self.introduceTab):SetTexture("ui/snap_jubao.png")
      if mapAppealStatus == 0 then
        self:GetChild("Pic", self.introduceTab):SetTexture("ui/snap_empty.png")
      end
    else
      self:GetChild("Pic", self.introduceTab):SetTexture("ui/snap_jubao.png")
    end
    local label = self:GetChild("GameModeName", self.introduceTab)
    local gameLabel = serverMapInfo.label
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(serverMapInfo.worldtype)
    end
    SetRoomTag(nil, label, gameLabel)
    if IsArchiveMapCollaborationMode() then
      self:GetChild("Name", self.StarOnlineBtn):SetText(GetS(25825))
    else
      self:GetChild("Name", self.StarOnlineBtn):SetText(GetS(9065))
    end
    self.StartGameBtn:SetClientUserData(0, 1)
    self:GetChild("Name", self.StarCloudArchiveBtn):SetText(GetS(55191))
    self.StarCloudArchiveBtn:SetClientUserData(0, 1)
    self:GetChild("StatusIcon1", self.introduceTab):Hide()
    self:GetChild("StatusText1", self.introduceTab):Hide()
    self.StatusIcon2:Hide()
    self.StatusText2:Hide()
    if self.EditVideoBtn:IsShown() then
      self.EditVideoBtn:Hide()
    end
    if self.PlayVideoBtn:IsShown() then
      self.PlayVideoBtn:Hide()
    end
    local state = GetMapDownloadBtnState(serverMapInfo)
    if not state then
      return
    end
    local status = state.isWaiting and 5 or state.buttontype
    if not status then
      return
    end
    if status == DOWNBTN_DOWNLOAD or status == DOWNBTN_CONTINUE_DOWNLOAD then
      self.StartGameBtn:SetClientUserData(0, 3)
      self:GetChild("Name", self.StartGameBtn):SetText(GetS(888))
      if not IsCreateCloudRoom(gameLabel) then
        self.StartOnlineGameBtn:Hide()
        self.ResumDownLoadBtn:Hide()
      end
    elseif status == DOWNBTN_PAUSE_DOWNLOAD then
      self.PauseDownLoadBtn:Show()
      self.StartOnlineGameBtn:Hide()
      self.StartGameBtn:Hide()
      self.PauseDownLoadBtn:SetClientUserData(0, 1)
    else
      self.StartOnlineGameBtn:Show()
    end
    if not (serverMapInfo and serverMapInfo.download_count) or serverMapInfo.star then
    end
    self:RefreshSettingPanel(refreshData)
    self:DynamicFreshBottomOperatorBtnPosition()
  elseif worldInfo then
    local isDownLoadMap = GetInst("lobbyDataManager"):IsDownLoadMapArchive(localMapInfo)
    local uploadBtn = self:GetChild("UploadBtn", self.introduceTab)
    if GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):IsPopularUIShow() then
      self.SettingBtn:Disable()
      if self.SettingOperatingUI:IsShown() then
        self.SettingOperatingUI:Hide()
      end
    else
      self.SettingBtn:Enable()
    end
    if isDownLoadMap then
      self.PluginBtn:Hide()
      uploadBtn:Hide()
      if not (serverMapInfo and serverMapInfo.download_count) or serverMapInfo.star then
      end
    else
      self.PluginBtn:Show()
    end
    self.PluginBtn:Show()
    self.ShareBtn:Show()
    self.StartGameBtn:Show()
    self.StartOnlineGameBtn:Show()
    self.PluginBtn:Enable()
    self.ShareBtn:Enable()
    self.UploadBtn:Enable()
    self.TranslateBtn:Hide()
    self.SelectLangBtn:Hide()
    self.StarCloudArchiveBtn:Hide()
    self.CloudArchiveSettingBtn:Hide()
    self.CloudArchiveActivedBtn:Hide()
    if worldInfo.realowneruin ~= 0 and worldInfo.worldtype ~= 9 then
      if worldInfo.owneruin ~= worldInfo.realowneruin then
        self.TranslateBtn:Hide()
        local otherlang = worldInfo.translate_supportlang - math.pow(2, worldInfo.translate_sourcelang)
        if 0 < otherlang then
          self.SelectLangBtn:Show()
        else
          self.SelectLangBtn:Hide()
        end
      elseif if_open_google_translate_author_self() then
        if not IsNewbieWorld(localMapInfo.worldid) then
          self.TranslateBtn:Show()
        else
          self.TranslateBtn:Hide()
        end
      else
        self.TranslateBtn:Hide()
      end
    end
    local headBtn = self:GetChild("HeadBtn", self.introduceTab)
    local headName = self:GetChild("Name", self.introduceTab)
    local rolemodel = localMapInfo.realModel
    if rolemodel then
    end
    local memoText = localMapInfo.memo
    if localMapInfo and localMapInfo.owneruin ~= localMapInfo.realowneruin and localMapInfo.multilangdesc then
      local lang_now = localMapInfo.translate_currentlang
      print("UpdateShareArchiveInfoIntroduce:multilangdesc = ", localMapInfo.multilangdesc)
      memoText = SignManagerGetInstance():parseTextFromLanguageJson(localMapInfo.multilangdesc, lang_now)
      if not memoText or not (0 < #memoText) then
        memoText = localMapInfo.memo
      end
    end
    if GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() then
      local wname = GetInst("CloudArchiveService"):GetMyArchiveRoomDesc(worldInfo.worldid)
      if wname then
        memoText = wname
      end
    end
    if AccountManager:getUin() == localMapInfo.realowneruin then
      local nameStr = Utf8StringSub(ReplaceFilterString(localMapInfo.realNickName), 7)
      if memoText == "" then
        nameStr = nameStr .. ":" .. GetS(55456)
      else
        local towLinesMemoText = string.gsub(memoText, "\n", " ")
        nameStr = nameStr .. ":" .. towLinesMemoText
      end
      G_VipNamePreFixEntrency(headName, localMapInfo.realowneruin, nameStr, {
        r = 224,
        g = 220,
        b = 202
      })
      HeadFrameCtrl:CurrentHeadFrame(self:GetChild("Normal", headBtn):GetName())
      HeadFrameCtrl:CurrentHeadFrame(self:GetChild("PushedBG", headBtn):GetName())
      if IsStandAloneMode() then
      else
        HeadCtrl:CurrentHeadIcon(self:GetChild("Icon", headBtn):GetName())
      end
    else
      if localMapInfo.realAVT ~= nil and localMapInfo.realAVT ~= "" then
        local avt = JSON:decode(localMapInfo.realAVT)
        HeadCtrl:SetPlayerHead(self:GetChild("Icon", headBtn):GetName(), 3, avt)
      else
        local realowneruin = localMapInfo.realowneruin
        
        local function callBack(ret)
          if ret and ret.ret then
            if ret.ret == 1 then
              return
            elseif ret.ret == 404 then
            end
            t_exhibition.setRetToPoolByUin(ret, realowneruin)
            local profile = ret.profile
            if profile then
              local playerInfo = {}
              if profile.RoleInfo then
                playerInfo.NickName = profile.RoleInfo.NickName or ""
                playerInfo.SkinID = profile.RoleInfo.SkinID or 0
                playerInfo.Model = profile.RoleInfo.Model or 0
                if 0 >= playerInfo.Model then
                  playerInfo.Model = 2
                end
              end
              HeadCtrl:SetPlayerHeadByUin(self:GetChild("Icon", headBtn):GetName(), realowneruin, playerInfo.Model, playerInfo.SkinID)
            end
          end
        end
        
        t_exhibition:GetPlayerProfileByUin(localMapInfo.realowneruin, callBack, nil)
      end
      HeadFrameCtrl:SetPlayerheadFrame(headBtn:GetName(), localMapInfo.ownerIconFrame)
      local nameStr = Utf8StringSub(localMapInfo.realNickName, 7)
      if memoText == "" then
        nameStr = nameStr .. ":" .. GetS(55456)
      else
        local towLinesMemoText = string.gsub(memoText, "\n", " ")
        nameStr = nameStr .. ":" .. towLinesMemoText
      end
      G_VipNamePreFixEntrency(headName, localMapInfo.realowneruin, nameStr, {
        r = 224,
        g = 220,
        b = 202
      })
    end
    changeAbroadRealowneruin(localMapInfo)
    print("=====localMapInfo.realowneruin====", localMapInfo.realowneruin)
    local worldInfo = AccountManager:findWorldDesc(refreshData.localMapData)
    if worldInfo then
      local function callBack(ret)
        if ret and ret.ret and ret.ret == 0 then
          if ret.profile and ret.profile.expert and ret.profile.expert.stat then
            if ret.profile.expert.stat == 2 then
              local realW = headName:GetTextExtentWidth(ReplaceFilterString(localMapInfo.realNickName))
              
              local realH = 12
              local nameStr = Utf8StringSub(localMapInfo.realNickName, 7)
              local realNameW = headName:GetTextExtentWidth(nameStr)
              local offsetx = realNameW
              local offsety = 12
              local preSpace = "      :"
              if memoText == "" then
                headName:SetText(nameStr .. preSpace .. GetS(55456))
              else
                local towLinesMemoText = string.gsub(memoText, "\n", " ")
                headName:SetText(nameStr .. preSpace .. towLinesMemoText)
                realH = headName:GetTextExtentHeight(memoText)
              end
              if 45 < realH then
                self:GetChild("ConnoisseurIcon", self.introduceTab):SetPoint("topleft", self:GetChild("Name", self.introduceTab):GetName(), "topleft", offsetx, -7)
              else
                self:GetChild("ConnoisseurIcon", self.introduceTab):SetPoint("topleft", self:GetChild("Name", self.introduceTab):GetName(), "topleft", offsetx, 0)
              end
              self:GetChild("ConnoisseurIcon", self.introduceTab):Show()
            else
              self:GetChild("ConnoisseurIcon", self.introduceTab):Hide()
            end
          else
            self:GetChild("ConnoisseurIcon", self.introduceTab):Hide()
          end
        end
      end
      
      if worldInfo.realowneruin then
        t_exhibition:GetPlayerProfileByUin(worldInfo.realowneruin, callBack, nil)
      end
    end
    self.MapName:SetText(ReplaceFilterString(localMapInfo.worldname))
    if GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() then
      local wname = GetInst("CloudArchiveService"):GetMyArchiveRoomName(worldInfo.worldid)
      if wname then
        self.MapName:SetText(wname)
      end
    end
    local label = self:GetChild("GameModeName", self.introduceTab)
    local gameLabel = localMapInfo.gameLabel
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(localMapInfo.worldtype)
    end
    SetRoomTag(nil, label, gameLabel)
    if localMapInfo.owneruin == localMapInfo.realowneruin then
      if IsNewbieWorld(localMapInfo.worldid) then
        label:SetText(GetS(4702))
      elseif localMapInfo.worldtype == 4 then
        label:SetText(GetS(3807))
      elseif localMapInfo.worldtype == 5 then
        label:SetText(GetS(3806))
      end
    end
    local checkwid = localMapInfo.fromowid
    if checkwid == 0 then
      checkwid = localMapInfo.worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkwid)
    local mapAppealStatus = MapAppealStatus(checkwid)
    if not BreakLawMapControl:IsMapBreakLaw(checkwid) and not IsMapNeadAppeal(checkwid) and localMapInfo.OpenSvr ~= 2 then
      if getglobal("MiniWorksFrame"):IsShown() and serverMapInfo then
        GetMapThumbnail(serverMapInfo, self:GetChild("Pic", self.introduceTab):GetName())
      else
        local huires = Snapshot:getSnapshotTexture(localMapInfo.worldid)
        self:GetChild("Pic", self.introduceTab):SetTextureHuires(huires)
      end
    elseif IsMapNeadAppeal(checkwid) then
      self:GetChild("Pic", self.introduceTab):SetTexture("ui/snap_jubao.png")
      if mapAppealStatus == 0 then
        self:GetChild("Pic", self.introduceTab):SetTexture("ui/snap_empty.png")
      end
    else
      self:GetChild("Pic", self.introduceTab):SetTexture("ui/snap_jubao.png")
    end
    if IsArchiveMapCollaborationMode() then
      self:GetChild("Name", self.StarOnlineBtn):SetText(GetS(25825))
    else
      self:GetChild("Name", self.StarOnlineBtn):SetText(GetS(9065))
    end
    self.StartGameBtn:SetClientUserData(0, 1)
    if isDownLoadMap and 4 <= worldInfo.openpushtype and worldInfo.openpushtype == 6 then
      self.StartGameBtn:SetClientUserData(0, 2)
      self:GetChild("Name", self.StartGameBtn):SetText(GetS(888))
      self.StartGameBtn:Show()
    end
    if 0 < worldInfo.open and (worldInfo.openpushtype == 3 or worldInfo.openpushtype == 6) then
      self.StartGameBtn:SetClientUserData(0, 2)
      self:GetChild("Name", self.StartGameBtn):SetText(GetS(888))
      self.StartGameBtn:Show()
    end
    local bakupStatBk = self:GetChild("StatusIcon1", self.introduceTab)
    local bakupStat = self:GetChild("StatusText1", self.introduceTab)
    if not IsNewbieWorld(localMapInfo.worldid) and WorldBackupMgr:checkWorldHasBackup(localMapInfo.worldid) then
      bakupStat:Show()
      bakupStatBk:Show()
      bakupStat:SetText(GetS(4030))
    else
      bakupStat:Hide()
      bakupStatBk:Hide()
    end
    if mapArchiveStatus then
      if GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() then
        local isMine = GetInst("CloudArchiveService"):IsMyCloudArchive(worldInfo.worldid)
        if isMine then
          mapArchiveStatus.text = GetS(55170)
        end
      end
      local statusText = mapArchiveStatus.text
      local mapStatusEnum = MapStatusEnum.UNUPLOAD
      if refreshData.serverMapData and refreshData.serverMapData.owid then
        mapStatusEnum = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetItemMapStatusEnum(refreshData.serverMapData.owid)
        if GetInst("CloudArchiveService"):IsMyCloudArchive(refreshData.serverMapData.owid) then
          mapStatusEnum = MapStatusEnum.UPLOADED
        end
      end
      self:UpdateArchivePicTagBg(statusText, mapStatusEnum)
    end
    self:GetChild("UploadProgressTex", uploadBtn):SetWidth(0)
    self:GetChild("ProgressBarBkg", uploadBtn):Hide()
    self:GetChild("UploadProgressTex", uploadBtn):Hide()
    local isNewbieWorld = IsNewbieWorld(localMapInfo.worldid)
    if isNewbieWorld then
      self.ShareBtn:Hide()
      uploadBtn:Hide()
      self.StartOnlineGameBtn:Hide()
    end
    if not isNewbieWorld and not isDownLoadMap then
      if worldInfo.open == 2 and (not if_open_mapupload_autonymcheck() or AccountSafetyCheck:MiniAutonymCheckState()) then
        self:GetChild("Text", uploadBtn):SetText(GetS(30005))
        uploadBtn:Show()
      end
      if worldInfo.openpushtype == 0 then
        self:GetChild("Text", uploadBtn):SetText(GetS(30005))
        uploadBtn:Show()
      end
      if worldInfo.openpushtype == 2 then
        self:GetChild("Text", uploadBtn):SetText(GetS(3922))
        uploadBtn:Show()
      end
    end
    if not IsNewbieWorld(localMapInfo.worldid) then
      self:GetChild("Name", self.StartGameBtn):SetText(GetS(3767))
    else
      standReportEvent("4", "MINI_MAPINFO_UPLOAD_DETAIL", "Continue", "view", {
        cid = tostring(GetOverseaGuideMapId())
      })
      self:GetChild("Name", self.StartGameBtn):SetText(GetS(55263))
    end
    if AccountManager:canEditMod(localMapInfo.worldid) and getglobal("ExhibitionMapFrame"):IsShown() == false then
      if not isNewbieWorld then
        self.PluginBtn:Show()
      else
        self.PluginBtn:Hide()
      end
    else
      self.PluginBtn:Hide()
    end
    local isMyUnUpload = GetInst("lobbyDataManager"):IsMyOwnUnUploadMapArchive(localMapInfo)
    if isMyUnUpload then
      self:GetChild("Text", self.UploadBtn):SetText(GetS(3922))
      self:GetChild("PicMagnifier", self.introduceTab):Hide()
    elseif isNewbieWorld or mapArchiveStatus and (mapArchiveStatus.enum == MapStatusEnum.APPEAL or mapArchiveStatus.enum == MapStatusEnum.BAN) then
      self:GetChild("PicMagnifier", self.introduceTab):Hide()
    else
      self:GetChild("PicMagnifier", self.introduceTab):Show()
    end
    local isMyUpload = GetInst("lobbyDataManager"):IsMyOwnUploadedMapArchive(localMapInfo)
    if isMyUpload then
      self:GetChild("Text", self.UploadBtn):SetText(GetS(30005))
      if localMapInfo.open == 2 then
        self:GetChild("PicMagnifier", self.introduceTab):Hide()
      else
        self:GetChild("PicMagnifier", self.introduceTab):Show()
      end
    end
    if mapArchiveStatus then
      local statusEnum = mapArchiveStatus.enum
      if statusEnum == MapStatusEnum.APPEAL or statusEnum == MapStatusEnum.BAN then
        if self.PluginBtn:IsShown() then
          self:GetChild("Normal", self.PluginBtn):SetGray(true)
          self.PluginBtn:SetDisableState()
        end
        if self.ShareBtn:IsShown() then
          self:GetChild("Normal", self.ShareBtn):SetGray(true)
          self.ShareBtn:SetDisableState()
        end
        if self.UploadBtn:IsShown() then
          self:GetChild("Normal", self.UploadBtn):SetGray(true)
          self.UploadBtn:SetDisableState()
        end
      elseif statusEnum == MapStatusEnum.REVIEW or statusEnum == MapStatusEnum.RE_EXAMINE then
        if self.PluginBtn:IsShown() then
          self.PluginBtn:Enable()
        end
        if self.ShareBtn:IsShown() then
          self.ShareBtn:Hide()
        end
        if self.UploadBtn:IsShown() then
          self.UploadBtn:Hide()
        end
      else
        if self.PluginBtn:IsShown() then
          self.PluginBtn:Enable()
        end
        if self.ShareBtn:IsShown() then
          self.ShareBtn:Enable()
        end
        if self.UploadBtn:IsShown() then
          self.UploadBtn:Enable()
        end
      end
    end
    if self.EditVideoBtn:IsShown() then
      self.EditVideoBtn:Hide()
    end
    if self.PlayVideoBtn:IsShown() then
      self.PlayVideoBtn:Hide()
    end
    if mapArchiveStatus then
      local videoMode = mapArchiveStatus.videoMode
      if videoMode then
        if isDownLoadMap and worldInfo and 3 > worldInfo.openpushtype then
          self:GetChild("Name", self.EditVideoBtn):SetText(GetS(7562))
          self.EditVideoBtn:Show()
          self.EditVideoBtn:SetPoint("left", self.SettingBtn:GetName(), "right", 10, 0)
          self:GetChild("Name", self.PlayVideoBtn):SetText(GetS(7518))
          self.PlayVideoBtn:Show()
          self.PlayVideoBtn:SetPoint("left", self.EditVideoBtn:GetName(), "right", 20, 0)
        elseif OWorldList:getInstance():isWorldRecordHaveCamera(localMapInfo.worldid) then
          self:GetChild("Name", self.EditVideoBtn):SetText(GetS(7517))
          self.EditVideoBtn:Show()
          self.EditVideoBtn:SetPoint("left", self.SettingBtn:GetName(), "right", 10, 0)
          self:GetChild("Name", self.PlayVideoBtn):SetText(GetS(7518))
          self.PlayVideoBtn:Show()
        else
          self:GetChild("Name", self.EditVideoBtn):SetText(GetS(7517))
          self.EditVideoBtn:Show()
          self.EditVideoBtn:SetPoint("bottom", self.introduceTab:GetName(), "bottom", 0, -17)
          self.PlayVideoBtn:Hide()
        end
        self.PluginBtn:Hide()
        self.ShareBtn:Hide()
        self.StartGameBtn:Hide()
        self.StartOnlineGameBtn:Hide()
      end
    end
    if ModMgr:isExistMod(localMapInfo.worldid, true) then
      self.ModTag:Show()
    end
    if 0 < localMapInfo.TempType and localMapInfo.worldtype ~= 9 then
      self.TempMapTypeTag:Show()
      self.IsTempBuyTag:Show()
      local buyText = self:GetChild("Text", self.IsTempBuyTag)
      if not buyText then
        self.IsTempBuyTag:Hide()
      elseif localMapInfo.TempType == 1 then
        buyText:SetText(GetS(34407))
      elseif localMapInfo.TempType == 2 then
        buyText:SetText(GetS(34406))
      else
        self.IsTempBuyTag:Hide()
      end
      if 0 < localMapInfo.gwid or 0 < localMapInfo.pwid then
        self.IsTempCreateTag:Hide()
      end
    end
    local materialType = 0
    local materialUUID = ""
    materialUUID, materialType = AccountManager:GetNotDefaultModMaterialUUID(localMapInfo.worldid, materialUUID, materialType)
    if materialUUID == "" then
      self.MaterialTag:Hide()
    elseif IsNewbieWorld(localMapInfo.worldid) or localMapInfo.owneruin ~= AccountManager:getUin() or materialType == 0 then
      self.MaterialTag:Hide()
    else
      self.MaterialTag:Show()
    end
    if localMapInfo.OpenCode and localMapInfo.OpenCode == 1 then
      self.EducationTag:Show()
    else
      self.EducationTag:Hide()
    end
    self:RefeshPanelOperatorBtn(refreshData)
    self:RefreshSettingPanel(refreshData)
    self:RefreshTag(refreshData)
    if GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() then
      self:UpdateCloudArchiveUploadBtn(worldInfo.worldid, refreshData)
      if self:IsCloudArchiveMap(worldInfo.worldid) then
        self:RefreshCloudArchiveDetail(worldInfo.worldid)
      end
      self:refreshCloudArchiveDownloadAndDownloadProgress(worldInfo.worldid)
    end
    self:DynamicFreshBottomOperatorBtnPosition()
    self:DynamicFreshMapTag()
  end
  if gIsSingleGame then
    self.UploadBtn:Hide()
  end
  local lobbyMapArchiveCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
  if lobbyMapArchiveCtrl and lobbyMapArchiveCtrl:IsPopularUIShow() then
    self:RefreshMapPic(self.thumbinail)
    if not worldInfo or worldInfo and worldInfo.openpushtype >= 4 then
      self.SettingBtn:Disable()
      if self.SettingOperatingUI:IsShown() then
        self.SettingOperatingUI:Hide()
      end
    else
      self.SettingBtn:Enable()
    end
  end
  local length = self.MapName:GetTextExtentWidth(self.MapName:GetText())
  local width_ = self.MapName:GetWidth()
  if length > width_ then
    length = width_
  end
  self.introduceTabBtn:SetSize(length, 25)
  if serverMapInfo then
    if mapArchiveStatus and mapArchiveStatus.enum and mapArchiveStatus.enum ~= MapStatusEnum.UNUPLOAD and mapArchiveStatus.enum ~= MapStatusEnum.APPEAL and mapArchiveStatus.enum ~= MapStatusEnum.BAN and mapArchiveStatus.enum ~= MapStatusEnum.SAVED and mapArchiveStatus.enum ~= MapStatusEnum.RE_EXAMINE and mapArchiveStatus.enum ~= MapStatusEnum.REVIEW and mapArchiveStatus.enum ~= MapStatusEnum.CANMODIFY then
      self.ShareBtn:Enable(true)
    else
      self.ShareBtn:Disable(false)
    end
  else
    self.ShareBtn:Disable(false)
  end
  if mapArchiveStatus and mapArchiveStatus.enum and (mapArchiveStatus.enum == MapStatusEnum.BAN or mapArchiveStatus.enum == MapStatusEnum.APPEAL or mapArchiveStatus.enum == MapStatusEnum.REVIEW or mapArchiveStatus.enum == MapStatusEnum.RE_EXAMINE) then
    self.UploadBtn:Disable(false)
  else
    self.UploadBtn:Enable(true)
  end
  if worldInfo and worldInfo.openpushtype >= 3 then
    self:GetChild("Normal", self.PluginBtn):SetGray(true)
    self.PluginBtn:SetDisableState()
    self:GetChild("Normal", self.ShareBtn):SetGray(true)
    self.ShareBtn:SetDisableState()
    self:GetChild("Normal", self.UploadBtn):SetGray(true)
    self.UploadBtn:SetDisableState()
  end
  local cloudArchiveSwitch = GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable()
  if cloudArchiveSwitch == false then
    self.CloudArchiveUploadBtn:Hide()
    self.CloudArchiveSettingBtn:Hide()
    self.CloudArchiveActivedBtn:Hide()
    self.CloudArchiveDownloadBtn:Hide()
  end
end

function MapDetailInfoView:RefreshTag(refreshData)
end

function MapDetailInfoView:RefreshSettingOperatingUI()
  if self.SettingOperatingUI:IsShown() then
    self.SettingOperatingUI:Hide()
    self.SettingMaskBkg:Hide()
  else
    self.SettingOperatingUI:Show()
    self.SettingMaskBkg:Show()
  end
end

function MapDetailInfoView:ShowSettingOperatingUI()
  self.SettingOperatingUI:Show()
  self.SettingMaskBkg:Show()
end

function MapDetailInfoView:HideSettingOperatingUI()
  self.SettingOperatingUI:Hide()
  self.SettingMaskBkg:Hide()
end

function MapDetailInfoView:CloseSettingOperatingUI()
  if self.SettingOperatingUI:IsShown() then
    self.SettingOperatingUI:Hide()
  end
  if self.BackUpInstructionUI:IsShown() then
    self.BackUpInstructionUI:Hide()
  end
  self.SettingMaskBkg:Hide()
end

function MapDetailInfoView:RefeshPanelOperatorBtn(refreshData)
  local desc = AccountManager:findWorldDesc(refreshData.localMapData)
  self:reFreshUploadAndDownloadProgress(desc.worldid)
  self:refreshCloudArchiveUploadAndDownloadProgress(desc.worldid)
end

function MapDetailInfoView:RefreshSettingPanel(refreshData)
  local worldid = refreshData.localMapData
  local UIConfig = GetInst("lobbyDataManager"):GetMapDetailPanelUIConfig()
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  if not mapArchiveStatus then
    return
  end
  local vedioMode = mapArchiveStatus.videoMode
  local mapStatusEnum = mapArchiveStatus.enum
  local settingConfigTab = {}
  if mapStatusEnum == MapStatusEnum.UNUPLOAD then
    if vedioMode then
      settingConfigTab = UIConfig.unUploadMap.videosetting
    else
      settingConfigTab = UIConfig.unUploadMap.setting
    end
    if not IsNewbieWorld(worldid) then
      self.BackupBtn:Show()
    end
  elseif mapStatusEnum == MapStatusEnum.UPLOADED then
    if GetInst("CloudArchiveService"):IsMyCloudArchive(worldid) then
      settingConfigTab = UIConfig.cloudArchiveMap.setting
    elseif vedioMode then
      settingConfigTab = UIConfig.uploadedMap.videosetting
    else
      settingConfigTab = UIConfig.uploadedMap.setting
      self.DataBtn:Show()
      self.CommentBtn:Show()
      if not IsStandAloneMode() then
        self:ReqCommentInfo(refreshData.serverMapData.owid)
      end
    end
  elseif mapStatusEnum == MapStatusEnum.SAVED then
    if vedioMode then
      settingConfigTab = UIConfig.savedMap.videosetting
    else
      settingConfigTab = UIConfig.savedMap.setting
    end
  elseif mapStatusEnum == MapStatusEnum.DOWNLOAD then
    if vedioMode then
      settingConfigTab = UIConfig.downloadMap.videosetting
    else
      local currOwid = refreshData.serverMapData and refreshData.serverMapData.owid or refreshData.localMapData
      if currOwid then
        if GetInst("TempMapInterface"):CanAsTempCreate(currOwid) then
          settingConfigTab = UIConfig.downloadMapTemplate.setting
        else
          settingConfigTab = UIConfig.downloadMap.setting
        end
      else
        settingConfigTab = UIConfig.downloadMap.setting
      end
      if currOwid then
        self.LikeBtn:Show()
        self.DislikeBtn:Show()
        self.CommentBtn:Show()
        if not IsStandAloneMode() then
          self:ReqCommentInfo(currOwid)
        end
      else
        self.LikeBtn:Hide()
        self.DislikeBtn:Hide()
        self.CommentBtn:Hide()
      end
    end
  elseif mapStatusEnum == MapStatusEnum.APPEAL then
    if vedioMode then
      settingConfigTab = UIConfig.appealMap.videosetting
    else
      settingConfigTab = UIConfig.appealMap.setting
    end
  elseif mapStatusEnum == MapStatusEnum.BAN then
    if GetInst("CloudArchiveService"):IsMyCloudArchive(worldid) then
      settingConfigTab = UIConfig.cloudArchiveMap.ban
    elseif vedioMode then
      settingConfigTab = UIConfig.banMap.videosetting
    else
      settingConfigTab = UIConfig.banMap.setting
    end
  elseif mapStatusEnum == MapStatusEnum.COLLECT then
    if vedioMode then
      settingConfigTab = UIConfig.collectMap.videosetting
    else
      settingConfigTab = UIConfig.collectMap.setting
    end
  elseif mapStatusEnum == MapStatusEnum.CANMODIFY then
    if vedioMode then
      settingConfigTab = UIConfig.canModify.videosetting
    else
      settingConfigTab = UIConfig.canModify.setting
    end
  elseif mapStatusEnum == MapStatusEnum.RE_EXAMINE then
    if vedioMode then
      settingConfigTab = UIConfig.re_examine.videosetting
    else
      settingConfigTab = UIConfig.re_examine.setting
    end
  elseif mapStatusEnum == MapStatusEnum.REVIEW then
    if vedioMode then
      settingConfigTab = UIConfig.reviewing.videosetting
    else
      settingConfigTab = UIConfig.reviewing.setting
    end
  end
  if GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):isHistroyList() and mapArchiveStatus.download == false and not vedioMode then
    settingConfigTab = UIConfig.history_special_undownload.setting
  end
  if GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):isFavoritesList() and mapArchiveStatus.download == false then
    settingConfigTab = UIConfig.favorite_special_undownload.setting
  end
  local desc = AccountManager:findWorldDesc(refreshData.localMapData)
  if desc then
    local isNewbieWorld = IsNewbieWorld(desc.worldid)
    if isNewbieWorld then
      settingConfigTab = UIConfig.newPlayerMap.setting
    end
  elseif refreshData.serverMapData then
    local isNewbieWorld = IsNewbieWorld(refreshData.serverMapData.owid)
    if isNewbieWorld then
      settingConfigTab = UIConfig.newPlayerMap.setting
    end
  end
  self:AllConditionsRefreshSettingPanelContent(settingConfigTab, mapStatusEnum, refreshData)
end

function MapDetailInfoView:AllConditionsRefreshSettingPanelContent(contents, statusEnum, mapDetailInfo)
  local worldInfo = AccountManager:findWorldDesc(mapDetailInfo.localMapData)
  
  local function revertTable(srcTab)
    local tmp = {}
    for index = 1, #srcTab do
      local key = #srcTab + 1 - index
      tmp[index] = srcTab[key]
    end
    return tmp
  end
  
  local function isCanEdit(info)
    if worldInfo then
      local isMyOwnMaps = GetInst("lobbyDataManager"):IsMyOwnMapArchive(worldInfo)
      if isMyOwnMaps and (worldInfo.worldtype == 5 or worldInfo.worldtype == 4) then
        return true
      end
      return false
    else
      return false
    end
  end
  
  local function filterCannotEditMenu(srcTab)
    for index = 1, #srcTab do
      if srcTab[index] == "editModeBtn" then
        table.remove(srcTab, index)
        return
      end
    end
  end
  
  local function disableItem(item, settingConfig, statusEnum)
    self:GetChild("TitleIcon", item):SetColor(255, 255, 255)
    self:GetChild("SelectIcon", item):SetColor(255, 255, 255)
    if statusEnum == MapStatusEnum.APPEAL or statusEnum == MapStatusEnum.BAN then
      if settingConfig ~= "cancelUploadBtn" and settingConfig ~= "appealBtn" and settingConfig ~= "cloudArchiveDeleteBtn" then
        self:GetChild("TitleIcon", item):SetColor(100, 100, 100)
        self:GetChild("SelectIcon", item):SetColor(100, 100, 100)
        self:GetChild("Title", item):SetTextColor(100, 100, 100)
        item:SetDisableState()
      else
        item:Enable()
        self:GetChild("TitleIcon", item):SetColor(255, 255, 255)
        self:GetChild("SelectIcon", item):SetColor(255, 255, 255)
        self:GetChild("Title", item):SetTextColor(255, 255, 255)
      end
    else
      item:Enable()
      self:GetChild("TitleIcon", item):SetColor(255, 255, 255)
      self:GetChild("SelectIcon", item):SetColor(255, 255, 255)
      self:GetChild("Title", item):SetTextColor(255, 255, 255)
    end
  end
  
  local function downloadCollectMapArchiveChangedDeleteMenu(statusEnum, srcTab)
    local isCollectTapFlag = GetInst("lobbyDataManager"):GetCollectMapArchiveFlag()
    if statusEnum == MapStatusEnum.DOWNLOAD then
      for index = 1, #srcTab do
        if srcTab[index] == "deleteMapBtn" then
          if isCollectTapFlag == true then
            srcTab[index] = "uncollect"
            break
          end
          do
            local nameText = self:GetChild("Name", self.StartGameBtn)
            if nameText then
              local str = nameText:GetText()
              if str == GetS(888) then
                table.remove(srcTab, index)
              end
            end
          end
          break
        end
      end
    end
  end
  
  local yPos = 0
  local totalYPos = 0
  local tmpContents = deep_copy_table(contents)
  if not GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):isHistroyList() then
    downloadCollectMapArchiveChangedDeleteMenu(statusEnum, tmpContents)
  end
  
  local function changeSceneEditorCheck(srcTab)
    local idx
    if worldInfo and worldInfo.worldid then
      for index = 1, #srcTab do
        if srcTab[index] == "changeSceneEditor" then
          idx = index
          if check_apiid_ver_conditions(ns_version.Switch_Mode, false) and (worldInfo.worldtype == 4 or worldInfo.worldtype == 5) and worldInfo.editorSceneSwitch ~= 1 then
            idx = nil
          end
          break
        end
      end
    end
    if idx then
      table.remove(srcTab, idx)
    end
  end
  
  changeSceneEditorCheck(tmpContents)
  if not isCanEdit(mapDetailInfo) then
    filterCannotEditMenu(tmpContents)
  end
  local reverseTab = revertTable(tmpContents)
  local settingSize = #reverseTab
  for index = 1, 6 do
    local ItemUI = self:GetChild("Item" .. index, self.SettingOperatingUIContent)
    if index <= settingSize then
      ItemUI:Enable()
      local settingConfig = reverseTab[index]
      disableItem(ItemUI, settingConfig, statusEnum)
      self:RefreshSettingPanelContentItem(settingConfig, ItemUI)
      ItemUI:Show()
      ItemUI:SetPoint("bottomleft", self.SettingOperatingUIContent:GetName(), "bottomleft", 2, yPos)
      yPos = yPos - 60
    else
      ItemUI:Hide()
    end
  end
  self:SetSettingPanelSize(settingSize * 60)
end

function MapDetailInfoView:SetSettingPanelSize(yPos)
  self:GetChild("Bkg", self.SettingOperatingUI):SetHeight(yPos)
  self.SettingOperatingUI:SetHeight(yPos)
end

function MapDetailInfoView:RefreshSettingPanelContentItem(settingConfig, itemUI)
  local title = self:GetChild("Title", itemUI)
  local icon = self:GetChild("TitleIcon", itemUI)
  local bkg2 = self:GetChild("Bkg2", itemUI)
  local select_icon = self:GetChild("SelectIcon", itemUI)
  select_icon:Hide()
  bkg2:Hide()
  if settingConfig == "backupBtn" then
    title:SetText(GetS(4000))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_backupandrestore_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.BACKUP_RECOVER)
  elseif settingConfig == "materialBtn" then
    title:SetText(GetS(4770))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_material_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.MATERIAL)
  elseif settingConfig == "deleteMapBtn" then
    title:SetText(GetS(30000))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_delete_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.DELETE)
  elseif settingConfig == "editModeBtn" then
    title:SetText(GetS(34003))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_input_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.EDIT_MODE_START)
  elseif settingConfig == "cancelUploadBtn" then
    title:SetText(GetS(16118))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_shield_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.CANCEL_UPLOAD)
  elseif settingConfig == "cloudArchiveDeleteBtn" then
    title:SetText(GetS(55181))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_shield_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.ClOUD_ARCHIVE_DELETE)
  elseif settingConfig == "appealBtn" then
    title:SetText(GetS(10630))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_tipoff_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.APPEAL)
  elseif settingConfig == "unreview" then
    title:SetText(GetS(10651))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_audit_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.UNREVIEW)
  elseif settingConfig == "videoexport" then
    title:SetText(GetS(7590))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_video_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.VIDEO_EXPORT)
  elseif settingConfig == "uncollect" then
    title:SetText(GetS(498))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_unlike_white.png")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.UNCOLLECT)
  elseif settingConfig == "resourceCenter" then
    title:SetText(GetS(20117))
    icon:SetTextureHuiresXml("ui/mobile/texture2/operate.xml")
    icon:SetTexUV("icon_resource_library")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.ResourceCenter)
  elseif settingConfig == "template" then
    title:SetText(GetS(25217))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_mould_grey")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.Template)
  elseif settingConfig == "changeSceneEditor" then
    title:SetText(GetS(300363))
    icon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    icon:SetTexUV("icon_change_sceneEditor")
    itemUI:SetClientUserData(0, self.define.SettingContentEvent.ChangeSceneEditor)
  end
end

function MapDetailInfoView:RefreshSelectedStatusForSettingCell(selectedCell)
  local cellSet = {
    self:GetChild("Item1", self.SettingOperatingUIContent),
    self:GetChild("Item2", self.SettingOperatingUIContent),
    self:GetChild("Item3", self.SettingOperatingUIContent),
    self:GetChild("Item4", self.SettingOperatingUIContent),
    self:GetChild("Item5", self.SettingOperatingUIContent),
    self:GetChild("Item6", self.SettingOperatingUIContent)
  }
  for i = 1, 6 do
    if cellSet[i]:IsShown() then
      self:GetChild("Bkg2", selectedCell):Show()
      self:GetChild("SelectIcon", selectedCell):Show()
      if cellSet[i] ~= selectedCell then
        self:GetChild("Bkg2", cellSet[i]):Hide()
        self:GetChild("SelectIcon", cellSet[i]):Hide()
      end
    end
  end
end

function MapDetailInfoView:ClearSelectedStatusForSettingCell()
  local cellSet = {
    self:GetChild("Item1", self.SettingOperatingUIContent),
    self:GetChild("Item2", self.SettingOperatingUIContent),
    self:GetChild("Item3", self.SettingOperatingUIContent),
    self:GetChild("Item4", self.SettingOperatingUIContent),
    self:GetChild("Item5", self.SettingOperatingUIContent),
    self:GetChild("Item6", self.SettingOperatingUIContent)
  }
  for i = 1, 6 do
    self:GetChild("Bkg2", cellSet[i]):Hide()
    self:GetChild("SelectIcon", cellSet[i]):Hide()
  end
end

function MapDetailInfoView:reFreshUploadAndDownloadProgress(owid)
  local isMineCloud = GetInst("CloudArchiveService"):IsMyCloudArchive(owid)
  if isMineCloud then
    return
  end
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo ~= nil then
    local isDownLoad = GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
    local isMyMapArchive = GetInst("lobbyDataManager"):IsMyOwnMapArchive(worldInfo)
    local upLoadBtn = self:GetChild("UploadBtn", self.introduceTab)
    local loadDownloadBkg = self:GetChild("ProgressBarBkg", self.PauseDownLoadBtn)
    local loadDownloadBar = self:GetChild("UploadProgressTex", self.PauseDownLoadBtn)
    if worldInfo.openpushtype == 6 then
      loadDownloadBkg = self:GetChild("ProgressBarBkg", self.ResumDownLoadBtn)
      loadDownloadBar = self:GetChild("UploadProgressTex", self.ResumDownLoadBtn)
    end
    if isMyMapArchive then
      if worldInfo.openpushtype == 1 then
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
        self:GetChild("ProgressBarBkg", upLoadBtn):Show()
        self:GetChild("UploadProgressTex", upLoadBtn):Show()
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(1 * worldInfo.openpushprocess * self.ProgressBarBkgTexScale)
      elseif worldInfo.openpushtype == 2 then
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
        self:GetChild("ProgressBarBkg", upLoadBtn):Show()
        self:GetChild("UploadProgressTex", upLoadBtn):Show()
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0.68 * worldInfo.openpushprocess * self.ProgressBarBkgTexScale)
      elseif worldInfo.open == 0 then
        if worldInfo.openpushtype == 0 or worldInfo.openpushtype == 3 then
          self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
          self:GetChild("ProgressBarBkg", upLoadBtn):Hide()
          self:GetChild("UploadProgressTex", upLoadBtn):Hide()
        end
      elseif 0 <= worldInfo.open and (worldInfo.open == 2 or worldInfo.openpushtype == 0 or worldInfo.openpushtype == 3) then
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
        self:GetChild("ProgressBarBkg", upLoadBtn):Hide()
        self:GetChild("UploadProgressTex", upLoadBtn):Hide()
      end
    end
    self.PauseDownLoadBtn:Hide()
    self.ResumDownLoadBtn:Hide()
    loadDownloadBkg:Hide()
    loadDownloadBar:Hide()
    if IsNewbieWorld(worldInfo.worldid) then
      self.PauseDownLoadBtn:Hide()
      self.ResumDownLoadBtn:Hide()
    elseif isDownLoad then
      if worldInfo.openpushtype >= 4 then
        loadDownloadBkg:Show()
        loadDownloadBar:Show()
        local process = worldInfo.openpushprocess
        loadDownloadBar:SetWidth(1.82 * process)
        if worldInfo.openpushtype == 4 or worldInfo.openpushtype == 5 then
          self.PauseDownLoadBtn:Show()
          self.StartGameBtn:Hide()
          upLoadBtn:Hide()
        elseif worldInfo.openpushtype == 6 then
          self.ResumDownLoadBtn:Show()
          self.StartGameBtn:Hide()
        end
      end
    elseif 0 < worldInfo.open and worldInfo.openpushtype >= 4 then
      local process = AccountManager:checkLoadWorld(worldInfo.worldid)
      loadDownloadBar:SetWidth(1.82 * process)
      loadDownloadBkg:Show()
      loadDownloadBar:Show()
      if worldInfo.openpushtype == 4 or worldInfo.openpushtype == 5 then
        self.PauseDownLoadBtn:Show()
        upLoadBtn:Hide()
      elseif worldInfo.openpushtype == 6 then
        self.PauseDownLoadBtn:Hide()
        self.StartGameBtn:Hide()
        self.ResumDownLoadBtn:Show()
      end
    end
    self.StartGameBtn:SetClientUserData(0, 1)
    local process = AccountManager:checkLoadWorld(worldInfo.worldid)
    if GetIsStartDownload() and 100 <= process then
      SetIsStartDownload(false)
      Snapshot:updateSnapshotInfo(worldInfo.worldid)
    end
    if isDownLoad and worldInfo.openpushtype >= 4 and worldInfo.openpushtype == 6 then
      self.StartGameBtn:SetClientUserData(0, 2)
      self:GetChild("Name", self.StartGameBtn):SetText(GetS(888))
    end
    if 0 < worldInfo.open and (worldInfo.openpushtype == 3 or worldInfo.openpushtype == 6) then
      self.StartGameBtn:SetClientUserData(0, 2)
      self:GetChild("Name", self.StartGameBtn):SetText(GetS(888))
    end
  else
  end
end

function MapDetailInfoView:reFreshUploadBtnStatus(text)
  local upLoadBtn = self:GetChild("UploadBtn", self.introduceTab)
  self:GetChild("Text", upLoadBtn):SetText(text)
end

function MapDetailInfoView:DynamicFreshBottomOperatorBtnPosition()
  local btns = {
    self.LikeBtn,
    self.DislikeBtn,
    self.CommentBtn,
    self.BackupBtn,
    self.ShareBtn,
    self.PluginBtn,
    self.UploadBtn,
    self.DataBtn,
    self.TranslateBtn,
    self.SelectLangBtn,
    self.CloudArchiveUploadBtn,
    self.CloudArchiveSettingBtn,
    self.CloudArchiveDownloadBtn,
    self.CloudArchiveActivedBtn
  }
  local btnShow = {}
  for index, value in ipairs(btns) do
    if value.IsShown and value:IsShown() then
      table.insert(btnShow, value)
    end
  end
  local xPos = 28
  local xDelta = 78
  local btnNum = #btnShow
  if 6 < btnNum then
    xDelta = 67
  end
  for index, value in ipairs(btnShow) do
    if value.SetPoint then
      value:SetPoint("topleft", self.introduceTab:GetName(), "topleft", xPos, 399)
      xPos = xPos + xDelta
    end
    local text = self:GetChild("Text", value)
    if 6 < btnNum then
      text:SetFontSize(16)
    else
      text:SetFontSize(18)
    end
  end
  if self.StartGameBtn:IsShown() then
    if self.StartOnlineGameBtn:IsShown() then
      self.StartGameBtn:SetPoint("left", self.SettingBtn:GetName(), "right", 10, 0)
      self.StartOnlineGameBtn:SetPoint("left", self.StartGameBtn:GetName(), "right", 10, 0)
    else
      self.StartGameBtn:SetPoint("left", self.SettingBtn:GetName(), "right", 78, 0)
    end
  end
  if self.PauseDownLoadBtn:IsShown() then
    if self.StartOnlineGameBtn:IsShown() then
      self.PauseDownLoadBtn:SetPoint("left", self.SettingBtn:GetName(), "right", 10, 0)
      self.StartOnlineGameBtn:SetPoint("left", self.PauseDownLoadBtn:GetName(), "right", 10, 0)
    else
      self.PauseDownLoadBtn:SetPoint("left", self.SettingBtn:GetName(), "right", 78, 0)
    end
  end
end

function MapDetailInfoView:DynamicFreshMapTag()
  local tags = {
    self.ModTag,
    self.MaterialTag,
    self.EducationTag,
    self.TempMapTypeTag,
    self.IsTempBuyTag,
    self.IsTempCreateTag
  }
  local tagShow = {}
  for index, value in ipairs(tags) do
    if value.IsShown and value:IsShown() then
      table.insert(tagShow, value)
    end
  end
  local xPos = 30
  for index, value in ipairs(tagShow) do
    if value.SetPoint then
      value:SetPoint("topleft", self.introduceTab:GetName(), "topleft", xPos, 250)
      xPos = xPos + 70
    end
  end
end

function MapDetailInfoView:RefreshCommentCount(count)
  if count and 0 < count then
    self.CommentCount:SetText(count)
  else
    self.CommentCount:SetText(GetS(32034))
  end
end

function MapDetailInfoView:ShowCommentBtn(isShow)
  if isShow then
    self.CommentBtn:Show()
  else
    self.CommentBtn:Hide()
  end
end

function MapDetailInfoView:DisableMapComment()
end

function MapDetailInfoView:ReqCommentInfo(owid)
  GetInst("CommentSystemService"):ReqCommentInfo(owid, function(cStatus, count)
    if cStatus == 3 then
      self:RefreshCommentCount(count)
    else
      self:RefreshCommentCount(0)
    end
  end)
end

function MapDetailInfoView:RefreshMapPic(thumbnail)
  local pic = self:GetChild("Pic", self.introduceTab)
  if thumbnail and thumbnail ~= "" then
    self.thumbinail = thumbnail
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(thumbnail)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    ns_http.func.downloadPng(thumbnail, thumbnail_, nil, pic:GetName())
  end
end

function MapDetailInfoView:InitHideAllBottomOperatorBtn()
  local btns = {
    self.LikeBtn,
    self.DislikeBtn,
    self.CommentBtn,
    self.BackupBtn,
    self.ShareBtn,
    self.PluginBtn,
    self.UploadBtn,
    self.DataBtn,
    self.TranslateBtn,
    self.SelectLangBtn,
    self.CloudArchiveUploadBtn,
    self.CloudArchiveSettingBtn,
    self.CloudArchiveDownloadBtn,
    self.CloudArchiveActivedBtn
  }
  for index, bt in ipairs(btns) do
    bt:Hide()
  end
  self.StarCloudArchiveBtn:Hide()
  self.CloudArchiveSettingBtn:Hide()
  self.StarOnlineBtn:Hide()
  self.StartGameBtn:Hide()
end

function MapDetailInfoView:HideDetailBtn()
  self.PluginBtn:Hide()
  self.ShareBtn:Hide()
  self.UploadBtn:Hide()
  self.TranslateBtn:Hide()
  self.SelectLangBtn:Hide()
  self.LikeBtn:Hide()
  self.DislikeBtn:Hide()
  self.CommentBtn:Hide()
  self.DataBtn:Hide()
  self.BackupBtn:Hide()
  self.StartOnlineGameBtn:Hide()
  self.StartGameBtn:Hide()
  self.CloudArchiveUploadBtn:Hide()
  self.CloudArchiveSettingBtn:Hide()
  self.CloudArchiveActivedBtn:Hide()
  self.CloudArchiveDownloadBtn:Hide()
end

function MapDetailInfoView:RefreshStandModeSetting()
  local yPos = 0
  for index = 1, 6 do
    local ItemUI = self:GetChild("Item" .. index, self.SettingOperatingUIContent)
    if index == 2 then
      ItemUI:Enable()
      ItemUI:Show()
      ItemUI:SetPoint("bottomleft", self.SettingOperatingUIContent:GetName(), "bottomleft", 2, yPos)
      yPos = yPos - 60
      self:RefreshSettingPanelContentItem("deleteMapBtn", ItemUI)
      self:SetSettingPanelSize(60)
    else
      ItemUI:Hide()
    end
  end
end

function MapDetailInfoView:IsCloudArchiveMap(worldid)
  if GetInst("CloudArchiveService"):IsMyCloudArchive(worldid) then
    return true
  else
    return false
  end
end

function MapDetailInfoView:ReqLoadCloudArchiveInfoToRefresh(uin, room_k, refreshData)
  GetInst("CloudArchiveService"):ReqLoadCloudArchiveInfo(uin, room_k, function(fullData)
    if fullData then
      self:SetCurrentCloudMapInfo(fullData, refreshData)
    else
      self:SetCurrentCloudMapInfo_Delete(uin, refreshData.cloudArchiveData and refreshData.cloudArchiveData.room_name or "", "")
    end
  end)
end

function MapDetailInfoView:HideNotCloudArchiveBtn()
  self.PluginBtn:Hide()
  self.UploadBtn:Hide()
  self.ShareBtn:Hide()
  self.PauseDownLoadBtn:Hide()
  self.TranslateBtn:Hide()
  self.SelectLangBtn:Hide()
  self.StartOnlineGameBtn:Hide()
  self.StartGameBtn:Hide()
end

function MapDetailInfoView:RefreshCloudArchiveDetail(worldid)
  self:HideNotCloudArchiveBtn()
  self.CloudArchiveSettingBtn:Show()
  self:UpdateCloudArchiveActivedBtn(worldid)
end

function MapDetailInfoView:UpdateCloudArchiveUploadBtn(worldid, refreshData)
  local serverMapInfo = refreshData.serverMapData
  local isAvailableStatus = true
  local downloadBtnState
  if type(serverMapInfo) == "userdata" then
    local state = GetMapDownloadBtnState(serverMapInfo)
    if not state then
      isAvailableStatus = false
    end
    downloadBtnState = state.isWaiting and 5 or state.buttontype
    if not downloadBtnState then
      isAvailableStatus = false
    end
    if downloadBtnState == DOWNBTN_DOWNLOAD or downloadBtnState == DOWNBTN_CONTINUE_DOWNLOAD then
      isAvailableStatus = false
    end
  end
  local invalidList = {
    MapStatusEnum.APPEAL,
    MapStatusEnum.BAN,
    MapStatusEnum.REVIEW,
    MapStatusEnum.RE_EXAMINE,
    MapStatusEnum.CANMODIFY,
    MapStatusEnum.CLEANED
  }
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  for index, value in ipairs(invalidList) do
    if mapArchiveStatus.enum == value then
      isAvailableStatus = false
    end
  end
  local isMine = GetInst("CloudArchiveService"):IsMyCloudArchive(worldid)
  if isAvailableStatus == false then
    DebugCloudArchiveLog("map downloadBtnState is invalid", downloadBtnState, mapArchiveStatus.enum)
    self.CloudArchiveUploadBtn:Hide()
    self.CloudArchiveDownloadBtn:Hide()
    if isMine and downloadBtnState == DOWNBTN_DOWNLOAD or downloadBtnState == DOWNBTN_CONTINUE_DOWNLOAD then
    else
      return
    end
  end
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  self.CloudArchiveDownloadBtn:Hide()
  if isMine or IsStandAloneMode() then
    self.CloudArchiveUploadBtn:Hide()
    if isMine and not IsStandAloneMode() and (mapArchiveStatus.enum == MapStatusEnum.UPLOADED or mapArchiveStatus.enum == MapStatusEnum.SAVED) then
      local activeStatus = GetInst("CloudArchiveService"):GetArchiveStatus(worldid)
      activeStatus = tonumber(activeStatus)
      if activeStatus == 0 then
        self.CloudArchiveDownloadBtn:Show()
      end
    end
  else
    local isNewbieWorld = IsNewbieWorld(worldid)
    if isNewbieWorld then
      self.CloudArchiveUploadBtn:Hide()
    elseif mapArchiveStatus and (mapArchiveStatus.enum == MapStatusEnum.DOWNLOAD or mapArchiveStatus.videoMode) then
      self.CloudArchiveUploadBtn:Hide()
    else
      local worldDesc = AccountManager:findWorldDesc(worldid)
      if worldDesc and worldDesc.openpushtype <= OPENPUSH_UPLOAD_PAUSED then
        self.CloudArchiveUploadBtn:Show()
      end
      self:refreshCloudArchiveUploadAndDownloadProgress(worldid)
    end
  end
end

function MapDetailInfoView:ShowCloudArchiveDownloadBtn(isShow)
  if isShow then
    self.CloudArchiveDownloadBtn:Show()
  else
    self.CloudArchiveDownloadBtn:Hide()
  end
end

function MapDetailInfoView:HideCloudArchiveBtn()
  self.CloudArchiveUploadBtn:Hide()
  self.CloudArchiveActivedBtn:Hide()
  self.CloudArchiveDownloadBtn:Hide()
end

function MapDetailInfoView:UpdateCloudArchiveActivedBtn(worldid)
  local status = GetInst("CloudArchiveService"):GetArchiveStatus(worldid)
  status = tonumber(status)
  local isBan = false
  if GetInst("lobbyDataManager"):CheckMapIsBan(worldid) or GetInst("lobbyDataManager"):CheckMapIsAppeal(worldid) then
    isBan = true
    status = 0
  end
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  self:UpdateCloudArchiveActivedBtnByStatus(status)
  self:UpdateCloudArchiveStartBtnByStatus(status)
  if isBan then
    self:UpdateArchivePicTagBg(GetS(32042), MapStatusEnum.BAN)
    self:UpdateCloudArchiveStartBtn_Ban()
    self:GetChild("Pic", self.introduceTab):SetTexture("ui/snap_jubao.png")
  else
    self:UpdateCloudArchiveActivedTagByStatus(status)
  end
end

function MapDetailInfoView:UpdateCloudArchiveActivedBtnByStatus(status)
  if status == 1 then
    self:GetChild("Text", self.CloudArchiveActivedBtn):SetText(GetS(55172))
    self.CloudArchiveActivedBtn:Show()
  else
    self.CloudArchiveActivedBtn:Hide()
  end
end

function MapDetailInfoView:UpdateCloudArchiveActivedTagByStatus(status)
  local cloudTagName = GetS(55157)
  local mapStatusEnum
  if status == 1 then
    cloudTagName = GetS(55170)
    mapStatusEnum = MapStatusEnum.CLOUD_ARCHIVE_ACTIVE
  else
    mapStatusEnum = MapStatusEnum.CLOUD_ARCHIVE_UNACTIVE
  end
  self:UpdateArchivePicTagBg(cloudTagName, mapStatusEnum)
end

function MapDetailInfoView:UpdateCloudArchiveActivedTagStatusDelete(status)
  local cloudTagName = GetS(20583)
  local mapStatusEnum = MapStatusEnum.BAN
  self:UpdateArchivePicTagBg(cloudTagName, mapStatusEnum)
end

function MapDetailInfoView:UpdateArchivePicTagBg(statusText, mapStatusEnum)
  if statusText and statusText ~= "" then
    if not self.statusText2 then
      self.statusText2 = self:GetChild("StatusText2", self.introduceTab)
    end
    self.StatusIcon2:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
    if mapStatusEnum == MapStatusEnum.REVIEW then
      self.StatusIcon2:SetTexUV("label_information_purple")
    elseif mapStatusEnum == MapStatusEnum.UPLOADED then
      self.StatusIcon2:SetTexUV("label_information_green")
    elseif mapStatusEnum == MapStatusEnum.SAVED then
      self.StatusIcon2:SetTexUV("label_information_bg")
    elseif mapStatusEnum == MapStatusEnum.CANMODIFY then
      self.StatusIcon2:SetTexUV("label_information_share")
    elseif mapStatusEnum == MapStatusEnum.RE_EXAMINE then
      self.StatusIcon2:SetTexUV("label_information_download")
    elseif mapStatusEnum == MapStatusEnum.APPEAL then
      self.StatusIcon2:SetTexUV("label_information_red")
    elseif mapStatusEnum == MapStatusEnum.BAN then
      self.StatusIcon2:SetTexUV("label_information_grey")
    elseif mapStatusEnum == MapStatusEnum.CLOUD_ARCHIVE_ACTIVE then
      self.StatusIcon2:SetTexUV("label_information_actived")
    elseif mapStatusEnum == MapStatusEnum.CLOUD_ARCHIVE_UNACTIVE then
      self.StatusIcon2:SetTexUV("label_information_unactived")
    end
    local absWdith = self.StatusText2:GetTextExtentWidth(statusText)
    local absHeight = self.StatusText2:GetTextExtentHeight(statusText)
    local scale = UIFrameMgr:GetScreenScale()
    local realWidth = math.ceil(absWdith / scale)
    local realHeight = math.ceil(absHeight / scale)
    self.StatusText2:Clear()
    self.StatusText2:SetSize(250, 29)
    self.StatusText2:SetText(statusText, 255, 255, 255)
    self.StatusIcon2:SetWidth(realWidth + 12)
    self.StatusText2:Show()
    self.StatusIcon2:Show()
  else
    self.StatusText2:Hide()
    self.StatusIcon2:Hide()
  end
end

function MapDetailInfoView:UpdateCloudArchiveStartBtnByStatus(status, isMyMap)
  self.StarCloudArchiveBtn:Show()
  if IsStandAloneMode() then
    self.StarCloudArchiveBtn:SetGray(true)
  else
    self.StarCloudArchiveBtn:SetGray(false)
  end
  self.StarCloudArchiveBtn:Enable()
  if status == 1 then
    self:GetChild("Name", self.StarCloudArchiveBtn):SetText(GetS(55191))
    self.StarCloudArchiveBtn:SetClientUserData(0, 1)
  elseif isMyMap == false then
    self:GetChild("Name", self.StarCloudArchiveBtn):SetText(GetS(55191))
    self.StarCloudArchiveBtn:SetClientUserData(0, 1)
    self.StarCloudArchiveBtn:SetGray(true)
    self.StarCloudArchiveBtn:Disable()
  else
    self:GetChild("Name", self.StarCloudArchiveBtn):SetText(GetS(55175))
    self.StarCloudArchiveBtn:SetClientUserData(0, 1)
  end
end

function MapDetailInfoView:UpdateCloudArchiveStartBtn_Ban()
  self:GetChild("Name", self.StarCloudArchiveBtn):SetText(GetS(55175))
  self.StarCloudArchiveBtn:SetClientUserData(0, 1)
  self.StarCloudArchiveBtn:SetGray(true)
  self.StarCloudArchiveBtn:Disable()
end

function MapDetailInfoView:SetSettingBtnVisiable(isshow)
  if isshow then
    self.SettingBtn:Show()
  else
    self.SettingBtn:Hide()
  end
end

function MapDetailInfoView:SetCurrentPLayerCountText(isshow, cur, max)
  local playerCountText = self:GetChild("PlayerCountText", self.introduceTab)
  local PlayerCountIcon = self:GetChild("PlayerCountIcon", self.introduceTab)
  if isshow then
    PlayerCountIcon:Show()
    playerCountText:Show()
    playerCountText:SetText(tostring(cur or 0) .. "/" .. tostring(max))
  else
    PlayerCountIcon:Hide()
    playerCountText:Hide()
  end
end

function MapDetailInfoView:SetCurrentCloudMapInfo(fullData, localMapInfo)
  local isMyMap = true
  local o_uin = getRoomUinAndRoomID(fullData._k_)
  if o_uin ~= AccountManager:getUin() then
    isMyMap = false
  end
  localMapInfo.realowneruin = o_uin
  self:UpdateCloudArchiveStartBtnByStatus(fullData.stat, isMyMap)
  self:UpdateCloudArchiveActivedTagByStatus(fullData.stat)
  self:SetCurrentPLayerCountText(true, fullData.player_count, fullData.player_max)
  if fullData.block_start == 1 then
    self:UpdateArchivePicTagBg(GetS(32042), MapStatusEnum.BAN)
    self.StarCloudArchiveBtn:SetClientUserData(0, 1)
    self.StarCloudArchiveBtn:SetGray(true)
    self.StarCloudArchiveBtn:Disable()
    self:GetChild("Pic", self.introduceTab):SetTexture("ui/snap_jubao.png")
  end
  local headBtn = self:GetChild("HeadBtn", self.introduceTab)
  local headName = self:GetChild("Name", self.introduceTab)
  
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      t_exhibition.setRetToPoolByUin(ret, o_uin)
      local profile = ret.profile
      if profile then
        local playerInfo = {}
        if profile.RoleInfo then
          playerInfo.NickName = profile.RoleInfo.NickName or ""
          playerInfo.SkinID = profile.RoleInfo.SkinID or 0
          playerInfo.Model = profile.RoleInfo.Model or 0
          if 0 >= playerInfo.Model then
            playerInfo.Model = 2
          end
          localMapInfo.realNickName = playerInfo.NickName
          localMapInfo.realModel = playerInfo.Model
        end
        HeadCtrl:SetPlayerHeadByUin(self:GetChild("Icon", headBtn):GetName(), o_uin, playerInfo.Model, playerInfo.SkinID)
      end
      self:SetCurrentCloudMapNameDesc(fullData, localMapInfo)
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(o_uin, callBack, nil)
end

function MapDetailInfoView:SetCurrentCloudMapInfo_Delete(o_uin, room_name, room_desc)
  self:UpdateCloudArchiveStartBtnByStatus(0, false)
  self:UpdateCloudArchiveActivedTagStatusDelete(0)
  self:SetCurrentPLayerCountText(false)
  local MapName = getglobal("MapDetailInfoContentPanelIntroduceBtnMapName")
  MapName:SetText(room_name)
  local headBtn = self:GetChild("HeadBtn", self.introduceTab)
  local headName = self:GetChild("Name", self.introduceTab)
  self:GetChild("Pic", self.introduceTab):SetTexture("ui/snap_empty.png")
  
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      t_exhibition.setRetToPoolByUin(ret, o_uin)
      local profile = ret.profile
      if profile then
        local playerInfo = {}
        if profile.RoleInfo then
          playerInfo.NickName = profile.RoleInfo.NickName or ""
          playerInfo.SkinID = profile.RoleInfo.SkinID or 0
          playerInfo.Model = profile.RoleInfo.Model or 0
          if 0 >= playerInfo.Model then
            playerInfo.Model = 2
          end
        end
        HeadCtrl:SetPlayerHeadByUin(self:GetChild("Icon", headBtn):GetName(), o_uin, playerInfo.Model, playerInfo.SkinID)
        G_VipNamePreFixEntrency(headName, o_uin, playerInfo.NickName .. ":" .. GetS(178), {
          r = 224,
          g = 220,
          b = 202
        })
      end
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(o_uin, callBack, nil)
end

function MapDetailInfoView:SetCurrentCloudMapNameDesc(fullData, localMapInfo)
  local MapName = getglobal("MapDetailInfoContentPanelIntroduceBtnMapName")
  MapName:SetText(fullData.room_name or fullData.map_name or fullData.origin_name)
  local headBtn = self:GetChild("HeadBtn", self.introduceTab)
  local headName = self:GetChild("Name", self.introduceTab)
  local memoText = fullData.room_memo
  local nameStr = Utf8StringSub(ReplaceFilterString(localMapInfo.realNickName), 7)
  if memoText == "" then
    nameStr = nameStr .. ":" .. GetS(178)
  else
    local towLinesMemoText = string.gsub(memoText, "\n", " ")
    nameStr = nameStr .. ":" .. towLinesMemoText
  end
  G_VipNamePreFixEntrency(headName, localMapInfo.realowneruin, nameStr, {
    r = 224,
    g = 220,
    b = 202
  })
end

function MapDetailInfoView:refreshCloudArchiveUploadAndDownloadProgress(owid)
  local copyIsUploading, copyid = GetInst("CloudArchiveService"):CheckThisMapHasUploadingCopy(owid)
  local upLoadBtn = self:GetChild("CloudArchiveUploadBtn", self.introduceTab)
  local upLoadBtnText = self:GetChild("Text", upLoadBtn)
  if not copyIsUploading then
    upLoadBtnText:SetText(GetS(55157))
    self:GetChild("ProgressBarBkg", upLoadBtn):Hide()
    self:GetChild("UploadProgressTex", upLoadBtn):Hide()
    DebugCloudArchiveLog("refreshCloudArchiveUploadAndDownloadProgress not copyUploading")
    return
  end
  owid = copyid
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo ~= nil then
    local isDownLoad = GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
    local isMyMapArchive = GetInst("lobbyDataManager"):IsMyOwnMapArchive(worldInfo)
    if worldInfo.openpushtype == OPENPUSH_DOWNLOAD_PAUSED then
    end
    DebugCloudArchiveLog("refreshCloudArchiveUploadAndDownloadProgress openpushtype:", worldInfo.openpushtype, "open:", worldInfo.open, worldInfo.openpushprocess)
    local processScale = 0.9
    upLoadBtnText:SetText(GetS(55157))
    if isMyMapArchive then
      if worldInfo.openpushtype == OPENPUSH_UPLOADING then
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
        self:GetChild("ProgressBarBkg", upLoadBtn):Show()
        self:GetChild("UploadProgressTex", upLoadBtn):Show()
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(1 * worldInfo.openpushprocess * self.ProgressBarBkgTexScale * processScale)
        upLoadBtnText:SetText(GetS(970))
      elseif worldInfo.openpushtype == OPENPUSH_UPLOAD_PAUSED then
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
        self:GetChild("ProgressBarBkg", upLoadBtn):Show()
        self:GetChild("UploadProgressTex", upLoadBtn):Show()
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0.68 * worldInfo.openpushprocess * self.ProgressBarBkgTexScale * processScale)
        upLoadBtnText:SetText(GetS(970))
      elseif worldInfo.open == 0 then
        if worldInfo.openpushtype == OPENPUSH_CLEAR or worldInfo.openpushtype == OPENPUSH_EMPTYWORLD then
          self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
          self:GetChild("ProgressBarBkg", upLoadBtn):Hide()
          self:GetChild("UploadProgressTex", upLoadBtn):Hide()
        end
      elseif worldInfo.open >= 0 and (worldInfo.open == 2 or worldInfo.openpushtype == OPENPUSH_CLEAR or worldInfo.openpushtype == OPENPUSH_EMPTYWORLD) then
        self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
        self:GetChild("ProgressBarBkg", upLoadBtn):Hide()
        self:GetChild("UploadProgressTex", upLoadBtn):Hide()
      end
    end
  else
  end
end

function MapDetailInfoView:refreshCloudArchiveDownloadAndDownloadProgress(owid, percent, download_Status)
  local cur_worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  if cur_worldid ~= owid then
    return
  end
  if not (owid == nil or percent) or not download_Status then
    download_Status, percent = GetInst("CloudArchiveService"):GetArchiveDownloadStatus(owid)
  end
  local isDownloading = GetInst("CloudArchiveService"):CheckThisArchiveDownloading(owid)
  local upLoadBtn = self:GetChild("CloudArchiveDownloadBtn", self.introduceTab)
  if not isDownloading then
    self:GetChild("ProgressBarBkg", upLoadBtn):Hide()
    self:GetChild("UploadProgressTex", upLoadBtn):Hide()
    self:updataCloudarchiveDownloadButtonBg(true)
    return
  end
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo ~= nil then
    local isDownLoad = GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
    local isMyMapArchive = GetInst("lobbyDataManager"):IsMyOwnMapArchive(worldInfo)
    if download_Status == Enum_CloudArchive.DownloadStatus.Downloading or download_Status == Enum_CloudArchive.DownloadStatus.ReqBackup then
      self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
      self:GetChild("ProgressBarBkg", upLoadBtn):Show()
      self:GetChild("UploadProgressTex", upLoadBtn):Show()
      self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(1 * percent * self.ProgressBarBkgTexScale)
    else
      self:GetChild("UploadProgressTex", upLoadBtn):SetWidth(0)
      self:GetChild("ProgressBarBkg", upLoadBtn):Hide()
      self:GetChild("UploadProgressTex", upLoadBtn):Hide()
    end
  else
  end
end

function MapDetailInfoView:updataCloudarchiveDownloadButtonText(text)
  local upLoadBtn = self:GetChild("CloudArchiveDownloadBtn", self.introduceTab)
  local upLoadBtnText = self:GetChild("Text", upLoadBtn)
  upLoadBtnText:SetText(text)
end

function MapDetailInfoView:updataCloudarchiveDownloadButtonBg(isNormalStatus)
  local upLoadBtn = self:GetChild("CloudArchiveDownloadBtn", self.introduceTab)
  local NormalImg = self:GetChild("Normal", upLoadBtn)
  local PushedBGImg = self:GetChild("PushedBG", upLoadBtn)
  NormalImg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
  PushedBGImg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
  local bgPath = "btn_circle_blue."
  if isNormalStatus then
    bgPath = "btn_circle_blue"
  else
    bgPath = "btn_circle_red"
  end
  NormalImg:SetTexUV(bgPath)
  PushedBGImg:SetTexUV(bgPath)
end

function MapDetailInfoView:setCloudArchiveButtonGray(isGray)
  local function SetButtonGray(buttonNode, isGray)
    self:GetChild("Normal", buttonNode):SetGray(isGray)
  end
  
  SetButtonGray(self.StarCloudArchiveBtn, isGray)
  SetButtonGray(self.CloudArchiveSettingBtn, isGray)
  SetButtonGray(self.CloudArchiveActivedBtn, isGray)
  SetButtonGray(self.SettingBtn, isGray)
end
