local TestCaseBase = Class("TestCaseBase")

function TestCaseBase:Init(param)
  self.unitTestManager = param.unitTestManager
  if param.tools then
    for key, value in pairs(param.tools) do
      self[key] = value
    end
  end
  self.isSuccess = true
end

function TestCaseBase:CancelAutoNext()
  self.unitTestManager:CancelAutoNext()
end

function TestCaseBase:Next()
  self.unitTestManager:Next()
end

function TestCaseBase:Log(...)
  self.unitTestManager:Log(...)
end

function TestCaseBase:SetIsSuccess(isSuccess)
  self.isSuccess = isSuccess
end

function TestCaseBase:GetIsSuccess()
  return self.isSuccess
end

function TestCaseBase:SetIsSuccessEx(isSuccess)
  if not self.isSuccess then
    return
  end
  self.isSuccess = isSuccess
end

function TestCaseBase:OnStart()
end

function TestCaseBase:OnFinish()
end
