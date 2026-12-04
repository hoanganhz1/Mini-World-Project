local ExitGameMenuView = Class("ExitGameMenuView", ClassList.UIBaseView)

function ExitGameMenuView:Create(param)
  return ClassList.ExitGameMenuView.new(param)
end

function ExitGameMenuView:Init(param)
  self.super:Init(param)
  self.InitFuncation = {
    self.OtherSingle,
    self.OtherMuilt,
    self.OtherCloud,
    self.OtherTemp,
    self.OtherFriend,
    self.SelfSingleMark,
    self.SelfSingleCreate,
    self.SelfSingleAdventure,
    self.SelfFriend,
    self.SelfMuilt,
    self.SelfeCloud,
    self.SelfSingleGameRun,
    self.OtherClient,
    self.SelfClient,
    self.SelfSingleOther
  }
  GameSnapshot(true)
  self.ReportFun = nil
  self.isshowNew = false
end

function ExitGameMenuView:InitView(isshowNew)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3001)
  HeadFrameCtrl:CurrentHeadFramePic(self.icoFrame)
  HeadCtrl:CurrentIconHead(self.ico)
  self.isshowNew = isshowNew
  self:SetShowType(isshowNew)
  self.widgets.focusControl = self.widgets.focus:getController("m2_focus")
  self.widgets.setbtntext = self.widgets.setbtn:getChild("m1_text")
  self.widgets.setbtntext:setText(GetS(25265))
  self.widgets.exitbtntext = self.widgets.exitbtn:getChild("m1_text")
  self.widgets.exitbtntext:setText(GetS(25266))
  self.widgets.reportbtntext = self.widgets.reportbtn:getChild("n5")
  if GetClientInfo():isPC() then
    self.widgets.device:setSelectedIndex(0)
  else
    self.widgets.device:setSelectedIndex(1)
  end
  if AccountManager:getMultiPlayer() == 0 then
    self.widgets.reportbtntext:setText(GetS(10553))
  else
    self.widgets.reportbtntext:setText(GetS(9804))
  end
  if self.define.playmateSwitch then
    self.widgets.playmatelist = self.root:getChildByPath("n0.m2_playmateList.list")
    self.widgets.playmatelist:setVirtual()
  end
  if self.widgets.uploadBtn then
    self.widgets.uploadBtn:setVisible(false)
  end
end

function ExitGameMenuView:SetReportFun(fun)
  self.ReportFun = fun
end

function ExitGameMenuView:GetLocalMapThumbPath(owid)
  local path = "data/w" .. tostring(owid) .. "/" .. "thumb.png_"
  if gFunc_isFileExist(path) then
    return path
  else
    path = "data/w" .. tostring(owid) .. "/" .. "thumb.png"
    if gFunc_isFileExist(path) then
      return path
    else
      return "ui/snap_empty.png"
    end
  end
end

function ExitGameMenuView:InitFocus(uin)
  if CanFollowPlayer(uin) then
    self.widgets.focusControl:setSelectedIndex(0)
  else
    self.widgets.focusControl:setSelectedIndex(1)
  end
end

function ExitGameMenuView:SetFocusState(state)
  if state then
    self.widgets.focusControl:setSelectedIndex(0)
  else
    self.widgets.focusControl:setSelectedIndex(1)
  end
end

function ExitGameMenuView:GetFocusState()
  return self.widgets.focusControl:getSelectedIndex()
end

function ExitGameMenuView:SetShowType(type)
  self.isshowNew = type
  if tolua.isnull(self.widgets.rightpos) then
    return
  end
  if self.isshowNew then
    self.widgets.rightpos:setSelectedIndex(1)
    self.widgets.NewLikeSupportText = self.widgets.n0NewLikeSupport:getChild("m1_text")
    self.widgets.NewLikeSupportControl = self.widgets.n0NewLikeSupport:getController("m2_super")
    self.widgets.NewLikeShareText = self.widgets.n0NewLikeShare:getChild("m1_text")
    self.widgets.NewLikeNlikeControl = self.widgets.n0NewLikeNlike:getController("m2_nLike")
    self.widgets.NewLikeLikeControl = self.widgets.n0NewLikeLike:getController("m2_like")
    self.widgets.LikeRewardtext = self.widgets.n0NewLikeReward:getChild("m1_text")
    self.widgets.LikeRewardControl = self.widgets.n0NewLikeReward:getController("m2_Reward")
  else
    self.widgets.rightpos:setSelectedIndex(0)
    self.widgets.supporttext = self.widgets.support:getChild("m1_text")
    self.widgets.supporControl = self.widgets.support:getController("m2_super")
    self.widgets.sharetext = self.widgets.share:getChild("m1_text")
    self.widgets.nliketext = self.widgets.nlike:getChild("m1_text")
    self.widgets.nlikeControl = self.widgets.nlike:getController("m2_nLike")
    self.widgets.liketext = self.widgets.like:getChild("m1_text")
    self.widgets.likeControl = self.widgets.like:getController("m2_like")
    self.widgets.rewardtext = self.widgets.reward:getChild("m1_text")
    self.widgets.rewardControl = self.widgets.reward:getController("m2_Reward")
  end
end

function ExitGameMenuView:SetLeftBtnCtrl(selectedIdx)
  self:SetLeftBtnStatus(self.widgets.leftBlueBtn)
  self:SetLeftBtnStatus(self.widgets.leftYellowBtn)
  self.widgets.leftButtonctrl:setSelectedIndex(selectedIdx)
end

function ExitGameMenuView:SetLeftBtnStatus(leftBtnObj, title, tips, customData)
  local obj = leftBtnObj.contentBtn or leftBtnObj
  local tipBtn = leftBtnObj.tipBtn
  local tipswctrl = leftBtnObj.tipswctrl
  customData = customData or 0
  if obj then
    obj:setCustomData(customData)
    if "string" == type(title) then
      obj:setTitle(title)
    end
    if tipswctrl and tipBtn then
      if "string" == type(tips) and tips ~= "" then
        tipswctrl:setSelectedIndex(1)
        tipBtn:setTitle(tips)
        tipBtn:setSelected(false)
      else
        tipswctrl:setSelectedIndex(0)
        tipBtn:setTitle("")
        tipBtn:setSelected(false)
      end
    end
  end
end

function ExitGameMenuView:HideLeftBtnTips(leftBtnObj)
  local tipBtn = leftBtnObj.tipBtn
  if tipBtn then
    tipBtn:setSelected(false)
  end
end

function ExitGameMenuView:HideAllTips()
  self:HideLeftBtnTips(self.widgets.leftBlueBtn)
  self:HideLeftBtnTips(self.widgets.leftYellowBtn)
end

function ExitGameMenuView:SetMapInfo(param)
  if tolua.isnull(self.widgets.n0N21MapPic) then
    return
  end
  if param.mapinfo then
    if param.wdescinfo then
      self.widgets.n0N21MapPic:setIcon(self:GetLocalMapThumbPath(param.worldid))
    else
      LoadSetMapThumbnail(param.mapinfo, self.widgets.n0N21MapPic)
    end
    MapDescShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.mapinfo)
    local uin = param.ArchiveWorldDesc.realowneruin or 0
    self:SetFocusState(CanFollowPlayer(uin))
  elseif param.wdescinfo then
    self:SetShowType(false)
    self.widgets.n0N21MapPic:setIcon(self:GetLocalMapThumbPath(param.worldid))
    MapShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.wdescinfo)
  end
  self:SetAuthorName(param.authorname)
  self.widgets.mapname:setText(DefMgr:filterString(param.mapname))
  self.InitFuncation[param.maptype + 1](self, param.worldid, param.owid)
end

function ExitGameMenuView:SetNiliMapInfo(uin, owid)
  if tolua.isnull(self.widgets.menutype) then
    return
  end
  self:SetShowType(false)
  self:SetLeftBtnCtrl(0)
  self:UpdateRightctrl(0)
  self.widgets.menutype:setSelectedIndex(0)
  self.widgets.focusctrl:setSelectedIndex(0)
  self:SetFocusState(CanFollowPlayer(uin))
  
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      
      local function pcallFunction()
        t_exhibition.setRetToPoolByUin(ret, uin)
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
          if tolua.isnull(self.widgets.author) then
            return
          end
          self:SetAuthorName(playerInfo.NickName)
          HeadCtrl:SetPlayerHeadIcoByUin(self.widgets.ico, uin, playerInfo.Model, playerInfo.SkinID)
        end
      end
      
      pcall(pcallFunction)
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(uin, callBack, nil)
  if WorldMgr and WorldMgr.getCurWorldName then
    local mapname = WorldMgr:getCurWorldName()
    self.widgets.mapname:setVisible(true)
    self.widgets.mapname:setText(DefMgr:filterString(mapname))
  end
  self.widgets.n0N21MapPic:setIcon("ui/snap_empty.png")
  self:DownloadPng(owid, self.widgets.n0N21MapPic)
end

function ExitGameMenuView:SetAuthorName(name)
  local strname = GenerateUBBStr(DefMgr:filterString(name))
  local colorhead = ""
  local colorend = ""
  local havecolor = false
  local re = "color"
  if string.find(strname, re) then
    local str, cohead, coend = self:DealUBBStr(strname)
    strname = str
    colorhead = cohead[#cohead]
    colorend = coend[#coend]
    havecolor = true
  end
  local commentSvrInt = GetInst("CommentSystemInterface")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    commentSvrInt = GetInst("CommentSystemInterfaceNew")
  end
  local stlen, stnum, sthNum = commentSvrInt:utf8len(strname)
  local localname = ""
  if 10 < stlen then
    localname = commentSvrInt:EditSubString(strname, 7) .. "..."
  else
    localname = strname
  end
  if havecolor then
    strname = colorhead .. localname .. colorend
  else
    strname = localname
  end
  self.widgets.author:setText(strname)
end

function ExitGameMenuView:DealUBBStr(str)
  if not str then
    return
  end
  local len = 0
  local aNum = 0
  local hNum = 0
  local currentIndex = 1
  local tempindex = {}
  local starindex = {}
  local endindex = {}
  local laststarindex = {}
  local lastendindex = {}
  local isstart = false
  local islast = false
  local startresut = {}
  local endresut = {}
  local result = str
  local re1 = "["
  local re2 = "]"
  local commentSvrInt = GetInst("CommentSystemInterface")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    commentSvrInt = GetInst("CommentSystemInterfaceNew")
  end
  while currentIndex <= #str do
    local char = string.byte(str, currentIndex)
    local cs = commentSvrInt:charsize(char)
    if cs == 1 then
      local strchar = string.char(char)
      if strchar == re1 then
        table.insert(tempindex, currentIndex)
        isstart = true
      elseif strchar == "/" then
        if isstart then
          islast = true
          if 0 < #tempindex then
            table.insert(laststarindex, tempindex[#tempindex])
          end
        end
        isstart = false
      elseif strchar == re2 then
        if islast then
          table.insert(lastendindex, currentIndex)
          islast = false
        else
          table.insert(starindex, tempindex[#tempindex])
          table.insert(endindex, currentIndex)
        end
        isstart = false
      else
        isstart = false
      end
    else
      isstart = false
    end
    currentIndex = currentIndex + cs
    len = len + 1
  end
  local tempvale = ""
  local tempvale2 = ""
  local templen = 0
  if 0 < #starindex then
    for i = 1, #starindex do
      templen = endindex[i] - starindex[i] + 1
      tempvale = string.sub(str, starindex[i], templen)
      table.insert(startresut, tempvale)
      tempvale2 = string.sub(str, laststarindex[i], lastendindex[i])
      table.insert(endresut, tempvale2)
    end
  end
  local pos = 0
  local tleth = string.len(result)
  if 0 < #endresut and 0 < #laststarindex then
    templen = laststarindex[#laststarindex] - endindex[#endindex] - 1
    pos = endindex[#endindex] + 1
    result = string.sub(result, pos, laststarindex[#laststarindex] - 1)
  end
  return result, startresut, endresut
end

function ExitGameMenuView:UpdateRightctrl(index)
  local selectindex = index
  if self.isshowNew then
    selectindex = selectindex + 2
  end
  self.widgets.rightctrl:setSelectedIndex(selectindex)
end

function ExitGameMenuView:DownloadPng(owid, Icon)
  if owid == nil then
    return
  end
  local fileroot = "data/http/thumbs/"
  local uin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/map?act=getMapDownloadUrl&wid=" .. owid
  url = url .. "&cloud=1"
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, function(data)
    if data and type(data) == "table" and data.ret == 0 and data.root and data.thumb_md5 then
      local imgUrl = data.root .. data.thumb_md5 .. ".png"
      local url_list = {imgUrl}
      local cache_file_path = fileroot .. ns_advert.func.trimUrlFile(imgUrl)
      LoadDownloadThumbnail(url_list, cache_file_path, Icon, nil, nil, nil)
    end
  end)
end

function ExitGameMenuView:IsRewardExit()
  if tolua.isnull(self.widgets.reward) then
    return false
  end
  return true
end

function ExitGameMenuView:SetRewardState(state)
  self.widgets.reward:setTouchable(true)
  self.widgets.reward:setGrayed(false)
  if state < 2 then
    self:UpdateLikeRewardControl(state)
  else
    self.widgets.reward:setTouchable(false)
    self.widgets.reward:setGrayed(true)
  end
end

function ExitGameMenuView:SetRewardText(text, isnum)
  if isnum then
    self:UpdatRewardtext(text)
  elseif self.widgets.rewardtext then
    self.widgets.rewardtext:setText(text)
  end
end

function ExitGameMenuView:SetRewardVisible(visible)
  self.widgets.reward:setVisible(visible)
end

function ExitGameMenuView:UpdateImage(owid)
  threadpool:work(function()
    self.widgets.n0N21MapPic:setIcon("test")
    local obj = tolua.cast(self.widgets.n0N21MapPic, "miniui.GLoader")
    if obj.setForceIcon then
      obj:setForceIcon(self:GetLocalMapThumbPath(owid))
    else
      obj:setURL(self:GetLocalMapThumbPath(owid))
    end
  end)
end

function ExitGameMenuView:GetCountStr(num)
  if num == nil then
    return ""
  end
  local strnum = tonumber(num)
  if num == 0 then
    return ""
  end
  if 10000 <= num then
    if GetS(3841) then
      strnum = string.format("%.1f", num / 10000) .. GetS(3841)
    else
      strnum = string.format("%.1f", num)
    end
  end
  return strnum
end

function ExitGameMenuView:InitCollectBtnState(CurArchiveMap, collect_count)
  local collectcount = 0
  if CurArchiveMap then
    if not CurArchiveMap.fromHttp then
      if self.widgets.support then
        self.widgets.support:setVisible(true)
      end
      if IsMapCollected(CurArchiveMap.owid) then
        self:UpdateSupporControl(1)
      else
        self:UpdateSupporControl(0)
      end
      if collect_count then
        collectcount = collect_count
      elseif CurArchiveMap.collectc then
        collectcount = CurArchiveMap.collectc
      end
      if 0 < collectcount then
        local count_str = self:GetCountStr(collectcount)
        self:UpdateLikeSupporttext(count_str)
        return
      else
        if self.widgets.supporttext then
          self.widgets.supporttext:setText(GetS(25228))
        end
        return
      end
    elseif self.widgets.support then
      self.widgets.support:setVisible(false)
    end
  elseif self.widgets.support then
    self.widgets.support:setVisible(false)
  end
end

function ExitGameMenuView:InitLikeBtnState(CurArchiveMap, like_count, dislike_count)
  local likecount = 0
  local dislikecount = 0
  if CurArchiveMap then
    if self.widgets.nliketext then
      self.widgets.nliketext:setText(GetS(25260))
    end
    if like_count then
      likecount = like_count
    elseif CurArchiveMap.like then
      likecount = CurArchiveMap.like
    end
    if dislike_count then
      dislikecount = dislike_count
    elseif CurArchiveMap.dislike then
      dislikecount = CurArchiveMap.dislike
    end
    if dislikecount < 0 then
      dislikecount = 0
    end
    if likecount <= 0 then
      likecount = 0
      if self.widgets.liketext then
        self.widgets.liketext:setText(GetS(25259))
      end
      self.likeState = true
    else
      local count_str = self:GetCountStr(likecount)
      if self.widgets.liketext then
        self.widgets.liketext:setText(count_str)
      end
      self.likeState = false
    end
    ReqMapLikeState(CurArchiveMap)
  end
  self:UpdatePercentage(likecount, dislikecount)
end

function ExitGameMenuView:InitShareBtnState(CurArchiveMap, share_count)
  local sharecount = 0
  if CurArchiveMap then
    if share_count then
      sharecount = share_count
    elseif CurArchiveMap.share then
      sharecount = CurArchiveMap.share
    end
    if 0 < sharecount then
      local count_str = self:GetCountStr(sharecount)
      self:UpdateSharetexttext(count_str)
      return
    else
      if self.widgets.sharetext then
        self.widgets.sharetext:setText(GetS(25261))
      end
      return
    end
  end
  if self.widgets.sharetext then
    self.widgets.sharetext:setText(GetS(1070))
  end
end

function ExitGameMenuView:InitArchiveInfoLikeBtnIconState(like, dislike)
  if like then
    self:UpdatelikeControl(1)
    if self.likeState then
      self.widgets.liketext:setText("1")
    end
  else
    self:UpdatelikeControl(0)
  end
  if dislike then
    self:UpdateNlikeControl(1)
  else
    self:UpdateNlikeControl(0)
  end
end

function ExitGameMenuView:UpdateNlikeControl(index)
  if self.isshowNew then
    self.widgets.NewLikeNlikeControl:setSelectedIndex(index)
  else
    self.widgets.nlikeControl:setSelectedIndex(index)
  end
end

function ExitGameMenuView:UpdatelikeControl(index)
  if self.isshowNew then
    self.widgets.NewLikeLikeControl:setSelectedIndex(index)
  else
    self.widgets.likeControl:setSelectedIndex(index)
  end
end

function ExitGameMenuView:UpdateSupporControl(index)
  if self.isshowNew then
    self.widgets.NewLikeSupportControl:setSelectedIndex(index)
  else
    self.widgets.supporControl:setSelectedIndex(index)
  end
end

function ExitGameMenuView:UpdateLikeRewardControl(index)
  if self.isshowNew then
    self.widgets.LikeRewardControl:setSelectedIndex(index)
  else
    self.widgets.rewardControl:setSelectedIndex(index)
  end
end

function ExitGameMenuView:UpdateLikeSupporttext(str)
  if self.isshowNew then
    self.widgets.NewLikeSupportText:setText(str)
  else
    self.widgets.supporttext:setText(str)
  end
end

function ExitGameMenuView:UpdateSharetexttext(str)
  if self.isshowNew then
    self.widgets.NewLikeShareText:setText(str)
  else
    self.widgets.sharetext:setText(str)
  end
end

function ExitGameMenuView:UpdatRewardtext(str)
  if self.isshowNew then
    self.widgets.LikeRewardtext:setText(str)
  else
    self.widgets.rewardtext:setText(str)
  end
end

function ExitGameMenuView:SetMenuVisible(visible)
  self.widgets.menu:setVisible(visible)
end

function ExitGameMenuView:GetMenuVisible()
  return self.widgets.menu:isVisible()
end

function ExitGameMenuView:UpdateCollectBtnState(isCollect, count)
  if isCollect then
    self:UpdateSupporControl(1)
  else
    self:UpdateSupporControl(0)
  end
  if count then
    if 0 < count then
      local num = self:GetCountStr(count)
      self:UpdateLikeSupporttext(num)
    elseif self.widgets.supporttext then
      self.widgets.supporttext:setText(GetS(25228))
    end
  end
end

function ExitGameMenuView:AddLikeMap(like_count, dislike_count)
  self:UpdatelikeControl(1)
  if 0 < like_count then
    local count_str = self:GetCountStr(like_count)
    if self.widgets.liketext then
      self.widgets.liketext:setText(count_str)
    end
  elseif self.widgets.liketext then
    self.widgets.liketext:setText(GetS(25259))
  end
  self:UpdatePercentage(like_count, dislike_count)
end

function ExitGameMenuView:CancelLikeMap(like_count, dislike_count)
  self:UpdatelikeControl(0)
  if 0 < like_count then
    local count_str = self:GetCountStr(like_count)
    if self.widgets.liketext then
      self.widgets.liketext:setText(count_str)
    end
  elseif self.widgets.liketext then
    self.widgets.liketext:setText(GetS(25259))
  end
  self:UpdatePercentage(like_count, dislike_count)
end

function ExitGameMenuView:AddDislikeMap(like_count, dislike_count)
  self:UpdateNlikeControl(1)
  if self.widgets.nliketext then
    self.widgets.nliketext:setText(GetS(25260))
  end
  self:UpdatePercentage(like_count, dislike_count)
end

function ExitGameMenuView:CancelDislikeMap(like_count, dislike_count)
  self:UpdateNlikeControl(0)
  if self.widgets.nliketext then
    self.widgets.nliketext:setText(GetS(25260))
  end
  self:UpdatePercentage(like_count, dislike_count)
end

function ExitGameMenuView:UpdataShareCountMap(share_count)
  if share_count then
    if 0 < share_count then
      local count = self:GetCountStr(share_count)
      self:UpdateSharetexttext(count)
    elseif self.widgets.sharetext then
      self.widgets.sharetext:setText(GetS(25260))
    end
  elseif self.widgets.sharetext then
    self.widgets.sharetext:setText(GetS(25260))
  end
end

function ExitGameMenuView:Single()
  self.widgets.leftCameractrl:setSelectedIndex(1)
end

function ExitGameMenuView:Muilt()
  self.widgets.leftCameractrl:setSelectedIndex(0)
end

function ExitGameMenuView:OtherSingle()
  self:Single()
  self:SetLeftBtnCtrl(1)
  self:UpdateRightctrl(1)
  self.widgets.menutype:setSelectedIndex(0)
  self.widgets.focusctrl:setSelectedIndex(0)
  self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(3795))
end

function ExitGameMenuView:OtherMuilt(mapid, fromowid)
  self:Single()
  self:SetLeftBtnCtrl(0)
  self.widgets.focusctrl:setSelectedIndex(0)
  self:UpdateRightctrl(1)
  self.widgets.menutype:setSelectedIndex(0)
  local needShow, canTouch, isPublic = self:NeedShowChangeSec(fromowid)
  if needShow and canTouch then
    if isPublic then
      self:SetLeftBtnCtrl(1)
      self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(28945), GetS(28967), 1)
      self.ReportFun("PrivateRoomSwitch", "view")
    else
      self:SetLeftBtnCtrl(2)
      self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(28944), GetS(28966), 2)
      self.ReportFun("OpenRoomSwitch", "view")
    end
  end
end

function ExitGameMenuView:OtherCloud(mapid, fromowid)
  self:Muilt()
  self.widgets.focusctrl:setSelectedIndex(0)
  self:UpdateRightctrl(1)
  self.widgets.menutype:setSelectedIndex(0)
  self:SetLeftBtnCtrl(0)
  if RentPermitCtrl:IsSelfPersonalQuickUpRentRoom() then
    local needShow, canTouch, isPublic = self:NeedShowChangeSec(fromowid)
    if needShow and canTouch then
      if isPublic then
        self:SetLeftBtnCtrl(1)
        self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(28945), GetS(28967), 1)
        self.ReportFun("PrivateSeverSwitch", "view")
      else
        self:SetLeftBtnCtrl(2)
        self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(28944), GetS(28966), 2)
        self.ReportFun("OpenServerSwitch", "view")
      end
    end
  elseif GetInst("lobbyInterface"):GetEnterSecRoomMode(fromowid) == 3 and not IsCloudServerRoomOwner() then
    self:SetLeftBtnCtrl(2)
    self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(28946), nil, 3)
    self.ReportFun("OpenPrivateServer", "view")
  end
end

function ExitGameMenuView:OtherTemp()
  self:Single()
  self:SetLeftBtnCtrl(3)
  self:UpdateRightctrl(1)
  self.widgets.menutype:setSelectedIndex(0)
  self.widgets.focusctrl:setSelectedIndex(0)
  self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(3795))
  self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(34418))
  self.ReportFun("CreateDevide", "view")
end

function ExitGameMenuView:OtherClient()
  self:Muilt()
  self:SetLeftBtnCtrl(0)
  self:UpdateRightctrl(1)
  self.widgets.menutype:setSelectedIndex(0)
  self.widgets.focusctrl:setSelectedIndex(0)
end

function ExitGameMenuView:OtherFriend()
  self:Muilt()
  self:SetLeftBtnCtrl(0)
  self:UpdateRightctrl(0)
  self.widgets.focusctrl:setSelectedIndex(1)
end

function ExitGameMenuView:SelfSingle()
  self:Single()
  self:SetLeftBtnCtrl(3)
  self:UpdateRightctrl(0)
  self.widgets.menutype:setSelectedIndex(1)
  self.widgets.focusctrl:setSelectedIndex(1)
end

function ExitGameMenuView:SelfSingleMark(mapid)
  self:SelfSingle()
  if self:IsUpload(mapid) then
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(3795))
  else
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(25825))
  end
  self.ReportFun("PlayMode", "view")
  self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(719))
end

function ExitGameMenuView:SelfSingleCreate(mapid)
  self:SelfSingle()
  if self:IsUpload(mapid) then
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(3795))
  else
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(25825))
  end
  self.ReportFun("AdventureMode", "view")
  self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(3193))
end

function ExitGameMenuView:SelfSingleAdventure(mapid)
  self:SelfSingle()
  if self:IsUpload(mapid) then
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(3795))
  else
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(25825))
  end
  self.ReportFun("CreationMode", "view")
  self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(3194))
end

function ExitGameMenuView:SelfSingleOther(mapid)
  self:SelfSingle()
  self:SetLeftBtnCtrl(1)
  if self:IsUpload(mapid) then
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(3795))
  else
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(25825))
  end
end

function ExitGameMenuView:SelfSingleGameRun(mapid)
  self:SelfSingle()
  if self:IsUpload(mapid) then
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(3795))
  else
    self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(25825))
  end
  self.ReportFun("EditMode", "view")
  self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(720))
end

function ExitGameMenuView:SelfMuilt(mapid, fromowid)
  self:Single()
  self.widgets.focusctrl:setSelectedIndex(1)
  self:SetLeftBtnCtrl(0)
  self:UpdateRightctrl(0)
  self.widgets.menutype:setSelectedIndex(1)
  local needShow, canTouch, isPublic = self:NeedShowChangeSec(fromowid)
  if needShow and canTouch then
    if isPublic then
      self:SetLeftBtnCtrl(1)
      self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(28945), GetS(28967), 1)
      self.ReportFun("PrivateRoomSwitch", "view")
    else
      self:SetLeftBtnCtrl(2)
      self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(28944), GetS(28966), 2)
      self.ReportFun("OpenRoomSwitch", "view")
    end
  end
end

function ExitGameMenuView:SelfFriend(mapid, fromowid)
  self:Single()
  self.widgets.focusctrl:setSelectedIndex(1)
  self:SetLeftBtnCtrl(0)
  self:UpdateRightctrl(0)
  self.widgets.menutype:setSelectedIndex(1)
  local needShow, canTouch, isPublic = self:NeedShowChangeSec(fromowid)
  if needShow and canTouch then
    if isPublic then
      self:SetLeftBtnCtrl(1)
      self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(28945), GetS(28967), 1)
      self.ReportFun("PrivateRoomSwitch", "view")
    else
      self:SetLeftBtnCtrl(2)
      self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(28944), GetS(28966), 2)
      self.ReportFun("OpenRoomSwitch", "view")
    end
  end
end

function ExitGameMenuView:SelfeCloud(mapid, fromowid)
  self:Muilt()
  self.widgets.focusctrl:setSelectedIndex(1)
  self:UpdateRightctrl(0)
  self.widgets.menutype:setSelectedIndex(1)
  self:SetLeftBtnCtrl(0)
  if RentPermitCtrl:IsSelfPersonalQuickUpRentRoom() then
    local needShow, canTouch, isPublic = self:NeedShowChangeSec(fromowid)
    if needShow and canTouch then
      if isPublic then
        self:SetLeftBtnCtrl(1)
        self:SetLeftBtnStatus(self.widgets.leftBlueBtn, GetS(28945), GetS(28967), 1)
        self.ReportFun("PrivateSeverSwitch", "view")
      else
        self:SetLeftBtnCtrl(2)
        self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(28944), GetS(28966), 2)
        self.ReportFun("OpenServerSwitch", "view")
      end
    end
  elseif GetInst("lobbyInterface"):GetEnterSecRoomMode(fromowid) == 3 and not IsCloudServerRoomOwner() then
    self:SetLeftBtnCtrl(2)
    self:SetLeftBtnStatus(self.widgets.leftYellowBtn, GetS(28946), nil, 3)
    self.ReportFun("OpenPrivateServer", "view")
  end
end

function ExitGameMenuView:SelfClient()
  self:Muilt()
  self.widgets.focusctrl:setSelectedIndex(1)
  self:SetLeftBtnCtrl(0)
  self:UpdateRightctrl(0)
  self.widgets.menutype:setSelectedIndex(1)
end

function ExitGameMenuView:IsUpload(mapid)
  local worldDesc = AccountManager:findWorldDesc(mapid)
  if worldDesc then
    local worldopen = worldDesc.open
    if worldopen == 1 then
      return true
    elseif worldDesc.realowneruin and worldDesc.realowneruin ~= AccountManager:getUin() then
      return true
    end
  else
  end
  return false
end

function ExitGameMenuView:UpdatePercentage(like_count, dislike_count)
  if self.isshowNew then
    self.widgets.thumbupCount:setText(GetS(25269, like_count))
    local Percent = 0
    local allzero = false
    if like_count == 0 and dislike_count == 0 then
      allzero = true
    else
      Percent = like_count * 1 / (like_count * 1 + dislike_count * 1)
    end
    if 0 < Percent then
      Percent = string.format("%.3f", Percent)
      Percent = Percent * 100
    else
    end
    self.widgets.percent:setSelectedIndex(self:GetPercentageType(allzero, Percent))
    self.widgets.greentext:setText(Percent .. "%")
    self.widgets.redtext:setText(Percent .. "%")
    self.widgets.orangetext:setText(Percent .. "%")
    self.widgets.yellowtext:setText(Percent .. "%")
  end
end

function ExitGameMenuView:GetPercentageType(allzero, Percent)
  local type = 3
  if 95 <= Percent then
    type = 3
  elseif 60 <= Percent and Percent < 95 then
    type = 2
  elseif 20 <= Percent and Percent < 60 then
    type = 1
  elseif allzero then
    type = 3
  else
    type = 0
  end
  return type
end

function ExitGameMenuView:UpdateFriendListNum(count)
  if self.widgets.playmatelist and not tolua.isnull(self.widgets.playmatelist) then
    self.widgets.playmatelist:setNumItems(count)
  end
end

function ExitGameMenuView:UpdateListViewCell(item, idx, info)
  if not item or tolua.isnull(item) then
    return
  end
  local lbl_name = item:getChild("lbl_name")
  local icon_addSended = item:getChild("icon_addSended")
  local icon_head = item:getChild("icon_head")
  local icon_headframe = item:getChild("icon_headframe")
  local btn_add = item:getChild("btn_add")
  local btn_chat = item:getChild("btn_chat")
  lbl_name:setText(info.nickname)
  btn_add:setVisible(false)
  btn_chat:setVisible(false)
  icon_addSended:setVisible(false)
  profile = profile or {model = 0, skinid = 0}
  HeadCtrl:SetPlayerHeadIcoByUin(icon_head, info.uin, info.model, info.skinid)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(icon_headframe, 1)
  if info.uin == AccountManager:getUin() then
    return
  end
  if IsMyFriend(info.uin) then
    btn_chat:setVisible(true)
  else
    btn_add:setVisible(true)
  end
  local keydata = btn_chat:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn_chat, keydata.eventKey)
  end
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_chat, UIEventType_Click, function(obj, context)
    SandboxLua.eventDispatcher:Emit(nil, "OPEN_CHAT_CALL", MNSandbox.SandboxContext():SetData_Number("idx", idx))
  end)
  btn_chat:setCustomData({
    eventKey = tonumber(key)
  })
  keydata = btn_add:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn_add, keydata.eventKey)
  end
  key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_add, UIEventType_Click, function(obj, context)
    btn_add:setVisible(false)
    icon_addSended:setVisible(true)
    SandboxLua.eventDispatcher:Emit(nil, "ADD_FRIEND_CALL", MNSandbox.SandboxContext():SetData_Number("idx", idx))
    standReportEvent("20", "MINI_SETTINGEXIT_WINDOW_1\t", "ADDfriend", "click", {
      standby1 = string.format("\229\143\145\233\128\129\231\148\179\232\175\183\228\186\186%d, \232\162\171\231\148\179\232\175\183\232\128\133%d", AccountManager:getUin(), info.uin),
      standby2 = string.format("\230\136\191\233\151\180\230\136\144\229\145\152\228\186\186\230\149\176%d#\233\157\158\229\165\189\229\143\139\228\186\186\230\149\176%d", GetInst("BattleEndFriendListGData"):GetPlayMateNum(), GetInst("BattleEndFriendListGData"):GetNotFriendNum())
    })
  end)
  btn_add:setCustomData({
    eventKey = tonumber(key)
  })
end

function ExitGameMenuView:RenderPlaymateListItemNode(obj, idx, info)
  local item = tolua.cast(obj, "miniui.GComponent")
  self:UpdateListViewCell(item, idx, info)
  standReportEvent("20", "MINI_SETTINGEXIT_WINDOW_1\t", "ADDfriend", "view")
end

function ExitGameMenuView:NeedShowChangeSec(fromowid)
  if 0 ~= GetInst("lobbyInterface"):GetEnterSecRoomMode(fromowid) then
    local connectMode = RoomInteractiveData.RoomInfoMgr:GetRoomInfoParam("roomConnectMode")
    if 2 == connectMode or 1 == connectMode then
      return true, false
    else
      return true, true, RoomInteractiveData.RoomInfoMgr:GetRoomInfoParam("publicType") == 0
    end
  end
  return false
end
