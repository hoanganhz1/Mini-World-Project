local NewComeBackFrameView = Class("NewComeBackFrameView", ClassList.UIBaseView)
local newComebackFrameTexs = {
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_yw.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_yw.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_ft.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_ft.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_ty.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_ty.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_xbyy.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_xbyy.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_bxptyy.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_bxptyy.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_fy.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_fy.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_ry.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_ry.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_alby.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_alby.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_hy.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_hy.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_yny.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_yny.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_ey.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_ey.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_teqy.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_teqy.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_ydly.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_ydly.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_dy.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_dy.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_ydnxyy.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_ydnxyy.png"
  },
  {
    DialogBg = "ui/mobile/texture0/bigtex/img_newbackground_mly.png",
    EnterRoomBtnBg = "backflow_Immediately_risk_mly.png"
  }
}

function NewComeBackFrameView:Create(param)
  return ClassList.NewComeBackFrameView.new(param)
end

function NewComeBackFrameView:Init(param)
  self.NewComeBackFrame = getglobal("NewComeBackFrame")
  self.EnterRoomBtn = self:GetChild("EnterRoomBtn", NewComeBackFrame)
  local langueIdx = get_game_lang()
  if 0 < langueIdx then
    local enterRoomBtn = self:GetChild("EnterRoomBtn", NewComeBackFrame)
    if enterRoomBtn then
      local normalTexture = self:GetChild("Normal", enterRoomBtn)
      if normalTexture then
        normalTexture:SetTexUV(newComebackFrameTexs[langueIdx].EnterRoomBtnBg)
        normalTexture:SetSize(373, 143)
      end
      local pushedTexture = self:GetChild("PushedBG", enterRoomBtn)
      if pushedTexture then
        pushedTexture:SetTexUV(newComebackFrameTexs[langueIdx].EnterRoomBtnBg)
        pushedTexture:SetSize(373, 143)
      end
    end
    if langueIdx > #newComebackFrameTexs then
      langueIdx = #newComebackFrameTexs
    end
    local dialogBg = self:GetChild("Bkg", NewComeBackFrame)
    if dialogBg then
      dialogBg:SetTexture(newComebackFrameTexs[langueIdx].DialogBg)
    end
  end
end

function NewComeBackFrameView:showMapInfo(index, isShow)
  local btn = getglobal("NewComeBackFrameBtn" .. index)
  local name = getglobal("NewComeBackFrameAuthorName" .. index)
  if isShow then
    btn:Show()
    name:Show()
  else
    btn:Hide()
    name:Hide()
  end
end

function NewComeBackFrameView:refreshMapInfo(index, map)
  local t_LabelName = {
    427,
    1053,
    4703,
    4704,
    4705,
    4706,
    4707,
    4708,
    7570,
    320000,
    320001,
    320002
  }
  local type = getglobal("NewComeBackFrameBtn" .. index .. "Type")
  type:SetText(GetS(t_LabelName[map.label]))
  local NewComeBackFrameAuthorNameTxt = getglobal("NewComeBackFrameAuthorName" .. index .. "Txt")
  NewComeBackFrameAuthorNameTxt:SetText(map.map_name)
end

function NewComeBackFrameView:refreshMapTexture(index, filePath)
  local pic = getglobal("NewComeBackFrameBtn" .. index .. "Pic")
  pic:SetTexture(filePath, true)
end

function NewComeBackFrameView:resetTick()
  local NewComeBackFrameBtn1 = self:GetChild("Btn1", NewComeBackFrame)
  local Tick = self:GetChild("Tick", NewComeBackFrameBtn1)
  Tick:Show()
end

function NewComeBackFrameView:DownloadAlbumPic(info, filePath)
  local function downloadFinish()
    self:refreshAlbumPic()
  end
  
  ns_http.func.downloadPng(info.album_pic, filePath, nil, nil, downloadFinish)
end

function NewComeBackFrameView:IsDownloadFile(song_id)
  if gFunc_isStdioFileExist(path) then
    return true
  end
  return false
end

function NewComeBackFrameView:getBottomMap()
  local lang = get_game_lang()
  local mapIds = {}
  if lang == gb_enumLang.LANGUAGE_EN then
    mapIds = {
      4648292765958,
      27484660544946,
      59160077357670,
      18014131830274,
      26131726479744
    }
  elseif lang == gb_enumLang.LANGUAGE_ZHTW then
    mapIds = {
      36602847852337,
      39338683838579,
      1757739375814,
      64597480987656
    }
  elseif lang == gb_enumLang.LANGUAGE_VIE then
    mapIds = {
      46919412543695,
      51652423844078,
      79007006717813,
      49032366084844,
      9497207113227,
      30796120361162,
      82997156429372,
      3638940751110,
      99627268449399,
      54538689276428,
      71812964100161
    }
  elseif lang == gb_enumLang.LANGUAGE_THA then
    mapIds = {
      37173945738430,
      27780864267783,
      69721222632941,
      35743733634567,
      11988269520391,
      67749847167162,
      10897361128935,
      35743733634567,
      62604459103751
    }
  elseif lang == gb_enumLang.LANGUAGE_PTB then
    mapIds = {
      26883201848608,
      6357574371008,
      34493882643233,
      31569079938979,
      24237500740385,
      34936264274721
    }
  elseif lang == gb_enumLang.LANGUAGE_IND then
    mapIds = {
      91741530604333,
      75317551291781,
      4910192562578,
      3849392592523,
      37324364899512
    }
  elseif lang == gb_enumLang.LANGUAGE_MSA then
    mapIds = {
      4648292765958,
      27484660544946,
      59160077357670,
      18014131830274,
      26131726479744
    }
  elseif lang == gb_enumLang.LANGUAGE_JPN then
    mapIds = {
      19388570333412,
      10631091847692,
      17945459488606,
      65761298139613,
      63673896118751,
      26131726479744
    }
  else
    mapIds = {
      4648292765958,
      27484660544946,
      59160077357670,
      18014131830274,
      26131726479744
    }
  end
  return mapIds
end

local function Table_Rand(t)
  if t == nil then
    return {}
  end
  local tRet = {}
  local Total = table.getn(t)
  while 0 < Total do
    local i = math.random(1, Total)
    table.insert(tRet, t[i])
    t[i] = t[Total]
    Total = Total - 1
  end
  return tRet
end

function NewComeBackFrameView:RequestMapList()
  local gameLabel = 1
  local t_LabelName = {
    GetTextByID(3864, "\231\187\188\229\144\136"),
    GetTextByID(418, "\231\148\159\229\173\152"),
    GetTextByID(419, "\229\136\155\233\128\160"),
    GetTextByID(420, "\229\175\185\230\136\152"),
    GetTextByID(421, "\231\148\181\232\183\175"),
    GetTextByID(422, "\232\167\163\229\175\134"),
    GetTextByID(423, "\232\183\145\233\133\183"),
    GetTextByID(3027, "\229\133\182\228\187\150")
  }
  self.maps = GetInst("RoomService"):GetRoomMaps(gameLabel)
  if #self.maps < 3 then
    standReportEvent("9914", "RETURN_POPUP", "-", "view", {standby1 = 0})
    local mapIds = self:getBottomMap()
    
    local function func(maps, userdata)
      maps = Table_Rand(maps)
      self.maps = maps
      for i = 1, #maps do
        if 3 < i then
          return
        end
        local map = maps[i]
        local type = getglobal("NewComeBackFrameBtn" .. i .. "Type")
        type:SetText(t_LabelName[map.label])
        local NewComeBackFrameAuthorNameTxt = getglobal("NewComeBackFrameAuthorName" .. i .. "Txt")
        NewComeBackFrameAuthorNameTxt:SetText(map.name)
        local pic = getglobal("NewComeBackFrameBtn" .. i .. "Pic")
        local url_list = {}
        for i = 1, #mapservice.thumbnailServers do
          local server_url = mapservice.thumbnailServers[i]
          local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
          table.insert(url_list, url)
        end
        local cache_file_path = mapservice.downloadThumbnailRoot .. map.download_thumb_md5 .. ".png_"
        local check_md5 = map.download_thumb_md5
        DownloadThumbnail(url_list, cache_file_path, nil, check_md5, nil, nil, function(errCode, file_path)
          if not tolua.isnull(pic) then
            pic:SetTexture(file_path, true)
          end
        end)
      end
    end
    
    ReqMapInfo(mapIds, func)
  else
    for i = 1, 3 do
      local map = self.maps[i]
      if map then
        local type = getglobal("NewComeBackFrameBtn" .. i .. "Type")
        type:SetText(t_LabelName[map.label])
        local NewComeBackFrameAuthorNameTxt = getglobal("NewComeBackFrameAuthorName" .. i .. "Txt")
        NewComeBackFrameAuthorNameTxt:SetText(map.map_name)
        local dir = "data/http/comeBack/"
        if not gFunc_isStdioDirExist(dir) then
          gFunc_makeStdioDir(dir)
        end
        local savePath = dir .. tostring(map.map_type)
        local pngFormat = ".png"
        local filePath = savePath .. pngFormat
        local pic = getglobal("NewComeBackFrameBtn" .. i .. "Pic")
        if self:IsDownloadFile(filePath) then
          pic:SetTexture(filePath, true)
        else
          local function callback(data, val)
            pic:SetTexture(filePath, true)
            
            if val == 0 and data and data.savePath then
              pic:SetTexture(data.savePath, true)
            end
          end
          
          ns_http.func.downloadPng(map.thumbnail, filePath, nil, nil, callback)
        end
      end
    end
    standReportEvent("9914", "RETURN_POPUP", "-", "view", {standby1 = 1})
  end
  local NewComeBackFrameBtn1 = self:GetChild("Btn1", NewComeBackFrame)
  local Tick = self:GetChild("Tick", NewComeBackFrameBtn1)
  Tick:Show()
end
