-- @desc Tạo phòng Cloud 40 người nhưng KHÔNG vào phòng (lưu vào _G.__CLOUD40_ROOM)

local CONFIG = {
    mapId     = 93841824859991,
    maxPeople = 40,
    authority = 6,   -- 6 = Tự do, 7 = Khách
    style     = 0,
    password  = "",
    timeout   = 15,
}

local TAG = "[Cloud40] "

local function tip(msg)
    local f = ShowGameTipsWithoutFilter or ShowGameTips
    if type(f) == "function" then pcall(f, tostring(msg), 3) end
end

local function fail(msg)
    tip(msg)
    return "[LỖI] " .. TAG .. msg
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
    if not (rs and rs.GetQuickupRentBaseUrl and rs.GetAppendQuickupPostData and rs.SyncRpcPostV2) then
        return fail("RoomService thiếu hàm cần thiết (phiên bản client khác?).")
    end

    local mapId = tonumber(CONFIG.mapId)
    if not mapId or mapId <= 0 then return fail("Hãy điền CONFIG.mapId.") end

    local maxPeople = tonumber(CONFIG.maxPeople) or 40
    local password  = tostring(CONFIG.password or "")

    local ok, err = threadpool:work(function()
        local okRun, e = pcall(function()
            -- Giống RoomService:ReqCreateCloudRoom nhưng dừng trước bước vào phòng
            local url = rs:GetQuickupRentBaseUrl() .. "v2/room/create"
            local postStr = rs:GetAppendQuickupPostData({
                aid             = mapId,
                max_player      = maxPeople,
                mode            = tonumber(CONFIG.authority) or 6,
                style           = tonumber(CONFIG.style) or 0,
                password        = password,
                game_session_id = type(gGenerateGameSessionId) == "function" and gGenerateGameSessionId(mapId) or nil,
            })

            local code, retStr = rs:SyncRpcPostV2(url, postStr, {}, {
                timeout = tonumber(CONFIG.timeout) or 15,
                showLoadLoop = false,
            })

            if code ~= 0 then
                return tip("Hết thời gian chờ máy chủ (code=" .. tostring(code) .. ").")
            end
            local ret = (retStr and retStr ~= "") and JSON:decode(retStr) or nil
            if type(ret) ~= "table" then
                return tip("Phản hồi máy chủ không hợp lệ.")
            end
            if ret.code ~= 0 then
                -- cùng công thức mã lỗi với RespCreateCloudRoom (ROOM_NOT_EXISTS = 12)
                return rs:ShowErrorCodeTip(ret.code * 1000 + 12)
            end
            local port = tonumber(ret.port)
            if not port or port <= 0 then
                return tip("Máy chủ không cấp port cho phòng.")
            end
            ret.port = port

            _G.__CLOUD40_ROOM = { desc = ret, password = password, mapId = mapId, maxPeople = maxPeople, time = os.time() }
            tip(string.format("Đã tạo phòng (chưa vào): %s | %s:%d | sức chứa %s",
                tostring(ret.roomid), tostring(ret.ip), port, tostring(ret.room_cap)))
        end)
        if not okRun then tip("Lỗi khi tạo phòng: " .. tostring(e)) end
    end)

    if ok == false then return fail("Không khởi chạy được threadpool:work: " .. tostring(err)) end
    return TAG .. "[OK] Đã gửi lệnh tạo phòng (không vào). Kết quả hiện trong game; chạy cloud40_join.lua để vào phòng."
end

return main()