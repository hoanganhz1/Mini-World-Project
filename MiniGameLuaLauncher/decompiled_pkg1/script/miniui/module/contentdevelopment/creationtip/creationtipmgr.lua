local CreationTipMgr = Class("CreationTipMgr")
local instance

function CreationTipMgr:GetInst()
  if instance == nil then
    instance = ClassList.CreationTipMgr.instance()
    instance:AfterInit()
  end
  return instance
end

function CreationTipMgr:Init()
end

function CreationTipMgr:AfterInit()
end

function CreationTipMgr:GetLocalCfg()
  local uin = AccountManager:getUin()
  if not self.localCfg or self.localCfg.uin ~= uin then
    self.localCfg = {}
    self.localCfg.uin = uin
    self.localCfg.data = {}
    local cacheStr = getkv("CreationTipMgr", "GMPT_CTM") or ""
    self.localCfg.data = safe_string2table(cacheStr) or {}
  end
  local nowzero = GetInst("MapPlayTimeMgr"):GetDayZero()
  local lastT = os.date("*t", nowzero)
  local weekzero = nowzero - (lastT.wday + 7 - 2) % 7 * 86400
  local data = self.localCfg.data
  if data.weekzero ~= weekzero then
    data.weekzero = weekzero
    data.weekcnt = 0
    data.prezero = 0
  end
  if "number" ~= type(data.weekcnt) then
    data.weekcnt = 0
  end
  if data.prezero ~= nowzero then
    data.prezero = 0
  end
  if "number" ~= type(data.precloseid) then
    data.precloseid = 0
  end
  if "table" ~= type(data.fobids) then
    data.fobids = {}
  end
  return data
end

function CreationTipMgr:SaveLocalCfg()
  if self.localCfg and self.localCfg.uin then
    local str = table_tostring(self.localCfg.data or {})
    setkv("CreationTipMgr", str, "GMPT_CTM", self.localCfg.uin)
  end
end

function CreationTipMgr:CheckVisualCfg(fromPage, owids)
  local ComPolicyTestABkeys = GetInst("VisualCfgMgr"):GetCfg("ComPolicyTestABkeys")
  if "table" == type(ComPolicyTestABkeys) and "table" == type(ComPolicyTestABkeys.ComPolicyTestABkeys) then
    ComPolicyTestABkeys = ComPolicyTestABkeys.ComPolicyTestABkeys
    local CreationTipCfg = ComPolicyTestABkeys.CreationTip
    if "table" ~= type(CreationTipCfg) then
      return
    end
    local enable = false
    if fromPage == "CreationCenter" and CreationTipCfg.CreationEnable then
      enable = true
    elseif fromPage == "LobbyArchive" and CreationTipCfg.ArchiveEnable then
      enable = true
    end
    if not enable then
      return
    end
    local periodCnt = tonumber(CreationTipCfg.periodCnt) or 0
    local localCfg = self:GetLocalCfg()
    if periodCnt <= localCfg.weekcnt or localCfg.prezero ~= 0 then
      return
    end
    if enable and "table" == type(CreationTipCfg.lastEdit) then
      local preMinDay = CreationTipCfg.lastEdit.minDay
      local preMaxDay = CreationTipCfg.lastEdit.maxDay
      local onceTime = tonumber(CreationTipCfg.lastEdit.onceTime)
      if onceTime then
        local temp = owids
        owids = {}
        for index, value in ipairs(temp) do
          if not localCfg.fobids[value] then
            table.insert(owids, value)
          end
        end
        local data = GetInst("MapPlayTimeMgr"):GetLastPlayMap(owids, preMinDay, preMaxDay, {"single", "host"}, onceTime)
        if data then
          return data.owid
        end
      end
    end
  end
  return
end

function CreationTipMgr:GetNeedShowWid(fromPage)
  local neverShow = self:GetNerverShow()
  if neverShow then
    return nil
  end
  local mapArchiveListData = GetInst("lobbyDataManager"):GetArchiveListData()
  local owids = {}
  local matchWdType = {
    [1] = true,
    [3] = true,
    [4] = true,
    [5] = true
  }
  if mapArchiveListData and next(mapArchiveListData) then
    local archiveMapListNum = #mapArchiveListData
    local r_index = 1
    for i = 1, archiveMapListNum do
      local worldInfo = AccountManager:findWorldDesc(mapArchiveListData[i].worldid)
      if worldInfo and worldInfo.fromHttp == 0 and worldInfo.shareVersion == 0 and matchWdType[worldInfo.worldtype] then
        table.insert(owids, mapArchiveListData[i].worldid)
      end
    end
  end
  if 0 < #owids then
    return self:CheckVisualCfg(fromPage, owids)
  end
  return nil
end

function CreationTipMgr:SetNerverShow(value)
  value = value and true or false
  setkv("CreationTip_NerverShow", value, "GMPT_CTM")
end

function CreationTipMgr:GetNerverShow()
  return getkv("CreationTip_NerverShow", "GMPT_CTM")
end

function CreationTipMgr:TipViewClosed(neverShow, wid, isContinue)
  local localCfg = self:GetLocalCfg()
  if isContinue then
    localCfg.precloseid = 0
  else
    self:SetNerverShow(neverShow)
    if wid and localCfg.precloseid == wid then
      localCfg.fobids[wid] = 1
    end
    localCfg.precloseid = wid
  end
  self:SaveLocalCfg()
end

function CreationTipMgr:TipViewOpend(wid)
  local localCfg = self:GetLocalCfg()
  localCfg.prezero = GetInst("MapPlayTimeMgr"):GetDayZero()
  localCfg.weekcnt = localCfg.weekcnt + 1
  self:SaveLocalCfg()
end

function CreationTipMgr:TryOpenTipView(fromPage)
  local wid = self:GetNeedShowWid(fromPage)
  if wid then
    local worldInfo = AccountManager:findWorldDesc(wid)
    if worldInfo and worldInfo.openpushtype < 3 and worldInfo.owneruin == worldInfo.realowneruin and worldInfo.realowneruin == AccountManager:getUin() then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_hpm_common",
        "miniui/miniworld/common",
        "miniui/miniworld/CreationTip"
      })
      GetInst("MiniUIManager"):OpenUI("CreationTip", "miniui/miniworld/CreationTip", "CreationTipAutoGen", {
        wid = wid,
        closecb = function(neverShow, wid, isContinue)
          GetInst("CreationTipMgr"):TipViewClosed(neverShow, wid, isContinue)
        end
      })
      self:TipViewOpend(wid)
    end
  end
end

function CreationTipMgr:TryOpenTipViewFromArchive()
  self:TryOpenTipView("LobbyArchive")
end

function CreationTipMgr:TryOpenTipViewFromCreationCenter()
  self:TryOpenTipView("CreationCenter")
end

function CreationTipMgr:TestFunc()
  if get_game_env() == 1 then
    GetInst("MessageBoxInterface"):dualBtnBox("\229\136\155\228\189\156\230\143\144\231\164\186\229\177\149\231\164\186 \230\181\139\232\175\149\232\190\133\229\138\169\229\138\159\232\131\189\n\230\156\172\231\149\140\233\157\162\229\143\170\229\134\133\231\189\145\231\137\185\229\174\154\232\180\166\229\143\183\229\143\175\232\167\129\n\231\188\147\229\173\152\228\191\174\230\148\185\229\143\170\233\146\136\229\175\185\229\136\155\228\189\156\230\143\144\231\164\186\229\138\159\232\131\189", "\229\136\155\228\189\156\230\143\144\231\164\186\231\188\147\229\173\152", "\229\156\176\229\155\190\230\151\182\233\151\180\231\188\147\229\173\152", function(userData, btnType)
      if btnType == 0 then
        GetInst("MessageBoxInterface"):dualBtnBox("\229\136\155\228\189\156\230\143\144\231\164\186\231\188\147\229\173\152 \230\181\139\232\175\149\232\190\133\229\138\169\229\138\159\232\131\189\n\230\156\172\231\149\140\233\157\162\229\143\170\229\134\133\231\189\145\231\137\185\229\174\154\232\180\166\229\143\183\229\143\175\232\167\129\n\231\188\147\229\173\152\228\191\174\230\148\185\229\143\170\233\146\136\229\175\185\229\136\155\228\189\156\230\143\144\231\164\186\229\138\159\232\131\189", "\233\135\141\230\150\176\232\175\187\229\143\150\231\188\147\229\173\152", "\230\184\133\231\169\186\230\143\144\231\164\186\231\188\147\229\173\152", function(userData, btnType)
          if btnType == 1 then
            GetInst("CreationTipMgr").localCfg = {
              uin = AccountManager:getUin()
            }
            GetInst("CreationTipMgr"):SaveLocalCfg()
            GetInst("CreationTipMgr").localCfg = nil
            GetInst("CreationTipMgr"):SetNerverShow(false)
            ShowGameTipsWithoutFilter("" .. AccountManager:getUin() .. "\229\136\155\228\189\156\228\184\173\229\191\131\230\143\144\231\164\186\229\177\149\231\164\186\231\188\147\229\173\152\230\184\133\231\144\134\230\136\144\229\138\159")
          else
            global_kv_cache.GMPT_CTM = nil
            GetInst("CreationTipMgr").localCfg = nil
            GetInst("CreationTipMgr"):GetLocalCfg()
            ShowGameTipsWithoutFilter("\229\183\178\228\187\142" .. g_photo_root .. "GMPT_CTM_" .. AccountManager:getUin() .. ".list" .. "\233\135\141\230\150\176\232\175\187\229\143\150\231\188\147\229\173\152")
          end
        end, nil, true, false)
      else
        GetInst("MessageBoxInterface"):dualBtnBox("\229\156\176\229\155\190\230\151\182\233\151\180\231\188\147\229\173\152 \230\181\139\232\175\149\232\190\133\229\138\169\229\138\159\232\131\189\n\230\156\172\231\149\140\233\157\162\229\143\170\229\134\133\231\189\145\231\137\185\229\174\154\232\180\166\229\143\183\229\143\175\232\167\129\n\231\188\147\229\173\152\228\191\174\230\148\185\229\143\170\233\146\136\229\175\185\229\136\155\228\189\156\230\143\144\231\164\186\229\138\159\232\131\189", "\230\151\182\233\151\180\229\137\141\231\167\187\228\184\128\229\164\169", "\230\184\133\231\169\186\230\151\182\233\151\180\231\188\147\229\173\152", function(userData, btnType)
          if btnType == 1 then
            GetInst("MapPlayTimeMgr").cache = {
              uin = AccountManager:getUin()
            }
            GetInst("MapPlayTimeMgr"):_In_SaveCache()
            GetInst("MapPlayTimeMgr").cache = nil
            ShowGameTipsWithoutFilter("" .. AccountManager:getUin() .. "\229\136\155\228\189\156\228\184\173\229\191\131\230\143\144\231\164\186 \229\156\176\229\155\190\231\188\150\232\190\145\230\151\182\233\151\180\231\188\147\229\173\152\230\184\133\231\144\134\230\136\144\229\138\159")
          elseif btnType == 0 then
            GetInst("MapPlayTimeMgr"):TestFunc_ForwardTime(86400)
            ShowGameTipsWithoutFilter("" .. AccountManager:getUin() .. "\229\136\155\228\189\156\228\184\173\229\191\131\230\143\144\231\164\186 \229\156\176\229\155\190\231\188\150\232\190\145\230\151\182\233\151\180\229\183\178\229\190\128\229\137\141\232\191\129\231\167\187\228\184\128\229\164\169")
          end
        end, nil, true, true)
      end
    end, nil, true, false)
  end
end
