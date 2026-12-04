local main_blueprintCtrl = Class("main_blueprintCtrl", ClassList.UIBaseCtrl)

function main_blueprintCtrl:Create(param)
  return ClassList.main_blueprintCtrl.new(param)
end

function main_blueprintCtrl:Init(param)
  self.super:Init(param)
end

function main_blueprintCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:registerEventCallbacks()
end

function main_blueprintCtrl:Refresh()
  self.super:Refresh()
  if self.view then
    self.view:BlueprintFrame_OnShow()
  end
end

function main_blueprintCtrl:Reset()
  self.super:Reset()
end

function main_blueprintCtrl:Remove()
  self.super:Reset()
  self:unRegister()
end

function main_blueprintCtrl:FGUIHandleEvent(eventName)
end

function main_blueprintCtrl:MsgHandlerList()
  local switch = {
    [UgcGameUIDef.common.blueprint_update_material] = function(...)
      self:BlueprintUpdateMaterial()
    end
  }
  return switch
end

function main_blueprintCtrl:unRegister()
  if self.key1 then
    UnsubscribeGameEvent(nil, GameEventType.BackPackAttribChange, self.key1)
    self.key1 = nil
  end
  if self.key2 then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.key2)
    self.key2 = nil
  end
  self.msgHandler:unregByEventTab(self.callFuncTab)
end

function main_blueprintCtrl:registerEventCallbacks()
  if self.key1 then
    UnsubscribeGameEvent(nil, GameEventType.BackPackAttribChange, self.key1)
    self.key1 = nil
  end
  if self.key2 then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.key2)
    self.key2 = nil
  end
  self.key1 = SubscribeGameEvent(nil, GameEventType.BackPackAttribChange, function(context)
    self:BackpackAttribChange_Event()
  end)
  self.key2 = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    self:BackpackChange_Event()
  end)
  self.callFuncTab = self:MsgHandlerList()
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameUI()
  self.msgHandler:regByEventTab(self.callFuncTab)
end

function main_blueprintCtrl:BackpackAttribChange_Event()
  if self.view then
    self.view:BackpackAttribChange_Event()
  end
end

function main_blueprintCtrl:BackpackChange_Event()
  if self.view then
    self.view:BackpackChange_Event()
  end
end

function main_blueprintCtrl:BlueprintUpdateMaterial()
  if self.view then
    self.view:BlueprintUpdateMaterial()
  end
end

function main_blueprintCtrl:BlueprintItemOnClick(grid_index)
  Log("BlueprintItemOnClick:")
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  if itemId < 1 then
    return
  end
  if CurWorld:isGodMode() then
    local index = ClientBackpack:getEmptyShortcutIndex()
    if index ~= -1 then
      CurMainPlayer:moveItem(grid_index, index, 1)
      return
    end
    ShowGameTips(GetS(3245), 3)
  else
    BackPackAddItem(grid_index, num, 1)
  end
end

function main_blueprintCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("main_blueprintAutoGen")
end

function main_blueprintCtrl:List_topClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local data = item:getCustomData() or nil
  if data and data.grid_index and data.grid_index > 0 then
    CurMainPlayer:swapItem(data.grid_index - 1, BLUEPRINT_START_INDEX)
  end
end

function main_blueprintCtrl:List_topItemRenderer()
end

function BlueprintStringParse(str)
  Log("BlueprintStringParse:")
  Log("str = " .. str)
  local LettersUin = 0
  local LettersAuthor = ""
  local LettersTitle = ""
  local LettersContext = ""
  local filename = ""
  local dimX = 0
  local dimY = 0
  local dimZ = 0
  local t = JSON:decode(str)
  if t and type(t) == "table" then
    print("kekeke BlueprintStringParse:", t)
    if t.uin and tonumber(t.uin) then
      LettersUin = tonumber(t.uin)
    end
    if t.authorname then
      LettersAuthor = t.authorname
    end
    if t.sheetname then
      LettersTitle = t.sheetname
    end
    if t.nickname then
      LettersContext = t.nickname
    end
    if t.filename then
      filename = t.filename
    end
    if t.dimx and tonumber(t.dimx) then
      dimX = tonumber(t.dimx)
    end
    if t.dimy and tonumber(t.dimy) then
      dimY = tonumber(t.dimy)
    end
    if t.dimz and tonumber(t.dimz) then
      dimZ = tonumber(t.dimz)
    end
  else
    while str ~= nil and 0 < string.len(str) do
      local pos_beg = 1
      local pos_end = string.find(str, "|")
      if pos_end == nil then
        break
      end
      LettersUin = tonumber(string.sub(str, pos_beg, pos_end - 1), 10)
      pos_beg = pos_end + 1
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        break
      end
      LettersAuthor = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        break
      end
      LettersTitle = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        break
      end
      LettersContext = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        break
      end
      filename = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        break
      end
      dimX = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        break
      end
      dimY = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      dimZ = string.sub(str, pos_beg)
      break
    end
  end
  return LettersUin, LettersAuthor, LettersTitle, LettersContext, filename, dimX, dimY, dimZ
end
