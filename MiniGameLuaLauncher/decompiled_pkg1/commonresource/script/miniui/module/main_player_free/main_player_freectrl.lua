local main_player_freeCtrl = Class("main_player_freeCtrl", ClassList.UIBaseCtrl)
local LISTITEM_NUM = 21
local curHP = 0
main_player_freeCtrl.keyboard_map = {
  [1] = {
    kvalue = InputKeyCode.SDLK_q,
    name = "Q"
  },
  [2] = {
    kvalue = InputKeyCode.SDLK_w,
    name = "W"
  },
  [3] = {
    kvalue = InputKeyCode.SDLK_e,
    name = "E"
  },
  [4] = {
    kvalue = InputKeyCode.SDLK_r,
    name = "R"
  },
  [5] = {
    kvalue = InputKeyCode.SDLK_t,
    name = "T"
  },
  [6] = {
    kvalue = InputKeyCode.SDLK_y,
    name = "Y"
  },
  [7] = {
    kvalue = InputKeyCode.SDLK_u,
    name = "U"
  },
  [8] = {
    kvalue = InputKeyCode.SDLK_a,
    name = "A"
  },
  [9] = {
    kvalue = InputKeyCode.SDLK_s,
    name = "S"
  },
  [10] = {
    kvalue = InputKeyCode.SDLK_d,
    name = "D"
  },
  [11] = {
    kvalue = InputKeyCode.SDLK_f,
    name = "F"
  },
  [12] = {
    kvalue = InputKeyCode.SDLK_g,
    name = "G"
  },
  [13] = {
    kvalue = InputKeyCode.SDLK_h,
    name = "H"
  },
  [14] = {
    kvalue = InputKeyCode.SDLK_j,
    name = "J"
  },
  [15] = {
    kvalue = InputKeyCode.SDLK_z,
    name = "Z"
  },
  [16] = {
    kvalue = InputKeyCode.SDLK_x,
    name = "X"
  },
  [17] = {
    kvalue = InputKeyCode.SDLK_c,
    name = "C"
  },
  [18] = {
    kvalue = InputKeyCode.SDLK_v,
    name = "V"
  },
  [19] = {
    kvalue = InputKeyCode.SDLK_b,
    name = "B"
  },
  [20] = {
    kvalue = InputKeyCode.SDLK_n,
    name = "N"
  },
  [21] = {
    kvalue = InputKeyCode.SDLK_m,
    name = "M"
  }
}

function main_player_freeCtrl:Create(param)
  return ClassList.main_player_freeCtrl.new(param)
end

function main_player_freeCtrl:Init(param)
  self.selectIndex = 0
  local playerAttr = CurMainPlayer:getPlayerAttrib()
  local hp = playerAttr:getHP()
  curHP = hp
end

function main_player_freeCtrl:initView()
  self.view:setView()
  local cnf = DefMgr:getMusicalDef(self.id)
  if cnf.Ban and cnf.Ban ~= "" then
    self.view.widgets.tip:setVisible(true)
    self.view.widgets.tipTxt:setText(self:getLimitNoteStr())
  else
    self.view.widgets.tip:setVisible(false)
  end
end

function main_player_freeCtrl:Start()
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  local param = self.model:GetIncomingParam()
  self.id = param.id
  self:initView()
  self:RefreshList()
  self:AddGameEvent()
end

function main_player_freeCtrl:refreshView(id)
  self.id = id
  self:initView()
  self:RefreshList()
end

function main_player_freeCtrl:Refresh()
  if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    SceneEditorUIInterface:HideNode()
  end
end

function main_player_freeCtrl:Reset()
end

function main_player_freeCtrl:onClose()
  if self.playerAttrChangeCallback then
    UnsubscribeGameEvent(nil, GameEventType.PlayerAttrChange, self.playerAttrChangeCallback)
  end
  if self.closePlayerFreeAutoGen then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "close_main_player_freeAutoGen", self.closePlayerFreeAutoGen)
  end
  if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    SceneEditorUIInterface:ShowNode()
  end
end

local NOTE_STR = {
  [1] = GetS(130014),
  [2] = GetS(130015),
  [3] = GetS(130016)
}

function main_player_freeCtrl:getLimitNoteStr()
  local musiceDef = DefMgr:getMusicalDef(self.id)
  local mapStr = {}
  local msg = ""
  if musiceDef then
    local Ban = musiceDef.Ban
    local Ban_ts = string.split(Ban, "|")
    local Monophonics = musiceDef.Monophonic
    local monophonic_ts = string.split(Monophonics, "|")
    
    local function getIndex(note)
      for i, v in pairs(monophonic_ts) do
        if tonumber(v) == tonumber(note) then
          return i
        end
      end
    end
    
    for j, v in pairs(Ban_ts) do
      local index = getIndex(v)
      local i = index - (math.ceil(index / 7) - 1) * 7
      if not mapStr[math.ceil(index / 7)] then
        mapStr[math.ceil(index / 7)] = {}
      end
      table.insert(mapStr[math.ceil(index / 7)], i)
    end
  end
  if next(mapStr) ~= nil then
    local str = ""
    for j, indexs in pairs(mapStr) do
      local s = NOTE_STR[j]
      for i, index in pairs(indexs) do
        s = s .. tostring(index)
        if i < #indexs then
          s = s .. ","
        end
      end
      str = str .. s
    end
    return string.format(GetS(130023), str)
  end
  return ""
end

function main_player_freeCtrl:getIndexByKeyVaue(key_num)
  for i, v in ipairs(self.keyboard_map) do
    if key_num == v.kvalue then
      return i
    end
  end
end

function main_player_freeCtrl:checkIsBan(note)
  local musiceDef = DefMgr:getMusicalDef(self.id)
  if musiceDef then
    local Ban = musiceDef.Ban
    local Ban_ts = string.split(Ban, "|")
    if Ban_ts then
      for j, v in pairs(Ban_ts) do
        if tonumber(v) == tonumber(note) then
          return true
        end
      end
    end
  end
  return false
end

function main_player_freeCtrl:RenderListItem(index, itemObj)
  local controller_b = itemObj:getController("button")
  local btnstateC = itemObj:getController("btnstate")
  local title = itemObj:getChild("title")
  local title_2 = itemObj:getChild("title_2")
  local title_3 = itemObj:getChild("title_3")
  local title_4 = itemObj:getChild("title_4")
  local n5 = itemObj:getChild("n5")
  local n12 = itemObj:getChild("n12")
  n12:setVisible(false)
  btnstateC:setSelectedIndex(math.floor((index - 1) / 7))
  title_4:setText(self.keyboard_map[index].name)
  local i = index - (math.ceil(index / 7) - 1) * 7
  title:setText(i)
  title_2:setText(i)
  title_3:setText(i)
  n5:setVisible(GetClientInfo():isPC())
  local musiceDef = DefMgr:getMusicalDef(self.id)
  if musiceDef then
    local instrumentCode = tonumber(musiceDef.Midinumber)
    local Monophonics = musiceDef.Monophonic
    local temps = string.split(Monophonics, "|")
    local noteCode = tonumber(temps[index])
    itemObj.noteCode = noteCode
    itemObj.instrumentCode = instrumentCode
    itemObj.index = index
    itemObj.canClick = not self:checkIsBan(noteCode)
    if self:checkIsBan(noteCode) then
      controller_b:setSelectedIndex(3)
      itemObj:setTouchable(false)
    else
      GetInst("MiniUIEventDispatcher"):addEventListener(itemObj, UIEventType_TouchBegin, function(obj, context)
        if self.ListClickItemBegin then
          self:ListClickItemBegin(obj, context)
        end
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(itemObj, UIEventType_TouchEnd, function(obj, context)
        if self.ListClickItemEnd then
          self:ListClickItemEnd(obj, context)
        end
      end)
      controller_b:setSelectedIndex(0)
      itemObj:setTouchable(true)
    end
  end
end

function main_player_freeCtrl:RefreshList()
  self.view.widgets.listview:setNumItems(LISTITEM_NUM)
  for i = 1, LISTITEM_NUM do
    local itemObj = self.view.widgets.listview:getChildAt(i - 1)
    itemObj:setName(i)
    self:RenderListItem(i, itemObj)
  end
end

function main_player_freeCtrl:setSelectState(index)
end

function main_player_freeCtrl:onEvent()
end

function main_player_freeCtrl:AddGameEvent()
  self.playerAttrChangeCallback = SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    if CurMainPlayer then
      local playerAttr = CurMainPlayer:getPlayerAttrib()
      local hp = playerAttr:getHP()
      if hp < curHP then
        GetInst("MiniUIScheduler"):regGloabel(function()
          GetInst("MiniUIManager"):CloseUI("main_player_freeAutoGen")
        end, 0.2, 0, nil, false)
      end
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "close_main_player_freeAutoGen")
  self.closePlayerFreeAutoGen = SandboxLua.eventDispatcher:SubscribeEvent(nil, "close_main_player_freeAutoGen", function(context)
    GetInst("MiniUIManager"):CloseUI("main_player_freeAutoGen")
  end)
end

function main_player_freeCtrl:FGUIHandleEvent(eventName)
  if eventName == "GE_PLAYERATTR_CHANGE" and CurMainPlayer then
    local playerAttr = CurMainPlayer:getPlayerAttrib()
    local hp = playerAttr:getHP()
    if hp < curHP then
      GetInst("MiniUIScheduler"):regGloabel(function()
        GetInst("MiniUIManager"):CloseUI("main_player_freeAutoGen")
      end, 0.2, 0, nil, false)
    end
  end
end

function main_player_freeCtrl:getNodeInstrumentByIndex(index)
  local musiceDef = DefMgr:getMusicalDef(self.id)
  if musiceDef then
    local instrumentCode = tonumber(musiceDef.Midinumber)
    local Monophonics = musiceDef.Monophonic
    local temps = string.split(Monophonics, "|")
    local noteCode = tonumber(temps[index])
    return instrumentCode, noteCode
  end
end

function main_player_freeCtrl:FrameCloseButtonClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_player_freeAutoGen")
end

function main_player_freeCtrl:ListClickItemBegin(obj, context)
  self:playMidiMusicNote(obj.index, obj.noteCode, obj.instrumentCode)
  obj.beginTime = os.clock()
end

function main_player_freeCtrl:ListClickItemEnd(obj, context)
  local betime = obj.beginTime or os.clock()
  local ctime = os.clock()
  local cz = ctime - betime
  if cz < 0.25 then
    GetInst("MiniUIScheduler"):regGloabel(function()
      self:stopMidiMusicNote(obj.noteCode, obj.instrumentCode)
    end, 0.5, 0, nil, false)
  else
    self:stopMidiMusicNote(obj.noteCode, obj.instrumentCode)
  end
end

function main_player_freeCtrl:N20ItemRenderer(comp, idx, obj)
  print("N20ItemRenderer index:" .. idx)
  GetInst("MiniUIManager"):CloseUI("main_player_freeAutoGen")
end

local keyDownTime = 0

function main_player_freeCtrl:keyboardClick(key_num, t)
  local index = self:getIndexByKeyVaue(key_num)
  if index == nil then
    return
  end
  local instrumentCode, noteCode = self:getNodeInstrumentByIndex(index)
  local itemObj = self.view.widgets.listview:getChildAt(index - 1)
  local controller_b = itemObj:getController("button")
  if not self:checkIsBan(noteCode) then
    controller_b:setSelectedIndex(0)
    if t == 0 then
      itemObj.beginTime = os.clock()
      if noteCode and instrumentCode then
        self:playMidiMusicNote(itemObj.index, noteCode, instrumentCode)
      end
    else
      local betime = itemObj.beginTime or os.clock()
      local ctime = os.clock()
      local cz = ctime - betime
      if cz < 0.4 then
        GetInst("MiniUIScheduler"):regGloabel(function()
          self:stopMidiMusicNote(itemObj.noteCode, itemObj.instrumentCode)
        end, 0.5, 0, nil, false)
      else
        self:stopMidiMusicNote(itemObj.noteCode, itemObj.instrumentCode)
      end
    end
  else
    controller_b:setSelectedIndex(3)
  end
end

function main_player_freeCtrl:playMidiMusicNote(index, noteCode, instrumentCode, tpqCount)
  self.selectIndex = index
  if self:checkIsBan(noteCode) then
    return
  end
  local itemObj = self.view.widgets.listview:getChildAt(index - 1)
  local playIcon = itemObj:getChild("n12")
  playIcon:setVisible(true)
  playIcon:setPlaying(true)
  GetInst("MiniUIScheduler"):regGloabel(function()
    if not tolua.isnull(playIcon) then
      playIcon:setPlaying(false)
      playIcon:setVisible(false)
    end
  end, 0.55, 0, nil, false)
  tpqCount = tpqCount or 4
  if CurMainPlayer and CurWorld then
    CurWorld:getEffectMgr():playMidiMusicNote(CurMainPlayer:getObjId(), noteCode, instrumentCode, 1, tpqCount)
  end
  self:setSelectState(index)
end

function main_player_freeCtrl:stopMidiMusicNote(noteCode, instrumentCode)
  if CurMainPlayer and CurWorld then
    CurWorld:getEffectMgr():stopMidiMusicNote(CurMainPlayer:getObjId(), noteCode, instrumentCode)
  end
end
