-- @desc Vào phòng ngay từ ngoài sảnh theo ID người chơi đang tra (hoặc CONFIG.targetUin)

local CONFIG = {
    targetUin    = 85445090,     -- 0 = tự lấy từ người chơi đang tra trên UI ngoài sảnh; hoặc nhập thẳng UID vào đây
    password     = "",    -- Mật khẩu phòng nếu có (để "" sẽ mở hộp nhập mật khẩu khi cần)
    useClipboard = true,  -- Fallback đọc UID từ clipboard nếu không mở màn hình tra cứu
    timeout      = 10,    -- Thời gian chờ mỗi truy vấn (giây)
}

local TAG = "[JoinByID] "
local MIN_UIN = 1000
local MAX_UIN = 4294967295 -- Giới hạn UID 32-bit, tránh nhầm với Map ID

local function tip(msg)
    local f = ShowGameTipsWithoutFilter or ShowGameTips
    if type(f) == "function" then pcall(f, tostring(msg), 3) end
end

local function fail(msg)
    tip(msg)
    return "[LỖI] " .. TAG .. msg
end

local function toLong(uin)
    if not uin then return nil end
    return (type(getLongUin) == "function" and getLongUin(uin)) or uin
end

local function parseUin(raw)
    if raw == nil then return nil end
    local s = tostring(raw):match("^%s*(%d+)")
    local n = s and tonumber(s) or nil
    if not n or n < MIN_UIN or n > MAX_UIN then return nil end
    return n
end

local function isOtherUin(raw, selfLongUin)
    local n = parseUin(raw)
    if not n then return nil end
    if selfLongUin and selfLongUin > 0 and toLong(n) == selfLongUin then return nil end
    return n
end

local function isWidgetVisible(name)
    if type(IsUIFrameShown) == "function" then
        local ok, shown = pcall(IsUIFrameShown, name)
        if ok and shown then return true end
    end
    if type(getglobal) == "function" then
        local ok, obj = pcall(getglobal, name)
        if ok and obj and obj.IsShown then
            local ok2, shown = pcall(obj.IsShown, obj)
            if ok2 and shown then return true end
        end
    end
    return false
end

local function getWidgetText(name)
    if type(getglobal) ~= "function" then return nil end
    local ok, obj = pcall(getglobal, name)
    if not (ok and obj and obj.GetText) then return nil end
    local okT, txt = pcall(obj.GetText, obj)
    return okT and txt or nil
end

local function getMiniUICtrl(name)
    local mgr = type(GetInst) == "function" and GetInst("MiniUIManager") or nil
    if not (mgr and mgr.IsShown and mgr.GetCtrl) then return nil end
    local okS, shown = pcall(mgr.IsShown, mgr, name)
    if not (okS and shown) then return nil end
    local okC, ctrl = pcall(mgr.GetCtrl, mgr, name)
    return okC and ctrl or nil
end

local function getUIMgrCtrl(name)
    if not isWidgetVisible(name) then return nil end
    local mgr = type(GetInst) == "function" and GetInst("UIManager") or nil
    if not (mgr and mgr.GetCtrl) then return nil end
    local ok, ctrl = pcall(mgr.GetCtrl, mgr, name)
    return ok and ctrl or nil
end

-- Tự lấy UID theo thứ tự: CONFIG -> UI đang mở tra cứu -> tìm kiếm -> global xem gần nhất -> clipboard
local function resolveTargetUin(selfLongUin)
    local manual = parseUin(CONFIG.targetUin)
    if manual then return manual, "CONFIG.targetUin" end

    local candidates = {
        { "PlayerInfoCard", function()
            local c = getMiniUICtrl("PlayerInfoCard")
            return c and c.GetUin and c:GetUin()
        end },
        { "PlayerExhibitionCenter", function()
            return isWidgetVisible("PlayerExhibitionCenter") and t_exhibition and t_exhibition.uin
        end },
        { "PlayerCenterFrame", function()
            return isWidgetVisible("PlayerCenterFrame") and ns_playercenter and ns_playercenter.op_uin
        end },
        { "NSearchPlatform", function()
            local c = getUIMgrCtrl("NSearchPlatform")
            if not c then return nil end
            local k = c.model and c.model.GetCurSearchKey and c.model:GetCurSearchKey()
            return isOtherUin(k, selfLongUin) or (c.view and c.view.GetInputStr and c.view:GetInputStr())
        end },
        { "SearchPlatform", function()
            local c = getMiniUICtrl("SearchPlatform")
            if not c then return nil end
            local k = c.model and c.model.GetCurSearchKey and c.model:GetCurSearchKey()
            local eb = c.view and c.view.widgets and c.view.widgets.editbox
            return isOtherUin(k, selfLongUin) or (eb and eb.getText and eb:getText())
        end },
        { "SearchFriendFrame", function()
            return isWidgetVisible("SearchFriendFrame") and getWidgetText("SearchFriendFrameSearchEdit")
        end },
        { "MiniWorksFrameSearch", function()
            return isWidgetVisible("MiniWorksFrameSearch") and getWidgetText("MiniWorksFrameSearchInputEdit")
        end },
        { "SearchWatchUin", function() return SearchWatchUin end },
        { "t_exhibition", function() return t_exhibition and t_exhibition.uin end },
        { "ns_playercenter", function() return ns_playercenter and ns_playercenter.op_uin end },
        { "Clipboard", function()
            if not CONFIG.useClipboard or type(GetClientInfo) ~= "function" then return nil end
            local ci = GetClientInfo()
            local clip = ci and ci.getClipBoard and ci:getClipBoard()
            if type(clip) == "string" and clip:match("^%s*%d+%s*$") then return clip end
        end },
    }

    for _, item in ipairs(candidates) do
        local ok, raw = pcall(item[2])
        local n = ok and isOtherUin(raw, selfLongUin) or nil
        if n then return n, item[1] end
    end
    return nil, nil
end

local function getInGameExData(longUin)
    if type(GetFriendDataByUin) == "function" then
        local ok, fridData = pcall(GetFriendDataByUin, longUin, true, true)
        if ok and type(fridData) == "table" and fridData.is_online and type(fridData.ingame_exdata) == "table" then
            if fridData.ingame_exdata.roomID then return fridData.ingame_exdata end
        end
    end
    if BuddyManager and BuddyManager.query_friend_info and type(safe_string2table) == "function" then
        local ok, code, info = pcall(BuddyManager.query_friend_info, BuddyManager, longUin, true)
        local okCode = (code == 0) or (ErrorCode and code == ErrorCode.OK)
        if ok and okCode and type(info) == "table" and type(info.statusinfo) == "table" then
            if info.statusinfo[1] == "ingame" then
                local ex = safe_string2table(info.statusinfo[3])
                if type(ex) == "table" and ex.roomID then return ex end
            end
        end
    end
    return nil
end

local function enterFoundRoom(rs, roomDesc, pwd)
    local rt = rs:GetRoomType(roomDesc)
    local rtEnum = AllRoomManager and AllRoomManager.RoomType or {}
    if rt == rtEnum.QuickupCloudServer then
        roomDesc.lcl_outTime = os.time() + 3
        if pwd ~= "" then roomDesc.tryPwd = pwd end
    elseif pwd ~= "" then
        if rt == rtEnum.Normal and rs.LinkNormalRoomByDesc and roomDesc.password and roomDesc.password ~= "" then
            if AllRoomManager and AllRoomManager.filterEnterNormalRoom and not AllRoomManager:filterEnterNormalRoom(roomDesc) then
                return false
            end
            local hook = GetInst("UIEvtHook")
            local genkey = hook and hook:GenKeyWithPrefix(rs.EVT_GEN_PREFIX_JOIN) or nil
            rs:LinkNormalRoomByDesc(pwd, 0, roomDesc, {}, genkey)
            return true
        elseif rt == rtEnum.CloudServer and roomDesc.password == 1 then
            roomDesc.password = pwd
        end
    end
    return rs:EnterRoomByDesc(0, false, roomDesc)
end

local function tryEnterRoom(rs, roomDesc, pwd, label)
    if enterFoundRoom(rs, roomDesc, pwd) == false then
        return false, "Không thể kết nối vào " .. label .. " (kiểm tra phiên bản / trạng thái phòng)."
    end
    return true, label
end

local function findAndJoinRoom(rs, longUin, timeout, pwd)
    local rtEnum = AllRoomManager and AllRoomManager.RoomType or {}

    -- 1) Đường nhanh nhất: ingame_exdata (bạn bè / buddysvr) -> biết chính xác roomID
    local ex = getInGameExData(longUin)
    if ex and ex.roomID then
        if ex.isSocialHallRoom then
            local social = GetInst("SocialHallDataMgr")
            if social then
                social:RecordSocialRoom(ex.roomtype, ex.roomID)
                social:ReqjoinDesSocialScene(ex.roomID, {})
                return true, "Social Hall"
            end
        end
        if type(gFunc_GetHomeGardenWorldIDByUin) == "function" and type(EnterFriendHomeMap) == "function" then
            if gFunc_GetHomeGardenWorldIDByUin(longUin) == ex.roomID then
                EnterFriendHomeMap(longUin)
                return true, "Gia viên"
            end
        end
        local rType = rs:GetRoomTypeByID(ex.roomID)
        if rType == rtEnum.CloudServer and ex.isCloudArchive then
            local ca = GetInst("CloudArchiveService")
            if ca and type(getRoomUinAndRoomID) == "function" then
                local roomUin = getRoomUinAndRoomID(ex.roomID)
                ca:ReqLoadCloudArchiveInfo(roomUin, ex.roomID, function(roomInfo)
                    if roomInfo then
                        ca:EnterCloudArchiveGame(roomInfo)
                    else
                        tip("Không lấy được thông tin phòng Cloud Archive.")
                    end
                end)
                return true, "Cloud Archive"
            end
        elseif rs.SyncQueryRoomDescByRoomID then
            local desc = rs:SyncQueryRoomDescByRoomID(ex.roomID)
            if type(desc) == "table" then
                return tryEnterRoom(rs, desc, pwd, "phòng bạn bè (" .. tostring(ex.roomID) .. ")")
            end
        end
    end

    -- 2) Phòng Cloud mở nhanh (Quickup / All-Cloud, hoạt động cả với người lạ)
    if rs.ReqQuickUpPlayerRoomInfo then
        local csDesc = rs:ReqQuickUpPlayerRoomInfo(longUin, {
            outtime = timeout,
            showLoadLoop = false,
            forceQuickUpCSRoom = true,
        })
        if type(csDesc) == "table" then
            return tryEnterRoom(rs, csDesc, pwd, "Cloud mở nhanh (" .. tostring(csDesc.roomid) .. ")")
        end
    end

    -- 3) Phòng thường thông qua query_friend_room (trả về owner_uin của phòng người đó đang chơi)
    if rs.ReqQueryFriendRoom and rs.ReqRoomListByUinSync then
        local qRet = rs:ReqQueryFriendRoom(longUin, { outtime = timeout, showLoadLoop = false })
        if type(qRet) == "table" and qRet.result == 0 and qRet.owner_uin then
            local ownerUin = tonumber(qRet.owner_uin) or qRet.owner_uin
            local list = rs:ReqRoomListByUinSync(ownerUin, -1, false, { connect_mode = "any", outtime = timeout })
            if type(list) == "table" and list[1] then
                return tryEnterRoom(rs, list[1], pwd, "phòng thường (chủ phòng " .. tostring(ownerUin) .. ")")
            end
        end
    end

    -- 4) Phòng do chính người đó đang làm chủ (Phòng thường hoặc Cloud Server đã bật)
    if rs.ReqRoomListByUinSync then
        local list = rs:ReqRoomListByUinSync(longUin, 0, false, { connect_mode = "any", outtime = timeout })
        if type(list) == "table" then
            local bestRoom, offlineCloud
            for _, r in ipairs(list) do
                if not r.isCloudRoom then
                    bestRoom = r
                    break
                elseif r.stat ~= 0 and not bestRoom then
                    bestRoom = r
                elseif r.stat == 0 and not offlineCloud then
                    offlineCloud = r
                end
            end
            if bestRoom then
                local label = bestRoom.isCloudRoom and ("Cloud Server (" .. tostring(bestRoom._k_) .. ")") or "phòng thường (chủ phòng)"
                return tryEnterRoom(rs, bestRoom, pwd, label)
            elseif offlineCloud then
                return false, "Người chơi sở hữu Cloud Server (" .. tostring(offlineCloud._k_) .. ") nhưng phòng đang tắt."
            end
        end
    end

    return false, "Không tìm thấy phòng đang mở của UID " .. tostring(longUin) .. " (có thể chưa vào phòng hoặc phòng ẩn/không hỗ trợ)."
end

local function main()
    if type(GetInst) ~= "function" then return fail("Không tìm thấy GetInst().") end
    if not (threadpool and type(threadpool.work) == "function") then
        return fail("Không tìm thấy threadpool:work.")
    end
    if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() then
        return fail("Đang ở trong game - hãy thoát về Sảnh chính rồi chạy lại.")
    end

    local rs = GetInst("RoomService")
    if not (rs and rs.EnterRoomByDesc and rs.GetRoomType) then
        return fail("RoomService thiếu hàm EnterRoomByDesc/GetRoomType.")
    end

    local selfUin = AccountManager and AccountManager.getUin and parseUin(AccountManager:getUin()) or nil
    local rawUin, source = resolveTargetUin(toLong(selfUin))
    if not rawUin then
        return fail("Chưa thấy ID người chơi đang tra. Hãy mở trang cá nhân / ô tìm kiếm người chơi, copy UID, hoặc điền CONFIG.targetUin.")
    end

    local longUin = toLong(rawUin)
    local shortUin = (type(getShortUin) == "function" and getShortUin(longUin)) or longUin
    local timeout = tonumber(CONFIG.timeout) or 10
    local pwd = tostring(CONFIG.password or "")

    tip(string.format("Đang tìm phòng của UID %s (nguồn: %s)...", tostring(shortUin), tostring(source)))

    local ok, err = threadpool:work(function()
        local okRun, e = pcall(function()
            local joined, detail = findAndJoinRoom(rs, longUin, timeout, pwd)
            if joined then
                tip("Đang vào " .. tostring(detail) .. " của UID " .. tostring(shortUin) .. "!")
            else
                tip(tostring(detail))
            end
        end)
        if not okRun then
            tip("Lỗi khi dò/vào phòng: " .. tostring(e))
        end
    end)

    if ok == false then
        return fail("Không khởi chạy được threadpool:work: " .. tostring(err))
    end
    return string.format("%s[OK] Đang tìm và vào phòng của UID %s (%s). Xem kết quả thông báo trong game.", TAG, tostring(shortUin), tostring(source))
end

return main()
