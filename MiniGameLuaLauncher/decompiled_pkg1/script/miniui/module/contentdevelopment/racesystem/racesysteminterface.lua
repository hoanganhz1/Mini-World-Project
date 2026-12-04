gRaceSystemEnum = {
  CategoryEnum = {themeCategory = 5},
  TypeEnum = {
    all = 0,
    map = 8,
    source = 7
  },
  StatusEnum = {
    noBegin = 6,
    contribute = 1,
    judge = 2,
    racing = 3,
    over = 4
  }
}

function FormatUnixTime2Date(unixTime)
  if unixTime and 0 <= unixTime then
    local temptime = unixTime
    if 9999999999 < temptime then
      if 0 < temptime % 1000 then
        return nil
      end
      temptime = temptime / 1000
    end
    local tb = {}
    tb.year = tonumber(os.date("%Y", temptime))
    tb.month = tonumber(os.date("%m", temptime))
    tb.day = tonumber(os.date("%d", temptime))
    tb.hour = tonumber(os.date("%H", temptime))
    tb.minute = tonumber(os.date("%M", temptime))
    tb.second = tonumber(os.date("%S", temptime))
    return tb
  end
  return nil
end

function RaceSystemSetIcoAndFrame(ico, icoFrame, uin)
  HeadCtrl:DefaultHeadTex(ico)
  if t_exhibition:CheckOtherProfileBlackStat(uin) then
    ico:setIcon("ui/snap_jubao.png")
  elseif AccountManager:getUin() == uin then
    HeadFrameCtrl:CurrentHeadFramePic(icoFrame)
    HeadCtrl:CurrentIconHead(ico)
  else
    local realowneruin = uin
    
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
            playerInfo.HasAvatar = profile.RoleInfo.HasAvatar
            if 0 >= playerInfo.Model then
              playerInfo.Model = 2
            end
          end
          if profile.head_frame_id then
            setUIObjectHeadPic(icoFrame, profile.head_frame_id)
          end
          HeadCtrl:SetPlayerHeadIcoByUin(ico, realowneruin, playerInfo.Model, playerInfo.SkinID, playerInfo.HasAvatar)
        end
      end
    end
    
    t_exhibition:GetPlayerProfileByUin(uin, callBack, nil)
  end
end

gRaceSystemInterface = {
  index = 0,
  ResetIndex = function(self)
    self.index = 0
  end,
  AddCoverPicture = function(self, success_callback, myself)
    print("gRaceSystemInterface:AddCoverPicture:")
    local temppic = g_photo_root .. "RaceSystemUp_temp.png"
    self.index = self.index + 1
    local temppicname = g_photo_root .. "RaceSystemUp_temp1.png"
    local picname = g_photo_root .. "RaceSystemUp" .. self.index .. ".png"
    local pictype
    if gFunc_isStdioFileExist(picname) then
      gFunc_deleteStdioFile(picname)
    end
    
    function gRaceSystemInterface.upload_pic_callback()
      local picSize = gFunc_getStdioFileSize(temppic)
      picSize = picSize / 1024
      local tipstring = GetS(25764) .. "\n" .. tostring(512) .. "*" .. tostring(288) .. " < " .. GetS(25754) .. " < " .. tostring(2048) .. "*" .. tostring(2048) .. [[

 ]] .. GetS(25755) .. " < " .. tostring(5) .. "M"
      if 5120 <= picSize then
        MessageBox(4, tipstring)
        if myself then
          success_callback(myself, nil)
        else
          success_callback(nil)
        end
        return
      end
      local ret = Snapshot:cutPicMaxSize(temppic, temppicname, 512, 288)
      if 0 == ret then
        gFunc_renameStdioPath(temppicname, picname)
      else
        if 3 == ret then
          MessageBox(4, tipstring)
          if myself then
            success_callback(myself, nil)
          else
            success_callback(nil)
          end
          return
        else
        end
      end
      if gFunc_isStdioFileExist(picname) then
        if myself then
          success_callback(myself, picname)
        else
          success_callback(picname)
        end
      elseif myself then
        success_callback(myself, nil)
      else
        success_callback(nil)
      end
    end
    
    if GetClientInfo():isPC() then
      pictype = GetClientInfo():showImagePicker(temppic, 1, true)
    else
      pictype = GetClientInfo():showImagePicker(temppic, 1, false)
    end
    if pictype == 0 then
      if myself then
        success_callback(myself, nil)
      else
        success_callback(nil)
      end
    end
  end
}

function GetTerminalAndLangAndChannel()
  local terminal = "PC"
  if not GetClientInfo():isPC() then
    terminal = "mobile"
  end
  local lang = get_game_lang() or "nil"
  local channel_id = isEducationalVersion and (GetClientInfo():getChannelId() or 0) or 0
  return terminal, lang, channel_id
end

function RaceSystemOPenMapDetail(mapid)
  ShowMiniWorksMapDetailByMapID(mapid)
end

function RaceSystemOPenResourceDetail(resourceid, callFun, myself)
  local param = {}
  local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
  local itemInfo = skuInfoCache[resourceid]
  
  local function endcall()
    if myself then
      callFun(myself, resourceid)
    else
      callFun(resourceid)
    end
  end
  
  if itemInfo then
    RaceSystemOPenResourceDetailParaInit(param, itemInfo, endcall)
    GetInst("UIManager"):Open("ResourceShopItemDetail", param)
  else
    local resourceids = {}
    table.insert(resourceids, resourceid)
    
    local function reqendcall(ids, data)
      skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
      itemInfo = skuInfoCache[resourceid]
      if itemInfo then
        RaceSystemOPenResourceDetailParaInit(param, itemInfo, endcall)
        GetInst("UIManager"):Open("ResourceShopItemDetail", param)
      else
      end
    end
    
    GetInst("RaceSystemServer"):ReqResShopSkuInfo(resourceids, reqendcall, nil)
  end
end

function RaceSystemOPenResourceDetailParaInit(param, itemInfo, endcall)
  param.itemInfo = itemInfo
  param.showType = 2
  param.createType = SkuType.model
  if itemInfo and itemInfo.type then
    param.createType = itemInfo.type
  end
  param.callback = endcall
end

function RaceSystemContribute(raceName, raceId, raceType, callFun, myself)
  local uiData = {raceId = raceId, raceName = raceName}
  
  local function worksCallback(data)
    local isOpenContributionUi = data and 0 < #data
    if isOpenContributionUi then
      uiData.worksList = data
      GetInst("MiniUIManager"):OpenUI("raceContributionMain", "miniui/miniworld/RaceSystem", "raceContributionMainAutoGen", uiData)
    else
      local content = "\230\178\161\230\156\137\229\143\175\229\143\130\232\181\155\231\154\132\228\189\156\229\147\129\239\188\140\229\191\171\229\142\187\229\136\155\229\187\186\229\185\182\228\184\138\228\188\160\229\143\130\232\181\155\229\144\167~"
      local rightBtnText = "\229\136\155\229\187\186\228\189\156\229\147\129"
      GetInst("MessageBoxInterface"):dualBtnBox(content, GetS(3485), rightBtnText, function(_, type)
        if 0 == type then
        elseif 1 == type then
          RaceSystemJumpCreateWorld()
        end
      end, nil, true)
    end
    if myself then
      if callFun then
        callFun(myself, isOpenContributionUi)
      end
    elseif callFun then
      callFun(isOpenContributionUi)
    end
  end
  
  local function editCallback(data)
    if data then
      uiData.editData = data
    end
    if raceType == gRaceSystemEnum.TypeEnum.source then
      GetInst("RaceSystemServer"):GetEventResouce(raceId, worksCallback)
    elseif raceType == gRaceSystemEnum.TypeEnum.map then
      GetInst("RaceSystemServer"):GetEventMap(raceId, worksCallback)
    end
  end
  
  GetInst("RaceSystemServer"):GetMyWorks(nil, raceId, editCallback)
end

function RaceSystemJumpCreateWorld()
  if GetInst("MiniUIManager"):GetCtrl("RaceSystemMain") then
    GetInst("MiniUIManager"):GetCtrl("RaceSystemMain"):CloseClick()
  end
  OpenNewMiniUICreateWorld()
  SelectCreateWorldMode(3)
end

function RaceSystemJumpResourceCenter()
  MiniLobbyFrameCenterMiniWorksResourceShopBt_OnClick()
  GetInst("UIManager"):GetCtrl("ResourceShop"):CloseBtnClicked()
  GetInst("UIManager"):Open("ResourceCenter", {UpdateView = true})
  GetInst("UIManager"):GetCtrl("ResourceCenter"):LabBtnClicked(2)
  GetInst("UIManager"):GetCtrl("ResourceCenter"):LabLabelBtnCLicked(1)
end

function RaceSystemoOpenH5(url)
  local defaultType = 2
  if GetClientInfo().OpenCommunityProcess then
    GetClientInfo():setPause(true)
    local ret_ = GetClientInfo():OpenCommunityProcess(url, 1)
    if ret_ == 1 then
      g_openBrowserUrlAuth(url, defaultType)
    end
  else
    g_openBrowserUrlAuth(url, defaultType)
  end
end
