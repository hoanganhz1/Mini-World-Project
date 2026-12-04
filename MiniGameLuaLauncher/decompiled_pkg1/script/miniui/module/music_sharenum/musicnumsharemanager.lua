local MusicNumShareManager = Class("MusicNumShareManager")
local instance

function MusicNumShareManager:GetInst()
  if instance == nil then
    instance = ClassList.MusicNumShareManager.instance()
  end
  return instance
end

function MusicNumShareManager:Init()
  self.concertCode = nil
end

function MusicNumShareManager:getConcertCode(code)
  return self.concertCode
end

function MusicNumShareManager:InitUI()
end

function MusicNumShareManager:requestConcertCodeStatus(call_back)
  local s1 = http_getS1()
  local gid = gen_gid()
  local timeout = timeout or 3
  local bNeedWaiting = true
  local code = 0
  
  local function _callback(_ret)
    bNeedWaiting = false
    threadpool:notify(gid, ErrorCode.OK, _ret)
    if call_back then
      call_back(_ret)
    end
    if _ret and _ret.ret and _ret.ret == 0 and _ret.msg then
      self.concertCode = _ret.msg.code
    end
  end
  
  local url = string.format("%sminiw/mission?act=concert_request_code&%s", g_http_root, s1)
  ns_http.func.rpc(url, _callback, nil, nil, true)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
end

function MusicNumShareManager:onConcertCodeCallBack(rec)
  if rec and rec.ret and rec.ret == 0 and rec.msg then
    self.concertCode = rec.msg.code
  end
end

function MusicNumShareManager:OnPause()
end

function MusicNumShareManager:OnResume()
  if ClientCurGame and ClientCurGame:isInGame() then
    return
  end
  if not GetInst("MiNiMusicFestivalDataMgr") then
    return
  end
  if not GetInst("MiNiMusicFestivalDataMgr"):GetTabShowTime(0) then
    return
  end
  local clipInfo = GetClientInfo():getClipBoard()
  local share_str = GetInst("MiNiMusicFestivalDataMgr"):GetYingyueJiaNianHuaMissionText()
  if share_str and clipInfo and clipInfo ~= "" then
    local s, q = string.find(clipInfo, share_str)
    if s and q then
      local clipInfos = string.split(clipInfo, share_str)
      if clipInfos[2] and 0 < string.len(clipInfos[2]) then
        if GetInst("MiniUIManager"):GetUI("MiNiMusicFestivalAutoGen") then
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/c_music_popup"
          })
          GetInst("MiniUIManager"):OpenUI("music_sharenum", "miniui/miniworld/music_popup", "music_sharenumAutoGen", {
            c_index = 2,
            code = clipInfos[2]
          })
          GetInst("MiniUIManager"):PopupUI("music_sharenumAutoGen")
        else
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/c_music_popup"
          })
          GetInst("MiniUIManager"):OpenUI("music_sharenum", "miniui/miniworld/music_popup", "music_sharenumAutoGen", {
            c_index = 0,
            code = clipInfos[2]
          })
          GetInst("MiniUIManager"):PopupUI("music_sharenumAutoGen")
        end
        GetClientInfo():clickCopy("")
      end
      standReportEvent("9902", "MINI_CONCERTCODE", "", "check_concertcode")
    end
  end
end
