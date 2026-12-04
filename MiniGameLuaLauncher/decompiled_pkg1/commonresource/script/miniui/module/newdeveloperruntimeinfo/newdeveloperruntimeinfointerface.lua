local NewDeveloperRuntimeInfoInterface = Class("NewDeveloperRuntimeInfoInterface")
local instance

function NewDeveloperRuntimeInfoInterface:GetInst()
  if instance == nil then
    instance = ClassList.NewDeveloperRuntimeInfoInterface.instance()
  end
  return instance
end

function NewDeveloperRuntimeInfoInterface:Init()
  self._isOpen = false
  self._callBack = nil
end

function NewDeveloperRuntimeInfoInterface:SwitchOpenStatus(isClose)
  if self._isOpen or isClose then
    self:CloseView()
  else
    self:OpenView()
  end
end

function NewDeveloperRuntimeInfoInterface:OpenView(params)
  if self._isOpen then
    GetInst("MiniUIManager"):ShowUI("NewDeveloperRuntimeInfoAutoGen")
    return
  end
  self._isOpen = true
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/DeveloperRuntimeInfo"
  })
  GetInst("MiniUIManager"):OpenUI("NewDeveloperRuntimeInfo", "miniui/miniworld/DeveloperRuntimeInfo", "NewDeveloperRuntimeInfoAutoGen", params)
end

function NewDeveloperRuntimeInfoInterface:CloseView()
  GetInst("MiniUIManager"):CloseUI("NewDeveloperRuntimeInfoAutoGen")
  self._isOpen = false
end

function NewDeveloperRuntimeInfoInterface:HideView()
  GetInst("MiniUIManager"):HideUI("NewDeveloperRuntimeInfoAutoGen")
end
