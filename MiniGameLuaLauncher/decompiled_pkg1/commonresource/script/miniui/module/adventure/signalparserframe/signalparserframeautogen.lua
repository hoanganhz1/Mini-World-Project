local signalParserFrameAutoGen = Class("signalParserFrameAutoGen", ClassList.MiniUICommonNodeClass)
local signalParserFrameCtrl, signalParserFrameModel, signalParserFrameView = GetInst("MiniUIManager"):GetMVC("signalParserFrameAutoGen")
local switchTable = {
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0
}
local valueTable = {
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0
}
local SIGNALPARSER_GRID_MAX = 256
local LINE_BTN_MAX = 8
local InstructionTitle = ""
local InstructionValue = 0.2
local InstructionTable = ""
local InstructionSwitchTable = ""

function signalParserFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("signalParserFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    switchTable = {
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0
    }
    valueTable = {
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0
    }
    SIGNALPARSER_GRID_MAX = 256
    LINE_BTN_MAX = 8
    InstructionTitle = ""
    InstructionValue = 0.2
    InstructionTable = ""
    InstructionSwitchTable = ""
    self.ctrl:RegisterUIEvents()
    self.ctrl.coverList = {}
    self.ctrl.btnCount = 0
    self.ctrl.itemObj = {}
    self.ctrl:Start()
    self.ctrl:initView()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function signalParserFrameCtrl:initView()
  self:loadChipData()
  self.view.widgets.mainPage_list_right:setNumItems(288)
  self.view.widgets.title_top_text_help:setVisible(false)
  self.view.widgets.title_top_bg_help:setVisible(false)
  self.view.widgets.mainPage_frame_message_box:setVisible(false)
  self.view.widgets.title_top_text_title:setText(GetS(1091))
  self.view.widgets.mainPage_title_right_down:setText(GetS(1093))
  table.insert(self.coverList, self.view.widgets.mainPageBtn_topBox_01)
  table.insert(self.coverList, self.view.widgets.mainPageBtn_topBox_02)
  table.insert(self.coverList, self.view.widgets.mainPageBtn_topBox_03)
  table.insert(self.coverList, self.view.widgets.mainPageBtn_topBox_04)
  table.insert(self.coverList, self.view.widgets.mainPageBtn_topBox_05)
  table.insert(self.coverList, self.view.widgets.mainPageBtn_topBox_06)
  table.insert(self.coverList, self.view.widgets.mainPageBtn_topBox_07)
  table.insert(self.coverList, self.view.widgets.mainPageBtn_topBox_08)
  self.view.widgets.mainPageBtn_save_text:setText(GetS(3934))
  self.view.widgets.mainPageBtn_reset_text:setText(GetS(1092))
  self.view.widgets.mainPage_slider:setMin(0)
  self.view.widgets.mainPage_slider:setMax(4)
  self.view.widgets.mainPage_slider:setValue(InstructionValue * 10 - 2)
  self.view.widgets.mainPage_text_right_num_down:setText(tostring(InstructionValue) .. GetS(559))
  for k, v in ipairs(switchTable) do
    if switchTable[k] == 0 then
      self.coverList[k]:getChild("bg_cover"):setVisible(false)
    elseif switchTable[k] == 1 then
      self.coverList[k]:getChild("bg_cover"):setVisible(true)
    end
  end
  if InstructionTitle == "" then
    self:TittleLostFocus()
  else
    self.view.widgets.title_top_text_title:setText(InstructionTitle)
  end
end

function signalParserFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function signalParserFrameAutoGen:onHide()
  self.ctrl:Reset()
  self.ctrl.coverList = {}
  self.ctrl.btnCount = nil
  self.ctrl.itemObj = {}
end

function signalParserFrameCtrl:onClear()
  self:Reset()
  self.coverList = {}
  self.btnCount = nil
  self.itemObj = {}
end

function signalParserFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function signalParserFrameCtrl:showMessageBox()
  self.view.widgets.mainPage_frame_message_box:setVisible(true)
  self.view.widgets.mainPage_frame_message_box_left_Btn:setVisible(true)
  self.view.widgets.mainPage_frame_message_box_right_Btn:setVisible(true)
  self.view.widgets.mainPage_frame_message_box_close_Btn:setVisible(false)
  self.view.widgets.mainPage_frame_message_box_title:setVisible(false)
  self.view.widgets.mainPage_frame_message_box_content:setVisible(true)
  self.view.widgets.mainPage_frame_message_box_closeTips:setVisible(false)
  self.view.widgets.mainPage_frame_message_box_content:setText(GetS(1099))
  self.view.widgets.mainPage_frame_message_box_right_Btn_text:setText(GetS(970))
  self.view.widgets.mainPage_frame_message_box_left_Btn_text:setText(GetS(969))
end

function signalParserFrameCtrl:loadChipData()
  local grid = CurMainPlayer:getBackPack():index2Grid(CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex())
  local str = grid:getUserdataStr()
  if string.len(str) > 0 then
    InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable = self:InstructionParse(str)
    local transInstructionTitle = TranslateMgr:getBluePrintTranslate(InstructionTitle)
    if transInstructionTitle then
      InstructionTitle = transInstructionTitle
    end
    InstructionValue = InstructionValue / 10
    local table = StrToTable(InstructionTable)
    local stable = StrToTable(InstructionSwitchTable)
    for k, v in ipairs(valueTable) do
      valueTable[k] = table[k]
    end
    for k, v in ipairs(switchTable) do
      switchTable[k] = stable[k]
    end
  end
end

function signalParserFrameCtrl:InstructionParse(str)
  local InstructionValue = 0.2
  local InstructionTitle = ""
  local InstructionTable = ""
  local InstructionSwitchTable = ""
  local t = JSON:decode(str)
  if t and type(t) == "table" then
    if t.title then
      InstructionTitle = t.title
    end
    if t.value and tonumber(t.value) then
      InstructionValue = tonumber(t.value)
    end
    if t.itable then
      InstructionTable = t.itable
    end
    if t.stable then
      InstructionSwitchTable = t.stable
    end
  else
    while str ~= nil and string.len(str) > 0 do
      local pos_beg = 1
      local pos_end = string.find(str, "|")
      if pos_end == nil then
        break
      end
      InstructionTitle = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        break
      end
      InstructionValue = tonumber(string.sub(str, pos_beg, pos_end - 1), 10)
      pos_beg = pos_end + 1
      pos_end = string.find(str, "|", pos_beg)
      if pos_end == nil then
        break
      end
      InstructionTable = string.sub(str, pos_beg, pos_end - 1)
      pos_beg = pos_end + 1
      InstructionSwitchTable = string.sub(str, pos_beg)
      break
    end
  end
  return InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable
end

function signalParserFrameCtrl:TittleLostFocus()
  local text_title = self.view.widgets.title_top_text_title
  if text_title:isVisible() then
    InstructionTitle = ReplaceFilterString(text_title:getText())
    InstructionTitle = self:LuaReomve(InstructionTitle, " ")
    if Utf8StringLen(InstructionTitle) > 10 then
      InstructionTitle = Utf8StringSub(InstructionTitle, 10)
      ShowGameTips(GetS(3244), 3)
    end
    if InstructionTitle ~= "" then
      text_title:setText(InstructionTitle)
    end
  end
end

function signalParserFrameCtrl:clearAll()
  switchTable = {
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0
  }
  valueTable = {
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0
  }
  for k, v in ipairs(valueTable) do
    local item = self.itemObj[k]:getChild("item")
    local png_on = item:getChild("png_on")
    png_on:setVisible(false)
  end
  for k, v in ipairs(switchTable) do
    self.coverList[k]:getChild("bg_cover"):setVisible(false)
  end
end

function signalParserFrameCtrl:mainPage_list_rightItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local bg_line_03 = obj:getChild("bg_line_03")
  local bg_line_01 = obj:getChild("bg_line_01")
  local bg_line_02 = obj:getChild("bg_line_02")
  bg_line_03:setVisible(false)
  bg_line_01:setVisible(false)
  local item = obj:getChild("item")
  local png_on = item:getChild("png_on")
  local png_off = item:getChild("png_off")
  if idx % 9 == 0 then
    local bg_line_04 = obj:getChild("bg_line_04")
    bg_line_04:setSize(30, 2)
    local text_btn = item:getChild("text_btn")
    text_btn:setVisible(true)
    png_on:setVisible(false)
    png_off:setVisible(false)
    bg_line_02:setVisible(false)
    text_btn:setText(tostring(idx / 9 + 1))
    obj:setCustomData(-1)
  else
    table.insert(self.itemObj, obj)
    self.btnCount = self.btnCount + 1
    if valueTable[self.btnCount] == 1 then
      png_on:setVisible(true)
    else
      png_on:setVisible(false)
    end
    obj:setCustomData(self.btnCount)
  end
end

function signalParserFrameCtrl:showBtnCover(obj, context, num)
  local bg_cover = self.coverList[num]:getChild("bg_cover")
  if bg_cover:isVisible() == false then
    bg_cover:setVisible(true)
    switchTable[num] = 1
  elseif bg_cover:isVisible() == true then
    bg_cover:setVisible(false)
    switchTable[num] = 0
  end
end

function signalParserFrameCtrl:mainPage_list_rightClickItem(obj, context)
  local obj = tolua.cast(context:getData(), "miniui.GComponent")
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local clickIndex = itemNode:getCustomData() or 0
  local num = clickIndex % 8
  if num == 0 then
    num = 8
  end
  if clickIndex == -1 or switchTable[num] == 1 then
    return
  end
  local item = obj:getChild("item")
  local png_on = item:getChild("png_on")
  if valueTable[clickIndex] == 0 then
    png_on:setVisible(true)
    valueTable[clickIndex] = 1
  elseif valueTable[clickIndex] == 1 then
    png_on:setVisible(false)
    valueTable[clickIndex] = 0
  end
end

function signalParserFrameCtrl:OnTouchMove(obj, context)
  local numVal = 0
  numVal = self.view.widgets.mainPage_slider:getValue()
  if math.floor(numVal * 10) % 10 >= 5 then
    numVal = math.floor(numVal + 1)
  else
    numVal = math.floor(numVal)
  end
  self.view.widgets.mainPage_slider:setValue(numVal)
  InstructionValue = (numVal + 2) / 10
  self.view.widgets.mainPage_text_right_num_down:setText(tostring(InstructionValue) .. GetS(559))
end

function signalParserFrameCtrl:showHelpText()
  if self.view.widgets.title_top_text_help:isVisible() == false and self.view.widgets.title_top_bg_help:isVisible() == false then
    self.view.widgets.title_top_text_help:setVisible(true)
    self.view.widgets.title_top_bg_help:setVisible(true)
    local temp_str = GenerateUBBStr(GetS(1097))
    self.view.widgets.title_top_text_help:setText(temp_str)
  elseif self.view.widgets.title_top_text_help:isVisible() == true and self.view.widgets.title_top_bg_help:isVisible() == true then
    self.view.widgets.title_top_text_help:setVisible(false)
    self.view.widgets.title_top_bg_help:setVisible(false)
  end
end

function signalParserFrameCtrl:arrowBtnClick(obj, context, isLeft)
  local numVal = 0
  numVal = self.view.widgets.mainPage_slider:getValue()
  numVal = math.floor(numVal)
  if isLeft == true then
    if 0 < numVal then
      numVal = numVal - 1
    end
    self.view.widgets.mainPage_slider:setValue(numVal)
    InstructionValue = (numVal + 2) / 10
    self.view.widgets.mainPage_text_right_num_down:setText(tostring(InstructionValue) .. GetS(559))
  else
    if numVal < 4 then
      numVal = numVal + 1
    end
    self.view.widgets.mainPage_slider:setValue(numVal)
    InstructionValue = (numVal + 2) / 10
    self.view.widgets.mainPage_text_right_num_down:setText(tostring(InstructionValue) .. GetS(559))
  end
end

function signalParserFrameCtrl:saveData()
  local itable = self:TableToStr(valueTable)
  local stable = self:TableToStr(switchTable)
  local t = {
    title = InstructionTitle,
    value = string.format("%d", InstructionValue * 10),
    itable = itable,
    stable = stable
  }
  local str = JSON:encode(t)
  if not str then
    CurMainPlayer:writeInstruction(CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex(), "")
  else
    CurMainPlayer:writeInstruction(CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex(), str)
  end
  CurMainPlayer:setCurShortcut(MainPlayerAttrib:getCurShotcut())
  for k, v in ipairs(valueTable) do
    valueTable[k] = 0
  end
  for k, v in ipairs(switchTable) do
    switchTable[k] = 0
  end
  self.coverList = {}
  self.btnCount = 0
  self.itemObj = {}
  InstructionTitle = ""
  InstructionValue = 0.2
  InstructionTable = ""
  InstructionSwitchTable = ""
end

function signalParserFrameCtrl:TableToStr(t)
  if type(t) ~= "table" then
    return ""
  end
  local retstr = "{"
  local i = 1
  for key, value in pairs(t) do
    local signal = ","
    if i == 1 then
      signal = ""
    end
    if key == i then
      retstr = retstr .. signal .. ToStringEx(value)
    elseif type(key) == "number" or type(key) == "string" then
      retstr = retstr .. signal .. "[" .. ToStringEx(key) .. "]=" .. ToStringEx(value)
    elseif type(key) == "userdata" then
      retstr = retstr .. signal .. "*s" .. TableToStr(getmetatable(key)) .. "*e" .. "=" .. ToStringEx(value)
    else
      retstr = retstr .. signal .. key .. "=" .. ToStringEx(value)
    end
    i = i + 1
  end
  retstr = retstr .. "}"
  return retstr
end

function signalParserFrameCtrl:LuaReomve(str, remove)
  local lcSubStrTab = {}
  while true do
    local lcPos = string.find(str, remove)
    if not lcPos then
      lcSubStrTab[#lcSubStrTab + 1] = str
      break
    end
    local lcSubStr = string.sub(str, 1, lcPos - 1)
    lcSubStrTab[#lcSubStrTab + 1] = lcSubStr
    str = string.sub(str, lcPos + 1, #str)
  end
  local lcMergeStr = ""
  local lci = 1
  while lcSubStrTab[lci] do
    if true then
      lcMergeStr = lcMergeStr .. lcSubStrTab[lci]
      lci = lci + 1
    else
      break
    end
  end
  return lcMergeStr
end

function signalParserFrameCtrl:StringToTable(s)
  local tb = {}
  for utfChar in string.sub(s, "[%z\001-\127\194-\244][\128-\191]*") do
    table.insert(tb, utfChar)
  end
  return tb
end

function signalParserFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.title_topBtn_help, UIEventType_Click, function(obj, context)
    self:showHelpText()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_right_arrow, UIEventType_Click, function(obj, context)
    self:arrowBtnClick(obj, context, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_left_arrow, UIEventType_Click, function(obj, context)
    self:arrowBtnClick(obj, context, true)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_reset, UIEventType_Click, function(obj, context)
    self:showMessageBox()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_save, UIEventType_Click, function(obj, context)
    self:saveData()
    GetInst("MiniUIManager"):CloseUI("signalParserFrameAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.title_top_text_title, UIEventType_LostFocus, function(obj, context)
    self:TittleLostFocus()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_topBox_01, UIEventType_Click, function(obj, context)
    self:showBtnCover(obj, context, 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_topBox_02, UIEventType_Click, function(obj, context)
    self:showBtnCover(obj, context, 2)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_topBox_03, UIEventType_Click, function(obj, context)
    self:showBtnCover(obj, context, 3)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_topBox_04, UIEventType_Click, function(obj, context)
    self:showBtnCover(obj, context, 4)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_topBox_05, UIEventType_Click, function(obj, context)
    self:showBtnCover(obj, context, 5)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_topBox_06, UIEventType_Click, function(obj, context)
    self:showBtnCover(obj, context, 6)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_topBox_07, UIEventType_Click, function(obj, context)
    self:showBtnCover(obj, context, 7)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPageBtn_topBox_08, UIEventType_Click, function(obj, context)
    self:showBtnCover(obj, context, 8)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_list_right, UIEventType_ClickItem, function(obj, context)
    self:mainPage_list_rightClickItem(obj, context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainPage_list_right, "GList.itemRenderer", function(comp, idx, obj)
    self:mainPage_list_rightItemRenderer(comp, idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.title_topBtn_close, UIEventType_Click, function(obj, context)
    self:onClear()
    GetInst("MiniUIManager"):CloseUI("signalParserFrameAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_slider_grip, UIEventType_TouchMove, function(obj, context)
    self:OnTouchMove(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_frame_message_box_right_Btn, UIEventType_Click, function(obj, context)
    self.view.widgets.mainPage_frame_message_box:setVisible(false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_frame_message_box_left_Btn, UIEventType_Click, function(obj, context)
    self.view.widgets.mainPage_frame_message_box:setVisible(false)
    self:clearAll()
    self:saveData()
    self:initView()
  end)
end

function signalParserFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mainPageBtn_right_arrow = self.root:getChildByPath("mainPage.btn_right_arrow")
  self.widgets.mainPageBtn_left_arrow = self.root:getChildByPath("mainPage.btn_left_arrow")
  self.widgets.mainPageBtn_reset = self.root:getChildByPath("mainPage.btn_reset")
  self.widgets.mainPageBtn_save = self.root:getChildByPath("mainPage.btn_save")
  self.widgets.mainPageBtn_reset_text = self.root:getChildByPath("mainPage.btn_reset.text_reset")
  self.widgets.mainPageBtn_save_text = self.root:getChildByPath("mainPage.btn_save.text_save")
  self.widgets.mainPage_title_right_down = self.root:getChildByPath("mainPage.title_right_down")
  self.widgets.mainPageBtn_topBox_01 = self.root:getChildByPath("mainPage.btn_topBox_01")
  self.widgets.mainPageBtn_topBox_02 = self.root:getChildByPath("mainPage.btn_topBox_02")
  self.widgets.mainPageBtn_topBox_03 = self.root:getChildByPath("mainPage.btn_topBox_03")
  self.widgets.mainPageBtn_topBox_04 = self.root:getChildByPath("mainPage.btn_topBox_04")
  self.widgets.mainPageBtn_topBox_05 = self.root:getChildByPath("mainPage.btn_topBox_05")
  self.widgets.mainPageBtn_topBox_06 = self.root:getChildByPath("mainPage.btn_topBox_06")
  self.widgets.mainPageBtn_topBox_07 = self.root:getChildByPath("mainPage.btn_topBox_07")
  self.widgets.mainPageBtn_topBox_08 = self.root:getChildByPath("mainPage.btn_topBox_08")
  self.widgets.mainPage_list_right = self.root:getChildByPath("mainPage.list_right")
  self.widgets.title_topBtn_close = self.root:getChildByPath("title_top.btn_close")
  self.widgets.title_topBtn_help = self.root:getChildByPath("title_top.btn_help")
  self.widgets.title_top_text_help = self.root:getChildByPath("title_top.text_help")
  self.widgets.title_top_bg_help = self.root:getChildByPath("title_top.bg_line_01")
  self.widgets.title_top_text_title = self.root:getChildByPath("title_top.text_title")
  self.widgets.mainPage_slider = self.root:getChildByPath("mainPage.slider_pos")
  self.widgets.mainPage_slider:setMouseWheelEnabled(false)
  self.widgets.mainPage_slider_grip = self.widgets.mainPage_slider:getChild("grip")
  self.widgets.mainPage_text_right_num_down = self.root:getChildByPath("mainPage.text_right_num_down")
  self.widgets.mainPage_frame_message_box = self.root:getChildByPath("mainPage.frame_message_box")
  local tmp = self.widgets.mainPage_frame_message_box:getChild("button_cancel")
  self.widgets.mainPage_frame_message_box_left_Btn = self.root:getChildByPath("mainPage.frame_message_box.button_cancel")
  self.widgets.mainPage_frame_message_box_right_Btn = self.root:getChildByPath("mainPage.frame_message_box.button_sure")
  self.widgets.mainPage_frame_message_box_close_Btn = self.root:getChildByPath("mainPage.frame_message_box.button_close")
  self.widgets.mainPage_frame_message_box_title = self.root:getChildByPath("mainPage.frame_message_box.title")
  self.widgets.mainPage_frame_message_box_content = self.root:getChildByPath("mainPage.frame_message_box.content")
  self.widgets.mainPage_frame_message_box_closeTips = self.root:getChildByPath("mainPage.frame_message_box.closeTips")
  self.widgets.mainPage_frame_message_box_right_Btn_text = self.root:getChildByPath("mainPage.frame_message_box.button_sure.title")
  self.widgets.mainPage_frame_message_box_left_Btn_text = self.root:getChildByPath("mainPage.frame_message_box.button_cancel.title")
end
