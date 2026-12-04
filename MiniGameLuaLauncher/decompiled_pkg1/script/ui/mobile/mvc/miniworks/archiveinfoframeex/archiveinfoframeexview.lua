local ArchiveInfoFrameExView = Class("ArchiveInfoFrameExView", ClassList.UIBaseView)

function ArchiveInfoFrameExView:Create(param)
  return ClassList.ArchiveInfoFrameExView.new(param)
end

local function getName(subfix)
  local prefix = "ArchiveInfoFrameEx"
  return prefix .. subfix
end

function ArchiveInfoFrameExView:Init(param)
  self.define.MaxCarouselPlaneItem = 10
  self.widget = {}
  self.data = {}
  self.widget.TagBkg = getglobal(getName("FrameTagBkg"))
  self.widget.TagName = getglobal(getName("FrameTagName"))
  self.widget.WorkSapceBtn = getglobal(getName("WorkSapce"))
  self.widget.WorkSapceBtnName = getglobal(getName("WorkSapceName"))
  self.widget.WorkSapceBtnBg1 = getglobal(getName("WorkSapceBg1"))
  self.widget.WorkSapceBtnBg2 = getglobal(getName("WorkSapceBg2"))
  self.widget.MapName = getglobal(getName("BodyRightMapName"))
  self.widget.Recommend = getglobal(getName("BodyRightRecommend"))
  self.widget.RecommendTips = getglobal(getName("BodyRightRecommendTips"))
  self.widget.AuthorName = getglobal(getName("BodyRightMapDetailsName"))
  self.widget.CountryFlag = getglobal(getName("BodyRightMapDetailsCountryFlag"))
  self.widget.ProductNums = getglobal(getName("BodyRightMapDetailsNums"))
  self.widget.MiniNumber = getglobal(getName("BodyRightMapDetailsMini"))
  self.widget.HeadBtn = getglobal(getName("BodyRightMapDetailsHeadBtn"))
  self.widget.Follow = getglobal(getName("BodyRightMapDetailsTakeBtn01"))
  self.widget.UnFollow = getglobal(getName("BodyRightMapDetailsTakeBtn02"))
  self.widget.Down = getglobal(getName("BodyRightMapDetailsDownMsg"))
  self.widget.Count = getglobal(getName("BodyRightMapDetailsCountMsg"))
  self.widget.Time = getglobal(getName("BodyRightMapDetailsTimeMsg"))
  self.widget.Type = getglobal(getName("BodyRightMapDetailsTypeMsg"))
  self.widget.Collect = getglobal(getName("BodyRightCollectBtn"))
  self.widget.CollectIcon = getglobal(getName("BodyRightCollectBtnIcon"))
  self.widget.CollectName = getglobal(getName("BodyRightCollectBtnName"))
  self.widget.CollectCount = getglobal(getName("BodyRightCollectBtnCount"))
  self.widget.Reward = getglobal(getName("BodyRightRewardBtn"))
  self.widget.Grade = getglobal(getName("BodyRightGrade"))
  self.widget.GradeScore = getglobal(getName("BodyRightGradeScore"))
  self.widget.GradeCount = getglobal(getName("BodyRightGradeCount"))
  self.widget.GradeStars = {}
  self.widget.GradeStars[1] = getglobal(getName("BodyRightGradeStar1"))
  self.widget.GradeStars[2] = getglobal(getName("BodyRightGradeStar2"))
  self.widget.GradeStars[3] = getglobal(getName("BodyRightGradeStar3"))
  self.widget.GradeStars[4] = getglobal(getName("BodyRightGradeStar4"))
  self.widget.GradeStars[5] = getglobal(getName("BodyRightGradeStar5"))
  self.widget.Like = getglobal(getName("BodyRightLikeBtn"))
  self.widget.LikeIcon = getglobal(getName("BodyRightLikeBtnIcon"))
  self.widget.LikeName = getglobal(getName("BodyRightLikeBtnName"))
  self.widget.Dislike = getglobal(getName("BodyRightDislikeBtn"))
  self.widget.DislikeIcon = getglobal(getName("BodyRightDislikeBtnIcon"))
  self.widget.DislikeName = getglobal(getName("BodyRightDislikeBtnName"))
  self.widget.FuncBtn = getglobal(getName("BodyRightFuncBtn"))
  self.widget.FasterEnterBtn = getglobal(getName("BodyRightFasterEnterBtn"))
  self.widget.FilterRoomBtn = getglobal(getName("BodyRightFilterRoomBtn"))
  self.widget.FasterEnterBtnBig = getglobal(getName("BodyRightFasterEnterBtnBig"))
  self.widget.ExpandBtn = getglobal(getName("BodyRightExpandBtn"))
  self.widget.ExpandFrame = getglobal(getName("BodyRightExpand"))
  self.widget.ShareBtn = getglobal(getName("BodyRightExpandShareBtn"))
  self.widget.ShareName = getglobal(getName("BodyRightShareBtnName"))
  self.widget.ReportBtn = getglobal(getName("BodyRightExpandReportBtn"))
  self.widget.AnnualVoteBtn = getglobal(getName("BodyRightAnnualVoteBtn"))
  self.widget.Main = getglobal(getName("BodyLeftMain"))
  self.widget.MainPlane = getglobal(getName("BodyLeftMainPlane"))
  self.widget.DetailsBtn = getglobal(getName("BodyLeftMainDetailsBtn"))
  self.widget.DetailsBtnLine = getglobal(getName("BodyLeftMainDetailsBtnLine1"))
  self.widget.DetailsOpenBtn = getglobal(getName("BodyLeftMainDetailsContentIsDetailsOpenBtn"))
  self.widget.DetailsCloseBtn = getglobal(getName("BodyLeftMainDetailsContentIsDetailsCloseBtn"))
  self.widget.CommentBtn = getglobal(getName("BodyLeftMainCommentBtn"))
  self.widget.CommentBtnLine = getglobal(getName("BodyLeftMainCommentBtnLine1"))
  self.widget.DetailsContent = getglobal(getName("BodyLeftMainDetailsContent"))
  self.widget.DetailsContentIsDetails = getglobal(getName("BodyLeftMainDetailsContentIsDetails"))
  self.widget.DetailsContentIsDetailsInfo = getglobal(getName("BodyLeftMainDetailsContentIsDetailsInfo"))
  self.widget.DetailsContentIsDetailsBg = getglobal(getName("BodyLeftMainDetailsContentIsDetailsBg"))
  self.widget.DetailsContentIsDetailsTxt = getglobal(getName("BodyLeftMainDetailsContentIsDetailsTxt"))
  self.widget.DetailsContentIsDetailsTopicBtn = getglobal(getName("BodyLeftMainDetailsContentIsDetailsTopicBtn"))
  self.widget.DetailsPlane = getglobal(getName("BodyLeftMainDetailsContentPlane"))
  self.widget.CommentContent = getglobal(getName("BodyLeftMainCommentContent"))
  self.widget.CommentPlane = getglobal(getName("BodyLeftMainCommentContentPlane"))
  self.widget.CarouselItems = {}
  self.widget.CarouselPlane = getglobal(getName("BodyLeftMainCarouselExPlane"))
  self.widget.Carousel = getglobal(getName("BodyLeftMainCarouselEx"))
  for i = 1, self.define.MaxCarouselPlaneItem + 4 do
    local Item = getglobal(self:GetCarouselItemName(i))
    Item:Hide()
    self.widget.CarouselItems[i] = Item
  end
  self.widget.CarouselClickItemBtns = {}
  self.widget.CarouselClickItemBtnsSelectImg = {}
  self.widget.CarouselClickItemBtnsUnSelectImg = {}
  for i = 1, self.define.MaxCarouselPlaneItem do
    local Item = getglobal(self:GetCarouselItemBtnName(i))
    local Item2 = getglobal(self:GetCarouselItemBtnName(i) .. "Select")
    local Item3 = getglobal(self:GetCarouselItemBtnName(i) .. "UnSelect")
    Item:Hide()
    self.widget.CarouselClickItemBtns[i] = Item
    self.widget.CarouselClickItemBtnsSelectImg[i] = Item2
    self.widget.CarouselClickItemBtnsUnSelectImg[i] = Item3
  end
  self.data.DetailsPlaneHight = 0
  self.data.CommentPlaneHight = 0
  self.data.DetailsInfoHight = 120
  self.data.CarouselSize = 0
  self.widget.Carousel:setUpdateTime(0.02)
  self.likeState = false
  if self.widget.AnnualVoteBtn then
    self.widget.AnnualVoteBtn:Hide()
  end
end

function ArchiveInfoFrameExView:GetCarouselItemName(i)
  return getName("BodyLeftMainCarouselExItem") .. i
end

function ArchiveInfoFrameExView:GetCarouselItemBtnName(i)
  return getName("BodyLeftMainCarouselExItemBtn") .. i
end

function ArchiveInfoFrameExView:SetDetailsPlaneHight(val)
  self.data.DetailsPlaneHight = val
end

function ArchiveInfoFrameExView:SetCommentPlaneHight(val)
  self.data.CommentPlaneHight = val
end

function ArchiveInfoFrameExView:ShowPlayerWorkSpaceInfo(bshow, info)
  if not bshow then
    self.widget.WorkSapceBtn:Hide()
  else
    self.widget.WorkSapceBtn:Show()
    self.widget.WorkSapceBtnName:SetText(string.format("%s", info.name))
    local namewidth = self.widget.WorkSapceBtnName:GetTextExtentWidth(string.format("%s", info.name)) or 100
    if self.widget.TagBkg:IsShown() then
      self.widget.WorkSapceBtn:SetSize(namewidth + 35, 35)
      self.widget.WorkSapceBtnBg1:Show()
      self.widget.WorkSapceBtnBg1:SetSize(namewidth + 115, 35)
      self.widget.WorkSapceBtnBg2:Hide()
      self.widget.WorkSapceBtn:SetPoint("left", "ArchiveInfoFrameExFrameTagBkg", "right", 8, -8)
    else
      self.widget.WorkSapceBtn:SetSize(namewidth + 40, 35)
      self.widget.WorkSapceBtnBg1:Hide()
      self.widget.WorkSapceBtnBg2:Show()
      self.widget.WorkSapceBtnBg2:SetSize(namewidth + 85, 52)
      self.widget.WorkSapceBtn:SetPoint("left", "ArchiveInfoFrameExFrameTagBkg", "left", 35, -5)
    end
  end
end

function ArchiveInfoFrameExView:UpdateDisplayRank(display_rank)
  if display_rank == 0 then
    self.widget.TagBkg:Hide()
    self.widget.TagName:Hide()
  elseif display_rank == 1 then
    self.widget.TagBkg:Show()
    self.widget.TagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
    self.widget.TagBkg:SetTexUV("label_map_hot")
    self.widget.TagName:Show()
    self.widget.TagName:SetText(GetS(3842))
  elseif display_rank == 2 then
    self.widget.TagBkg:Show()
    self.widget.TagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
    self.widget.TagBkg:SetTexUV("label_map_selection")
    self.widget.TagName:Show()
    self.widget.TagName:SetText(GetS(3843))
  elseif display_rank == 3 then
    self.widget.TagBkg:Show()
    self.widget.TagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
    self.widget.TagBkg:SetTexUV("label_map_hot")
    self.widget.TagName:Show()
    self.widget.TagName:SetText(GetS(191))
  end
end

function ArchiveInfoFrameExView:UpdateMapName(MapName)
  self.widget.MapName:SetText(ReplaceFilterString(MapName))
end

function ArchiveInfoFrameExView:UpdateRecommendCounts(push_up3)
  if push_up3 and 0 < push_up3 then
    self.widget.Recommend:Show()
    self.widget.RecommendTips:SetText(string.format("%s", GetS(1336, push_up3)))
    self.widget.Recommend:SetPoint("topleft", "ArchiveInfoFrameExBodyRightMapName", "bottomleft", 0, 8)
  else
    self.widget.Recommend:Hide()
    self.widget.Recommend:SetPoint("topleft", "ArchiveInfoFrameExBodyRightMapName", "bottomleft", 0, -7)
  end
end

function ArchiveInfoFrameExView:UpdateAuthorInfo(ArchiveWorldDesc)
  G_VipNamePreFixEntrency(self.widget.AuthorName, ArchiveWorldDesc.realowneruin, ArchiveWorldDesc.realNickName, {
    r = 61,
    g = 69,
    b = 70
  })
  AreaFlagMgr:RefreshCountryFlag(ArchiveWorldDesc.realowneruin, self.widget.CountryFlag)
  AreaFlagMgr:AdapterFlagPosition(ArchiveWorldDesc.realNickName, self.widget.AuthorName, self.widget.CountryFlag, -10)
  local rolemodel = ArchiveWorldDesc.realModel
  if rolemodel < 0 then
    rolemodel = rolemodel + 256
  end
  if t_exhibition:CheckOtherProfileBlackStat(ArchiveWorldDesc.realowneruin) then
    getglobal("ArchiveInfoFrameExBodyRightMapDetailsHeadBtnIcon"):SetTextureCentrally("ui/snap_jubao.png")
  elseif AccountManager:getUin() == ArchiveWorldDesc.realowneruin then
    HeadCtrl:CurrentHeadIcon("ArchiveInfoFrameExBodyRightMapDetailsHeadBtnIcon")
    HeadFrameCtrl:CurrentHeadFrame("ArchiveInfoFrameExBodyRightMapDetailsHeadBtnIconFrame")
  else
    if ArchiveWorldDesc.realAVT ~= nil and ArchiveWorldDesc.realAVT ~= "" then
      local avt = JSON:decode(ArchiveWorldDesc.realAVT)
      HeadCtrl:SetPlayerHead("ArchiveInfoFrameExBodyRightMapDetailsHeadBtnIcon", 3, avt)
    else
      local realowneruin = ArchiveWorldDesc.realowneruin
      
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
            HeadCtrl:SetPlayerHeadByUin("ArchiveInfoFrameExBodyRightMapDetailsHeadBtnIcon", realowneruin, playerInfo.Model, playerInfo.SkinID)
          end
        end
      end
      
      t_exhibition:GetPlayerProfileByUin(ArchiveWorldDesc.realowneruin, callBack, nil)
    end
    HeadFrameCtrl:SetPlayerheadFrameName("ArchiveInfoFrameExBodyRightMapDetailsHeadBtnIconFrame", ArchiveWorldDesc.ownerIconFrame)
  end
  if rolemodel then
    MapRewardClass:SetHeadIcon("ui/roleicons/" .. rolemodel .. ".png")
  end
  
  local function call_back(msg)
    if msg then
      if msg.ret == 0 then
        if msg.list then
          self.widget.ProductNums:SetText(string.format("%s:%s", GetS(25224), #msg.list))
        end
      elseif msg.ret == 1 then
      elseif msg.ret == 2 then
      end
    end
  end
  
  self.widget.ProductNums:SetText(string.format("%s:%s", GetS(25224), ""))
  GetMapAuthorProducts(ArchiveWorldDesc.realowneruin, call_back)
end

function ArchiveInfoFrameExView:UpdateMiniNumber(realowneruin)
  local ShortUin = getShortUin(realowneruin)
  local textUin = "" .. ShortUin
  if ShortUin == 1002 then
    textUin = textUin .. GetS(6065)
  end
  self.widget.MiniNumber:SetText("(" .. textUin .. ")")
end

function ArchiveInfoFrameExView:EnableReportAndCollectBtn(b)
  if b then
    self.widget.ReportBtn:Enable()
    self.widget.Collect:Enable()
  else
    self.widget.ReportBtn:Disable()
    self.widget.Collect:Disable()
  end
end

function ArchiveInfoFrameExView:UpdateMapDownloadCounts(download_count)
  local download_num = download_count or 0
  if lang_show_as_K() and 1000 < download_num then
    self.widget.Down:SetText(string.format("%0.1f", download_num / 1000) .. "K")
  elseif 10000 < download_num then
    self.widget.Down:SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
  else
    self.widget.Down:SetText(tostring(download_num))
  end
  if multiGameFeatureMgr:CheckMapNotShowDownLoadInfo(ArchiveWorldDescWorldId) then
    getglobal(getName("BodyRightMapDetailsDown")):Hide()
  else
    getglobal(getName("BodyRightMapDetailsDown")):Show()
  end
end

function ArchiveInfoFrameExView:UpdateMapCurPlayerCounts(play_cc)
  self.widget.Count:SetText(play_cc or 0)
end

function ArchiveInfoFrameExView:UpdateMapUpGradeTime(shareVersion)
  local str = TimerApi.getLocalTime("%Y-%m-%d", shareVersion)
  self.widget.Time:SetText(str)
end

function ArchiveInfoFrameExView:UpdateMapTagType(gameLabel, worldtype, temptype)
  if gameLabel == 0 then
    gameLabel = GetLabel2Owtype(worldtype)
  end
  self:SetRoomTag(nil, self.widget.Type, gameLabel, nil, temptype)
end

function ArchiveInfoFrameExView:SetRoomTag(icon, font, index, iconcheck, temptype)
  local TypeInfo = {
    {
      nameId = 427,
      uvname = "icon_adv_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_adv_mini_d.png"
    },
    {
      nameId = 418,
      uvname = "icon_adv_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_adv_mini_d.png"
    },
    {
      nameId = 419,
      uvname = "icon_create_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_create_mini_d.png"
    },
    {
      nameId = 420,
      uvname = "icon_battle_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_battle_mini_d.png"
    },
    {
      nameId = 421,
      uvname = "icon_elec_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_elec_mini_d.png"
    },
    {
      nameId = 422,
      uvname = "icon_puzzle_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_puzzle_mini_d.png"
    },
    {
      nameId = 423,
      uvname = "icon_run_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_run_mini_d.png"
    },
    {
      nameId = 3027,
      uvname = "icon_other_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_other_mini_d.png"
    },
    {
      nameId = 7570,
      uvname = "icon_video_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_video_mini_d.png"
    }
  }
  local TemplateInfo = {
    [1] = 50185,
    [2] = 50186
  }
  index = tonumber(index)
  if index == nil then
    return
  end
  if index <= 0 or index > #TypeInfo then
    if 100 < index then
      index = index - 100
      if index > #TypeInfo then
        return
      end
    else
      return
    end
  end
  if icon and HasUIFrame(icon:GetName()) then
    icon:SetTexUV(TypeInfo[index].uvname)
    icon:SetSize(TypeInfo[index].w, TypeInfo[index].h)
  end
  if font and HasUIFrame(font:GetName()) then
    font:SetText(GetS(TypeInfo[index].nameId))
    local tempTypeStr = temptype == 0 and "" or GetS(TemplateInfo[temptype])
    font:SetText(string.format("%s%s", GetS(TypeInfo[index].nameId), tempTypeStr))
  end
  if iconcheck and HasUIFrame(iconcheck:GetName()) then
    iconcheck:SetTexUV(TypeInfo[index].checkuv)
    iconcheck:SetSize(TypeInfo[index].w, TypeInfo[index].h)
  end
end

function ArchiveInfoFrameExView:InitCollectBtnState(CurArchiveMap, collect_count)
  if (getglobal("MiniWorksFrame"):IsShown() or getglobal("ArchiveInfoFrameEx"):IsShown()) and CurArchiveMap then
    if not CurArchiveMap.fromHttp then
      self.widget.Collect:Show()
      if IsMapCollected(CurArchiveMap.owid) then
        self.widget.CollectIcon:SetTexUV("icon_like_h")
      else
        self.widget.CollectIcon:SetTexUV("icon_like_n")
      end
      if collect_count then
        if 0 < collect_count then
          local count_str = self:GetCountStr(collect_count)
          self.widget.CollectName:SetText(count_str)
        else
          self.widget.CollectName:SetText(GetS(25228))
        end
      elseif CurArchiveMap.collectc then
        if 0 < CurArchiveMap.collectc then
          local count_str = self:GetCountStr(CurArchiveMap.collectc)
          self.widget.CollectName:SetText(count_str)
        else
          self.widget.CollectName:SetText(GetS(25228))
        end
      end
    else
      self.widget.Collect:Hide()
    end
  else
    self.widget.Collect:Hide()
  end
  self.widget.CollectName:SetTextColor(101, 116, 118)
end

function ArchiveInfoFrameExView:InitLikeBtnState(CurArchiveMap, like_count)
  if CurArchiveMap then
    self.widget.DislikeName:SetText(GetS(25260))
    if like_count then
      if 0 < like_count then
        local count_str = self:GetCountStr(like_count)
        self.widget.LikeName:SetText(count_str)
        self.likeState = false
      else
        self.widget.LikeName:SetText(GetS(25259))
        self.likeState = true
      end
    elseif CurArchiveMap.like then
      if 0 < CurArchiveMap.like then
        local count_str = self:GetCountStr(CurArchiveMap.like)
        self.widget.LikeName:SetText(count_str)
        self.likeState = false
      else
        self.widget.LikeName:SetText(GetS(25259))
        self.likeState = true
      end
    else
      self.widget.LikeName:SetText(GetS(25259))
      self.likeState = true
    end
    ReqMapLikeState(CurArchiveMap)
  end
end

function ArchiveInfoFrameExView:InitShareBtnState(CurArchiveMap, share_count)
  if CurArchiveMap then
    if share_count then
      if 0 < share_count then
        local count_str = self:GetCountStr(share_count)
        self.widget.ShareName:SetText(count_str)
      else
        self.widget.ShareName:SetText(GetS(25261))
      end
    elseif CurArchiveMap.share then
      if 0 < CurArchiveMap.share then
        local count_str = self:GetCountStr(CurArchiveMap.share)
        self.widget.ShareName:SetText(count_str)
      else
        self.widget.ShareName:SetText(GetS(25261))
      end
    else
      self.widget.ShareName:SetText(GetS(25261))
    end
  end
end

function ArchiveInfoFrameExView:InitArchiveInfoLikeBtnIconState(like, dislike)
  if like then
    self.widget.LikeIcon:SetTexUV("icon_thumb_map_h")
    if self.likeState then
      self.widget.LikeName:SetText("1")
    end
  else
    self.widget.LikeIcon:SetTexUV("icon_thumb_map_n")
  end
  if dislike then
    self.widget.DislikeIcon:SetTexUV("icon_tread_map_h")
  else
    self.widget.DislikeIcon:SetTexUV("icon_tread_map_n")
  end
end

function ArchiveInfoFrameExView:UpdateMapGrade(score, commentNums)
end

function ArchiveInfoFrameExView:NeedHideFuncBtn(b)
  if b then
    self.widget.FilterRoomBtn:Hide()
    self.widget.FasterEnterBtn:Hide()
    self.widget.FasterEnterBtnBig:Hide()
    self.widget.FuncBtn:SetPoint("TOP", "ArchiveInfoFrameExBodyRightBodyCertreBkg2", "BOTTOM", 6, 42)
  else
    self.widget.FilterRoomBtn:Hide()
    self.widget.FasterEnterBtn:Show()
    self.widget.FasterEnterBtnBig:Hide()
    self.widget.FuncBtn:SetPoint("TOPLEFT", "ArchiveInfoFrameExBodyRightBodyCertreBkg2", "BOTTOMLEFT", 6, 42)
  end
end

function ArchiveInfoFrameExView:NeedHideDownLoadRoomBtn(b)
  if b then
    self.widget.FilterRoomBtn:Hide()
    self.widget.FuncBtn:Hide()
  else
    self.widget.FilterRoomBtn:Hide()
    self.widget.FuncBtn:Show()
  end
  if self.widget.FasterEnterBtn:IsShown() and b then
    self.widget.FasterEnterBtnBig:Show()
    self.widget.FasterEnterBtn:Hide()
  end
end

function ArchiveInfoFrameExView:ToggleExpandFrame()
  if not self.widget.ExpandFrame:IsShown() then
    self.widget.ExpandFrame:Show()
  else
    self.widget.ExpandFrame:Hide()
  end
end

function ArchiveInfoFrameExView:ShowExpandFrame(bshow)
  if bshow then
    self.widget.ExpandFrame:Show()
  else
    self.widget.ExpandFrame:Hide()
  end
end

function ArchiveInfoFrameExView:UpdateCollectBtnState(isCollect, count)
  if isCollect then
    self.widget.CollectIcon:SetTexUV("icon_like_h")
    if count then
      if 0 < count then
        local num = self:GetCountStr(count)
        self.widget.CollectName:SetText(num)
      else
        self.widget.CollectName:SetText(GetS(25228))
      end
    end
  else
    self.widget.CollectIcon:SetTexUV("icon_like_n")
    if count then
      if 0 < count then
        local num = self:GetCountStr(count)
        self.widget.CollectName:SetText(num)
      else
        self.widget.CollectName:SetText(GetS(25228))
      end
    end
  end
  self.widget.CollectName:SetTextColor(101, 116, 118)
end

function ArchiveInfoFrameExView:AddLikeMap(like_count, dislike_count)
  self.widget.LikeIcon:SetTexUV("icon_thumb_map_h")
  if 0 < like_count then
    local count_str = self:GetCountStr(like_count)
    self.widget.LikeName:SetText(count_str)
  else
    self.widget.LikeName:SetText(GetS(25259))
  end
end

function ArchiveInfoFrameExView:CancelLikeMap(like_count, dislike_count)
  self.widget.LikeIcon:SetTexUV("icon_thumb_map_n")
  if 0 < like_count then
    local count_str = self:GetCountStr(like_count)
    self.widget.LikeName:SetText(count_str)
  else
    self.widget.LikeName:SetText(GetS(25259))
  end
end

function ArchiveInfoFrameExView:AddDislikeMap(like_count, dislike_count)
  self.widget.DislikeIcon:SetTexUV("icon_tread_map_h")
  self.widget.DislikeName:SetText(GetS(25260))
end

function ArchiveInfoFrameExView:CancelDislikeMap(like_count, dislike_count)
  self.widget.DislikeIcon:SetTexUV("icon_tread_map_n")
  self.widget.DislikeName:SetText(GetS(25260))
end

function ArchiveInfoFrameExView:UpdataShareCountMap(share_count)
  if share_count then
    if 0 < share_count then
      local count = self:GetCountStr(share_count)
      self.widget.ShareName:SetText(count)
    else
      self.widget.ShareName:SetText(GetS(25260))
    end
  else
    self.widget.ShareName:SetText(GetS(25260))
  end
end

function ArchiveInfoFrameExView:GetCountStr(num)
  if num == nil then
    return
  end
  local num = tonumber(num)
  if 10000 <= num then
    num = string.format("%.1f", num / 10000) .. GetS(3841)
  end
  return num
end

function ArchiveInfoFrameExView:SetPic(picIndex, CurArchiveMap)
  print("\229\189\147\229\137\141\232\189\174\230\146\173" .. picIndex)
  if CurArchiveMap and CurArchiveMap.intropics and #CurArchiveMap.intropics > 0 then
    GetMapThumbnail_Carousel(self.data.CurArchiveMap, "ArchiveInfoFrameExBodyLeftMainCarouselPic", nil, nil, picIndex - 1)
  end
end

function ArchiveInfoFrameExView:ShowPic(CurArchiveMap)
  if CurArchiveMap then
    GetMapThumbnail(CurArchiveMap, "ArchiveInfoFrameExBodyLeftMainCarouselPic")
  end
end

function ArchiveInfoFrameExView:InitCarouselSlidingFrame(CurArchiveMap, CarouselType)
  self.data.CarouselSize = 0
  if CarouselType == "multiple" then
    local CarouselNums = #CurArchiveMap.intropics
    local picNums = #CurArchiveMap.intropics + 1
    for k, v in ipairs(self.widget.CarouselItems) do
      if k == 1 then
        if CarouselNums == 1 then
          v:Show()
          v:SetPoint("left", getName("BodyLeftMainCarouselExPlane"), "left", (k - 1) * 520, 0)
          GetMapThumbnail(CurArchiveMap, v:GetName() .. "Pic")
        else
          v:Show()
          GetMapThumbnail_Carousel(CurArchiveMap, v:GetName() .. "Pic", nil, nil, k + CarouselNums - 2)
          v:SetPoint("left", getName("BodyLeftMainCarouselExPlane"), "left", (k - 1) * 520, 0)
        end
      elseif k == 2 then
        v:Show()
        GetMapThumbnail_Carousel(CurArchiveMap, v:GetName() .. "Pic", nil, nil, k + CarouselNums - 2)
        v:SetPoint("left", getName("BodyLeftMainCarouselExPlane"), "left", (k - 1) * 520, 0)
      elseif k == 3 then
        v:Show()
        v:SetPoint("left", getName("BodyLeftMainCarouselExPlane"), "left", (k - 1) * 520, 0)
        GetMapThumbnail(CurArchiveMap, v:GetName() .. "Pic")
      elseif k <= picNums + 2 then
        v:Show()
        GetMapThumbnail_Carousel(CurArchiveMap, v:GetName() .. "Pic", nil, nil, k - 3)
        v:SetPoint("left", getName("BodyLeftMainCarouselExPlane"), "left", (k - 1) * 520, 0)
      elseif k == picNums + 3 then
        v:Show()
        v:SetPoint("left", getName("BodyLeftMainCarouselExPlane"), "left", (k - 1) * 520, 0)
        GetMapThumbnail(CurArchiveMap, v:GetName() .. "Pic")
      elseif k == picNums + 4 then
        v:Show()
        GetMapThumbnail_Carousel(CurArchiveMap, v:GetName() .. "Pic", nil, nil, 1)
        v:SetPoint("left", getName("BodyLeftMainCarouselExPlane"), "left", (k - 1) * 520, 0)
      else
        v:Hide()
      end
    end
    for k, v in ipairs(self.widget.CarouselClickItemBtns) do
      if k <= picNums then
        v:Show()
        v:SetPoint("center", getName("BodyLeftMainCarouselEx"), "bottom", (k - 1 - picNums / 2) * 25, -15)
      else
        v:Hide()
      end
    end
    self:SelectCarouselClickItemBtns(1)
    self.widget.CarouselPlane:SetWidth(520 * (picNums + 4))
    self.widget.Carousel:setCurOffsetX(-1040)
    self.data.CarouselSize = picNums
  else
    for k, v in ipairs(self.widget.CarouselItems) do
      if k == 1 then
        v:Show()
        v:SetPoint("left", getName("BodyLeftMainCarouselExPlane"), "left", (k - 1) * 520, 0)
        GetMapThumbnail(CurArchiveMap, v:GetName() .. "Pic")
      else
        v:Hide()
      end
    end
    for k, v in ipairs(self.widget.CarouselClickItemBtns) do
      v:Hide()
    end
    self.widget.CarouselPlane:SetWidth(520)
    self.widget.Carousel:resetOffsetPos()
  end
end

function ArchiveInfoFrameExView:SelectCarouselClickItemBtns(index)
  for k, v in ipairs(self.widget.CarouselClickItemBtns) do
    if k <= self.data.CarouselSize then
      if k == index then
        self.widget.CarouselClickItemBtnsSelectImg[k]:Show()
        self.widget.CarouselClickItemBtnsUnSelectImg[k]:Hide()
      else
        self.widget.CarouselClickItemBtnsSelectImg[k]:Hide()
        self.widget.CarouselClickItemBtnsUnSelectImg[k]:Show()
      end
    else
    end
  end
end

function ArchiveInfoFrameExView:ReLocateCarouselPlane()
  if self.data.CarouselSize >= 2 then
    local scaleX = UIFrameMgr:GetScreenScaleX()
    local curOffsetX = self.widget.Carousel:getCurOffsetX() / scaleX
    if -1040 < curOffsetX then
      self.widget.Carousel:setCurOffsetX(curOffsetX - 520 * self.data.CarouselSize)
    elseif curOffsetX < (2 + self.data.CarouselSize) * -520 then
      self.widget.Carousel:setCurOffsetX(curOffsetX + 520 * self.data.CarouselSize)
    end
  else
    print("\233\157\158\232\189\174\230\146\173\229\155\190?")
  end
end

function ArchiveInfoFrameExView:GetCarouselCurOffsetX()
  local scaleX = UIFrameMgr:GetScreenScaleX()
  return self.widget.Carousel:getCurOffsetX() / scaleX
end

function ArchiveInfoFrameExView:GradualSlideTo(targetOffsetX)
  local scaleX = UIFrameMgr:GetScreenScaleX()
  local curOffsetX = self.widget.Carousel:getCurOffsetX() / scaleX
  local distance = math.abs(targetOffsetX - curOffsetX)
  local paramOfMoveRate = 10
  local offset = math.ceil(distance / paramOfMoveRate)
  if targetOffsetX < curOffsetX then
    if 3 < distance then
      self.widget.Carousel:setCurOffsetX(curOffsetX - offset)
    else
      self.widget.Carousel:setCurOffsetX(targetOffsetX)
      return true
    end
  elseif targetOffsetX > curOffsetX then
    if 3 < distance then
      self.widget.Carousel:setCurOffsetX(curOffsetX + offset)
    else
      self.widget.Carousel:setCurOffsetX(targetOffsetX)
      return true
    end
  else
    return true
  end
end

function ArchiveInfoFrameExView:ShowCurrentThumbnailByIndex(index)
  if 1 <= index and index <= self.data.CarouselSize then
    self.widget.Carousel:setCurOffsetX(-520 * (index - 1 + 2))
  end
end

function ArchiveInfoFrameExView:GetCurrentThumbnailIndex()
  if self.data.CarouselSize >= 2 then
    local scaleX = UIFrameMgr:GetScreenScaleX()
    local curOffsetX = self.widget.Carousel:getCurOffsetX() / scaleX
    local realRank = math.floor((-curOffsetX + 260 + 520) / 520)
    if realRank <= 2 then
      local logicRank = realRank + self.data.CarouselSize - 2
      return logicRank
    elseif realRank <= self.data.CarouselSize + 2 then
      return realRank - 2
    else
      local logicRank = realRank - self.data.CarouselSize - 2
      return logicRank
    end
  else
    return 1
  end
end

function ArchiveInfoFrameExView:CarouselItemOnMouseDown()
end

function ArchiveInfoFrameExView:CarouselItemOnMouseUp()
end

function ArchiveInfoFrameExView:CarouselItemOnMouseMove()
end

function ArchiveInfoFrameExView:InitDetailsAndCommentBtn()
  self.widget.DetailsContent:Show()
  self.widget.DetailsBtn:Checked()
  self.widget.CommentBtn:DisChecked()
  self.widget.CommentContent:Hide()
end

function ArchiveInfoFrameExView:IsSelectedDetailsBtn(isSelected)
  if isSelected then
    self.widget.DetailsContent:Show()
    self.widget.DetailsBtnLine:Show()
  else
    self.widget.DetailsBtn:DisChecked()
    self.widget.DetailsBtnLine:Hide()
    self.widget.DetailsContent:Hide()
  end
end

function ArchiveInfoFrameExView:IsSelectedCommentBtn(isSelected)
  if isSelected then
    self.widget.CommentContent:Show()
    self.widget.CommentBtnLine:Show()
  else
    self.widget.CommentBtn:DisChecked()
    self.widget.CommentBtnLine:Hide()
    self.widget.CommentContent:Hide()
  end
end

function ArchiveInfoFrameExView:UpdateDetailsMapDes(param, topicInfo)
  self.define.TopicStatus = {
    None = 0,
    Illegal = 4,
    Examined = 9,
    Legal = 10
  }
  local b_show = false
  if topicInfo then
    if self.define.TopicStatus.Legal == topicInfo.status then
      b_show = true
    end
    if not b_show and self:IsHotTopic(topicInfo) then
      b_show = true
    end
  end
  if b_show then
    self.data.DetailsInfoHight = 95
    self.widget.DetailsContentIsDetailsBg:Hide()
    self.widget.DetailsContentIsDetailsBg:SetPoint("top", self.widget.DetailsContentIsDetails:GetName(), "top", 0, 67)
    self.widget.DetailsContentIsDetailsTxt:SetPoint("left", self.widget.DetailsContentIsDetailsBg:GetName(), "left", 0, 0)
    self.widget.DetailsContentIsDetailsTxt:SetTextColor(77, 112, 117)
    self.widget.DetailsContentIsDetailsInfo:SetHeight(self.data.DetailsInfoHight)
    self.widget.DetailsContentIsDetailsInfo:SetPoint("topleft", self.widget.DetailsContentIsDetails:GetName(), "topleft", 0, 114)
    self.widget.DetailsContentIsDetailsTopicBtn:Show()
    local Bkg = getglobal(getName("BodyLeftMainDetailsContentIsDetailsTopicBtnBkg"))
    local Name = getglobal(getName("BodyLeftMainDetailsContentIsDetailsTopicBtnName"))
    local Icon = getglobal(getName("BodyLeftMainDetailsContentIsDetailsTopicBtnIcon"))
    local interval = 12
    local flag = GetInst("TempMapInterface"):GetTopicFlag()
    local text_width = Name:GetTextExtentWidth(flag .. " " .. topicInfo.content .. " " .. flag) + 20
    local button_width = text_width + 2 * interval + Icon:GetWidth()
    Name:SetWidth(text_width + interval)
    self.widget.DetailsContentIsDetailsTopicBtn:SetWidth(button_width)
    Bkg:SetWidth(button_width)
    Name:SetText(flag .. " " .. topicInfo.content .. " " .. flag)
    Icon:SetPoint("left", Bkg:GetName(), "left", 2 * interval + text_width - 20, -1)
  else
    self.data.DetailsInfoHight = 120
    self.widget.DetailsContentIsDetailsBg:Show()
    self.widget.DetailsContentIsDetailsBg:SetPoint("top", self.widget.DetailsContentIsDetails:GetName(), "top", 0, 20)
    self.widget.DetailsContentIsDetailsTxt:SetPoint("left", self.widget.DetailsContentIsDetailsBg:GetName(), "left", 21, 0)
    self.widget.DetailsContentIsDetailsTxt:SetTextColor(61, 69, 70)
    self.widget.DetailsContentIsDetailsInfo:SetHeight(self.data.DetailsInfoHight)
    self.widget.DetailsContentIsDetailsInfo:SetPoint("top", self.widget.DetailsContentIsDetails:GetName(), "top", 0, 73)
    self.widget.DetailsContentIsDetailsTopicBtn:Hide()
  end
  if param.memo and param.memo ~= "" then
    self.widget.DetailsContentIsDetailsInfo:SetText(ReplaceFilterString(param.memo), 61, 69, 70)
  else
    self.widget.DetailsContentIsDetailsInfo:SetText(GetS(25223), 111, 145, 150)
  end
  local AccurateViewLines = self.widget.DetailsContentIsDetailsInfo:GetAccurateViewLines()
  local ViewLines = self.widget.DetailsContentIsDetailsInfo:GetViewLines()
  local TextLines = self.widget.DetailsContentIsDetailsInfo:GetTextLines()
  if TextLines <= 5 then
    local needHeight = self.widget.DetailsContentIsDetailsInfo:GetTotalHeight()
    if 120 < needHeight then
      self.widget.DetailsContentIsDetailsInfo:SetHeight(needHeight)
    end
    self.widget.DetailsOpenBtn:Hide()
    self.widget.DetailsCloseBtn:Hide()
  else
    self.widget.DetailsOpenBtn:Show()
    self.widget.DetailsCloseBtn:Hide()
  end
  self.data.DetailsPlaneHight = 240
  self:DetailsPlaneUpdate(self.data.DetailsPlaneHight)
end

function ArchiveInfoFrameExView:IsHotTopic(topicInfo)
  local b_hot = false
  if ns_version.active_hottopic then
    for key, value in pairs(ns_version.active_hottopic) do
      if type(value) == "table" and value.content == topicInfo.content then
        b_hot = true
        break
      end
    end
  end
  return b_hot
end

function ArchiveInfoFrameExView:DetailsPlaneUpdate(planeHeight)
  planeHeight = planeHeight or self.data.DetailsPlaneHight
  local offset = planeHeight - self.data.DetailsPlaneHight
  if offset < 0 then
    offset = 0
  elseif 300 < offset then
    offset = 300
  end
  local planewidth = self.widget.DetailsPlane:GetWidth()
  self.widget.DetailsPlane:SetSize(520, planeHeight < self.data.DetailsPlaneHight and self.data.DetailsPlaneHight or planeHeight)
  local width = self.widget.DetailsContent:GetWidth()
  self.widget.DetailsContent:SetSize(520, self.data.DetailsPlaneHight + offset)
  local mainplane_width = self.widget.MainPlane:GetWidth()
  self.widget.MainPlane:SetSize(mainplane_width, 610 + offset)
end

function ArchiveInfoFrameExView:CommentPlaneUpdate(planeHeight)
  planeHeight = planeHeight or self.data.CommentPlaneHight
  local offset = planeHeight - self.data.DetailsPlaneHight
  if offset < 0 then
    offset = 0
  elseif 300 < offset then
    offset = 300
  end
  local planewidth = self.widget.CommentPlane:GetWidth()
  self.widget.CommentPlane:SetSize(520, planeHeight < self.data.DetailsPlaneHight and self.data.DetailsPlaneHight or planeHeight)
  local width = self.widget.CommentContent:GetWidth()
  self.widget.CommentContent:SetSize(520, self.data.DetailsPlaneHight + offset)
  local mainplane_width = self.widget.MainPlane:GetWidth()
  self.widget.MainPlane:SetSize(mainplane_width, 610 + offset)
end

function ArchiveInfoFrameExView:DetailsOpenBtnClicked()
  local needHeight = self.widget.DetailsContentIsDetailsInfo:GetTotalHeight()
  if needHeight <= self.data.DetailsInfoHight then
    self.widget.DetailsOpenBtn:Hide()
    self.widget.DetailsCloseBtn:Hide()
  else
    self.widget.DetailsContentIsDetailsInfo:SetHeight(needHeight)
    self.data.DetailsPlaneHight = self.data.DetailsPlaneHight + needHeight - self.data.DetailsInfoHight
    self:DetailsPlaneUpdate(self.data.DetailsPlaneHight + needHeight - self.data.DetailsInfoHight)
    self.widget.DetailsOpenBtn:Hide()
    self.widget.DetailsCloseBtn:Show()
  end
end

function ArchiveInfoFrameExView:DetailsCloseBtnClicked()
  local needHeight = self.widget.DetailsContentIsDetailsInfo:GetTotalHeight()
  if needHeight <= self.data.DetailsInfoHight then
    self.widget.DetailsOpenBtn:Hide()
    self.widget.DetailsCloseBtn:Hide()
  else
    self.widget.DetailsContentIsDetailsInfo:SetHeight(self.data.DetailsInfoHight)
    self.widget.DetailsOpenBtn:Show()
    self.widget.DetailsCloseBtn:Hide()
  end
  self.data.DetailsPlaneHight = 240
  self:DetailsPlaneUpdate(self.data.DetailsPlaneHight)
end

function ArchiveInfoFrameExView:ReCaculateDetailsPlane()
  local parentPlane = getglobal("ArchiveInfoFrameExBodyLeftMainPlane")
  local leftchild = getglobal("ArchiveInfoFrameExBodyLeftMainDetailsContent")
  local height = leftchild:GetHeight()
  local offset = height - self.data.DetailsPlaneHight
  if offset < 0 then
    offset = 0
  elseif 300 < offset then
    offset = 300
  end
  parentPlane:setHeight(610 + offset)
end

function ArchiveInfoFrameExView:ReCaculateCommendsPlane()
end

function ArchiveInfoFrameExView:initTakeBtn()
end

function ArchiveInfoFrameExView:initAnnualVoteBtn(show)
  if self.widget.AnnualVoteBtn then
    self.widget.AnnualVoteBtn:Hide()
    if show then
      self.widget.AnnualVoteBtn:Show()
    end
  end
end

function ArchiveInfoFrameExView:HideJoinGameBtn()
  self.widget.FasterEnterBtn:Hide()
  MiniLog("\233\154\144\232\151\143\228\184\139\232\189\189\230\140\137\233\146\174", debug.traceback())
  self.widget.FuncBtn:Hide()
end
