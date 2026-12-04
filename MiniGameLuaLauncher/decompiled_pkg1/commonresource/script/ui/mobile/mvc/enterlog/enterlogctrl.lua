local EnterlogCtrl = Class("EnterlogCtrl", ClassList.UIBaseCtrl)

function EnterlogCtrl:Create(param)
  return ClassList.EnterlogCtrl.new(param)
end

local clearNum = 0
local enterloglist = {}

function Tabletoitem(t)
  if t == nil then
    return
  end
  local date = os.date("%m-%d %H:%M:%S")
  if type(t) == "table" then
    table.insert(enterloglist, {
      str = "{",
      date = tostring(date)
    })
    for key, value in pairs(t) do
      if type(value) ~= "table" then
        if type(key) == "string" then
          table.insert(enterloglist, {
            str = " " .. tostring(key) .. "=" .. Tabletoitem(value) .. ",",
            date = tostring(date)
          })
        elseif type(key) == "number" or type(key) == "boolean" then
          table.insert(enterloglist, {
            str = " " .. "[" .. key .. "]" .. "=" .. Tabletoitem(value) .. ",",
            date = tostring(date)
          })
        else
          table.insert(enterloglist, {
            str = " " .. "[(" .. key .. ")]" .. "=" .. Tabletoitem(value) .. ",",
            date = tostring(date)
          })
        end
      else
        table.insert(enterloglist, {
          str = " " .. tostring(key) .. "=" .. "",
          date = tostring(date)
        })
        Tabletoitem(value)
      end
    end
    table.insert(enterloglist, {
      str = "}",
      date = tostring(date)
    })
  elseif type(t) == "number" or type(t) == "boolean" then
    return tostring(t)
  elseif type(t) == "string" then
    return "'" .. tostring(t) .. "'"
  end
end

function Insidelog_(...)
  local param = (...)
  local date = os.date("%m-%d %H:%M:%S")
  if type(param) ~= "table" then
    local chstr = param
    for i = 1, math.ceil(string.len(tostring(param)) / 90) do
      local tab = {}
      local str = string.sub(tostring(chstr), 1, 70)
      chstr = string.sub(tostring(param), i * 70)
      tab = {
        str = tostring(str),
        date = tostring(date)
      }
      table.insert(enterloglist, tab)
    end
  elseif type(param) == "table" then
    Tabletoitem(param)
  end
end

function EnterlogCtrl:Init(param)
  self.enterloglist = enterloglist
  self.max = 100
  self.EnterlogMaxFrameContentNameEdit = getglobal("EnterlogMaxFrameContentNameEdit")
  self.EnterlogMaxFrame = getglobal("EnterlogMaxFrame")
end

function EnterlogCtrl:Start()
end

function EnterlogCtrl:Refresh()
  getglobal("EnterlogTitleName"):SetText("\232\176\131\232\175\149\231\149\140\233\157\162")
  self:Init()
  self:Showlist()
end

function EnterlogCtrl:Showlist()
  getglobal("EnterlogShowLog"):initData(988, 550, 20, 1)
end

function EnterlogCtrl:setlogplanemax()
  self.view:setlogplanemax()
end

function EnterlogCtrl:clearlogplane()
  self.enterloglist = {}
  enterloglist = {}
  self.view:clearlogplane(clearNum)
end

function EnterlogCtrl:OnEnterPressed()
  self:EnterlogMaxModifyBtn_OnClick()
end

function EnterlogCtrl:EnterlogMaxModifyBtn_OnClick()
  local editText = self.EnterlogMaxFrameContentNameEdit:GetText()
  if 0 < #editText then
    self.max = tonumber(editText) or self.max
    self.Showlist()
  end
  self.EnterlogMaxFrame:Hide()
end

function EnterlogCtrl:EnterlogMaxCancelBtn_OnClick()
  self.view:EnterlogMaxCancelBtn_OnClick()
end

function EnterlogCtrl:CloseBtn()
  GetInst("UIManager"):Close(self.define.uiName)
end

function EnterlogCtrl:Enterloglistshow(cell, index)
  local cellname = cell:GetName()
  local cell_name = getglobal(cellname .. "Name")
  local cell_value = getglobal(cellname .. "Value")
  local cell_checked = getglobal(cellname .. "Checked")
  if self.enterloglist[index + 1] then
    cell_name:SetText(self.enterloglist[index + 1].date .. ":")
    cell_value:SetText(self.enterloglist[index + 1].str)
    cell_name:Show()
    cell_value:Show()
    cell_checked:Show()
  else
    cell_name:Hide()
    cell_value:Hide()
    cell_checked:Hide()
  end
end

function EnterlogCtrl:tableCellAtIndex(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local textitem = "EnterlogShowLog" .. "item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", textitem, "EnterlogListItemTemp", "EnterlogShowLog")
    clearNum = clearNum + 1
  else
    cell:Show()
  end
  self:Enterloglistshow(cell, index)
  return cell
end

function EnterlogCtrl:numberOfCellsInTableView(tableView)
  local num = self.max
  return num
end

function EnterlogShowLog_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("Enterlog"):tableCellAtIndex(tableView, index)
end

function EnterlogShowLog_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("Enterlog"):numberOfCellsInTableView(tableView)
end

function EnterlogShowLog_tableCellSizeForIndex(tableView, index)
  return 0, 0, 978, 24
end

function EnterlogShowLog_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
