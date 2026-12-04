local TARGET_ID = 86815260 -- Thay Mini ID / UIN cần tra cứu vào đây

local rawId = tonumber(TARGET_ID)
if not rawId or rawId <= 0 then
    print("[LỖI] ID không hợp lệ:", tostring(TARGET_ID))
    return
end

local longUin  = (type(getLongUin)  == "function" and tonumber(getLongUin(rawId)))  or rawId
local shortUin = (type(getShortUin) == "function" and tonumber(getShortUin(longUin))) or rawId

local function safe1(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a = pcall(fn, ...)
    if ok then return a end
    return nil
end

local function safeN(fn, ...)
    if type(fn) ~= "function" then return false end
    return pcall(fn, ...)
end

local function valStr(v, fallback)
    if v == nil or v == "" then return fallback or "Không có" end
    return tostring(v)
end

local function decodeJsonSafe(raw)
    if type(raw) == "table" then return raw end
    if type(raw) ~= "string" or raw == "" then return nil end
    if JSON and JSON.decode then
        local ok, r = pcall(function() return JSON:decode(raw) end)
        if ok and type(r) == "table" then return r end
    end
    if CJson and CJson.decode then
        local ok, r = pcall(function() return CJson.decode(raw) end)
        if ok and type(r) == "table" then return r end
    end
    if json2table then
        local ok, r = pcall(json2table, raw)
        if ok and type(r) == "table" then return r end
    end
    return nil
end

local function formatGender(g)
    g = tonumber(g)
    if g == 1 then return "Nam"
    elseif g == 2 then return "Nữ"
    elseif g == 0 then return "Bí mật / Chưa đặt"
    end
    return "Không rõ"
end

local function formatTime(ts)
    ts = tonumber(ts) or 0
    if ts <= 0 or ts > 4102444800 then return "Không có dữ liệu" end
    local okFmt, dateStr = pcall(os.date, "%H:%M:%S %d/%m/%Y", ts)
    if not okFmt or not dateStr then return tostring(ts) end
    local nowTs = (AccountManager and safe1(AccountManager.getSvrTime, AccountManager))
               or (type(getServerTime) == "function" and safe1(getServerTime))
               or os.time()
    local diff = math.max(0, math.floor(nowTs - ts))
    local d = math.floor(diff / 86400)
    local h = math.floor((diff % 86400) / 3600)
    local m = math.floor((diff % 3600) / 60)
    return string.format("%s (cách đây %d ngày %d giờ %d phút)", dateStr, d, h, m)
end

local function formatCltVer(ver)
    local num = tonumber(ver)
    if not num or num <= 0 then return valStr(ver) end
    if GetClientInfo then
        local ok, ci = pcall(GetClientInfo)
        if ok and ci and ci.clientVersionToStr then
            local okS, s = pcall(function() return ci:clientVersionToStr(num) end)
            if okS and s and s ~= "" then
                return string.format("%s (mã: %d)", tostring(s), num)
            end
        end
    end
    return tostring(num)
end

local function lookupApiPlatform(apiId)
    local id = tonumber(apiId)
    if not id or id <= 0 then return nil end
    local def = client_M and client_M.account_def and client_M.account_def.ApiDef and client_M.account_def.ApiDef[id]
    if type(def) == "table" then
        local plat = tostring(def.Platform or "?")
        local name = tostring(def.Name or "")
        local pkg  = tostring(def.Package or "")
        return string.format("ApiID %d | Nền tảng: %s | Kênh: %s%s",
            id, plat, (name ~= "" and name or "?"), (pkg ~= "" and (" (" .. pkg .. ")") or ""))
    end
    return "ApiID " .. tostring(id)
end

local function addLine(out, label, value)
    out[#out + 1] = string.format("  %-25s: %s", label, tostring(value))
end

local function buildLocalSections(out)
    -- PHẦN PHÒNG HIỆN TẠI (BriefInfo)
    local brief, roomBrief = nil, nil
    if ClientCurGame then
        local me = safe1(ClientCurGame.getPlayerBriefInfo, ClientCurGame, -1)
        if me and (tonumber(me.uin) == longUin or tonumber(me.uin) == rawId) then
            brief = me
        elseif ClientCurGame.getNumPlayerBriefInfo then
            local total = safe1(ClientCurGame.getNumPlayerBriefInfo, ClientCurGame) or 0
            for i = 0, total - 1 do
                local b = safe1(ClientCurGame.getPlayerBriefInfo, ClientCurGame, i)
                if b and (tonumber(b.uin) == longUin or tonumber(b.uin) == rawId) then
                    brief = b
                    break
                end
            end
        end
    end
    if RoomInteractiveData and type(RoomInteractiveData.m_BriefInfos) == "table" then
        for _, v in pairs(RoomInteractiveData.m_BriefInfos) do
            if v and (tonumber(v.uin) == longUin or tonumber(v.uin) == rawId) then
                roomBrief = v
                break
            end
        end
    end

    out[#out + 1] = "\n[5. TRONG PHÒNG HIỆN TẠI]"
    if brief or roomBrief then
        local b = brief or roomBrief
        local isHost = ClientCurGame and safe1(ClientCurGame.isHost, ClientCurGame, b.uin) or false
        addLine(out, "Tên trong phòng", valStr(b.nickname or b.nickName))
        addLine(out, "Vai trò", isHost and "Chủ phòng" or "Thành viên / Khách")
        addLine(out, "Model / SkinID / Team", string.format("%s / %s / %s",
            valStr(b.model, "?"), valStr(b.skinid or b.accountSkinID, "?"), valStr(b.teamid, "?")))
        if roomBrief then
            addLine(out, "Frame ID", valStr(roomBrief.frameid))
        end
    else
        out[#out + 1] = "  (Người chơi không có mặt trong phòng hiện tại)"
    end

    -- PHẦN THỰC THỂ SỐNG TRONG MAP
    local playerObj = nil
    if WorldMgr and WorldMgr.getPlayerByUin then
        playerObj = safe1(WorldMgr.getPlayerByUin, WorldMgr, longUin)
                 or safe1(WorldMgr.getPlayerByUin, WorldMgr, rawId)
    end
    if not playerObj and CurWorld and CurWorld.getActorMgr then
        local actorMgr = safe1(CurWorld.getActorMgr, CurWorld)
        if actorMgr and actorMgr.findPlayerByUin then
            playerObj = safe1(actorMgr.findPlayerByUin, actorMgr, longUin)
                     or safe1(actorMgr.findPlayerByUin, actorMgr, rawId)
        end
    end

    out[#out + 1] = "\n[6. THÔNG SỐ TRONG MAP (LIVE ENTITY)]"
    if playerObj then
        addLine(out, "Tên nhân vật", valStr(safe1(playerObj.getNickname, playerObj)))
        addLine(out, "Đội / Điểm / Hạng", string.format("%s / %s / %s",
            valStr(safe1(playerObj.getTeam, playerObj), "?"),
            valStr(safe1(playerObj.getGameScore, playerObj), "?"),
            valStr(safe1(playerObj.getGameRanking, playerObj), "?")))
        addLine(out, "Số lần chết / Mạng còn", string.format("%s / %s",
            valStr(safe1(playerObj.getDieTimes, playerObj), "?"),
            valStr(safe1(playerObj.getLeftLifeNum, playerObj), "?")))
        addLine(out, "Item đang cầm / Scale", string.format("%s / %s",
            valStr(safe1(playerObj.getCurToolID, playerObj), "?"),
            valStr(safe1(playerObj.getCustomScale, playerObj), "?")))

        local okPos, px, py, pz = safeN(playerObj.getPosition, playerObj, 0, 0, 0)
        if okPos and px and py and pz then
            addLine(out, "Tọa độ đứng (X, Y, Z)", string.format("%.2f, %.2f, %.2f", px * 0.01, py * 0.01, pz * 0.01))
        end
        local okAim, retAim, ax, ay, az = safeN(playerObj.getAimPos, playerObj, 0, 0, 0)
        if okAim and retAim and ax and ay and az then
            addLine(out, "Tọa độ tâm ngắm", string.format("%.2f, %.2f, %.2f", ax * 0.01, ay * 0.01, az * 0.01))
        end

        local att = safe1(playerObj.getAttrib, playerObj)
        if att then
            addLine(out, "Máu (HP / Tối đa / Hồi)", string.format("%s / %s (+%s/s)",
                valStr(safe1(att.getHP, att), "?"),
                valStr(safe1(att.getBasicMaxHP, att), "?"),
                valStr(safe1(att.getHPRecover, att), "?")))
            if Actor_Walk_Speed and Actor_Run_Speed then
                addLine(out, "Tốc độ (Đi bộ / Chạy)", string.format("%s / %s",
                    valStr(safe1(att.getSpeedAtt, att, Actor_Walk_Speed), "?"),
                    valStr(safe1(att.getSpeedAtt, att, Actor_Run_Speed), "?")))
            end
        end
        local pAtt = safe1(playerObj.getPlayerAttrib, playerObj)
        if pAtt then
            addLine(out, "Cấp / Kinh nghiệm", string.format("Lv.%s (%s EXP)",
                valStr(safe1(pAtt.getCurLevel, pAtt), "?"),
                valStr(safe1(pAtt.getCurLevelExp, pAtt), "?")))
            addLine(out, "Thức ăn / Thể lực", string.format("%s / (%s/%s)",
                valStr(safe1(pAtt.getFoodLevel, pAtt), "?"),
                valStr(safe1(pAtt.getStrength, pAtt), "?"),
                valStr(safe1(pAtt.getBasicMaxStrength, pAtt), "?")))
        end
        local lAtt = safe1(playerObj.getLivingAttrib, playerObj)
        if lAtt then
            addLine(out, "Oxy", valStr(safe1(lAtt.getOxygen, lAtt)))
        end
    else
        out[#out + 1] = "  (Không tìm thấy thực thể đang spawn trong map)"
    end
end

local function buildDeviceAndExtraSection(out, res)
    local p     = res.profile or {}
    local b     = res.buddy or {}
    local rawB  = res.rawBuddy or {}
    local rb    = type(rawB.baseinfo) == "table" and rawB.baseinfo or {}
    local ob    = type(res.otherBase) == "table" and res.otherBase or {}
    local extra = type(ob.extra) == "table" and ob.extra or {}

    local myUin = AccountManager and safe1(AccountManager.getUin, AccountManager)
    local isSelf = (myUin and tonumber(myUin) == longUin)

    out[#out + 1] = "\n[7. THIẾT BỊ, NỀN TẢNG, QUỐC GIA & DỮ LIỆU MỞ RỘNG]"

    -- Quốc gia / Ngôn ngữ (profile / extra)
    local country = p.country or extra.Country
    local lang    = p.lang or extra.CltLang
    if country or lang or p.show_country ~= nil then
        addLine(out, "Quốc gia / Ngôn ngữ", string.format("%s / %s (Hiện cờ: %s)",
            valStr(country, "?"), valStr(lang, "?"), tostring(p.show_country)))
    end

    -- Phiên bản game & Nền tảng (other_baseinfo + buddy)
    local cltVer = ob.cltversion or b.clt_ver or rb.CltVersion
    addLine(out, "Phiên bản Client", formatCltVer(cltVer))

    local apiId = ob.apiid or extra.CltApiID or rb.ApiID
    if apiId then
        addLine(out, "Nền tảng / Kênh (ApiID)", lookupApiPlatform(apiId))
    elseif b.ingame_exdata and b.ingame_exdata.platform then
        addLine(out, "Nền tảng (Room)", tostring(b.ingame_exdata.platform))
    end

    -- Thông tin tài khoản từ other_baseinfo
    if next(ob) then
        if ob.CreateTime and tonumber(ob.CreateTime) and tonumber(ob.CreateTime) > 0 then
            addLine(out, "Ngày tạo tài khoản", formatTime(ob.CreateTime))
        end
        if ob.LastLoginTime and tonumber(ob.LastLoginTime) and tonumber(ob.LastLoginTime) > 0 then
            addLine(out, "ĐN cuối (other_baseinfo)", formatTime(ob.LastLoginTime))
        end
        if ob.level ~= nil then
            addLine(out, "Cấp tài khoản (ChestTree)", tostring(ob.level))
        end
        if ob.isfreeze ~= nil or ob.isdeveloper ~= nil or ob.UinFlag ~= nil then
            addLine(out, "Cờ tài khoản", string.format("Khóa=%s | Dev=%s | UinFlag=%s",
                tostring(ob.isfreeze), tostring(ob.isdeveloper), tostring(ob.UinFlag)))
        end
        if ob.LastLoginIP and ob.LastLoginIP ~= "" then
            addLine(out, "IP đăng nhập cuối", tostring(ob.LastLoginIP))
        end
    else
        addLine(out, "other_baseinfo", "(Server không trả về hoặc chưa tải)")
    end

    -- Thiết bị / Model máy (từ other_baseinfo.extra nếu server trả, hoặc từ máy cục bộ nếu là chính mình)
    local devModelJson = extra.DeviceModel
    local devSystem    = extra.DeviceSystem
    local devVender    = extra.DeviceVender
    local devId        = extra.DeviceID
    local printedDev   = false

    if devModelJson and devModelJson ~= "" then
        local dm = decodeJsonSafe(devModelJson)
        if type(dm) == "table" then
            addLine(out, "Model máy (extra)", string.format("%s | RAM: %s | Bộ nhớ: %s | Màn hình: %sx%s",
                valStr(dm.Model, "?"), valStr(dm.RamTotal, "?"), valStr(dm.SDTotal, "?"),
                valStr(dm.WindowWidth, "?"), valStr(dm.WindowHeigh, "?")))
        else
            addLine(out, "Model máy (extra)", tostring(devModelJson))
        end
        printedDev = true
    end
    if devSystem and devSystem ~= "" then
        addLine(out, "Hệ điều hành (DeviceSys)", tostring(devSystem))
        printedDev = true
    end
    if devVender and devVender ~= "" then
        addLine(out, "Hãng thiết bị (Vender)", tostring(devVender))
        printedDev = true
    end
    if devId and devId ~= "" then
        addLine(out, "Device ID", tostring(devId))
        printedDev = true
    end

    -- Nếu đang tra chính mình -> đọc trực tiếp phần cứng từ máy hiện tại
    if isSelf and GetClientInfo then
        local okCi, ci = pcall(GetClientInfo)
        if okCi and ci then
            local plat = ci.getPlatformStr and safe1(ci.getPlatformStr, ci) or (ci.isPC and safe1(ci.isPC, ci) and "PC" or "Mobile")
            local did  = ci.getDeviceID and safe1(ci.getDeviceID, ci)
            local phoneJson = ci.getMobilePhoneInfo and safe1(ci.getMobilePhoneInfo, ci)
            local ph = decodeJsonSafe(phoneJson)
            addLine(out, "Thiết bị cục bộ (Của bạn)", string.format("Nền tảng: %s | DeviceID: %s", valStr(plat, "?"), valStr(did, "?")))
            if type(ph) == "table" then
                addLine(out, "Chi tiết phần cứng (Bạn)", string.format("Model: %s | OS: %s | RAM: %s | Bộ nhớ: %s | Màn: %sx%s",
                    valStr(ph.Model, "?"), valStr(ph.SystemVersion, "?"), valStr(ph.RamTotal, "?"),
                    valStr(ph.SDTotal, "?"), valStr(ph.WindowWidth, "?"), valStr(ph.WindowHeigh, "?")))
            end
            if type(GetDeviceManager) == "function" then
                local dmgr = safe1(GetDeviceManager)
                if dmgr then
                    addLine(out, "Vender (Bạn)", valStr(dmgr.getDeviceVender and safe1(dmgr.getDeviceVender, dmgr)))
                end
            end
            printedDev = true
        end
    end

    if not printedDev then
        addLine(out, "Model máy / Phần cứng", "(Server ẩn thông tin phần cứng của người chơi khác, chỉ có ApiID/CltVersion/Quốc gia)")
    end

    -- Nhãn hồ sơ (user_short_label_recommend)
    if type(res.roleLabels) == "table" and #res.roleLabels > 0 then
        local lNames = {}
        for _, lb in ipairs(res.roleLabels) do
            if type(lb) == "table" then
                lNames[#lNames + 1] = tostring(lb.label_name or lb.name or lb.label_id or lb.id or "?")
            else
                lNames[#lNames + 1] = tostring(lb)
            end
        end
        addLine(out, "Nhãn hồ sơ (Labels)", table.concat(lNames, ", "))
    end

    -- Quét thêm các trường bổ sung còn lại trong profile / other_baseinfo.extra chưa in
    local knownProfile = {
        RoleInfo = true, gender = true, signature = true, report2 = true, is_zhubo = true,
        expert = true, unregister_time = true, relation = true, posting_num = true,
        head_frame_id = true, header = true, country = true, lang = true, show_country = true,
        uin = true, head_unlock = true, photo_unlock = true, head_frames = true,
        head_frames_temp = true, photo = true
    }
    local extraProfile = {}
    for k, v in pairs(p) do
        if not knownProfile[k] and v ~= nil and v ~= "" then
            local valTxt = (type(v) == "table") and ((JSON and safe1(JSON.encode, JSON, v)) or "[table]") or tostring(v)
            if #valTxt <= 120 then
                extraProfile[#extraProfile + 1] = tostring(k) .. "=" .. valTxt
            end
        end
    end
    if #extraProfile > 0 then
        table.sort(extraProfile)
        addLine(out, "Trường khác (profile)", table.concat(extraProfile, " | "))
    end
end

_G.__PLAYER_FULL_CACHE = _G.__PLAYER_FULL_CACHE or {}
local res = _G.__PLAYER_FULL_CACHE[longUin] or {}
_G.__PLAYER_FULL_CACHE[longUin] = res

local function buildFullReport()
    local out = {}
    out[#out + 1] = "============================================================"
    out[#out + 1] = string.format("  HỒ SƠ NGƯỜI CHƠI | ID: %d (Short: %d)", longUin, shortUin)
    out[#out + 1] = "  Cập nhật lúc      : " .. os.date("%H:%M:%S %d/%m/%Y")
    out[#out + 1] = "============================================================"

    local p    = res.profile or {}
    local role = p.RoleInfo or {}
    local b    = res.buddy or {}
    local p2   = res.profileBatch2 or {}

    local nick = role.NickName or b.name or (p2.RoleInfo and p2.RoleInfo.NickName)
    local gender = p.gender ~= nil and p.gender or b.gender
    local sig = ""
    if type(p.signature) == "string" and p.signature ~= "" and ns_http and ns_http.func and ns_http.func.base64_decode then
        local okSig, decoded = pcall(ns_http.func.base64_decode, p.signature)
        if okSig and type(decoded) == "string" then sig = decoded end
    end

    -- 1. THÔNG TIN TÀI KHOẢN
    out[#out + 1] = "\n[1. THÔNG TIN TÀI KHOẢN]"
    addLine(out, "Tên nhân vật", valStr(nick, "(Chưa có dữ liệu mạng)"))
    addLine(out, "Giới tính", formatGender(gender))
    addLine(out, "Tiểu sử (Signature)", sig ~= "" and sig or "Không có")
    addLine(out, "Điểm uy tín", valStr(p.report2 and p.report2.score))
    addLine(out, "Streamer (is_zhubo)", (p.is_zhubo == 1) and "Có" or "Không")
    if type(p.expert) == "table" and next(p.expert) then
        addLine(out, "Chuyên gia (Expert)", string.format("Cấp=%s | Trạng thái=%s",
            valStr(p.expert.level, "0"), valStr(p.expert.stat, "0")))
    end
    if tonumber(p.unregister_time) and tonumber(p.unregister_time) > 0 then
        addLine(out, "Cảnh báo tài khoản", "Đang hủy/khóa (" .. formatTime(p.unregister_time) .. ")")
    end
    if type(res.usedAchieve) == "table" and next(res.usedAchieve) then
        local achIds = {}
        for _, v in pairs(res.usedAchieve) do
            achIds[#achIds + 1] = tostring(type(v) == "table" and (v.id or v.achieve_id or "?") or v)
        end
        addLine(out, "Thành tựu đang đeo", table.concat(achIds, ", "))
    end

    -- 2. TRẠNG THÁI TRỰC TUYẾN & ĐĂNG NHẬP
    out[#out + 1] = "\n[2. TRẠNG THÁI TRỰC TUYẾN & ĐĂNG NHẬP]"
    if res.buddy or res.sdkLastLogin ~= nil or res.cloudRoom or res.friendRoom then
        local onlineTxt = (b.is_online == true) and "Đang Online"
                       or (b.is_online == false and "Đang Offline" or "Không rõ")
        local actTxt = b.is_ingame and "Đang trong trận / phòng"
                    or (b.is_inteam and "Đang trong tổ đội" or "Ngoài sảnh / Rảnh")
        addLine(out, "Trạng thái Online", onlineTxt)
        addLine(out, "Hoạt động", actTxt)
        addLine(out, "Đăng nhập cuối (Buddy)", formatTime(b.lastLoginTime))
        if res.sdkLastLogin ~= nil then
            addLine(out, "Đăng nhập cuối (Login)", formatTime(res.sdkLastLogin))
        end
        addLine(out, "Mã Client (CltVer)", formatCltVer(b.clt_ver))
        if type(b.ingame_exdata) == "table" then
            local ex = b.ingame_exdata
            addLine(out, "Phòng (Buddy Ex)", string.format("Cho vào=%s | Số người=%s | Map/Room=%s",
                tostring(ex.canJoin), valStr(ex.curPlayer, "?"), valStr(ex.wid or ex.mapid or ex.roomid, "?")))
        end
        if type(res.cloudRoom) == "table" and res.cloudRoom.roomId then
            addLine(out, "Phòng Cloud đang ở", tostring(res.cloudRoom.roomId))
        end
        if type(res.friendRoom) == "table" and res.friendRoom.result == 0 then
            addLine(out, "Phòng Bạn bè", string.format("Chủ phòng=%s | MapType=%s | Theo dõi=%s",
                valStr(res.friendRoom.owner_uin), valStr(res.friendRoom.map_type), valStr(res.friendRoom.can_trace)))
        end
    else
        out[#out + 1] = "  (Chưa có dữ liệu trạng thái - hãy chạy lại sau ~1s)"
    end

    -- 3. XÃ HỘI & SÁNG TẠO
    out[#out + 1] = "\n[3. XÃ HỘI & SÁNG TẠO (MAP)]"
    local isFr = (type(IsMyFriend) == "function") and safe1(IsMyFriend, longUin)
    addLine(out, "Quan hệ với bạn", isFr and "Đã là bạn bè" or "Chưa kết bạn (hoặc mã: " .. valStr(b.relation, "0") .. ")")
    if p.relation then
        addLine(out, "Bạn bè 2 chiều / 1 chiều", string.format("%s / %s",
            valStr(p.relation.friend_eachother, "0"), valStr(p.relation.friend_oneway, "0")))
        addLine(out, "Người theo dõi", valStr(p.relation.friend_beattention or p2.fun_count, "0"))
    elseif p2.fun_count ~= nil then
        addLine(out, "Người theo dõi", valStr(p2.fun_count, "0"))
    end
    addLine(out, "Số bài đăng", valStr(p.posting_num))
    addLine(out, "Tổng số bản đồ", valStr(p2.map_count or (res.maps and #res.maps)))
    if type(res.maps) == "table" and #res.maps > 0 then
        out[#out + 1] = "  Top bản đồ nổi bật:"
        for i = 1, math.min(5, #res.maps) do
            local m = res.maps[i]
            out[#out + 1] = string.format("    %d) [%s] %s (Tải: %d | Đánh giá: %.1f/5)",
                i, tostring(m.wid), tostring(m.name), m.downloads, m.star)
        end
    end

    -- 4. NGOẠI HÌNH & AVATAR
    local model   = role.Model or b.headmodel or 2
    local skinId  = role.SkinID or b.headskin or 0
    local hasAvt  = role.HasAvatar or b.HasAvatar or 0
    local frameId = p.head_frame_id or b.headframe or 1
    local headUrl = (p.header and p.header.url) or b.headurl or ""
    local headIdx = (type(GetHeadIconIndex) == "function") and (safe1(GetHeadIconIndex, model, skinId) or model) or model
    local cdnUrl  = (type(headIdx) == "number")
        and ("https://image.mini1.cn/roleicon/" .. tostring(headIdx) .. ".png")
        or "https://image.mini1.cn/roleicon/1.png"

    out[#out + 1] = "\n[4. NGOẠI HÌNH & AVATAR]"
    addLine(out, "Model ID / Skin ID", string.format("%s / %s", tostring(model), tostring(skinId)))
    addLine(out, "Khung Avatar ID / HeadIdx", string.format("%s / %s", tostring(frameId), tostring(headIdx)))
    addLine(out, "Dùng Avatar 3D", (tonumber(hasAvt) or 0) > 0 and ("Có (mã " .. tostring(hasAvt) .. ")") or "Không (dùng Skin/Ảnh)")
    addLine(out, "Link ảnh Upload", headUrl ~= "" and headUrl or "Không dùng ảnh upload")
    if p.header and p.header.checked ~= nil then
        addLine(out, "Trạng thái duyệt ảnh", tostring(p.header.checked))
    end
    addLine(out, "Asset icon nội bộ", "ui/roleicons/" .. tostring(headIdx) .. ".png")
    addLine(out, "Link CDN mặc định", cdnUrl)
    if type(res.avatarSeat) == "table" and type(res.avatarSeat.skin) == "table" then
        local parts = {}
        for _, v in pairs(res.avatarSeat.skin) do
            if type(v) == "table" then
                parts[#parts + 1] = tostring(v.ModelID or v.id or v.Part or "?")
            end
        end
        addLine(out, "Phụ kiện Avatar 3D", #parts > 0 and (#parts .. " món: " .. table.concat(parts, ", ")) or "Trống")
    end

    -- 5 & 6. THÔNG TIN TRONG PHÒNG / TRONG MAP
    buildLocalSections(out)

    -- 7. THIẾT BỊ, NỀN TẢNG, QUỐC GIA & DỮ LIỆU MỞ RỘNG
    buildDeviceAndExtraSection(out, res)

    out[#out + 1] = "\n============================================================"
    local text = table.concat(out, "\n")
    res.report = text
    _G.__LAST_PLAYER_REPORT = text
    return text
end

-- In ngay báo cáo (nếu đã có cache mạng thì in bản đầy đủ, ngược lại in bản tại chỗ + hướng dẫn)
if res.fetchedAt then
    print(buildFullReport())
    print("[Ghi chú] Đã hiển thị bản đầy đủ từ cache. Đang làm mới dữ liệu nền (~1s)...")
else
    local instantOut = {}
    instantOut[#instantOut + 1] = "============================================================"
    instantOut[#instantOut + 1] = string.format("  TRA CỨU NHANH (TẠI CHỖ) | ID: %d (Short: %d)", longUin, shortUin)
    instantOut[#instantOut + 1] = "============================================================"
    buildLocalSections(instantOut)
    instantOut[#instantOut + 1] = "\n[Trạng thái mạng] Đang tải hồ sơ, thiết bị/nền tảng, Avatar, lịch sử đăng nhập & map (~1s)..."
    instantOut[#instantOut + 1] = "-> Khi thấy thông báo trong game, hãy BẤM CHẠY LẠI script này để xem bản ĐẦY ĐỦ."
    print(table.concat(instantOut, "\n"))
end

-- Đẩy toàn bộ truy vấn mạng ra sau 0.05s để không lẫn log nội bộ (g_login_sign / rpc encode) vào Console
if threadpool and threadpool.work then
    threadpool:work(function()
        threadpool:wait(0.05)

        -- Cache bạn bè nội bộ nếu có sẵn
        if type(GetFriendDataByUin) == "function" then
            local f = safe1(GetFriendDataByUin, longUin, false, true)
            if f then res.buddy = f end
        end

        -- 1) HTTP Profile (act=getProfile)
        if g_http_root_map and type(http_getS1Map) == "function" and ns_http and ns_http.func and ns_http.func.rpc then
            local url1 = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. tostring(longUin) .. "&pop=1&" .. http_getS1Map()
            ns_http.func.rpc(url1, function(ret)
                if type(ret) == "table" and ret.ret == 0 and type(ret.profile) == "table" then
                    res.profile = ret.profile
                    res.fetchedAt = os.time()
                    buildFullReport()
                end
            end, nil, nil, true)
        end

        -- 2) HTTP Profile Batch2 (lấy fun_count, map_count)
        if mapservice and mapservice.getserver and type(UrlAddAuth) == "function" and ns_http and ns_http.func and ns_http.func.rpc then
            local url2 = UrlAddAuth(mapservice.getserver() .. "/miniw/profile/?act=getProfileBatch2&op_uin_list=" .. tostring(longUin))
            ns_http.func.rpc(url2, function(ret)
                if type(ret) == "table" and type(ret[1]) == "table" and type(ret[1].profile) == "table" then
                    res.profileBatch2 = ret[1].profile
                    res.fetchedAt = os.time()
                    buildFullReport()
                end
            end, nil, nil, true)

            -- 3) Danh sách map đã đăng (search_user_maps)
            local url3 = UrlAddAuth(mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. tostring(longUin))
            ns_http.func.rpc(url3, function(ret)
                if type(ret) == "table" and type(ret.map_info_list) == "table" then
                    local list = {}
                    for wid, src in pairs(ret.map_info_list) do
                        if type(src) == "table" then
                            list[#list + 1] = {
                                wid = src.wid or wid,
                                name = src.name or "(Không tên)",
                                downloads = tonumber(src.download_count) or 0,
                                star = (tonumber(src.score) or 30) / 10
                            }
                        end
                    end
                    table.sort(list, function(a, b) return a.downloads > b.downloads end)
                    res.maps = list
                    res.fetchedAt = os.time()
                    buildFullReport()
                end
            end, nil, nil, true)
        end

        -- 4) Thành tựu đang đeo
        if g_http_common and type(http_getS1) == "function" and ns_http and ns_http.func and ns_http.func.rpc then
            local url4 = g_http_common .. "/miniw/achieve?act=query_others_achieve_task&op_uin=" .. tostring(longUin) .. "&" .. http_getS1()
            ns_http.func.rpc(url4, function(ret)
                if type(ret) == "table" and ret.ret == 0 and type(ret.data) == "table" and type(ret.data[1]) == "table" then
                    res.usedAchieve = ret.data[1].used_achieve
                    res.fetchedAt = os.time()
                    buildFullReport()
                end
            end, nil, nil, true)
        end

        -- 4B) Nhãn hồ sơ (user_short_label_recommend)
        if type(GePushUrl) == "function" and type(get_login_sign) == "function" and type(gFunc_getmd5) == "function"
           and ns_http and ns_http.func and ns_http.func.rpc_string_raw_ex and AccountManager then
            pcall(function()
                local myuin = AccountManager:getUin()
                local s2, s2t = get_login_sign()
                local now_ = (type(getServerTime) == "function" and getServerTime()) or os.time()
                local md5 = gFunc_getmd5(now_ .. s2 .. myuin)
                local token = gFunc_getmd5(now_ .. s2t .. myuin)
                local urlL = GePushUrl() .. "/miniw/social_proxy?cmd=user_short_label_recommend&uin_list=" .. tostring(longUin)
                    .. "&uin=" .. tostring(myuin) .. s2t .. "&time=" .. now_ .. "&token=" .. token .. "&auth=" .. md5
                ns_http.func.rpc_string_raw_ex(urlL, function(retStr)
                    local rt = decodeJsonSafe(retStr)
                    if type(rt) == "table" and rt.code == 0 and type(rt.data) == "table" and type(rt.data.recommend_list) == "table" then
                        for _, rec in ipairs(rt.data.recommend_list) do
                            if type(rec) == "table" and tonumber(rec.uin) == longUin and type(rec.label_list) == "table" then
                                res.roleLabels = rec.label_list
                                res.fetchedAt = os.time()
                                buildFullReport()
                                break
                            end
                        end
                    end
                end, nil, nil, 2)
            end)
        end

        -- 5) BuddyManager (Online, InGame, LastLogin, CltVer)
        if BuddyManager and BuddyManager.batch_friend_info then
            local ok, code, ret = pcall(function() return BuddyManager:batch_friend_info({ longUin }) end)
            if ok and code == ErrorCode.OK and type(ret) == "table" then
                local raw = ret[tostring(longUin)] or ret[longUin]
                if raw then
                    res.rawBuddy = raw
                    res.buddy = (type(ParseFriendData) == "function") and ParseFriendData(raw) or raw
                end
            end
        end

        -- 6) AccountManager: other_baseinfo (Thiết bị/ApiID/CreateTime/Extra), LastLogin API & Avatar 3D Seat
        if AccountManager and AccountManager.other_baseinfo then
            local ok, code, bi = pcall(function() return AccountManager:other_baseinfo(longUin) end)
            if ok and code == ErrorCode.OK and type(bi) == "table" then res.otherBase = bi end
        end
        if AccountManager and AccountManager.get_last_login_time then
            local ok, code, ts = pcall(function() return AccountManager:get_last_login_time(longUin) end)
            if ok and code == ErrorCode.OK then res.sdkLastLogin = ts end
        end
        if AccountManager and AccountManager.avatar_other_seat_info then
            local ok, code, seatInfo = pcall(function() return AccountManager:avatar_other_seat_info(longUin, 0) end)
            if ok and code == 0 and type(seatInfo) == "table" then res.avatarSeat = seatInfo end
        end

        -- 7) RoomService: Kiểm tra phòng Cloud / Bạn bè đang ở
        local rs = GetInst and GetInst("RoomService")
        if rs then
            if rs.ReqQuickUpPlayerRoomInfoByUin then
                local ok, q = pcall(function()
                    return rs:ReqQuickUpPlayerRoomInfoByUin(longUin, { outtime = 8, showLoadLoop = false })
                end)
                if ok and type(q) == "table" then res.cloudRoom = q end
            end
            if rs.ReqQueryFriendRoom then
                local ok, fr = pcall(function()
                    return rs:ReqQueryFriendRoom(longUin, { outtime = 8, showLoadLoop = false })
                end)
                if ok and type(fr) == "table" then res.friendRoom = fr end
            end
        end

        res.fetchedAt = os.time()
        buildFullReport()
        if ShowGameTips then
            ShowGameTips("Đã tải xong toàn bộ hồ sơ ID " .. tostring(longUin) .. " (bấm Chạy lại để xem)", 4)
        end
    end)
end