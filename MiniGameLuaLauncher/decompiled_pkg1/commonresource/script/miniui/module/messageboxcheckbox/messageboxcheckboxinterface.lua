local MessageBoxCheckBoxInterface = Class("MessageBoxCheckBoxInterface")
local instance

function MessageBoxCheckBoxInterface:GetInst()
  if instance == nil then
    instance = ClassList.MessageBoxCheckBoxInterface.instance()
    instance:AfterInit()
  end
  return instance
end

function MessageBoxCheckBoxInterface:Init()
end

function MessageBoxCheckBoxInterface:AfterInit()
  self.cacheNextResource = "MessageBoxCheckBox"
end

function MessageBoxCheckBoxInterface:PopResourceName()
  local resourceName = self.cacheNextResource or "MessageBoxCheckBox"
  self.cacheNextResource = "MessageBoxCheckBox"
  return resourceName
end

function MessageBoxCheckBoxInterface:SetNextShowResourceType(typeIndex)
  if typeIndex == 1 then
    self.cacheNextResource = "MessageBoxCheckBoxA"
  else
    self.cacheNextResource = "MessageBoxCheckBox"
  end
end

function MessageBoxCheckBoxInterface:ShowBoxByParam(boxParam)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/c_hpm_common_big0"
  })
  GetInst("MiniUIManager"):OpenUI(self:PopResourceName(), "miniui/miniworld/MessageBox", "MessageBoxCheckBoxAutoGen", boxParam)
end

function MessageBoxCheckBoxInterface:OpenBoxWithTitle(title, content, sureTxt, cancelTxt, tipTxt, key, checkBoxFunc, sureFunc, cancelFunc)
  local boxParam = {
    haveTitle = true,
    title = title or GetS(4022),
    content = content,
    sureTxt = sureTxt or GetS(180),
    cancelTxt = cancelTxt or GetS(970),
    tipTxt = tipTxt or GetS(1001203),
    key = key,
    checkBoxFunc = checkBoxFunc,
    sureFunc = sureFunc,
    cancelFunc = cancelFunc
  }
  self:SetNextShowResourceType(1)
  self:ShowBoxByParam(boxParam)
end

function MessageBoxCheckBoxInterface:OpenCheckBox(content, sureTxt, cancelTxt, tipTxt, key, checkBoxFunc, sureFunc, cancelFunc)
  local boxParam = {
    haveTitle = false,
    content = content,
    sureTxt = sureTxt,
    cancelTxt = cancelTxt,
    tipTxt = tipTxt,
    checkBoxFunc = checkBoxFunc,
    sureFunc = sureFunc,
    cancelFunc = cancelFunc
  }
  self:SetNextShowResourceType(2)
  self:ShowBoxByParam(boxParam)
end
