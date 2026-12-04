if not SandboxClass then
  assert(false)
  return
end
local GameLoadingSystem = SandboxClass:Class("GameLoadingSystem")

function GameLoadingSystem:constructor()
end

function GameLoadingSystem:destructor()
end

_G.GameLoadingSystem = SandboxClass.GameLoadingSystem:new()

function UpdateSystemLoading(dt)
  if _G.GameLoadingSystem then
    _G.GameLoadingSystem:UpdateLoading()
  end
end

function ServerModMgrInit()
  if _G.GameLoadingSystem then
    _G.GameLoadingSystem:UgcInit()
  end
end

function GameLoadingSystem:UpdateLoading()
  if not ClientGameMgr then
    return
  end
  local m_LoadingGame = ClientGameMgr:getLoadingGame()
  local m_CurGame = ClientGameMgr:getCurGame()
  if not PlatformUtility:isPureServer() then
    if m_LoadingGame == nil then
      return
    end
    local loadstatus = self:updateLoadForGame(m_LoadingGame)
    if loadstatus == 0 then
      return
    elseif loadstatus < 0 then
      GetClientInfo():setRenderCamera(nil)
      GetClientInfo():setRenderContent(nil)
      m_LoadingGame:unload()
      ClientGameMgr:removeGame(m_LoadingGame)
      ClientGameMgr:setLoadingGame(nil)
      m_LoadingGame = nil
      if GameEventQue then
        GameEventQue:postLoadProgress(1000, -1)
      end
      if m_CurGame then
        m_CurGame:reloadScene()
      end
      return
    end
    if m_CurGame then
      gFunc_setUserTypePointer("ClientCurGame", m_CurGame:getTypeName(), nil)
      if UploadClientInfoToCloudServer then
        UploadClientInfoToCloudServer(1)
      end
      ClientGameMgr:clearCurGame()
    end
    m_CurGame = m_LoadingGame
    ClientGameMgr:setCurGame(m_LoadingGame)
    if m_CurGame:isInGame() then
      GetClientInfo():setSandboxEngineState(GAME_IN_GAME)
    else
      GetClientInfo():setSandboxEngineState(GAME_WAITING)
    end
  else
    if m_LoadingGame == nil then
      return
    elseif m_CurGame then
      gFunc_setUserTypePointer("ClientCurGame", m_CurGame:getTypeName(), nil)
      if UploadClientInfoToCloudServer then
        UploadClientInfoToCloudServer(1)
      end
      ClientGameMgr:clearCurGame()
    end
    if not IsServerConfigOk() then
      print("server config it not ok")
      return
    end
    m_CurGame = m_LoadingGame
    ClientGameMgr:setCurGame(m_LoadingGame)
    m_CurGame:updateLoad()
    m_CurGame:updateLoad()
    InitBreedingItem()
    InitMobGrowTime()
    InitMobLoveTime()
  end
  m_LoadingGame = nil
  ClientGameMgr:setLoadingGame(nil)
  ClientGameMgr:RegisterInputHandler()
  local m_ReloadGameType = ClientGameMgr:getReloadGameType()
  if m_CurGame then
    gFunc_setUserTypePointer("ClientCurGame", m_CurGame:getTypeName(), m_CurGame)
    m_CurGame:applayGameSetData()
    Log("updateLoadingGame applayGameSetData")
    if ResetHomelandMapParam then
      ResetHomelandMapParam()
    end
    local funcname = m_CurGame:getName() .. "_Enter"
    m_CurGame:beginGame()
    Log("updateLoadingGame beginGame end")
    m_CurGame:setHasBegan(true)
    ClientGameMgr:CheckWindowLostFocus()
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):ClearHistory()
    end
    if m_ReloadGameType == NO_RELOAD or m_CurGame:getTypeName() ~= "MainMenuStage" then
      local funcname = m_CurGame:getName() .. "_Enter"
      gFunc_callLuaFunction(funcname, "")
    end
    if m_ReloadGameType ~= NO_RELOAD and m_CurGame:getName() == "MainMenuStage" then
      if m_ReloadGameType == MULTI_RELOAD then
        if AccountManager:getMultiPlayer() == GAME_NET_MP_GAME_CLIENT then
          AccountManager:setCurWorldId(0)
        end
        ClientGameMgr:gotoGame("MPSurviveGame", m_ReloadGameType)
      elseif m_ReloadGameType == SINGLE_RELOAD then
        local desc = AccountManager:getCurWorldDesc()
        if desc and desc.editorSceneSwitch and desc.editorSceneSwitch == 1 then
          UGCRuntime:GetInst():checkAndGotoGame("SurviveGame", m_ReloadGameType)
        else
          ClientGameMgr:gotoGame("SurviveGame", m_ReloadGameType)
        end
      end
    end
  end
end

local loadingTime
GameLoadingSystem.Cfg_Loading_Flag = false

function GameLoadingSystem:updateLoadForGame(game)
  if not game then
    return -1
  end
  if game:getTypeName() == "MainMenuStage" then
    game = tolua.cast(game, "MainMenuStage")
    local m_LoadCounter = game:getLoadStepCounter()
    if m_LoadCounter then
      if isEducationalVersion and MCodeManager then
        MCodeManager:processLoading({
          type = "initLite",
          process = m_LoadCounter:getProgress()
        })
      end
      if m_LoadCounter:getProgress() == 100 then
        MiniLogWarning("LoadStage_Done", CommonUtil:getSystemTick() - loadingTime)
        if not self.Cfg_Loading_Flag then
          self.Cfg_Loading_Flag = true
          LoginManager:StartCfgDownload()
        end
        return 1
      else
        self:updateLoadForMainMenuStageNew(m_LoadCounter)
        if m_LoadCounter:getProgress() >= 100 then
          GameEventQue:postLoadProgress(1000, -2)
          StatisticsTools:StatisticsGameLoadAction(SAID_GAMELOAD4)
        else
          GameEventQue:postLoadProgress(1000, m_LoadCounter:getProgress())
        end
        return 0
      end
    end
  end
  return game:updateLoad()
end

local allloadfinish
local stage_1_step_count = 94
local stage_2_step_count = 1

function GameLoadingSystem:SetStep(loadcounter)
  loadcounter:step()
  stage_1_step_count = stage_1_step_count - 1
  return stage_1_step_count
end

function GameLoadingSystem:updateLoadForMainMenuStageNew(loadcounter)
  if loadcounter:getStage() == 0 then
    local stagecounter = loadcounter:step()
    if stagecounter == 1 then
      loadingTime = CommonUtil:getSystemTick()
    end
    if loadcounter:stageCompleted() then
      loadcounter:gotoStage(1, stage_1_step_count, stage_1_step_count)
    end
  elseif loadcounter:getStage() == 1 then
    if allloadfinish == nil then
      MiniLogWarning("Stage 1-1")
      allloadfinish = false
      threadpool:work(function()
        self:SetStep(loadcounter)
        pcall(gFunc_LogTimeStamp, "Preload first lua Start")
        local startTime = CommonUtil:getSystemTick()
        g_LuaPreLoadMgr:InitLuaPathList()
        print("loading stage1 InitLuaPathList", CommonUtil:getSystemTick() - startTime)
        startTime = CommonUtil:getSystemTick()
        GetInst("UIManager"):InitXmlPathList()
        print("loading stage1 InitXmlPathList", CommonUtil:getSystemTick() - startTime)
        startTime = CommonUtil:getSystemTick()
        if g_LoadDiffResMgr then
          g_LoadDiffResMgr:PreLoadFirstLuas()
        end
        print("loading stage1 PreLoadFirstLuas", CommonUtil:getSystemTick() - startTime)
        startTime = CommonUtil:getSystemTick()
        threadpool:wait(0)
        local extraCount = 9
        local lastCount = self:SetStep(loadcounter) - extraCount
        local t1 = CommonUtil:getSystemTick()
        local t2 = t1
        local loadinloading = g_LuaPreLoadMgr.LoadInLoadingLuas
        local loadingLen = #loadinloading
        local loadcount = 0
        local stepcount = 0
        local loadingStepIn = math.ceil(loadingLen / lastCount)
        print("loading stage1 LoadInLoadingLuas len", loadingLen, lastCount, loadingStepIn)
        local curStepIn = 0
        for i, luapath in ipairs(loadinloading) do
          g_LuaPreLoadMgr:LoadALuaFile(luapath)
          loadcount = loadcount + 1
          curStepIn = curStepIn + 1
          if 5 <= loadcount then
            loadcount = 0
            t2 = CommonUtil:getSystemTick()
            if 100 <= t2 - t1 then
              t1 = t2
              stepcount = stepcount + 1
              threadpool:wait(0)
            end
          end
          if loadingStepIn <= curStepIn then
            curStepIn = 0
            self:SetStep(loadcounter)
          end
        end
        print("loading stage1 LoadInLoadingLuas time", CommonUtil:getSystemTick() - startTime, curStepIn, stage_1_step_count)
        startTime = CommonUtil:getSystemTick()
        pcall(gFunc_LogTimeStamp, "Preload first lua End stepcount: " .. stepcount)
        threadpool:wait(0)
        self:SetStep(loadcounter)
        for i, uipath in ipairs(g_LuaPreLoadMgr.LoadInLoadingXmls) do
          GameUI:ParseUIInXml(uipath)
        end
        print("loading stage1 LoadInLoadingXmls", CommonUtil:getSystemTick() - startTime)
        startTime = CommonUtil:getSystemTick()
        threadpool:wait(0)
        self:SetStep(loadcounter)
        pcall(gFunc_LogTimeStamp, "BlockMaterialMgr init Start")
        BlockMaterialMgr:initStep(1)
        BlockMaterialMgr:initStep(2)
        threadpool:wait(0)
        self:SetStep(loadcounter)
        BlockMaterialMgr:initStep(4)
        pcall(gFunc_LogTimeStamp, "BlockMaterialMgr init end")
        threadpool:wait(0)
        self:SetStep(loadcounter)
        DefMgr:loadInLoading(1)
        DefMgr:loadInLoading(2)
        DefMgr:loadInLoading(3)
        DefMgr:loadInLoading(4)
        threadpool:wait(0)
        self:SetStep(loadcounter)
        DefMgr:loadInLoading(5)
        DefMgr:loadInLoading(6)
        DefMgr:loadInLoading(7)
        DefMgr:loadInLoading(8)
        threadpool:wait(0)
        self:SetStep(loadcounter)
        DefMgr:loadInLoading(9)
        DefMgr:loadInLoading(10)
        DefMgr:loadInLoading(11)
        threadpool:wait(0)
        self:SetStep(loadcounter)
        GetClientApp():SomeInitAfterCsvLoad()
        threadpool:wait(0)
        self:SetStep(loadcounter)
        print("loading stage1 SomeInitAfterCsvLoad", CommonUtil:getSystemTick() - startTime)
        startTime = CommonUtil:getSystemTick()
        self:UgcInit()
        copyAvatarPkgFile()
        threadpool:wait(0)
        self:SetStep(loadcounter)
        print("loading stage1 copyAvatarPkgFile", CommonUtil:getSystemTick() - startTime)
        startTime = CommonUtil:getSystemTick()
        InitBreedingItem()
        InitMobGrowTime()
        InitMobLoveTime()
        print("loading stage1 InitBreedingItem", CommonUtil:getSystemTick() - startTime)
        startTime = CommonUtil:getSystemTick()
        allloadfinish = true
        self:SetStep(loadcounter)
        SandboxLua.eventDispatcher:Emit(nil, "MiniBase_EngineInit", MNSandbox.SandboxContext():SetData_Number("code", 0))
        MiniLogWarning("Stage 1-2")
      end)
    end
    if allloadfinish then
      local lastProg = stage_2_step_count
      if not loadcounter:stageCompleted() then
        lastProg = 100 - loadcounter:getProgress()
      end
      loadcounter:gotoStage(2, lastProg, lastProg)
      MiniLogWarning("Stage 1-3:" .. tostring(lastProg))
    end
  elseif loadcounter:getStage() == 2 then
    loadcounter:step()
    if self.loadLuafinish == nil then
      self.loadLuafinish = false
      MiniLogWarning("Stage 2-1")
      threadpool:work(function()
        threadpool:wait(0)
        pcall(gFunc_LogTimeStamp, "ModMgrInit Start")
        self:ModMgrInit()
        pcall(gFunc_LogTimeStamp, "Preload second lua Start")
        local t1 = CommonUtil:getSystemTick()
        local startTime = t1
        local t2 = t1
        local loadcount = 0
        local stepcount = 0
        local loadinloading = g_LuaPreLoadMgr.NeedToLoadLuas
        print("loading stage2 NeedToLoadLuas len", #loadinloading)
        for i, luapath in ipairs(loadinloading) do
          g_LuaPreLoadMgr:LoadALuaFile(luapath)
          loadcount = loadcount + 1
          if 5 <= loadcount then
            loadcount = 0
            t2 = CommonUtil:getSystemTick()
            if 100 <= t2 - t1 then
              t1 = t2
              stepcount = stepcount + 1
              threadpool:wait(0)
            end
          end
        end
        threadpool:wait(0)
        print("loading stage2 time", CommonUtil:getSystemTick() - startTime)
        startTime = CommonUtil:getSystemTick()
        pcall(gFunc_LogTimeStamp, "Preload second lua End stepcount:" .. stepcount)
        threadpool:wait(0)
        self.loadLuafinish = true
        local totalCount = #g_LuaPreLoadMgr.NeedToLoadLuas + #g_LuaPreLoadMgr.LoadInLoadingLuas
        pcall(gFunc_LogTimeStamp, "ModMgrInit End, load luacount " .. totalCount)
        MiniLogWarning("Stage 2-2")
      end)
    end
  end
end

function GameLoadingSystem:ModMgrInit()
  if self.isModMgrInit then
    return
  end
  self.isModMgrInit = true
  print("GameLoadingSystem.ModMgrInit")
  _G.ModEditorMgr = SandboxClass.ModEditManager:new(ModEditorMgr)
  ModEditorMgr:load()
  ModFileMgr:checkInitialMod("data/mods")
  ModFileMgr:refreshAllModsPath("data/mods")
  _G.ModMgr = SandboxClass.ModManager:new(ModMgr)
  threadpool:delay(0.5, function()
    ModMgr:init()
  end)
end

function GameLoadingSystem:UgcInit()
  if self.isUgcInit then
    return
  end
  self.isUgcInit = true
  if not PlatformUtility:isPureServer() then
    GetInst("UGCCommon"):UgcInit()
  end
  self:ModMgrInit()
end
