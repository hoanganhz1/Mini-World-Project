local NetAnalyseMgr = SandboxClass:Class("NetAnalyseMgr")

function NetAnalyseMgr:constructor()
  self.types = {}
  self.types.NetAnalyzeLogin = 1
  self.types.NetAnalyzeAll = 2
  self.types.NetAnalyzeMission = 3
  self.types.NetAnalyzeGuidance = 4
  self.types.NetAnalyzeConfig = 5
  self.types.NetAnalyzeCloudServer = 6
  self.types.NetAnalyzeMiniCoin = 7
  self.types.NetAnalyzeMap = 8
  self.types.NetAnalyzeJoinRoom = 9
  self.types.NetAnalyzeGetSkin = 10
  self.types.NetAnalyzeGetAvatar = 11
  self.types.NetAnalyzeOnlineTime = 12
  self.types.NetAnalyzeLoginFail = 13
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeLogin")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeLogin", function(context)
    self:analyse("NetAnalyzeLogin")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeAll")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeAll", function(context)
    self:analyse("NetAnalyzeAll")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeMission")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeMission", function(context)
    self:analyse("NetAnalyzeMission")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeGuidance")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeGuidance", function(context)
    self:analyse("NetAnalyzeGuidance")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeConfig")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeConfig", function(context)
    self:analyse("NetAnalyzeConfig")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeCloudServer")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeCloudServer", function(context)
    self:analyse("NetAnalyzeCloudServer")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeMiniCoin")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeMiniCoin", function(context)
    self:analyse("NetAnalyzeMiniCoin")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeMap")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeMap", function(context)
    self:analyse("NetAnalyzeMap")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeJoinRoom")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeJoinRoom", function(context)
    self:analyse("NetAnalyzeJoinRoom")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeGetSkin")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeGetSkin", function(context)
    self:analyse("NetAnalyzeGetSkin")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeGetAvatar")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeGetAvatar", function(context)
    self:analyse("NetAnalyzeGetAvatar")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeOnlineTime")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeOnlineTime", function(context)
    self:analyse("NetAnalyzeOnlineTime")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "NetAnalyzeLoginFail")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "NetAnalyzeLoginFail", function(context)
    self:analyse("NetAnalyzeLoginFail")
  end)
  self:NetTimeTick()
end

function NetAnalyseMgr:NetTimeTick()
  threadpool:work(function()
    threadpool:wait(3600)
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeOnlineTime", MNSandbox.SandboxContext())
  end)
end

local isNetAnalyzeRun = false

function NetAnalyseMgr:analyse(type)
  if self.types[type] == self.types.NetAnalyzeLogin or self.types[type] == self.types.NetAnalyzeAll then
    if isNetAnalyzeRun then
      ShowGameTipsWithoutFilter(GetS(50333))
      return
    end
    MessageBox(5, GetS(50332), function(btn)
      if btn == "left" then
        if self.types[type] == self.types.NetAnalyzeLogin then
          NetAnalyze:startAnalyze(NetAnalyze.Login)
          standReportEvent("10000", "tech_login_page", "ping_test", "active")
          g_ASLog("10000_tech_login_page_ping_test_active")
        else
          NetAnalyze:startAnalyze(NetAnalyze.All)
        end
        local test_waiting_duration = os.time()
        isNetAnalyzeRun = true
        local progress = 0
        
        function netAnalyzeProGress()
          threadpool:work(function()
            while isNetAnalyzeRun do
              threadpool:wait(0)
              local net_progress = NetAnalyze:progress()
              if net_progress > progress then
                progress = progress + 1
              end
              if self.types[type] == self.types.NetAnalyzeLogin then
                local homePageCtrl = GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain")
                if homePageCtrl then
                  local str = "" .. progress .. "%"
                  homePageCtrl:updateNetAnalyzeProgress(str)
                end
              else
                local btnName = getglobal("GameSetFrameOtherLayersScrollNetworkDiagnoseName")
                if btnName and btnName:IsShown() then
                  local str = GetS(6570) .. "(" .. progress .. "%)"
                  btnName:SetText(str)
                end
              end
              if progress == 100 then
                isNetAnalyzeRun = false
                if self.types[type] == self.types.NetAnalyzeLogin then
                  local result = NetAnalyze:result()
                  local network_status = 1
                  local msg = GetS(50331) .. "!\n"
                  if result == 0 then
                    msg = msg + GetS(50334)
                    network_status = 1
                  elseif result == 1 then
                    msg = msg + GetS(50335)
                    network_status = 2
                  elseif result == 2 then
                    msg = msg + GetS(50336)
                    network_status = 3
                  elseif result == 3 then
                    msg = msg + GetS(50337)
                    network_status = 4
                  end
                  if self.types[type] == self.types.NetAnalyzeLogin then
                    local param = {
                      sec_dur = os.time() - test_waiting_duration,
                      test_result = network_status
                    }
                    standReportEvent("10000", "tech_login_page", "ping_test", "success", {standby1 = param})
                    g_ASLog("10000_tech_login_page_ping_test_success param=", param)
                  end
                  MessageBox(4, msg, function(btn)
                  end)
                elseif self.types[type] == self.types.NetAnalyzeAll then
                  local result = NetAnalyze:result()
                  local network_status = 1
                  local msg = GetS(50331) .. "!\n"
                  if result == 0 then
                    msg = msg + GetS(50334)
                    network_status = 1
                  elseif result == 1 then
                    msg = msg + GetS(50335)
                    network_status = 2
                  elseif result == 2 then
                    msg = msg + GetS(50336)
                    network_status = 3
                  elseif result == 3 then
                    msg = msg + GetS(50337)
                    network_status = 4
                  end
                  MessageBox(4, msg, function(btn)
                  end)
                end
              end
            end
          end)
        end
        
        netAnalyzeProGress()
      else
        Log("press right")
      end
    end)
  else
    if isNetAnalyzeRun then
      return
    end
    
    function netAnalyzeProGress()
      NetAnalyze:startAnalyze(NetAnalyze.All)
      local progress = 0
      local test_waiting_duration = os.time()
      isNetAnalyzeRun = true
      threadpool:work(function()
        while isNetAnalyzeRun do
          threadpool:wait(0)
          local net_progress = NetAnalyze:progress()
          if net_progress > progress then
            progress = progress + 1
          end
          local btnName = getglobal("GameSetFrameOtherLayersScrollNetworkDiagnoseName")
          if btnName and btnName:IsShown() then
            local str = GetS(6570) .. "(" .. progress .. "%)"
            btnName:SetText(str)
          end
          if progress == 100 then
            isNetAnalyzeRun = false
            print("netAnalyzeProGressDone:" .. type)
          end
        end
      end)
    end
    
    netAnalyzeProGress()
  end
end

function NetAnalyseMgr:destroy()
end

_G.LoginDemo = SandboxClass.NetAnalyseMgr:new()
