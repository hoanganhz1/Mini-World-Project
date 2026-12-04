local SceneEditorResourceUIHelp = ClassEx("SceneEditorResourceUIHelp")
local instance

function SceneEditorResourceUIHelp:GetInst()
  if instance == nil then
    instance = ClassList.SceneEditorResourceUIHelp.instance()
  end
  return instance
end

function SceneEditorResourceUIHelp:Init()
  self.eventFunc = {}
  self.msghandler = GetInst("SceneEditorMsgHandler")
  self.callFuncTab = self:MsgHandlerList()
  self.msghandler:regByEventTab(self.callFuncTab)
  self._selectType = SceneEditorResourceDef.itemSelectType.single
  self._page = 0
  self._firstClassify = 0
  self._resBackpackSelectedItemData = nil
  self._uiRecode = nil
  self._manageStatus = false
end

function SceneEditorResourceUIHelp:ClearUp()
  self.msghandler:unregByEventTab(self.callFuncTab)
  self._resBackpackSelectedItemData = nil
  self._manageStatus = false
end

function SceneEditorResourceUIHelp:LoadResourceData()
  GetInst("ResourceLibDataManager"):LoadData()
end

function SceneEditorResourceUIHelp:GetCurSelectType()
  return self._selectType
end

function SceneEditorResourceUIHelp:GetResBackpackSelectedItemData()
  return self._resBackpackSelectedItemData
end

function SceneEditorResourceUIHelp:SetManageModelStatus(isOpen)
  self._manageStatus = isOpen
end

function SceneEditorResourceUIHelp:GetManageModelStatus()
  return self._manageStatus
end

function SceneEditorResourceUIHelp:OpenManage(isOpen)
  self._manageStatus = isOpen
end

function SceneEditorResourceUIHelp:StartManage()
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() > 0 then
      ShowGameTips(GetS(300013), 3)
      return
    elseif worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      ShowGameTips(GetS(300015), 3)
      return
    end
  end
  if not self._manageStatus then
    self._manageStatus = true
    self.msghandler:dispatcher(SceneEditorResourceDef.event.open_manager_model)
  end
end

function SceneEditorResourceUIHelp:StopManage()
  if self._manageStatus then
    self._manageStatus = false
    self.msghandler:dispatcher(SceneEditorResourceDef.event.close_manager_model)
  end
end

function SceneEditorResourceUIHelp:SetPage(page)
  self._page = page
end

function SceneEditorResourceUIHelp:GetPage()
  return self._page
end

function SceneEditorResourceUIHelp:SetFirstClassify(classify)
  self._firstClassify = classify
end

function SceneEditorResourceUIHelp:GetFirstClassify()
  return self._firstClassify
end

function SceneEditorResourceUIHelp:GetFileSizeString(num)
  local num, kb = self:GetFileSizeMb(num)
  if num == nil then
    return GetS(4896) .. "M"
  else
    local str = kb and "kb" or "M"
    return num .. str
  end
end

function SceneEditorResourceUIHelp:GetFileSizeMb(num)
  if num == nil then
    return
  end
  local orignal = num
  local kb = false
  num = num / 1048576
  local ret = tonumber(string.format("%0.2f", num))
  if ret <= 0 then
    kb = true
    ret = self:GetFileSizeKb(orignal)
  end
  return ret, kb
end

function SceneEditorResourceUIHelp:GetFileSizeKb(num)
  if num == nil then
    return
  end
  num = num / 1024
  local ret = tonumber(string.format("%0.2f", num))
  if ret <= 0 then
    ret = tonumber(string.format("%0.2f", 0.01))
  end
  return ret
end

function SceneEditorResourceUIHelp:GetPluginStatusStrDef()
  return {
    [PluginPackageFlag.OFFICIAL] = GetS(33133),
    [PluginPackageFlag.LOCAL] = "",
    [PluginPackageFlag.UPLOADED] = GetS(33136),
    [PluginPackageFlag.PUBLISHED] = GetS(33137),
    [PluginPackageFlag.DOWNLOAD] = GetS(33138)
  }
end

function SceneEditorResourceUIHelp:IsSelfMotionUpload(resType, fileName)
  if resType ~= ANIMATION_TYPE or not fileName then
    return false
  end
  local motionData = ARMotionCapture:GetSingleMotionData(fileName)
  if not motionData then
    return false
  end
  local isViolations = ARMotionCapture:MotionIsViolations(motionData)
  if isViolations then
    return false
  end
  if motionData.AuthUin ~= AccountManager:getUin() then
    return false
  end
  for _, motion in pairs(motionData.Motion) do
    if motion.NeedUpload == true then
      return false
    end
  end
  return true
end

function SceneEditorResourceUIHelp:RecodeListHistory(data)
  self._uiRecode = data
end

function SceneEditorResourceUIHelp:GetListHistory()
  return self._uiRecode
end

function SceneEditorResourceUIHelp:MsgHandlerList()
  local switch = {
    [SceneEditorResourceDef.event.single_check_item] = function(eventName, param)
      self._resBackpackSelectedItemData = param.data
    end,
    [SceneEditorResourceDef.event.single_check_item_preview] = function(eventName, param)
      self._resBackpackSelectedItemData = param.data
    end
  }
  return switch
end
