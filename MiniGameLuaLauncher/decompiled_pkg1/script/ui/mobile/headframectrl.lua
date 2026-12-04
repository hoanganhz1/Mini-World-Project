local HeadFrameCtrl = {
  DEFAULT_TEX_PATH = "ui/headframes/1.png"
}
_G.HeadFrameCtrl = HeadFrameCtrl

function HeadFrameCtrl:GetFrameId()
  local head_frame_id = getkv("head_frame_id")
  if head_frame_id and 0 < head_frame_id then
    return head_frame_id
  else
    return 1
  end
end

function HeadFrameCtrl:SetHeadFrameId(headFrameId)
  DebugV2LobbyLog("[HeadFrameCtrl:SetHeadFrameId]\232\174\190\231\189\174\229\164\180\229\131\143\230\161\134 headFrameId=", headFrameId)
  setkv("head_frame_id", headFrameId)
  HeadFrameCtrl.head_frame_id = headFrameId
  AccountManager:setHeadFrameId(headFrameId)
  HeadFrameCtrl:MiniwMainHeadFrame()
end

function HeadFrameCtrl:MiniwMainHeadFrame()
  local head_frame_id_ = getkv("head_frame_id")
  if head_frame_id_ and 0 < head_frame_id_ then
    if IsShowFguiMain() then
      local board = GetFguiMainHeadBoard()
      if board then
        board:setIcon(HeadFrameCtrl:getTexPath(head_frame_id_))
      end
    else
      setUIObjectPic(GetMiniLobbyRoleInfoIconNormalFrameName(), head_frame_id_)
      setUIObjectPic(GetMiniLobbyRoleInfoIconPushedBGFrameName(), head_frame_id_)
    end
  end
end

function HeadFrameCtrl:CurrentHeadFrame(name)
  local head_frame_id_ = getkv("head_frame_id")
  if head_frame_id_ and 0 < head_frame_id_ then
    setUIObjectPic(name, head_frame_id_)
  end
end

function HeadFrameCtrl:CurrentHeadFramePic(ico)
  local head_frame_id_ = getkv("head_frame_id")
  if head_frame_id_ and 0 < head_frame_id_ then
    setUIObjectHeadPic(ico, head_frame_id_)
  end
end

function HeadFrameCtrl:SetPlayerheadFrame(name, headFrameId)
  if headFrameId == nil or headFrameId < 1 then
    headFrameId = 1
  end
  setUIObjectPic(name .. "Normal", headFrameId)
  setUIObjectPic(name .. "PushedBG", headFrameId)
end

function HeadFrameCtrl:SetPlayerheadFrameName(name, headFrameId)
  if headFrameId == nil or headFrameId < 1 then
    headFrameId = 1
  end
  setUIObjectPic(name, headFrameId)
end

function HeadFrameCtrl:SetPlayerheadFrame_FGUI(name, headFrameId)
  if headFrameId == nil or headFrameId < 1 then
    headFrameId = 1
  end
  setUIObjectHeadPic(name, headFrameId)
end

function HeadFrameCtrl:SaveFrameIdByUin(uin, headFrameId)
  local miniId = AccountManager:getUin()
  if HeadFrameCtrl.palyerHeadFrameIds == nil then
    HeadFrameCtrl.playerHeadFrameIds = getkv(miniId .. "playerHeadFrameIds")
    if HeadFrameCtrl.palyerHeadFrameIds == nil then
      HeadFrameCtrl.playerHeadFrameIds = {}
    end
  end
  HeadFrameCtrl.playerHeadFrameIds[uin] = headFrameId
  setkv(miniId .. "playerHeadFrameIds", HeadFrameCtrl.playerHeadFrameIds)
end

function HeadFrameCtrl:SetPlayerheadFrameByNin(uin, name)
  if HeadFrameCtrl.palyerHeadFrameIds == nil then
    HeadFrameCtrl.playerHeadFrameIds = getkv(AccountManager:getUin() .. "playerHeadFrameIds")
  end
  if HeadFrameCtrl.palyerHeadFrameIds == nil then
    return
  end
  for k, v in pairs(HeadFrameCtrl.playerHeadFrameIds) do
    if uin == k and v ~= nil and 0 < v then
      setUIObjectPic(name, v)
      return
    end
  end
  setUIObjectPic(name, 1)
end

function setUIObjectPic(name, headFrameId)
  local pic_obj_ = getglobal(name)
  if pic_obj_ then
    pic_obj_:SetTexture(HeadFrameCtrl:getTexPath(headFrameId))
  end
end

function setUIObjectHeadPic(Icon, headFrameId)
  if Icon == nil then
    return
  end
  Icon:setIcon(HeadFrameCtrl:getTexPath(headFrameId))
end

function HeadFrameCtrl:__useGif(headFrameId)
  return g_heads_frame_config_map[headFrameId] and g_heads_frame_config_map[headFrameId].IsActive and g_heads_frame_config_map[headFrameId].IsActive == 1
end

function HeadFrameCtrl:__getPlatformTexPath(headFrameId)
  local szPngPath = "ui/headframes/" .. headFrameId .. ".png"
  if not gFunc_isFileExist then
    return szPngPath
  end
  local suffix
  if GetClientInfo():isAndroid() then
    suffix = ".ktx"
  elseif GetClientInfo():isApple() then
    suffix = ".pvr"
  else
    suffix = ".png"
  end
  local szPlatformTexPath = "ui/headframes/" .. headFrameId .. suffix
  if gFunc_isFileExist(szPlatformTexPath) then
    return szPngPath
  end
  if gFunc_isFileExist(szPngPath) then
    return szPngPath
  end
  return self.DEFAULT_TEX_PATH
end

function HeadFrameCtrl:getTexPath(headFrameId)
  if headFrameId == nil then
    headFrameId = 1
  end
  if not g_heads_frame_config_map then
    g_heads_frame_config_map = loadwwwcache("res.HeadFrameDef")
    g_heads_frame_config_map[1] = {
      FrameID = 1,
      ItemID = 1,
      StringID = 5300,
      Group = 1
    }
  end
  if self:__useGif(headFrameId) then
    if not gFunc_isFileExist then
      local szPngPath = "ui/headframes/" .. headFrameId .. ".png"
      return szPngPath
    end
    local szGifPath = "ui/headframes/" .. headFrameId .. ".gif"
    if gFunc_isFileExist(szGifPath) then
      return szGifPath
    end
    return self:__getPlatformTexPath(headFrameId)
  end
  return self:__getPlatformTexPath(headFrameId)
end
