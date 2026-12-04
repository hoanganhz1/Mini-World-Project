local UnitTestManager = Class("UnitTestManager")
local ISTEST = false
local instance

function UnitTestManager:GetInst()
  if instance == nil then
    instance = ClassList.UnitTestManager.instance()
  end
  return instance
end

function UnitTestManager:GetIsTest()
  if GetClientInfo():getApiId() == 999 and GetClientInfo():isPC() then
    return ISTEST
  else
    return false
  end
end

function UnitTestManager:InitFnv()
  setmetatable(self, {
    __index = function(t, k)
      local cmgr = UnitTestMgr:getSingleton()
      local f = cmgr and cmgr[k]
      if type(f) == "function" then
        return function(self, ...)
          return f(cmgr, ...)
        end
      end
    end
  })
end

function UnitTestManager:Init(param)
  if not ISTEST then
    return
  end
  self:InitFnv()
  self:LoadToc()
  self.isAutoNext = true
  self.caseList = {}
  self.nowTestIndex = 0
  self.logManager = ClassList.LogManager.new()
  self.logManager:Init()
  self:LoadTools()
end

function UnitTestManager:LoadTools()
  self.tools = {}
  for key, value in pairs(UnitTestConfig.tools) do
    self.tools[value] = ClassList[value].new()
  end
end

function UnitTestManager:Start()
  if not ISTEST then
    return
  end
  if UnitTestConfig.defind.isSpecialTest then
    self.caseList = UnitTestConfig.testCaseSpecial
  else
    self.caseList = UnitTestConfig.testCase
  end
  self.logs = {}
  self.logs.infos = {}
  self.logs.allSize = #self.caseList
  self.logs.failNum = 0
  self.logs.successNum = 0
  self.logs.failList = {}
  self.nowTestIndex = 0
  self.isAutoNext = true
  self:RunNextTestCase()
end

function UnitTestManager:RunNextTestCase()
  self.nowTestIndex = self.nowTestIndex + 1
  self.case = nil
  self.info = {}
  self.info.logs = {}
  if self.caseList and self.caseList[self.nowTestIndex] then
    self.caseName = self.caseList[self.nowTestIndex]
    local params = {}
    params.unitTestManager = self
    params.tools = self.tools
    self.case = ClassList[self.caseName].new(params)
    local status = xpcall(function()
      self.case:OnStart()
    end, function(msg)
      self:ErrorLog(debug.traceback(msg))
    end)
    if status == false then
      self.case:SetIsSuccess(false)
    end
    if self.isAutoNext then
      self:FinishCase()
      self:LogCaseInfo()
      self:RunNextTestCase()
    end
  else
    self:TestFinish()
  end
end

function UnitTestManager:SetIsSuccess(isSuccess)
  self.isSuccess = isSuccess
end

function UnitTestManager:CancelAutoNext()
  self.isAutoNext = false
end

function UnitTestManager:Next()
  self.isAutoNext = true
  if self.case then
    self:FinishCase()
    self:LogCaseInfo()
    self:RunNextTestCase()
  end
end

function UnitTestManager:FinishCase()
  self.case:OnFinish()
end

function UnitTestManager:LogCaseInfo()
  self.info.caseName = self.caseName
  self.info.isSuccess = self.case:GetIsSuccess()
  if self.info.isSuccess then
    self.logs.successNum = self.logs.successNum + 1
  else
    self.logs.failNum = self.logs.failNum + 1
    table.insert(self.logs.failList, self.caseName)
  end
  table.insert(self.logs.infos, self.info)
end

function UnitTestManager:ErrorLog(info)
  self:Log(info)
end

function UnitTestManager:Log(...)
  self.logManager:Log(self.caseName, ...)
  table.insert(self.info.logs, self.logManager:MakeStr({
    ...
  }))
end

function UnitTestManager:TestFinish()
  self.logs.runCaseNum = self.nowTestIndex - 1
  self.logManager:ExportReport(self.logs)
  ShowGameTips("\229\183\178\231\148\159\230\136\144\230\181\139\232\175\149\230\138\165\229\145\138", 3)
end

function UnitTestManager:LoadToc()
  LuaInterface:loadpackage("luascript/ugc/unittest/unittest_init.lua")
end
