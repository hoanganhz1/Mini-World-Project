local DeveloperSoundLibView = Class("DeveloperSoundLibView", ClassList.UIBaseView)

function DeveloperSoundLibView:Create(param)
  return ClassList.DeveloperSoundLibView.new(param)
end

function DeveloperSoundLibView:Init()
  print("DeveloperSoundLibView:Init:")
  self.curLibrary = nil
  self.curClassIndex = 1
  self.curItemIndex = 0
  self.curDownloadIndex = 0
  self.cellList = {}
  self.tableView = getglobal("DeveloperSoundLibList")
  getglobal("DeveloperSoundLibTitleFrameName"):SetText(GetS(15388))
  self.leftTab = {}
  for idx = 1, 15 do
    local tabUI = "DeveloperSoundLib" .. "Tabs" .. idx
    if HasUIFrame(tabUI) then
      local tabBtn = getglobal(tabUI)
      local yPos = 20 + (idx - 1) * 71
      tabBtn:SetPoint("top", "DeveloperSoundLibTabsPlane", "top", 0, yPos)
      table.insert(self.leftTab, tabBtn)
    end
  end
  self.tickedBtn = getglobal("DeveloperSoundLibTickedBtn")
  self.tickedBtnTick = getglobal("DeveloperSoundLibTickedBtnTick")
end

function DeveloperSoundLibView:Reset()
  getglobal("DeveloperSoundLibStopBtn"):Hide()
  getglobal("DeveloperSoundLibPlayBtn"):Show()
  self:ReloadTableView(0)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY and self.bkgEffect then
    self.bkgEffect:detachActorBody()
  else
  end
end

function DeveloperSoundLibView:UpdateTabBtnState(curSelect)
  if self.curLibrary then
    self.curClassIndex = curSelect
    local y = 20
    for i = 1, #self.leftTab do
      local node = self.leftTab[i]
      local checked = self:GetChild("Checked", node)
      local btnName = self:GetChild("Name", node)
      local isShow = true
      if i == self.define.classTypeCustomAudio then
        if not ResourceCenterSoundLibIsOpen() then
          isShow = false
        end
        if self.m_hidecustom then
          isShow = false
        end
      end
      if self.curLibrary.Class and i <= #self.curLibrary.Class and isShow then
        node:Show()
        y = y + 71
        local TabBtnStrID = self.curLibrary.Class[i].TabBtnStrID
        if TabBtnStrID and 0 < TabBtnStrID then
          btnName:SetText(GetS(TabBtnStrID))
        end
        if i == curSelect then
          checked:Show()
        else
          checked:Hide()
        end
      else
        node:Hide()
      end
    end
    y = 385 < y and y or 385
    self:GetChild("TabsPlane"):SetHeight(y)
    self:ReloadTableView(curSelect)
  end
end

function DeveloperSoundLibView:UpdateListState(curSelect)
  local cellItem = self.tableView:cellAtIndex(self.curItemIndex - 1)
  if cellItem ~= nil then
    local checked = self:GetChild("Checked", cellItem)
    checked:Hide()
  end
  if 0 < curSelect then
    local node = self.tableView:cellAtIndex(curSelect - 1)
    if node then
      local checked = self:GetChild("Checked", node)
      checked:Show()
      local idx = curSelect
      if self.curClassIndex == self.define.classTypeCustomAudio then
        idx = curSelect - 1
      end
      local def = self.curLibrary.Class[self.curClassIndex].defList[idx]
      UpdateTipsFrame(def.Name, 0)
    end
  end
  self.curItemIndex = curSelect
end

function DeveloperSoundLibView:PlayEffect(curSelect)
  local soundPath = self:getEffectNameByIndex(curSelect)
  if soundPath and gFunc_isFileExist(soundPath) then
    print("Play==>>>", soundPath)
    self:StopEffect(curSelect)
    GetMusicManager():SetMusicPause(true)
    if self.curClassIndex == self.define.classTypeCustomAudio then
      if FmodSoundSystemEX then
        FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(soundPath)
      end
    else
      GetMusicManager():PlayTriggerSound2D(soundPath)
    end
  else
    if self.curClassIndex == self.define.classTypeCustomAudio then
      local defStruct = self:getDefStructByIndex(curSelect)
      if defStruct then
        self.curDownloadIndex = curSelect
        GetInst("ResourceDataManager"):AddDownloadCustomAudioQueue(defStruct.uuid, tostring(defStruct.uuid), function(...)
          self:OnDownloadFinish(...)
        end)
      end
      return
    end
    ShowGameTips(GetS(15396), 3)
  end
end

function DeveloperSoundLibView:OnDownloadFinish(user_data, val)
  if val == 0 and 0 < self.curDownloadIndex then
    local defStruct = self:getDefStructByIndex(self.curDownloadIndex)
    if defStruct and defStruct.uuid == user_data.uuid then
      local soundPath = self:getEffectNameByIndex(self.curDownloadIndex)
      if soundPath and gFunc_isFileExist(soundPath) then
        GetMusicManager():SetMusicPause(true)
        GetMusicManager():PlayTriggerSound2D(nil)
        if FmodSoundSystemEX then
          FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(soundPath)
        end
      end
      self.curDownloadIndex = nil
    end
  end
end

function DeveloperSoundLibView:StopEffect(curSelect)
  local soundPath = self:getEffectNameByIndex(curSelect)
  if soundPath and gFunc_isFileExist(soundPath) then
    print("Stop==>>>", soundPath)
    GetMusicManager():PlayTriggerSound2D(nil)
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
    end
  end
end

function DeveloperSoundLibView:ShowOrHideLoopIcon(PlayMode)
end

function DeveloperSoundLibView:getEffectNameByIndex(nIndex)
  if not nIndex or nIndex <= 0 then
    return
  end
  local curClassIndex = self.curClassIndex
  if curClassIndex == self.define.classTypeCustomAudio then
    nIndex = nIndex - 1
  end
  if self.curLibrary and self.curLibrary.Class[curClassIndex] then
    local defStruct = self.curLibrary.Class[curClassIndex].defList[nIndex]
    if defStruct and defStruct.SoundPath then
      if curClassIndex == self.define.classTypeCustomAudio then
        return GetInst("ResourceDataManager"):GetCustomAudioPathById(defStruct.ID)
      end
      local soundpath = defStruct.SoundPath
      soundpath = string.gsub(soundpath, "%.", "/")
      local fullpath = "sounds/" .. soundpath .. ".ogg"
      return fullpath
    end
  end
end

function DeveloperSoundLibView:getDefStructByIndex(nIndex)
  local curClassIndex = self.curClassIndex
  if curClassIndex == self.define.classTypeCustomAudio then
    nIndex = nIndex - 1
  end
  if self.curLibrary and self.curLibrary.Class[curClassIndex] then
    local defStruct = self.curLibrary.Class[curClassIndex].defList[nIndex]
    return defStruct
  end
  return nil
end

function DeveloperSoundLibView:UpdateLibraryData(Library)
  print("DeveloperSoundLibView:UpdateLibraryData:")
  self.curLibrary = {}
  self.curLibrary = Library
  self.curClassIndex = 1
  self.curItemIndex = 0
end

local table_data = {}
local cur_class_index = 1
local classTypeCustomAudio = 10
local last_index = -1
local view_name = "DeveloperSoundLibList"
local cell_tmpl = "DeveloperSoundLib_CellTemplate"
local cell_rows, cell_cols = 9, 5
local cell_width, cell_height = 84, 84

function DeveloperSoundLibView:ReloadTableView(selIndex)
  local tableview = getglobal(view_name)
  last_index = -1
  local classdata = self.curLibrary.Class[selIndex]
  table_data = classdata == nil and {} or classdata.defList
  cur_class_index = self.curClassIndex
  local controller = GetInst("UIManager"):GetCtrl("DeveloperSoundLib")
  if controller ~= nil then
    controller.model:SetCurSelectIdx(0)
  end
  tableview:initData(752, 374, cell_cols, cell_rows)
  tableview:setCurOffsetY(0)
end

local function ResetCellItemData(cellItem, index)
  local cellname = cellItem:GetName()
  local datainfo = table_data[index + 1]
  if cur_class_index == classTypeCustomAudio then
    datainfo = table_data[index]
  end
  local itemIcon = getglobal(cellname .. "Icon")
  if cur_class_index == classTypeCustomAudio and index == 0 then
    itemIcon:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    itemIcon:SetTexUV("icon_add_green")
    itemIcon:SetSize(50, 50)
  else
    itemIcon:SetSize(76, 76)
    if datainfo.SetIconFunc then
      datainfo:SetIconFunc(itemIcon)
    end
  end
  if cur_class_index == classTypeCustomAudio then
    if index == 0 then
      getglobal(cellname .. "Index"):SetText("")
    else
      getglobal(cellname .. "Index"):SetText(index)
    end
  else
    getglobal(cellname .. "Index"):SetText(index + 1)
  end
  local itemCheck = getglobal(cellname .. "Checked")
  if itemCheck ~= nil then
    if index == last_index then
      itemCheck:Show()
    else
      itemCheck:Hide()
    end
  end
end

function DeveloperSoundLibList_tableCellAtIndex(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Button", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  ResetCellItemData(cell, idx)
  return cell
end

function DeveloperSoundLibList_numberOfCellsInTableView(tableview)
  if cur_class_index == classTypeCustomAudio then
    return #table_data + 1
  end
  return #table_data
end

function DeveloperSoundLibList_tableCellSizeForIndex(tableview, idx)
  local colidx = math.mod(idx, cell_rows)
  return 1 + colidx * cell_width, 2, cell_width, cell_height
end

function DeveloperSoundLibList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function DeveloperSoundLibView:ShowTickedBtn(isShow)
  if isShow then
    self.tickedBtn:Show()
  else
    self.tickedBtn:Hide()
  end
end

function DeveloperSoundLibView:CheckedTickedBtn(isCheck)
  if isCheck then
    self.tickedBtnTick:Show()
  else
    self.tickedBtnTick:Hide()
  end
end

function DeveloperSoundLibView:SetCustomAudioFlag(bshow)
  self.m_hidecustom = bshow
end
