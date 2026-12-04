HeadCtrl = {
  headInfo = nil,
  headUrl = nil,
  otherHeadInfo = {},
  verifiedModelIDs = {},
  HeadInit = function(self)
  end,
  LoadAvatarBody = function(self)
  end,
  UseNewHead = function(self, headTpye, data)
  end,
  CurrentHeadIcon = function(self, iconName)
  end,
  CurrentIconHead = function(self, icon)
  end,
  MiniwMainHead = function(self)
  end,
  SetMiniwMainHead = function(self, icon)
  end,
  DefaultHead = function(self, icon)
  end,
  DefaultHeadTex = function(self, icon)
  end,
  SetAvatarHead = function(self, icon)
  end,
  DeleteHaedData = function(self)
  end,
  SetCurrentHeadIcon = function(self, icon, info)
  end,
  SetCurrentHeadIconTex = function(self, icon, info)
  end,
  SetAvatarHeadIcon = function(self, icon, plugin, id)
  end,
  SetAvatarHeadIconTex = function(self, icon, plugin, id)
  end,
  CheckHeadSame = function(self, headTpye, data)
  end,
  ChangeHeadReport = function(self)
  end,
  SetPlayerHeadByData = function(self, headicon, data)
  end,
  SetPlayerHead = function(self, iconName, type_, data)
  end,
  SetPlayerHeadTex = function(self, icon, type_, data)
  end,
  SetPlayerHeadByUin = function(self, iconName, uin, model, skinId, isHeadAvt)
  end,
  SetPlayerHeadIcoByUin = function(self, icon, uin, model, skinId, isHeadAvt)
  end,
  SearchAvatarInfo = function(self, uin)
  end,
  DownloadHeadOrSetHead = function(self, icon, url, saveKey)
  end,
  DownloadHeadOrSetHeadTex = function(self, icon, url, saveKey)
  end,
  CheckAvatarFileAndSetHead = function(self, icon, data, id)
  end,
  CheckAvatarFileAndSetHeadTex = function(self, icon, data, id)
  end,
  HeadReset = function(self)
  end,
  headInfoResetFlag = nil,
  uploadingHeadIcon = false,
  uploadNewHeadCnt = 0,
  initAvatarHeadUpdateTimer = function(self)
  end,
  removeAvatarHeadUpdateTimer = function(self)
  end,
  SaveCustomerHeadPath = function(self)
  end,
  GetCustomerHeadPath = function(self)
  end
}
local isSwitchHead = false
local otherHeadSaveId = 21000

function HeadCtrl:HeadInit()
  print("\232\174\190\231\189\174\229\164\180\229\131\143 HeadCtrl:HeadInit(): ", gDebugTraceback())
  HeadCtrl.headUrl = nil
  HeadCtrl:SaveCustomerHeadPath(nil)
  HeadFrameCtrl:SetHeadFrameId(1)
  local profile = WWW_get_self_profile()
  if profile and profile.uin == AccountManager:getUin() then
    if profile.header and profile.header.url then
      profile.head_checked = profile.header.checked or 0
      if profile.header.checked ~= 2 then
        HeadCtrl.headUrl = profile.header.url
        HeadCtrl:DownloadHeadOrSetHead(GetMiniLobbyRoleInfoIconFrame(), profile.header.url, "head_image_cache")
      end
    end
    if profile.head_frame_id and 1 < profile.head_frame_id then
      HeadFrameCtrl:SetHeadFrameId(profile.head_frame_id)
    end
  end
  HeadCtrl.headInfo = {}
  local headsData = GetAvatarHeads()
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]AvatarHeads \232\142\183\229\143\150\230\149\176\230\141\174=", headsData)
  if headsData ~= nil then
    HeadCtrl.headInfo = headsData
  else
    local index = GetHeadIconIndex()
    HeadCtrl.headInfo.index = 1
    HeadCtrl.headInfo.SavaIdNum = 1
    HeadCtrl.headInfo.data = {
      {
        id = 1,
        headTpye = 1,
        headPath = "ui/roleicons/" .. index .. ".png"
      }
    }
    SetAvatarHeads(HeadCtrl.headInfo)
  end
  HeadCtrl.headInfo.h = nil
  HeadCtrl.headInfo.avatarSeatInfo = nil
  HeadCtrl:MiniwMainHead()
end

function HeadCtrl:HeadReset()
  print("HeadCtrl:HeadReset(): ")
  HeadCtrl.headUrl = nil
  HeadCtrl:SaveCustomerHeadPath(nil)
  HeadFrameCtrl:SetHeadFrameId(1)
  local profile = WWW_get_self_profile()
  if profile and profile.uin == AccountManager:getUin() then
    if profile.header and profile.header.url then
      profile.head_checked = profile.header.checked or 0
      if profile.header.checked ~= 2 then
        HeadCtrl.headUrl = profile.header.url
      end
    end
    if profile.head_frame_id and 1 < profile.head_frame_id then
      HeadFrameCtrl:SetHeadFrameId(profile.head_frame_id)
    end
  end
end

function HeadCtrl:LoadAvatarBody()
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]LoadAvatarBody", gDebugTraceback())
  local model = UIActorBodyManager:getAvatarHeadBody()
  model:setBodyType(3)
  model:addAvatarPartModel(2, 1)
  model:addAvatarPartModel(3, 4)
  model:addAvatarPartModel(4, 6)
end

function GetAvatarHeads()
  local miniId = AccountManager:getUin()
  return getkv(miniId .. "AvatarHeads")
end

function SetAvatarHeads(heads)
  local miniId = AccountManager:getUin()
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]AvatarHeads \229\173\152\229\130\168 miniId=", miniId, "heads=", heads)
  return setkv(miniId .. "AvatarHeads", heads)
end

function SkinDataSort(data)
  if data.skin ~= nil then
    local tempSkin = deep_copy_table(data.skin)
    data.skin = {}
    if tempSkin then
      for k, v in pairs(tempSkin) do
        table.insert(data.skin, v)
      end
    end
  end
end

function HeadCtrl:getUploadHeadIconDir()
  local dir = "data/http/UploadHeadIcon/"
  if not gFunc_isStdioDirExist(dir) then
    gFunc_makeStdioDir(dir)
  end
  return dir
end

function HeadCtrl:getUploadNewHeadAvatarPath()
  local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  if seatInfo then
    local fileName = "AvatarHeadIcon_" .. tostring(AccountManager:getUin())
    if seatInfo and seatInfo.skin then
      for i = 1, 4 do
        local data = seatInfo.skin[i]
        if data and data.skin and data.skin.ModifyTime then
          fileName = fileName .. "_" .. data.skin.ModifyTime
        else
          fileName = fileName .. "_0"
        end
      end
    end
    local dir = self:getUploadHeadIconDir()
    return dir .. fileName .. ".png"
  end
  return ""
end

function HeadCtrl:saveUploadAvatarHeadIcon()
  local path = self:getUploadNewHeadAvatarPath()
  if path and 0 < #path and not gFunc_isStdioFileExist(path) then
    print("lwtao saveUploadAvatarHeadIcon path = " .. path)
    UIActorBodyManager:SaveCurAvatarHeadIcon(path)
  end
  return path
end

function HeadCtrl:doUploadNewHead(headPath)
  local function uploadMd5FileCallback(ret, token)
    if ret == 200 and token and string.sub(token, 1, 3) == "ok:" then
      local sub_token = string.sub(token, 4)
      
      sub_token = string_trim(sub_token)
      ns_http.func.set_user_profile_head2(headPath, sub_token, function(ret)
        self.uploadingHeadIcon = false
        if ret and string.sub(ret, 1, 3) == "ok:" then
          local fileMd5 = gFunc_getBigFileMd5(headPath)
          if ns_data and ns_data.self_profile then
            ns_data.self_profile.header2 = ns_data.self_profile.header2 or {}
            ns_data.self_profile.header2.md5 = fileMd5
          end
        else
        end
      end)
    else
      self.uploadingHeadIcon = false
    end
  end
  
  local function uploadMd5FilePreCallback(ret)
    if ret and string.sub(ret, 1, 3) == "ok:" then
      local upload_url = string.sub(ret, 4)
      upload_url = string_trim(upload_url)
      local result = ns_http.func.upload_md5_file(headPath, upload_url, uploadMd5FileCallback)
      if result == 0 then
        self.uploadingHeadIcon = false
      end
    else
      self.uploadingHeadIcon = false
    end
  end
  
  print("lwtaoP doUploadNewHead self.uploadNewHeadCnt = " .. self.uploadNewHeadCnt)
  self.uploadNewHeadCnt = self.uploadNewHeadCnt + 1
  threadpool:work(function()
    if not gFunc_isStdioFileExist(headPath) then
      threadpool:wait(2)
    end
    if gFunc_isStdioFileExist(headPath) and not self.uploadingHeadIcon then
      self.uploadingHeadIcon = true
      ns_http.func.upload_md5_file_pre(uploadMd5FilePreCallback)
    end
  end)
end

function HeadCtrl:CheckUploadNewHead(headPath)
  if not headPath or #headPath <= 0 then
    return
  end
  if self.uploadNewHeadCnt and self.uploadNewHeadCnt >= 1 then
    print("lwtaoP CheckUploadNewHead self.uploadNewHeadCnt = " .. self.uploadNewHeadCnt)
    return
  end
  local fileMd5 = gFunc_getBigFileMd5(headPath)
  local profile
  if ns_data and ns_data.self_profile then
    profile = ns_data.self_profile
  end
  if profile and profile.uin == AccountManager:getUin() then
    if profile.header2 and profile.header2.md5 then
      if profile.header2.md5 ~= fileMd5 then
        self:doUploadNewHead(headPath)
      end
    else
      self:doUploadNewHead(headPath)
    end
  end
end

function HeadCtrl:UseNewHead(headTpye, data)
  local headIcon = GetMiniLobbyRoleInfoIconFrame()
  local head_path_ = HeadCtrl:GetCustomerHeadPath()
  if head_path_ and 0 < #head_path_ and gIsFileExist(head_path_) then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]UseNewHead-\232\135\170\229\174\154\228\185\137\229\155\190\231\137\135=" + head_path_)
    if tolua.type(headIcon) == "miniui.GLoader" then
      if tolua.isnull(headIcon) then
        return
      end
      headIcon:setIcon(head_path_)
    else
      headIcon:SetTexture(head_path_)
      IconFit(headIcon)
    end
    return
  end
  if HeadCtrl.headInfo == nil then
    HeadCtrl:HeadInit()
  end
  local isSameHead = HeadCtrl:CheckHeadSame(headTpye, data)
  if isSameHead == false then
    HeadCtrl:ChangeHeadReport()
    HeadCtrl:DeleteHaedData()
  end
  if data then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]UseNewHead-headTpye=" + headTpye + " | isSame=" + tostring(isSameHead) + " | data=" + data)
    if headTpye == 1 and type(data) == "string" then
      if isSameHead == false then
        local info = {
          id = HeadCtrl.headInfo.index + 1,
          headTpye = headTpye,
          headPath = data
        }
        table.insert(HeadCtrl.headInfo.data, info)
        HeadCtrl:AddUseHeadIdx()
        SetAvatarHeads(HeadCtrl.headInfo)
      end
      if tolua.type(headIcon) == "miniui.GLoader" then
        if tolua.isnull(headIcon) then
          return
        end
        headIcon:setIcon(data)
      else
        headIcon:SetTexture(data, true)
      end
      local srcPath = data
      local destPath = self:getUploadHeadIconDir() .. string.gsub(data, "/", "_")
      if not gIsFileExist(destPath) then
      end
      local profile
      if ns_data and ns_data.self_profile then
        profile = ns_data.self_profile
      end
      if profile and profile.uin == AccountManager:getUin() and profile.RoleInfo and profile.RoleInfo.HasAvatar == 0 then
        self:CheckUploadNewHead(destPath)
      end
    end
    if headTpye == 2 and type(data) == "table" then
      if isSameHead == true then
        HeadCtrl:SetAvatarHeadIcon(headIcon, data, HeadCtrl.headInfo.index)
      else
        local info = {
          id = HeadCtrl.headInfo.index + 1,
          headTpye = headTpye,
          skin = data
        }
        table.insert(HeadCtrl.headInfo.data, info)
        HeadCtrl:AddUseHeadIdx()
        SetAvatarHeads(HeadCtrl.headInfo)
        HeadCtrl:CheckAvatarFileAndSetHead(headIcon, info.skin, HeadCtrl.headInfo.index)
      end
    end
  end
end

function HeadCtrl:CurrentHeadIcon(name)
  if not name then
    return
  end
  local icon
  if tolua.type(name) == "miniui.GLoader" then
    icon = name
  else
    if name == nil or #name <= 0 then
      return
    end
    icon = getglobal(name)
  end
  if gIsSingleGame then
    HeadCtrl:DefaultHead(icon)
    return
  end
  if CheckUinLogin(true) == false then
    HeadCtrl:DefaultHead(icon)
    return
  end
  local head_path_ = HeadCtrl:GetCustomerHeadPath()
  print("\230\181\139\232\175\149\229\164\180\229\131\143111 head_path_=", head_path_)
  if head_path_ and 0 < #head_path_ and gIsFileExist(head_path_) then
    if icon.SetTexture then
      icon:SetTexture(head_path_)
    else
      print("\228\184\141\230\148\175\230\140\129\232\175\165\230\150\185\230\179\149 SetTexture")
    end
    if icon.SetTexUV then
      IconFit(icon)
    else
      print("\228\184\141\230\148\175\230\140\129\232\175\165\230\150\185\230\179\149 SetTexUV")
    end
    local roleIcon = GetMiniLobbyRoleInfoIconFrame()
    if roleIcon.GetName then
      showPicNoStretch(roleIcon:GetName())
    end
    if HeadCtrl.headInfo == nil then
      HeadCtrl:HeadInit()
    end
  elseif HeadCtrl.headUrl ~= nil then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]headUrl=", HeadCtrl.headUrl)
    HeadCtrl:DefaultHead(icon)
    HeadCtrl:DownloadHeadOrSetHead(icon, HeadCtrl.headUrl, "head_image_cache")
  elseif HeadCtrl.headInfo == nil then
    HeadCtrl:HeadInit()
    HeadCtrl:SetAvatarHead(icon)
  else
    HeadCtrl:SetAvatarHead(icon)
  end
end

function HeadCtrl:CurrentIconHead(Icon)
  if tolua.isnull(Icon) then
    return
  end
  if gIsSingleGame then
    HeadCtrl:DefaultHeadTex(Icon)
    return
  end
  if CheckUinLogin(true) == false then
    HeadCtrl:DefaultHeadTex(Icon)
    return
  end
  local head_path_ = HeadCtrl:GetCustomerHeadPath()
  if head_path_ and 0 < #head_path_ and gIsFileExist(head_path_) then
    Icon:setIcon(head_path_)
    local roleIcon = GetMiniLobbyRoleInfoIconFrame()
    if roleIcon and roleIcon.GetName then
      showPicNoStretch(roleIcon:GetName())
    end
    if HeadCtrl.headInfo == nil then
      HeadCtrl:HeadInit()
    end
  elseif HeadCtrl.headUrl ~= nil then
    HeadCtrl:DefaultHeadTex(Icon)
    HeadCtrl:DownloadHeadOrSetHeadTex(Icon, HeadCtrl.headUrl, "head_image_cache")
  elseif HeadCtrl.headInfo == nil then
    HeadCtrl:HeadInit()
    HeadCtrl:SetAvatarHeadTex(Icon)
  else
    HeadCtrl:SetAvatarHeadTex(Icon)
  end
end

function HeadCtrl:MiniwMainHead()
  local headIcon = GetMiniLobbyRoleInfoIconFrame()
  if IsStandAloneMode() or CheckUinLogin(true) == false then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]HeadCtrl:MiniwMainHead(): DefaultHead \229\141\149\230\156\186\230\168\161\229\188\143")
    HeadCtrl:DefaultHead(headIcon)
    return
  end
  local head_path_ = HeadCtrl:GetCustomerHeadPath()
  if head_path_ and 0 < #head_path_ and gIsFileExist(head_path_) then
    if tolua.type(headIcon) == "miniui.GLoader" then
      if tolua.isnull(headIcon) then
        print("[\232\174\190\231\189\174\229\164\180\229\131\143]HeadCtrl:MiniwMainHead(): \232\135\170\229\174\154\228\185\137\229\155\190\231\137\135 tolua.isnull(headIcon)")
        return
      end
      print("[\232\174\190\231\189\174\229\164\180\229\131\143]HeadCtrl:MiniwMainHead(): \232\135\170\229\174\154\228\185\137\229\155\190\231\137\1351 head_path_ = " + head_path_)
      headIcon:setIcon(head_path_)
    else
      print("[\232\174\190\231\189\174\229\164\180\229\131\143]HeadCtrl:MiniwMainHead(): \232\135\170\229\174\154\228\185\137\229\155\190\231\137\1352 head_path_ = " + head_path_)
      headIcon:SetTexture(head_path_)
      showPicNoStretch(headIcon:GetName())
    end
  elseif HeadCtrl.headUrl ~= nil then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]HeadCtrl:MiniwMainHead(): DownloadHeadOrSetHead headUrl=", HeadCtrl.headUrl)
    HeadCtrl:DefaultHead(headIcon)
    HeadCtrl:DownloadHeadOrSetHead(headIcon, HeadCtrl.headUrl, "head_image_cache")
  elseif HeadCtrl.headInfo == nil then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]HeadCtrl:MiniwMainHead(): HeadCtrl.headInfo==nil")
    HeadCtrl:DefaultHead(headIcon)
  else
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]HeadCtrl:MiniwMainHead(): HeadCtrl.headInfo~=nil")
    HeadCtrl:SetMiniwMainHead(headIcon)
  end
  HeadFrameCtrl:MiniwMainHeadFrame()
end

function HeadCtrl:SetMiniwMainHead(icon)
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]SetMiniwMainHead", gDebugTraceback())
  threadpool:work(function()
    local function updateHead(seatInfo)
      if seatInfo and seatInfo.using then
        if not seatInfo.skin or not next(seatInfo.skin) then
          local ShopDataManager = GetInst("ShopDataManager")
          
          seatInfo = {
            skin = {}
          }
          seatInfo.skin[1] = {
            cfg = ShopDataManager:GetSkinPartDefById(2)
          }
          seatInfo.skin[4] = {
            cfg = ShopDataManager:GetSkinPartDefById(3)
          }
          seatInfo.skin[6] = {
            cfg = ShopDataManager:GetSkinPartDefById(4)
          }
        end
        print("[\232\174\190\231\189\174\229\164\180\229\131\143]SetMiniwMainHead \232\142\183\229\143\150\232\163\133\230\137\174\228\191\161\230\129\175 seatInfo is not nil")
        HeadCtrl:UseNewHead(2, seatInfo)
        HeadCtrl.headInfo.avatarSeatInfo = seatInfo
      else
        print("[\232\174\190\231\189\174\229\164\180\229\131\143]SetMiniwMainHead \232\142\183\229\143\150\232\163\133\230\137\174\228\191\161\230\129\175 seatInfo is nil")
        HeadCtrl:DefaultHead(icon)
      end
    end
    
    GetInst("ShopDataManager"):GetPlayerUsingSeatInfo(function(seatInfo)
      updateHead(seatInfo)
      print("[\232\174\190\231\189\174\229\164\180\229\131\143]SetMiniwMainHead seatInfo.using:", seatInfo and seatInfo.using)
    end)
  end)
end

function HeadCtrl:DefaultHead(icon)
  icon = icon or GetMiniLobbyRoleInfoIconFrame()
  if tolua.type(icon) == "miniui.GLoader" then
    HeadCtrl:DefaultHeadTex(icon)
    return
  end
  local index = GetHeadIconIndex()
  local headPath = "ui/roleicons/" .. index .. ".png"
  icon:SetTexture(headPath, true)
  IconFit(icon)
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]DefaultHead headPath=", headPath, gDebugTraceback())
  HeadCtrl:UseNewHead(1, headPath)
end

function HeadCtrl:DefaultHeadTex(icon)
  icon = icon or GetMiniLobbyRoleInfoIconFrame()
  local index = GetHeadIconIndex()
  local headPath = "ui/roleicons/" .. index .. ".png"
  if tolua.type(icon) == "miniui.GLoader" then
    if tolua.isnull(icon) then
      return
    end
    icon:setIcon(headPath)
  else
    icon:SetTexture(headPath)
  end
end

function HeadCtrl:SetAvatarHead(icon)
  if tolua.type(icon) == "miniui.GLoader" then
    HeadCtrl:SetAvatarHeadTex(icon)
    return
  end
  local isSetIcon = false
  for _, v in pairs(HeadCtrl.headInfo.data) do
    if v.id == HeadCtrl.headInfo.index then
      if v.headTpye == 1 and v.headPath ~= nil and gIsFileExist(v.headPath) then
        isSetIcon = true
        icon:SetTexture(v.headPath, true)
      elseif v.headTpye == 2 and v.skin ~= nil then
        isSetIcon = true
        if HeadCtrl.headInfo.h ~= nil then
          HeadCtrl:SetCurrentHeadIcon(icon)
        else
          HeadCtrl:CheckAvatarFileAndSetHead(icon, v.skin, v.id)
        end
      end
    end
  end
  if isSetIcon == false then
    self:SetMiniwMainHead(icon)
  end
end

function HeadCtrl:SetAvatarHeadTex(icon)
  if not icon then
    return
  end
  local isSetIcon = false
  for _, v in pairs(HeadCtrl.headInfo.data) do
    if v.id == HeadCtrl.headInfo.index then
      if v.headTpye == 1 and v.headPath ~= nil and gIsFileExist(v.headPath) then
        isSetIcon = true
        icon:setIcon(v.headPath)
      elseif v.headTpye == 2 and v.skin ~= nil then
        isSetIcon = true
        HeadCtrl:DefaultHeadTex(icon)
        threadpool:work(function()
          HeadCtrl:CheckAvatarFileAndSetHeadTex(icon, v.skin, v.id)
        end)
      end
    end
  end
  if isSetIcon == false then
    self:SetMiniwMainHead(icon)
  end
end

function HeadCtrl:DeleteHaedData()
  if HeadCtrl.headInfo == nil or HeadCtrl.headInfo.data == nil then
    return
  end
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]\230\163\128\230\181\139\230\152\175\229\144\166\229\136\160\233\153\164\229\164\180\229\131\143\230\149\176\230\141\174 num>4?", #HeadCtrl.headInfo.data > 4)
  table.sort(HeadCtrl.headInfo.data, function(a, b)
    return a.id < b.id
  end)
  while #HeadCtrl.headInfo.data > 4 do
    table.remove(HeadCtrl.headInfo.data, 1)
    HeadCtrl.headInfo.data = {}
  end
  SetAvatarHeads(HeadCtrl.headInfo)
end

function HeadCtrl:SetCurrentHeadIcon(icon, info)
  if icon == nil or tolua.isnull(icon) then
    return
  end
  if tolua.type(icon) == "miniui.GLoader" then
    HeadCtrl:SetCurrentHeadIconTex(icon, info)
    return
  end
  info = info or HeadCtrl.headInfo
  local ret = icon:SetTextureHuires(info.h)
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]\228\189\191\231\148\168texture h=", info.h, ",saveId=", info.saveId, ",id=", info.index, ",ret=", ret, gDebugTraceback())
  icon:SetTexUV(info.u, info.v, info.width, info.height)
  icon:SetColor(info.r, info.g, info.b)
end

function HeadCtrl:SetCurrentHeadIconTex(icon, info)
  info = info or HeadCtrl.headInfo
  if info.tex then
    icon:setTexture(tex)
  end
end

function HeadCtrl:GetAvatarSeatInfo()
  if HeadCtrl.headInfo and HeadCtrl.headInfo.avatarSeatInfo then
    return HeadCtrl.headInfo.avatarSeatInfo
  else
    return nil
  end
end

function GetCurrentAvatar()
  local seatInfo = HeadCtrl:GetAvatarSeatInfo()
  if seatInfo then
    SkinDataSort(seatInfo)
    local filterData = {}
    filterData.skin = HeadCtrl:FilterAvtData(seatInfo.skin)
    local avtJson = JSON:encode(filterData)
    if avtJson and type(avtJson) == "string" then
      return avtJson
    end
  end
  return ""
end

function HeadCtrl:FilterAvtData(data)
  if data ~= nil and type(data) == "table" then
    local tempSkin = deep_copy_table(data)
    data = {}
    for k, v in pairs(tempSkin) do
      local contain = false
      local value_table = {}
      if v ~= nil and type(v) == "table" then
        for ke, va in pairs(v) do
          if va ~= nil and type(va) == "table" then
            value_table[ke] = {}
            for key, value in pairs(va) do
              if key == "Part" then
                value_table[ke][key] = value
                if value == 1 or value == 2 or value == 3 then
                  contain = true
                end
              end
              if key == "ShieldID" and (string.find(value, "1") or string.find(value, "2") or string.find(value, "3")) then
                contain = true
              end
              if key == "ModelID" or key == "Data" or key == "DyeInfo" or key == "AstringID" or key == "photo" or key == "Uin" or key == "ShieldID" then
                value_table[ke][key] = value
              end
            end
          end
        end
      end
      if contain then
        data[k] = value_table
      end
    end
    return data
  end
  return nil
end

local timer
local timerTask_M = {}

function HeadCtrl:initAvatarHeadUpdateTimer()
  local iii = Director:getInstance():getMillSecond()
  if timer ~= nil then
    return
  end
  timer = MyTimer:new({
    callbackFunc = function()
      HeadCtrl:runAvatarHeadUpdateTimer()
    end
  })
  timer:change({
    dueType = "millSecond",
    dueTime = 50,
    perType = "millSecond",
    period = 200
  })
end

function HeadCtrl:removeAvatarHeadUpdateTimer()
  if timer then
    timer:change()
  end
  timer = nil
end

function HeadCtrl:runAvatarHeadUpdateTimer()
  if #timerTask_M < 1 then
    return
  end
  local data = timerTask_M[1]
  print("\229\164\180\229\131\143\232\174\190\231\189\1741111 runAvatarHeadUpdateTimer data.cid=", data.cid)
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(data.cplugin)
  if 0 < skin_id then
    local skinDef = RoleSkinCsv:get(skin_id)
    if skinDef ~= nil then
      if tolua.type(data.cicon) == "miniui.GLoader" then
        HeadCtrl:SetPlayerHead(data.cicon, 2, skinDef.Head)
      else
        HeadCtrl:SetPlayerHead(data.cicon:GetName(), 2, skinDef.Head)
      end
    else
      HeadCtrl:DefaultHead(data.cicon)
    end
  else
    HeadCtrl:SetAvatarHeadIconTexCallBack(data.cicon, data.cplugin, data.cid, data.cNotSave)
  end
  if tolua.type(data.cicon) == "miniui.GLoader" then
    data.cicon:release()
  end
  table.remove(timerTask_M, 1)
end

function HeadCtrl:removeAvatarHeadUpdateTimer()
  if timer then
    timer:change()
  end
  timer = nil
end

function HeadCtrl:SetAvatarHeadIconTexCallBack(icon, plugin, id)
  if not tolua.cast(icon, "miniui.GObject") then
    return
  end
  if plugin then
    local plugin = deep_copy_table(plugin)
    local tempSkin = deep_copy_table(plugin.skin)
    plugin.skin = {}
    if tempSkin then
      for k, v in pairs(tempSkin) do
        if next(v) ~= nil then
          table.insert(plugin.skin, v)
        end
      end
    end
    if #plugin.skin == 0 then
      print("SetAvatarHeadIconTexCallBack ", "\229\189\147\229\137\141\232\163\133\230\137\174\228\191\161\230\129\175\230\152\175\231\169\186\231\154\132\239\188\140\230\173\164\230\172\161\228\184\141\231\148\159\230\136\144\229\164\180\229\131\143")
      return
    end
    local model = UIActorBodyManager:getAvatarHeadBody()
    for i = 1, 10 do
      if i == 2 then
        model:exchangePartFace(0, i, false)
      elseif i == 9 then
      else
        model:hideAvatarPartModel(i)
      end
    end
    model:addAvatarPartModel(2, 1)
    model:addAvatarPartModel(3, 4)
    model:addAvatarPartModel(4, 6)
    local scaleRatio = self:CheckSkinPartScale(plugin)
    if plugin.scale then
      plugin.scale = plugin.scale * scaleRatio
    else
      plugin.scale = 1
    end
    local h = 0
    local u = 0
    local v = 0
    local width = 0
    local height = 0
    local r = 255
    local g = 255
    local b = 255
    local avatarJson = JSON:encode(plugin)
    local saveId = "a" .. 30000 + id
    h, u, v, width, height, r, g, b = UIActorBodyManager:GetAvatarHeadInfo(u, v, width, height, r, g, b, avatarJson, saveId)
    if width == 0 then
      return
    end
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]\231\148\159\230\136\144texture h=", h, ",saveId=", saveId, ",headInfoResetFlag=", HeadCtrl.headInfoResetFlag, ",id=", id)
    if HeadCtrl.headInfo and HeadCtrl.headInfo.index == id and id < otherHeadSaveId then
      HeadCtrl.headInfo.h = h
      HeadCtrl.headInfo.u = u
      HeadCtrl.headInfo.v = v
      HeadCtrl.headInfo.width = width
      HeadCtrl.headInfo.height = height
      HeadCtrl.headInfo.r = r
      HeadCtrl.headInfo.g = g
      HeadCtrl.headInfo.b = b
      HeadCtrl.headInfo.saveId = saveId
      if HeadCtrl.headInfoResetFlag then
        HeadCtrl.headInfoResetFlag = nil
        resetAllHead()
      end
    elseif 21000 < id then
      HeadCtrl.otherHeadInfo.h = h
      HeadCtrl.otherHeadInfo.u = u
      HeadCtrl.otherHeadInfo.v = v
      HeadCtrl.otherHeadInfo.width = width
      HeadCtrl.otherHeadInfo.height = height
      HeadCtrl.otherHeadInfo.r = r
      HeadCtrl.otherHeadInfo.g = g
      HeadCtrl.otherHeadInfo.b = b
      HeadCtrl.otherHeadInfo.saveId = saveId
    end
    HeadCtrl.otherHeadInfo.h = nil
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]\233\135\138\230\148\190texture h=", h, ",saveId=", saveId)
    UIActorBodyManager:releaseAvatarHeadBySaveId(saveId)
    if not icon or tolua.isnull(icon) then
      return
    end
    if tolua.type(icon) == "miniui.GLoader" then
      local tex = MiniuiGetAvatarIconTexture(avatarJson, saveId)
      icon:setTexture(tex)
      icon:setAlign(1)
      icon:setFill(4)
      icon:setColor({
        r = r,
        g = g,
        b = b
      })
    else
      icon:SetTextureHuires(h)
      icon:SetTexUV(u, v, width, height)
      icon:SetColor(r, g, b)
    end
  elseif tolua.type(icon) == "miniui.GLoader" then
    local headPath = GetHeadIconPath()
    icon:setIcon(headPath)
  else
    HeadCtrl:defaultHead(icon)
  end
end

function HeadCtrl:SetAvatarHeadIcon(icon, plugin, id)
  if not tolua.cast(icon, "miniui.GObject") then
    return
  end
  if tolua.type(icon) == "miniui.GLoader" then
    HeadCtrl:SetAvatarHeadIconTex(icon, plugin, id)
    return
  end
  table.insert(timerTask_M, {
    cicon = icon,
    cplugin = plugin,
    cid = id
  })
end

function HeadCtrl:SetAvatarHeadIconTex(icon, plugin, id)
  if not tolua.cast(icon, "miniui.GObject") then
    return
  else
    icon:retain()
  end
  table.insert(timerTask_M, {
    cicon = icon,
    cplugin = plugin,
    cid = id
  })
end

function HeadCtrl:CheckSkinPartScale(plugin)
  local tryOnSkinParts = plugin.skin
  local scaleRatio = 1
  for k, v in pairs(tryOnSkinParts) do
    if v.cfg and v.cfg.ModelID then
      local def = GetInst("ShopDataManager"):GetSkinPartDefById(v.cfg.ModelID)
      if def and def.Resize and tonumber(def.Resize) > 0 and scaleRatio > tonumber(def.Resize) then
        scaleRatio = def.Resize
      end
    end
  end
  return scaleRatio
end

function HeadCtrl:CheckHeadSame(headTpye, data)
  local isSame = false
  for _, v in pairs(HeadCtrl.headInfo.data) do
    if v.id == HeadCtrl.headInfo.index then
      if v.headTpye == 1 and v.headPath ~= nil and v.headTpye == headTpye then
        if data == v.headPath then
          isSame = true
        end
      elseif v.headTpye == 2 and v.skin ~= nil and v.headTpye == headTpye then
        local data1 = deep_copy_table(data)
        local data2 = deep_copy_table(v.skin)
        SkinDataSort(data1)
        SkinDataSort(data2)
        if JSON:encode(data1) == JSON:encode(data2) then
          isSame = true
        end
      end
    end
  end
  return isSame
end

function HeadCtrl:ChangeHeadReport()
  if isSwitchHead == false then
    isSwitchHead = true
  end
end

function HeadCtrl:SetPlayerHeadByData(headicon, data)
  print("HeadCtrl:SetPlayerHeadByData(): data = " + data)
  if data == nil or type(data) ~= "table" then
    return
  end
  local selectData
  local selectType = 0
  for _, v in pairs(data) do
    if v.type == 1 then
      if v.url ~= nil and type(v.url) == "string" then
        selectType = 1
        selectData = v.url
      end
    elseif v.type == 2 then
      if selectType ~= 1 and type(v.skinId) == "number" and v.skinId > 10 then
        selectType = 2
        selectData = v.skinId
      elseif selectType == 0 and type(v.roleId) == "number" then
        selectType = 4
        selectData = v.roleId
      end
    elseif v.type == 3 and (selectType == 0 or selectType == 4) then
      selectType = 3
      selectData = v.skin
    end
  end
  if selectType == 4 or selectType == 2 then
    selectType = 2
    local skinDef = RoleSkinCsv:get(skinId)
    if skinDef ~= nil then
      selectData = skinDef.Head
    else
      selectData = 1
    end
  end
  HeadCtrl:SetPlayerHead(headicon:GetName(), selectType, selectData)
end

function HeadCtrl:SetPlayerHead(iconName, type_, data)
  local headicon
  if tolua.type(iconName) == "miniui.GLoader" then
    headicon = iconName
    if not tolua.cast(headicon, "miniui.GObject") then
      return
    end
  else
    if iconName == nil or #iconName <= 0 then
      return
    end
    headicon = getglobal(iconName)
  end
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]HeadCtrl:SetPlayerHead", headicon, type_, data)
  if data == nil then
    return
  end
  if type_ == 1 and type(data) == "string" then
    HeadCtrl:DownloadHeadOrSetHead(headicon, data)
  elseif type_ == 2 and type(data) == "number" then
    local headPath = "ui/roleicons/" .. data .. ".png"
    if tolua.type(headicon) == "miniui.GLoader" then
      if not tolua.isnull(headicon) then
        headicon:setIcon(headPath)
      end
    elseif not tolua.isnull(headicon) then
      headicon:SetTexture(headPath, true)
    end
  elseif type_ == 3 and type(data) == "table" then
    HeadCtrl.otherHeadInfo.h = nil
    HeadCtrl.otherHeadInfo.data = data.skin
    otherHeadSaveId = otherHeadSaveId + 10
    HeadCtrl:CheckAvatarFileAndSetHead(headicon, data, otherHeadSaveId)
  end
end

function HeadCtrl:SetPlayerHeadTex(icon, type_, data)
  if tolua.isnull(icon) or not tolua.cast(icon, "miniui.GObject") then
    return
  end
  if data == nil then
    return
  end
  if type_ == 1 and type(data) == "string" then
    HeadCtrl:DownloadHeadOrSetHeadTex(icon, data)
  elseif type_ == 2 and type(data) == "number" then
    local headPath = "ui/roleicons/" .. data .. ".png"
    icon:setIcon(headPath)
  elseif type_ == 3 and type(data) == "table" then
    HeadCtrl.otherHeadInfo.h = nil
    HeadCtrl.otherHeadInfo.data = data.skin
    otherHeadSaveId = otherHeadSaveId + 10
    threadpool:work(function()
      HeadCtrl:CheckAvatarFileAndSetHeadTex(icon, data, otherHeadSaveId)
    end)
  end
end

function HeadCtrl:SearchAvatarInfo(uin)
  local seatInfo = avatarContentCacheByUin(uin, 1)
  if seatInfo ~= nil then
    SkinDataSort(seatInfo)
    local filterData = {}
    filterData.skin = HeadCtrl:FilterAvtData(seatInfo.skin)
    return JSON:encode(filterData)
  else
    return ""
  end
end

function HeadCtrl:SetPlayerHeadByUin(iconName, uin, model, skinId, isHeadAvt)
  threadpool:work(function()
    local icon
    if tolua.type(iconName) == "miniui.GLoader" then
      icon = iconName
    else
      if iconName == nil or #iconName <= 0 then
        return
      end
      icon = getglobal(iconName)
      if uin == AccountManager:getUin() then
        HeadCtrl:CurrentHeadIcon(iconName)
        return
      end
    end
    if skinId ~= nil and 0 < skinId then
      local skinDef = RoleSkinCsv:get(skinId)
      if skinDef ~= nil then
        if tolua.type(icon) == "miniui.GLoader" then
          HeadCtrl:SetPlayerHead(icon, 2, skinDef.Head)
        else
          HeadCtrl:SetPlayerHead(icon:GetName(), 2, skinDef.Head)
        end
        return
      elseif model ~= nil and 0 < model then
        if tolua.type(icon) == "miniui.GLoader" then
          HeadCtrl:SetPlayerHead(icon, 2, model)
        else
          HeadCtrl:SetPlayerHead(icon:GetName(), 2, model)
        end
      end
    end
    
    local function getUserInfoCallback()
      local seatInfo = avatarContentCacheByUin(uin, isHeadAvt)
      if seatInfo ~= nil then
        SkinDataSort(seatInfo)
      end
      if seatInfo ~= nil and seatInfo.skin ~= nil then
        if HeadCtrl.otherHeadInfo.data == nil then
          HeadCtrl.otherHeadInfo.data = seatInfo.skin
          HeadCtrl.otherHeadInfo.uin = uin
        elseif JSON:encode(HeadCtrl.otherHeadInfo.data) == JSON:encode(seatInfo.skin) and HeadCtrl.otherHeadInfo.h ~= nil and HeadCtrl.otherHeadInfo.uin == uin then
          HeadCtrl:CheckAvatarFileAndSetHead(icon, seatInfo, otherHeadSaveId)
          return
        else
          HeadCtrl.otherHeadInfo.uin = uin
        end
        if tolua.type(icon) == "miniui.GLoader" then
          HeadCtrl:SetPlayerHead(icon, 3, seatInfo)
        else
          HeadCtrl:SetPlayerHead(icon:GetName(), 3, seatInfo)
        end
      elseif model ~= nil and 0 < model then
        if tolua.type(icon) == "miniui.GLoader" then
          HeadCtrl:SetPlayerHead(icon, 2, model)
        else
          HeadCtrl:SetPlayerHead(icon:GetName(), 2, model)
        end
      elseif tolua.type(icon) == "miniui.GLoader" then
        HeadCtrl:SetPlayerHead(icon, 2, model)
      else
        HeadCtrl:SetPlayerHead(icon:GetName(), 2, 1)
      end
    end
    
    if uin ~= AccountManager:getUin() then
      t_exhibition:GetPlayerProfileByUin(uin, function(ret)
        if ret and ret.profile and ret.profile.header and ret.profile.header.url and #ret.profile.header.url > 3 then
          HeadCtrl:DownloadCustomHeader(ret.profile.header.url, icon)
        else
          getUserInfoCallback()
        end
      end)
    else
      getUserInfoCallback()
    end
  end)
end

function HeadCtrl:SetPlayerHeadIcoByUin(icon, uin, model, skinId, isHeadAvt)
  threadpool:work(function()
    if tolua.isnull(icon) then
      return
    end
    if uin == AccountManager:getUin() then
      HeadCtrl:CurrentIconHead(icon)
      return
    end
    if skinId ~= nil and 0 < skinId then
      local skinDef = RoleSkinCsv:get(skinId)
      if skinDef ~= nil then
        HeadCtrl:SetPlayerHeadTex(icon, 2, skinDef.Head)
        return
      elseif model ~= nil and 0 < model then
        HeadCtrl:SetPlayerHeadTex(icon, 2, model)
      end
    end
    local seatInfo = avatarContentCacheByUin(uin, isHeadAvt)
    if seatInfo ~= nil then
      SkinDataSort(seatInfo)
    end
    if seatInfo ~= nil and seatInfo.skin ~= nil then
      if HeadCtrl.otherHeadInfo.data == nil then
        HeadCtrl.otherHeadInfo.data = seatInfo.skin
        HeadCtrl.otherHeadInfo.uin = uin
      elseif JSON:encode(HeadCtrl.otherHeadInfo.data) == JSON:encode(seatInfo.skin) and HeadCtrl.otherHeadInfo.h ~= nil and HeadCtrl.otherHeadInfo.uin == uin then
        HeadCtrl:CheckAvatarFileAndSetHead(icon, seatInfo, otherHeadSaveId)
        return
      else
        HeadCtrl.otherHeadInfo.uin = uin
      end
      HeadCtrl:SetPlayerHead(icon, 3, seatInfo)
    elseif model ~= nil and 0 < model then
      HeadCtrl:SetPlayerHead(icon, 2, model)
    else
      HeadCtrl:SetPlayerHead(icon, 2, 1)
    end
  end)
end

function HeadCtrl:DownloadHeadOrSetHead(icon, url, saveKey)
  if tolua.type(icon) == "miniui.GLoader" then
    HeadCtrl:DownloadHeadOrSetHeadTex(icon, url, saveKey)
    return
  end
  print("HeadCtrl:DownloadHeadOrSetHead(): url = " + url)
  local existPath = getkv(url)
  if existPath and 0 < #existPath and gIsFileExist(existPath) then
    icon:SetTexture(existPath)
    if saveKey then
      if saveKey == "head_image_cache" then
        HeadCtrl:SaveCustomerHeadPath(existPath)
      else
        setkv(saveKey, existPath)
      end
    end
    IconFit(icon)
  else
    local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
    
    local function downloadFinish()
      if saveKey then
        if saveKey == "head_image_cache" then
          HeadCtrl:SaveCustomerHeadPath(filePath)
          local roleIcon = GetMiniLobbyRoleInfoIconFrame()
          if gIsFileExist(filePath) then
            if tolua.type(roleIcon) == "miniui.GLoader" then
              if tolua.isnull(roleIcon) then
                return
              end
              roleIcon:setIcon(filePath)
            else
              roleIcon:SetTexture(filePath)
            end
          end
        else
          setkv(saveKey, filePath)
        end
      end
      if gIsFileExist(filePath) then
        setkv(url, filePath)
        icon:SetTexture(filePath)
        IconFit(icon)
      end
    end
    
    ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
  end
end

function HeadCtrl:DownloadHeadOrSetHeadTex(icon, url, saveKey)
  if tolua.isnull(icon) then
    return
  end
  print("HeadCtrl:DownloadHeadOrSetHead(): url = " + url)
  local existPath = getkv(url)
  if existPath and 0 < #existPath and gIsFileExist(existPath) then
    icon:setIcon(existPath)
    if saveKey then
      if saveKey == "head_image_cache" then
        HeadCtrl:SaveCustomerHeadPath(existPath)
      else
        setkv(saveKey, existPath)
      end
    end
  else
    local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
    
    local function downloadFinish()
      if tolua.isnull(icon) then
        return
      end
      if saveKey then
        if saveKey == "head_image_cache" then
          HeadCtrl:SaveCustomerHeadPath(filePath)
          local roleIcon = GetMiniLobbyRoleInfoIconFrame()
          if roleIcon and tolua.type(roleIcon) == "miniui.GLoader" then
            if tolua.isnull(roleIcon) then
              return
            end
            roleIcon:setIcon(filePath)
          end
        else
          setkv(saveKey, filePath)
        end
      end
      setkv(url, filePath)
      if tolua.isnull(icon) then
        return
      end
      icon:setIcon(filePath)
    end
    
    ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
  end
end

function HeadCtrl:CheckAvatarFileAndSetHead(icon, data, id)
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]CheckAvatarFileAndSetHead \229\135\134\229\164\135\230\155\180\230\150\176 id=", id)
  threadpool:work(function()
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]CheckAvatarFileAndSetHead \230\163\128\230\159\165\228\184\139\232\189\189\229\185\182\232\174\190\231\189\174 id=", id)
    if tolua.type(icon) == "miniui.GLoader" then
      HeadCtrl:CheckAvatarFileAndSetHeadTex(icon, data, id)
      return
    end
    if data.skin ~= nil and type(data.skin) == "table" then
      local modelIdCount = modelIDsCount(data.skin)
      if 0 < modelIdCount then
        for _, v in pairs(data.skin) do
          if v.skin ~= nil and v.skin.ModelID ~= nil and type(v.skin.ModelID) == "number" then
            if GetInst("ShopService"):CheckSkinPartRes(v.skin.ModelID, nil, nil, true) == 0 then
              modelIdCount = modelIdCount - 1
              if modelIdCount == 0 then
                HeadCtrl:SetAvatarHeadIcon(icon, data, id)
                local path = self:saveUploadAvatarHeadIcon()
                self:CheckUploadNewHead(path)
              end
            else
              local function user_callback()
                print("testAvatarHead CheckSkinPartRes user_callback", v.skin.ModelID)
                
                modelIdCount = modelIdCount - 1
                if id < otherHeadSaveId or modelIdCount == 0 then
                  HeadCtrl:SetAvatarHeadIcon(icon, data, id + modelIdCount)
                  local path = self:saveUploadAvatarHeadIcon()
                  self:CheckUploadNewHead(path)
                end
              end
              
              local code = GetInst("ShopService"):CheckSkinPartRes(v.skin.ModelID, nil, icon, nil, user_callback)
              if code == 0 then
                user_callback()
              elseif 0 < GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(data) then
                HeadCtrl:SetAvatarHeadIcon(icon, data, id + modelIdCount)
              end
            end
          end
        end
      else
        HeadCtrl:SetAvatarHeadIcon(icon, data, id)
      end
    end
  end)
end

function HeadCtrl:CheckAvatarFileAndSetHeadTex(icon, data, id)
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]CheckAvatarFileAndSetHead fgui\230\142\167\228\187\182 \230\163\128\230\159\165\228\184\139\232\189\189\229\185\182\232\174\190\231\189\174 id=", id)
  if data.skin ~= nil and type(data.skin) == "table" then
    local modelIdCount = modelIDsCount(data.skin)
    if 0 < modelIdCount then
      for _, v in pairs(data.skin) do
        if v.skin ~= nil and v.skin.ModelID ~= nil and type(v.skin.ModelID) == "number" then
          if GetInst("ShopService"):CheckSkinPartRes(v.skin.ModelID, nil, nil, true) == 0 then
            modelIdCount = modelIdCount - 1
            print("[\232\174\190\231\189\174\229\164\180\229\131\143]CheckAvatarFileAndSetHeadTex partId=", v.skin.Part, ",modelId=", v.skin.Part, ",modelIdCount=", modelIdCount)
            if modelIdCount == 0 then
              HeadCtrl:SetAvatarHeadIconTex(icon, data, id)
              local path = self:saveUploadAvatarHeadIcon()
              print("[\232\174\190\231\189\174\229\164\180\229\131\143]CheckAvatarFileAndSetHeadTex \232\191\148\229\155\158avatar\229\164\180\229\131\143\232\183\175\229\190\1321 url=", path)
              self:CheckUploadNewHead(path)
            end
          else
            local function callback()
              modelIdCount = modelIdCount - 1
              
              if id < otherHeadSaveId or modelIdCount == 0 then
                HeadCtrl:SetAvatarHeadIconTex(icon, data, id + modelIdCount)
                local path = self:saveUploadAvatarHeadIcon()
                self:CheckUploadNewHead(path)
                print("[\232\174\190\231\189\174\229\164\180\229\131\143]CheckAvatarFileAndSetHeadTex \232\191\148\229\155\158avatar\229\164\180\229\131\143\232\183\175\229\190\1322 url=", path)
              end
            end
            
            local code = GetInst("ShopService"):CheckSkinPartRes(v.skin.ModelID, nil, nil, nil, callback)
            if code == 0 then
            elseif 0 < GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(data) then
              HeadCtrl:SetAvatarHeadIcon(icon, data, id + modelIdCount)
            end
          end
        end
      end
    else
      HeadCtrl:SetAvatarHeadIconTex(icon, data, id)
    end
  end
end

function modelIDsCount(tableSkin)
  local modelIdCount = 0
  for _, v in pairs(tableSkin) do
    if v.skin ~= nil and v.skin.ModelID ~= nil and type(v.skin.ModelID) == "number" then
      modelIdCount = modelIdCount + 1
    end
  end
  return modelIdCount
end

function IconFit(obj_)
  local w1_, h1_ = obj_:getRelWidth(), obj_:getRelHeight()
  local w2_, h2_ = obj_:GetWidth(), obj_:GetHeight()
  if 0 < w1_ and 0 < w2_ and 0 < h1_ and 0 < h2_ then
    local r1 = w1_ / h1_
    local r2 = w2_ / h2_
    local u_, v_ = w1_, h1_
    if r1 > r2 then
      u_ = h1_ * (w2_ / h2_)
      local u_begin = (w1_ - u_) * 0.5
      obj_:SetTexUV(u_begin, 0, u_, v_)
    else
      v_ = w1_ * (h2_ / w2_)
      local v_begin = (h1_ - v_) * 0.5
      obj_:SetTexUV(0, v_begin, u_, v_)
    end
  end
end

function avatarContentCacheByUin(uin, isHeadAvt)
  if isHeadAvt ~= nil and isHeadAvt < 1 then
    return nil
  end
  local fileName = "data/http/haedAvatar/u" .. uin .. ".avt"
  local jsonstr = gFunc_readTxtFile(fileName)
  local createfiletime = os.time()
  if jsonstr and jsonstr ~= "" then
    local headinfo = JSON:decode(jsonstr)
    if headinfo.createfiletime and createfiletime - headinfo.createfiletime > 600 then
      gFunc_deleteStdioFile(fileName)
      jsonstr = ""
    end
  end
  if jsonstr == "" or jsonstr == nil then
    if not gFunc_isStdioDirExist("data/http/haedAvatar/") then
      gFunc_makeStdioDir("data/http/haedAvatar/")
    end
    local code, seatInfo = AccountManager:avatar_other_seat_info(uin, 0)
    print("Harkey avatar_other_seat_info: ", code, seatInfo)
    if code == 0 and seatInfo ~= nil then
      seatInfo.createfiletime = createfiletime
      gFunc_writeTxtFile(fileName, JSON:encode(seatInfo))
      manageFileList(uin)
      return seatInfo
    else
      seatInfo = {}
      seatInfo.createfiletime = createfiletime
      gFunc_writeTxtFile(fileName, JSON:encode(seatInfo))
      manageFileList(uin)
      return nil
    end
  end
  local info = JSON:decode(jsonstr)
  if info.skin == nil then
    return UpdateAvatarFile(uin)
  end
  return info
end

function UpdateAvatarFile(uin)
  local fileName = "data/http/haedAvatar/u" .. uin .. ".avt"
  gFunc_deleteStdioFile(fileName)
  if not gFunc_isStdioDirExist("data/http/haedAvatar/") then
    gFunc_makeStdioDir("data/http/haedAvatar/")
  end
  local code, seatInfo = AccountManager:avatar_other_seat_info(uin, 0)
  if code == 0 and seatInfo ~= nil then
    seatInfo.createfiletime = createfiletime
    gFunc_writeTxtFile(fileName, JSON:encode(seatInfo))
    manageFileList(uin)
    return seatInfo
  else
    seatInfo = {}
    seatInfo.createfiletime = createfiletime
    gFunc_writeTxtFile(fileName, JSON:encode(seatInfo))
    manageFileList(uin)
    return nil
  end
end

function manageFileList(uin)
  local latest = getkv("latest", "haed_avatar_list") or 0
  local earliest = getkv("earliest", "haed_avatar_list") or 0
  if earliest == 0 then
    setkv("earliest", 1, "haed_avatar_list")
  end
  if latest == 0 then
    setkv("latest", 1, "haed_avatar_list")
    setkv(1, uin, "haed_avatar_list")
  else
    latest = latest + 1
    setkv("latest", latest, "haed_avatar_list")
    setkv(latest, uin, "haed_avatar_list")
  end
  if 500 < latest - earliest then
    local num = getkv("earliest", "haed_avatar_list")
    local fileUin = getkv(num, "haed_avatar_list")
    if fileUin then
      local deletefile = "data/http/haedAvatar/u" .. fileUin .. ".avt"
      if gIsFileExist(deletefile) then
        gFunc_deleteStdioFile(deletefile)
      end
    end
    setkv(num, nil, "haed_avatar_list")
    setkv("earliest", num + 1, "haed_avatar_list")
  end
end

function HeadCtrl:CheckHadAvatarByCustomJson(customJson)
  local isHadAvt = 0
  if customJson ~= nil and 0 < #customJson then
    isHadAvt = tonumber(customJson)
  end
  if customJson == gb_currentWearSeatId then
    isHadAvt = 1
  end
  return isHadAvt
end

function HeadCtrl:DownloadCustomHeader(url, icon)
  print("HeadCtrl:DownloadCustomHeader url:", url)
  local existPath = getkv(url)
  if existPath and 0 < #existPath and gIsFileExist(existPath) then
    print("HeadCtrl:DownloadCustomHeader existPath:", existPath)
    if tolua.type(icon) == "miniui.GLoader" then
      icon:setIcon(existPath)
    else
      icon:SetTexture(existPath)
      IconFit(icon)
    end
  else
    local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
    
    local function downloadFinish()
      if gIsFileExist(filePath) then
        if tolua.type(icon) == "miniui.GLoader" then
          if tolua.isnull(icon) then
            return
          end
          icon:setIcon(filePath)
        else
          icon:SetTexture(filePath)
          IconFit(icon)
        end
      end
    end
    
    ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
  end
end

function HeadCtrl:SaveCustomerHeadPath(headPath)
  setkv("head_image_cache", headPath)
end

function HeadCtrl:GetCustomerHeadPath()
  return getkv("head_image_cache", headPath)
end

function HeadCtrl:SetUseHeadIdx(idx)
  HeadCtrl.headInfo.index = idx
end

function HeadCtrl:GetUseHeadIdx()
  return HeadCtrl.headInfo.index
end

function HeadCtrl:AddUseHeadIdx()
  HeadCtrl:SetUseHeadIdx(HeadCtrl:GetUseHeadIdx() + 1)
  print("[\232\174\190\231\189\174\229\164\180\229\131\143]\232\135\170\229\162\158\229\189\147\229\137\141\228\189\191\231\148\168headIdx=", HeadCtrl.headInfo.index, gDebugTraceback())
end

function HeadCtrl:RunInThread(func)
  if threadpool.running then
    func()
  else
    threadpool:work(function()
      func()
    end)
  end
end

function gIsFileExist(path)
  return gFunc_isFileExist(path) or gFunc_isStdioFileExist(path)
end
