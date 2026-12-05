-- Agent phát nhạc, tập đàn (nốt rơi) & thay thế UI cho Mini World Piano
local MainCls = ClassList and ClassList.MiniUIQQMusicPlayPianoMain
assert(MainCls, "Khong tim thay MiniUIQQMusicPlayPianoMain")

_G.__MW_PIANO_ORIG_UPDATE = _G.__MW_PIANO_ORIG_UPDATE or MainCls.OnUpdateCallBack
_G.__MW_PIANO_ORIG_SHOW   = _G.__MW_PIANO_ORIG_SHOW   or MainCls.onShow
_G.__MW_PIANO_ORIG_HIDE   = _G.__MW_PIANO_ORIG_HIDE   or MainCls.onHide
_G.__MW_PIANO_ORIG_REMOVE = _G.__MW_PIANO_ORIG_REMOVE or MainCls.onRemove

local origUpdate = _G.__MW_PIANO_ORIG_UPDATE
local origShow   = _G.__MW_PIANO_ORIG_SHOW
local origHide   = _G.__MW_PIANO_ORIG_HIDE
local origRemove = _G.__MW_PIANO_ORIG_REMOVE

local SEMITONE_TO_KEY = {
    [0] = 1,  [1] = 8,  [2] = 2,  [3] = 9,
    [4] = 3,  [5] = 4,  [6] = 10, [7] = 5,
    [8] = 11, [9] = 6,  [10] = 12, [11] = 7,
}

local MAX_PER_FRAME = 4
local MAX_PER_SECOND = 18
local MIN_SAME_NOTE_GAP = 0.06
local MAX_LATE_DROP = 0.20

local A = _G.__MW_PIANO or {}
A.self = A.self or _G.__PIANO_SELF
A.notes = A.notes or {}
A.idx = A.idx or 1
A.playing = A.playing or false
A.paused = A.paused or false
A.speed = A.speed or 1.0
A.transpose = A.transpose or 0
A.anchor_clock = A.anchor_clock or 0.0
A.anchor_song_t = A.anchor_song_t or 0.0
A.total_time = A.total_time or 0.0
A.ui_open = A.ui_open or false
A.hide_native = (A.hide_native == nil) and true or A.hide_native
A.auto_play = (A.auto_play == nil) and true or A.auto_play
A.recent_notes = {}

local last_pitch_t = {}
local sec_window_start = 0.0
local sec_window_count = 0

local function midi_to_game(midi_note, apply_tp)
    local n = math.floor(midi_note + (apply_tp and A.transpose or 0))
    while n < 24 do n = n + 12 end
    while n > 107 do n = n - 12 end
    local oct = math.floor(n / 12) - 1
    local key = SEMITONE_TO_KEY[n % 12]
    return key, oct, n
end

local function apply_native_visibility(self)
    if type(self) == "table" and self.rootNode and type(self.rootNode.setVisible) == "function" then
        local want = not A.hide_native
        if type(self.rootNode.isVisible) == "function" then
            local ok, cur = pcall(self.rootNode.isVisible, self.rootNode)
            if ok and cur == want then return end
        end
        pcall(self.rootNode.setVisible, self.rootNode, want)
    end
end

local function restore_native_visibility(self)
    if type(self) == "table" and self.rootNode and type(self.rootNode.setVisible) == "function" then
        pcall(self.rootNode.setVisible, self.rootNode, true)
    end
end

local function current_song_time()
    if not A.playing or A.paused then return A.anchor_song_t end
    return A.anchor_song_t + (os.clock() - A.anchor_clock) * A.speed
end

local function pause_preserve_pos()
    if A.playing then
        if not A.paused then
            A.anchor_song_t = current_song_time()
            A.anchor_clock = os.clock()
        end
        A.paused = true
    end
end

local function fire_single_note(self, midi_note, apply_tp)
    if type(self) ~= "table" then return false end
    local model = self.model
    local saved_fr = (model and model.GetFirstVocalRangeType) and model:GetFirstVocalRangeType() or 1
    local play_mode = (model and model.GetPlayRangeMode) and model:GetPlayRangeMode() or 3
    local max_fr = (model and model.GetMaxVocalRange) and model:GetMaxVocalRange() or (8 - play_mode)
    if play_mode < 1 then play_mode = 1 end
    if max_fr < 1 then max_fr = 1 end

    local key, oct, clamped = midi_to_game(midi_note, apply_tp)
    local target_fr = saved_fr
    if oct < target_fr then
        target_fr = oct
    elseif oct > target_fr + play_mode - 1 then
        target_fr = oct - play_mode + 1
    end
    if target_fr < 1 then target_fr = 1 end
    if target_fr > max_fr then target_fr = max_fr end

    local row = oct - target_fr + 1
    if row >= 1 and row <= play_mode then
        if target_fr ~= saved_fr and model and model.SetFirstVocalRangeType then
            pcall(model.SetFirstVocalRangeType, model, target_fr)
        end
        pcall(self.PlayPianoSoundAndParticleEffect, self, key, row, 1)
        if target_fr ~= saved_fr and model and model.SetFirstVocalRangeType then
            pcall(model.SetFirstVocalRangeType, model, saved_fr)
        end
        A.recent_notes[clamped] = os.clock()
        return true
    end
    return false
end

function A.reset(speed, transpose, total_time)
    A.notes = {}
    A.idx = 1
    A.playing = false
    A.paused = false
    A.speed = tonumber(speed) or 1.0
    A.transpose = tonumber(transpose) or 0
    A.anchor_song_t = 0.0
    A.anchor_clock = os.clock()
    A.total_time = tonumber(total_time) or 0.0
    last_pitch_t = {}
    return "OK"
end

function A.push(chunk)
    local list = A.notes
    local n = #list
    for i = 1, #chunk do
        n = n + 1
        list[n] = chunk[i]
    end
    return tostring(n)
end

function A.start(start_time)
    A.anchor_song_t = tonumber(start_time) or 0.0
    A.anchor_clock = os.clock()
    A.idx = 1
    while A.idx <= #A.notes and A.notes[A.idx][1] < A.anchor_song_t do
        A.idx = A.idx + 1
    end
    last_pitch_t = {}
    A.playing = true
    A.paused = false
    return "STARTED"
end

function A.pause(state)
    local cur = current_song_time()
    A.anchor_song_t = cur
    A.anchor_clock = os.clock()
    if state == nil then
        A.paused = not A.paused
    else
        A.paused = state and true or false
    end
    return A.paused and "PAUSED" or "RESUMED"
end

function A.set_transpose(tp)
    A.transpose = math.max(-24, math.min(24, math.floor(tonumber(tp) or 0)))
    return tostring(A.transpose)
end

function A.set_speed(sp)
    local cur = current_song_time()
    A.anchor_song_t = cur
    A.anchor_clock = os.clock()
    A.speed = math.max(0.25, math.min(4.0, tonumber(sp) or 1.0))
    return string.format("%.2f", A.speed)
end

function A.seek(delta_or_abs, is_relative)
    local target = is_relative and (current_song_time() + delta_or_abs) or delta_or_abs
    target = math.max(0.0, math.min(A.total_time, target))
    A.anchor_song_t = target
    A.anchor_clock = os.clock()
    A.idx = 1
    while A.idx <= #A.notes and A.notes[A.idx][1] < target do
        A.idx = A.idx + 1
    end
    return string.format("%.2f", target)
end

function A.stop()
    if A.playing then
        if not A.paused then
            A.anchor_song_t = current_song_time()
        end
        A.anchor_clock = os.clock()
        A.playing = false
        A.paused = false
    else
        A.anchor_song_t = 0.0
        A.anchor_clock = os.clock()
        A.idx = 1
    end
    return "STOPPED"
end

function A.resume_or_toggle()
    if A.playing then
        return A.pause()
    end
    if #A.notes > 0 and A.anchor_song_t > 0.05 and A.anchor_song_t < (A.total_time - 0.5) then
        return A.start(A.anchor_song_t)
    end
    return "NEED_LOAD"
end

function A.set_hide_native(flag)
    A.hide_native = flag and true or false
    if A.ui_open and type(A.self) == "table" then
        apply_native_visibility(A.self)
    end
    return A.hide_native and "1" or "0"
end

function A.set_auto_play(flag)
    A.auto_play = flag and true or false
    return A.auto_play and "1" or "0"
end

function A.set_vocal_range(fr)
    local r = math.max(1, math.min(5, math.floor(tonumber(fr) or 3)))
    if type(A.self) == "table" and A.self.model and A.self.model.SetFirstVocalRangeType then
        pcall(A.self.model.SetFirstVocalRangeType, A.self.model, r)
    end
    return tostring(r)
end

function A.play_note(midi_note)
    if A.ui_open and type(A.self) == "table" then
        fire_single_note(A.self, tonumber(midi_note) or 60, false)
        return "OK"
    end
    return "NO_UI"
end

function A.close_piano()
    pause_preserve_pos()
    if type(A.self) == "table" then
        restore_native_visibility(A.self)
        if type(A.self.view) == "table" and A.self.view.closeBtn and type(A.self.BtnClickedCallback) == "function" then
            pcall(A.self.BtnClickedCallback, A.self, A.self.view.closeBtn)
        elseif type(origHide) == "function" then
            pcall(origHide, A.self)
        end
    end
    A.ui_open = false
    return "CLOSED"
end

function A.status()
    local st = (not A.playing) and "IDLE" or (A.paused and "PAUSED" or "PLAYING")
    local now = os.clock()
    local active = {}
    for p, ts in pairs(A.recent_notes) do
        if (now - ts) <= 0.22 then
            table.insert(active, tostring(p))
        else
            A.recent_notes[p] = nil
        end
    end
    local cur_fr = 3
    if type(A.self) == "table" and A.self.model and A.self.model.GetFirstVocalRangeType then
        local ok, v = pcall(A.self.model.GetFirstVocalRangeType, A.self.model)
        if ok and type(v) == "number" then cur_fr = v end
    end
    return string.format(
        "%s|%.3f|%.3f|%d|%d|%d|%.2f|%s|%s|%s|%s|%d",
        st, current_song_time(), A.total_time, A.idx - 1, #A.notes,
        A.transpose, A.speed, A.ui_open and "1" or "0",
        A.hide_native and "1" or "0", table.concat(active, ","),
        A.auto_play and "1" or "0", cur_fr
    )
end

if type(origShow) == "function" then
    MainCls.onShow = function(self, ...)
        local r1, r2 = origShow(self, ...)
        A.self = self
        A.ui_open = true
        apply_native_visibility(self)
        return r1, r2
    end
end

if type(origHide) == "function" then
    MainCls.onHide = function(self, ...)
        A.ui_open = false
        pause_preserve_pos()
        restore_native_visibility(self)
        return origHide(self, ...)
    end
end

if type(origRemove) == "function" then
    MainCls.onRemove = function(self, ...)
        A.ui_open = false
        pause_preserve_pos()
        restore_native_visibility(self)
        return origRemove(self, ...)
    end
end

MainCls.OnUpdateCallBack = function(self, ...)
    A.self = self
    if not A.ui_open then
        A.ui_open = true
    end
    apply_native_visibility(self)

    if A.playing and not A.paused then
        local t = current_song_time()
        local now_clk = os.clock()
        local list = A.notes
        local total = #list

        if not A.auto_play then
            -- Che do Tap dan (chi not roi): chi chay nhip thoi gian, khong tu phat tieng
            while A.idx <= total and list[A.idx][1] <= t do
                A.idx = A.idx + 1
            end
            if A.idx > total and t >= A.total_time then
                A.playing = false
                A.anchor_song_t = A.total_time
            end
        else
            if now_clk - sec_window_start >= 1.0 then
                sec_window_start = now_clk
                sec_window_count = 0
            end

            while A.idx <= total and (t - list[A.idx][1]) > MAX_LATE_DROP do
                A.idx = A.idx + 1
            end

            if A.idx <= total and list[A.idx][1] <= t then
                local model = self.model
                local saved_fr = (model and model.GetFirstVocalRangeType) and model:GetFirstVocalRangeType() or 1
                local play_mode = (model and model.GetPlayRangeMode) and model:GetPlayRangeMode() or 3
                local max_fr = (model and model.GetMaxVocalRange) and model:GetMaxVocalRange() or (8 - play_mode)
                if play_mode < 1 then play_mode = 1 end
                if max_fr < 1 then max_fr = 1 end

                local cur_fr = saved_fr
                local fired = 0

                while A.idx <= total and list[A.idx][1] <= t do
                    local pitch = list[A.idx][2]
                    A.idx = A.idx + 1

                    if fired < MAX_PER_FRAME and sec_window_count < MAX_PER_SECOND then
                        local prev_t = last_pitch_t[pitch]
                        if not prev_t or (now_clk - prev_t) >= MIN_SAME_NOTE_GAP then
                            local key, oct, clamped = midi_to_game(pitch, true)
                            local target_fr = cur_fr
                            if oct < target_fr then
                                target_fr = oct
                            elseif oct > target_fr + play_mode - 1 then
                                target_fr = oct - play_mode + 1
                            end
                            if target_fr < 1 then target_fr = 1 end
                            if target_fr > max_fr then target_fr = max_fr end

                            local row = oct - target_fr + 1
                            if row >= 1 and row <= play_mode then
                                if target_fr ~= cur_fr and model and model.SetFirstVocalRangeType then
                                    pcall(model.SetFirstVocalRangeType, model, target_fr)
                                    cur_fr = target_fr
                                end
                                pcall(self.PlayPianoSoundAndParticleEffect, self, key, row, 1)
                                last_pitch_t[pitch] = now_clk
                                A.recent_notes[clamped] = now_clk
                                fired = fired + 1
                                sec_window_count = sec_window_count + 1
                            end
                        end
                    end
                end

                if cur_fr ~= saved_fr and model and model.SetFirstVocalRangeType then
                    pcall(model.SetFirstVocalRangeType, model, saved_fr)
                end
            end

            if A.idx > total then
                A.playing = false
                A.anchor_song_t = A.total_time
            end
        end
    end
    return origUpdate(self, ...)
end

function A.unload()
    A.playing = false
    A.paused = false
    A.ui_open = false
    restore_native_visibility(A.self)
    MainCls.OnUpdateCallBack = origUpdate
    if origShow then MainCls.onShow = origShow end
    if origHide then MainCls.onHide = origHide end
    if origRemove then MainCls.onRemove = origRemove end
    return "UNLOADED"
end

_G.__MW_PIANO = A
return "AGENT_READY"