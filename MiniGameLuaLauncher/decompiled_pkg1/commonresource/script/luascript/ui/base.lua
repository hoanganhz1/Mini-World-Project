if not loadwwwcache then
  return
end
local class = loadwwwcache("class")
local container = loadwwwcache("container")
local keyword_func = {
  visible = function(self, obj, src, value, force)
    local origin = rawget(obj, "visible")
    if force or origin ~= value then
      local cpp = obj.cpp
      if value == true then
        cpp:Show()
      else
        cpp:Hide()
      end
    end
    obj.visible = value
  end,
  text = function(self, obj, src, value, force)
    local origin = rawget(obj, "text")
    local cpp = obj.cpp
    if type(value) == "string" then
      if force or origin ~= value then
        cpp:SetText(value)
        obj.text = value
      end
    else
      if type(value) == "table" then
        local ok = true
        if force ~= true then
          if type(origin) == "table" then
            for i = 1, 4 do
              if origin[i] ~= value[i] then
                ok = false
                break
              end
            end
            for i, v in ipairs(value) do
              if origin[i] ~= v then
                ok = false
                break
              end
            end
          else
            ok = false
          end
        else
          ok = false
        end
        if not ok then
          if type(origin) == "table" then
            for i = 1, 4 do
              origin[i] = value[i] or origin[i]
            end
            cpp:SetText(unpack(origin))
          else
            obj.text = value
            cpp:SetText(unpack(value))
          end
        end
      else
      end
    end
    if src.visible ~= false and rawget(obj, "visible") ~= true then
      self:visible(obj, src, true, force)
    end
  end,
  password = function(self, obj, src, value, force)
    local origin = rawget(obj, "password")
    local cpp = obj.cpp
    if type(value) == "string" and (force or origin ~= value) then
      cpp:SetPassword(value)
      obj.password = value
    else
    end
    if src.visible ~= false and rawget(obj, "visible") ~= true then
      self:visible(obj, src, true, force)
    end
  end,
  uv = function(self, obj, src, value, force)
    local origin = rawget(obj, "uv")
    local cpp = obj.cpp
    if type(value) == "string" then
      if force or origin ~= value then
        cpp:SetTexUV(value)
        obj.uv = value
      end
    else
      if type(value) == "table" then
        local ok = true
        if force == true then
          ok = false
        elseif type(origin) == "table" then
          for i = 1, 4 do
            if origin[i] ~= value[i] then
              ok = false
              break
            end
          end
          for i, v in ipairs(value) do
            if origin[i] ~= v then
              ok = false
              break
            end
          end
        else
          ok = false
        end
        if not ok then
          if type(origin) == "table" then
            for i = 1, 4 do
              origin[i] = value[i] or origin[i]
            end
            cpp:SetTexUV(unpack(origin))
          else
            obj.uv = value
            cpp:SetTexUV(unpack(value))
          end
        end
      else
      end
    end
    if src.visible ~= false and rawget(obj, "visible") ~= true then
      self:visible(obj, src, true, force)
    end
    obj.uv = value
  end,
  xml = function(self, obj, src, value, force)
    local origin = rawget(obj, "xml")
    if (force or origin ~= value) and value then
      local cpp = obj.cpp
      cpp:SetTextureHuiresXml(value)
    end
    if src.visible ~= false and rawget(obj, "visible") ~= true then
      self:visible(obj, src, true, force)
    end
    obj.xml = value
  end,
  texture = function(self, obj, src, value, force)
    local origin = rawget(obj, "xml")
    if force or origin ~= value then
      local cpp = obj.cpp
      cpp:SetTexture(value)
    end
    if src.visible ~= false and rawget(obj, "visible") ~= true then
      self:visible(obj, src, true, force)
    end
    obj.texture = value
  end,
  color = function(self, obj, src, value, force)
    local origin = rawget(obj, "color")
    local cpp = obj.cpp
    if origin then
      local same = origin[1] == value[1] and origin[2] == value[2] and origin[3] == value[3] or false
      if force or not same then
        origin[1] = value[1] or origin[1]
        origin[2] = value[2] or origin[2]
        origin[3] = value[3] or origin[3]
        cpp:SetColor(origin[1], origin[2], origin[3])
      end
    else
      cpp:SetColor(value[1], value[2], value[3])
      obj.color = value
    end
    if src.visible ~= false and rawget(obj, "visible") ~= true then
      self:visible(obj, src, true, force)
    end
  end,
  item = function(self, obj, src, value, force)
    local origin = rawget(obj, "item")
    if force or origin ~= value then
      local u = 0
      local v = 0
      local width = 0
      local height = 0
      local r = 255
      local g = 255
      local b = 255
      h, u, v, width, height, r, g, b = GetItemIconMgr():getItemIcon(value, u, v, width, height, r, g, b)
      self:texture(obj, src, h, froce)
      self:uv(obj, src, {
        u,
        v,
        width,
        height
      }, force)
      self:color(obj, src, {
        r,
        g,
        b
      }, force)
      self:xml(obj, src, nil, force)
    end
    if src.visible ~= false and rawget(obj, "visible") ~= true then
      self:visible(obj, src, true, force)
    end
    obj.item = value
  end,
  point = function(self, obj, src, value, force)
    local origin = rawget(obj, "points")
    local cpp = obj.cpp
    if type(origin) == "table" and type(value) == "table" then
      local ok = true
      if force then
        ok = false
      elseif type(origin) == "table" then
        for i, v in ipairs(value) do
          if origin[i] ~= v then
            ok = false
            break
          end
        end
      else
        ok = false
      end
      if not ok then
        obj.point = value
        cpp:SetPoint(unpack(value))
      end
    else
      obj.point = value
      cpp:SetPoint(unpack(value))
    end
  end,
  value = function(self, obj, src, value, force)
    local origin = rawget(obj, "value")
    local cpp = obj.cpp
    if type(value) ~= "number" or not force and origin and origin == value then
    else
      obj.value = value
      cpp:SetValue(value)
    end
    if src.visible ~= false and rawget(obj, "visible") ~= true then
      self:visible(obj, src, true, force)
    end
  end
}

local function th_table_merge(ui, dest, src, prefix, force)
  prefix = prefix or ""
  if type(dest) == "table" then
    if src.xml then
      local f = keyword_func.xml
      keyword_func:xml(dest, src, src.xml, force)
    end
    for k, v in pairs(src) do
      if k ~= "xml" then
        local f = keyword_func[k]
        if type(f) == "function" then
          f(keyword_func, dest, src, v, force)
        else
          local tp = type(v)
          if tp == "table" then
            dest[k] = rawget(dest, k) or class.cast("BaseObject", {
              name = prefix .. k,
              getui = function()
                return ui
              end
            })
            th_table_merge(ui, rawget(dest, k), v, prefix .. k, force)
          elseif tp == "boolean" then
            dest[k] = v
          elseif tp == "string" then
            dest[k] = v
          elseif tp == "number" then
            dest[k] = v
          elseif tp == "userdata" then
          elseif tp == "cdata" then
          elseif tp == "thread" then
          else
            if tp == "function" then
              dest[k] = v
            else
            end
          end
        end
      end
    end
  else
  end
end

local function tbl_visit(tbl, func)
  if type(tbl) == "table" then
    for k, v in pairs(tbl) do
      if type(v) == "table" and v.isobj then
        tbl_visit(v, func)
        func(v)
      end
    end
  end
end

class.define("BaseObject", {
  name = nil,
  ui = {
    get = function(self)
      return self:getui()
    end
  },
  isobj = {
    get = function(self)
      return true
    end
  },
  getui = function(self)
    assert(false)
  end,
  cpp = {
    get = function(self)
      return getglobal(self.name)
    end
  },
  __index = function(t, k)
    if k == "this" then
      print("BaseObject, key = ", debug.traceback(), type(key), key)
      return nil
    end
    local cpp = rawget(t, "cpp")
    if not cpp then
      local name = rawget(t, "name")
      cpp = name and getglobal(name) or nil
    end
    if not cpp then
      return nil
    end
    local f = cpp[k]
    if type(f) == "function" then
      return function(tt, ...)
        return f(cpp, ...)
      end
    else
      return f
    end
  end,
  destroy = function(self)
    self.name = nil
  end
})
class.define("BaseUI", {
  valid = true,
  waitdata = {},
  hooklist = {},
  container = {
    get = function(self)
      return container
    end
  },
  root = {
    get = function(self)
      return self:get_root()
    end
  },
  uiroot = {
    get = function(self)
      return _G.g_uiroot
    end
  },
  isui = {
    get = function(self)
      return true
    end
  },
  name = {
    get = function(self)
      return self.__cls__
    end
  },
  cpp = {
    get = function(self)
      return getglobal(self.name)
    end
  },
  account = {
    get = function(self)
      return self.root.service.AccountManager.account
    end
  },
  account_def = {
    get = function(self)
      return self.account.account_def
    end
  },
  cluster = {
    get = function(self)
      return _G.g_uiroot.service.cluster
    end
  },
  ctx = function(self, name)
    local f = _G["GetUIContextOf" .. name]
    if type(f) == "function" then
      return f()
    else
      return {}
    end
  end,
  constructor = function(self)
  end,
  OnInit = function(self)
  end,
  refresh = function(self, tbl, force)
    if tbl then
      th_table_merge(self, self, tbl, self.__cls__, force)
    end
    return self
  end,
  Refresh = function(self, tbl)
    self:refresh(tbl)
    if self.OnRefresh then
      self:OnRefresh()
    end
    return self
  end,
  OnRefresh = function(self)
  end,
  OnLoop = function(self)
  end,
  hook = function(self, s, path)
    local container = self.container
    if type(path) == "string" then
      local a = table.clone(utils.path2array(path))
      local methodname = a[#a]
      local obj = self
      for i, v in ipairs(a) do
        if i < #a then
          obj = obj[v]
        end
      end
      if not obj[methodname] then
        print("Error:", s, path)
      end
      assert(obj[methodname])
      container.hook[s] = {method = methodname, obj = obj}
    else
      container.hook[s] = function(...)
        local ok, result = pcall(func, self, ...)
        if ok then
          return result
        else
          print("call ", s, "failed:", result)
          return
        end
      end
    end
    table.insert(self.hooklist, s)
  end,
  destroy = function(self)
    self.valid = false
    local name = self.__cls__
    local root = self.root
    local container = self.container
    for i, v in ipairs(self.hooklist) do
      container.hook[v] = nil
    end
    self.hooklist = nil
    self.waitdata = nil
    tbl_visit(self, function(obj)
      obj:destroy()
    end)
    self.get_root = nil
    root[name] = nil
    print("destroy ")
  end,
  OnDummy = function(self)
  end,
  Hide = function(self)
    self.valid = true
    local cpp = getglobal(self.name)
    if cpp then
      if cpp:IsShown() then
        cpp:Hide()
      end
      if type(self.OnHide) == "function" then
        self:OnHide()
      end
    end
    return self
  end,
  Show = function(self)
    self.valid = true
    local cpp = self.cpp
    if cpp then
      cpp:Show()
      if type(self.OnShow) == "function" then
        self:OnShow()
      end
    end
    return self
  end,
  IsShown = function(self)
    local cpp = self.cpp
    return cpp and cpp:IsShown() or false
  end,
  Clear = function(self)
  end,
  Close = function(self, ...)
    self.valid = false
    local cpp = self.cpp
    if cpp and cpp:IsShown() then
      cpp:Hide()
    end
    self:Clear()
    if self:waitting("close") then
      return self:notify("close", ...)
    end
  end,
  Destroy = function(self, ...)
    self.valid = false
    local cpp = self.cpp
    if cpp and cpp:IsShown() then
      cpp:Hide()
    end
    if self.OnDestroy then
      self:OnDestroy()
    end
    self:Clear()
    if self:waitting("close") then
      local gid = self:pop_notify_gid("close")
      self:destroy()
      return threadpool:notify(gid, ...)
    end
  end,
  Open = function(self)
    self.valid = true
    local cpp = self.cpp
    if cpp and not cpp:IsShown() then
      cpp:Show()
    end
    return self
  end,
  WaitClose = function(self)
    self.valid = true
    return self:wait("close")
  end,
  wait = function(self, key, timeout, func)
    if type(key) == "number" and timeout == nil and func == nil then
      local gid = gen_gid()
      return threadpool:wait(gid, key, function()
        if self.valid ~= true then
          return threadpool:notify(gid)
        end
      end)
    end
    local data = self.waitdata
    if data[key] then
      return print("\229\183\178\231\187\143\230\156\137\228\184\170thread\229\156\168\231\173\137", key)
    end
    local gid = gen_gid()
    data[key] = gid
    timeout = timeout or 9999999
    local ret = {
      threadpool:wait(gid, timeout, function(sec)
        if self.valid ~= true then
          return threadpool:notify(gid)
        end
        local percent = sec / timeout
        if 1 < percent then
          percent = 1
        end
        if percent < 0 then
          percent = 0
        end
        if func then
          return func(percent, sec, timeout)
        end
      end)
    }
    data[key] = nil
    return unpack(ret)
  end,
  waitting = function(self, key)
    local data = self.waitdata
    return data[key] and true or false
  end,
  notify = function(self, key, ...)
    local data = self.waitdata
    local gid = data[key]
    if gid then
      data[key] = nil
      return threadpool:notify(gid, ...)
    end
  end,
  pop_notify_gid = function(self, key)
    local data = self.waitdata
    local gid = data[key]
    if gid then
      data[key] = nil
      return gid
    end
    return nil
  end,
  remote_call = function(self, servicename, methodname, ...)
    return AccountManager:remote_call(servicename, methodname, ...)
  end
})
class.define("UIRoot", {
  servicename = nil,
  service = {
    get = function(self)
      return container.servicemap[self.servicename]
    end
  },
  constructor = function(self, service)
    self.servicename = service and service.name or nil
    _G.g_uiroot = self
    local gets = _G.GetS
    if gets then
      function _G.GetS(id, ...)
        if type(id) == "number" then
          local s = DefMgr:getStringDef(id)
          
          if s then
            return gets(id, ...)
          else
            return ""
          end
        else
          return gets(id, ...)
        end
      end
    end
  end,
  init = function(self)
    print("UIRoot Init")
    local mode = 1
    if mode ~= 0 then
      self:add("LoginScreenFrame")
      self:add("StoreFrame")
      self:add("GameUpdateFrame")
      if loadwwwcache and mode ~= 0 then
        local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
        if 6144 <= CltVersion then
          print("kekeke \231\137\136\230\156\172 0.24.+")
          while type(t_autojump_service) ~= "table" do
            threadpool:wait(0)
          end
          print("kekeke t_autojump_service \229\173\152\229\156\168 autotype ", t_autojump_service.autotype)
          if t_autojump_service.autotype == "auz" then
            print("kekeke \233\137\180\230\157\131\229\135\189\230\149\176 t_autojump_service.auz.Login(true)")
            t_autojump_service.auz.Login(true)
          end
        end
        if CltVersion < 5632 and 5376 <= CltVersion then
          for i = 1, 10 do
            if _G.F3402_SetAi then
              print("========== \231\131\173\232\161\165\228\184\129 \231\140\170\231\154\132ai =============== ")
              
              function _G.F3402_SetAi(actor)
                actor:setAvoidWater(true)
                actor:addAiTaskSwimming(0)
                actor:addAiTaskFollowDirection(1, 1.1)
                actor:addAiTaskPanic(2, 1.25)
                actor:addAiMate(3, 1, 3, 5)
                actor:addAiTaskTempt(4, 1.2, 12577, false)
                actor:addAiTaskSleep(5, 4000, 2000)
                actor:addAiTaskFollowParent(6, 1.1)
                actor:addAiTaskWander(7, 1)
                actor:addAiTaskWatchClosest(8, 600)
                actor:addAiTaskLookIdle(9)
              end
              
              break
            end
            threadpool:wait(1)
          end
        end
        if CltVersion == 5635 then
          function _G.IsShouQChannel(apiId)
            if apiId == 1 then
              return true
            end
            if HideMiniLobbyQQVipBtn then
              HideMiniLobbyQQVipBtn()
            else
              getglobal("MiniLobbyFrameTopQQVipBtn"):Hide()
            end
            if HideMiniLobbyQQBuLuoBtn then
              HideMiniLobbyQQBuLuoBtn()
            else
              getglobal("MiniLobbyFrameTopQQBuLuoBtn"):Hide()
            end
            return false
          end
        end
        if CltVersion == 5893 or CltVersion == 5894 then
          local Old_IsShouQChannel = _G.IsShouQChannel
          
          function _G.IsShouQChannel(apiId)
            if 50 < apiId then
              if HideMiniLobbyQQVipBtn then
                HideMiniLobbyQQVipBtn()
              else
                getglobal("MiniLobbyFrameTopQQVipBtn"):Hide()
              end
              if HideMiniLobbyQQBuLuoBtn then
                HideMiniLobbyQQBuLuoBtn()
              else
                getglobal("MiniLobbyFrameTopQQBuLuoBtn"):Hide()
              end
              return false
            end
            return Old_IsShouQChannel(apiId)
          end
        end
        if 5632 <= CltVersion and CltVersion <= 5637 then
          function _G.F3401_Interact(mob, player)
            local itemid = player:getCurToolID()
            
            local ids = {11311}
            if itemid == ITEM_SMALL_GLASS_BOTTLE then
              if mob:getFlagBit(ACTORFLAG_AI_MILKING) and mob:getMilkingTimes() > 0 then
                player:playCurToolSound()
                player:shortcutItemUsed()
                mob:setMilkingTimes(mob:getMilkingTimes() - 1)
                do
                  local num = player:getBackPack():addItem(ITEM_BOTTLED_MILK, 1)
                  if num ~= 1 then
                    player:dropItem(ITEM_BOTTLED_MILK, 1)
                  else
                  end
                end
              else
              end
              return true
            elseif itemid == 11400 then
              local result = ids[math.random(1)]
              if math.random(3) == 1 then
                mob:dropItem(result, 1)
                mob:playSound("misc.fart", 1, 1)
              end
              player:shortcutItemUsed()
              return true
            elseif itemid == 228 then
              if not mob:getFlagBit(ACTORFLAG_AI_MILKING) then
                player:playCurToolSound()
                player:shortcutItemUsed()
              end
              return true
            end
            return false
          end
        end
        local env = WorldCfg and GetIWorldConfig():getGameData("game_env") or 0
        if env < 10 and 5892 <= CltVersion and CltVersion <= 5894 then
          local RSConnectLost_Back = _G.RSConnectLost
          
          local function gettxt(txtid)
            if txtid == "135" then
              if CltVersion == 5892 or CltVersion == 5893 then
                return "\230\155\180\230\150\176\232\135\179\227\128\1440.23.6\227\128\145\231\137\136\230\156\172\229\176\134\228\188\154\229\164\167\229\164\167\230\143\144\229\141\135\232\129\148\230\156\186\230\136\144\229\138\159\231\142\135"
              elseif CltVersion == 5894 then
                return "\232\191\158\230\142\165\227\128\1440.23.6\227\128\145\231\137\136\230\156\172\231\154\132\230\136\191\233\151\180\229\176\134\228\188\154\229\164\167\229\164\167\230\143\144\229\141\135\232\129\148\230\156\186\230\136\144\229\138\159\231\142\135"
              else
                return GetS("135")
              end
            else
              return GetS(txtid)
            end
          end
          
          function _G.RSConnectLost(cause)
            if cause == 3 then
              ShowGameTips(GetS(4985), 3)
            else
              getglobal("RSConnectLostFrameADTips"):Hide()
              getglobal("RSConnectLostFrameWatchADBtn"):Hide()
              getglobal("RSConnectLostFrameConfirmBtn"):SetPoint("bottom", "RSConnectLostFrameChenDi", "bottom", 0, -16)
              if not getglobal("RSConnectLostFrame"):IsShown() then
                local text = ""
                if cause == 0 then
                  text = GetS("134")
                elseif cause == 1 then
                  text = gettxt("135")
                  t_ad_data.onlineRoomFailNum = t_ad_data.onlineRoomFailNum + 1
                  if t_ad_data.canShow(6) then
                    getglobal("RSConnectLostFrameADTips"):Show()
                    getglobal("RSConnectLostFrameWatchADBtn"):Show()
                    getglobal("RSConnectLostFrameConfirmBtn"):SetPoint("bottom", "RSConnectLostFrameChenDi", "bottom", -125, -16)
                    StatisticsAD("show", 6)
                    if AccountManager.ad_show then
                      AccountManager:ad_show(6)
                    end
                  end
                elseif cause == 2 then
                  text = GetS("136")
                elseif cause == 4 then
                  text = GetS("566")
                elseif cause == 99 then
                  text = GetS("137")
                else
                  text = gettxt("135") .. "(" .. tostring(cause) .. ")"
                end
                if RecordPkgMgr ~= nil then
                  if not IsCustomGameEnd and GetRecordPkgManager():isRecordPlaying() == false then
                    getglobal("RSConnectLostFrameDesc"):SetText(text, 98, 65, 48)
                    getglobal("RSConnectLostFrame"):SetClientUserData(0, cause)
                    getglobal("RSConnectLostFrame"):Show()
                  end
                elseif not IsCustomGameEnd then
                  getglobal("RSConnectLostFrameDesc"):SetText(text, 98, 65, 48)
                  getglobal("RSConnectLostFrame"):SetClientUserData(0, cause)
                  getglobal("RSConnectLostFrame"):Show()
                end
              end
            end
          end
        end
        
        local function url_encode(s)
          s = string.gsub(s, "([^%w%.%- ])", function(c)
            return string.format("%%%02X", string.byte(c))
          end)
          return string.gsub(s, " ", "+")
        end
        
        local function url_decode(s)
          s = string.gsub(s, "%%(%x%x)", function(h)
            return string.char(tonumber(h, 16))
          end)
          return s
        end
        
        if CltVersion <= 5894 and CreateFriendRequest and RoomInteractiveData and RespInviteFriendJoinRoom_UIHandle and RespInviteFriendJoinRoom then
          print("\233\135\141\230\150\176\229\134\153 \232\191\153\228\184\170\229\135\189\230\149\176 _G.ReqInviteFriendJoinRoom ")
          
          function _G.ReqInviteFriendJoinRoom(frientUin, uiName)
            Log("=========== ReqInviteFriendJoinRoom")
            local src_uin = AccountManager:getUin()
            local text = GetS(1197, AccountManager:getNickName(), ClientCurGame:getHostUin())
            local t_extendData = {}
            t_extendData.InviterName = AccountManager:getNickName()
            t_extendData.RoomName = RoomInteractiveData.curRoomName
            t_extendData.RoomUin = ClientCurGame:getHostUin()
            t_extendData.PlayerNum = ClientCurGame:getNumPlayerBriefInfo() + 1
            t_extendData.PlayerMaxNum = ClientCurGame:getMaxPlayerNum()
            t_extendData.RoomVer = GetClientInfo():GetClientVersion()
            t_extendData.Password = RoomInteractiveData.curRoomPW
            t_extendData.Type = "InviteJoinRoom"
            local jsonStr = JSON:encode(t_extendData)
            local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
            local encode_jsonStr = url_encode(base64_encode_jsonStr)
            local url = CreateFriendRequest("/server/friend"):addparam("cmd", "send_chat_msg"):addparam("des_uin", frientUin):addparam("extend_data", encode_jsonStr):addparam("msg", text, true):addparam("src_uin", AccountManager:getUin()):finish()
            local data = {
              des_uin = frientUin,
              _callback = RespInviteFriendJoinRoom_UIHandle,
              _userdata = uiName
            }
            getglobal("LoadLoopFrame"):Show()
            ns_http.func.rpc_string_raw(url, RespInviteFriendJoinRoom, data)
          end
        end
        if CltVersion <= 5894 and GetFriendDataByUin then
          function _G.InviteJoinRoomMsgHandle(msgUI, msgData)
            Log("InviteJoinRoomMsgHandle")
            
            print("=============== kekeke InviteJoinRoomMsgHandle", msgUI:GetName(), msgData)
            local ret = true
            local analyzeStr = "ShareMap,wid="
            local msgUIName = msgUI:GetName()
            local joinRoomUI = getglobal(msgUIName .. "InviteJoinRoom")
            local headName = msgUIName .. "HeadBkg"
            local textUi = getglobal(msgUIName .. "Text")
            if msgData.extend_data then
              local url_decode_jsonStr = url_decode(msgData.extend_data)
              local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
              local t_extend = JSON:decode(base64_decode_jsonStr)
              print("kekeke InviteJoinRoomMsgHandle t_extend", t_extend)
              if t_extend and t_extend.Type == "InviteJoinRoom" then
                joinRoomUI:Show()
                getglobal(msgUIName .. "ArrowLeft"):Hide()
                getglobal(msgUIName .. "ArrowRight"):Hide()
                getglobal(msgUIName .. "Bkg"):Hide()
                textUi:SetText("", 144, 101, 63)
                if msgData.uin == AccountManager:getUin() then
                  joinRoomUI:SetPoint("topright", msgUIName .. "HeadBkg", "topleft", -20, -5)
                else
                  joinRoomUI:SetPoint("topleft", msgUIName .. "HeadBkg", "topright", 20, -5)
                end
                local fridData = GetFriendDataByUin(msgData.uin)
                if fridData then
                  getglobal(joinRoomUI:GetName() .. "Title"):SetText(GetS(1198, fridData.name))
                end
                getglobal(joinRoomUI:GetName() .. "RoomName"):SetText(GetS(1199, t_extend.RoomName))
                getglobal(joinRoomUI:GetName() .. "RoomUin"):SetText(GetS(1200, t_extend.RoomUin))
                local verText = GetS(1202)
                local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
                local roomVer = math.floor(t_extend.RoomVer / 256)
                if myVer ~= roomVer then
                  verText = verText .. "#cEE5012" .. GetClientInfo():clientVersionToStr(t_extend.RoomVer) .. "#n"
                else
                  verText = verText .. "#c268F2E" .. GetClientInfo():clientVersionToStr(t_extend.RoomVer) .. "#n"
                end
                getglobal(joinRoomUI:GetName() .. "RoomVer"):SetText(verText)
                local playerNumText = t_extend.PlayerNum .. "/" .. t_extend.PlayerMaxNum
                getglobal(joinRoomUI:GetName() .. "PlayerNum"):SetText(GetS(1201, playerNumText))
                getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(0, t_extend.RoomUin)
                getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(1, t_extend.RoomVer)
                getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientString(t_extend.Password)
              else
                ret = false
                joinRoomUI:Hide()
                getglobal(msgUIName .. "Bkg"):Show()
              end
            else
              ret = false
              joinRoomUI:Hide()
              getglobal(msgUIName .. "Bkg"):Show()
            end
            return ret
          end
        end
        if 6144 <= CltVersion and CltVersion <= 6148 then
          function _G.BuySkin(type)
            local ctx = GetUIContextOfStore()
            
            local CurSelectStoreSkinIndex = ctx.CurSelectStoreSkinIndex
            local t_CanShowSkinDef = ctx.t_CanShowSkinDef
            local skinDef = GetCanShowSkinDef(CurSelectStoreSkinIndex)
            local skinModel = t_CanShowSkinDef[CurSelectStoreSkinIndex].ID
            if skinDef ~= nil then
              local needNum = skinDef.Price[type]
              local costType = skinDef.MoneyType[type]
              local costId = skinDef.ItemID[type]
              local days = skinDef.UseDays[type]
              local hasNum = 0
              local tips = ""
              if type == 0 then
                tips = days .. GetS(3118)
              elseif type == 1 then
                tips = days .. GetS(3118)
              elseif type == 2 then
                tips = GetS(611)
              end
              if costType == 1 or costType == 3 or costType == 5 then
                hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
              elseif costType == 2 then
                hasNum = AccountManager:getAccountData():getMiniCoin()
              elseif costType == 4 then
                if not IsMiniBeanEnough(needNum) then
                  return
                end
                hasNum = AccountManager:getAccountData():getMiniBean()
              end
              if needNum <= hasNum then
                local costName
                if costType == 1 or costType == 3 or costType == 5 then
                  local itemDef = DefMgr:getItemDef(costId)
                  if itemDef == nil then
                    return
                  end
                  costName = itemDef.Name
                  costId = itemDef.ID
                elseif costType == 2 then
                  costName = GetS(74)
                  costId = 10002
                elseif costType == 4 then
                  costName = GetS(372)
                  costId = 10000
                end
                local skinName = t_CanShowSkinDef[CurSelectStoreSkinIndex].Name .. "(" .. tips .. ")"
                local text = GetS(3801, costName, needNum, skinName)
                StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, costId)
                GetInst("UGCCommon"):DispatchStoreMsgBoxData(0, type)
                GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\231\161\174\232\174\164\232\180\173\228\185\176\231\154\174\232\130\164")
              elseif costType == 2 then
                local lackMiniNum = needNum - hasNum
                local cost, buyNum = GetPayRealCost(lackMiniNum)
                local text = GetS(453, cost, buyNum)
                StoreMsgBox(6, text, GetS(456), -1, lackMiniNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
              elseif costType == 3 then
                local lackMiniNum = needNum - hasNum
                local text = skinDef.BuyTips
                local boxType = 8
                if skinDef.BuyTipsType == 2 then
                  boxType = 9
                end
                StoreMsgBox(boxType, text, GetS(609), costId, lackMiniNum, needNum)
                GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\233\129\147\229\133\183\228\184\141\232\182\179\229\137\141\229\190\128\229\174\182\229\155\173\232\142\183\229\143\150")
              end
            end
          end
        end
        if 6656 <= CltVersion and CltVersion < 6912 then
          function _G.CheckBottomCommunityShow()
            Log("call CheckBottomCommunityShow")
            
            if ns_version and ns_version.btn and ns_version.btn.community == 1 then
              local apiId = GetClientInfo():GetAppId()
              if apiId == 999 or 100 < apiId and apiId < 200 or 300 < apiId and apiId < 400 then
                if ns_version.shequ and ns_version.shequ.url_pc2 then
                  ns_version.shequ.url = ns_version.shequ.url_pc2
                else
                  Log("pc not open")
                  return
                end
              elseif ns_version.shequ and ns_version.shequ.url_mb2 then
                ns_version.shequ.url = ns_version.shequ.url_mb2
              else
                Log("mb not open")
                return
              end
              if not check_apiid_ver_conditions(ns_version.shequ) then
                Log("check_apiid_ver_conditions shequ not open")
                return
              end
              local s2, s2t = get_login_sign()
              if s2t and 10 < #s2t then
                if ShowMiniLobbyCommunityBtn then
                  ShowMiniLobbyCommunityBtn()
                else
                  getglobal("MiniLobbyFrameBottomCommunity"):Show()
                  getglobal("MiniLobbyFrameBottomCommunity"):SetPoint("right", "MiniLobbyFrameBottomShop", "left", 0, 0)
                end
              else
                Log("not login s2")
              end
            else
              Log("no community btn")
            end
          end
        end
        if CltVersion <= 6918 then
          for i = 1, 10 do
            local func = _G.OnOpenRoomFinish
            if func then
              break
            end
            threadpool:wait(0.1)
          end
          local func = _G.OnOpenRoomFinish
          if func then
            local bindings = {}
            local max = 100
            do
              local i = 1
              repeat
                local name, value = debug.getupvalue(func, i)
                if name then
                  bindings[name] = value
                end
                i = i + 1
                if max <= i then
                  break
                end
              until name == nil
            end
            local mCreateRoomVar = bindings.mCreateRoomVar
            if mCreateRoomVar then
              function _G.OnOpenRoomFinish()
                if mCreateRoomVar and mCreateRoomVar.Map and mCreateRoomVar.Map.CurChooseArchiveIdx and mCreateRoomVar.Map.CurChooseArchiveIdx <= 0 then
                  return
                end
                return func()
              end
            end
          end
        end
        if 10496 <= CltVersion then
          function _G.SetRoleInfo()
            if not ns_hotfix.checked_version2 then
              local download_, file_name_ = getLuaConfigFileInfo("version2")
              
              if file_name_ then
                local ret_table_ = safe_string2table(gFunc_getSmallFileTxt(file_name_, ns_http.sec))
                if ret_table_ and type(ret_table_) == "table" then
                  ns_hotfix.check_version2(ret_table_)
                end
              end
            end
            HeadCtrl:MiniwMainHead()
            local name = getglobal("MiniLobbyFrameTopRoleInfoName")
            if ReplaceFilterString and "function" == type(ReplaceFilterString) then
              name:SetText(AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. ReplaceFilterString(AccountManager:getNickName()), 53, 84, 84)
              Set7k7kVipIconBeforName(name, ReplaceFilterString(AccountManager:getNickName()), 53, 84, 84)
              G_VipNamePreFixEntrency(name, AccountManager:getUin(), ReplaceFilterString(AccountManager:getNickName()), {
                r = 53,
                g = 84,
                b = 84
              })
            else
              name:SetText(AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. AccountManager:getNickName(), 53, 84, 84)
              Set7k7kVipIconBeforName(name, AccountManager:getNickName(), 53, 84, 84)
              G_VipNamePreFixEntrency(name, AccountManager:getUin(), AccountManager:getNickName(), {
                r = 53,
                g = 84,
                b = 84
              })
            end
            getglobal("MiniLobbyFrameTopRoleInfoUin"):SetText(GetS(359) .. " " .. GetMyUin())
          end
        end
        if CltVersion == 7174 or CltVersion == 7173 then
          function _G.GetPlayer2Model()
            local skinModel = AccountManager:getRoleSkinModel()
            
            local model = AccountManager:getRoleModel()
            local myBool = true
            if getglobal("HomeChestFrame") and getglobal("HomeChestFrame"):IsShown() then
              myBool = false
            else
              myBool = true
            end
            local player = UIActorBodyManager:getRoleBody(model - 1, myBool)
            if 0 < skinModel then
              player = UIActorBodyManager:getSkinBody(skinModel, myBool)
            end
            local seatID = AccountManager:avatar_seat_current()
            if seatID and 0 < seatID then
              local code, uSeatInfo = AccountManager:avatar_seat_info(seatID)
              player = UIActorBodyManager:getAvatarBody(seatID, myBool)
              SetDefaultAvatarModel(player)
              for i = 1, 10 do
                if uSeatInfo and uSeatInfo.skin and uSeatInfo.skin[i] and (uSeatInfo.skin[i].cfg.ModelID <= 5 or uSeatInfo.skin[i].skin and uSeatInfo.skin[i].skin.ExpireTime and not PartIsExpire(uSeatInfo.skin[i].skin.ExpireTime)) then
                  if i == 2 then
                    player:exchangePartFace(uSeatInfo.skin[i].cfg.ModelID, uSeatInfo.skin[i].cfg.Part, true)
                  else
                    player:addAvatarPartModel(uSeatInfo.skin[i].cfg.ModelID, uSeatInfo.skin[i].cfg.Part)
                  end
                  if uSeatInfo.skin[i].skin.Data and uSeatInfo.skin[i].skin.Data.DyeInfo and 0 < #uSeatInfo.skin[i].skin.Data.DyeInfo then
                    for j = 1, #uSeatInfo.skin[i].skin.Data.DyeInfo do
                      local blockInfo = uSeatInfo.skin[i].skin.Data.DyeInfo[j]
                      if #uSeatInfo.skin[i].skin.Data.DyeInfo[j] == 4 then
                        player:alterAvatarPartColor(uSeatInfo.skin[i].skin.Data.DyeInfo[j][2], uSeatInfo.skin[i].skin.Data.DyeInfo[j][3], uSeatInfo.skin[i].skin.Data.DyeInfo[j][4], uSeatInfo.skin[i].cfg.Part, uSeatInfo.skin[i].cfg.ModelID, uSeatInfo.skin[i].skin.Data.DyeInfo[j][1])
                      end
                    end
                  end
                end
              end
              if uSeatInfo and uSeatInfo.scale then
                player:setScale(uSeatInfo.scale)
              end
            end
            return player
          end
        end
        if CltVersion < 7680 then
          function _G.UpdatePartServerInfo(modelID)
            if not GetAvatarPartID then
              return
            end
            if not g_AvatarPartInfo_Table then
              return
            end
            print("UpdatePartServerInfo", modelID)
            if modelID and type(modelID) == "number" and 0 < modelID then
              local partID = GetAvatarPartID(modelID)
              local partInfo = g_AvatarPartInfo_Table.Official.ServerInfo[partID].InfoList[modelID]
              if partInfo and partInfo.skin and partInfo.skin.ExpireTime then
                return
              end
              local partCfg = partInfo.cfg
              if partCfg then
                local tempInfo = {}
                table.insert(tempInfo, partCfg)
                local code, skin = AccountManager:avatar_skin_info_list(tempInfo)
                print("UpdatePartServerInfo", modelID, code, skin)
                if code == 0 then
                  g_AvatarPartInfo_Table.Official.DefaultInfo[modelID].IsNewest = true
                  if skin then
                    g_AvatarPartInfo_Table.Official.ServerInfo[partID].InfoList[modelID].skin = skin[1]
                  end
                end
              end
            elseif modelID and type(modelID) == "table" and 0 < #modelID then
              local partCfgTab = {}
              for k, v in pairs(modelID) do
                if 5 < v and v ~= 7 and g_AvatarPartInfo_Table.Official.DefaultInfo[v] then
                  table.insert(partCfgTab, g_AvatarPartInfo_Table.Official.DefaultInfo[v])
                end
              end
              if partCfgTab and 0 < #partCfgTab then
                local code, skinTab = AccountManager:avatar_skin_info_list(partCfgTab)
                if code == 0 then
                  for k, v in pairs(skinTab) do
                    g_AvatarPartInfo_Table.Official.DefaultInfo[v.ModelID].IsNewest = true
                    g_AvatarPartInfo_Table.Official.ServerInfo[v.Part].InfoList[v.ModelID].skin = v
                  end
                end
              end
            elseif modelID and modelID == "all" then
              if g_AvatarPartInfo_Table.IsAllNewest then
                return
              end
              local partCfgTab = {}
              for k, v in pairs(g_AvatarPartInfo_Table.Official.DefaultInfo) do
                if 5 < v.ModelID and v.ModelID ~= 7 and not g_AvatarPartInfo_Table.Official.DefaultInfo[v.ModelID].IsNewest then
                  table.insert(partCfgTab, v)
                end
              end
              local code, skinTab = AccountManager:avatar_skin_info_list(partCfgTab)
              if code == 0 then
                for k, v in pairs(skinTab) do
                  g_AvatarPartInfo_Table.Official.DefaultInfo[v.ModelID].IsNewest = true
                  g_AvatarPartInfo_Table.Official.ServerInfo[v.Part].InfoList[v.ModelID].skin = v
                end
                g_AvatarPartInfo_Table.IsAllNewest = true
              end
            end
          end
        end
        if not (6912 <= CltVersion) or CltVersion < 7680 then
        end
        local CltVersion = LuaInterface:getCltVersion()
        if 7680 <= CltVersion and CltVersion < 7936 then
          local SetAccountLoginFrame_Save = _G.SetAccountLoginFrame
          local ActivateAccountType = 1
          local ActivateAccountCode = ""
          
          function _G.SetAccountLoginFrame(type, uin, code)
            ActivateAccountType = type
            ActivateAccountCode = code
            return SetAccountLoginFrame_Save(type, uin, code)
          end
          
          local auth_set_save = AccountManager.auth_set
          
          function AccountManager:auth_set(list)
            if ActivateAccountType == 1 then
              ActivateAccountCode = ""
            end
            print("AccountManager.auth_set , hotfix ", ActivateAccountType, ActivateAccountCode)
            if ActivateAccountType == 2 then
              local question1 = getglobal("ActivateAccountFrameQ1Content"):GetText()
              local question2 = getglobal("ActivateAccountFrameQ2Content"):GetText()
              local question1ID = 0
              local question2ID = 0
              question1ID = questionID_switch(question1)
              question2ID = questionID_switch(question2)
              local edit = getglobal("ActivateAccountFramePasswordEdit")
              local password = edit:GetText()
              local answer1 = getglobal("ActivateAccountFrameStrA1"):GetText()
              local answer2 = getglobal("ActivateAccountFrameStrA2"):GetText()
              local uin = tonumber(getglobal("ActivateAccountFrameMini"):GetText())
              uin = getLongUin(uin)
              print(uin, password, ActivateAccountCode, {
                {
                  1,
                  tostring(question1ID),
                  tostring(answer1)
                },
                {
                  2,
                  tostring(question2ID),
                  tostring(answer2)
                }
              })
              if question1ID ~= 0 and question2ID ~= 0 then
                return AccountManager:bindAccount(uin, password, ActivateAccountCode, {
                  {
                    1,
                    tostring(question1ID),
                    tostring(answer1)
                  },
                  {
                    2,
                    tostring(question2ID),
                    tostring(answer2)
                  }
                })
              else
                return AccountManager:bindAccount(uin, password, ActivateAccountCode)
              end
            else
              return auth_set_save(self, list)
            end
          end
        end
        if 7680 <= CltVersion and CltVersion < 7936 then
          local NewStoreFrame_SkinUseHandle_Save = _G.NewStoreFrame_SkinUseHandle
          
          function _G.NewStoreFrame_SkinUseHandle(bIsUsed, skinDef)
            Log("NewStoreFrame_SkinUseHandle:")
            local skinModel = skinDef.ID
            if bIsUsed then
              if AccountManager:useRoleSkinModel(0) then
                if ClientCurGame:isInGame() then
                  local model = AccountManager:getRoleModel()
                  local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), 0)
                  CurMainPlayer:changePlayerModel(index)
                  CurMainPlayer:setActorSkin(1, index, "")
                end
                ShowGameTips(GetS(614), 3)
              end
            else
              local roleModel = AccountManager:getRoleModel()
              if AccountManager:useRoleSkinModel(skinModel) then
                if ClientCurGame:isInGame() then
                  local index = CurMainPlayer:composePlayerIndex(roleModel, AccountManager:getAccountData():getGenuisLv(roleModel), skinModel)
                  CurMainPlayer:changePlayerModel(index)
                  CurMainPlayer:setActorSkin(1, index, "")
                end
                ShowGameTips(GetS(615, skinDef.Name), 3)
              else
                ShowGameTips(GetS(3865), 3)
              end
            end
            NewStoreFrame_ReSetAllHead()
          end
        end
      end
    end
    return self
  end,
  add = function(self, uiname)
    print("uiname = ", uiname)
    local ui = self[uiname]
    if ui then
      ui:destroy()
    end
    local cls = class[uiname]
    assert(cls)
    local ins = cls.new()
    
    function ins.get_root()
      return self
    end
    
    ins.valid = true
    self[uiname] = ins
    ins:Clear()
    ins:OnInit()
    ins:OnRefresh()
    threadpool:work(function()
      ins:OnLoop()
    end)
    return ins
  end,
  rm = function(self, uiname)
    local ui = self[uiname]
    ui:destroy()
  end,
  get = function(self, uiname)
    if self[uiname] then
      return self[uiname]
    end
    return self:add(uiname)
  end,
  destroy = function(self)
    print("destroy uiroot")
    for k, v in pairs(self) do
      if type(v) == "table" and v.isui then
        v:destroy()
      end
    end
  end,
  show = function(self, uiname)
    local ui = self:get(uiname)
    if not ui then
      if class[uiname] then
        ui = self:add(uiname)
      else
        local frame = getglobal(uiname)
        frame:Show()
        return
      end
    end
    if ui then
      ui:Show()
      return self
    end
  end,
  hide = function(self, uiname)
    local ui = self:get(uiname)
    if ui then
      ui:Hide()
      return self
    else
      local frame = getglobal(uiname)
      if frame then
        frame:Hide()
      end
    end
  end
})
class.define("DummyUI", {
  name = nil,
  constructor = function(self, name)
    self.name = name
  end,
  Hide = function(self)
    print("Hide", name, debug.traceback())
  end,
  Show = function(self)
    print("Show ", name, debug.traceback())
  end,
  IsShownSelf = function(self)
    return false
  end,
  IsShown = function(self)
    return false
  end
})
